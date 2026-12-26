#!/usr/bin/env bash
# Relevé de l'état d'une ou plusieurs PR en un seul appel, en lecture seule (mandat HA).
#
#   scripts/ci/pr-state.sh [--repo <owner/dépôt>] [--attendre <s>] [--intervalle <s>] <PR> [<PR>...]
#
# Pour chaque PR, un bloc court : brouillon, tête, retard et avance sur la base, contrôles par
# état (seule la dernière exécution de chaque contrôle compte), noms des contrôles en échec et en
# attente, contrôles requis pas encore enregistrés, résultat du contrôle DoD, circuit, fusion
# automatique, approbations ; puis le verdict pour le train de fusion et ce qui manque.
#
# Verdict : mêmes arrêts que merge-pr.sh (train de l'owner) et que
# docs/audit/mandat-bb-20261116/scripts/train-preflight.sh : brouillon, PR fermée, conflit,
# contrôle en échec (requis ou non), contrôle en attente ou requis non enregistré. Le retard sur
# la base n'arrête pas : resynchronisation manuelle. S'y ajoutent la protection de la base (BLOCKED)
# et le circuit élevé sans approbation (P20, scripts/ci/merge-circuit.mjs). Différence avec
# train-preflight.sh : un contrôle relancé n'est compté que sur sa dernière exécution, comme le
# fait gh pr checks ; un échec remplacé par un succès n'arrête donc pas la PR.
#
# --attendre <s>   attend au plus <s> secondes qu'aucun contrôle ne soit en attente sur les PR
#                  listées, en relisant toutes les --intervalle secondes (20 par défaut), puis
#                  rend l'état. Sans cette option : un seul relevé, immédiat.
#
# Lecture seule : gh pr view et gh api en GET. Ne pousse, ne modifie, ne relance, ne fusionne et
# n'arme rien.
#
# Codes de retour :
#   0  toutes les PR sont prêtes pour le train (ou déjà fusionnées)
#   1  au moins une PR est écartée (brouillon, fermée, conflit, contrôle en échec, protection,
#      approbation du circuit élevé absente)
#   3  aucune n'est écartée, mais au moins une attend (contrôle en attente, requis non enregistré,
#      mergeabilité pas encore calculée)
#   2  erreur d'usage ou de lecture
set -uo pipefail
export GH_PAGER=cat PAGER=cat

REPO="${REPO:-ak125/nestjs-remix-monorepo}"
WAIT=0
STEP=20
PRS=()
usage() { sed -n '2,32p' "$0" >&2; exit 2; }
# Option qui attend une valeur : absente (dernier argument) ou suivie d'une autre option, erreur
# d'usage. Sans ce contrôle, « shift 2 » échoue sans rien décaler et la boucle ne finit jamais.
valeur() {
  if [ $# -lt 2 ] || [[ "$2" == -* ]]; then echo "valeur manquante après $1" >&2; exit 2; fi
}
while [ $# -gt 0 ]; do
  case "$1" in
    --repo) valeur "$@"; REPO="$2"; shift 2 ;;
    --attendre) valeur "$@"; WAIT="$2"; shift 2 ;;
    --intervalle) valeur "$@"; STEP="$2"; shift 2 ;;
    -h|--help) usage ;;
    -*) echo "option inconnue : $1" >&2; usage ;;
    *) PRS+=("${1#\#}"); shift ;;
  esac
done
[ "${#PRS[@]}" -gt 0 ] || usage
[[ "$REPO" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]] || { echo "dépôt invalide : $REPO" >&2; exit 2; }
[[ "$WAIT" =~ ^[0-9]+$ ]] && [[ "$STEP" =~ ^[0-9]+$ ]] && [ "$STEP" -ge 5 ] ||
  { echo "--attendre et --intervalle attendent des secondes (intervalle ≥ 5)" >&2; exit 2; }
for n in "${PRS[@]}"; do [[ "$n" =~ ^[0-9]+$ ]] || { echo "numéro de PR invalide : $n" >&2; exit 2; }; done
command -v gh >/dev/null && command -v jq >/dev/null || { echo "gh et jq sont requis" >&2; exit 2; }

