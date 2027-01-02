#!/usr/bin/env bash
# Prouve l'import gouverné des mesures SEO (P53) sur une base Postgres jetable : la migration
# 20261213_seo_keyword_measure_provenance.sql (MIGRATION=<chemin> si elle n'est pas encore dans
# backend/supabase/migrations/), l'importeur
# scripts/seo/import_seo_keywords_raw.py et la fermeture des anciennes voies. Les libellés
# [n] renvoient aux 32 cas du mandat JC.
#
# Fixtures : schéma et petit référentiel réels (scripts/db/seo-keywords-import-fixture.sql) ; lot RAW
# complet lu au commit demandé, puis copie temporaire des huit exports de régression pour les altérations.
# Le dépôt RAW est privé : il est lu, jamais modifié, et ce banc ne tourne pas en CI publique.
#
# Environnement : docker (image locale, port 127.0.0.1 seulement), git, python3 + psycopg2 + PyYAML +
# jsonschema, tsx, bubblewrap (bwrap). Le conteneur et le dossier temporaire sont détruits en sortie.
#
# Usage : SEO_RAW_REPO=<dépôt RAW> SEO_RAW_COMMIT=<commit> bash scripts/db/test-seo-keywords-import.sh
#         TSX=<exécutable> et SEO_BENCH_NODE_MODULES=<node_modules> si externes.
#         PGIMAGE pour une autre image.
# Sortie : 0 tout passe, 1 au moins un échec, 2 environnement insuffisant.
set -euo pipefail
# Les exceptions des tests négatifs ne viennent jamais de l'appelant.
unset DSN_FORCE simulation_attendue SEO_IMPORT_DATABASE_URL PGSERVICE PGHOSTADDR
# -C seul ne neutralise pas un dépôt, un index ou une configuration hérités.
for variable_git in "${!GIT_@}"; do unset "$variable_git"; done
export LC_ALL=C.UTF-8 GIT_NO_REPLACE_OBJECTS=1 GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
export GIT_NO_LAZY_FETCH=1 GIT_TERMINAL_PROMPT=0 GIT_ATTR_NOSYSTEM=1

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
IMAGE="${PGIMAGE:-postgres:17-alpine}"
MIGRATION="${MIGRATION:-$ROOT/backend/supabase/migrations/20261213_seo_keyword_measure_provenance.sql}"
RETOUR="${MIGRATION%.sql}.down.sql"
FIXTURE="$ROOT/scripts/db/seo-keywords-import-fixture.sql"
IMPORTEUR="$ROOT/scripts/seo/import_seo_keywords_raw.py"
DOC="$ROOT/docs/seo/import-mesures-seo-raw.md"
TSX="${TSX:-$ROOT/node_modules/.bin/tsx}"
MARQUEUR="automecanik:seo-keywords-import:jetable"

insuffisant() { echo "ENVIRONNEMENT : $1" >&2; exit 2; }
for outil in docker git python3 psql tar cmp realpath bwrap; do command -v "$outil" >/dev/null || insuffisant "$outil absent"; done
docker image inspect "$IMAGE" >/dev/null 2>&1 || insuffisant "image $IMAGE absente (rien n'est téléchargé)"
python3 -c 'import psycopg2, yaml, jsonschema' 2>/dev/null || insuffisant "module python manquant"
[ -f "$MIGRATION" ] && [ -f "$RETOUR" ] || insuffisant "migration ou retour arrière absent : renseigner MIGRATION"
[ -f "$TSX" ] && [ -x "$TSX" ] || insuffisant "tsx absent : renseigner TSX"
tsx_reel="$(realpath -e -- "$TSX")" || insuffisant "chemin TSX"
# Le lanceur peut venir d’une autre installation que les modules de l’application.
# Ne jamais monter le parent arbitraire d’un exécutable externe.
modules_tsx=""
case "$tsx_reel" in
  */node_modules/tsx/dist/cli.mjs) modules_tsx="${tsx_reel%/tsx/dist/cli.mjs}" ;;
esac
modules="${SEO_BENCH_NODE_MODULES:-$ROOT/node_modules}"
if [[ -z ${SEO_BENCH_NODE_MODULES:-} && ! -d $modules && -n $modules_tsx ]]; then
  modules="$modules_tsx"
fi
modules="$(realpath -e -- "$modules")" || insuffisant "renseigner SEO_BENCH_NODE_MODULES"
[[ $modules == */node_modules && -f $modules/dotenv/package.json &&
   -f $modules/@supabase/supabase-js/package.json ]] || insuffisant "modules applicatifs incomplets"
roles="$(realpath -e -- "$modules/@repo/seo-roles")" || insuffisant "paquet @repo/seo-roles absent"
[[ -f $roles/package.json && -d $roles/dist ]] || insuffisant "compiler @repo/seo-roles"
[ -n "${SEO_RAW_REPO:-}" ] && [ -n "${SEO_RAW_COMMIT:-}" ] || insuffisant "SEO_RAW_REPO et SEO_RAW_COMMIT exigés"
[[ $SEO_RAW_COMMIT =~ ^[0-9a-f]{40}$ ]] || insuffisant "SHA complet RAW exigé"
git -C "$SEO_RAW_REPO" cat-file -e "$SEO_RAW_COMMIT^{commit}" || insuffisant "commit RAW introuvable"

