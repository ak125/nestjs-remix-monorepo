#!/usr/bin/env python3
"""Import gouverné des mesures SEO : RAW versionné → observations tracées (principe P53).

Seul point d'entrée d'écriture des exports de mots-clés. Il ne lit que des objets git du
dépôt RAW au commit donné (jamais un CSV local), rejoue la gate K et le normaliseur de ce
commit, rattache chaque ligne sans deviner, puis écrit dans la base de données.

  Essai à blanc (défaut, transaction en lecture seule) :
    SEO_IMPORT_DATABASE_URL=… python3 scripts/seo/import_seo_keywords_raw.py \
      --raw-repo /chemin/automecanik-raw --raw-commit <40 caractères>
  Exécution du plan relu (même lot, même empreinte, sinon refus) :
    … --executer --plan-empreinte <empreinte affichée par l'essai à blanc>

Base cible : jetable et locale seulement (voir verifier_dsn et MARQUEUR_BASE). Toute autre
base est refusée ; l'ouverture à une base partagée est une décision de l'owner.
Écriture dans __seo_keywords : seulement avec --avec-mots-cles (mots-clés absents, v_level
NULL, jamais de mise à jour), car cette table alimente des pages servies.

Codes de sortie : 0 conforme ; 1 conflit ou export en attente ; 2 refus, rien n'est écrit ;
3 erreur de base : l'export en cours est annulé, les exports déjà validés le restent.
Contrat, règles et retour arrière : docs/seo/import-mesures-seo-raw.md
"""
from __future__ import annotations

import argparse
import csv
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from collections import Counter
from contextlib import nullcontext
from dataclasses import dataclass, field
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import seo_keywords_matching as regles  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
ALIAS_YAML = ROOT / "config" / "rag-alias-expansions.yaml"
VERSION_CONTRAT = 1
VARIABLE_DSN = "SEO_IMPORT_DATABASE_URL"
MARQUEUR_BASE = "automecanik:seo-keywords-import:jetable"
DOSSIERS_RAW = ("sources/seo-keywords", "normalized/seo-keywords", "manifests", "_scripts", "_schemas")
SUFFIXE_FICHE = ".manifest.yaml"
CHEMIN_EXPORT = re.compile(r"sources/seo-keywords/(gammes|vehicules)/\d+/[^/]+$")
VERROU = "seo-keywords-import"
SOURCE_MOT_CLE = "google-ads-kp"  # valeur déjà en usage dans __seo_keywords pour cet outil
OUTIL_PLANNER = "google-ads-keyword-planner"
VEHICULE_RECONNU = frozenset({"modele_seul", "candidats", "unique", "incompatible"})
CHAMPS_MESURE = ("devise", "variation_3_mois", "variation_annuelle", "concurrence", "concurrence_indice",
                 "enchere_basse", "enchere_haute", "part_impressions_annonces",
                 "part_impressions_naturelles", "position_naturelle", "dans_le_compte", "dans_le_plan",
                 "volumes_mensuels", "champs_illisibles")


class Refus(Exception):
    """Le lot, la base ou le plan ne remplit pas une condition : rien n'est écrit."""


# ── 1. Lot RAW ───────────────────────────────────────────────────────────────

@dataclass
class Export:
    chemin: str
    fiche: dict
    source_sha256: str
    derive: str
    derive_sha256: str
    commit: str  # dernier commit RAW ayant écrit le fichier source
    entete: dict
    lignes: list[dict]
    interpretations: list[regles.Interpretation] = field(default_factory=list)

    @property
    def manifest_id(self) -> str:
        return self.fiche["manifest_id"]

    @property
    def acceptees(self) -> list[dict]:
        return [ligne for ligne in self.lignes if ligne["statut"] == "acceptee"]

    @property
    def pg_id(self) -> int | None:
        return self.fiche["cible"].get("pg_id")


@dataclass
class Lot:
    commit: str
    fusionne: bool
    reference: str  # SHA local de origin/main au moment du contrôle
    exports: list[Export]
    en_attente: list[str]


def _git(depot: Path, *args: str, ok: tuple[int, ...] = (0,)) -> subprocess.CompletedProcess:
    res = subprocess.run(["git", "--no-replace-objects", "-C", str(depot), *args], capture_output=True)
    if res.returncode not in ok:
        raise Refus(f"git {args[0]} : {res.stderr.decode('utf-8', 'replace').strip()[:300]}")
    return res


def _empreinte(octets: bytes) -> str:
    return hashlib.sha256(octets).hexdigest()


URL_RAW = "https://github.com/ak125/automecanik-raw.git"
ANCRE_RAW = "f51102103e9f9494a28f37ec51497434f709e2de"


