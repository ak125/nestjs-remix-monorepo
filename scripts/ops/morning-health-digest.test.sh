#!/usr/bin/env bash
# Tests de la lecture des gestes de Marwane (mandat CJ, 2026-11-18) et de la couleur des
# signaux lus sur GitHub (mandat NL, 2026-12-25) du rapport du matin, sans réseau ni base : un faux `gh` et un faux `curl` sur le PATH, scénario par fichiers.
# Chaque échec de lecture (liste des PR, contrôles d'une PR, labels, issues d'un label) est
# simulé et la cause affichée est vérifiée dans le corps, la ligne du mail du jour et le
# journal ; un label absent n'est pas un échec ; le mail du jour ne part qu'avec des gestes.
#
#   bash scripts/ops/morning-health-digest.test.sh
#   MHD_SUT=<chemin> bash scripts/ops/morning-health-digest.test.sh   (autre copie du script)
#
# Le script testé tourne en --publish --force avec une heure de rapport à 0 h (REPORT_CONFIG),
# sans variable GMAIL_* : report-mail.py répond INDISPONIBLE, aucun mail ne part ; « canal mail
# indisponible » prouve donc qu'un envoi a été tenté, « non envoyé » / « pas de mail » qu'il ne l'a pas été.
set -uo pipefail

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
ROOT=$(cd "$HERE/../.." && pwd)
SUT="${MHD_SUT:-$ROOT/.github/scripts/morning-health-digest.sh}"
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
FAIL=0; N=0

check() { N=$((N + 1)); if eval "$2"; then echo "ok  - $1"; else echo "KO  - $1"; FAIL=$((FAIL + 1)); fi; }
contient() { grep -qF -- "$2" "$1"; }
absent() { ! grep -qF -- "$2" "$1"; }

mkdir -p "$T/bin"
cat > "$T/bin/curl" <<'SH'
#!/usr/bin/env bash
exit 22
SH
cat > "$T/bin/gh" <<'SH'
#!/usr/bin/env bash
# Faux gh. Un fichier $FAKE_DIR/fail.<clé> simule un échec : « <fois|*> <mode> [message] »,
# mode stderr (message sur stderr, code 1), html (page HTML, code 0), sleep (attente).
D="$FAKE_DIR"; echo "$*" >> "$D/calls"
fail() {
  [ -f "$D/fail.$1" ] || return 0
  local times mode msg n
  read -r times mode msg < "$D/fail.$1"
  n=$(( $(cat "$D/n.$1" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$D/n.$1"
  [ "$times" != "*" ] && [ "$n" -gt "$times" ] && return 0
  case "$mode" in
    stderr) echo "$msg" >&2; exit 1 ;;
    html) echo '<!DOCTYPE html><html><head><title>Unicorn! · GitHub</title></head></html>'; exit 0 ;;
    sleep) sleep "$msg"; exit 0 ;;
  esac
}
argval() { local k="$1" a; shift; for a in "$@"; do case "$a" in "$k="*) echo "${a#"$k="}"; return ;; esac; done; }
flagval() { local k="$1" p="" a; shift; for a in "$@"; do [ "$p" = "$k" ] && { echo "$a"; return; }; p="$a"; done; }
case "$1 $2" in
  "api graphql")
    q=$(argval query "$@")
    if [[ "$q" == *"states: MERGED"* ]]; then
      fail merged; cat "$D/merged-page-$(argval after "$@").json" 2>/dev/null \
        || echo '{"data":{"repository":{"pullRequests":{"pageInfo":{"hasNextPage":false,"endCursor":null},"nodes":[]}}}}'
    elif [[ "$q" == *"pullRequests("* ]]; then
      fail prs; cat "$D/prs-page-$(argval after "$@").json"
    else
      fail checks; cat "$D/checks-$(argval n "$@").json"
    fi ;;
  "api repos/"*)
    case "$2" in *dependabot*) cat "$D/alerts-dependabot" 2>/dev/null ;; esac ;;
  "label list") fail labels; cat "$D/labels.json" ;;
  "issue list")
    l=$(flagval --label "$@")
    if [ -n "$l" ]; then fail "issues-$l"; cat "$D/issues-$l.json" 2>/dev/null || echo "[]"; else echo "[]"; fi ;;
  "issue create") cp "$(flagval --body-file "$@")" "$D/issue.md"; echo "https://github.com/o/r/issues/4242" ;;
  "issue view") cat "$D/issue.md" ;;
  "issue edit") cp "$(flagval --body-file "$@")" "$D/issue.md" ;;
  "run list")   # runs-<workflow>.json, du plus récent au plus ancien ; --status, --limit et --jq appliqués comme gh
    fail runs
    w=$(flagval --workflow "$@"); [ -n "$w" ] || w=$(argval --workflow "$@")
    [ -f "$D/runs-$w.json" ] || echo "[]" > "$D/runs-$w.json"
    st=$(flagval --status "$@"); lim=$(flagval --limit "$@"); q=$(flagval --jq "$@")
    jq -c --arg s "$st" --argjson l "${lim:-20}" '[.[] | select($s == "" or .status == $s)][:$l]' "$D/runs-$w.json" | jq -r "${q:-.}" ;;
  "run download")
    [ -f "$D/artefact-$(flagval --name "$@")" ] || exit 1
    cp "$D/artefact-$(flagval --name "$@")" "$(flagval --dir "$@")/contract-health.json" ;;
  # pr list --state merged : vide, code 0 — ce que la recherche « merged: » a rendu chaque jour
  # au job du rapport (issue #2102, 18 nov. → 24 déc.) ; run view / issue comment : vide aussi.
  *) : ;;