# Vérifier l'appartenance sans utiliser le verdict de l'importeur.
controle_reference() {
  local reference refs partiel greffes
  # Un clone superficiel peut présenter le dernier commit disponible comme
  # origine du CSV, même si ses octets sont identiques à ceux d'un parent.
  partiel="$(git -C "$SEO_RAW_REPO" rev-parse --is-shallow-repository)" ||
    insuffisant "profondeur RAW illisible"
  [[ $partiel == false ]] || insuffisant "historique RAW tronqué"
  greffes="$(git -C "$SEO_RAW_REPO" rev-parse --path-format=absolute --git-path info/grafts)" ||
    insuffisant "chemin des greffes RAW illisible"
  [[ $greffes == /* && ! -e $greffes && ! -L $greffes ]] || insuffisant "ascendance RAW modifiée par greffes"
  reference="$(git -C "$SEO_RAW_REPO" rev-parse --verify 'refs/remotes/origin/main^{commit}')" ||
    insuffisant "origin/main RAW inaccessible"
  git -C "$SEO_RAW_REPO" rev-list --count "$SEO_RAW_COMMIT" "$reference" >/dev/null ||
    insuffisant "historique RAW incomplet"
  refs="$(git -C "$SEO_RAW_REPO" for-each-ref --format='%(refname)' --contains="$SEO_RAW_COMMIT" refs/remotes/origin/main)" ||
    insuffisant "ascendance RAW illisible"
  if [[ $refs == refs/remotes/origin/main ]]; then fusion_attendue=1
  elif [[ -z $refs && ${SEO_ALLOW_UNMERGED:-0} == 1 ]]; then fusion_attendue=0
  else insuffisant "commit RAW hors origin/main"; fi
  [[ $(git -C "$SEO_RAW_REPO" rev-parse --verify refs/remotes/origin/main) == "$reference" ]] ||
    insuffisant "référence RAW instable"
  if [[ -n $reference_initiale && $reference != "$reference_initiale" ]]; then
    insuffisant "origin/main RAW a changé en cours de test"
  fi
  reference_initiale="$reference"
}
reference_initiale=""
controle_reference
readonly fusion_initiale="$fusion_attendue"

# Référence indépendante du dépôt fourni. Même contrôle avant les deux extractions
# et sans exception pour SEO_ALLOW_UNMERGED. Toute évolution du code impose une revue.
python3 -I - "$SEO_RAW_REPO" "$SEO_RAW_COMMIT" <<'PY' || insuffisant "contenu RAW non approuvé"
import subprocess
import sys

depot, commit = sys.argv[1:]
def arbre(*args):
    return subprocess.check_output(["git", "--no-replace-objects", "-C", depot, "ls-tree", "-z",
                                    *args]).split(b"\0")[:-1]

attendus = {
    b"040000 tree b336d873deed10f4554d714b6e9ddaf339e5e32e\t_scripts",
    b"040000 tree c8ea392a007e20fa97daed9410350eef88ed32e2\t_schemas",
    b"100644 blob 5b52adebffa8c64f1f573e7e9439930da1869cb6\t.gitattributes",
}
if set(arbre(commit, "--", "_scripts", "_schemas", ".gitattributes",
             "sources/.gitattributes", "normalized/.gitattributes")) != attendus:
    sys.exit("scripts, schémas ou attributs RAW différents de la référence relue")
for entree in arbre("-r", commit, "--", "sources/seo-keywords", "normalized/seo-keywords",
                    "manifests", "_scripts", "_schemas"):
    info, nom = entree.split(b"\t", 1)
    if info.split()[0] not in (b"100644", b"100755") or nom.endswith(b"/.gitattributes"):
        sys.exit("lien, sous-module ou attributs imbriqués dans le périmètre extrait")
PY

CONTENEUR=""
TMP="$(mktemp -d)" || insuffisant "dossier temporaire"
nettoyer() {
  local resultat=$?
  trap - EXIT
  if [[ -n $CONTENEUR ]]; then
    if [[ ! $CONTENEUR =~ ^[0-9a-f]{64}$ ]] || ! docker rm -f "$CONTENEUR" >/dev/null; then
      echo "Échec du retrait du conteneur jetable seo-import-banc-$$, vérifier Docker" >&2
      resultat=1
    fi
  fi
  if ! rm -rf -- "$TMP"; then
    echo "Échec du retrait du dossier temporaire du banc" >&2
    resultat=1
  fi
  if (( resultat == 0 )); then echo "$ok réussis, $ko en échec"; fi
  exit "$resultat"
}
trap nettoyer EXIT

ok=0; ko=0
passe() { ok=$((ok + 1)); echo "  ok  $1"; }
echec() { ko=$((ko + 1)); echo "  KO  $1"; shift; printf '        %s\n' "$@" | head -20; }
egal() { if [ "$2" = "$3" ]; then passe "$1"; else echec "$1" "attendu : $2" "obtenu  : $3"; fi; }

# ── Base jetable ─────────────────────────────────────────────────────────────
# Secret éphémère, hors des arguments de processus et des URL de connexion.
unset PGPASSWORD PGSERVICE PGHOSTADDR
secret="$(python3 -I -c 'import secrets; print(secrets.token_hex(32))')"
[[ $secret =~ ^[0-9a-f]{64}$ ]] || insuffisant "secret du banc"
CONTENEUR="$(POSTGRES_PASSWORD="$secret" docker run -d --rm --name "seo-import-banc-$$" -p 127.0.0.1::5432 --tmpfs /var/lib/postgresql/data \
  -e POSTGRES_PASSWORD -e POSTGRES_HOST_AUTH_METHOD=scram-sha-256 "$IMAGE" -c fsync=off -c full_page_writes=off)" || insuffisant "conteneur"
[[ $CONTENEUR =~ ^[0-9a-f]{64}$ ]] || insuffisant "identifiant du conteneur"
PORT="$(docker port "$CONTENEUR" 5432/tcp | head -1 | sed 's/.*://')"
[[ $PORT =~ ^[0-9]+$ ]] || insuffisant "port jetable introuvable"
export PGPASSFILE="$TMP/pgpass"
(umask 077; printf '127.0.0.1:%s:*:postgres:%s\n' "$PORT" "$secret" >"$PGPASSFILE")
unset secret
url() { echo "postgresql://postgres@127.0.0.1:$PORT/$1"; }
for _ in $(seq 60); do psql "$(url postgres)" -X -w -Atqc 'select 1' >/dev/null 2>&1 && break; sleep 0.5; done
sleep 1
psql "$(url postgres)" -X -w -Atqc 'select 1' >/dev/null || insuffisant "connexion au conteneur"
if PGPASSFILE=/dev/null psql "$(url postgres)" -X -w -Atqc 'select 1' >/dev/null 2>&1; then
  insuffisant "connexion sans mot de passe à la base jetable"
fi
q() { psql "$(url "$1")" -X -Atq -v ON_ERROR_STOP=1 -c "$2" 2>&1; }
fichier() { psql "$(url "$1")" -X -q -v ON_ERROR_STOP=1 -f "$2" >"$TMP/psql.txt" 2>&1; }
base() { q postgres "CREATE DATABASE $1 TEMPLATE modele" && q postgres "COMMENT ON DATABASE $1 IS '$MARQUEUR'"; }
# État des tables et séquences publiques, y compris is_called. Le premier
# nextval peut laisser last_value identique et ne changer aucune ligne.
mesures_modifiees="__seo_keyword_measure_exports __seo_keyword_measure_exports_id_seq __seo_keyword_observations __seo_keyword_observations_id_seq"
tables() {
  psql "$(url "$1")" -X -Atq -v ON_ERROR_STOP=1 <<'SQL' || insuffisant "relevé des tables de $1"
SELECT format('SELECT %L, count(*), md5(coalesce(string_agg(t::text, ''|'' ORDER BY t::text), '''')) FROM public.%I t',
  relname, relname) FROM pg_class WHERE relkind IN ('r', 'm') AND relnamespace = 'public'::regnamespace ORDER BY relname \gexec
SELECT format('SELECT %L, 1, json_build_array(last_value, is_called, log_cnt)::text FROM public.%I',
  relname, relname) FROM pg_class WHERE relkind = 'S' AND relnamespace = 'public'::regnamespace ORDER BY relname \gexec
SQL
}
identiques() {
  if [ -s "$2" ] && [ -s "$3" ] && cmp -s "$2" "$3"; then passe "$1"
  else echec "$1" "relevés différents, vides ou illisibles"; exit 1; fi
}
modifiees() {
  # Un échec de lecture ne doit jamais valoir « aucune modification ».
  python3 -I - "$1" "$2" <<'PY' || echo ERREUR_COMPARAISON
import sys
from pathlib import Path

def releve(path):
    lignes = Path(path).read_text(encoding="utf-8").splitlines()
    tables = {}
    for ligne in lignes:
        nom, compte, empreinte = ligne.split("|")
        if not nom or nom in tables or not compte.isdigit() or not empreinte:
            sys.exit("relevé invalide")
        tables[nom] = (compte, empreinte)
    if not tables:
        sys.exit("relevé vide")
    return tables

avant, apres = map(releve, sys.argv[1:])
if avant.keys() != apres.keys():
    sys.exit("liste de tables différente")
print(" ".join(sorted(n for n in avant if avant[n] != apres[n])))
PY
}
schema() { docker exec "$CONTENEUR" pg_dump -U postgres -s "$1" | grep -vE '^\\(un)?restrict'; }

q postgres "CREATE DATABASE avant" || insuffisant "base avant"
fichier avant "$FIXTURE" || insuffisant "fixture : $(cat "$TMP/psql.txt")"
q postgres "CREATE DATABASE modele TEMPLATE avant" || insuffisant "base modèle"
fichier modele "$MIGRATION" && passe "migration appliquée" || { echec "migration" "$(cat "$TMP/psql.txt")"; exit 1; }
schema modele >"$TMP/schema1"; fichier modele "$MIGRATION"; schema modele >"$TMP/schema2"
identiques "migration rejouée sans effet" "$TMP/schema1" "$TMP/schema2"

# Même lecture stricte pour les plans, les bilans et les JSONL du banc.
cat >"$TMP/lecture_json.py" <<'PYJSON'
import json
import math


def objet(paires):
    resultat = {}
    for cle, valeur in paires:
        if cle in resultat:
            raise ValueError("clé JSON répétée")
        resultat[cle] = valeur
    return resultat


def reel(texte):
    valeur = float(texte)
    if not math.isfinite(valeur):
        raise ValueError("nombre JSON non fini")
    return valeur


def lire_json(texte):
    return json.loads(texte, object_pairs_hook=objet, parse_constant=reel, parse_float=reel)
PYJSON

plan() {
  python3 -I -B - "$TMP/sortie" <<'PYPLAN'
import re, sys
from pathlib import Path
annonces = [s for s in Path(sys.argv[1]).read_text(encoding="utf-8").splitlines()
            if re.match(r"^\s*PLAN\b", s, re.I)]
if len(annonces) != 1 or not re.fullmatch(r"PLAN [a-f0-9]{64}", annonces[0]):
    sys.exit("annonce du plan absente, ambiguë ou invalide")
print(annonces[0][5:])
PYPLAN
}

# Le lot complet vient du vrai commit, sans passer par les variantes du banc.
echo "── Lot RAW complet $SEO_RAW_COMMIT"
base lot || insuffisant "création de la base lot"
options=()
if [[ ${SEO_ALLOW_UNMERGED:-0} == 1 ]]; then options+=(--autoriser-raw-non-fusionne); fi
# Refuser un plan manquant, ambigu ou divergent avant de passer à l'étape suivante.
verifier_plan() {
  python3 -I - "$TMP/$1.json" "${8:-$TMP/sortie}" "${4:-$reference_initiale}" "${5:-$fusion_initiale}" \
    "${6:-$SEO_RAW_COMMIT}" "$2" "$3" "${7:-0}" <<'PY'
import json
import re
import sys
from pathlib import Path

_, bilan, sortie, ref, fusion, commit, plan, mode, mots = sys.argv
import runpy
lire_json = runpy.run_path(str(Path(bilan).with_name("lecture_json.py")))["lire_json"]
resultat = lire_json(Path(bilan).read_text(encoding="utf-8"))
annonces = [s for s in Path(sortie).read_text(encoding="utf-8").splitlines() if re.match(r"^\s*PLAN\b", s, re.I)]
if (not re.fullmatch("[a-f0-9]{64}", plan) or annonces != ["PLAN " + plan]
        or resultat["plan_empreinte"] != plan or resultat["mode"] != mode or resultat["avec_mots_cles"] is not (mots == "1")
        or resultat["origin_main_raw"] != ref or resultat["commit_raw"] != commit
        or resultat["commit_raw_fusionne"] is not (fusion == "1")):
    sys.exit("plan, mode ou référence Git incompatible, arrêt du banc")
PY
}
importer_lot() {
  local bilan="$1"; shift
  controle_reference
  [[ $fusion_initiale == "$fusion_attendue" ]] || insuffisant "ascendance RAW modifiée"
  SEO_IMPORT_DATABASE_URL="$(url lot)" python3 "$IMPORTEUR" --raw-repo "$SEO_RAW_REPO" \
    --raw-commit "$SEO_RAW_COMMIT" "${options[@]}" --json "$TMP/$bilan.json" "$@" >"$TMP/sortie" 2>&1 ||
    { echec "lot complet ($bilan)" "$(tail -5 "$TMP/sortie")"; exit 1; }
}
cat >"$TMP/controle-lot.py" <<'PY'
import csv
import hashlib
import io
import re
import unicodedata
import json
import os
import subprocess
import sys
from collections import Counter
from pathlib import Path

from datetime import date, datetime
from decimal import Decimal

import psycopg2
import yaml

raw, commit, dsn, dossier, reference, fusion_git, plan, phase, outils, *selection = sys.argv[1:]
import runpy
lire_json = runpy.run_path(str(Path(dossier) / "lecture_json.py"))["lire_json"]
sys.path.insert(0, outils)
from types import SimpleNamespace
from import_seo_keywords_raw import interpreter_lot
from seo_keywords_matching import REGLES_VERSION


class FicheUnique(yaml.SafeLoader):
    def construct_mapping(self, node, deep=False):
        self.flatten_mapping(node)
        paires = self.construct_pairs(node, deep=deep)
        valeurs = {}
        for cle, valeur in paires:
            if not isinstance(cle, str) or cle in valeurs:
                raise ValueError("clé de fiche ambiguë")
            valeurs[cle] = valeur
        return valeurs


def git(*args):
    return subprocess.check_output(["git", "-C", raw, *args])


def exiger(condition, message):
    if not condition:
        sys.exit(message)


# Reconstruction depuis les cellules, sans exécuter le normaliseur de RAW.
champs = {
    "Currency": "devise", "Variation sur trois mois": "variation_3_mois",
    "Variation YoY": "variation_annuelle", "Competition": "concurrence",
    "Competition (indexed value)": "concurrence_indice",
    "Top of page bid (low range)": "enchere_basse", "Top of page bid (high range)": "enchere_haute",
    "Ad impression share": "part_impressions_annonces",
    "Organic impression share": "part_impressions_naturelles",
    "Organic average position": "position_naturelle", "In account?": "dans_le_compte",
    "In plan?": "dans_le_plan",
}
mois = "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split()
entier = re.compile(r"[0-9]+|[0-9]{1,3}( [0-9]{3})+")


def indices_mesures(colonnes):
    simples, mensuels = {}, {}
    for i, nom in enumerate(colonnes):
        if nom in ("Keyword", "Avg. monthly searches"):
            continue
        if nom in champs:
            simples[i] = champs[nom]
        else:
            date_mois = re.fullmatch(r"Searches: ([A-Za-z]{3}) ([0-9]{4})", nom)
            exiger(date_mois and date_mois[1] in mois, "colonne CSV inconnue")
            mensuels[i] = f"{date_mois[2]}-{mois.index(date_mois[1])+1:02d}"
    return simples, mensuels


def mesures_csv(cellules, simples, mensuels):
    resultat, par_mois, erreurs = {}, {}, []
    for indices in (simples, mensuels):
        for i, cle in indices.items():
            texte = cellules[i].strip().replace("\u00a0", " ").replace("\u202f", " ")
            if not texte:
                continue
            if indices is mensuels or cle == "concurrence_indice":
                if entier.fullmatch(texte):
                    cible = par_mois if indices is mensuels else resultat
                    cible[cle] = int(texte.replace(" ", ""))
                    continue
            elif cle in ("enchere_basse", "enchere_haute", "position_naturelle"):
                if re.fullmatch(r"-?[0-9]+([.,][0-9]+)?", texte):
                    resultat[cle] = format(Decimal(texte.replace(",", ".")), "f")
                    continue
            else:
                resultat[cle] = texte
                continue
            erreurs.append(f"{cle}={texte}")
    if par_mois:
        resultat["volumes_mensuels"] = par_mois
    if erreurs:
        resultat["champs_illisibles"] = erreurs
    return resultat


def meme_json(a, b):
    # En Python True == 1. Le contrat JSON impose aussi le type.
    return json.dumps(a, sort_keys=True, allow_nan=False) == json.dumps(b, sort_keys=True, allow_nan=False)


def meme_provenance(stocke, attendu):
    # PostgreSQL rend les dates sous forme d’objets Python. Conserver la
    # comparaison des instants, sans convertir les autres champs en texte.
    return len(stocke) == len(attendu) and all(
        type(a) is type(b) and (a == b if isinstance(b, date) else meme_json(a, b))
        for a, b in zip(stocke, attendu, strict=True))


# Un changement de type imbriqué dans le manifeste doit invalider le relevé.
for nombre, booleen in ((1, True), (0, False)):
    temoin = [{"cible": {"ids": [nombre]}}]
    exiger(meme_provenance(temoin, temoin)
           and not meme_provenance([{"cible": {"ids": [booleen]}}], temoin),
           "types JSON confondus dans la provenance")


def verifier_lignes(octets, entete, lignes):
    # Les numéros désignent la première ligne physique de chaque enregistrement CSV.
    enc = "utf-16" if octets.startswith((b"\xff\xfe", b"\xfe\xff")) else "utf-8-sig"
    marque = next((nom for debut, nom in ((b"\xff\xfe", "utf-16-le-bom"), (b"\xfe\xff", "utf-16-be-bom"),
                                          (b"\xef\xbb\xbf", "utf-8-bom")) if octets.startswith(debut)), "utf-8")
    exiger(entete["encodage"] == marque, "encodage du dérivé différent")
    def nettoyer(c):
        return c.strip().replace("\u00a0", " ").replace("\u202f", " ")
    heure, periode, corps = octets.decode(enc).split("\n", 2)
    sep = {"tabulation": "\t", "virgule": ",", "point-virgule": ";"}[entete["separateur"]]
    lecteur = csv.reader(io.StringIO(corps, newline=""), delimiter=sep, strict=True)
    colonnes = [nettoyer(c) for c in next(lecteur)]
    exiger(meme_json(entete["colonnes"], colonnes), "colonnes du dérivé différentes")
    remplies = set()
    exiger(len(colonnes) == len(set(colonnes)), "colonne CSV en double")
    indices = indices_mesures(colonnes)
    premieres, mots = {}, set()
    mot, vol = colonnes.index("Keyword"), colonnes.index("Avg. monthly searches")
    debut = [dict(type="ligne", ligne=1, statut="ignoree", motif="preambule_horodatage", texte=nettoyer(heure)),
             dict(type="ligne", ligne=2, statut="ignoree", motif="preambule_periode", texte=nettoyer(periode)),
             dict(type="ligne", ligne=3, statut="ignoree", motif="entete")]
    exiger(meme_json(lignes[:3], debut), "préambule ou en-tête incohérent")
    numero = lecteur.line_num + 3
    acceptees = []
    for cellules, r in zip(lecteur, lignes[3:], strict=True):
        exiger(r["type"] == "ligne" and type(r["ligne"]) is int and r["ligne"] == numero,
               f"ligne absente, déplacée ou répétée à {numero}")
        numero = lecteur.line_num + 3
        if not any(c.strip() for c in cellules):
            exiger(meme_json(r, dict(type="ligne", ligne=r["ligne"], statut="ignoree", motif="ligne_vide")),
                   "ligne vide non ignorée")
            continue
        exiger(len(cellules) == len(colonnes) and r["statut"] == "acceptee", "ligne CSV non acceptée")
        remplies.update(i for i, cellule in enumerate(cellules) if cellule.strip())
        valeur = cellules[vol].strip().replace("\u00a0", " ").replace("\u202f", " ")
        exiger(not valeur or re.fullmatch(r"[0-9]+|[0-9]{1,3}( [0-9]{3})+", valeur), "volume invalide")
        volume = int(valeur.replace(" ", "")) if valeur else None
        statut = "vide" if volume is None else "zero" if volume == 0 else "mesure"
        texte = unicodedata.normalize("NFC", cellules[mot].strip())
        forme = texte.lower().translate(str.maketrans("‘’‛'-_", "      "))
        forme = "".join(c for c in unicodedata.normalize("NFD", forme) if unicodedata.category(c) != "Mn")
        forme = " ".join(forme.split())
        exiger(forme and texte not in mots, "mot vide ou dupliqué")
        mots.add(texte)
        attendu = dict(type="ligne", ligne=r["ligne"], statut="acceptee", motif=None,
                       keyword=texte, keyword_normalise=forme, volume=volume, volume_statut=statut,
                       **mesures_csv(cellules, *indices))
        if forme in premieres:
            attendu["variante_de_ligne"] = premieres[forme]
        else:
            premieres[forme] = r["ligne"]
        exiger(meme_json(attendu, r), f"mesures CSV différentes à la ligne {r['ligne']}")
        acceptees.append(attendu)
    vides = [c for i, c in enumerate(colonnes) if i not in remplies]
    exiger(meme_json(entete["colonnes_toujours_vides"], vides), "colonnes vides différentes")
    # Calcul à partir des cellules CSV relues, jamais des compteurs JSONL.
    compteurs = dict(lignes=len(lignes), acceptees=len(acceptees), ignorees=len(lignes) - len(acceptees),
                     rejetees=0, volume_mesure=sum(r["volume_statut"] == "mesure" for r in acceptees),
                     volume_zero=sum(r["volume_statut"] == "zero" for r in acceptees),
                     volume_vide=sum(r["volume_statut"] == "vide" for r in acceptees),
                     variantes=len(acceptees) - len(premieres))
    exiger(meme_json(entete["compteurs"], compteurs), "compteurs incohérents")
    return acceptees


sources = {p for p in git("ls-tree", "-r", "--name-only", "-z", commit,
                         "sources/seo-keywords/gammes").decode().split("\0") if p.endswith(".csv")}
exiger(sources, "aucun CSV de gamme")
if phase == "selection":
    exiger(len(selection) in (1, 3) and len(set(selection)) == len(selection)
           and set(selection) <= sources, "sélection de régression invalide")
    sources = set(selection)
else:
    exiger(not selection, "filtre interdit sur le lot complet")
def verifier_bilan(nom, etat):
    fichier_bilan = "bilan.json" if phase in ("selection", "mots") else f"{nom}.json"
    bilan = lire_json((Path(dossier) / fichier_bilan).read_text(encoding="utf-8"))
    mode = "essai_a_blanc" if nom == "simulation" else "execution"
    exiger(meme_json(bilan["version_regles"], REGLES_VERSION) and meme_json(bilan["version_contrat"], 1), "version inattendue")
    exiger(bilan["mode"] == mode and bilan["avec_mots_cles"] is (phase == "mots"), "mode inattendu")
    exiger(bilan["origin_main_raw"] == reference and bilan["commit_raw_fusionne"] is (fusion_git == "1"),
           "ascendance Git incohérente")
    exiger(bilan["commit_raw"] == commit and bilan["plan_empreinte"] == plan, "plan ou commit différent")
    exiger(meme_json(bilan["exports_verifies"], len(sources)) and bilan["exports_en_attente"] == [], "lot incomplet")
    exiger(meme_json(bilan["exports_par_etat"], {etat: len(sources)}), "états inattendus")
    exports = bilan["exports"]
    exiger(len(exports) == len(sources) and {e["chemin"] for e in exports} == sources, "inventaire incomplet")
    for e in exports:
        chemin = e["chemin"]
        attendu = inventaire[chemin]
        exiger(meme_json({k: e[k] for k in attendu}, attendu), f"{nom} : provenance ou compteurs de {chemin}")
        n = attendu["acceptees"]
        exiger(e["etat"] == etat and e["conflits"] == [] and e["avertissements"] == []
               and meme_json(e["mises_a_jour_mots_cles"], 0)
               and meme_json(e["observations_nouvelles"], 0 if nom == "rejeu" else n)
               and meme_json(e["observations_deja_presentes"], n if nom == "rejeu" else 0), f"{nom} : état de {chemin}")
    for k in ("lignes_lues", "normalisees", "acceptees", "techniques", "rejetees", "variantes", "doublons_exacts",
              "observations_nouvelles",
              "observations_deja_presentes", "mises_a_jour_mots_cles"):
        exiger(meme_json(bilan["totaux"][k], sum(e[k] for e in exports)), f"{nom} : total {k}")
    return bilan


# Même contrôle des octets et des lignes avant la première écriture, puis au retour.
inventaire, provenance, lignes_git = {}, {}, {}
for chemin in sorted(sources, key=lambda c: c + ".manifest.yaml"):
    derive = str(Path(chemin.replace("sources/", "normalized/", 1)).with_suffix(".jsonl"))
    octets = git("show", f"{commit}:{chemin}")
    contenu = git("show", f"{commit}:{derive}")
    entete, *lignes = map(lire_json, contenu.decode("utf-8").removesuffix("\n").split("\n"))
    sha = hashlib.sha256(octets).hexdigest()
    pg = int(Path(chemin).parent.name)
    fiche = lire_json(json.dumps(yaml.load(git("show", f"{commit}:{chemin}.manifest.yaml"), Loader=FicheUnique), default=str))
    exiger(entete["type"] == "export" and meme_json(entete["fiche"], fiche) and meme_json(entete["octets"], len(octets))
           and meme_json(entete["version_contrat"], 1) and fiche["cible"]["type"] == "gamme", "fiche Git différente")
    exiger(entete["source"] == chemin and fiche["sha256"] == sha and meme_json(fiche["cible"]["pg_id"], pg), chemin)
    acceptees = verifier_lignes(octets, entete, lignes)
    inventaire[chemin] = dict(manifest_id=fiche["manifest_id"], pg_id=pg, sha256=sha,
        commit_raw=git("log", "-1", "--format=%H", commit, "--", chemin).decode().strip(),
        derive_sha256=hashlib.sha256(contenu).hexdigest(), lignes_lues=len(lignes),
        acceptees=len(acceptees), normalisees=len(acceptees), doublons_exacts=0,
        variantes=sum("variante_de_ligne" in r for r in acceptees), techniques=len(lignes) - len(acceptees), rejetees=0,
        volumes=dict(Counter(r["volume_statut"] for r in acceptees)))
    e = inventaire[chemin]
    exiger(git("show", f"{e['commit_raw']}:{chemin}") == octets, "origine CSV différente")
    lignes_git[chemin] = acceptees
    provenance[chemin] = (
        e["manifest_id"], e["commit_raw"], sha, derive, e["derive_sha256"], commit, fusion_git == "1",
        entete["version_contrat"], plan, fiche["outil"], date.fromisoformat(fiche["periode"]["debut"]),
        date.fromisoformat(fiche["periode"]["fin"]), datetime.fromisoformat(fiche["exporte_le_utc"].replace("Z", "+00:00")),
        fiche["export_local"]["fuseau"], *(None if fiche[k] == "inconnu" else fiche[k]
        for k in ("pays", "langue", "mots_cles_depart")), fiche.get("motif_inconnu") or {}, fiche.get("devise"),
        "gamme", pg, None, len(lignes), len(acceptees), fiche)
total_git = sum(e["acceptees"] for e in inventaire.values())
for variable, valeur in (("SEO_EXPECTED_EXPORTS", len(sources)), ("SEO_EXPECTED_OBSERVATIONS", total_git)):
    if variable in os.environ:
        exiger(valeur == int(os.environ[variable]), f"{variable} différent du lot Git ({valeur})")
def verifier_empreinte(interpretations):
    exports = []
    for chemin, e in inventaire.items():
        valeurs = interpretations[chemin]
        exiger(len(valeurs) == e["acceptees"], "interprétations incomplètes")
        exports.append([e["manifest_id"], chemin, e["commit_raw"], e["sha256"], e["derive_sha256"], valeurs])
        e.update(pertinence=dict(Counter(i[0] for i in valeurs)), vehicules=dict(Counter(i[2] for i in valeurs)),
                 vehicules_motifs=dict(Counter(i[3] for i in valeurs if i[3])),
                 en_attente_de_qualification=sum(i[0] == "a_qualifier" for i in valeurs))
    document = dict(lot=[commit, fusion_git == "1"], contrat=1, regles=REGLES_VERSION,
                    avec_mots_cles=phase == "mots", exports=exports)
    donnees = json.dumps(document, ensure_ascii=False, sort_keys=True, separators=(",", ":")).encode()
    exiger(hashlib.sha256(donnees).hexdigest() == plan, "empreinte recalculée différente")


conn = psycopg2.connect(dsn)
conn.set_session(readonly=True)
cur = conn.cursor()
cur.execute("SET LOCAL ROLE service_role")
if phase in ("simulation", "selection", "mots"):
    # Réutiliser le moteur métier sur les lignes Git, jamais le plan ni les exports de l'importeur.
    lot_git = SimpleNamespace(exports=[SimpleNamespace(pg_id=e["pg_id"], acceptees=lignes_git[c])
                                       for c, e in inventaire.items()])
    interpreter_lot(conn, lot_git)
    verifier_empreinte({c: [[i.pertinence, i.pertinence_motif, i.vehicule, i.vehicule_motif,
                             i.criteres, list(i.modele_ids), list(i.type_ids)] for i in e.interpretations]
                         for c, e in zip(inventaire, lot_git.exports, strict=True)})
    verifier_bilan("simulation", "a_importer")
    print(f"Simulation vérifiée avant écriture : {len(sources)} exports, {total_git} observations")
    sys.exit(0)
exiger(phase in ("import", "rejeu"), "étape inconnue")

interpretations_sql = {}
cur.execute("""SELECT id, raw_path, rules_version, manifest_id, raw_commit, source_sha256,
                      derived_path, derived_sha256, batch_raw_commit, batch_raw_merged, contract_version,
                      plan_sha256, tool, period_start, period_end, exported_at, export_timezone, country,
                      language, seed_keywords, unknown_reasons, currency, target_type, target_pg_id,
                      target_type_ids, source_lines, accepted_lines, manifest
               FROM public.__seo_keyword_measure_exports""")
exports = cur.fetchall()
exiger(len(exports) == len(sources) and {r[1] for r in exports} == sources, "inventaire RAW différent")
volumes = Counter()
# Toutes les colonnes facultatives reconstruites depuis le CSV doivent parvenir
# en base. La liste de l'importeur ne doit jamais décider du résultat attendu.
mesures = (*champs.values(), "volumes_mensuels", "champs_illisibles")
for cle, chemin, version, *stocke in exports:
    # Seul Git détermine le chemin, l'empreinte et les lignes du dérivé attendu.
    exiger(meme_provenance(stocke, provenance[chemin]) and meme_json(version, REGLES_VERSION),
           f"{phase} : provenance SQL différente de Git pour {chemin}")
    attendues = lignes_git[chemin]
    pg = inventaire[chemin]["pg_id"]
    cur.execute("""SELECT source_line, keyword, volume, volume_status, pg_id, keyword_normalized, measures, variant_of_line,
                          relevance_status, relevance_reason, vehicle_status, vehicle_reason,
                          vehicle_criteria, candidate_modele_ids, candidate_type_ids
                   FROM public.__seo_keyword_observations WHERE export_id = %s ORDER BY source_line""", (cle,))
    observations = cur.fetchall()
    exiger(len(observations) == len(attendues), chemin)
    interpretations_sql[chemin] = [o[8:] for o in observations]
    for observation, ligne in zip(observations, attendues, strict=True):
        numero, mot, volume, statut, gamme, forme, valeurs, variante = observation[:8]
        exiger(numero == ligne["ligne"] and gamme == pg == int(Path(chemin).parent.name)
               and mot == ligne["keyword"] and volume == ligne["volume"]
               and statut == ligne["volume_statut"] and forme == ligne["keyword_normalise"]
               and variante == ligne.get("variante_de_ligne")
               and meme_json(valeurs, {k: ligne[k] for k in mesures if k in ligne}), f"{chemin} ligne {numero}")
        volumes[statut] += 1

verifier_empreinte(interpretations_sql)
simulation = verifier_bilan("simulation", "a_importer")
ecriture = verifier_bilan("import", "importe")
if phase == "rejeu":
    rejeu = verifier_bilan("rejeu", "deja_present")
total = sum(volumes.values())
for bilan in (simulation, ecriture):
    exiger(bilan["totaux"]["observations_nouvelles"] == total, "nombre de mesures différent")
if phase == "import":
    sys.exit(0)
exiger(rejeu["totaux"]["observations_nouvelles"] == 0
       and rejeu["totaux"]["observations_deja_presentes"] == total, "doublons au rejeu")
for variable, valeur in (("SEO_EXPECTED_EXPORTS", len(exports)), ("SEO_EXPECTED_OBSERVATIONS", total)):
    if variable in os.environ:
        exiger(valeur == int(os.environ[variable]), f"{variable} différent du lot réel ({valeur})")
print(f"{len(exports)} exports, {total} observations, {dict(volumes)}, plan {plan}")
PY
verifier_lot() {
  python3 -I -B "$TMP/controle-lot.py" "$SEO_RAW_REPO" "$SEO_RAW_COMMIT" "$(url lot)" "$TMP" \
    "$reference_initiale" "$fusion_initiale" "$PLAN_LOT" "$1" "$ROOT/scripts/seo"
}
tables lot >"$TMP/l0" || exit 1
importer_lot simulation
tables lot >"$TMP/l1" || exit 1
identiques "simulation sans écriture" "$TMP/l0" "$TMP/l1"
PLAN_LOT="$(plan)"
[[ $PLAN_LOT =~ ^[0-9a-f]{64}$ ]] || { echec "empreinte du lot absente"; exit 1; }
verifier_plan simulation "$PLAN_LOT" essai_a_blanc
verifier_lot simulation
importer_lot import --executer --plan-empreinte "$PLAN_LOT"
verifier_plan import "$PLAN_LOT" execution
verifier_lot import
tables lot >"$TMP/l2" || exit 1
egal "lot complet, seules les tables de mesures et leurs séquences changent" \
  "$mesures_modifiees" "$(modifiees "$TMP/l1" "$TMP/l2")"
importer_lot rejeu --executer --plan-empreinte "$PLAN_LOT"
verifier_plan rejeu "$PLAN_LOT" execution
tables lot >"$TMP/l3" || exit 1
identiques "rejeu intégral sans modification" "$TMP/l2" "$TMP/l3"

controle_reference
if verifier_lot rejeu
then passe "[29] lot complet vérifié ligne par ligne dans RAW et en base"
else echec "écart sur le lot complet"; exit 1; fi

# ── Dépôt RAW d'essai ────────────────────────────────────────────────────────
RAW="$TMP/raw"; mkdir "$RAW"
# Les scénarios destructifs et les assertions métier portent sur ces huit exports fixes.
# Une nouvelle période de la même gamme reste couverte par le lot complet.
historiques=()
for id_date in 1067/20261205T212303Z 1123/20261205T205900Z 243/20261205T214258Z 402/20261205T135143Z \
               412/20261205T184500Z 685/20261205T215117Z 686/20261205T214743Z 689/20261205T215752Z; do
  csv="sources/seo-keywords/gammes/$id_date-google-ads-keyword-planner.csv"
  historiques+=("$csv" "$csv.manifest.yaml")
done
# La gate K exige aussi les anciens CSV inventoriés à la racine, hors import.
git -C "$SEO_RAW_REPO" archive "$SEO_RAW_COMMIT" "${historiques[@]}" \
  ':(glob)sources/seo-keywords/*.csv' normalized/seo-keywords/.gitkeep manifests _scripts _schemas \
  | tar -x -C "$RAW" || insuffisant "extraction du commit RAW"
g() { git -C "$RAW" -c core.hooksPath=/dev/null -c user.name=banc -c user.email=banc@example.invalid "$@"; }
cat >"$TMP/atelier.py" <<'PY'
"""Fabrique dans le dépôt RAW d'essai les exports altérés dont le banc a besoin."""
import hashlib, subprocess, sys
from pathlib import Path
import yaml

racine, action = Path(sys.argv[1]), sys.argv[2]
KW = racine / "sources/seo-keywords/gammes"


def export(pg):
    return next(iter(sorted((KW / str(pg)).glob("*.csv"))))


def fiche_de(csv):
    return Path(f"{csv}.manifest.yaml")


def lire(csv):
    return yaml.safe_load(fiche_de(csv).read_text(encoding="utf-8"))


def poser(csv, octets, fiche):
    csv.parent.mkdir(parents=True, exist_ok=True)
    csv.write_bytes(octets)
    fiche["sha256"] = hashlib.sha256(octets).hexdigest()
    fiche_de(csv).write_text(yaml.safe_dump(fiche, allow_unicode=True, sort_keys=False), encoding="utf-8")


def inventaires():
    # Les cas négatifs visent le rejet de la source, avant la production du dérivé.
    # Ne jamais conserver le dérivé antérieur ni tolérer une panne de générateur.
    invalide = action in {"sans_fiche", "manifest_id", "sans_motif", "encodage", "entete", "sha_different"}
    if invalide:
        (racine / "normalized" / csv.relative_to(racine / "sources").with_suffix(".jsonl")).unlink()
    scripts = ["regen-manifests.py"]
    if not invalide:
        scripts.append("normalize-seo-keywords.py")
    for script in scripts:
        subprocess.run([sys.executable, "-I", "-B", f"_scripts/{script}", "--fix"],
                       cwd=racine, stdout=subprocess.DEVNULL, check=True)


csv = export(1067)
fiche, octets = lire(csv), csv.read_bytes()
if action == "inventaires":
    pass
elif action == "sans_fiche":
    fiche_de(csv).unlink()
elif action == "sha_different":
    csv.write_bytes(octets + "\n".encode("utf-16-le"))
elif action in ("manifest_id", "sans_motif"):
    if action == "manifest_id":
        fiche["manifest_id"] = fiche["manifest_id"].replace("g1067", "g1068")
    else:
        del fiche["motif_inconnu"]["pays"]
    fiche_de(csv).write_text(yaml.safe_dump(fiche, allow_unicode=True, sort_keys=False), encoding="utf-8")
elif action == "encodage":
    poser(csv, b"\xff\xfe\x00\xd8\x41", fiche)
elif action == "entete":
    poser(csv, octets.decode("utf-16").replace("Keyword\t", "Terme\t", 1).encode("utf-16"), fiche)
elif action == "octets_changes":
    poser(csv, octets.decode("utf-16").replace("\t500\t", "\t5000\t", 1).encode("utf-16"), fiche)
elif action == "gamme_inconnue":
    neuf = KW / "999999" / csv.name
    fiche["cible"]["pg_id"] = 999999
    fiche["manifest_id"] = fiche["manifest_id"].replace("g1067", "g999999")
    poser(neuf, octets, fiche)
    derive = racine / "normalized" / csv.relative_to(racine / "sources").with_suffix(".jsonl")
    for f in (csv, fiche_de(csv), derive):
        f.unlink()
elif action == "periode":
    # Même gamme, période suivante : volumes changés, un volume vide, un zéro, un doublon exact,
    # un doublon aux mesures différentes.
    lignes = octets.decode("utf-16").split("\n")
    lignes[0] = "Keyword Stats 2026-12-12 at 10_00_00"
    lignes[1] = lignes[1].replace("1 novembre 2025 - 31 octobre 2026", "1 décembre 2025 - 30 novembre 2026")
    lignes[2] = lignes[2].replace("Searches: Nov 2025", "Searches: Nov 2026")
    cellules = [ligne.split("\t") for ligne in lignes[3:] if ligne]
    for rang, valeur in enumerate(("5000", "", "0")):
        cellules[rang][2] = valeur
    conflit = list(cellules[4])
    conflit[2] = "50000"
    cellules += [list(cellules[3]), conflit]
    texte = "\n".join(lignes[:3] + ["\t".join(c) for c in cellules]) + "\n"
    fiche.update(manifest_id="seo-kw-g1067-20261212t090000z-google-ads-keyword-planner",
                 exporte_le_utc="2026-12-12T09:00:00Z", depose_le_utc="2026-12-12T10:00:00Z",
                 fichier_origine="Keyword Stats 2026-12-12 at 10_00_00.csv",
                 export_local={"horodatage": "2026-12-12 10:00:00", "fuseau": "Europe/Paris"},
                 periode={"debut": "2025-12-01", "fin": "2026-11-30", "libelle": "1 décembre 2025 - 30 novembre 2026"})
    poser(csv.with_name("20261212T090000Z-google-ads-keyword-planner.csv"), texte.encode("utf-16"), fiche)
else:
    sys.exit(f"action inconnue : {action}")
inventaires()
PY
atelier() { env -i PATH=/usr/bin:/bin LC_ALL=C.UTF-8 HOME="$TMP" python3 -I -B "$TMP/atelier.py" "$RAW" "$1"; }
commit() { g add -A && g commit -q -m "$1" && g rev-parse HEAD; }
g init -q --template= -b main && [[ $(g rev-parse --show-toplevel) == "$(realpath "$RAW")" ]] &&
  [[ $(g rev-parse --absolute-git-dir) == "$(realpath "$RAW/.git")" ]] &&
  atelier inventaires && BASE="$(commit base)" && g update-ref refs/remotes/origin/main "$BASE" \
  || insuffisant "initialisation de la copie de régression"
(cd "$RAW" && env -i PATH=/usr/bin:/bin LC_ALL=C.UTF-8 HOME="$TMP" python3 -I -B _scripts/normalize-seo-keywords.py --check) >"$TMP/normalisation" 2>&1 ||
  { echec "normalisation de la copie de régression" "$(head -5 "$TMP/normalisation")"; exit 1; }
# variante <action> : committe une altération sur une branche à part, rend le commit, revient à la base.
variante() {
  g checkout -q -b "v-$1" "$BASE" && atelier "$1" && commit "$1" && g checkout -q main
}

P1067="$(cd "$RAW" && ls sources/seo-keywords/gammes/1067/*.csv)"
P1123="$(cd "$RAW" && ls sources/seo-keywords/gammes/1123/*.csv)"
P685="$(cd "$RAW" && ls sources/seo-keywords/gammes/685/*.csv)"
PETIT=(--export "$P1067" --export "$P1123" --export "$P685")
# imp <base> <commit> <options…> : sortie dans $TMP/sortie, code dans $code, bilan dans $TMP/bilan.json.
imp() {
  local b="$1" c="$2"; code=0; shift 2; rm -f "$TMP/bilan.json"
  if [[ -v DSN_FORCE ]]; then
    [[ $b == refus ]] || insuffisant "adresse réservée au test de refus"
    for option in "$@"; do
      [[ $option != --executer ]] || insuffisant "écriture interdite avec une adresse de test"
    done
  fi
  SEO_IMPORT_DATABASE_URL="${DSN_FORCE-$(url "$b")}" python3 "$IMPORTEUR" --raw-repo "$RAW" --raw-commit "$c" \
    --json "$TMP/bilan.json" "$@" >"$TMP/sortie" 2>&1 || code=$?
  if [[ $code == 0 || $code == 1 ]]; then
    local mode=essai_a_blanc mots=0 fusion=0 reference attendu=""
    while (( $# )); do
      case "$1" in
        --executer) mode=execution ;;
        --avec-mots-cles) mots=1 ;;
        --plan-empreinte) shift; attendu="$1" ;;
      esac
      shift
    done
    reference="$(g rev-parse refs/remotes/origin/main)" || insuffisant "référence des essais"
    if g merge-base --is-ancestor "$c" "$reference"; then fusion=1
    elif [[ $? != 1 ]]; then insuffisant "ascendance de la variante"; fi
    if [[ $mode == essai_a_blanc ]]; then attendu="$(plan)" || insuffisant "plan de la variante"; fi
    verifier_plan bilan "$attendu" "$mode" "$reference" "$fusion" "$c" "$mots" ||
      insuffisant "plan ou bilan de la variante"
  fi
}
champ() { python3 -I -B -c 'import runpy,sys
from pathlib import Path
p=Path(sys.argv[1])
v=runpy.run_path(str(p.with_name("lecture_json.py")))["lire_json"](p.read_text(encoding="utf-8"))
for c in sys.argv[2].split("."): v=v.get(c, "absent") if isinstance(v, dict) else "absent"
print(v)' "$TMP/bilan.json" "$1" 2>/dev/null || echo "bilan absent"; }
# ecrire <base> <commit> <options…> : essai à blanc, puis exécution du même plan.
ecrire() {
  local p
  imp "$@"
  [[ $code == "${simulation_attendue:-0}" ]] || { echec "simulation" "code $code"; exit 1; }
  p="$(plan)"
  [[ $p =~ ^[0-9a-f]{64}$ ]] || { echec "plan de simulation invalide"; exit 1; }
  imp "$@" --executer --plan-empreinte "$p"
  [[ $code == "${simulation_attendue:-0}" ]] || { echec "exécution" "code $code"; exit 1; }
}
derive_initial="normalized/${P1067#sources/}"
derive_initial="${derive_initial%.csv}.jsonl"
diagnostic_source() {
  # Lire la version conforme de la variante avant restauration du vieux JSONL.
  if [[ $1 == derive_different ]]; then
    g show "$CHANGE:$derive_initial" >"$TMP/derive-modifie" || return 1
  fi
  env -i PATH=/usr/bin:/bin LC_ALL=C.UTF-8 HOME="$TMP" python3 -I -B - \
    "$RAW" "$1" "$P1067" "$derive_initial" "$TMP/attendu-source" <<'PYREF'
from pathlib import Path
import hashlib, json, os, subprocess, sys
raw, motif, source, derive, cible = sys.argv[1:]
import runpy
lire_json = runpy.run_path(str(Path(cible).with_name("lecture_json.py")))["lire_json"]
normalisation = motif in {"derive_orphelin", "derive_different"}
commande = (["_scripts/normalize-seo-keywords.py", "--check"] if normalisation
            else ["_scripts/gates.py", "--gate", "K", "--json"])
controle = subprocess.run([sys.executable, *commande], cwd=raw, text=True, capture_output=True,
                          env=dict(os.environ, HOME=raw, PYTHONDONTWRITEBYTECODE="1"))
detail = (controle.stderr if normalisation else controle.stdout).strip()
cause = (f"ECART {motif}:{derive}" if normalisation else f"seo_keywords_invalid:{source}:{motif}")
if controle.returncode != 1 or cause not in detail or "PLAN " in detail:
    raise SystemExit("code ou diagnostic RAW inattendu")
if normalisation:
    if controle.stderr != cause + "\n":
        raise SystemExit("écart supplémentaire du normaliseur")
    # Reconstituer les huit lignes depuis les octets, sans reprendre les
    # compteurs déclarés par le normaliseur. Le dérivé périmé est exclu.
    fichiers = sorted(Path(raw, "normalized/seo-keywords/gammes").glob("*/*.jsonl"))
    if len(fichiers) != 8 or Path(raw, derive) not in fichiers:
        raise SystemExit("jeu de référence incomplet")
    attendus = []
    for fichier in fichiers:
        chemin = fichier.relative_to(raw).as_posix()
        if chemin == derive:
            if motif == "derive_orphelin":
                continue
            fichier = Path(cible).with_name("derive-modifie")
        contenu = fichier.read_bytes()
        entete, *lignes = [lire_json(ligne) for ligne in contenu.decode("utf-8").removesuffix("\n").split("\n")]
        source_csv = Path(raw, "sources", *Path(chemin).parts[1:]).with_suffix(".csv")
        original = source_csv.read_bytes()
        if (entete["source"] != source_csv.relative_to(raw).as_posix() or not lignes
                or entete["fiche"]["sha256"] != hashlib.sha256(original).hexdigest()
                or entete["octets"] != len(original)):
            raise SystemExit("dérivé mal rattaché")
        compte = {"lignes": len(lignes), "acceptees": 0, "ignorees": 0, "rejetees": 0,
                  "volume_mesure": 0, "volume_zero": 0, "volume_vide": 0, "variantes": 0}
        for ligne in lignes:
            statut = ligne["statut"]
            compte[{"acceptee": "acceptees", "ignoree": "ignorees", "rejetee": "rejetees"}[statut]] += 1
            if statut == "acceptee":
                volume = ligne["volume"]
                if volume is not None and (type(volume) is not int or volume < 0):
                    raise SystemExit("volume non conforme")
                cle = "volume_vide" if volume is None else "volume_zero" if volume == 0 else "volume_mesure"
                compte[cle] += 1
                compte["variantes"] += "variante_de_ligne" in ligne
        if entete["compteurs"] != compte or any(type(x) is not int for x in entete["compteurs"].values()):
            raise SystemExit("compteurs du dérivé inexacts")
        valeurs = " ".join(f"{k}={v}" for k, v in compte.items())
        attendus.append(f"{hashlib.sha256(contenu).hexdigest()[:12]} {chemin} {valeurs}")
    if motif == "derive_orphelin":
        attendus.append(f"EN ATTENTE {source}:entete_non_reconnue")
    if controle.stdout != "".join(ligne + "\n" for ligne in attendus):
        raise SystemExit("empreinte, compteurs ou ordre des dérivés différents")
else:
    if controle.stderr:
        raise SystemExit("erreur parasite de la gate K")
    rapport = lire_json(controle.stdout)
    gate = rapport["gate_results"]["K"]
    suffixe = {"manifest_id_expected": ":seo-kw-g1067-20261205t212303z-google-ads-keyword-planner",
               "metadata:/": "motif_inconnu:'pays' is a required property"}.get(motif, "")
    if (rapport["scope_actually_scanned"] != ["K"] or gate["verdict"] != "FAIL"
            or rapport["blocked_reasons"] != [cause + suffixe]
            or gate["blocked_reasons"] != rapport["blocked_reasons"]):
        raise SystemExit("refus de la gate K différent ou multiple")
raison = "derives_non_conformes" if normalisation else "gate_k_en_echec"
# L'importeur conserve les 1 500 derniers caractères du diagnostic RAW.
Path(cible).write_text(f"REFUS {raison} : {detail[-1500:]}\n", encoding="utf-8")
PYREF
}
refus_source() {
  [[ $code == 2 && ! -e "$TMP/bilan.json" && ! -L "$TMP/bilan.json" ]] || return 1
  python3 - "$TMP/sortie" "$TMP/attendu-source" "$1" <<'PYREFUS'
from pathlib import Path
import re, sys

def lire(chemin):
    message = Path(chemin).read_bytes().decode("utf-8")
    if (sys.argv[3] not in message or "PLAN " in message
            or "plan_different" in message or "plan_non_relu" in message):
        raise SystemExit(1)
    # Seul l'horodatage UTC final du rapport K varie entre deux appels.
    return re.sub(r'(?m)^  "generated_at": "[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z"(?=\n}\n\Z)',
                  '  "generated_at": "UTC"', message)

sys.exit(0 if lire(sys.argv[1]) == lire(sys.argv[2]) else 1)
PYREFUS
}

# Les sources rejetées par la gate ou le normaliseur doivent produire
# exactement le diagnostic de la variante testée, avec ou sans ancien dérivé.
motif_source() {
  case "$1" in
    metadata_sidecar_missing|sha256_mismatch|manifest_id_expected|metadata:/|planner_export_not_decodable|derive_orphelin|derive_different) return 0 ;;
    *) return 1 ;;
  esac
}
diagnostic_refus() {
  local motif="$1" base_cible=""
  [[ $code == 2 && ! -e "$TMP/bilan.json" && ! -L "$TMP/bilan.json" ]] || return 1
  if motif_source "$motif"; then
    refus_source "$motif"
    return
  fi
  if [[ $motif == base_non_jetable ]]; then base_cible="${DSN_FORCE##*/}"; fi
  python3 -I -B - "$TMP/sortie" "$motif" "$2" "${ULTERIEUR:-}" "$PLAN" "$P1067" "$base_cible" "${PLAN_UNIQUE:-}" <<'PYCAUSE'
import re, sys
from pathlib import Path
path, motif, commit, ref, plan, source, base, unique = sys.argv[1:]
message = Path(path).read_bytes().decode("utf-8")
details = {
    "plan_non_relu": "lancer l'essai à blanc, puis redonner son empreinte",
    "commit_raw_non_fusionne": f"{commit} n'est pas dans origin/main ({ref[:12]})",
    "gamme_inconnue_ou_non_affichee": f"999999 ({source.replace('/1067/', '/999999/')})",
    "export_absent_du_lot": "/tmp/local.csv",
    "commit_raw_invalide": "donner les 40 caractères du commit RAW",
    "base_non_designee": "renseigner SEO_IMPORT_DATABASE_URL (aucun .env n'est lu)",
    "base_distante_refusee": "seule une base locale est admise",
    "base_partagee_refusee": "adresse Supabase",
    "dsn_incomplet": "hôte et nom de base exigés",
    "base_non_jetable": f"{base} ne porte pas le marqueur attendu",
}
if motif == "plan_different":
    match = re.fullmatch(r"REFUS plan_different : attendu ([a-f0-9]{64}), obtenu ([a-f0-9]{64})\n", message)
    valide = match and plan != unique and (match[1], match[2]) == (plan, unique)
else:
    valide = message == f"REFUS {motif} : {details[motif]}\n"
sys.exit(0 if valide else 1)
PYCAUSE
}
refus() {
  local lib="$1" motif="$2" b="$3" cas="$4"
  shift 2
  if motif_source "$motif"; then
    g checkout -q --detach "$cas" || insuffisant "variante RAW inaccessible"
    diagnostic_source "$motif" || insuffisant "diagnostic RAW de $lib"
    g checkout -q main || insuffisant "retour à la référence RAW"
  fi
  tables "$b" >"$TMP/r1"
  imp "$@"
  tables "$b" >"$TMP/r2"
  if diagnostic_refus "$motif" "$cas" && [ -s "$TMP/r1" ] && cmp -s "$TMP/r1" "$TMP/r2"; then
    passe "$lib"
  else
    echec "$lib" "code $code, diagnostic attendu $motif, sans plan, bilan ni écriture"
  fi
}