def tete_distante(depot: Path) -> str:
    if any(k.startswith("GIT_") and (k, v) != ("GIT_TERMINAL_PROMPT", "0") for k, v in os.environ.items()):
        raise Refus("surcharge_git")
    if _git(depot, "remote", "get-url", "origin").stdout.decode().strip() != URL_RAW:
        raise Refus("origine_inattendue")
    reponse = _git(depot, "ls-remote", "--exit-code", URL_RAW, "refs/heads/main").stdout.decode()
    if not re.fullmatch(r"[a-f0-9]{40}\trefs/heads/main\n", reponse):
        raise Refus("tete_distante_invalide")
    return reponse[:40]


def preparer_main(depot: Path) -> Lot:
    """Miroir réservé au service. Aucune exécution des scripts d'une branche de dépôt."""
    sha = tete_distante(depot)
    _git(depot, "fetch", "--no-tags", "--no-recurse-submodules", URL_RAW,
         "refs/heads/main:refs/remotes/origin/main")
    if _git(depot, "rev-parse", "refs/remotes/origin/main").stdout.decode().strip() != sha:
        raise Refus("main_a_change")
    _git(depot, "merge-base", "--is-ancestor", ANCRE_RAW, sha)
    _git(depot, "diff", "--exit-code", "--quiet", ANCRE_RAW, sha, "--", "_scripts", "_schemas")
    for chemin in (".gitattributes", "sources/.gitattributes", "normalized/.gitattributes"):
        if _git(depot, "ls-tree", sha, "--", chemin).stdout != _git(depot, "ls-tree", ANCRE_RAW, "--", chemin).stdout:
            raise Refus("attributs_raw_modifies")
    chemins = set()
    for entree in _git(depot, "ls-tree", "-rz", sha, *DOSSIERS_RAW).stdout.split(b"\0"):
        if not entree:
            continue
        info, nom = entree.split(b"\t", 1)
        if info.split()[0] not in (b"100644", b"100755"):
            raise Refus("objet_raw_non_regulier")
        chemin = nom.decode()
        if chemin.endswith("/.gitattributes"):
            raise Refus("attributs_raw_imbriques")
        if chemin.startswith(tuple(f"{DOSSIERS_RAW[0]}/{d}/" for d in ("gammes", "vehicules"))):
            if chemin.lower().endswith(".csv"):
                chemins.add(chemin)
    lot = lire_lot(depot, sha, False)
    if (not chemins or lot.en_attente or lot.reference != sha or not lot.fusionne
            or chemins != {e.chemin for e in lot.exports}):
        raise Refus("lot_incomplet")
    for e in lot.exports:
        if (not e.acceptees or not e.chemin.startswith(f"{DOSSIERS_RAW[0]}/gammes/{e.pg_id}/")
                or e.fiche["outil"] != OUTIL_PLANNER
                or any(l["statut"] not in ("acceptee", "ignoree") for l in e.lignes)):
            raise Refus("export_non_admis")
    return lot


def lire_lot(depot: Path, commit: str, autoriser_non_fusionne: bool, filtre: list[str] | None = None) -> Lot:
    """Vérifie le commit RAW et rend ses exports importables, octets relus depuis git."""
    if not re.fullmatch(r"[0-9a-f]{40}", commit):
        raise Refus("commit_raw_invalide : donner les 40 caractères du commit RAW")
    _git(depot, "cat-file", "-e", f"{commit}^{{commit}}")
    if _git(depot, "rev-parse", "--is-shallow-repository").stdout.strip() != b"false":
        raise Refus("depot_raw_partiel : l'historique manque, le commit d'origine serait faux")
    reference = _git(depot, "rev-parse", "--verify", "refs/remotes/origin/main").stdout.decode().strip()
    fusionne = _git(depot, "merge-base", "--is-ancestor", commit, reference, ok=(0, 1)).returncode == 0
    if not fusionne and not autoriser_non_fusionne:
        raise Refus(f"commit_raw_non_fusionne : {commit} n'est pas dans origin/main ({reference[:12]})")

    with tempfile.TemporaryDirectory(prefix="seo-raw-") as tmp:
        racine = Path(tmp)
        archive = _git(depot, "archive", "--format=tar", commit, *DOSSIERS_RAW).stdout
        subprocess.run(["tar", "-x", "-C", tmp], input=archive, check=True)
        return _lire_dossier(depot, commit, fusionne, reference, racine, filtre)


def _rejouer(racine: Path, *commande: str) -> subprocess.CompletedProcess:
    """Exécute un contrôle du commit RAW, sans lui transmettre l'accès à la base ni le dossier personnel.

    Ce n'est pas un bac à sable : c'est du code du commit désigné. Sans --autoriser-raw-non-fusionne,
    ce code est toujours fusionné dans origin/main.
    """
    env = {k: os.environ[k] for k in ("PATH", "LANG") if k in os.environ}
    env |= {"HOME": str(racine), "PYTHONDONTWRITEBYTECODE": "1"}
    return subprocess.run([sys.executable, *commande], cwd=racine, env=env, capture_output=True, text=True)