esac
exit 0
SH
chmod +x "$T/bin/gh" "$T/bin/curl"
printf '{"schema":"report-config.v1","rapport":{"heure_paris":0}}\n' > "$T/config.json"

# pr <n> <brouillon> <branche> <état du rollup> [fichier] → un nœud GraphQL de PR
pr() {
  jq -cn --argjson n "$1" --argjson d "$2" --arg h "$3" --arg s "$4" --arg f "${5:-src/a.ts}" \
    '{number: $n, title: "PR \($n)", url: "https://github.com/o/r/pull/\($n)", isDraft: $d, headRefName: $h,
      labels: {nodes: []}, files: {nodes: [{path: $f}]},
      commits: {nodes: [{commit: {statusCheckRollup: {state: $s}}}]}}'
}
page() { # <total> <page suivante ? true|false> <curseur> <nœuds…>
  local total="$1" next="$2" cur="$3"; shift 3
  printf '%s\n' "$@" | jq -cs --argjson t "$total" --argjson h "$next" --arg c "$cur" \
    '{data: {repository: {pullRequests: {totalCount: $t, pageInfo: {hasNextPage: $h, endCursor: $c}, nodes: .}}}}'
}
checks() { # <conclusions…> → réponse de la requête des contrôles d'une PR
  printf '%s\n' "$@" | jq -Rcs 'split("\n") | map(select(length > 0)) | to_entries
    | {data: {repository: {pullRequest: {commits: {nodes: [{commit: {statusCheckRollup: {contexts: {nodes:
        (map({name: "check-\(.key)", conclusion: .value}) + [{}])}}}}]}}}}}'
}
issues() { # <label> <numéros…>
  local l="$1"; shift
  printf '%s\n' "$@" | jq -Rcs --arg l "$l" 'split("\n") | map(select(length > 0) | tonumber
    | {number: ., title: "Issue \(.)", url: "https://github.com/o/r/issues/\(.)", labels: [{name: $l}]})'
}

