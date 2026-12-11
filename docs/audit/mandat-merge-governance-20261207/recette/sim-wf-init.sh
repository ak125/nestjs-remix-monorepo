#!/usr/bin/env bash
# Arbre de simulation des workflows : extraction du commit $2 du dépôt $1 dans un dépôt jetable
# ($MG_DIR/simulation/wf), commit de référence local. Aucun remote, aucun hook.
set -euo pipefail
. "$(dirname "$0")/commun.sh"
repo=$1; commit=$2
dst=$M/simulation/wf
rm -rf "$dst"; mkdir -p "$dst"
git -C "$repo" archive "$commit" .github scripts/ci scripts/registry .spec/00-canon/repository-registry/ownership.yaml package.json | tar -x -C "$dst"
git -C "$dst" init -q
git -C "$dst" -c core.hooksPath=/dev/null add -A
git -C "$dst" -c core.hooksPath=/dev/null -c user.name=simulation -c user.email=simulation@invalid commit -q -m "base $commit"
git -C "$dst" log --oneline -1
echo "remotes : $(git -C "$dst" remote -v | wc -l)"