def _lire_dossier(depot: Path, commit: str, fusionne: bool, reference: str, racine: Path,
                  filtre: list[str] | None) -> Lot:
    import yaml

    gate = _rejouer(racine, "_scripts/gates.py", "--gate", "K", "--json")
    if gate.returncode != 0:
        raise Refus(f"gate_k_en_echec : {(gate.stdout or gate.stderr).strip()[-1500:]}")
    if not (racine / "_scripts" / "normalize-seo-keywords.py").is_file():
        raise Refus("normaliseur_absent : ce commit RAW ne porte pas les dérivés normalisés")
    norm = _rejouer(racine, "_scripts/normalize-seo-keywords.py", "--check")
    if norm.returncode != 0:
        raise Refus(f"derives_non_conformes : {norm.stderr.strip()[-1500:]}")
    en_attente = [ligne.removeprefix("EN ATTENTE ") for ligne in norm.stdout.splitlines()
                  if ligne.startswith("EN ATTENTE ")]

    blobs = {}
    for entree in _git(depot, "ls-tree", "-r", "-z", commit, "sources/seo-keywords",
                       "normalized/seo-keywords").stdout.split(b"\0"):
        if entree:
            infos, chemin = entree.split(b"\t", 1)
            blobs[chemin.decode()] = infos.split()[2].decode()
    checksums = json.loads((racine / "manifests" / "checksums.json").read_text(encoding="utf-8"))
    checksums = checksums.get("checksums", checksums)
    lineage = json.loads((racine / "manifests" / "lineage-map.json").read_text(encoding="utf-8"))["lineage"]
    with (racine / "manifests" / "source-inventory.csv").open(encoding="utf-8", newline="") as f:
        inventaire = {ligne["path"]: ligne for ligne in csv.DictReader(f)}

    def octets(chemin: str) -> bytes:
        """Octets du blob git ; l'extraction sur disque doit leur être identique."""
        if chemin not in blobs:
            raise Refus(f"fichier_absent_du_commit : {chemin}")
        contenu = _git(depot, "cat-file", "blob", blobs[chemin]).stdout
        if contenu != (racine / chemin).read_bytes():
            raise Refus(f"extraction_differente_du_blob : {chemin}")
        return contenu

    exports: list[Export] = []
    for chemin_fiche in sorted(c for c in blobs if c.endswith(SUFFIXE_FICHE)):
        chemin = chemin_fiche.removesuffix(SUFFIXE_FICHE)
        if not CHEMIN_EXPORT.match(chemin):
            continue
        if filtre and chemin not in filtre:
            continue
        derive = re.sub(r"^sources/", "normalized/", str(Path(chemin).with_suffix(".jsonl")))
        if derive not in blobs:
            if not any(chemin in motif or derive in motif for motif in en_attente):
                en_attente.append(f"{derive}:derive_absent")
            continue
        fiche = json.loads(json.dumps(yaml.safe_load(octets(chemin_fiche)), default=str))
        source, contenu = octets(chemin), octets(derive)
        sha, id_inventaire = _empreinte(source), f"src-{fiche['manifest_id']}"
        ligne_inventaire = inventaire.get(chemin, {})
        entete, *lignes = [json.loads(ligne) for ligne in contenu.decode("utf-8").splitlines()]
        controles = {
            "sha_fiche": fiche["sha256"] == sha,
            "sha_checksums": checksums.get(chemin) == f"sha256:{sha}",
            "sha_inventaire": ligne_inventaire.get("sha256") == f"sha256:{sha}",
            "manifest_inventaire": ligne_inventaire.get("manifest_id") == id_inventaire,
            "lineage": lineage.get(id_inventaire) == [derive],
            "entete_derive": entete.get("type") == "export" and entete["source"] == chemin
            and entete["octets"] == len(source) and entete["fiche"] == fiche,
            "lignes_continues": [ligne["ligne"] for ligne in lignes] == list(range(1, len(lignes) + 1)),
            "compteurs": entete["compteurs"]["lignes"] == len(lignes)
            and entete["compteurs"]["acceptees"] == sum(ligne["statut"] == "acceptee" for ligne in lignes),
        }
        faux = [nom for nom, vrai in controles.items() if not vrai]
        if faux:
            raise Refus(f"export_incoherent : {chemin} ({', '.join(faux)})")
        if entete["version_contrat"] != VERSION_CONTRAT:
            raise Refus(f"version_contrat_inconnue : {derive} porte {entete['version_contrat']}")
        if fiche["cible"]["type"] != "gamme":
            en_attente.append(f"{chemin}:cible_vehicule_non_prise_en_charge")
            continue
        origine = _git(depot, "log", "-1", "--format=%H", commit, "--", chemin).stdout.decode().strip()
        exports.append(Export(chemin, fiche, sha, derive, _empreinte(contenu), origine, entete, lignes))

    if filtre and (absents := set(filtre) - {e.chemin for e in exports}
                   - {c for c in filtre if any(c in m for m in en_attente)}):
        raise Refus(f"export_absent_du_lot : {', '.join(sorted(absents))}")
    vus: dict[str, str] = {}
    for export in exports:
        if export.source_sha256 in vus:
            raise Refus(f"octets_deposes_deux_fois : {vus[export.source_sha256]} et {export.chemin}")
        vus[export.source_sha256] = export.chemin
    return Lot(commit, fusionne, reference, exports, sorted(en_attente))