# Témoin isolé, sans toucher au modèle ni aux données à importer.
base sonde
tables sonde >"$TMP/sonde-avant"
q sonde "SELECT nextval('public.__seo_keyword_measure_exports_id_seq')" >/dev/null
tables sonde >"$TMP/sonde-apres"
egal "consommation isolée d’une séquence détectée" "__seo_keyword_measure_exports_id_seq" \
  "$(modifiees "$TMP/sonde-avant" "$TMP/sonde-apres")"

echo "── Premier import, réimport, essai à blanc"
# Vérifier les deux plans sur le même état initial, avant la première
# écriture. Réutiliser le calcul du lot complet sur les chemins demandés.
verifier_selection() {
  local empreinte="$1"
  shift
  [[ $code == 0 && $empreinte =~ ^[0-9a-f]{64}$ ]] || insuffisant "simulation de sélection"
  env -u SEO_EXPECTED_EXPORTS -u SEO_EXPECTED_OBSERVATIONS python3 -I -B "$TMP/controle-lot.py" \
    "$RAW" "$BASE" "$(url simple)" "$TMP" "$BASE" 1 "$empreinte" selection "$ROOT/scripts/seo" "$@" ||
    insuffisant "plan de la sélection incohérent"
}
base simple; tables simple >"$TMP/t0"
imp simple "$BASE" "${PETIT[@]}"; PLAN="$(plan)"; tables simple >"$TMP/t1"
egal "[28] essai à blanc : sortie 0" 0 "$code"
egal "[28] essai à blanc : aucune table modifiée" "" "$(modifiees "$TMP/t0" "$TMP/t1")"
egal "[1] 171 observations proposées" 171 "$(champ totaux.observations_nouvelles)"
verifier_selection "$PLAN" "$P1067" "$P1123" "$P685"
imp simple "$BASE" --export "$P1067"
PLAN_UNIQUE="$(plan)"
verifier_selection "$PLAN_UNIQUE" "$P1067"
[[ $PLAN_UNIQUE != "$PLAN" ]] || insuffisant "plans des deux sélections identiques"
tables simple >"$TMP/t-unique"
identiques "simulation du seul export 1067 sans effet" "$TMP/t0" "$TMP/t-unique"
refus "exécution sans empreinte refusée" plan_non_relu simple "$BASE" "${PETIT[@]}" --executer
refus "plan d'un autre lot refusé" plan_different simple "$BASE" --export "$P1067" --executer --plan-empreinte "$PLAN"
imp simple "$BASE" "${PETIT[@]}" --executer --plan-empreinte "$PLAN"; tables simple >"$TMP/t2"
egal "[1] premier import : sortie 0" 0 "$code"
egal "[1] trois exports, 171 observations" "3 171" "$(q simple 'SELECT (SELECT count(*) FROM __seo_keyword_measure_exports), (SELECT count(*) FROM __seo_keyword_observations)' | tr '|' ' ')"
egal "[25][31][32] seules les tables de mesures et leurs séquences changent" "$mesures_modifiees" "$(modifiees "$TMP/t0" "$TMP/t2")"
imp simple "$BASE" "${PETIT[@]}" --executer --plan-empreinte "$PLAN"; tables simple >"$TMP/t3"
egal "[2] réimport identique : sortie 0" 0 "$code"
egal "[2] réimport : aucune table modifiée (dates et agrégats compris)" "" "$(modifiees "$TMP/t2" "$TMP/t3")"
egal "[2] réimport : 0 nouvelle, 171 déjà présentes" "0 171" "$(champ totaux.observations_nouvelles) $(champ totaux.observations_deja_presentes)"

