#!/usr/bin/env bash
#
# stop-claude-md-suggest.sh — sous-script Stop hook, regroupe les signaux de correction
# pour le bloc Improvement Check de la PR, sans écrire dans le dépôt en mode Stop.
#
# Signal disponible (le Stop hook n'a PAS accès aux messages user) :
#   - Subjects des N derniers commits sur la branche feature
#   - Si ≥ 2/N sont "fix:", "revert:", "correction:" → émet stderr suggestion
#
# Action proposée : suggestion seulement, JAMAIS d'auto-edit. L'humain décide.
#
# Désactivation : CLAUDE_HOOKS_DISABLE=1
# Sans écriture : CLAUDE_MD_SUGGEST_NO_MARKER=1 (posé par stop-log-session-suggest.sh) :
# le marqueur est lu, jamais créé ni écrit ; la suggestion peut alors se répéter.

set -u

if [ "${CLAUDE_HOOKS_DISABLE:-0}" = "1" ]; then
  exit 0
fi

REPO_ROOT="$(git -C "${PWD}" rev-parse --show-toplevel 2>/dev/null)" || exit 0
cd "$REPO_ROOT" 2>/dev/null || exit 0

current_branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo '')"

# Skip on protected branches / no branch
case "$current_branch" in
  main|master|HEAD|"") exit 0 ;;
esac

# Compter les commits "fix:" / "revert:" / "correction:" parmi les 5 derniers
# de la branche feature (commits ahead of origin/main).
N=5
SUBJECTS=$(git log -n "$N" origin/main..HEAD --pretty=%s 2>/dev/null)

if [ -z "$SUBJECTS" ]; then
  exit 0
fi

CORRECTIONS=$(printf '%s\n' "$SUBJECTS" | grep -cE '^(fix|revert|correction|hotfix)(\(|:)' || true)

# Marker pour éviter de spammer le même conseil à chaque Stop sur le même HEAD
NO_MARKER="${CLAUDE_MD_SUGGEST_NO_MARKER:-0}"
MARKER_DIR="${REPO_ROOT}/.claude/.session-log-state"
[ "$NO_MARKER" = "1" ] || mkdir -p "$MARKER_DIR" 2>/dev/null
SUGGEST_MARKER="${MARKER_DIR}/last-claude-md-suggest-head"
last_head="$(cat "$SUGGEST_MARKER" 2>/dev/null || echo '')"
current_head="$(git rev-parse HEAD 2>/dev/null || echo '')"

if [ "$last_head" = "$current_head" ]; then
  exit 0
fi

# Seuil : ≥ 2 corrections sur les 5 derniers commits → suggestion
if [ "$CORRECTIONS" -ge 2 ]; then
  # Les sujets sont des données non fiables. Ni copie dans le contexte ni appel de modèle.
  # Même sujet de correction deux fois : une clé stable pour la proposition de la PR.
  REPETE=$(printf '%s\n' "$SUBJECTS" | grep -E '^(fix|revert|correction|hotfix)(\(|:)' |
    LC_ALL=C sort | uniq -d | head -n 1)
  if [ -n "$REPETE" ]; then
    cle=$(printf '%s' "$REPETE" | git hash-object --stdin) || exit 0
    echo "[stop-claude-md-suggest] Improvement Check [${cle:0:12}] — même sujet de correction répété. Vérifier la cause et proposer un test de régression une seule fois sous cette clé dans la PR." >&2
  else
    echo "[stop-claude-md-suggest] $CORRECTIONS corrections parmi les $N derniers commits. Vérifier si elles ont une cause commune avant toute proposition." >&2
  fi
  [ "$NO_MARKER" = "1" ] || printf '%s\n' "$current_head" > "$SUGGEST_MARKER"
fi

exit 0