# ── 2. Base cible ────────────────────────────────────────────────────────────

def verifier_dsn(dsn: str | None) -> dict:
    """Refuse avant toute connexion ce qui n'est pas une base locale nommée explicitement."""
    from psycopg2.extensions import parse_dsn

    if not dsn:
        raise Refus(f"base_non_designee : renseigner {VARIABLE_DSN} (aucun .env n'est lu)")
    try:
        params = parse_dsn(dsn)
    except Exception:
        raise Refus("dsn_illisible") from None
    if re.search(r"supabase|pooler|cxpojprgwgubzjyqzmoq", dsn, re.IGNORECASE):
        raise Refus("base_partagee_refusee : adresse Supabase")
    if "service" in params or os.environ.get("PGSERVICE") or os.environ.get("PGHOSTADDR"):
        raise Refus("dsn_indirect_refuse : service ou hostaddr peut viser une autre base")
    hotes = [h for cle in ("host", "hostaddr") for h in params.get(cle, "").split(",") if h]
    if not hotes or not params.get("dbname"):
        raise Refus("dsn_incomplet : hôte et nom de base exigés")
    if any(h not in {"127.0.0.1", "::1", "localhost"} and not h.startswith("/") for h in hotes):
        raise Refus("base_distante_refusee : seule une base locale est admise")
    return params


def connecter(dsn: str | None, ecriture: bool):
    """Ouvre la base après contrôle de son identité. Un tunnel local sans marqueur est refusé."""
    import psycopg2

    verifier_dsn(dsn)
    conn = psycopg2.connect(dsn, application_name="import_seo_keywords_raw", connect_timeout=10)
    try:
        with conn.cursor() as cur:
            cur.execute("SET default_transaction_read_only = on")
            cur.execute(
                "SELECT shobj_description(oid, 'pg_database'), datname,"
                " EXISTS (SELECT 1 FROM pg_roles WHERE rolname IN ('supabase_admin', 'supabase_storage_admin'))"
                " FROM pg_database WHERE datname = current_database()")
            marqueur, base, supabase = cur.fetchone()
            if supabase or marqueur != MARQUEUR_BASE:
                raise Refus(f"base_non_jetable : {base} ne porte pas le marqueur attendu")
            # Les droits de service_role suffisent et bornent ce que l'import peut écrire.
            cur.execute("SET ROLE service_role")
            if ecriture:
                cur.execute("SET default_transaction_read_only = off")
        conn.commit()
    except BaseException:
        conn.close()
        raise
    return conn


def _lignes(conn, sql: str, params: tuple = ()) -> list[tuple]:
    with conn.cursor() as cur:
        cur.execute(sql, params)
        return cur.fetchall()


def lire_referentiel(conn) -> regles.Referentiel:
    import yaml

    gammes = _lignes(conn, "SELECT pg_id::int, pg_name, pg_alias, pg_level::text FROM pieces_gamme"
                           " WHERE pg_display::text = '1' ORDER BY pg_id::int")
    par_alias = {alias: pg_id for pg_id, _, alias, _ in gammes}
    expansions = yaml.safe_load(ALIAS_YAML.read_text(encoding="utf-8"))

    def entier(valeur) -> int | None:
        return int(valeur) if valeur is not None and str(valeur).isdigit() else None

    return regles.Referentiel(
        gammes_vendues={pg: nom for pg, nom, _, niveau in gammes if niveau in ("1", "2")},
        gammes_affichees={pg: nom for pg, nom, _, _ in gammes},
        alias_gamme={par_alias[a]: mots for a, mots in expansions.items()
                     if a in par_alias and isinstance(mots, list)},
        marques=dict(_lignes(conn, "SELECT marque_id::int, marque_name FROM auto_marque"
                                   " WHERE marque_display::text IN ('1', '2', '3') ORDER BY marque_id::int")),
        modeles={m: (nom, marque) for m, nom, marque in _lignes(
            conn, "SELECT modele_id::int, modele_name, modele_marque_id::int FROM auto_modele"
                  " WHERE modele_display::text = '1' AND modele_name IS NOT NULL ORDER BY modele_id::int")},
        types=[regles.Type(t, m, regles.energies_du_type(fuel), entier(litre), entier(ps), affiche == "1")
               for t, m, fuel, litre, ps, affiche in _lignes(
                   conn, "SELECT type_id::int, type_modele_id::int, type_fuel, type_liter::text,"
                         " type_power_ps::text, type_display::text FROM auto_type ORDER BY type_id::int")],
        marques_equipement=[n for (n,) in _lignes(
            conn, "SELECT pm_name FROM pieces_marque WHERE pm_name IS NOT NULL ORDER BY pm_name")],
    )


