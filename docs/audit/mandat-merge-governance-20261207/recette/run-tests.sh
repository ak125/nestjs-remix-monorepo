#!/usr/bin/env bash
# Lance la suite du point d'entrée existant (node --test) dans l'arbre donné ; sortie dans $2.
cd "$1" || exit 2
NODE_PATH=/opt/automecanik/app/node_modules node --test scripts/ci/merge-circuit.test.mjs > "$2" 2>&1
rc=$?
echo "rc=$rc" >> "$2"
grep -E "^# (tests|pass|fail|suites|skipped)|^not ok|rc=" "$2"