# Jeu « gestes » : 4 PR sur 2 pages ; #10 fusion (contrôle en échec), #9 migration, #8 brouillon,
# #7 Dependabot (contrôle en échec) ; 1 issue en attente. Gestes : 1 + 1 + 0 + 1 = 3.
mkdir -p "$T/gestes" "$T/vide"
page 4 true C1 "$(pr 10 false feat/x FAILURE)" "$(pr 9 false fix/m SUCCESS backend/supabase/migrations/2026_x.sql)" > "$T/gestes/prs-page-null.json"
page 4 false "" "$(pr 8 true feat/d SUCCESS)" "$(pr 7 false dependabot/npm/y FAILURE)" > "$T/gestes/prs-page-C1.json"
checks SUCCESS FAILURE > "$T/gestes/checks-10.json"
checks FAILURE > "$T/gestes/checks-7.json"
issues attend-marwane 50 > "$T/gestes/issues-attend-marwane.json"
# Jeu « vide » : une PR en brouillon, aucune issue en attente. Gestes : 0.
page 1 false "" "$(pr 8 true feat/d SUCCESS)" > "$T/vide/prs-page-null.json"
for J in gestes vide; do
  printf '[{"name":"attend-marwane"},{"name":"needs-human"},{"name":"dept:21-runtime"}]\n' > "$T/$J/labels.json"
  echo "[]" > "$T/$J/issues-needs-human.json"
done
echo "[]" > "$T/vide/issues-attend-marwane.json"