def interpreter_lot(conn, lot: Lot) -> None:
    ref = lire_referentiel(conn)
    textes = sorted({ligne["keyword_normalise"] for e in lot.exports for ligne in e.acceptees})
    modeles_rpc = {texte: modele for texte, modele, _ in _lignes(
        conn, "SELECT input, matched_model, matched_energy FROM public.match_keyword_text_to_vehicle_batch(%s)",
        (textes,))} if textes else {}
    for export in lot.exports:
        pg_id = export.pg_id
        if pg_id not in ref.gammes_affichees:
            raise Refus(f"gamme_inconnue_ou_non_affichee : {pg_id} ({export.chemin})")
        vendus: dict[int, bool] = {}

        def compatibles(type_ids: list[int]) -> list[int]:
            inconnus = [t for t in type_ids if t not in vendus]
            if inconnus:
                oui = {t for (t,) in _lignes(
                    conn, "SELECT t FROM unnest(%s::int[]) AS t WHERE EXISTS (SELECT 1 FROM pieces_relation_type"
                          " WHERE rtp_type_id = t AND rtp_pg_id = %s)", (inconnus, pg_id))}
                vendus.update({t: t in oui for t in inconnus})
            return [t for t in type_ids if vendus[t]]

        export.interpretations = [
            regles.interpreter(ref, pg_id, ligne["keyword_normalise"],
                               modeles_rpc.get(ligne["keyword_normalise"]), compatibles)
            for ligne in export.acceptees]


# ── 3. Plan ──────────────────────────────────────────────────────────────────

def _interpretation(i: regles.Interpretation) -> list:
    return [i.pertinence, i.pertinence_motif, i.vehicule, i.vehicule_motif, i.criteres,
            list(i.modele_ids), list(i.type_ids)]


def empreinte_plan(lot: Lot, avec_mots_cles: bool) -> str:
    """Empreinte de tout ce qui sera écrit, indépendante de l'état de la base."""
    plan = {
        "lot": [lot.commit, lot.fusionne], "contrat": VERSION_CONTRAT, "regles": regles.REGLES_VERSION,
        "avec_mots_cles": avec_mots_cles,
        "exports": [[e.manifest_id, e.chemin, e.commit, e.source_sha256, e.derive_sha256,
                     [_interpretation(i) for i in e.interpretations]] for e in lot.exports],
    }
    return _empreinte(json.dumps(plan, ensure_ascii=False, sort_keys=True, separators=(",", ":")).encode())


@dataclass
class Etat:
    """Ce que la base contient déjà pour un export, et ce que l'import y ajouterait."""

    statut: str  # a_importer, importe, deja_present, conflit
    conflits: list[str] = field(default_factory=list)
    avertissements: list[str] = field(default_factory=list)
    liens: dict[int, int] = field(default_factory=dict)          # ligne source → id __seo_keywords
    liens_ambigus: int = 0
    ecarts_volume: list[str] = field(default_factory=list)
    mots_cles: list[tuple[int, tuple]] = field(default_factory=list)  # ligne source → ligne à insérer


def lire_etat(conn, export: Export) -> Etat:
    existants = _lignes(conn, "SELECT manifest_id, raw_path, source_sha256, derived_sha256, rules_version, id"
                              " FROM __seo_keyword_measure_exports"
                              " WHERE manifest_id = %s OR raw_path = %s OR source_sha256 = %s",
                        (export.manifest_id, export.chemin, export.source_sha256))
    if existants:
        if len(existants) == 1 and existants[0][:3] == (export.manifest_id, export.chemin, export.source_sha256):
            etat = Etat("deja_present")
            if existants[0][3] != export.derive_sha256 or existants[0][4] != regles.REGLES_VERSION:
                etat.avertissements.append("interpretation_perimee : importé avec d'autres règles ou un autre dérivé")
            elif _observations_en_base(conn, existants[0][5]) != _observations(export):
                etat.avertissements.append("interpretation_perimee : le référentiel a changé depuis l'import")
            return etat
        return Etat("conflit", [f"export_different_deja_importe : {m} {c} {s[:12]}"
                                for m, c, s, *_ in existants])
    etat = Etat("a_importer")
    _projeter(conn, export, etat)
    return etat


def _observations(export: Export) -> list[tuple]:
    return [(ligne["ligne"], i.pertinence, i.vehicule, list(i.modele_ids), list(i.type_ids))
            for ligne, i in zip(export.acceptees, export.interpretations, strict=True)]


def _observations_en_base(conn, export_id: int) -> list[tuple]:
    return _lignes(conn, "SELECT source_line, relevance_status, vehicle_status, candidate_modele_ids,"
                         " candidate_type_ids FROM __seo_keyword_observations WHERE export_id = %s"
                         " ORDER BY source_line", (export_id,))


