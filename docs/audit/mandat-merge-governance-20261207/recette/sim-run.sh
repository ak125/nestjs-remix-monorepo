#!/usr/bin/env bash
# Simulation des workflows : arbre jetable sur BASE, patches 02-05 appliqués, suite lancée.
# Aucun appel réseau : les étapes shell tournent avec un `gh` factice qui refuse toute écriture.
set -uo pipefail
. "$(dirname "$0")/commun.sh"
P=$M/patches; SIM=$M/simulation/wf
mkdir -p "$M/apres"
bash "$M/sim-wf-init.sh" "$REPO" "$BASE"
git -C "$SIM" apply "$P/02-merge-circuits.patch" "$P/03-relais.patch" "$P/04-chemins-alternatifs.patch" "$P/05-tests-workflows.patch"
echo "apply 02-05 rc=$?"
git -C "$SIM" diff --stat | tail -1
bash "$M/run-tests.sh" "$SIM" "$M/apres/test-merge-circuit-sim-workflows.txt"
grep -E "^✔ porte du circuit" "$M/apres/test-merge-circuit-sim-workflows.txt"