echo "── Autre commit RAW, autre période, conflit"
(cd "$RAW" && echo "note" >sources/seo-keywords/../../manifests/note-banc.txt); ULTERIEUR="$(commit "commit ultérieur")" || insuffisant "commit ultérieur"
g update-ref refs/remotes/origin/main "$ULTERIEUR"
ecrire simple "$ULTERIEUR" "${PETIT[@]}"; tables simple >"$TMP/t4"
egal "[5] même fichier à un commit ultérieur : rien d'écrit" "0 " "$code $(modifiees "$TMP/t3" "$TMP/t4")"
NEUVE="$(variante periode)" || insuffisant "échec variante NEUVE"
refus "commit RAW hors origin/main refusé sans option" commit_raw_non_fusionne simple "$NEUVE"
P1067B=sources/seo-keywords/gammes/1067/20261212T090000Z-google-ads-keyword-planner.csv
avant="$(q simple "SELECT md5(string_agg(t::text, '|' ORDER BY id)) FROM __seo_keyword_observations t")"
ecrire simple "$NEUVE" --autoriser-raw-non-fusionne --export "$P1067B"
egal "[6] nouvelle période : importée" "0 1" "$code $(champ exports_par_etat.importe)"
egal "[6] observations antérieures intactes" "$avant" "$(q simple "SELECT md5(string_agg(t::text, '|' ORDER BY id)) FROM __seo_keyword_observations t WHERE export_id <= 3")"
N="(SELECT id FROM __seo_keyword_measure_exports WHERE raw_path = '$P1067B')"
egal "[6] la vue rend la période récente, sans somme" 5000 "$(q simple "SELECT v.volume FROM v_seo_keyword_measures_latest v JOIN __seo_keyword_observations o ON o.pg_id = v.pg_id AND o.keyword_normalized = v.keyword_normalized WHERE o.export_id = $N AND o.source_line = 4")"
egal "[6] une seule mesure par gamme, mot-clé et outil" 0 "$(q simple 'SELECT count(*) FROM (SELECT 1 FROM v_seo_keyword_measures_latest GROUP BY pg_id, keyword_normalized, tool HAVING count(*) > 1) x')"
egal "[15] volume vide : NULL, jamais 0" "vide " "$(q simple "SELECT volume_status, volume FROM __seo_keyword_observations WHERE export_id = $N AND source_line = 5" | tr '|' ' ')"
egal "[15] volume zéro : 0" "zero 0" "$(q simple "SELECT volume_status, volume FROM __seo_keyword_observations WHERE export_id = $N AND source_line = 6" | tr '|' ' ')"
egal "[16] doublon exact ignoré, doublon conflictuel rejeté" "1 1" "$(champ totaux.doublons_exacts) $(champ totaux.rejetees)"
egal "[16] variantes accentuées : 4 lignes reliées à leur forme principale" 4 "$(q simple 'SELECT count(*) FROM __seo_keyword_observations v JOIN __seo_keyword_observations p ON p.export_id = v.export_id AND p.source_line = v.variant_of_line AND p.keyword_normalized = v.keyword_normalized AND p.keyword <> v.keyword WHERE v.export_id <= 3')"
CHANGE="$(variante octets_changes)" || insuffisant "échec variante CHANGE"; tables simple >"$TMP/t5"
simulation_attendue=1 ecrire simple "$CHANGE" --autoriser-raw-non-fusionne "${PETIT[@]}"; tables simple >"$TMP/t6"
egal "octets changés sous le même identifiant : conflit, rien d'écrit" "1 1 " "$code $(champ exports_par_etat.conflit) $(modifiees "$TMP/t5" "$TMP/t6")"

