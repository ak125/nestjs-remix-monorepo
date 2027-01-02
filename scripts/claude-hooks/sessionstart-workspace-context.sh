#!/usr/bin/env bash
# SessionStart hook — émet contexte workspace + TOP PRIORITIES + KNOWN INCIDENTS
#
# Pattern Anthropic ("How Claude Code works in large codebases"):
#   "A start hook can load team-specific context dynamically so every
#    developer gets the right setup for their module"
#
# Émet via stdout un manifest compact ≤ 500 tokens lu comme additional
# context au début de chaque session. Borné par assertion `wc -c < 2000`.
#
# Détection workspace : walk-up `package.json` ou `.claude/` (pas `case $PWD` hardcodé ;
# workspaces/* n'a pas de package.json).
#
# Désactivation rapide : `CLAUDE_HOOKS_DISABLE=1` court-circuite sans diff git.

set -euo pipefail

# Rollback rapide
if [ "${CLAUDE_HOOKS_DISABLE:-0}" = "1" ]; then
  exit 0
fi

# Après une compression, le contexte poussé par userpromptsubmit-context-push.sh n'est plus
# dans la conversation, mais son état de dédup le dit encore injecté : il ne reviendrait
# jamais. On oublie cet état pour la session compressée, et pour elle seule.
if [ ! -t 0 ] && command -v jq >/dev/null 2>&1; then
  EVENT=$(timeout 2 cat 2>/dev/null || true)
  if [ "$(jq -r '.source // empty' <<<"$EVENT" 2>/dev/null || true)" = "compact" ]; then
    SID_SAFE=$(jq -r '.session_id // empty' <<<"$EVENT" 2>/dev/null | tr -d '\n' | tr -c 'A-Za-z0-9_.-' '_' | cut -c1-128 || true)
    # Même condition que le hook d'injection : dossier réel, à nous, pas un lien. Sinon ce
    # hook n'y a rien écrit et on n'y efface rien.
    DEDUP_DIR=/tmp/upsc-dedup
    if [ -n "$SID_SAFE" ] && [ -d "$DEDUP_DIR" ] && [ ! -L "$DEDUP_DIR" ] && [ -O "$DEDUP_DIR" ]; then
      rm -f "$DEDUP_DIR/$SID_SAFE.seen" 2>/dev/null || true
    fi
  fi
fi

CWD="${PWD:-/opt/automecanik/app}"
# REPO_ROOT = top-level du git repo courant (worktree-aware).
# Fallback path canon si on est hors git.
if REPO_ROOT=$(git -C "$CWD" rev-parse --show-toplevel 2>/dev/null); then
  :
else
  REPO_ROOT="/opt/automecanik/app"
fi
# Anchor de comparaison : le path attendu de la racine canonique (worktrees vivent sous
# .claude/worktrees/ et leur toplevel = leur propre path). On normalise pour matcher.
REPO_ROOT_CANON="/opt/automecanik/app"

# Walk-up : trouver le premier package.json (workspace npm ou racine) ou .claude/
# (workspace Claude Code : workspaces/* n'a pas de package.json)
find_workspace_root() {
  local dir="$1"
  while [ "$dir" != "/" ] && [ "$dir" != "$REPO_ROOT/.." ]; do
    if [ -f "$dir/package.json" ] || [ -d "$dir/.claude" ]; then
      echo "$dir"
      return 0
    fi
    dir=$(dirname "$dir")
  done
  echo "$REPO_ROOT"
}

WORKSPACE_DIR=$(find_workspace_root "$CWD")
WORKSPACE_NAME=$(basename "$WORKSPACE_DIR")

# Comparaison sur le SUFFIX (relatif au REPO_ROOT) pour être worktree-aware.
# WORKSPACE_REL = path après le toplevel du repo (vide si racine).
WORKSPACE_REL="${WORKSPACE_DIR#$REPO_ROOT}"
WORKSPACE_REL="${WORKSPACE_REL#/}"

