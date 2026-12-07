#!/usr/bin/env bash
# Contre-épreuves du banc v2 (tests 05 v2), arbre de simulation seulement :
#  A. workflows v1 (patches/v1 02-04 : conditions `!= 'enforce'`, armement Dependabot/self-heal) → doivent échouer ;
#  B. workflows de la base 02daca6a8 sans 02-04 → doivent échouer.
# Puis remise en état (02-05 v2 appliqués) par sim-run.sh.
set -uo pipefail
M=/tmp/mg-20261207
WT=/opt/automecanik/app/.claude/worktrees/merge-governance-20261207
SIM=$M/simulation/wf
V1=$M/patches/v1
echo "== A. v1 02-04 + tests 05 v2"
bash $M/sim-wf-init.sh "$WT" 02daca6a8 >/dev/null
git -C "$SIM" apply $V1/02-merge-circuits.patch $V1/03-relais.patch $V1/04-chemins-alternatifs.patch $M/patches/05-tests-workflows.patch
echo "apply rc=$?"
bash $M/run-tests.sh "$SIM" $M/apres/contre-preuve-v1-02-04.txt >/dev/null 2>&1
grep -E "^ℹ (tests|pass|fail)|^rc=" $M/apres/contre-preuve-v1-02-04.txt
grep -E "^✖ " $M/apres/contre-preuve-v1-02-04.txt | sort -u
echo "== B. base 02daca6a8 (sans 02-04) + tests 05 v2"
bash $M/sim-wf-init.sh "$WT" 02daca6a8 >/dev/null
git -C "$SIM" apply $M/patches/05-tests-workflows.patch
echo "apply rc=$?"
bash $M/run-tests.sh "$SIM" $M/apres/contre-preuve-tests05-sans-02-04.txt >/dev/null 2>&1
grep -E "^ℹ (tests|pass|fail)|^rc=" $M/apres/contre-preuve-tests05-sans-02-04.txt
grep -E "^✖ " $M/apres/contre-preuve-tests05-sans-02-04.txt | sort -u
echo "== remise en état (02-05 v2)"
bash $M/sim-run.sh | tail -4