run() { # <nom> <jeu> [fichier=contenu …] [-- VAR=valeur …] → corps publié $T/<nom>.md, journal $T/<nom>.log
  local name="$1" set="$2"; shift 2
  export FAKE_DIR="$T/$name.d"; mkdir -p "$FAKE_DIR"; cp "$T/$set/"* "$FAKE_DIR/"; : > "$FAKE_DIR/calls"
  while [ $# -gt 0 ] && [ "$1" != -- ]; do printf '%s\n' "${1#*=}" > "$FAKE_DIR/${1%%=*}"; shift; done
  [ "${1:-}" = -- ] && shift
  env -u GMAIL_CLIENT_ID -u GMAIL_CLIENT_SECRET -u GMAIL_REFRESH_TOKEN -u GMAIL_USER_EMAIL -u ALERT_EMAIL_TO \
    -u EMAIL_FROM -u SUPABASE_URL -u SUPABASE_SERVICE_ROLE_KEY -u PARCOURS_ACHAT_JSON -u GARDE_PRIX_JSON \
    PATH="$T/bin:$PATH" GH_TOKEN=x REPO=o/r REPORT_CONFIG="$T/config.json" THRESHOLD_ISSUES_MODE=off \
    GITHUB_OUTPUT="$T/$name.ghout" GH_READ_PAUSE=0 "$@" \
    bash "$SUT" --publish --force > "$T/$name.log" 2>&1
  echo $? > "$T/$name.rc"
  cp "$FAKE_DIR/issue.md" "$T/$name.md" 2>/dev/null || : > "$T/$name.md"
}
calls() { grep -c -- "$2" "$T/$1.d/calls" || true; }
E504='HTTP 504: 504 Gateway Timeout (https://api.github.com/graphql)'

# 1. Lecture complète : pagination, contrôles lus pour les seules PR non vertes, mail tenté.
run ok gestes
check "ok : code retour 0" '[ "$(cat $T/ok.rc)" = 0 ]'
check "ok : journal, nombre de gestes lus" 'contient $T/ok.log "Gestes de Marwane : 3 (fusions 1, migrations 1, désaccords 0, en attente 1) ; PR ouvertes lues : 4/4"'
check "ok : en-tête du corps" 'contient $T/ok.md "## Gestes attendus de Marwane : 3"'
check "ok : PR de fusion et son contrôle en échec" 'contient $T/ok.md "[#10](https://github.com/o/r/pull/10) PR 10 — 1 check(s) en échec"'
check "ok : PR de migration" 'contient $T/ok.md "[#9](https://github.com/o/r/pull/9) PR 9"'
check "ok : issue en attente" 'contient $T/ok.md "[#50](https://github.com/o/r/issues/50) Issue 50"'
check "ok : deux pages lues" '[ "$(calls ok "pullRequests(states: OPEN")" = 2 ]'
check "ok : contrôles lus pour #10 et #7 seulement" '[ "$(calls ok "n=10")" = 1 ] && [ "$(calls ok "n=7")" = 1 ] && [ "$(calls ok "n=9")" = 0 ] && [ "$(calls ok "n=8")" = 0 ]'
check "ok : signal PR en échec" 'contient $T/ok.md "| 1 hors Dependabot ; 1 Dependabot (attendu, PR-9a) |"'
check "ok : mail du jour tenté (gestes présents)" 'contient $T/ok.md "Mail du jour : canal mail indisponible"'
check "ok : aucune lecture en échec affichée" 'absent $T/ok.md "Lecture en échec" && absent $T/ok.log "lecture en échec"'

# 2. Liste des PR en HTTP 504 persistant, aucun autre geste : le cas du 18 nov.
run pr504 vide fail.prs="* stderr $E504"
check "pr504 : code retour 0" '[ "$(cat $T/pr504.rc)" = 0 ]'
check "pr504 : 3 essais bornés" '[ "$(calls pr504 "pullRequests(states: OPEN")" = 3 ]'
check "pr504 : cause dans l en-tête" 'contient $T/pr504.md "_Lecture en échec : liste des PR : HTTP 504 GitHub après 3 essais."'
check "pr504 : cause sur la liste des PR" 'contient $T/pr504.md "_Liste des PR ouvertes illisible (liste des PR : HTTP 504 GitHub après 3 essais)"'
check "pr504 : mail non envoyé, cause écrite" 'contient $T/pr504.md "Mail du jour : non envoyé : liste des gestes illisible (liste des PR : HTTP 504 GitHub après 3 essais)."'
check "pr504 : « aucun geste » jamais affirmé" 'absent $T/pr504.md "aucun geste attendu" && contient $T/pr504.md "## Gestes attendus de Marwane : 0 au moins (liste partielle)"'
check "pr504 : signal PR en échec indisponible avec cause" 'contient $T/pr504.md "lecture en échec (liste des PR : HTTP 504 GitHub après 3 essais)"'
check "pr504 : journal du job" 'contient $T/pr504.log "::warning::Gestes de Marwane : 0 au moins, lecture en échec — liste des PR : HTTP 504 GitHub après 3 essais" && contient $T/pr504.log "gestes : 0 au moins, lecture en échec : liste des PR : HTTP 504 GitHub après 3 essais"'
check "pr504 : message brut jamais publié" 'absent $T/pr504.md "Gateway Timeout" && absent $T/pr504.md "api.github.com"'

# 3. Même échec avec des gestes lus ailleurs : mail partiel tenté, « au moins ».
run pr504g gestes fail.prs="* stderr $E504"
check "pr504g : gestes partiels" 'contient $T/pr504g.md "## Gestes attendus de Marwane : 1 au moins (liste partielle)"'
check "pr504g : mail partiel tenté" 'contient $T/pr504g.md "Mail du jour : canal mail indisponible"'

# 4. 502 passager : un nouvel essai suffit, aucune perte.
run transitoire gestes fail.prs="1 stderr HTTP 502: Bad Gateway"
check "transitoire : nouvel essai journalisé" 'contient $T/transitoire.log "lecture liste des PR : HTTP 502 GitHub, nouvel essai dans 0 s (2/3)"'
check "transitoire : gestes complets" 'contient $T/transitoire.log "Gestes de Marwane : 3 (fusions 1" && absent $T/transitoire.md "Lecture en échec"'

# 5. Délai dépassé, réponse non JSON, erreur GraphQL (non répétée).
run delai vide fail.prs="* sleep 3" -- GH_READ_TIMEOUT=1
check "délai : cause" 'contient $T/delai.md "liste des gestes illisible (liste des PR : délai de 1 s dépassé après 3 essais)"'
run html vide fail.prs="* html"
check "html : cause" 'contient $T/html.md "liste des gestes illisible (liste des PR : réponse illisible après 3 essais)"'
run graphql vide fail.prs="* stderr GraphQL: Something went wrong while executing your query."
check "graphql : cause, un seul essai" 'contient $T/graphql.md "liste des gestes illisible (liste des PR : erreur GraphQL GitHub)" && [ "$(calls graphql "pullRequests(states: OPEN")" = 1 ]'

# 6. Contrôles d'une PR illisibles : gestes lus, signal PR en échec indisponible, lecture bornée.
run checks gestes fail.checks="* stderr $E504"
check "checks : gestes complets malgré tout" 'contient $T/checks.md "## Gestes attendus de Marwane : 3"'
check "checks : PR marquée contrôles illisibles" 'contient $T/checks.md "[#10](https://github.com/o/r/pull/10) PR 10 — contrôles illisibles"'
check "checks : signal indisponible avec cause" 'contient $T/checks.md "lecture partielle : au moins 0 hors Dependabot ; contrôles de 2 PR illisibles (HTTP 504 GitHub après 3 essais)"'
check "checks : PR suivante non tentée après échec définitif" '[ "$(calls checks "pullRequest(number")" = 3 ]'

# 7. Labels illisibles : les deux lectures de label portent la même cause, écrite une fois.
run labels vide fail.labels="* stderr HTTP 502: Bad Gateway"
check "labels : mail non envoyé, cause unique" 'contient $T/labels.md "Mail du jour : non envoyé : liste des gestes illisible (labels : HTTP 502 GitHub après 3 essais)."'
check "labels : signal en attente indisponible" 'contient $T/labels.md "lecture en échec (labels : HTTP 502 GitHub après 3 essais)"'
check "labels : sections des labels indisponibles" 'contient $T/labels.md "_Issues **indisponibles** (labels : HTTP 502 GitHub après 3 essais)._"'

# 8. Issues d'un label refusées (403, non passager : un seul essai).
run issues403 vide fail.issues-attend-marwane="* stderr HTTP 403: Resource not accessible by integration"
check "issues403 : cause sans nouvel essai" 'contient $T/issues403.md "liste des gestes illisible (issues au label attend-marwane : HTTP 403 GitHub)." && [ "$(calls issues403 "label attend-marwane")" = 1 ]'

# 9. Label d'arbitrage absent : pas un échec, dit tel quel ; aucun geste ⇒ aucun mail.
run sanslabel vide labels.json='[{"name":"attend-marwane"}]'
check "sans label : déclaré inexistant" 'contient $T/sanslabel.md "_Label needs-human inexistant._"'
check "sans label : lecture complète, aucun geste, pas de mail" 'contient $T/sanslabel.md "Mail du jour : aucun geste attendu, pas de mail." && contient $T/sanslabel.log "Gestes de Marwane : 0 (fusions 0"'
check "sans label : aucune issue lue pour ce label" '[ "$(calls sanslabel "label needs-human")" = 0 ]'

# 10. Urgences inchangées : une alerte critique ouverte reste signalée et son mail tenté.
run urgence vide alerts-dependabot=17
check "urgence : incident listé, mail tenté" 'contient $T/urgence.md "## Urgences en cours" && contient $T/urgence.md "Alerte de sécurité critique (Dependabot) — depuis" && contient $T/urgence.md "mail : canal indisponible"'

# 11. Garde-fou des prix : fichier écrit par scripts/ops/garde-prix-read.ts (mandat EI).
printf '%s' '{"schema":"garde-prix.v1","generated_at":"2026-11-20T06:00:00.000Z","declenchements":[{"cle":"invariants:71","at":"2026-11-19T10:00:00Z"},{"cle":"perte:pm4200","at":"2026-11-20T06:00:00.000Z"}]}' > "$T/gp-rouge.json"
printf '%s' '{"schema":"garde-prix.v1","generated_at":"2026-11-20T06:00:00.000Z","declenchements":[]}' > "$T/gp-vert.json"
run prixrouge vide -- GARDE_PRIX_JSON="$T/gp-rouge.json"
FP=$(printf '%s' 'perte:pm4200' | sha256sum | cut -c1-12)
check "prix rouge : deux déclenchements en cours" 'contient $T/prixrouge.md "2 déclenchement(s) en cours"'
check "prix rouge : incident par empreinte, mail tenté" 'contient $T/prixrouge.md "## Urgences en cours" && contient $T/prixrouge.md "Garde-fou des prix déclenché" && contient $T/prixrouge.md "prix:$FP"'
check "prix rouge : clé en clair jamais publiée" 'absent $T/prixrouge.md "perte:pm4200" && absent $T/prixrouge.md "invariants:71"'
run prixvert vide -- GARDE_PRIX_JSON="$T/gp-vert.json"
check "prix vert : aucun déclenchement" 'contient $T/prixvert.md "aucun déclenchement" && absent $T/prixvert.md "Garde-fou des prix déclenché"'
run prixabsent vide -- GARDE_PRIX_JSON="$T/gp-absent.json"
check "prix fichier absent : indisponible, jamais vert" 'contient $T/prixabsent.md "entrée absente ou format invalide" && absent $T/prixabsent.md "aucun déclenchement"'

# ---- Couleur des signaux lus sur GitHub (mandat NL) ----
# runs <conclusion…> → liste de runs, du plus récent (ce jour) au plus ancien ; « encours » =
# run non terminé, conclusion VIDE (et non null), comme la rend gh.
runs() {
  local c i=0
  for c in "$@"; do
    jq -cn --arg c "$c" --arg at "$(date -u -d "$i hours ago" +%FT%TZ)" --argjson id "$((900 - i))" \
      '{databaseId: $id, headSha: "abcdef0123", createdAt: $at, url: "https://github.com/o/r/actions/runs/\($id)"}
       + (if $c == "encours" then {status: "in_progress", conclusion: ""} else {status: "completed", conclusion: $c} end)'
    i=$((i + 1))
  done | jq -cs .
}
tous() { # <conclusion…> → les mêmes runs pour les quatre workflows lus par le rapport
  local w
  for w in sitemap-daily-regen.yml ci.yml contract-drift-observatory.yml migration-ledger-freshness.yml; do
    printf 'runs-%s.json=%s\n' "$w" "$(runs "$@")"
  done
}
sante() { # <statut du contrat db> <registre canonique incomplet ? true|false> → contract-health.json
  jq -cn --arg s "$1" --argjson st "$2" '{contracts: [{name: "architecture", status: "ok"}, {name: "db", status: $s}],
    fingerprint: {canonical: {stale: $st}}, ownership: {gapCount: 7}}'
}
fusions() { # <nb> <premier n°> <jour de fusion> <jour de mise à jour> → nœuds de PR fusionnées
  jq -cn --argjson n "$1" --argjson f "$2" --arg m "$3" --arg u "$4" \
    'range($n) | {number: ($f + .), mergedAt: "\($m)T10:00:00Z", updatedAt: "\($u)T11:00:00Z"}'
}
page_fusions() { # <page suivante ? true|false> <curseur> ; nœuds sur stdin
  jq -cs --argjson h "$1" --arg c "$2" '{data: {repository: {pullRequests: {pageInfo: {hasNextPage: $h, endCursor: $c}, nodes: .}}}}'
}
couleur() { contient "$T/$1.md" "| $2 | $3 |"; }   # <nom> <libellé> <pastille et mot>
trois() { # <nom> <pastille et mot> → sitemap, CI et registre des migrations ont cette couleur
  couleur "$1" "Régénération quotidienne du sitemap" "$2" && couleur "$1" "CI sur main (3 derniers runs)" "$2" \
    && couleur "$1" "Registre des migrations" "$2"
}
derive() { couleur "$1" "Dérive de contrat sur main" "$2"; }
AUJ=$(date -u +%F); HIER=$(date -u -d yesterday +%F); AVANT=$(date -u -d '2 days ago' +%F)
DRF=artefact-contract-drift-observatory
mapfile -t R_OK < <(tous success success success)
mapfile -t R_COURS < <(tous encours success success)
mapfile -t R_SEUL < <(tous encours)
mapfile -t R_ANNULE < <(tous success cancelled success)
mapfile -t R_DELAI < <(tous timed_out success success)
mapfile -t R_DEMARRE < <(tous startup_failure success success)