# Surface comptée sur disque à chaque session : une liste recopiée ici périme au premier
# skill ajouté (2026-09-30 : « 8 + 2 » annoncés pour 12 présents à la racine).
# Dossier absent → 0 (un `find` en échec ferait sortir le hook sous `set -e` + pipefail).
count_under() { if [ -d "$1" ]; then find "$@" | wc -l; else echo 0; fi; }
ROOT_SKILLS=$(count_under "$REPO_ROOT/.claude/skills" -mindepth 2 -maxdepth 2 -name SKILL.md)
WS_SKILLS=$(count_under "$WORKSPACE_DIR/.claude/skills" -mindepth 2 -maxdepth 2 -name SKILL.md)
WS_AGENTS=$(count_under "$WORKSPACE_DIR/.claude/agents" -name '*.md')

case "$WORKSPACE_REL" in
  "")
    WORKSPACE_LABEL="monorepo-root (dev session)"
    SKILLS_HINT="$ROOT_SKILLS skills projet (.claude/skills/)"
    ;;
  "workspaces/seo-batch")
    WORKSPACE_LABEL="workspaces/seo-batch (SEO campaigns)"
    SKILLS_HINT="$WS_SKILLS skills SEO + $WS_AGENTS agents R0-R8 (+ $ROOT_SKILLS skills racine)"
    ;;
  "workspaces/marketing")
    WORKSPACE_LABEL="workspaces/marketing (G1 brand voice + AEC)"
    SKILLS_HINT="$WS_SKILLS skills + $WS_AGENTS agents marketing + canon brand voice (+ $ROOT_SKILLS skills racine)"
    ;;
  "workspaces/wiki")
    WORKSPACE_LABEL="workspaces/wiki (documentation sas ADR-033)"
    SKILLS_HINT="$WS_SKILLS skill(s) wiki + canon ADR-033 (+ $ROOT_SKILLS skills racine)"
    ;;
  *)
    WORKSPACE_LABEL="$WORKSPACE_NAME (custom workspace or worktree)"
    SKILLS_HINT="Worktree de dev — $ROOT_SKILLS skills hérités du monorepo-root"
    ;;
esac

# Lecture top-priorities.md (machine-readable) — chercher dans le toplevel courant
# (worktree-aware) puis fallback canon.
TOP_FILE="$REPO_ROOT/.claude/top-priorities.md"
if [ ! -f "$TOP_FILE" ] && [ -f "$REPO_ROOT_CANON/.claude/top-priorities.md" ]; then
  TOP_FILE="$REPO_ROOT_CANON/.claude/top-priorities.md"
fi

extract_section() {
  local section="$1"
  if [ ! -f "$TOP_FILE" ]; then
    echo "(top-priorities.md absent)"
    return
  fi
  awk -v s="## ${section}" '
    $0 == s { flag=1; next }
    /^## / { flag=0 }
    flag && /^- / { print }
  ' "$TOP_FILE"
}

# Assemblage compact
# Tampon propre à l'invocation (jamais un fichier partagé : deux sessions qui démarrent
# ensemble tronquaient ou échangeaient leur manifeste). Supprimé en sortie.
if ! OUT=$(mktemp "${TMPDIR:-/tmp}/sessionstart-output.XXXXXX" 2>/dev/null); then
  echo "WARN: SessionStart mktemp impossible — manifest non émis" >&2
  exit 0
fi
trap 'rm -f "$OUT"' EXIT
{
  echo "## Workspace en cours"
  echo "$WORKSPACE_LABEL"
  echo ""
  echo "Surface : $SKILLS_HINT"
  echo ""
  echo "## TOP priorities (do these)"
  extract_section "TOP"
  echo ""
  echo "## DO NOT start (paused by doctrine)"
  extract_section "DO_NOT_START"
  echo ""
  echo "## Active incidents (transient — be careful)"
  extract_section "ACTIVE_INCIDENTS"
  echo ""
  echo "## Structural constraints (permanent gotchas)"
  extract_section "STRUCTURAL_CONSTRAINTS"
  echo ""
  echo "_Source : .claude/top-priorities.md — mise à jour max 1×/sem_"
} > "$OUT"

# Garde-taille MEMORY.md (Layer 0) — alerte ALERT-ONLY si re-gonflement >20KiB.
# Émise hors du manifest borné (ligne courte, rare, jamais bloquante). Sœur de
# rotate-log.sh. Réf project_memory_context_architecture (P0 ≤20KiB / P4 observe).
MEM_FILE="${HOME}/.claude/projects/$(printf '%s' "$REPO_ROOT_CANON" | tr '/' '-')/memory/MEMORY.md"
bash "$REPO_ROOT/scripts/claude-hooks/check-memory-size.sh" "$MEM_FILE" 2>/dev/null || true

