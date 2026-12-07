#!/usr/bin/env bash
# Contrôle d'application cumulatif sur 02daca6a8 (index temporaire), puis application dans l'arbre de
# simulation seulement (dépôt sans remote, hooks désactivés). Aucun appel réseau.
set -euo pipefail
M=/tmp/mg-20261207
WT=/opt/automecanik/app/.claude/worktrees/merge-governance-20261207
P=$M/patches
SIM=$M/simulation/wf
bash $M/apply-check.sh "$WT" 02daca6a8 $P/02-merge-circuits.patch $P/03-relais.patch $P/04-chemins-alternatifs.patch $P/05-tests-workflows.patch > $P/02-05-apply-check.txt 2>&1
echo "apply-check rc=$?"
tail -5 $P/02-05-apply-check.txt
git -C "$SIM" status --porcelain | head
git -C "$SIM" checkout -q -- .
git -C "$SIM" apply $P/02-merge-circuits.patch $P/03-relais.patch $P/04-chemins-alternatifs.patch $P/05-tests-workflows.patch
git -C "$SIM" diff --stat
