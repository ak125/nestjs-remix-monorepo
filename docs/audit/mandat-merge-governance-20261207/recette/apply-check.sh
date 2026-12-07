#!/usr/bin/env bash
# Preuve d'application de patches candidats sur un commit, cumulative, sans toucher worktree ni
# index réel (index temporaire sous $MG_DIR).
# usage : apply-check.sh <depot> <commit> <patch>...
set -uo pipefail
. "$(dirname "$0")/commun.sh"
repo=$1; commit=$2; shift 2
idx=$(mktemp "$M/idx.XXXXXX")
export GIT_INDEX_FILE=$idx
git -C "$repo" read-tree "$commit"
rc=0
for p in "$@"; do
  echo "== git apply --cached --check -v $(basename "$p") sur $commit"
  git -C "$repo" apply --cached --check -v "$p" || rc=1
  # Appliqué dans l'index temporaire : le patch suivant se vérifie sur l'état cumulé.
  git -C "$repo" apply --cached "$p" 2>/dev/null || true
done
rm -f "$idx"
echo "apply-check rc=$rc"
exit $rc
