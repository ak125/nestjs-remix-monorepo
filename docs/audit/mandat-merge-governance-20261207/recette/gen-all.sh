#!/usr/bin/env bash
# v2 « simulation seule » : patches 02-05 hors chemin gardé, sur l'arbre de simulation initialisé
# depuis 02daca6a8 (base). 02/03/04a = candidats complets (gen-full) ; 04b/04c/05 = remplacements (gen-patch).
set -euo pipefail
M=/tmp/mg-20261207
B=$M/simulation/wf
R=$M/reps
C=$M/candidats
P=$M/patches
W=.github/workflows
bash $M/sim-wf-init.sh /opt/automecanik/app/.claude/worktrees/merge-governance-20261207 02daca6a8 >/dev/null
python3 -I $M/gen-full.py "$B" $W/merge-circuits.yml "$C/merge-circuits.yml.candidat" "$P/02-merge-circuits.patch"
python3 -I $M/gen-full.py "$B" $W/merge-circuits-relais.yml "$C/merge-circuits-relais.yml.candidat" "$P/03-relais.patch"
python3 -I $M/gen-full.py "$B" $W/dependabot-auto-merge.yml "$C/dependabot-auto-merge.yml.candidat" "$P/04a.tmp"
python3 -I $M/gen-patch.py "$B" $W/registry-deps-self-heal.yml "$R/04b-registry-self-heal.py" "$C/registry-deps-self-heal.yml.candidat" "$P/04b.tmp"
python3 -I $M/gen-patch.py "$B" $W/dependabot-claude-review.yml "$R/04c-dependabot-claude-review.py" "$C/dependabot-claude-review.yml.candidat" "$P/04c.tmp"
cat "$P/04a.tmp" "$P/04b.tmp" "$P/04c.tmp" > "$P/04-chemins-alternatifs.patch"
rm -f "$P/04a.tmp" "$P/04b.tmp" "$P/04c.tmp"
python3 -I $M/gen-patch.py "$B" scripts/ci/merge-circuit.test.mjs "$R/05-tests.py" "$C/merge-circuit.test.mjs.candidat" "$P/05-tests-workflows.patch"
sha256sum "$P"/0[2-5]-*.patch
