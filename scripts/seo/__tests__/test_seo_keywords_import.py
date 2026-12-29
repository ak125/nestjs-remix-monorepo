"""Import des mesures SEO (P53) : règles de rattachement, lecture du lot RAW, voies fermées.

Sans base ni dépôt RAW privé : le référentiel est réduit et le dépôt git est fabriqué ici. Les cas
d'écriture se prouvent dans scripts/db/test-seo-keywords-import.sh, hors CI publique.
"""
from __future__ import annotations

import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "scripts" / "seo"))
import import_seo_keywords_raw as imp  # noqa: E402
import seo_keywords_matching as regles  # noqa: E402

ANCIENNES_VOIES_TS = ("scripts/import-keyword-volume.ts", "scripts/import-keyword-json.ts",
                      "scripts/insert-missing-keywords.ts")


# ── Règles de rattachement ───────────────────────────────────────────────────

def _type(type_id: int, modele_id: int, fuel: str, litre: int, ps: int, affiche: bool = True) -> regles.Type:
    return regles.Type(type_id, modele_id, regles.energies_du_type(fuel), litre, ps, affiche)


@pytest.fixture(scope="module")
def ref() -> regles.Referentiel:
    gammes = {402: "Plaquette de frein", 82: "Disque de frein", 1123: "Chaîne de distribution",
              306: "Courroie de distribution", 243: "Bougie de préchauffage", 686: "Bougie d'allumage",
              685: "Faisceau d'allumage", 689: "Bobine d'allumage"}
    return regles.Referentiel(
        gammes_vendues=gammes, gammes_affichees=gammes, alias_gamme={},
        marques={1: "FIAT", 2: "RENAULT"},
        modeles={10: ("PUNTO (188_)", 1), 11: ("PANDA (169_)", 1), 20: ("CLIO III (BR0/1, CR0/1)", 2)},
        types=[_type(100, 10, "Diesel", 130, 70), _type(101, 10, "Diesel", 130, 69), _type(102, 10, "Essence", 120, 60),
               _type(110, 11, "Diesel", 130, 75), _type(200, 20, "Diesel", 150, 86), _type(201, 20, "Essence", 160, 112)],
        marques_equipement=["BOSCH"])


def _lire(ref, pg_id: int, texte: str, rpc: str | None = None, vendus=None) -> regles.Interpretation:
    return regles.interpreter(ref, pg_id, regles.sans_accents(texte), rpc,
                              lambda ids: [t for t in ids if vendus is None or t in vendus])


@pytest.mark.parametrize("pg_id, texte, attendu", [
    (402, "plaquette de frein", "pertinent"),
    (402, "plaquettes de frein bosch", "pertinent"),
    (402, "disque de frein prix", "hors_perimetre"),
    (402, "plaquette de frein moto", "hors_perimetre"),
    (1123, "courroie de distribution", "hors_perimetre"),
    (1123, "chaîne de distribution", "pertinent"),
    (243, "bougie d'allumage", "hors_perimetre"),
    (243, "bougie de pré chauffage", "pertinent"),
    (686, "bougie de préchauffage", "hors_perimetre"),
    (686, "bougie", "a_qualifier"),
    (689, "faisceau d'allumage", "hors_perimetre"),
    (685, "bobine d'allumage", "hors_perimetre"),
])
def test_pertinence_et_confusions_entre_gammes(ref, pg_id, texte, attendu):
    lu = _lire(ref, pg_id, texte)
    assert lu.pertinence == attendu
    assert attendu == "pertinent" or lu.pertinence_motif


def test_motorisation_seule_ne_designe_aucun_vehicule(ref):
    lu = _lire(ref, 1123, "chaine distribution 1.3 multijet")
    assert (lu.vehicule, lu.modele_ids, lu.type_ids) == ("motorisation_seule", (), ())


def test_plusieurs_motorisations_restent_des_candidats(ref):
    lu = _lire(ref, 1123, "chaine distribution punto 1.3 multijet")
    assert (lu.vehicule, lu.type_ids) == ("candidats", (100, 101))


def test_type_unique_exige_une_seule_motorisation_compatible(ref):
    assert _lire(ref, 1123, "chaine distribution clio 3 1.5 dci").type_ids == (200,)
    assert _lire(ref, 1123, "chaine distribution clio 3 1.5 dci").vehicule == "unique"
    refuse = _lire(ref, 1123, "chaine distribution clio 3 1.5 dci", vendus=set())
    assert (refuse.vehicule, refuse.vehicule_motif) == ("incompatible", "aucune_piece_de_la_gamme")
    # La compatibilité ne tranche pas entre deux motorisations que le texte confond.
    assert _lire(ref, 1123, "chaine distribution punto 1.3 multijet", vendus={100}).vehicule == "candidats"