def _projeter(conn, export: Export, etat: Etat) -> None:
    """Liens vers __seo_keywords et mots-clés pertinents qui y manquent."""
    en_base = _lignes(conn, "SELECT id, keyword, gamme, pg_id, volume FROM __seo_keywords WHERE pg_id = %s"
                            " ORDER BY id", (export.pg_id,))
    libelles = {gamme for _, _, gamme, _, _ in en_base}
    if len(libelles) > 1:
        etat.conflits.append(f"libelles_de_gamme_multiples : {', '.join(sorted(libelles))}")
        etat.statut = "conflit"
        return
    libelle = libelles.pop() if libelles else _lignes(
        conn, "SELECT pg_name FROM pieces_gamme WHERE pg_id::int = %s", (export.pg_id,))[0][0]
    par_texte = {mot: (cle, volume) for cle, mot, _, _, volume in en_base}
    par_forme: dict[str, list[tuple[int, int | None]]] = {}
    for cle, mot, _, _, volume in en_base:
        par_forme.setdefault(regles.sans_accents(mot), []).append((cle, volume))
    # Même libellé porté par une ligne d'une autre gamme (ou sans pg_id) : UNIQUE(keyword, gamme).
    etrangers = {mot for (mot,) in _lignes(
        conn, "SELECT keyword FROM __seo_keywords WHERE gamme = %s AND pg_id IS DISTINCT FROM %s",
        (libelle, export.pg_id))}

    for ligne, i in zip(export.acceptees, export.interpretations, strict=True):
        forme, numero = ligne["keyword_normalise"], ligne["ligne"]
        trouve = par_texte.get(ligne["keyword"])
        if trouve is None and len(par_forme.get(forme, [])) == 1:
            trouve = par_forme[forme][0]
        if trouve:
            etat.liens[numero] = trouve[0]
            if ligne["volume"] is not None and trouve[1] != ligne["volume"]:
                etat.ecarts_volume.append(f"{forme} : {trouve[1]} en base, {ligne['volume']} mesuré")
            continue
        if forme in par_forme:
            etat.liens_ambigus += 1
            continue
        if i.pertinence != "pertinent" or "variante_de_ligne" in ligne or ligne["keyword"] in etrangers:
            continue
        etat.mots_cles.append((numero, (
            ligne["keyword"], forme, libelle, "vehicle" if i.vehicule in VEHICULE_RECONNU else "generic",
            None, SOURCE_MOT_CLE, ligne["volume"], export.pg_id,
            i.type_ids[0] if i.vehicule == "unique" else None,
            ligne.get("concurrence"), ligne.get("concurrence_indice"))))


# ── 4. Exécution ─────────────────────────────────────────────────────────────

def _connu(valeur):
    return None if valeur == "inconnu" else valeur


def ecrire_export(conn, lot: Lot, export: Export, plan: str, avec_mots_cles: bool,
                  *, transaction_externe: bool = False) -> Etat:
    """Une transaction par export : tout ou rien. Un second import attend puis constate l'export."""
    from psycopg2.extras import Json, execute_values

    fiche, acceptees = export.fiche, export.acceptees
    with (nullcontext() if transaction_externe else conn), conn.cursor() as cur:
        cur.execute("SET LOCAL lock_timeout = '30s'")
        cur.execute("SET LOCAL statement_timeout = '300s'")
        cur.execute("SELECT pg_advisory_xact_lock(hashtextextended(%s, 0))", (VERROU,))
        etat = lire_etat(conn, export)
        if etat.statut != "a_importer":
            return etat
        colonnes = {
            "manifest_id": export.manifest_id, "raw_path": export.chemin, "raw_commit": export.commit,
            "source_sha256": export.source_sha256, "derived_path": export.derive,
            "derived_sha256": export.derive_sha256, "batch_raw_commit": lot.commit,
            "batch_raw_merged": lot.fusionne, "contract_version": VERSION_CONTRAT,
            "rules_version": regles.REGLES_VERSION, "plan_sha256": plan, "tool": fiche["outil"],
            "period_start": fiche["periode"]["debut"], "period_end": fiche["periode"]["fin"],
            "exported_at": fiche["exporte_le_utc"], "export_timezone": fiche["export_local"]["fuseau"],
            "country": _connu(fiche["pays"]), "language": _connu(fiche["langue"]),
            "seed_keywords": None if _connu(fiche["mots_cles_depart"]) is None else Json(fiche["mots_cles_depart"]),
            "unknown_reasons": Json(fiche.get("motif_inconnu") or {}), "currency": fiche.get("devise"),
            "target_type": "gamme", "target_pg_id": export.pg_id,
            "source_lines": len(export.lignes), "accepted_lines": len(acceptees), "manifest": Json(fiche),
        }
        cur.execute(f"INSERT INTO __seo_keyword_measure_exports ({', '.join(colonnes)})"
                    f" VALUES ({', '.join(['%s'] * len(colonnes))}) RETURNING id", tuple(colonnes.values()))
        export_id = cur.fetchone()[0]

        liens = dict(etat.liens)
        if avec_mots_cles and etat.mots_cles:
            # v_level reste NULL : le défaut de la colonne ('V4') serait une classification.
            ids = execute_values(
                cur, "INSERT INTO __seo_keywords (keyword, keyword_normalized, gamme, type, v_level, source, volume,"
                     " pg_id, type_id, competition, competition_idx) VALUES %s RETURNING id, keyword",
                [valeurs for _, valeurs in etat.mots_cles], page_size=len(etat.mots_cles), fetch=True)
            par_mot = {mot: cle for cle, mot in ids}
            liens.update({numero: par_mot[valeurs[0]] for numero, valeurs in etat.mots_cles})
            # Une variante d'accent suit la ligne de sa forme principale.
            for ligne in acceptees:
                if (premiere := ligne.get("variante_de_ligne")) in liens:
                    liens.setdefault(ligne["ligne"], liens[premiere])

        execute_values(
            cur, "INSERT INTO __seo_keyword_observations (export_id, source_line, keyword, keyword_normalized,"
                 " variant_of_line, volume, volume_status, measures, pg_id, relevance_status, relevance_reason,"
                 " vehicle_status, vehicle_reason, vehicle_criteria, candidate_modele_ids, candidate_type_ids,"
                 " keyword_id) VALUES %s",
            [(export_id, ligne["ligne"], ligne["keyword"], ligne["keyword_normalise"],
              ligne.get("variante_de_ligne"), ligne["volume"], ligne["volume_statut"],
              Json({c: ligne[c] for c in CHAMPS_MESURE if c in ligne}), export.pg_id,
              i.pertinence, i.pertinence_motif, i.vehicule, i.vehicule_motif, Json(i.criteres),
              list(i.modele_ids), list(i.type_ids), liens.get(ligne["ligne"]))
             for ligne, i in zip(acceptees, export.interpretations, strict=True)],
            template="(%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s::bigint[],%s::bigint[],%s)", page_size=1000)
        cur.execute("SELECT count(*) FROM __seo_keyword_observations WHERE export_id = %s", (export_id,))
        if cur.fetchone()[0] != len(acceptees):
            raise RuntimeError(f"compte_inattendu : {export.chemin}")
    etat.statut = "importe"
    return etat


