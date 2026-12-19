#!/usr/bin/env bash
#
# prune-merged-worktrees.sh — nettoyage sûr des worktrees & branches locales obsolètes
#
# Retire les git worktrees dont la PR est MERGED/CLOSED et dont l'arbre de travail
# est propre, puis supprime les branches locales correspondantes. L'état est
# re-dérivé EN DIRECT à chaque exécution (GitHub PR state + git status) — jamais
# de liste figée. Ne détruit JAMAIS de travail non-mergé, non-commité, OPEN ou
# sans PR. Écrit un manifeste de récupération (SHAs) avant toute suppression.
# Retire enfin, dans les worktrees gérés restants, les caches d'outils marqués
# CACHEDIR.TAG et inactifs (passe 3) : jamais le worktree, jamais un fichier suivi.
# Retire aussi les node_modules autonomes (racine, dossiers de 1er niveau, packages/*) des worktrees
# gérés inactifs depuis IDLE_NM_DAYS jours, propres, sans PR ouverte et à pointe préservée (passe 4).
#
# Périmètre : seuls les worktrees des sessions Claude ($PRUNE_ROOTS, mêmes préfixes que
# dedup-worktree-node-modules.sh) sont candidats, y compris ceux créés dans le scratchpad d'une
# session (${TMPDIR:-/tmp}/claude-<uid>/<projet>/<session>/scratchpad/). Les autres gestionnaires (pont Hermes,
# worktrees Codex directs) gardent leur propre cycle de vie — ce script ne les retire jamais.
#
# Usage:
#   prune-merged-worktrees.sh --inventory   # JSON local, sans journal, retrait ni GitHub
#   prune-merged-worktrees.sh --report      # rapport daté des worktrees au travail non publié (lecture seule)
#   prune-merged-worktrees.sh --report-public  # même rapport sur la sortie standard, sans chemin
#   prune-merged-worktrees.sh            # dry-run (par défaut) : n'écrit RIEN dans le dépôt
#   prune-merged-worktrees.sh --apply    # écrit le rapport des non publiés, puis exécute les suppressions
#
# Env (optionnel):
#   REPO            slug GitHub (défaut: ak125/nestjs-remix-monorepo)
#   LOG_DIR         dossier des manifestes (défaut: /tmp)
#   RECENT_MIN      minutes sous lesquelles un worktree récent est épargné (défaut: 180)
#   PRUNE_ROOTS     préfixes de chemin des worktrees gérés, séparés par « : »
#                   (défaut: <dépôt>/.claude/worktrees/:$HOME/worktrees/claude-:${TMPDIR:-/tmp}/claude-<uid>/)
#   CACHE_IDLE_MIN  minutes sans écriture exigées avant de retirer un cache (défaut: 1440)
#   IDLE_NM_DAYS    jours sans usage (index git, node_modules/.package-lock.json) exigés avant de
#                   retirer les node_modules d'un worktree (défaut: 7 ; entier ≥ 1)
#   PR_LIMIT        nombre maximal de PR lues (défaut: 5000) ; plafond atteint = avertissement
#   REPORT_REPOS    dépôts couverts par le rapport, séparés par « : » (défaut: ce dépôt,
#                   /opt/automecanik/automecanik-wiki, /opt/automecanik/automecanik-raw,
#                   $HOME/pilotage-claude-code)
#   REPORT_DIR      dossier du rapport daté (défaut: $HOME/mandats/_rapports)
#   MANDATES_DIR    dossier des mandats : lettre et première ligne du fichier origine (défaut: $HOME/mandats)
#   REPORT_MIN_HOURS  heures au-delà desquelles un travail non publié est signalé (défaut: 24)
#   CRON_REPORT_MAX_AGE_S  silence au-delà duquel le hook SessionStart signale le cron arrêté
#                   (défaut: 93600 = passage quotidien + 2 h de marge)
#
# Observabilité : chaque exécution --apply enregistre son issue via cron_report
# (scripts/cron/lib-supabase-report.sh), lue par le hook SessionStart : error si le script
# s'arrête (état des PR illisible, outil absent, réglage invalide, arrêt imprévu) ; warn si une
# suppression a été refusée (FAIL, CACHE-FAIL, NM-FAIL), si le fetch a échoué ou si le plafond
# PR_LIMIT est atteint, ou si le rapport des non publiés est incomplet ou absent ; ok sinon. Le
# bilan porte le nombre de worktrees signalés, sans changer l'état. Un essai à blanc n'enregistre
# rien : lancé à la main, il masquerait l'état du cron. Avant, l'issue n'allait que dans
# /tmp/prune-merged-worktrees.log, sans lecteur (MAILTO sans MTA).
#
# Dépendances: git, jq, tmux et gh authentifié (sauf --inventory pour gh ; les rapports se passent
# de tmux et, sans gh, notent l'état des PR « illisible »).
set -euo pipefail
# Un GIT_DIR / GIT_WORK_TREE hérité ferait agir chaque commande sur un autre dépôt.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR

APPLY=0
if (( $# > 1 )); then echo "Un seul mode autorisé" >&2; exit 2; fi
MODE="${1:-}"
# Modes d'observation : aucun retrait, autorisés depuis un worktree secondaire.
OBSERVE=0
case "$MODE" in
  --apply) APPLY=1 ;;
  "") ;;
  --inventory|--report|--report-public) OBSERVE=1 ;;
  *) echo "Mode inconnu" >&2; exit 2 ;;
esac

LOG_TAG=prune-merged-worktrees
START="$(date +%s)"
CRON_REPORT_MAX_AGE_S="${CRON_REPORT_MAX_AGE_S:-93600}"
# shellcheck source=lib-supabase-report.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib-supabase-report.sh" 2>/dev/null || true
LOG=""
PRSTATE=""
REPORT_TMP=""
REPORT_FLAGGED=0
nm_bytes=0
FAILURE=""
count_log() { # count_log <regex> -> nombre de lignes du manifeste qui correspondent
  if [[ -n "$LOG" && -f "$LOG" ]]; then grep -cE "$1" "$LOG" || true; else echo 0; fi
}
report_outcome() {
  local rc=$? status=ok summary removed branches caches cache_mb nms nm_mb fails fetch_warn pr_cap report_warns metrics
  if [[ -n "$PRSTATE" ]]; then rm -f "$PRSTATE"; fi
  if [[ -n "$REPORT_TMP" ]]; then rm -rf "$REPORT_TMP"; fi
  [[ $APPLY -eq 1 ]] || return 0
  removed="$(count_log '^REMOVED ')"
  branches="$(count_log '^BRANCH-DEL ')"
  caches="$(count_log '^CACHE-REMOVED ')"
  nms="$(count_log '^NM-REMOVED ')"
  cache_mb=0; nm_mb=$((nm_bytes / 1048576))
  if [[ -n "$LOG" && -f "$LOG" ]]; then
    cache_mb="$(awk '$1 == "CACHE-REMOVED" { s += $2 } END { print s + 0 }' "$LOG")"
  fi
  fails="$(count_log '^(FAIL|CACHE-FAIL|NM-FAIL) ')"
  fetch_warn="$(count_log '^WARN +fetch ')"
  pr_cap="$(count_log '^WARN +gh pr list ')"
  report_warns="$(count_log '^WARN +rapport ')"
  summary="worktrees retirés=$removed  branches supprimées=$branches  caches retirés=$caches (${cache_mb} Mo)  node_modules retirés=$nms (gain net estimé $nm_bytes octets)  non publiés signalés=$REPORT_FLAGGED"
  if [[ "$rc" -ne 0 ]]; then
    status=error
    summary="arrêt en erreur (code $rc)${FAILURE:+ : $FAILURE} — $summary"
  elif [[ "$fails" -gt 0 || "$fetch_warn" -gt 0 || "$pr_cap" -gt 0 || "$report_warns" -gt 0 ]]; then
    status=warn
    summary="$fails suppression(s) refusée(s), fetch en échec=$fetch_warn, plafond PR atteint=$pr_cap, rapport des non publiés incomplet=$report_warns — $summary — voir ${LOG:-le journal}"
  fi
  metrics="$(printf '{"worktrees_removed":%d,"branches_deleted":%d,"caches_removed":%d,"cache_mb":%d,"node_modules_removed":%d,"node_modules_mb":%d,"node_modules_net_bytes":%d,"fails":%d,"fetch_failed":%d,"pr_limit_reached":%d,"unpublished_flagged":%d,"report_warnings":%d}' \
    "$removed" "$branches" "$caches" "$cache_mb" "$nms" "$nm_mb" "$nm_bytes" "$fails" "$fetch_warn" "$pr_cap" "$REPORT_FLAGGED" "$report_warns")"
  if command -v cron_report >/dev/null 2>&1; then
    cron_report "$LOG_TAG" "$status" "$(( $(date +%s) - START ))" "$metrics" "$summary"
  else
    echo "WARN    cron_report indisponible (lib-supabase-report.sh non chargée) — issue du run NON enregistrée" >&2
  fi
}
# Un refus hors du checkout principal doit laisser intact le dernier bilan du cron.
# --show-toplevel désigne le worktree courant, pas nécessairement le principal.
# Utiliser la racine commune uniquement pour observer le périmètre. Une exécution
# de nettoyage depuis un worktree secondaire ne doit jamais élargir sa portée.
common="$(git rev-parse --path-format=absolute --git-common-dir)"
REPO_ROOT="${common%/.git}"
if [[ "$common" != "$REPO_ROOT/.git" || ! -d "$common" ]]; then
  FAILURE="racine principale non vérifiable"
  echo "FATAL: $FAILURE" >&2
  exit 2