base scope
q scope "CREATE OR REPLACE FUNCTION check_agent_write_allowed(p_table text, p_operation text) RETURNS boolean LANGUAGE sql STABLE SET search_path TO 'public' AS \$\$ SELECT p_table <> '__seo_keyword_observations' \$\$"
imp scope "$BASE" "${PETIT[@]}" --executer --plan-empreinte "$PLAN"
egal "périmètre d'écriture des agents respecté : refus, rien d'écrit" "3 0" "$code $(q scope 'SELECT (SELECT count(*) FROM __seo_keyword_measure_exports) + (SELECT count(*) FROM __seo_keyword_observations)')"

echo "── Interruption et concurrence"
base coupe; tables coupe >"$TMP/c0"
q coupe "CREATE FUNCTION panne() RETURNS trigger LANGUAGE plpgsql AS \$\$ BEGIN IF NEW.pg_id = 1123 AND NEW.source_line > 40 THEN RAISE EXCEPTION 'panne simulée'; END IF; RETURN NEW; END \$\$; CREATE TRIGGER panne BEFORE INSERT ON __seo_keyword_observations FOR EACH ROW EXECUTE FUNCTION panne()"
imp coupe "$BASE" "${PETIT[@]}" --executer --plan-empreinte "$PLAN"
egal "[3] panne au milieu du 2e export : sortie 3" 3 "$code"
egal "[3] 1er export complet, 2e absent en entier" "1067:47:47" "$(q coupe "SELECT string_agg(e.target_pg_id || ':' || e.accepted_lines || ':' || (SELECT count(*) FROM __seo_keyword_observations o WHERE o.export_id = e.id), ' ') FROM __seo_keyword_measure_exports e")"
q coupe "DROP TRIGGER panne ON __seo_keyword_observations; CREATE FUNCTION lent() RETURNS trigger LANGUAGE plpgsql AS \$\$ BEGIN PERFORM pg_sleep(4); RETURN NULL; END \$\$; CREATE TRIGGER lent AFTER INSERT ON __seo_keyword_observations FOR EACH STATEMENT EXECUTE FUNCTION lent()"
SEO_IMPORT_DATABASE_URL="$(url coupe)" python3 "$IMPORTEUR" --raw-repo "$RAW" --raw-commit "$BASE" "${PETIT[@]}" --executer --plan-empreinte "$PLAN" >/dev/null 2>&1 &
pid=$!
session_import="datname = current_database() AND application_name = 'import_seo_keywords_raw'"
attente="SELECT pid FROM pg_stat_activity WHERE $session_import AND wait_event = 'PgSleep' AND xact_start IS NOT NULL"
for _ in $(seq 100); do
  serveur="$(q coupe "$attente")" || insuffisant "lecture de la session en écriture"
  [[ $serveur =~ ^[1-9][0-9]*$ ]] && break
  sleep 0.2