def test_motorisation_absente_et_desaccord_de_la_rpc(ref):
    assert _lire(ref, 1123, "chaine distribution panda 1.9 diesel").vehicule == "incompatible"
    desaccord = _lire(ref, 1123, "chaine distribution clio 3 1.5 dci", rpc="PANDA")
    assert (desaccord.vehicule, desaccord.type_ids) == ("non_resolu", ())


# ── Lot RAW ──────────────────────────────────────────────────────────────────

CHEMIN = "sources/seo-keywords/gammes/402/20261205T135143Z-google-ads-keyword-planner.csv"
DERIVE = "normalized/seo-keywords/gammes/402/20261205T135143Z-google-ads-keyword-planner.jsonl"


class DepotRaw:
    """Petit dépôt RAW : contrôles factices qui passent, un export, inventaires cohérents."""

    def __init__(self, racine: Path) -> None:
        self.racine = racine
        source = "plaquette de frein\t50\n".encode("utf-16")
        sha = hashlib.sha256(source).hexdigest()
        self.fiche = {"manifest_id": "essai-402", "sha256": sha, "cible": {"type": "gamme", "pg_id": 402}}
        lignes = [{"type": "ligne", "ligne": 1, "statut": "acceptee", "keyword": "plaquette de frein"}]
        entete = {"type": "export", "version_contrat": 1, "source": CHEMIN, "octets": len(source),
                  "fiche": self.fiche, "compteurs": {"lignes": 1, "acceptees": 1}}
        self.ecrire(CHEMIN, source)
        self.ecrire(CHEMIN + ".manifest.yaml", json.dumps(self.fiche))
        self.ecrire(DERIVE, "\n".join(json.dumps(x) for x in [entete, *lignes]) + "\n")
        self.ecrire("manifests/checksums.json", json.dumps({"checksums": {CHEMIN: f"sha256:{sha}"}}))
        self.ecrire("manifests/lineage-map.json", json.dumps({"lineage": {"src-essai-402": [DERIVE]}}))
        self.ecrire("manifests/source-inventory.csv",
                    f"path,sha256,manifest_id\n{CHEMIN},sha256:{sha},src-essai-402\n")
        self.ecrire("_scripts/gates.py", "")
        self.ecrire("_scripts/normalize-seo-keywords.py", "")
        self.ecrire("_schemas/vide.json", "{}")
        self.git("init", "-q", "-b", "main")

    def git(self, *args: str) -> str:
        identite = ["-c", "user.name=essai", "-c", "user.email=essai@example.invalid", "-c", "commit.gpgsign=false"]
        return subprocess.run(["git", "-C", str(self.racine), *identite, *args], check=True,
                              capture_output=True, text=True).stdout.strip()

    def ecrire(self, chemin: str, contenu: str | bytes) -> None:
        cible = self.racine / chemin
        cible.parent.mkdir(parents=True, exist_ok=True)
        cible.write_bytes(contenu if isinstance(contenu, bytes) else contenu.encode())

    def commit(self, fusionne: bool = True) -> str:
        self.git("add", "-A")
        self.git("commit", "-q", "-m", "essai")
        sha = self.git("rev-parse", "HEAD")
        if fusionne:
            self.git("update-ref", "refs/remotes/origin/main", sha)
        return sha


@pytest.fixture
def depot(tmp_path) -> DepotRaw:
    return DepotRaw(tmp_path / "raw")


def test_lot_lu_depuis_le_commit_et_non_depuis_le_disque(depot):
    sha = depot.commit()
    depot.ecrire(CHEMIN, b"modifie apres le commit")
    lot = imp.lire_lot(depot.racine, sha, False)
    assert [(e.pg_id, e.commit, e.source_sha256) for e in lot.exports] == [(402, sha, depot.fiche["sha256"])]
    assert lot.fusionne and not lot.en_attente