fi
if [[ $OBSERVE -eq 0 && "$(git rev-parse --show-toplevel)" != "$REPO_ROOT" ]]; then
  FAILURE="nettoyage réservé au checkout principal"
  echo "FATAL: $FAILURE" >&2
  exit 2
fi
trap report_outcome EXIT

REPO="${REPO:-ak125/nestjs-remix-monorepo}"
LOG_DIR="${LOG_DIR:-/tmp}"
RECENT_MIN="${RECENT_MIN:-180}"
CACHE_IDLE_MIN="${CACHE_IDLE_MIN:-1440}"
IDLE_NM_DAYS="${IDLE_NM_DAYS:-7}"
# untracked jetables : ne bloquent pas la suppression d'un worktree par ailleurs propre
ALLOW='^(\.playwright-mcp|node_modules|\.turbo|dist|build|coverage)(/|$)'
# ignorés régénérables : `git worktree remove` supprime les fichiers ignorés sans --force et
# sans les signaler ; tout autre ignoré (.env, scripts locaux, rapports, réglages locaux)
# conserve le worktree. Liste = sorties de build, caches d'outils, `.husky/_/` (hooks
# générés), `audit/cache/` (« regenerated via npm run audit:inventory », .gitignore) et
# `.claude/.session-log-state/` (marqueurs des hooks Stop, propres au worktree).
# Un dossier propre à un outil est jetable à toute profondeur (`.pytest_cache/` s'ignore
# lui-même par un `.gitignore` interne, donc git liste ses entrées une à une). Un nom
# générique (`dist`, `build`, `coverage`) n'est accepté que pour l'entrée elle-même
# (`pkg/dist/`) : `tools/build/.env`, ignoré dans un dossier source suivi, reste non régénérable.
ALLOW_IGNORED='(^|/)(node_modules|\.turbo|\.nyc_output|__pycache__|\.pytest_cache|\.ruff_cache|\.hypothesis|\.react-router)(/|$)|(^|/)(dist|build|coverage)/?$|(^|/)\.eslintcache$|\.tsbuildinfo$|^\.husky/_/|^audit/cache/|^\.claude/\.session-log-state/'
MAIN_REF=refs/remotes/origin/main

# Plafond au-dessus du nombre total de PR du dépôt (1969 le 2026-11-17) : avec 1000, les PR
# les plus anciennes sortaient de la fenêtre et leurs branches passaient « sans PR ».
PR_LIMIT="${PR_LIMIT:-5000}"
REPORT_MIN_HOURS="${REPORT_MIN_HOURS:-24}"
REPORT_DIR="${REPORT_DIR:-$HOME/mandats/_rapports}"
MANDATES_DIR="${MANDATES_DIR:-$HOME/mandats}"
REPORT_REPOS="${REPORT_REPOS:-$REPO_ROOT:/opt/automecanik/automecanik-wiki:/opt/automecanik/automecanik-raw:$HOME/pilotage-claude-code}"

bins=(git jq)
[[ "$MODE" == --report* ]] || bins+=(tmux)
[[ $OBSERVE -eq 1 ]] || bins+=(gh)
for bin in "${bins[@]}"; do
  command -v "$bin" >/dev/null 2>&1 || { FAILURE="'$bin' requis mais absent"; echo "FATAL: $FAILURE" >&2; exit 2; }
done
# Réglage lu avant toute action : 0 ou une valeur non numérique retirerait tout node_modules.
if ! [[ "$IDLE_NM_DAYS" =~ ^[1-9][0-9]*$ ]]; then
  FAILURE="IDLE_NM_DAYS invalide (entier ≥ 1 attendu) — rien n'est fait"; echo "FATAL: $FAILURE" >&2; exit 2
fi

cd "$REPO_ROOT"
IFS=: read -r -a ROOTS <<<"${PRUNE_ROOTS:-$REPO_ROOT/.claude/worktrees/:$HOME/worktrees/claude-:${TMPDIR:-/tmp}/claude-$(id -u)/}"
# Une entrée vide couvrirait tous les chemins : elle est ignorée.
managed() { local r; for r in "${ROOTS[@]}"; do [[ -n "$r" && "$1" == "$r"* ]] && return 0; done; return 1; }

# Enregistrements `chemin NUL ref NUL détachée NUL verrouillée NUL` : le format -z garde
# intacts les chemins contenant espaces ou tabulations.
list_worktrees() {
  local line p="" b="" d=0 l=0
  git worktree list --porcelain -z | while IFS= read -r -d '' line; do
    case "$line" in
      "worktree "*)       p="${line#worktree }"; b=""; d=0; l=0;;
      "branch "*)         b="${line#branch }";;
      detached)           d=1;;
      locked|"locked "*)  l=1;;
      "") [[ -n "$p" ]] && printf '%s\0%s\0%s\0%s\0' "$p" "$b" "$d" "$l"; p="";;
    esac
  done
}

# Les sessions mandat-XX démarrent souvent à la racine du dépôt.
# Une correspondance est un motif de conservation, jamais une preuve de fin de mandat.
read_sessions() {
  local names name
  MANDATES=()
  if ! names="$(tmux list-sessions -F '#{session_name}' 2>/dev/null)"; then
    FAILURE="sessions tmux illisibles"
    echo "FATAL: $FAILURE" >&2
    return 1
  fi
  while IFS= read -r name; do
    if [[ "$name" =~ ^mandat-([A-Za-z]{1,4}[0-9]*)$ ]]; then MANDATES+=("${BASH_REMATCH[1]^^}"); fi
  done <<< "$names"
}

active_mandate() {
  local value="${1^^}" key
  # Un sigle en majuscules est prioritaire. En minuscules, exiger un préfixe
  # explicite pour éviter de confondre le mot anglais « is » avec le mandat IS.
  for key in "${MANDATES[@]}"; do
    if [[ "$1" =~ (^|[^[:alnum:]])${key}[0-9]*([^[:alnum:]]|$) ]]; then
      printf '%s' "$key"
      return 0
    fi
  done
  for key in "${MANDATES[@]}"; do
    if [[ "$value" =~ (^|[^A-Z0-9])(MANDATS?|APP|CLAUDE|MONO)[/_-]${key}[0-9]*([^A-Z0-9]|$) ]]; then
      printf '%s' "$key"
      return 0
    fi
  done
  return 1
}

# État des PR d'un dépôt GitHub, en un appel ; faux si la liste est illisible.
read_pr_state() { # $1=slug $2=fichier de sortie
  gh pr list --repo "$1" --state all --json number,state,headRefName,headRefOid,isCrossRepository --limit "$PR_LIMIT" > "$2" \
    && jq -e 'type == "array" and all(.[]; (.isCrossRepository | type) == "boolean")' "$2" >/dev/null 2>&1
}

