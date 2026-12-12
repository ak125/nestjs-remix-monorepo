#!/usr/bin/env bash
# Mandat HY : contrôle des patches d'activation du train, sans rien modifier.
#   bash docs/audit/mandat-hy-train-app/controle-patches.sh [ref du module, HEAD par défaut]
# 1. sommes SHA-256 ;
# 2. patches 01 à 04, un par un, à blanc sur la base ;
# 3. les cinq ensemble sur la ref qui contient le module (le 05 porte sur ses tests), puis
#    comparaison de chaque fichier obtenu avec le blob annoncé par son patch.
# Index et objets temporaires : ni l'index, ni l'arbre de travail, ni la base d'objets ne changent.
set -euo pipefail
BASE=9736f50405b4383e937a7339a970f288533f013c
MODULE="$(git rev-parse "${1:-HEAD}^{commit}")"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OBJETS="$(git rev-parse --path-format=absolute --git-path objects)"
TMP="$(mktemp -d)"
trap 'rm -rf -- "${TMP:?}"' EXIT
export GIT_INDEX_FILE="$TMP/index"
cd "$(git rev-parse --show-toplevel)"

(cd "$DIR" && sha256sum --check --strict SHA256SUMS)

git read-tree "$BASE"
for p in "$DIR"/patches/0[1-4]-*.patch; do
  git apply --cached --check "$p"
  echo "OK à blanc sur $(cut -c1-12 <<<"$BASE") : $(basename "$p")"
done

mkdir "$TMP/objets"
export GIT_OBJECT_DIRECTORY="$TMP/objets" GIT_ALTERNATE_OBJECT_DIRECTORIES="$OBJETS"
git read-tree "$MODULE"
for p in "$DIR"/patches/*.patch; do
  git apply --cached --check "$p"
  git apply --cached "$p"
  fichier="$(sed -n 's|^+++ b/||p' "$p" | head -n 1)"
  attendu="$(sed -n 's/^index [0-9a-f]*\.\.\([0-9a-f]*\).*/\1/p' "$p" | head -n 1)"
  obtenu="$(git rev-parse ":$fichier")"
  [ "$obtenu" = "$attendu" ] || { echo "ÉCART : $fichier = $obtenu, attendu $attendu"; exit 1; }
  echo "OK sur $(cut -c1-12 <<<"$MODULE") : $(basename "$p") -> $fichier"
done
echo "OK : 5 patches"