FIELDS=number,title,author,state,isDraft,baseRefName,headRefOid,mergeable,mergeStateStatus,labels,autoMergeRequest,reviewDecision,latestReviews,statusCheckRollup

# Dernière exécution de chaque contrôle (workflow + nom), puis classement par état.
JQ_DEFS='
  def nm: (.name // .context);
  def latest: (.statusCheckRollup // []) | group_by([(.workflowName // ""), nm])
              | map(max_by(.startedAt // .completedAt // ""));
  def cls: if .__typename == "StatusContext" then
             ({"SUCCESS":"ok","PENDING":"attente","EXPECTED":"attente"}[.state] // "echec")
           elif (.status // "COMPLETED") != "COMPLETED" then "attente"
           else ({"SUCCESS":"ok","SKIPPED":"ignore","NEUTRAL":"ignore","STALE":"ignore"}[.conclusion // ""] // "echec") end;
'

declare -A VIEW
read_all() {
  local n
  for n in "${PRS[@]}"; do
    VIEW[$n]=$(gh pr view "$n" --repo "$REPO" --json "$FIELDS" 2>/dev/null) || VIEW[$n]=""
  done
}
pending_total() {
  local n t=0 p
  for n in "${PRS[@]}"; do
    [ -n "${VIEW[$n]}" ] || continue
    p=$(jq "$JQ_DEFS"' [latest[] | select(cls == "attente")] | length' <<<"${VIEW[$n]}") || p=0
    t=$((t + p))
  done
  echo "$t"
}

read_all
if [ "$WAIT" -gt 0 ]; then
  deadline=$(( $(date +%s) + WAIT ))
  while :; do
    p=$(pending_total)
    [ "$p" -eq 0 ] && break
    left=$(( deadline - $(date +%s) ))
    [ "$left" -le 0 ] && { echo "… délai de $WAIT s atteint, $p contrôle(s) encore en attente" >&2; break; }
    s=$(( left < STEP ? left : STEP ))
    echo "… $p contrôle(s) en attente, relecture dans $s s (reste $left s)" >&2
    sleep "$s"
    read_all
  done
fi

declare -A REQ
echo "# État des PR — $(date -u +%FT%TZ) — $REPO"
rc=0; n_bad=0; n_wait=0
for n in "${PRS[@]}"; do
  j="${VIEW[$n]}"
  if [ -z "$j" ]; then echo "#$n  ILLISIBLE (gh pr view a échoué)"; rc=2; continue; fi
  base=$(jq -r .baseRefName <<<"$j"); head=$(jq -r .headRefOid <<<"$j")
  if [ -z "${REQ[$base]+x}" ]; then
    REQ[$base]=$(gh api --method GET "repos/$REPO/branches/$base" --jq '.protection.required_status_checks.contexts // []' 2>/dev/null) || REQ[$base]=""
  fi
  req="${REQ[$base]}"; [ -n "$req" ] || { req='[]'; echo "   (contrôles requis de $base illisibles)" >&2; }
  cmp=$(gh api --method GET "repos/$REPO/compare/$base...$head" --jq '"\(.behind_by) \(.ahead_by)"' 2>/dev/null) || cmp="? ?"
  read -r behind ahead <<<"$cmp"
  out=$(jq -r --argjson req "$req" --arg behind "$behind" --arg ahead "$ahead" "$JQ_DEFS"'
    latest as $L
    | ([.statusCheckRollup // [] | .[] | select(cls == "echec")] | length) as $rawfail
    | ([$L[] | select(cls == "echec")] | length) as $nfail
    | (reduce $L[] as $c ({ok:0,attente:0,echec:0,ignore:0}; .[$c | cls] += 1)) as $cnt
    | ([$L[] | select(cls == "echec") | (if (nm | IN($req[])) then "REQUIS " else "" end) + nm] | unique) as $red
    | ([$L[] | select(cls == "attente") | nm] | unique) as $run
    | ($req - [$L[] | nm]) as $missing
    | ([$L[] | select(nm | test("DoD")) | "\(nm) : \(.conclusion // .state // .status)"] | join(" ; ")) as $dod
    | ([.labels[].name | select(startswith("circuit:")) | sub("^circuit:"; "")] | join(",")) as $circuit
    | ([.latestReviews[]? | select(.state == "APPROVED") | .author.login] | unique) as $appr
    | (any($L[]; nm == "🚦 Circuit de fusion" and .workflowName == nm and .conclusion == "SUCCESS" and .status == "COMPLETED")) as $validated
    | (if .state == "MERGED" then [] else
        [ (if .autoMergeRequest != null then "désactiver la fusion automatique" else empty end),
          (if .state != "OPEN" then "PR fermée" else empty end),
          (if .isDraft then "brouillon : la passer prête" else empty end),
          (if .mergeable == "CONFLICTING" or .mergeStateStatus == "DIRTY" then "conflit avec \(.baseRefName)" else empty end),
          (if ($red | length) > 0 then "contrôle(s) en échec : " + ($red | join(" ; ")) else empty end),
          (if .mergeStateStatus == "BLOCKED" then "bloquée par la protection de \(.baseRefName)" else empty end),
          (if $circuit == "eleve" and (if .author.login == "ak125" then ($validated | not) else ($appr | index("ak125")) == null end) then "circuit élevé : approbation owner absente" else empty end) ] end) as $stop
    | (if .state == "MERGED" then [] else
        [ (if ($run | length) > 0 then "contrôle(s) en attente : " + ($run | join(" ; ")) else empty end),
          (if ($missing | length) > 0 then "requis non enregistré(s) : " + ($missing | join(" ; ")) else empty end),
          (if .mergeStateStatus == "UNKNOWN" then "mergeabilité pas encore calculée par GitHub" else empty end) ] end) as $wait
    | (if .state == "MERGED" then "FUSIONNÉE" elif ($stop | length) > 0 then "ÉCARTÉE" elif ($wait | length) > 0 then "ATTENDRE" else "PRÊTE" end) as $v
    | "#\(.number)  \($v)  — \(.title[0:70])",
      "   tête \(.headRefOid)  base \(.baseRefName) : retard \($behind), avance \($ahead)",
      "   brouillon \(if .isDraft then "oui" else "non" end) · état \(.state) · fusion \(.mergeStateStatus)/\(.mergeable) · circuit \(if $circuit == "" then "-" else $circuit end) · fusion auto \(if .autoMergeRequest then "ARMÉE (\(.autoMergeRequest.mergeMethod))" else "non armée" end)",
      "   revue \(if (.reviewDecision // "") == "" then "-" else .reviewDecision end) · approbations GitHub \(if ($appr | length) == 0 then "aucune" else ($appr | join(",")) end)",
      "   contrôles (dernière exécution) : \($cnt.ok) réussis, \($cnt.attente) en attente, \($cnt.echec) en échec, \($cnt.ignore) ignorés ; requis \(($req | length) - ($missing | length))/\($req | length) enregistrés\(if $rawfail > $nfail then " ; \($rawfail - $nfail) échec(s) antérieur(s) remplacé(s)" else "" end)",
      "   DoD : \(if $dod == "" then "absent" else $dod end)",
      (if .state == "MERGED" then "   manque : rien (déjà fusionnée)" elif ($stop + $wait | length) > 0 then "   manque : " + ($stop + $wait | join(" | ")) else "   manque : rien\(if ($behind | tonumber? // 0) > 0 then " (retard sur la base : resynchronisation manuelle)" else "" end)" end),
      "@@\($v)"' <<<"$j") || { echo "#$n  ILLISIBLE (jq)"; rc=2; continue; }
  grep -v '^@@' <<<"$out"
  case "$(sed -n 's/^@@//p' <<<"$out")" in
    ÉCARTÉE) n_bad=$((n_bad + 1)) ;;
    ATTENDRE) n_wait=$((n_wait + 1)) ;;
  esac
done
[ "$rc" -eq 2 ] && exit 2
[ "$n_bad" -gt 0 ] && exit 1
[ "$n_wait" -gt 0 ] && exit 3
exit 0