pr_info() { # $1=branch [$2=n] -> "STATE<TAB>headRefOid" (priorité aux PR ouvertes, puis à la plus récente)
  # Avec un 2e argument : "STATE<TAB>numéro<TAB>headRefOid" (rapport des non publiés).
  jq -r --arg b "$1" --arg n "${2:-}" '[.[]|select(.headRefName==$b)] | sort_by(.state=="OPEN",.number) | last
    | if .isCrossRepository then .state="FORK" else . end
    | if . == null then "NO-PR\t"
      else "\(.state)\t\(if $n == "" then "" else "\(.number)\t" end)\(.headRefOid // "")" end' "$PRSTATE"
}

# ============================================================
# RAPPORT — worktrees au travail non publié
# ============================================================
# Décision 85 : un worktree part dès que sa PR est fusionnée ou fermée, « sauf modifications non
# publiées signalées ». Ce rapport est le signalement. Lecture seule : ni fetch, ni commit, ni
# push, ni retrait ; seul le fichier du rapport est écrit, hors de tout worktree.
# Est non publié : un fichier suivi modifié, un fichier non suivi hors $ALLOW, un commit absent de
# toute référence distante et de la tête d'une PR ouverte ou fusionnée. Ce sont des motifs
# PRESERVE de la passe 1, lus avec les mêmes commandes : un worktree signalé n'est jamais retiré.
report_warn() { # compté par report_outcome en --apply (manifeste), sur stderr sinon
  if [[ -n "$LOG" ]]; then echo "WARN    rapport : $*" | tee -a "$LOG" >&2; else echo "WARN    rapport : $*" >&2; fi
}

report_date() { if [[ "$1" =~ ^[0-9]+$ ]]; then date -u -d "@$1" '+%Y-%m-%d %H:%M'; else printf '?'; fi; }

# Lettre de mandat -> « lettre<TAB>source ». Sources, par ordre de certitude : dossier (chemin
# sous $MANDATES_DIR/<L>/), attribution (scripts/agents/worktree-claim.sh), nom (lettre d'un
# dossier de $MANDATES_DIR portée par le nom du worktree ou de la branche, règle d'active_mandate).
report_mandate() { # $1=chemin $2=branche $3=gitdir
  local rel tok up base="${1##*/}"
  local -a MANDATES=()
  if [[ "$1" == "$MANDATES_DIR"/* ]]; then
    rel="${1#"$MANDATES_DIR"/}"; printf '%s\tdossier' "${rel%%/*}"; return 0
  fi
  if [[ -n "$3" && -f "$3/agent-claim.json" ]] \
     && up="$(jq -er '.mission | strings | select(test("^[A-Za-z0-9][A-Za-z0-9._-]{0,39}$"))' "$3/agent-claim.json" 2>/dev/null)"; then
    printf '%s\tattribution' "$up"; return 0
  fi
  for tok in $(tr -c '[:alnum:]' ' ' <<<"$base $2"); do
    [[ "$tok" =~ ^[A-Za-z]{1,4}[0-9]*$ ]] || continue
    up="${tok^^}"
    if [[ -d "$MANDATES_DIR/$up" ]]; then MANDATES+=("$up"); fi
  done
  if (( ${#MANDATES[@]} )) && up="$(active_mandate "$base $2")"; then printf '%s\tnom' "$up"; fi
  return 0
}

# Une ligne TSV par worktree au travail non publié, rien si tout est publié. Lit de l'appelant :
# prs (fichier d'état des PR, vide si illisible), pr_note, now, min_s.
# Champs : S|R, dernière modification, dépôt, chemin, branche, mandat, source, suivis modifiés,
# non suivis, commits, plus ancien élément non publié, PR, puis les deux dates lisibles.
report_row() { # $1=nom du dépôt $2=chemin $3=branche (vide : HEAD détachée)
  local name="$1" path="$2" br="$3" gd rec xy f st="" num="" oid="" pr="—" up n=0 tracked=0 untrk=0
  local old="" new="" cold="" cnew="" label flag=S letter="" lsrc="" shown brs
  local fmt='%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n'
  local -a excl=(--remotes)
  shown="${path//[$'\t\n']/ }"; shown="${shown//|/\\|}"
  brs="${br//[$'\t\n']/ }"; brs="${brs//|/\\|}"
  gd="$(git -C "$path" rev-parse --absolute-git-dir 2>/dev/null || true)"
  if [[ -n "$br" && -n "$prs" ]]; then
    IFS=$'\t' read -r st num oid < <(PRSTATE="$prs" pr_info "$br" n) || true
    case "$st" in
      OPEN) pr="#$num ouverte";; MERGED) pr="#$num fusionnée";; CLOSED) pr="#$num fermée";; FORK) pr="#$num (fork)";;
    esac
    # La tête d'une PR ouverte ou fusionnée est publiée, même si la branche distante a disparu.
    if [[ "$st" == MERGED || "$st" == OPEN ]] && [[ -n "$oid" ]] && git -C "$path" cat-file -e "$oid^{commit}" 2>/dev/null; then
      excl+=("$oid")
    fi
  elif [[ -n "$br" ]]; then
    pr="$pr_note"
  fi
  # Un statut illisible n'est jamais lu comme « propre » : le worktree est signalé tel quel.
  if [[ -z "$gd" ]] \
     || ! git --no-optional-locks -C "$path" status --porcelain=v1 -z --untracked-files=normal --ignore-submodules=none > "$REPORT_TMP/status" 2>/dev/null \
     || ! n="$(git -C "$path" rev-list --count HEAD --not "${excl[@]}" 2>/dev/null)"; then
    IFS=$'\t' read -r letter lsrc < <(report_mandate "$path" "$br" "$gd") || true
    # shellcheck disable=SC2059
    printf "$fmt" S "" "$name" "$shown" "$brs" "${letter//[$'\t\n|']/ }" "$lsrc" illisible '?' '?' "" "$pr" '?' '?'
    return 0
  fi
  : > "$REPORT_TMP/paths"
  while IFS= read -r -d '' rec; do
    xy="${rec:0:2}"; f="${rec:3}"
    if [[ "$xy" == '??' ]]; then
      if [[ "$f" =~ $ALLOW ]]; then continue; fi
      untrk=$((untrk+1))
    else
      tracked=$((tracked+1))
      # Renommage ou copie : le champ suivant est le chemin d'origine, pas une entrée.
      if [[ "$xy" == *[RC]* ]]; then IFS= read -r -d '' rec || true; fi
    fi
    printf '%s\0' "$path/${f%/}" >> "$REPORT_TMP/paths"
  done < "$REPORT_TMP/status"
  (( tracked + untrk + n > 0 )) || return 0

  label="$n"
  if [[ -n "$br" ]]; then
    up="$(git -C "$path" for-each-ref --format='%(upstream)' "refs/heads/$br" 2>/dev/null || true)"
    if ! { [[ "$up" == refs/remotes/*/"$br" ]] && git -C "$path" show-ref --verify --quiet "$up"; } \
       && ! git -C "$path" show-ref --verify --quiet "refs/remotes/origin/$br"; then
      label="sans amont"; if (( n > 0 )); then label="sans amont ($n)"; fi
    fi
  fi
  # Âge : dates de modification des fichiers (aucun nom de fichier ne sort du script), à défaut
  # celle de l'index (suppressions seules) ; dates des commits non publiés.
  if [[ -s "$REPORT_TMP/paths" ]]; then
    read -r old new < <(xargs -0 -r stat -c %Y -- < "$REPORT_TMP/paths" 2>/dev/null | sort -n | sed -n '1p;$p' | paste -sd' ' -) || true
    if [[ -z "$old" ]]; then old="$(stat -c %Y "$gd/index" 2>/dev/null || true)"; new="$old"; fi
  fi
  if (( n > 0 )); then
    read -r cold cnew < <(git -C "$path" log --format=%ct HEAD --not "${excl[@]}" 2>/dev/null | sort -n | sed -n '1p;$p' | paste -sd' ' -) || true
    if [[ -n "$cold" ]] && { [[ -z "$old" ]] || (( cold < old )); }; then old="$cold"; fi
    if [[ -n "$cnew" ]] && { [[ -z "$new" ]] || (( cnew > new )); }; then new="$cnew"; fi
  fi
  if [[ -n "$old" ]] && (( now - old <= min_s )); then flag=R; fi
  IFS=$'\t' read -r letter lsrc < <(report_mandate "$path" "$br" "$gd") || true
  # shellcheck disable=SC2059
  printf "$fmt" "$flag" "$new" "$name" "$shown" "$brs" "${letter//[$'\t\n|']/ }" "$lsrc" "$tracked" "$untrk" "$label" "$old" "$pr" \
    "$(report_date "$new")" "$(report_date "$old")"
}