# 12. Tout réussi : vert, comme avant le mandat NL (sauf la dérive, qui lit désormais une mesure).
run reussi vide "${R_OK[@]}" "runs-prod-smoke-tests.yml.json=$(runs success)" "$DRF=$(sante ok false)"
check "réussi : sitemap, CI et registre verts" 'trois reussi "🟢 vert"'
check "réussi : tests de fumée verts" 'couleur reussi "Tests de fumée PROD" "🟢 vert"'
check "réussi : dérive lue dans le rapport de l observatoire, verte" 'derive reussi "🟢 vert" && contient $T/reussi.md "2/2 contrats lisibles et valides ; 7 fichier(s) sans propriétaire"'
check "réussi : audit.yml absent du rapport et jamais lu" 'absent $T/reussi.md "audit.yml" && [ "$(calls reussi "audit.yml")" = 0 ]'

# 13. Dernier run en cours : nommé, sans effet sur la couleur des runs terminés ; seul, jamais vert.
run encours vide "${R_COURS[@]}" "$DRF=$(sante ok false)"
check "en cours : run nommé, couleur des runs terminés" 'trois encours "🟢 vert" && derive encours "🟢 vert" && [ "$(grep -c "abcdef0 en cours ; " $T/encours.md)" = 4 ]'
run encoursseul vide "${R_SEUL[@]}" "$DRF=$(sante ok false)"
check "en cours seul : orange, dit tel quel" 'trois encoursseul "🟠 orange" && contient $T/encoursseul.md "en cours — aucun run terminé"'
check "en cours seul : dérive orange" 'derive encoursseul "🟠 orange"'

