#!/usr/bin/env bash
# Lance la suite du point d'entrée existant (node --test) dans l'arbre $1 ; sortie dans $2.
. "$(dirname "$0")/commun.sh"
out=$2
cd "$1" || exit 2
NODE_PATH=$NM node --test scripts/ci/merge-circuit.test.mjs > "$out" 2>&1
rc=$?
echo "rc=$rc" >> "$out"
grep -E "^ℹ (tests|pass|fail)|^not ok|^rc=" "$out"