report_table() { # $1=S|R $2=public (0|1) $3=fichier des lignes ; le plus récemment modifié d'abord
  if ! grep -q "^$1"$'\t' "$3"; then echo "Aucun."; return 0; fi
  if [[ "$2" -eq 1 ]]; then
    echo "| Dépôt | Mandat | Branche | Suivis modifiés | Non suivis | Commits non poussés | Dernière modification | Non publié depuis | PR |"
    echo "|---|---|---|---|---|---|---|---|---|"
  else
    echo "| Dépôt | Worktree | Mandat | Branche | Suivis modifiés | Non suivis | Commits non poussés | Dernière modification | Non publié depuis | PR |"
    echo "|---|---|---|---|---|---|---|---|---|---|"
  fi
  sort -t$'\t' -k2,2nr -k4,4 "$3" | awk -F'\t' -v flag="$1" -v pub="$2" 'BEGIN { q = sprintf("%c", 96) } $1 == flag {
    m = ($6 == "" ? "—" : $6 ($7 == "dossier" ? "" : " (" $7 ")"))
    b = ($5 == "" ? "(HEAD détachée)" : q $5 q)
    printf "| %s |", $3
    if (pub != 1) printf " %s%s%s |", q, $4, q
    printf " %s | %s | %s | %s | %s | %s | %s | %s |\n", m, b, $8, $9, $10, $13, $14, $12 }'
}

# $1 = --report : fichier daté $REPORT_DIR/non-publies-AAAAMMJJ.md (date UTC).
# $1 = --report-public : sortie standard, sans chemin ni ligne d'origine (dépôt public).
unpublished_report() {
  local mode="$1" main_prs="$PRSTATE" now min_s rows repo name slug prs pr_note path ref det locked out stamp
  local examined=0 gone=0 flagged=0 recent=0 unread=0 i=0 pub=0 letter line
  local -a repos notes=()
  if [[ "$mode" == --report-public ]]; then pub=1; fi
  if ! [[ "$REPORT_MIN_HOURS" =~ ^[0-9]+$ ]]; then report_warn "REPORT_MIN_HOURS invalide (entier attendu)"; return 1; fi
  REPORT_TMP="$(mktemp -d)" || { report_warn "dossier temporaire impossible"; return 1; }
  rows="$REPORT_TMP/rows"; : > "$rows"
  now="$(date +%s)"; min_s=$((REPORT_MIN_HOURS * 3600))
  IFS=: read -r -a repos <<<"$REPORT_REPOS"
  for repo in "${repos[@]}"; do
    [[ -n "$repo" ]] || continue
    name="${repo##*/}"; i=$((i+1))
    if ! git -C "$repo" rev-parse --git-dir >/dev/null 2>&1; then
      notes+=("dépôt absent ou illisible : $name"); report_warn "dépôt absent ou illisible : $name"; continue
    fi
    # PR : le dépôt principal garde $REPO (et l'état déjà lu en --apply) ; les autres dépôts
    # sont lus d'après leur remote GitHub, « — » s'ils n'en ont pas.
    prs=""; pr_note="—"
    if [[ "$repo" == "$REPO_ROOT" ]]; then slug="$REPO"
    else
      slug="$(git -C "$repo" remote get-url origin 2>/dev/null | sed -nE 's#^.*github\.com[:/]([^/]+/[^/]+)$#\1#p')"; slug="${slug%.git}"
    fi
    if [[ -z "$slug" ]]; then :
    elif [[ "$repo" == "$REPO_ROOT" && -n "$main_prs" ]]; then prs="$main_prs"
    elif read_pr_state "$slug" "$REPORT_TMP/prs.$i" 2>/dev/null; then prs="$REPORT_TMP/prs.$i"
    else
      pr_note="illisible"; notes+=("état des PR illisible : $name"); report_warn "état des PR illisible : $name"
    fi
    while IFS= read -r -d '' path && IFS= read -r -d '' ref && IFS= read -r -d '' det && IFS= read -r -d '' locked; do
      examined=$((examined+1))
      if [[ ! -d "$path" ]]; then gone=$((gone+1)); continue; fi
      if [[ "$det" == 1 ]]; then ref=""; fi
      report_row "$name" "$path" "${ref#refs/heads/}" >> "$rows"
    done < <(cd "$repo" && list_worktrees)
  done
  flagged="$(grep -c $'^S\t' "$rows" || true)"
  recent="$(grep -c $'^R\t' "$rows" || true)"
  unread="$(awk -F'\t' '$8 == "illisible"' "$rows" | wc -l)"
  stamp="$(report_date "$now")"
  {
    echo "# Worktrees au travail non publié — ${stamp% *}"
    echo
    echo "Relevé du $stamp UTC par \`prune-merged-worktrees.sh $mode\`, en lecture seule. Est signalé un worktree dont le travail non publié (fichiers suivis modifiés, fichiers non suivis hors caches, commits absents du dépôt distant) a plus de $REPORT_MIN_HOURS h. Heures en UTC."
    echo
    echo "- Worktrees examinés : $examined, dont $gone au dossier disparu"
    echo "- Signalés : $flagged, dont $unread au statut illisible"
    echo "- Non publiés depuis moins de $REPORT_MIN_HOURS h : $recent"
    for line in "${notes[@]}"; do echo "- Lecture incomplète : $line"; done
    echo
    echo "## Signalés (plus de $REPORT_MIN_HOURS h)"
    echo
    report_table S "$pub" "$rows"
    echo
    echo "## Moins de $REPORT_MIN_HOURS h"
    echo
    report_table R "$pub" "$rows"
    if (( ! pub )); then
      echo; echo "## Mandats cités"; echo
      echo "Première ligne du fichier \`origine\` de chaque mandat."
      echo
      cut -f6 "$rows" | sort -u | while IFS= read -r letter; do
        [[ -n "$letter" ]] || continue
        line=""
        if [[ -f "$MANDATES_DIR/$letter/origine" ]] && { IFS= read -r line < "$MANDATES_DIR/$letter/origine" || [[ -n "$line" ]]; }; then
          echo "- **$letter** : $line"
        else
          echo "- **$letter** : fichier \`origine\` absent"
        fi
      done
    fi
    echo
    echo "## Limites"
    echo
    echo "- Le rapport ne lance aucun \`git fetch\` : l'état distant est celui du dernier fetch de chaque dépôt."
    echo "- L'âge se lit sur la date de modification des fichiers et des dossiers non suivis, et sur la date des commits : un fichier réécrit depuis moins de $REPORT_MIN_HOURS h masque une modification plus ancienne."
    echo "- Commits non poussés : commits absents des références distantes connues et de la tête de la PR ; quand cette tête n'est pas dans le dépôt local (branche distante supprimée après fusion, PR mise à jour ailleurs), les commits locaux restent comptés."
    echo "- Mandat suivi de « (nom) » : lettre déduite du nom du worktree ou de la branche, à confirmer. « (attribution) » : lue dans l'attribution du worktree."
  } > "$REPORT_TMP/report.md"
  if (( pub )); then
    cat "$REPORT_TMP/report.md"
  else
    out="$REPORT_DIR/non-publies-$(date -u -d "@$now" +%Y%m%d).md"
    if ! { mkdir -p "$REPORT_DIR" && cp "$REPORT_TMP/report.md" "$out.tmp.$$" && mv -f "$out.tmp.$$" "$out"; }; then
      report_warn "écriture impossible : $out"; rm -rf "$REPORT_TMP"; REPORT_TMP=""; return 1
    fi
    line="RAPPORT non publiés : $flagged signalé(s), $recent de moins de $REPORT_MIN_HOURS h, $examined worktrees examinés → $out"
    if [[ -n "$LOG" ]]; then echo "$line" | tee -a "$LOG"; else echo "$line"; fi
  fi
  REPORT_FLAGGED="$flagged"
  rm -rf "$REPORT_TMP"; REPORT_TMP=""
  return 0
}