def test_commit_court_non_fusionne_ou_sans_normaliseur_refuse(depot):
    depot.commit()
    depot.ecrire("note.txt", "x")
    propose = depot.commit(fusionne=False)
    with pytest.raises(imp.Refus, match="commit_raw_invalide"):
        imp.lire_lot(depot.racine, propose[:12], False)
    with pytest.raises(imp.Refus, match="commit_raw_non_fusionne"):
        imp.lire_lot(depot.racine, propose, False)
    assert imp.lire_lot(depot.racine, propose, True).fusionne is False
    (depot.racine / "_scripts/normalize-seo-keywords.py").unlink()
    with pytest.raises(imp.Refus, match="normaliseur_absent"):
        imp.lire_lot(depot.racine, depot.commit(), False)


@pytest.mark.parametrize("script, raison", [("gates.py", "gate_k_en_echec"),
                                            ("normalize-seo-keywords.py", "derives_non_conformes")])
def test_controle_raw_en_echec_refuse(depot, script, raison):
    depot.ecrire(f"_scripts/{script}", "raise SystemExit(1)\n")
    with pytest.raises(imp.Refus, match=raison):
        imp.lire_lot(depot.racine, depot.commit(), False)


@pytest.mark.parametrize("fichier, contenu, controle", [
    (CHEMIN, b"autres octets", "sha_fiche"),
    ("manifests/checksums.json", "{}", "sha_checksums"),
    ("manifests/lineage-map.json", '{"lineage": {}}', "lineage"),
    ("manifests/source-inventory.csv", "path,sha256,manifest_id\n", "manifest_inventaire"),
])
def test_provenance_incoherente_refuse_meme_si_les_controles_raw_passent(depot, fichier, contenu, controle):
    depot.ecrire(fichier, contenu)
    with pytest.raises(imp.Refus, match=controle):
        imp.lire_lot(depot.racine, depot.commit(), False)


def test_empreinte_du_plan_change_avec_ce_qui_serait_ecrit(depot, ref):
    lot = imp.lire_lot(depot.racine, depot.commit(), False)
    lot.exports[0].interpretations = [_lire(ref, 402, "plaquette de frein")]
    plan = imp.empreinte_plan(lot, False)
    assert plan == imp.empreinte_plan(lot, False)
    assert plan != imp.empreinte_plan(lot, True)
    lot.exports[0].interpretations = [_lire(ref, 402, "disque de frein")]
    assert plan != imp.empreinte_plan(lot, False)


# ── Voies fermées ────────────────────────────────────────────────────────────

def test_seul_l_importeur_lit_les_mesures_dans_raw():
    admis = {"scripts/seo/import_seo_keywords_raw.py", "scripts/db/test-seo-keywords-import.sh",
             "scripts/seo/__tests__/test_seo_keywords_import.py"}  # fabrique son propre dépôt d'essai
    suivis = subprocess.run(["git", "-C", str(ROOT), "ls-files", "--cached", "--others", "--exclude-standard", "--",
                             "scripts", "backend/src", "frontend/app", "packages", "workspaces"],
                            check=True, capture_output=True, text=True).stdout.splitlines()
    code = [f for f in suivis if f.endswith((".ts", ".tsx", ".js", ".cjs", ".mjs", ".py", ".sh"))]
    assert "scripts/seo/import_seo_keywords_raw.py" in code
    lecteurs = set()
    for fichier in code:
        chemin = ROOT / fichier
        if not chemin.is_file():
            continue
        texte = chemin.read_text(encoding="utf-8", errors="replace")
        mesures = re.search(r"(sources|normalized)/seo-keywords", texte)
        racine_raw = fichier.startswith("scripts/seo/") and re.search(r"automecanik-raw|AUTOMECANIK_RAW", texte)
        if mesures or racine_raw:
            lecteurs.add(fichier)
    assert lecteurs == admis


@pytest.mark.parametrize("script", ANCIENNES_VOIES_TS)
def test_ancienne_voie_ts_refuse_avant_de_creer_le_client(script):
    texte = (ROOT / script).read_text(encoding="utf-8")
    appels = [m.start() for m in re.finditer(r"^\s*refuserEcritureHorsRaw\(", texte, re.M)]
    clients = [m.start() for m in re.finditer(r"\bcreateClient\(", texte)]
    assert appels and clients and appels[0] < clients[0]


def test_ancienne_voie_python_refuse_sans_dry_run(tmp_path):
    local = tmp_path / "local.csv"
    local.write_text("keyword\n", encoding="utf-8")
    res = subprocess.run([sys.executable, str(ROOT / "scripts/seo/import-gads-kp.py"), str(local), "--pg-id", "402"],
                         capture_output=True, text=True)
    assert res.returncode == 2 and "import_seo_keywords_raw.py" in res.stderr + res.stdout
