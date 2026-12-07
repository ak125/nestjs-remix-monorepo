#!/usr/bin/env bash
# Preuve d'application d'un patch candidat sur un commit, sans toucher worktree ni index réel.
# usage : apply-check.sh <depot> <commit> <patch>...
set -uo pipefail
repo=$1; commit=$2; shift 2
idx=$(mktemp /tmp/mg-20261207/idx.XXXXXX)
export GIT_INDEX_FILE=$idx
git -C "$repo" read-tree "$commit"
rc=0
for p in "$@"; do
  echo "== git apply --cached --check -v $(basename "$p") sur $commit"
  git -C "$repo" apply --cached --check -v "$p" || rc=1
  # Applique dans l'index temporaire pour que le patch suivant se vérifie sur l'état cumulé.
  git -C "$repo" apply --cached "$p" 2>/dev/null || true
done
rm -f "$idx"
echo "apply-check rc=$rc"
exit $rc