done
[[ $serveur =~ ^[1-9][0-9]*$ ]] || insuffisant "aucune transaction unique observée en écriture"
passe "[3] processus surpris pendant l'écriture"
kill -9 "$pid"
interruption=0
wait "$pid" 2>/dev/null || interruption=$?
[[ $interruption == 137 ]] || insuffisant "processus non interrompu par SIGKILL"
# L'arrêt du client ne prouve pas encore la fin de la transaction côté serveur.
for _ in $(seq 50); do
  restantes="$(q coupe "SELECT count(*) FROM pg_stat_activity WHERE pid = $serveur OR ($session_import)")" ||
    insuffisant "lecture des sessions après interruption"
  [[ $restantes == 0 ]] && break
  sleep 0.2
done
[[ $restantes == 0 ]] || insuffisant "transaction d'import encore visible après interruption"
egal "[3] processus tué : aucun export partiel" "1 47" "$(q coupe 'SELECT (SELECT count(*) FROM __seo_keyword_measure_exports), (SELECT count(*) FROM __seo_keyword_observations)' | tr '|' ' ')"
q coupe "DROP TRIGGER lent ON __seo_keyword_observations"
imp coupe "$BASE" "${PETIT[@]}" --executer --plan-empreinte "$PLAN"
egal "[3] reprise : 2 exports ajoutés, 171 observations" "0 2 171" "$code $(champ exports_par_etat.importe) $(q coupe 'SELECT count(*) FROM __seo_keyword_observations')"

base course
q course "CREATE FUNCTION lent() RETURNS trigger LANGUAGE plpgsql AS \$\$ BEGIN PERFORM pg_sleep(0.7); RETURN NULL; END \$\$; CREATE TRIGGER lent AFTER INSERT ON __seo_keyword_measure_exports FOR EACH STATEMENT EXECUTE FUNCTION lent()"
for n in 1 2; do
  ( SEO_IMPORT_DATABASE_URL="$(url course)" python3 "$IMPORTEUR" --raw-repo "$RAW" --raw-commit "$BASE" "${PETIT[@]}" \
      --executer --plan-empreinte "$PLAN" --json "$TMP/course$n.json" >"$TMP/course$n.txt" 2>&1; echo $? >"$TMP/course$n.code" ) &
done
wait
egal "[4] deux imports simultanés : deux sorties 0" "0 0" "$(cat "$TMP/course1.code" "$TMP/course2.code" | paste -sd' ')"
for n in 1 2; do
  verifier_plan "course$n" "$PLAN" execution "$ULTERIEUR" 1 "$BASE" 0 "$TMP/course$n.txt" ||
    insuffisant "plan de l'import simultané $n"
done
egal "[4] chaque export écrit une seule fois" "3 3 171" "$(python3 - "$TMP" <<'PY'
import json, sys
import runpy
from pathlib import Path
lire_json = runpy.run_path(str(Path(sys.argv[1]) / "lecture_json.py"))["lire_json"]
a, b = (lire_json((Path(sys.argv[1]) / f"course{n}.json").read_text(encoding="utf-8")) for n in (1, 2))
etats = [sorted((x["etat"], y["etat"])) for x, y in zip(a["exports"], b["exports"], strict=True)]
print(sum(e == ["deja_present", "importe"] for e in etats), end=" ")
PY
)$(q course 'SELECT (SELECT count(*) FROM __seo_keyword_measure_exports), (SELECT count(*) FROM __seo_keyword_observations)' | tr '|' ' ')"