if [[ "$MODE" == --report* ]]; then
  if unpublished_report "$MODE"; then exit 0; fi
  exit 1
fi

# Inventaire indépendant du périmètre de retrait. La sortie est un tableau JSON.
# Le séparateur NUL préserve espaces, tabulations et retours à la ligne des chemins.
read_sessions
if [[ "$MODE" == --inventory ]]; then
  list_worktrees | while IFS= read -r -d '' path && IFS= read -r -d '' ref &&
      IFS= read -r -d '' det && IFS= read -r -d '' locked; do
    scope=other
    if [[ "$path" == "$REPO_ROOT" ]]; then scope=primary
    elif managed "$path/"; then scope=managed; fi
    key="$(active_mandate "$path ${ref#refs/heads/}" || true)"
    printf '%s\0' "$path" "${ref#refs/heads/}" "$scope" "$det" "$locked" "$key" "$([[ -d "$path" ]] && echo 1 || echo 0)"
  done | jq -Rs 'split("\u0000") | if last == "" then .[:-1] else . end |
    if length == 0 or length % 7 != 0 then error("inventaire Git incomplet") else
      [range(0; length; 7) as $i | {path:.[$i], branch:.[$i+1], scope:.[$i+2],
        detached:(.[$i+3]=="1"), locked:(.[$i+4]=="1"), mandate:.[$i+5], present:(.[$i+6]=="1")}]
    end'
  exit 0
fi

TS="$(date +%Y%m%d-%H%M%S)"
LOG="$LOG_DIR/worktree-cleanup-$TS.log"
PRSTATE="$(mktemp)"

mode_label="DRY-RUN (aucune suppression — utiliser --apply pour agir)"
[[ $APPLY -eq 1 ]] && mode_label="APPLY"
echo "=== prune-merged-worktrees — $mode_label — $TS ===" | tee "$LOG"
echo "INFO    périmètre : ${ROOTS[*]}" | tee -a "$LOG"

# --- Manifeste de récupération (SHAs) AVANT toute action ---
{
  echo "# Recovery manifest $TS — repo=$REPO mode=$mode_label"
  echo "## git worktree list"; git worktree list
  echo "## git branch -vv"; git branch -vv
} >> "$LOG"

# --- Registrations de worktrees dont le dossier a disparu ---
# Listées, jamais élaguées (voir fin de passe 1). Le dry-run ne touche pas non plus aux refs distantes.
git worktree prune --dry-run --verbose 2>&1 | sed 's/^/KEEP-REG (conservée ; sortie de prune --dry-run) /' | tee -a "$LOG"
if [[ $APPLY -eq 1 ]]; then
  git fetch --prune origin --quiet \
    || echo "WARN    fetch échoué — origin/main local potentiellement périmé (décisions plus conservatrices)" | tee -a "$LOG"
else
  echo "INFO    dry-run : pas de fetch — origin/main local = $(git rev-parse --short "$MAIN_REF" 2>/dev/null || echo '?')" | tee -a "$LOG"
fi

# --- État PR batché : 1 seul appel ; sans état PR lisible, rien n'est supprimé ---
if ! read_pr_state "$REPO" "$PRSTATE"; then
  FAILURE="état des PR illisible (gh pr list) — aucune suppression"
  echo "FATAL   $FAILURE" | tee -a "$LOG" >&2
  exit 1
fi
pr_count="$(jq 'length' "$PRSTATE")"
if [[ "$pr_count" -ge "$PR_LIMIT" ]]; then
  echo "WARN    gh pr list : plafond de $PR_LIMIT PR atteint — les PR plus anciennes sont lues comme « sans PR » (conservées)" | tee -a "$LOG"
fi

# Le travail au bout de la branche est-il conservé ailleurs ?
#   MERGED : la pointe est la tête de la PR (squash compris), un ancêtre de cette tête, ou déjà
#            dans origin/main. Ancêtre : la PR a reçu ensuite des commits poussés d'ailleurs (fusion
#            de main et projections par resync-pr.sh) ; GitHub garde la tête fusionnée (refs/pull/N/head).
#   CLOSED : seulement si déjà dans origin/main (une PR fermée non fusionnée n'a rien conservé).
# Un commit ajouté APRÈS la tête de la PR (ex. entrée log auto) n'est conservé nulle part.
tip_published() { # $1=state $2=sha $3=headRefOid
  git merge-base --is-ancestor "$2" "$MAIN_REF" 2>/dev/null && return 0
  [[ "$1" == "MERGED" && -n "$3" ]] || return 1
  # Tête absente localement : ascendance invérifiable, donc non publiée.
  [[ "$2" == "$3" ]] || git merge-base --is-ancestor "$2" "$3" 2>/dev/null
}

extra_commits() { # $1=sha $2=headRefOid -> nombre de commits au-delà de la tête de PR, ou '?'
  if [[ -n "$2" ]] && git cat-file -e "$2^{commit}" 2>/dev/null; then
    git rev-list --count "$2..$1" 2>/dev/null || echo '?'
  else
    echo '?'
  fi
}

# Un processus (lisible par cet utilisateur) dont le répertoire courant est dans le worktree
# = session active. Les processus d'autres utilisateurs ne sont pas visibles : limite connue.
in_use_pid() { # $1=path -> PID sur stdout si occupé
  local link cwd pid real seen=0
  real="$(realpath -e -- "$1" 2>/dev/null)" || { echo unknown; return 0; }
  # Une lecture groupée par contrôle. Les NUL protègent les chemins multilignes.
  # Un processus peut disparaître en cours de lecture. Les autres comptes
  # peuvent être illisibles, comme avec readlink sur chaque PID.
  while IFS= read -r -d '' link; do
    if ! IFS= read -r -d '' cwd || [[ ! "$link" =~ ^/proc/([0-9]+)/cwd$ ]]; then
      echo unknown; return 0
    fi
    pid="${BASH_REMATCH[1]}"
    [[ -n "$cwd" ]] || continue
    seen=1
    if [[ "$cwd" == "$real" || "$cwd" == "$real"/* ]]; then echo "$pid"; return 0; fi
  done < <(find /proc/[0-9]*/cwd -maxdepth 0 -type l -printf '%p\0%l\0' 2>/dev/null)
  if [[ "$seen" == 0 ]]; then echo unknown; return 0; fi
  return 1
}

# Passe 4 : répertoire courant, fichier ouvert, exécutable ou bibliothèque chargée dans le worktree
# (même contrôle que dedup-worktree-node-modules.sh). On lit la SORTIE, jamais le code retour : sous
# pipefail, le awk qui s'arrête au premier résultat coupe find/cat (SIGPIPE) et find sort en 1 sur
# les processus illisibles d'autres utilisateurs. Chemin illisible = occupé.
busy() { # $1=path
  local rp hit
  rp="$(realpath -e -- "$1" 2>/dev/null)" || return 0
  hit="$( { find /proc/[0-9]*/exe /proc/[0-9]*/cwd /proc/[0-9]*/fd/ -maxdepth 1 -printf '%l\n' 2>/dev/null
            cat /proc/[0-9]*/maps 2>/dev/null | awk 'NF>=6{print $6}'; } \
          | awk -v p="$rp" '$0==p || index($0, p"/")==1 {print "x"; exit}' || true)"
  [[ -n "$hit" ]]
}

# Dossiers node_modules réels : racine, workspaces de premier niveau, packages/* ; jamais un lien.
nm_dirs() { # $1=path
  local p
  for p in "$1/node_modules" "$1"/*/node_modules "$1"/packages/*/node_modules; do
    [[ -d "$p" && ! -L "$p" ]] && printf '%s\n' "$p"
  done
  return 0
}

# Activité récente : dossier racine, index et reflog HEAD du worktree (un commit ou un
# `git add` récents ne modifient pas la date du dossier racine).
last_activity() { # $1=path -> epoch
  local gd t max=0
  gd="$(git -C "$1" rev-parse --absolute-git-dir 2>/dev/null || true)"
  for t in "$1" ${gd:+"$gd/index" "$gd/logs/HEAD" "$gd/HEAD"}; do
    [[ -e "$t" ]] || continue
    t="$(stat -c %Y "$t")"; (( t > max )) && max=$t
  done
  echo "$max"
}