# ── 5. Bilan ─────────────────────────────────────────────────────────────────

def bilan_export(export: Export, etat: Etat) -> dict:
    motifs = Counter((ligne.get("motif") or "").split(":")[0] for ligne in export.lignes)
    neuf = etat.statut in ("a_importer", "importe")
    return {
        "manifest_id": export.manifest_id, "chemin": export.chemin, "commit_raw": export.commit,
        "sha256": export.source_sha256, "derive_sha256": export.derive_sha256, "pg_id": export.pg_id,
        "etat": etat.statut,
        "lignes_lues": len(export.lignes), "normalisees": len(export.acceptees) + motifs["doublon_exact"],
        "acceptees": len(export.acceptees),
        "techniques": sum(motifs[m] for m in ("preambule_horodatage", "preambule_periode", "entete", "ligne_vide")),
        "doublons_exacts": motifs["doublon_exact"],
        "rejetees": sum(ligne["statut"] == "rejetee" for ligne in export.lignes),
        "variantes": export.entete["compteurs"]["variantes"],
        "volumes": dict(Counter(ligne["volume_statut"] for ligne in export.acceptees)),
        "pertinence": dict(Counter(i.pertinence for i in export.interpretations)),
        "vehicules": dict(Counter(i.vehicule for i in export.interpretations)),
        "vehicules_motifs": dict(Counter(i.vehicule_motif for i in export.interpretations if i.vehicule_motif)),
        "en_attente_de_qualification": sum(i.pertinence == "a_qualifier" for i in export.interpretations),
        "observations_nouvelles": len(export.acceptees) if neuf else 0,
        "observations_deja_presentes": len(export.acceptees) if etat.statut == "deja_present" else 0,
        "liens_vers_mots_cles": len(etat.liens), "liens_ambigus": etat.liens_ambigus,
        "mots_cles_absents": len(etat.mots_cles), "mises_a_jour_mots_cles": 0,
        "ecarts_de_volume": len(etat.ecarts_volume), "exemples_ecarts": etat.ecarts_volume[:5],
        "conflits": etat.conflits, "avertissements": etat.avertissements,
    }