echo "── Lots RAW refusés"
base refus
CAS="$(variante sans_fiche)" || insuffisant "échec variante sans_fiche"
refus "[8] fiche absente" metadata_sidecar_missing refus "$CAS" --autoriser-raw-non-fusionne
CAS="$(variante sha_different)" || insuffisant "échec variante sha_different"
refus "[9] empreinte différente" sha256_mismatch refus "$CAS" --autoriser-raw-non-fusionne
CAS="$(variante manifest_id)" || insuffisant "échec variante manifest_id"
refus "[10] manifest_id incohérent" manifest_id_expected refus "$CAS" --autoriser-raw-non-fusionne
CAS="$(variante gamme_inconnue)" || insuffisant "échec variante gamme_inconnue"
refus "[11] gamme inexistante" gamme_inconnue_ou_non_affichee refus "$CAS" --autoriser-raw-non-fusionne
CAS="$(variante sans_motif)" || insuffisant "échec variante sans_motif"
refus "[13] inconnu sans motif" 'metadata:/' refus "$CAS" --autoriser-raw-non-fusionne
CAS="$(variante encodage)" || insuffisant "échec variante encodage"
refus "[14] encodage illisible" planner_export_not_decodable refus "$CAS" --autoriser-raw-non-fusionne
ENTETE="$(variante entete)" || insuffisant "échec variante ENTETE"
tables refus >"$TMP/entete-avant"
imp refus "$ENTETE" --autoriser-raw-non-fusionne --export "$P1067"
egal "[14] en-tête inconnu : simulation en attente" "1 essai_a_blanc 1 0" \
  "$code $(champ mode) $(grep -c 'entete_non_reconnue' "$TMP/sortie") $(champ exports_verifies)"
tables refus >"$TMP/entete-simulation"
identiques "[14] simulation sans effet" "$TMP/entete-avant" "$TMP/entete-simulation"
plan_entete="$(plan)"
[[ $plan_entete =~ ^[0-9a-f]{64}$ ]] || insuffisant "empreinte de la variante sans en-tête reconnu"
imp refus "$ENTETE" --autoriser-raw-non-fusionne --export "$P1067" --executer --plan-empreinte "$plan_entete"
egal "[14] en-tête inconnu : aucune observation en exécution" "1 execution 1 0 0" \
  "$code $(champ mode) $(grep -c 'entete_non_reconnue' "$TMP/sortie") $(champ exports_verifies) $(q refus 'SELECT count(*) FROM __seo_keyword_measure_exports')"
tables refus >"$TMP/entete-execution"
identiques "[14] exécution sans effet" "$TMP/entete-avant" "$TMP/entete-execution"
# Rejouer aussi chaque source altérée avec le JSONL du lot initial à sa place.
# Le motif doit précéder la vérification du plan, même en mode écriture.
blob_initial="$(g rev-parse "$BASE:$derive_initial")"
ancien_derive() {
  local variante="$1" motif="$2" cas
  g checkout -q -b "ancien-$variante" "v-$variante"
  g restore --source="$BASE" --staged --worktree -- "$derive_initial"
  cas="$(commit "ancien dérivé de $variante")" || insuffisant "ancien dérivé de $variante"
  g checkout -q main
  [[ $(g rev-parse "$cas:$derive_initial") == "$blob_initial" ]] || insuffisant "dérivé non conservé"
  # Aucun plan ne doit pouvoir être produit pour ce lot. Vérifier le refus
  # sans empreinte puis avec une sentinelle qui ne provient d'aucun autre lot.
  local -a lot=(refus "$cas" --autoriser-raw-non-fusionne --export "$P1067")
  local sentinelle
  printf -v sentinelle '%064d' 0
  refus "[14] simulation avec ancien dérivé et $variante" "$motif" "${lot[@]}"
  refus_source "$motif" || { echec "[14] simulation ambiguë avec $variante"; return; }
  refus "[14] exécution avec ancien dérivé et $variante" "$motif" "${lot[@]}" \
    --executer --plan-empreinte "$sentinelle"
  if refus_source "$motif"; then
    passe "[14] même refus avant contrôle du plan avec $variante"
  else
    echec "[14] refus ambigu ou différent avec $variante"
  fi
}
ancien_derive sans_fiche metadata_sidecar_missing
ancien_derive sha_different sha256_mismatch
ancien_derive manifest_id manifest_id_expected
ancien_derive sans_motif 'metadata:/'
ancien_derive encodage planner_export_not_decodable
ancien_derive entete derive_orphelin
ancien_derive octets_changes derive_different

refus "CSV local sans rattachement RAW" export_absent_du_lot refus "$ULTERIEUR" --export /tmp/local.csv
refus "commit RAW abrégé" commit_raw_invalide refus "${BASE:0:12}"

echo "── Base cible"
cible() { local lib="$1" motif="$2"; DSN_FORCE="$3" refus "$lib" "$motif" refus "$BASE" "${PETIT[@]}"; }
cible "[27] base non désignée" base_non_designee ""
cible "[27] hôte distant" base_distante_refusee "host=db.example.invalid port=5432 user=u password=motdepasse dbname=postgres"
egal "[27] le mot de passe n'est pas affiché" 0 "$(grep -c motdepasse "$TMP/sortie")"
cible "[27] adresse Supabase" base_partagee_refusee "postgresql://u@aws-0-eu-west-3.pooler.supabase.com:6543/postgres"
cible "[27] hôte implicite" dsn_incomplet "dbname=refus"
cible "[27] base locale sans marqueur (tunnel)" base_non_jetable "$(url avant)"
q postgres "CREATE ROLE supabase_admin"
cible "[27] base Supabase derrière un hôte local" base_non_jetable "$(url refus)"
q postgres "DROP ROLE supabase_admin"

echo "── Régression des huit exports historiques"
base tout; tables tout >"$TMP/a0"; niveaux="$(q tout "SELECT md5(string_agg(id || coalesce(v_level, '-'), '|' ORDER BY id)) FROM __seo_keywords")"
ecrire tout "$BASE"; tables tout >"$TMP/a1"
egal "huit exports, 5 318 observations" "0 8 5318" "$code $(champ exports_verifies) $(champ totaux.observations_nouvelles)"
egal "[24][25][31][32] V-Level, agrégats, référentiel et __seo_keywords inchangés" "$mesures_modifiees" "$(modifiees "$TMP/a0" "$TMP/a1")"
egal "[12] inconnus gardés NULL avec motif, jamais FR ou fr" 8 "$(q tout "SELECT count(*) FROM __seo_keyword_measure_exports WHERE country IS NULL AND language IS NULL AND seed_keywords IS NULL AND unknown_reasons ?& array['pays', 'langue', 'mots_cles_depart']")"
# lu <pg_id> <mot-clé normalisé> : pertinence, motif, statut véhicule, motif, nombre de motorisations.
lu() { q tout "SELECT concat_ws(' ', relevance_status, coalesce(relevance_reason, '-'), vehicle_status, coalesce(vehicle_reason, '-'), cardinality(candidate_type_ids)) FROM __seo_keyword_observations WHERE pg_id = $1 AND keyword_normalized = '$2' ORDER BY source_line LIMIT 1"; }
egal "[7] même demande dans deux gammes : deux observations" "243 686" "$(q tout "SELECT string_agg(DISTINCT pg_id::text, ' ') FROM __seo_keyword_observations WHERE keyword_normalized = 'bougie beru'")"
egal "[17] disque chez les plaquettes" "hors_perimetre autre_gamme:82 generique - 0" "$(lu 402 'disque frein prix')"
egal "[17] plaquette et disque : à qualifier" "a_qualifier autre_gamme:82 generique - 0" "$(lu 402 'plaquette et disque de frein')"
egal "[17] préchauffage chez l'allumage" "hors_perimetre autre_gamme:243" "$(lu 686 'bougie de prechauffage defectueuse' | cut -d' ' -f1,2)"
egal "[17] bobine chez le faisceau" "a_qualifier autre_gamme:689 generique - 0" "$(lu 685 'faisceau bobine d allumage')"
egal "[18] moto" "hors_perimetre hors_auto:yamaha generique - 0" "$(lu 689 'bobine allumage yamaha')"
egal "[19] véhicule unique prouvé" "unique {76376}" "$(q tout "SELECT vehicle_status, candidate_type_ids FROM __seo_keyword_observations WHERE keyword_normalized = 'bougie 208 1.2 puretech 110'" | tr '|' ' ')"
egal "[20][23] 1.3 Multijet Doblò : 16 candidats, aucun choisi" "pertinent - candidats - 16" "$(lu 1123 'chaine de distribution fiat doblo 1.3 multijet')"
egal "[23] 1.3 Multijet seul : motorisation sans véhicule" "pertinent - motorisation_seule - 0" "$(lu 1123 '1.3 multijet chaine distribution')"
# 10 motorisations diesel de la 206 dans le petit référentiel (11 en base partagée, avec la 206+).
egal "[21] motorisation incompatible avec la gamme" "a_qualifier terme_incomplet:allumage incompatible aucune_piece_de_la_gamme 10" "$(lu 686 'bougie 206 diesel')"
egal "[22] énergies contradictoires : non résolu" "pertinent - non_resolu energies_contradictoires 0" "$(lu 686 'bougie d allumage diesel ou essence')"
egal "[22] désaccord avec la RPC : non résolu" "pertinent - non_resolu modele_rpc_different 0" "$(lu 243 'bougie prechauffage scenic 2 1.9 dci 120cv')"
egal "[19] « unique » a toujours une motorisation affichée et vendue" 0 "$(q tout "SELECT count(*) FROM __seo_keyword_observations o WHERE vehicle_status = 'unique' AND NOT EXISTS (SELECT 1 FROM auto_type t JOIN pieces_relation_type r ON r.rtp_type_id = t.type_id::int AND r.rtp_pg_id = o.pg_id WHERE t.type_id::bigint = o.candidate_type_ids[1] AND t.type_display = '1')")"
egal "[29] chaque observation relue dans les octets RAW" "8 exports 5318 lignes 0 écart" "$(python3 - "$RAW" "$(url tout)" <<'PY'
import csv, hashlib, io, subprocess, sys
import psycopg2
raw, dsn = sys.argv[1:]
cur = psycopg2.connect(dsn).cursor()
cur.execute("SELECT id, raw_commit, raw_path, source_sha256, accepted_lines FROM __seo_keyword_measure_exports")
exports, lignes, ecarts = cur.fetchall(), 0, 0
for cle, commit, chemin, sha, attendu in exports:
    octets = subprocess.run(["git", "-C", raw, "show", f"{commit}:{chemin}"], capture_output=True, check=True).stdout
    ecarts += hashlib.sha256(octets).hexdigest() != sha
    texte = octets.decode("utf-16").split("\n")
    cur.execute("SELECT source_line, keyword, volume FROM __seo_keyword_observations WHERE export_id = %s", (cle,))
    trouvees = cur.fetchall()
    ecarts += len(trouvees) != attendu
    for numero, mot, volume in trouvees:
        cellules = next(csv.reader(io.StringIO(texte[numero - 1]), delimiter="\t"))
        lignes += 1
        ecarts += cellules[0] != mot or cellules[2] != ("" if volume is None else str(volume))
print(f"{len(exports)} exports {lignes} lignes {ecarts} écart")
PY
)"

echo "── Option --avec-mots-cles"
base mots; tables mots >"$TMP/m0"
anciennes="SELECT md5(string_agg(t::text, '|' ORDER BY id)) FROM __seo_keywords t WHERE id <= (SELECT 72533)"
a1="$(q mots "$anciennes")"; maxi="$(q mots 'SELECT max(id) FROM __seo_keywords')"
imp mots "$BASE" --avec-mots-cles
[[ $code == 0 ]] || insuffisant "simulation avec mots-clés"
plan_mots="$(plan)"
readonly plan_mots
env -u SEO_EXPECTED_EXPORTS -u SEO_EXPECTED_OBSERVATIONS python3 -I -B "$TMP/controle-lot.py" \
  "$RAW" "$BASE" "$(url mots)" "$TMP" "$ULTERIEUR" 1 "$plan_mots" mots "$ROOT/scripts/seo" ||
  insuffisant "plan avec mots-clés incohérent"