# 14. Run annulé : ni vert ni rouge.
run annule vide "${R_ANNULE[@]}" "runs-prod-smoke-tests.yml.json=$(runs cancelled)" "$DRF=$(sante ok false)"
check "annulé : sitemap, CI et registre orange" 'trois annule "🟠 orange"'
check "annulé : dérive orange" 'derive annule "🟠 orange"'

# 15. Délai dépassé et échec au démarrage : rouges, tests de fumée compris (même règle).
run delaidepasse vide "${R_DELAI[@]}" "runs-prod-smoke-tests.yml.json=$(runs timed_out)" "$DRF=$(sante ok false)"
check "délai dépassé : sitemap, CI et registre rouges" 'trois delaidepasse "🔴 rouge"'
check "délai dépassé : dérive rouge" 'derive delaidepasse "🔴 rouge"'
check "délai dépassé : tests de fumée rouges" 'couleur delaidepasse "Tests de fumée PROD" "🔴 rouge"'
check "délai dépassé : cause « failure » du registre non affirmée" 'couleur delaidepasse "Registre des migrations" "🔴 rouge" && absent $T/delaidepasse.md "ne décrit plus la base"'
run demarre vide "${R_DEMARRE[@]}" "runs-prod-smoke-tests.yml.json=$(runs startup_failure)" "$DRF=$(sante ok false)"
# (déjà rouge avant le mandat NL pour ces trois signaux : « startup_failure » contient « failure »)
check "échec au démarrage : sitemap, CI et registre rouges" 'trois demarre "🔴 rouge"'
check "échec au démarrage : dérive et tests de fumée rouges" 'derive demarre "🔴 rouge" && couleur demarre "Tests de fumée PROD" "🔴 rouge"'

