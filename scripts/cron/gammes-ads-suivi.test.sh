#!/usr/bin/env bash
# Test de gammes-ads-suivi.sh : le vrai scripts/ops/gammes-ads-suivi.mjs tourne derrière un faux
# gh (PATH) qui sert un état figé et note chaque écriture. Aucun appel réseau.
#
# Cas : toutes les gammes ont leur ligne (ok) ; une gamme manque, essai à blanc (rien d'écrit,
# aucun état) ; une gamme manque, --apply (PR brouillon, warn) ; tableau absent de main (sortie 3,
# warn, BLOQUÉ) ; API indisponible (sortie 1, error) ; option inconnue (sortie 2).
#
# Usage : bash scripts/cron/gammes-ads-suivi.test.sh
# Dépendances : node, jq.
set -uo pipefail

SCRIPT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/gammes-ads-suivi.sh"
FIX="$(mktemp -d "${TMPDIR:-/tmp}/gammes-ads-test.XXXXXX")"
FAIL=0
trap 'rm -rf "$FIX"' EXIT

unset XDG_STATE_HOME CRON_REPORT_MAX_AGE_S GITHUB_REPOSITORY APP_DIR
export CRON_STATE_DIR="$FIX/etat" LOCK_FILE="$FIX/verrou" FAKE_GH_STATE="$FIX/gh.json" FAKE_GH_LOG="$FIX/ecritures.log"
STATE="$CRON_STATE_DIR/gammes-ads-suivi.json"

check() { # check <description> <attendu> <obtenu>
  if [[ "$2" == "$3" ]]; then echo "  ok    — $1 ($3)"; else echo "  ÉCHEC — $1 : attendu « $2 », obtenu « $3 »"; FAIL=1; fi
}
contains() { # contains <description> <texte> <fragment>
  if [[ "$2" == *"$3"* ]]; then echo "  ok    — $1"; else echo "  ÉCHEC — $1 : « $3 » absent de la sortie"; FAIL=1; fi
}
st() { jq -r "$1" "$STATE" 2>/dev/null || echo "(état absent)"; }
writes() { wc -l < "$FAKE_GH_LOG" | tr -d ' '; }

mkdir -p "$FIX/bin"
cat > "$FIX/bin/gh" <<'FAKE'
#!/usr/bin/env node
// Faux gh : « gh auth token » réussit ; « gh api -X <méthode> <chemin> » sert l'état figé.
const fs = require("node:fs");
const args = process.argv.slice(2);
if (args[0] === "auth") process.exit(0);
const state = JSON.parse(fs.readFileSync(process.env.FAKE_GH_STATE, "utf8"));
const method = args[2];
const path = args[3];
const fail = (code) => {
  process.stderr.write("gh: erreur simulée (HTTP " + code + ")\n");
  process.exit(1);
};
const send = (value) => {
  process.stdout.write(JSON.stringify(value));
  process.exit(0);
};
const b64 = (s) => Buffer.from(s, "utf8").toString("base64");
if (state.down) fail(503);
if (method !== "GET") {
  fs.readFileSync(0);
  fs.appendFileSync(process.env.FAKE_GH_LOG, method + " " + path + "\n");
  if (path.endsWith("/git/blobs")) send({ sha: "blob1" });
  if (path.endsWith("/git/trees")) send({ sha: "tree1" });
  if (path.endsWith("/git/commits")) send({ sha: "commit1" });
  if (path.endsWith("/pulls")) send({ number: 900 });
  send({});
}
const RAW = "repos/ak125/automecanik-raw";
const DIR = RAW + "/contents/sources/seo-keywords/gammes";
if (path === RAW + "/commits/main") send({ sha: "b792e22" + "0".repeat(33) });
if (path === DIR + "?ref=main") send(state.gammes.map((name) => ({ name, type: "dir" })));
if (path.startsWith(DIR + "/") && path.includes(".manifest.yaml")) {
  const id = path.split("/")[7];
  send({ content: b64("cible:\n  type: gamme\n  pg_id: " + id + "\n  libelle: Gamme " + id + "\n") });
}
if (path.startsWith(DIR + "/")) send([{ name: "a.csv", type: "file" }, { name: "a.csv.manifest.yaml", type: "file" }]);
if (path.startsWith(RAW + "/commits?path=")) send([{ sha: "9b7e6bc" + "1".repeat(33), commit: { committer: { date: "2026-12-12T19:59:57Z" } } }]);
if (path.endsWith("/contents/docs/gammes/SUIVI.md?ref=main")) {
  if (state.suivi === null) fail(404);
  send({ content: b64(state.suivi) });
}
if (path.includes("/contents/docs/gammes/SUIVI.md?ref=")) fail(404);
if (path.includes("/pulls?state=")) send([]);
if (path.endsWith("/git/ref/heads/main")) send({ object: { sha: "main1" } });
if (path.endsWith("/git/commits/main1")) send({ tree: { sha: "treeMain" } });
if (path.includes("/git/ref/heads/")) fail(404);
fail(500);
FAKE
chmod +x "$FIX/bin/gh"
export PATH="$FIX/bin:$PATH"