tables mots >"$TMP/m-simulation"
identiques "simulation avec mots-clés sans effet" "$TMP/m0" "$TMP/m-simulation"
executer_mots() {
  imp mots "$BASE" --avec-mots-cles --executer --plan-empreinte "$plan_mots"
  [[ $code == 0 ]] || insuffisant "exécution avec mots-clés"
  [[ $(q mots "SELECT count(*) FROM public.__seo_keyword_measure_exports WHERE plan_sha256 = '$plan_mots'") == 8 &&
     $(q mots "SELECT count(*) FROM public.__seo_keyword_measure_exports") == 8 ]] ||
    insuffisant "plan des huit exports différent en base"
}
executer_mots
tables mots >"$TMP/m1"
egal "mots-clés ajoutés dans la seule table prévue" "$mesures_modifiees __seo_keywords __seo_keywords_id_seq gamme_aggregates" "$(modifiees "$TMP/m0" "$TMP/m1")"
egal "[24] lignes existantes et niveaux intacts" "72533 $a1" "$maxi $(q mots "$anciennes")"
egal "[24] aucun niveau V donné aux nouvelles lignes" 0 "$(q mots "SELECT count(*) FROM __seo_keywords WHERE id > $maxi AND v_level IS NOT NULL")"
egal "type_id posé seulement depuis un véhicule unique" 0 "$(q mots "SELECT count(*) FROM __seo_keywords k WHERE id > $maxi AND type_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM __seo_keyword_observations o WHERE o.keyword_id = k.id AND o.vehicle_status = 'unique' AND o.candidate_type_ids[1] = k.type_id)")"
egal "aucun mot-clé douteux ou hors périmètre ajouté" 0 "$(q mots "SELECT count(*) FROM __seo_keywords k JOIN __seo_keyword_observations o ON o.keyword_id = k.id WHERE k.id > $maxi AND o.relevance_status <> 'pertinent'")"
executer_mots
tables mots >"$TMP/m2"
egal "[2] réimport avec mots-clés : aucune table modifiée" "0 " "$code $(modifiees "$TMP/m1" "$TMP/m2")"

echo "── Droits, garde et retour arrière"
interdit() {
  local lib="$1"
  shift
  if python3 -I -B - "$(url mots)" "$MARQUEUR" "$@" <<'PYDROITS'
import sys
from contextlib import closing
import psycopg2
from psycopg2 import errorcodes, sql

dsn, marque, role, objet, requete = sys.argv[1:]
operation = requete.split()[0]
nature = "view" if objet == "v_seo_keyword_measures_latest" else "table"
if role == "postgres":
    code = errorcodes.RESTRICT_VIOLATION
    message = f"{operation} refusé sur {objet} : une mesure importée ne se réécrit pas"
else:
    code = errorcodes.INSUFFICIENT_PRIVILEGE
    message = f"permission denied for {nature} {objet}"

with closing(psycopg2.connect(dsn)) as connexion, connexion.cursor() as cur:
    cur.execute("SELECT current_database(), session_user, shobj_description(oid, 'pg_database') "
                "FROM pg_database WHERE datname=current_database()")
    if cur.fetchone() != ("mots", "postgres", marque):
        sys.exit("base jetable ou session incorrecte")
    # Les erreurs d'identité et de consultation des droits ne sont jamais
    # interceptées comme preuve de refus sur la relation.
    cur.execute(sql.SQL("SET LOCAL ROLE {}").format(sql.Identifier(role)))
    cur.execute("SELECT current_user, has_schema_privilege(current_user, 'public', 'USAGE')")
    if cur.fetchone() != (role, True):
        sys.exit("rôle ou accès au schéma incorrect")
    if role != "postgres":
        if operation == "UPDATE":
            cur.execute("SELECT has_column_privilege(current_user, %s, 'volume', 'UPDATE')", ("public." + objet,))
        else:
            cur.execute("SELECT has_any_column_privilege(current_user, %s, 'SELECT')", ("public." + objet,))
        if cur.fetchone() != (False,):
            sys.exit("droit inattendu sur la relation")
    try:
        cur.execute(requete)
    except psycopg2.Error as erreur:
        if erreur.pgcode != code or erreur.diag.message_primary != message:
            raise
    else:
        sys.exit("requête acceptée")
    finally:
        connexion.rollback()
PYDROITS
  then passe "$lib"
  else echec "$lib" "identité, droit ou refus attendu non prouvé"; fi
}
interdit "anon ne lit pas les mesures" anon __seo_keyword_observations "SELECT count(*) FROM public.__seo_keyword_observations"
interdit "authenticated ne lit pas la vue" authenticated v_seo_keyword_measures_latest "SELECT count(*) FROM public.v_seo_keyword_measures_latest"
interdit "service_role ne réécrit pas un volume" service_role __seo_keyword_observations "UPDATE public.__seo_keyword_observations SET volume = 1"
interdit "même le propriétaire ne réécrit pas un volume" postgres __seo_keyword_observations "UPDATE public.__seo_keyword_observations SET volume = 1, volume_status = 'mesure'"
interdit "suppression refusée" postgres __seo_keyword_measure_exports "DELETE FROM public.__seo_keyword_measure_exports"
interdit "vidage refusé" postgres __seo_keyword_observations "TRUNCATE public.__seo_keyword_observations"
awk '/^## Retour arrière/{s=1} s && /^```sql/{p=1; next} p && /^```/{exit} p' "$DOC" >"$TMP/retrait.sql"
[[ -s "$TMP/retrait.sql" ]] || insuffisant "script de retrait vide"
fichier mots "$TMP/retrait.sql" || { echec "[26] retrait" "$(cat "$TMP/psql.txt")"; exit 1; }
tables mots >"$TMP/m3"
# Ne jamais comparer deux diagnostics identiques ou deux relevés absents.
grep -E '^__seo_keywords\|[0-9]+\|[0-9a-f]{32}$' "$TMP/m0" >"$TMP/kw-avant" ||
  insuffisant "relevé initial des mots-clés"
grep -E '^__seo_keywords\|[0-9]+\|[0-9a-f]{32}$' "$TMP/m3" >"$TMP/kw-apres" ||
  insuffisant "relevé final des mots-clés"
identiques "[26] mots-clés ajoutés retirés, __seo_keywords comme avant" "$TMP/kw-avant" "$TMP/kw-apres"
compteurs="SELECT json_build_array(ga_pg_id, v2_count, v3_count, v4_count, v5_count, keyword_total)
           FROM gamme_aggregates ORDER BY ga_pg_id"
q avant "$compteurs" >"$TMP/ag-avant" || insuffisant "compteurs initiaux"
q mots "$compteurs" >"$TMP/ag-apres" || insuffisant "compteurs après retrait"
identiques "[26] compteurs d'agrégats comme avant" "$TMP/ag-avant" "$TMP/ag-apres"
fichier mots "$RETOUR" || echec "[26] .down.sql" "$(cat "$TMP/psql.txt")"
schema avant >"$TMP/schema-avant" || insuffisant "lecture du schéma initial"
schema mots >"$TMP/schema-mots" || insuffisant "lecture du schéma restauré"
identiques "[26] .down.sql : schéma d'origine" "$TMP/schema-avant" "$TMP/schema-mots"
fichier mots "$MIGRATION"; ecrire mots "$BASE"
egal "[26] migration puis import rejoués après retour arrière" "0 5318" "$code $(champ totaux.observations_nouvelles)"

echo "── Anciennes voies"
# Le script Python lit un chemin absolu de DEV. Ne monter ni /opt, ni le dépôt,
# ni les dossiers de configuration. Aucun repli sur une exécution directe.
echo "Keyword,Volume" >"$TMP/local.csv"
# Ne pas exposer /usr en entier, notamment les installations locales.
# Résoudre les répertoires avec le Python système utilisé dans la bulle.
multiarch="$(/usr/bin/python3 -I -S -c 'import sysconfig; print(sysconfig.get_config_var("MULTIARCH"))')" ||
  insuffisant "architecture des bibliothèques"
stdlib="$(/usr/bin/python3 -I -S -c 'import sysconfig; print(sysconfig.get_path("stdlib"))')" ||
  insuffisant "bibliothèque standard Python"
[[ $multiarch =~ ^[a-zA-Z0-9_-]+$ && $stdlib =~ ^/usr/lib/python3[.][0-9]+$ ]] ||
  insuffisant "chemins système non reconnus"
isolation=(bwrap --unshare-all --die-with-parent --new-session --clearenv
  --symlink usr/bin /bin --symlink usr/lib /lib --symlink usr/lib64 /lib64
  --ro-bind "/usr/lib/$multiarch" "/usr/lib/$multiarch" --ro-bind-try /usr/lib64 /usr/lib64
  --ro-bind /usr/bin/sh /usr/bin/sh --ro-bind /usr/bin/bash /usr/bin/bash
  --ro-bind /usr/bin/env /usr/bin/env
  --proc /proc --dev /dev --tmpfs /tmp --setenv PATH /usr/bin:/bin --setenv HOME /tmp
  --ro-bind "$TMP/local.csv" /banc/local.csv --chdir /banc)
"${isolation[@]}" /bin/sh -c 'test ! -e /usr/local && test ! -e /usr/bin/ls && test ! -e /opt' ||
  insuffisant "isolation des chemins système"
typescript=(--ro-bind /usr/bin/node /usr/bin/node --ro-bind "$modules" /banc/node_modules
  --ro-bind "$roles/dist" /banc/packages/seo-roles/dist
  --ro-bind "$roles/package.json" /banc/packages/seo-roles/package.json
  --ro-bind "$ROOT/scripts/seo/refus-import-hors-raw.ts" /banc/scripts/seo/refus-import-hors-raw.ts)
if [[ -n $modules_tsx ]]; then
  # Garder la résolution des dépendances du CLI npm, y compris hors du projet.
  if [[ $modules_tsx == "$modules" ]]; then
    lanceur=/banc/node_modules/tsx/dist/cli.mjs
  else
    typescript+=(--ro-bind "$modules_tsx" /outils/node_modules)
    lanceur=/outils/node_modules/tsx/dist/cli.mjs
  fi
else
  # Lanceur autonome. Garder son nom et son extension sans exposer ses voisins.
  lanceur="/banc/outils/${tsx_reel##*/}"
  typescript+=(--ro-bind "$tsx_reel" "$lanceur" --setenv PATH /banc/node_modules/.bin:/usr/bin:/bin)
fi
ancienne() {
  local script="$1" code=0
  shift
  local -a commande
  if [[ $script == *.ts ]]; then
    commande=("${typescript[@]}" "$lanceur")
  else
    commande=(--ro-bind /usr/bin/python3 /usr/bin/python3 --ro-bind "$stdlib" "$stdlib"
      /usr/bin/python3 -I -B -S)
  fi
  "${isolation[@]}" --ro-bind "$ROOT/scripts/$script" "/banc/scripts/$script" \
    "${commande[@]}" "/banc/scripts/$script" /banc/local.csv "$@" >"$TMP/sortie" 2>"$TMP/erreur" || code=$?
  if [[ $code == 2 ]] && python3 -I -B - "$TMP/sortie" "$TMP/erreur" "${script##*/}" <<'PYANCIEN'
from pathlib import Path
import sys
sortie, erreur, script = sys.argv[1:]
attendu = (
    f"REFUS {script} : écriture fermée (P53). Un fichier local n'a pas de provenance RAW.\n"
    "Point d'entrée : python3 scripts/seo/import_seo_keywords_raw.py --help\n"
    "Mode d'emploi : docs/seo/import-mesures-seo-raw.md\n"
    "Seul --dry-run reste disponible ici.\n"
)
sys.exit(0 if Path(sortie).read_bytes() == b"" and Path(erreur).read_bytes() == attendu.encode("utf-8") else 1)
PYANCIEN
  then
    passe "[30] $script refuse d'écrire"
  else echec "[30] $script, refus non prouvé en isolation" "code $code"; fi
}
ancienne import-keyword-volume.ts 402
ancienne import-keyword-json.ts 402
ancienne insert-missing-keywords.ts 402
ancienne seo/import-gads-kp.py --pg-id 402

if (( ko )); then echo "$ok réussis, $ko en échec"; exit 1; fi