# 16. Aucun run, puis liste des runs illisible : jamais vert, et les deux ne se confondent pas.
run aucunrun vide "$DRF=$(sante ok false)"
check "aucun run : orange, dit tel quel" 'trois aucunrun "🟠 orange" && derive aucunrun "🟠 orange" && contient $T/aucunrun.md "aucun run trouvé"'
run runs504 vide fail.runs="* stderr $E504" "$DRF=$(sante ok false)"
check "runs illisibles : indisponible avec cause" 'trois runs504 "⚪ indisponible" && derive runs504 "⚪ indisponible" && contient $T/runs504.md "| lecture en échec (HTTP 504 GitHub après 3 essais) |"'

# 17. Dérive : l observatoire conclut toujours « success » ; seul son rapport mesure.
run derive vide "${R_OK[@]}" "$DRF=$(sante invalid true)"
check "dérive relevée : orange, contrat nommé" 'derive derive "🟠 orange" && contient $T/derive.md "1/2 contrats lisibles et valides" && contient $T/derive.md "dérive : db (invalid), registre canonique incomplet"'
run sansrapport vide "${R_OK[@]}"
check "rapport de dérive absent : indisponible malgré trois runs réussis" 'derive sansrapport "⚪ indisponible" && contient $T/sansrapport.md "dérive non mesurée"'
run rapportinvalide vide "${R_OK[@]}" "$DRF={}"
check "rapport de dérive hors format : indisponible" 'derive rapportinvalide "⚪ indisponible"'