def bilan(lot: Lot, etats: list[Etat], plan: str, execute: bool, avec_mots_cles: bool) -> dict:
    exports = [bilan_export(e, s) for e, s in zip(lot.exports, etats, strict=True)]
    sommes = ("lignes_lues", "normalisees", "acceptees", "techniques", "doublons_exacts", "rejetees", "variantes",
              "en_attente_de_qualification", "observations_nouvelles", "observations_deja_presentes",
              "liens_vers_mots_cles", "liens_ambigus", "mots_cles_absents", "mises_a_jour_mots_cles",
              "ecarts_de_volume")
    return {
        "mode": "execution" if execute else "essai_a_blanc", "avec_mots_cles": avec_mots_cles,
        "commit_raw": lot.commit, "commit_raw_fusionne": lot.fusionne, "origin_main_raw": lot.reference,
        "version_contrat": VERSION_CONTRAT, "version_regles": regles.REGLES_VERSION, "plan_empreinte": plan,
        "exports_verifies": len(exports), "exports_en_attente": lot.en_attente,
        "exports_par_etat": dict(Counter(s.statut for s in etats)),
        "totaux": {c: sum(e[c] for e in exports) for c in sommes},
        "pertinence": dict(sum((Counter(e["pertinence"]) for e in exports), Counter())),
        "vehicules": dict(sum((Counter(e["vehicules"]) for e in exports), Counter())),
        "exports": exports,
    }


def afficher(b: dict) -> None:
    print(f"{'EXÉCUTION' if b['mode'] == 'execution' else 'ESSAI À BLANC (aucune écriture)'}"
          f" — commit RAW {b['commit_raw']} ({'fusionné' if b['commit_raw_fusionne'] else 'NON FUSIONNÉ'})")
    for e in b["exports"]:
        print(f"  {e['pg_id']:>5} {e['etat']:<13} lues={e['lignes_lues']} acceptées={e['acceptees']}"
              f" rejetées={e['rejetees']} variantes={e['variantes']} | pertinence={e['pertinence']}"
              f" | liens={e['liens_vers_mots_cles']} mots-clés absents={e['mots_cles_absents']}"
              f" écarts de volume={e['ecarts_de_volume']}")
        for texte in e["conflits"] + e["avertissements"]:
            print(f"        ! {texte}")
    for attente in b["exports_en_attente"]:
        print(f"  EN ATTENTE {attente}")
    print(f"  Totaux : {b['totaux']}")
    print(f"  Véhicules : {b['vehicules']}")
    print(f"PLAN {b['plan_empreinte']}")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n", 1)[0])
    parser.add_argument("--raw-repo", type=Path, required=True, help="dépôt git automecanik-raw")
    parser.add_argument("--raw-commit", required=True, help="commit RAW, 40 caractères")
    parser.add_argument("--export", action="append", metavar="CHEMIN", help="limite le lot (répétable)")
    parser.add_argument("--autoriser-raw-non-fusionne", action="store_true",
                        help="essai d'une proposition RAW vers la base jetable ; EXÉCUTE les contrôles de ce "
                             "commit non fusionné : à relire avant ; tracé dans l'export")
    parser.add_argument("--avec-mots-cles", action="store_true",
                        help="ajoute à __seo_keywords les mots-clés pertinents absents")
    parser.add_argument("--executer", action="store_true", help="écrit (défaut : essai à blanc)")
    parser.add_argument("--plan-empreinte", help="empreinte rendue par l'essai à blanc, exigée pour écrire")
    parser.add_argument("--json", type=Path, help="écrit aussi le bilan complet dans ce fichier")
    args = parser.parse_args(argv)

    import psycopg2

    conn = None
    try:
        if args.executer and not args.plan_empreinte:
            raise Refus("plan_non_relu : lancer l'essai à blanc, puis redonner son empreinte")
        dsn = os.environ.get(VARIABLE_DSN)
        verifier_dsn(dsn)
        lot = lire_lot(args.raw_repo, args.raw_commit, args.autoriser_raw_non_fusionne, args.export)
        conn = connecter(dsn, ecriture=False)
        interpreter_lot(conn, lot)
        plan = empreinte_plan(lot, args.avec_mots_cles)
        if args.executer and args.plan_empreinte != plan:
            raise Refus(f"plan_different : attendu {args.plan_empreinte}, obtenu {plan}")
        etats = [lire_etat(conn, export) for export in lot.exports]
        if args.executer and not any(e.statut == "conflit" for e in etats):
            conn.close()
            conn = connecter(dsn, ecriture=True)
            etats = [ecrire_export(conn, lot, export, plan, args.avec_mots_cles) for export in lot.exports]
        resultat = bilan(lot, etats, plan, args.executer, args.avec_mots_cles)
    except Refus as refus:
        print(f"REFUS {refus}", file=sys.stderr)
        return 2
    except (psycopg2.Error, RuntimeError) as erreur:
        print(f"ERREUR, export en cours annulé (relancer reprend où l'import s'est arrêté) : {erreur}", file=sys.stderr)
        return 3
    finally:
        if conn is not None:
            conn.close()
    afficher(resultat)
    if args.json:
        args.json.write_text(json.dumps(resultat, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    if conflits := sum(e.statut == "conflit" for e in etats):
        print(f"CONFLIT : {conflits} export(s) non importables,"
              f" {sum(e.statut == 'importe' for e in etats)} export(s) écrit(s)", file=sys.stderr)
        return 1
    return 1 if lot.en_attente else 0


if __name__ == "__main__":
    sys.exit(main())