CUR="$(git symbolic-ref --short HEAD 2>/dev/null || echo '')"
NOW="$(date +%s)"
# Worktrees que la passe 1 retirerait (essai à blanc) : la passe 4 ne les compte pas une 2e fois.
declare -A P1_WOULD=()

# Rapport quotidien des non publiés, sur la planification du nettoyage et avant tout retrait.
# Un rapport en échec n'arrête pas le nettoyage : il passe le bilan en warn.
if [[ $APPLY -eq 1 ]]; then
  unpublished_report --report || report_warn "non produit"
fi

# ============================================================
# PASSE 1 — worktrees
# ============================================================
echo "--- Passe 1 : worktrees ---" | tee -a "$LOG"
while IFS= read -r -d '' path && IFS= read -r -d '' ref && IFS= read -r -d '' det && IFS= read -r -d '' locked; do
  [[ "$path" == "$REPO_ROOT" ]] && continue
  managed "$path/" || { echo "KEEP    other-manager    $path" | tee -a "$LOG"; continue; }
  if key="$(active_mandate "$path ${ref#refs/heads/}")"; then
    echo "KEEP    tmux-mandate=$key $path" | tee -a "$LOG"; continue
  fi
  [[ "$det" == "1" || -z "$ref" ]] && { echo "KEEP    detached         $path" | tee -a "$LOG"; continue; }
  br="${ref#refs/heads/}"
  IFS=$'\t' read -r st oid < <(pr_info "$br")
  case "$st" in
    MERGED|CLOSED) ;;
    OPEN)    echo "KEEP    PR-OPEN          $br" | tee -a "$LOG"; continue;;
    NO-PR)   echo "KEEP    no-PR            $br" | tee -a "$LOG"; continue;;
    *)       echo "KEEP    state=$st        $br" | tee -a "$LOG"; continue;;
  esac
  [[ -d "$path" ]] || { echo "KEEP    missing-dir      $br (registration prunable)" | tee -a "$LOG"; continue; }
  # MERGED ou CLOSED — un verrou (attribution de mission, verrou manuel) prime sur tout.
  if [[ "$locked" == "1" ]]; then echo "SKIP    $st+LOCKED        $br" | tee -a "$LOG"; continue; fi
  gd="$(git -C "$path" rev-parse --absolute-git-dir 2>/dev/null || true)"
  # Attribution de mission (scripts/agents/worktree-claim.sh), même si son verrou a manqué.
  if [[ -z "$gd" || -e "$gd/agent-claim.json" ]]; then echo "SKIP    $st+claimed-or-unreadable $br" | tee -a "$LOG"; continue; fi
  if pid="$(in_use_pid "$path")"; then echo "SKIP    $st+in-use(pid=$pid) $br" | tee -a "$LOG"; continue; fi
  # Sous-module peuplé : ses commits locaux et ses ignorés vivent sous ce worktree, et
  # git status ne voit pas un commit hors de la révision enregistrée. Décision humaine.
  if [[ -d "$gd/modules" ]]; then echo "PRESERVE $st+submodules $br" | tee -a "$LOG"; continue; fi
  # Inspecter l'arbre de travail — un statut illisible n'est JAMAIS lu comme « propre ».
  # stderr n'est pas journalisé : il peut nommer des fichiers.
  if ! porc="$(git --no-optional-locks -C "$path" status --porcelain=v1 --untracked-files=normal --ignored=matching --ignore-submodules=none 2>/dev/null)" \
     || ! lsv="$(git --no-optional-locks -C "$path" ls-files -v 2>/dev/null)"; then
    echo "PRESERVE $st+status-error $br" | tee -a "$LOG"; continue
  fi
  # skip-worktree (S) ou assume-unchanged (minuscule) : une modification locale de ces
  # fichiers suivis est invisible à git status et serait supprimée avec le worktree.
  flagged="$(printf '%s\n' "$lsv" | grep -cE '^([a-z]|S) ' || true)"
  if [[ "$flagged" -gt 0 ]]; then echo "PRESERVE $st+index-flags($flagged) $br" | tee -a "$LOG"; continue; fi
  # Toute ligne hors « ?? » / « !! » est un changement suivi (M, T, A, D, R, C, U, dans les deux colonnes).
  tracked="$(printf '%s\n' "$porc" | grep -cvE '^(\?\? |!! |$)' || true)"
  untrk="$(printf '%s\n' "$porc" | grep -c '^?? ' || true)"
  bad_untrk="$(printf '%s\n' "$porc" | grep '^?? ' | sed 's/^?? //' | grep -vcE "$ALLOW" || true)"
  bad_ign="$(printf '%s\n' "$porc" | grep '^!! ' | sed 's/^!! //' | grep -vcE "$ALLOW_IGNORED" || true)"
  if [[ "$tracked" -gt 0 ]]; then echo "PRESERVE $st+tracked($tracked) $br" | tee -a "$LOG"; continue; fi
  mmin=$(( (NOW - $(last_activity "$path")) / 60 ))
  if [[ "$mmin" -lt "$RECENT_MIN" ]]; then echo "SKIP    $st+recent(${mmin}m) $br" | tee -a "$LOG"; continue; fi
  if [[ "$untrk" -gt 0 && "$bad_untrk" -gt 0 ]]; then echo "PRESERVE $st+untrk-nonephem $br" | tee -a "$LOG"; continue; fi
  # Compte seulement : ni nom ni contenu d'un fichier ignoré dans le journal.
  if [[ "$bad_ign" -gt 0 ]]; then echo "PRESERVE $st+ignored-nonregen($bad_ign) $br" | tee -a "$LOG"; continue; fi

  sha="$(git -C "$path" rev-parse HEAD 2>/dev/null || echo '?')"
  # Retirer le worktree ne perd rien de commité (la branche reste), mais on garde worktree
  # et branche ensemble tant que la pointe n'est pas conservée ailleurs (passe 2 idem).
  if ! tip_published "$st" "$sha" "$oid"; then
    why="not-in-main"; [[ "$st" == "MERGED" ]] && why="tip≠PR-head(+$(extra_commits "$sha" "$oid"))"
    echo "PRESERVE $st+$why $br @ $sha" | tee -a "$LOG"; continue
  fi
  # Jamais --force : les untracked jetables (tous dans ALLOW à ce stade) sont retirés un par
  # un, puis git refait lui-même le contrôle de propreté. Une écriture arrivée après le
  # contrôle ci-dessus, ou un sous-module peuplé, fait donc refuser la suppression.
  jet="$(printf '%s\n' "$porc" | sed -n 's/^?? //p' | grep -E "$ALLOW" || true)"
  if [[ $APPLY -eq 1 ]]; then
    while IFS= read -r e; do
      [[ -n "$e" ]] && rm -rf -- "${path:?}/${e%/}"
    done <<<"$jet"
    if git worktree remove "$path" 2>>"$LOG"; then
      echo "REMOVED $st $br @ $sha" | tee -a "$LOG"
    else
      echo "FAIL    $st $br (git a refusé — laissé en place)" | tee -a "$LOG"
    fi
  else
    echo "WOULD-REMOVE $st ${jet:+(+untracked jetables)} $br @ $sha  $path" | tee -a "$LOG"
    P1_WOULD["$path"]=1
  fi
done < <(list_worktrees)

# Pas de `git worktree prune` : il est global au dépôt. `git worktree remove` a déjà retiré
# la registration de chaque worktree supprimé ci-dessus ; une registration « prunable »
# (dossier disparu) peut appartenir à un autre gestionnaire et être la seule référence d'un
# commit détaché. Elle reste signalée (KEEP) et son retrait est une décision humaine.