SUIVI=$'## Gammes de la boucle\n\n2 gammes : celles qui ont un CSV Ads.\n\n| gamme | pg_id | mots-clés (Ads, suggestions, V-Level) | statut |\n|---|---|---|---|\n| a | 243 | Ads : 1 CSV | en attente |\n| b | 402 | Ads : 1 CSV | en attente |\n'

state() { # state <dossiers de RAW, JSON> <tableau absent : true|false> <API indisponible : true|false>
  jq -n --argjson gammes "$1" --arg suivi "$SUIVI" --argjson absent "$2" --argjson down "$3" \
    '{gammes: $gammes, suivi: (if $absent then null else $suivi end), down: $down}' > "$FAKE_GH_STATE"
  : > "$FAKE_GH_LOG"
  rm -f "$STATE"
}

echo "1. toutes les gammes de RAW ont leur ligne"
state '["243","402"]' false false
OUT=$(bash "$SCRIPT" --apply 2>&1); RC=$?
check "sortie" 0 "$RC"
check "état" ok "$(st .status)"
check "résumé enregistré" "2 dossier(s) de gamme dans RAW, 2 ligne(s) au tableau (main), 0 gamme(s) manquante(s) ; aucune gamme manquante" "$(st .summary)"
check "cadence déclarée" 180000 "$(st .max_age_s)"
check "écritures" 0 "$(writes)"

echo "2. une gamme manque, essai à blanc"
state '["243","402","3859"]' false false
OUT=$(bash "$SCRIPT" 2>&1); RC=$?
check "sortie" 0 "$RC"
contains "ligne proposée affichée" "$OUT" "| « Gamme 3859 » (slug à relever) | 3859 | Ads : 1 CSV ("
check "aucun état enregistré" "(état absent)" "$(st .status)"
check "écritures" 0 "$(writes)"

echo "3. une gamme manque, --apply"
state '["243","402","3859"]' false false
OUT=$(bash "$SCRIPT" --apply 2>&1); RC=$?
check "sortie" 0 "$RC"
check "état" warn "$(st .status)"
contains "résumé enregistré" "$(st .summary)" "1 gamme(s) manquante(s) : pg_id 3859 ; PR brouillon #900 ouverte"
check "PR ouverte par l'API" 1 "$(grep -c '^POST repos/ak125/nestjs-remix-monorepo/pulls$' "$FAKE_GH_LOG")"
check "écritures" 5 "$(writes)"

echo "4. tableau absent de main"
state '["243","402","3859"]' true false
OUT=$(bash "$SCRIPT" --apply 2>&1); RC=$?
check "sortie" 3 "$RC"
check "état" warn "$(st .status)"
contains "blocage nommé" "$(st .summary)" "BLOQUÉ, docs/gammes/SUIVI.md est absent"
check "écritures" 0 "$(writes)"

echo "5. API indisponible"
state '["243","402","3859"]' false true
OUT=$(bash "$SCRIPT" --apply 2>&1); RC=$?
check "sortie" 1 "$RC"
check "état" error "$(st .status)"
contains "cause enregistrée" "$(st .summary)" "HTTP 503"
check "écritures" 0 "$(writes)"

echo "6. option inconnue"
OUT=$(bash "$SCRIPT" --force 2>&1); RC=$?
check "sortie" 2 "$RC"

if [[ "$FAIL" == "0" ]]; then echo "TOUS LES TESTS PASSENT"; else echo "TESTS EN ÉCHEC"; fi
exit "$FAIL"
