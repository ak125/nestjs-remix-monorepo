#!/usr/bin/env bash
# Réinitialise l'arbre de simulation sur 02daca6a8, applique 02-05, lance la suite.
set -uo pipefail
M=/tmp/mg-20261207
bash $M/sim-wf-init.sh /opt/automecanik/app/.claude/worktrees/merge-governance-20261207 02daca6a8
bash $M/apply-sim-02-05.sh 2>&1 | tail -3
bash $M/run-tests.sh $M/simulation/wf $M/apres/test-merge-circuit-sim-workflows.txt >/dev/null 2>&1
grep -E "^not ok|^ℹ (tests|pass|fail)|^rc=|^✖" $M/apres/test-merge-circuit-sim-workflows.txt | head -40