# ============================================================
# PASSE 2 — branches locales (worktree-less)
# ============================================================
echo "--- Passe 2 : branches locales ---" | tee -a "$LOG"
INWT="$(git worktree list --porcelain | awk '/^branch /{sub("refs/heads/","",$2);print $2}')"
del=0
read_sessions
while read -r br; do
  [[ "$br" == "$CUR" || "$br" == "main" ]] && continue
  printf '%s\n' "$INWT" | grep -qxF "$br" && continue
  IFS=$'\t' read -r st oid < <(pr_info "$br")
  if key="$(active_mandate "$br")"; then
    echo "REPORT-KEEP $br (tmux-mandate=$key)" >> "$LOG"; continue
  fi
  sha="$(git rev-parse "$br")"
  ahead="$(git rev-list --count "$MAIN_REF..refs/heads/$br" 2>/dev/null || echo '?')"
  if [[ "$st" == "MERGED" || "$st" == "CLOSED" ]] && tip_published "$st" "$sha" "$oid"; then
    if [[ $APPLY -eq 1 ]]; then
      git branch -D "$br" >>"$LOG" 2>&1 && { echo "BRANCH-DEL $br ($st) @ $sha" >> "$LOG"; del=$((del+1)); }
    else
      echo "WOULD-DEL-BRANCH $br ($st, ahead=$ahead) @ $sha" | tee -a "$LOG"; del=$((del+1))
    fi
  elif [[ "$st" == "MERGED" ]]; then
    echo "PRESERVE-BRANCH $br (MERGED mais pointe≠tête PR : +$(extra_commits "$sha" "$oid") commit(s) non conservés) @ $sha" | tee -a "$LOG"
  else
    echo "REPORT-KEEP $br (state=$st ahead=$ahead)" >> "$LOG"
  fi
done < <(git for-each-ref --format='%(refname:short)' refs/heads/)