# 18. PR fusionnées la veille : compte exact (13), au-delà de 30 et sur deux pages (35), partiel dit.
F13="$({ fusions 2 500 "$AUJ" "$AUJ"; fusions 13 100 "$HIER" "$AUJ"; fusions 4 50 "$AVANT" "$HIER"; } | page_fusions false "")"
run fusions13 vide "merged-page-null.json=$F13"
check "13 fusions : compte et numéros exacts" 'contient $T/fusions13.md "| PR fusionnées hier ($HIER) | 🔵 info | 13 : #112 #111 " && contient $T/fusions13.md " #101 #100 |"'
F35A="$(fusions 20 200 "$HIER" "$HIER" | page_fusions true P2)"
F35B="$({ fusions 15 220 "$HIER" "$HIER"; fusions 1 9 "$AVANT" "$AVANT"; } | page_fusions true P3)"
run fusions35 vide "merged-page-null.json=$F35A" "merged-page-P2.json=$F35B"
check "35 fusions sur deux pages : aucun plafond, lecture arrêtée à la bonne page" 'contient $T/fusions35.md "| 🔵 info | 35 : #234 " && [ "$(calls fusions35 "after=P2")" = 1 ] && [ "$(calls fusions35 "after=P3")" = 0 ]'
run fusions0 vide "merged-page-null.json=$(fusions 3 50 "$AVANT" "$AVANT" | page_fusions true P2)"
check "aucune fusion : zéro lu, source nommée" 'contient $T/fusions0.md "| PR fusionnées hier ($HIER) | 🔵 info | 0 | API GraphQL GitHub"'
run fusions504 vide fail.merged="* stderr $E504"
check "fusions illisibles : indisponible, jamais zéro" 'contient $T/fusions504.md "| PR fusionnées hier ($HIER) | ⚪ indisponible | lecture en échec (HTTP 504 GitHub après 3 essais) |"'

# 19. PR en échec : délai dépassé compté ; bilan non réussi sans échec nommé, jamais vert.
P21=$(page 1 false "" "$(pr 21 false feat/t FAILURE)")
run prdelai vide "prs-page-null.json=$P21" "checks-21.json=$(checks SUCCESS TIMED_OUT)"
check "PR au contrôle hors délai : comptée, orange" 'contient $T/prdelai.md "| PR ouvertes en échec | 🟠 orange | 1 hors Dependabot" && contient $T/prdelai.md "PR 21 — 1 check(s) en échec"'
run prflou vide "prs-page-null.json=$P21" "checks-21.json=$(checks SUCCESS CANCELLED)"
check "PR au contrôle annulé : pas un échec, pas un vert" 'contient $T/prflou.md "| PR ouvertes en échec | 🟠 orange | 0 hors Dependabot" && contient $T/prflou.md "au-delà de 100 contrôles) : #21 |"'

echo ""
echo "$((N - FAIL))/$N vérifications réussies"
[ "$FAIL" -eq 0 ]
