#!/usr/bin/env bash
# Contre-épreuves de la suite finale (tests 05), arbre de simulation seulement ; chacune doit échouer :
#  A. workflows v1 (ref/patches/v1 02-04 : conditions `!= 'enforce'`, armement Dependabot/self-heal) ;
#  B. workflows de BASE sans 02-04 ;
#  C. porte 02 du candidat e395626b9 (ref/patches/v2-e395626b9 : moyen vert sur un GO Claude seul),
#     avec 03-04 finaux : seul le test de la porte doit échouer.
set -uo pipefail
. "$(dirname "$0")/commun.sh"
SIM=$M/simulation/wf; P=$M/patches; V1=$M/ref/patches/v1; V2=$M/ref/patches/v2-e395626b9
mkdir -p "$M/apres"
cas() { # $1 = nom, $2 = fichier de sortie, reste = patches
  local nom=$1 out=$2; shift 2
  echo "== $nom"
  bash "$M/sim-wf-init.sh" "$REPO" "$BASE" >/dev/null
  git -C "$SIM" apply "$@"; echo "apply rc=$?"
  bash "$M/run-tests.sh" "$SIM" "$M/apres/$out" >/dev/null 2>&1
  grep -E "^ℹ (tests|pass|fail)|^rc=" "$M/apres/$out"
  grep -E "^✖ " "$M/apres/$out" | sort -u
}
cas "A. v1 02-04 + tests 05 finaux" contre-preuve-v1-02-04.txt \
  "$V1/02-merge-circuits.patch" "$V1/03-relais.patch" "$V1/04-chemins-alternatifs.patch" "$P/05-tests-workflows.patch"
cas "B. base sans 02-04 + tests 05 finaux" contre-preuve-tests05-sans-02-04.txt "$P/05-tests-workflows.patch"
cas "C. porte 02 de e395626b9 + 03-05 finaux" contre-preuve-porte-e395626b9.txt \
  "$V2/02-merge-circuits.patch" "$P/03-relais.patch" "$P/04-chemins-alternatifs.patch" "$P/05-tests-workflows.patch"