# État des crons de CETTE machine — ALERT-ONLY, hors manifest borné (même contrat que
# la garde MEMORY.md). Lit les enregistrements de `cron_report`
# (scripts/cron/lib-supabase-report.sh) : job en error/warn, ou muet au-delà du
# max_age_s qu'il a déclaré. Pourquoi : la sync DEV est restée figée du 2026-09-08 au
# 2026-09-11 (branche feature puis WIP dans le checkout principal) sans aucun signal —
# ses aborts partaient sur stderr, jeté faute de MTA, et son rapport visait une table
# supprimée. Au plus 3 lignes ; jamais bloquant.
emit_cron_alerts() {
  local dir="${CRON_STATE_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/automecanik/cron}"
  [ -d "$dir" ] || return 0
  command -v jq >/dev/null 2>&1 || { echo "⚠️ cron : jq absent — état des crons non lu ($dir)"; return 0; }
  local now f line
  local -a alerts=()
  now=$(date +%s)
  for f in "$dir"/*.json; do
    [ -f "$f" ] || continue
    if line=$(jq -r --argjson now "$now" '
        def hm: strflocaltime("%Y-%m-%d %H:%M");
        def cut: if length > 160 then .[:160] + "…" else . end;
        def detail: (.summary // "") as $s | if $s == "" then "" else " — " + ($s | cut) end;
        select(type == "object" and (.job | type) == "string" and (.ts | type) == "number")
        | if (.max_age_s | type) == "number" and ($now - .ts) > .max_age_s then
            "⚠️ cron \(.job) : MUET depuis \(.ts | hm) (attendu au moins toutes les \(.max_age_s / 60 | floor) min) — dernier état \(.status)\(detail)"
          elif .status == "error" then
            "⚠️ cron \(.job) : ÉCHEC depuis \((.since // .ts) | hm) (\(.streak // 1) exécution(s))\(detail)"
          elif .status == "warn" then
            "⚠️ cron \(.job) : AVERTISSEMENT depuis \((.since // .ts) | hm) (\(.streak // 1) exécution(s))\(detail)"
          else empty end' "$f" 2>/dev/null); then
      [ -n "$line" ] && alerts+=("$line")
    else
      alerts+=("⚠️ cron : état illisible $f")
    fi
  done
  local i
  for ((i = 0; i < ${#alerts[@]} && i < 3; i++)); do
    echo "${alerts[$i]}"
  done
  if [ "${#alerts[@]}" -gt 3 ]; then
    echo "⚠️ cron : +$(( ${#alerts[@]} - 3 )) autre(s) — détail dans $dir"
  fi
  return 0
}
emit_cron_alerts || true

# Borne taille : sortie ≤ 2000 bytes (~500 tokens). Si dépasse → fail silencieux (exit 0)
# avec message stderr ; ne JAMAIS bloquer la session sur ce défaut.
SIZE=$(wc -c < "$OUT")
if [ "$SIZE" -gt 2000 ]; then
  echo "WARN: SessionStart output $SIZE > 2000 bytes — manifest dépasse la borne" >&2
  echo "→ vérifier les bornes top-priorities.md (TOP≤5, DO_NOT_START≤7, ...)" >&2
  # Émis par lignes entières (ni caractère UTF-8 ni règle coupés), TOP priorities en dernier :
  # la coupe porte sur les priorités, jamais sur les interdits, incidents et contraintes.
  NOTE="…[manifeste tronqué à 2000 o — lire .claude/top-priorities.md]"
  { awk '/^## /{t=/^## TOP /} !t' "$OUT"; awk '/^## /{t=/^## TOP /} t' "$OUT"; } \
    | LC_ALL=C awk -v max=$((2000 - $(printf '%s\n' "$NOTE" | LC_ALL=C wc -c))) '{ n += length($0) + 1; if (n > max) exit; print }'
  echo "$NOTE"
  exit 0
fi

cat "$OUT"
exit 0