# ============================================================
# PASSE 3 — caches marqués CACHEDIR.TAG dans les worktrees restants
# ============================================================
# Un cache d'outil marqué selon la Cache Directory Tagging Specification (Cargo `target/`,
# `.pytest_cache`, `.ruff_cache`) se régénère à la prochaine exécution de l'outil. Un worktree
# gardé par la passe 1 (PR ouverte, sans PR, récent) peut en porter plusieurs Go. Seul le
# dossier du cache part, si toutes ces conditions tiennent : signature en tête de CACHEDIR.TAG ;
# worktree géré, non verrouillé, sans attribution de mission, sans sous-module peuplé, sans
# processus dont le répertoire courant y est ; aucun fichier du dossier suivi ni non suivi hors
# ignorés ; aucune écriture depuis CACHE_IDLE_MIN minutes ; tout appartient à cet utilisateur.
# node_modules et .git ne sont pas parcourus. Une compilation lancée entre le contrôle et le
# retrait échoue et se relance : c'est la seule perte possible, et elle est régénérable.
echo "--- Passe 3 : caches marqués CACHEDIR.TAG ---" | tee -a "$LOG"
CACHE_SIG='Signature: 8a477f597d28d172789f06886806bc55'
cache_n=0; cache_mb=0
read_sessions
while IFS= read -r -d '' path && IFS= read -r -d '' ref && IFS= read -r -d '' det && IFS= read -r -d '' locked; do
  [[ "$path" == "$REPO_ROOT" || ! -d "$path" ]] && continue
  managed "$path/" || continue
  if active_mandate "$path ${ref#refs/heads/}" >/dev/null; then continue; fi
  label="${ref#refs/heads/}"; [[ -n "$label" ]] || label="(HEAD détachée)"
  # Dossiers triés : un parent précède ses descendants, qui partent avec lui.
  caches=()
  while IFS= read -r -d '' d; do
    [[ "$d" != "$path" && -d "$d" && ! -L "$d" ]] || continue
    [[ "$(head -c 43 -- "$d/CACHEDIR.TAG" 2>/dev/null)" == "$CACHE_SIG" ]] || continue
    nested=0; for c in "${caches[@]}"; do [[ "$d" == "$c"/* ]] && nested=1; done
    [[ $nested -eq 0 ]] && caches+=("$d")
  done < <(find "$path" \( -name node_modules -o -name .git \) -prune -o -name CACHEDIR.TAG -type f -print0 2>/dev/null \
             | sed -z 's|/CACHEDIR\.TAG$||' | LC_ALL=C sort -z)
  [[ ${#caches[@]} -gt 0 ]] || continue
  if [[ "$locked" == "1" ]]; then echo "CACHE-KEEP locked(${#caches[@]}) $label  $path" | tee -a "$LOG"; continue; fi
  gd="$(git -C "$path" rev-parse --absolute-git-dir 2>/dev/null || true)"
  if [[ -z "$gd" || -e "$gd/agent-claim.json" ]]; then echo "CACHE-KEEP claimed-or-unreadable(${#caches[@]}) $label  $path" | tee -a "$LOG"; continue; fi
  if [[ -d "$gd/modules" ]]; then echo "CACHE-KEEP submodules(${#caches[@]}) $label  $path" | tee -a "$LOG"; continue; fi
  if pid="$(in_use_pid "$path")"; then echo "CACHE-KEEP in-use(pid=$pid) $label  $path" | tee -a "$LOG"; continue; fi
  for d in "${caches[@]}"; do
    rel="${d#"$path"/}"
    # Un `.git` entre le worktree et le cache : dépôt ou worktree imbriqué, avec ses propres
    # verrou et sessions ; son ignore ne se lit pas depuis ce worktree.
    p="$d"; inner=0
    while [[ "$p" != "$path" ]]; do [[ -e "$p/.git" ]] && inner=1; p="${p%/*}"; done
    if [[ $inner -eq 1 ]]; then echo "CACHE-KEEP nested-repo $d" | tee -a "$LOG"; continue; fi
    # Statut illisible = conservé. stderr n'est pas journalisé : il peut nommer des fichiers.
    if ! cache_st="$(git --no-optional-locks -C "$path" status --porcelain=v1 --untracked-files=all --ignore-submodules=none -- ":(literal)$rel" 2>/dev/null)" \
       || ! cache_ls="$(git --no-optional-locks -C "$path" ls-files -- ":(literal)$rel" 2>/dev/null)"; then
      echo "CACHE-KEEP status-error $d" | tee -a "$LOG"; continue
    fi
    if [[ -n "$cache_st$cache_ls" ]]; then echo "CACHE-KEEP not-ignored $d" | tee -a "$LOG"; continue; fi
    # Un parcours en erreur (droits) n'est jamais lu comme « inactif ».
    if ! recent="$(find "$d" -mmin "-$CACHE_IDLE_MIN" -print -quit 2>/dev/null)" || [[ -n "$recent" ]]; then
      echo "CACHE-KEEP recent-or-unreadable $d" | tee -a "$LOG"; continue
    fi
    if ! foreign="$(find "$d" ! -user "$(id -u)" -print -quit 2>/dev/null)" || [[ -n "$foreign" ]]; then
      echo "CACHE-KEEP foreign-owner $d" | tee -a "$LOG"; continue
    fi
    mb="$(du -sm -- "$d" 2>/dev/null | cut -f1)"; mb="${mb:-0}"
    if [[ $APPLY -eq 1 ]]; then
      rm -rf --one-file-system -- "$d" 2>/dev/null || true
      if [[ -e "$d" ]]; then echo "CACHE-FAIL $d (retrait incomplet, cache régénérable)" | tee -a "$LOG"; continue; fi
      echo "CACHE-REMOVED ${mb} Mo $d ($label)" | tee -a "$LOG"
    else
      echo "WOULD-REMOVE-CACHE ${mb} Mo $d ($label)" | tee -a "$LOG"
    fi
    cache_n=$((cache_n+1)); cache_mb=$((cache_mb+mb))
  done
done < <(list_worktrees)

# ============================================================
# PASSE 4 — node_modules autonomes des worktrees inactifs
# ============================================================
# L'inactivité ne suffit pas. Refaire les contrôles sur les worktrees restants, y compris
# ceux que la passe 1 a écartés avant de vérifier l'état Git (sans PR, par exemple).
# Sans PR ou après fermeture, seule une pointe intégrée à origin/main est admise.
nm_guard() { # chemin, ref attendue, gitdir ; motif de conservation sur stdout
  local path=$1 ref=$2 gd=$3 st oid sha status flags
  if [[ -z "$ref" ]]; then echo detached; return; fi
  if [[ -e "$gd/locked" || -e "$gd/agent-claim.json" ]]; then echo locked-or-claimed; return; fi
  if [[ -d "$gd/modules" ]]; then echo submodules; return; fi
  if [[ "$(git -C "$path" symbolic-ref -q HEAD)" != "$ref" ]]; then echo ref-changed; return; fi
  if ! IFS=$'\t' read -r st oid < <(pr_info "${ref#refs/heads/}"); then echo pr-error; return; fi
  case "$st" in
    OPEN|FORK) echo "PR-$st"; return ;;
    NO-PR|MERGED|CLOSED) ;;
    *) echo pr-error; return ;;
  esac
  if [[ "$pr_count" -ge "$PR_LIMIT" ]]; then echo pr-limit; return; fi
  if ! status="$(git --no-optional-locks -C "$path" status --porcelain=v1 --untracked-files=normal --ignore-submodules=none)" ||
     ! flags="$(git -C "$path" ls-files -v | awk '/^([a-z]|S) / {flag=1} END {if(flag) print "masked"}')"; then
    echo status-error; return
  fi
  if [[ -n "$flags" ]]; then echo index-flags; return; fi
  if [[ -n "$status" ]]; then echo local-changes; return; fi
  if ! sha="$(git -C "$path" rev-parse --verify HEAD)" || ! tip_published "$st" "$sha" "$oid"; then
    echo unpublished-tip
  fi
}

# Blocs de 512 octets alloués. Un inode partagé ne compte qu'au dernier lien du lot.
# Pour un répertoire, st_nlink inclut les entrées « .. » des enfants.
# Simulation sur tout le lot. En application, les liens des dossiers déjà retirés
# ne figurent plus dans st_nlink. Ne créditer que les retraits réussis.
nm_net_bytes() {
  if [[ $# -eq 0 ]]; then echo 0; return; fi
  find "$@" -xdev -printf '%D:%i %n %b %y\n' |
    awk '$4 == "d" || $2 == 1 || ++seen[$1] == $2 { blocks += $3 }
         END { printf "%.0f\n", blocks * 512 }'
}

echo "--- Passe 4 : node_modules des worktrees inactifs depuis ${IDLE_NM_DAYS} j ---" | tee -a "$LOG"
nm_n=0; nm_targets=()
read_sessions
while IFS= read -r -d '' path && IFS= read -r -d '' ref && IFS= read -r -d '' det && IFS= read -r -d '' locked; do
  [[ "$path" == "$REPO_ROOT" || ! -d "$path" ]] && continue
  mapfile -t nms < <(nm_dirs "$path")
  [[ ${#nms[@]} -gt 0 ]] || continue
  label="${ref#refs/heads/}"; [[ -n "$label" ]] || label="(HEAD détachée)"
  if active_mandate "$path ${ref#refs/heads/}" >/dev/null; then continue; fi
  if ! managed "$path/"; then echo "NM-KEEP other-manager(${#nms[@]}) $label  $path" | tee -a "$LOG"; continue; fi
  if [[ -n "${P1_WOULD[$path]:-}" ]]; then echo "NM-KEEP worktree-would-remove $label  $path" | tee -a "$LOG"; continue; fi
  if [[ "$locked" == "1" ]]; then echo "NM-KEEP locked(${#nms[@]}) $label  $path" | tee -a "$LOG"; continue; fi
  gd="$(git -C "$path" rev-parse --absolute-git-dir 2>/dev/null || true)"
  if [[ -z "$gd" || -e "$gd/agent-claim.json" ]]; then echo "NM-KEEP claimed-or-unreadable(${#nms[@]}) $label  $path" | tee -a "$LOG"; continue; fi
  if busy "$path"; then echo "NM-KEEP in-use(${#nms[@]}) $label  $path" | tee -a "$LOG"; continue; fi
  # Dernier usage = la plus récente des dates ; une date illisible n'est jamais lue comme ancienne.
  last=""
  if t="$(stat -c %Y -- "$gd/index" 2>/dev/null)"; then
    last=$t
    for d in "${nms[@]}"; do
      f="$d/.package-lock.json"; [[ -f "$f" && ! -L "$f" ]] || f="$d"
      if ! t="$(stat -c %Y -- "$f" 2>/dev/null)"; then last=""; break; fi
      (( t > last )) && last=$t
    done
  fi
  if [[ -z "$last" ]]; then echo "NM-KEEP date-unreadable $label  $path" | tee -a "$LOG"; continue; fi
  now="$(date +%s)"; idle_d=$(( (now - last) / 86400 ))
  if (( now - last < IDLE_NM_DAYS * 86400 )); then echo "NM-KEEP recent(${idle_d}j) $label  $path" | tee -a "$LOG"; continue; fi
  reason="$(nm_guard "$path" "$ref" "$gd")"
  if [[ -n "$reason" ]]; then echo "NM-KEEP $reason $label  $path" | tee -a "$LOG"; continue; fi
  rp_wt="$(realpath -e -- "$path" 2>/dev/null || true)"
  for d in "${nms[@]}"; do
    rel="${d#"$path"/}"
    # Un parent lien (ex. backend -> checkout principal) ferait retirer le node_modules d'ailleurs.
    if [[ -z "$rp_wt" || "$(realpath -e -- "$d" 2>/dev/null)" != "$rp_wt/$rel" ]]; then
      echo "NM-KEEP symlinked-path $d" | tee -a "$LOG"; continue
    fi
    p="${d%/*}"; inner=0
    while [[ "$p" != "$path" ]]; do [[ -e "$p/.git" ]] && inner=1; p="${p%/*}"; done
    if [[ $inner -eq 1 ]]; then echo "NM-KEEP nested-repo $d" | tee -a "$LOG"; continue; fi
    # Suivi ou non ignoré = conservé ; erreur de lecture = conservé. stderr non journalisé.
    if ! nm_ls="$(git --no-optional-locks -C "$path" ls-files -- ":(literal)$rel" 2>/dev/null)" || [[ -n "$nm_ls" ]]; then
      echo "NM-KEEP tracked-or-unreadable $d" | tee -a "$LOG"; continue
    fi
    if ! git --no-optional-locks -C "$path" check-ignore -q -- "$rel/" 2>/dev/null; then
      echo "NM-KEEP not-ignored $d" | tee -a "$LOG"; continue
    fi
    if ! foreign="$(find "$d" ! -user "$(id -u)" -print -quit 2>/dev/null)" || [[ -n "$foreign" ]]; then
      echo "NM-KEEP foreign-owner $d" | tee -a "$LOG"; continue
    fi
    if [[ $APPLY -eq 1 ]]; then
      bytes="$(nm_net_bytes "$d")"
      # La mesure peut durer. Ne pas se fier à un état antérieur à celle-ci.
      read_sessions
      if active_mandate "$path $label" >/dev/null; then echo "NM-KEEP tmux $d" | tee -a "$LOG"; break; fi
      reason="$(nm_guard "$path" "$ref" "$gd")"
      if [[ -n "$reason" ]]; then echo "NM-KEEP $reason $d" | tee -a "$LOG"; break; fi
      if [[ "$(realpath -e -- "$d")" != "$rp_wt/$rel" ]] || busy "$path"; then
        echo "NM-KEEP changed-or-in-use $d" | tee -a "$LOG"; break
      fi
      rm -rf --one-file-system -- "$d" 2>/dev/null || true
      if [[ -e "$d" ]]; then echo "NM-FAIL $d (retrait incomplet — npm ci le réinstalle)" | tee -a "$LOG"; continue; fi
      nm_bytes=$((nm_bytes + bytes))
      echo "NM-REMOVED $bytes octets $d ($label, inactif $idle_d j)" | tee -a "$LOG"
    else
      nm_targets+=("$d")
      echo "WOULD-REMOVE-NM $d ($label, inactif $idle_d j)" | tee -a "$LOG"
    fi
    nm_n=$((nm_n+1))
  done
done < <(list_worktrees)

if [[ $APPLY -eq 0 ]]; then nm_bytes="$(nm_net_bytes "${nm_targets[@]}")"; fi
# --- Bilan ---
wt_removed="$(grep -cE '^(REMOVED|WOULD-REMOVE) ' "$LOG" || true)"
echo "=== Bilan : worktrees ciblés=$wt_removed  branches ciblées=$del  caches ciblés=$cache_n (${cache_mb} Mo)  node_modules ciblés=$nm_n (gain net estimé $nm_bytes octets)  manifeste=$LOG ==="| tee -a "$LOG"
[[ $APPLY -eq 0 ]] && echo "(dry-run — relancer avec --apply pour exécuter)"
exit 0
