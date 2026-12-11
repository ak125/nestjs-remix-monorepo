#!/usr/bin/env bash
# Rejeu complet de la recette en partant UNIQUEMENT du dossier commité :
#   bash docs/audit/mandat-merge-governance-20261207/recette/rejouer.sh [répertoire-neuf]
# Crée un répertoire de travail dédié (mktemp, ou celui donné, qui doit être absent ou vide), y
# copie la recette et les patches commités (référence), régénère les patches 02-08, compare leurs
# sha256 à ceux du dossier, prouve leur application (01-08 sur BASE ; 06-08 sur LOT), joue la
# simulation des workflows, les contre-épreuves et les contrôles skills/carte.
# Simulation locale pure : aucun jeton, aucun appel GitHub, dépôts jetables sans remote ; le
# dépôt MG_REPO n'est lu que par `git archive` / `read-tree` sur un index temporaire.
# Les épreuves FT (patch 01, hooks Claude) ne sont pas relancées : seul l'apply-check de 01 l'est.
set -uo pipefail
D=$(cd "$(dirname "$0")/.." && pwd)
if [ -n "${1:-}" ]; then
  MG_DIR=$1
  [ ! -e "$MG_DIR" ] || [ -z "$(ls -A "$MG_DIR")" ] || { echo "refus : $MG_DIR n'est pas vide" >&2; exit 2; }
  mkdir -p "$MG_DIR"
else
  MG_DIR=$(mktemp -d /tmp/mg-rejeu.XXXXXX)
fi
export MG_DIR
. "$D/recette/commun.sh"
echo "== rejeu depuis $D"
echo "répertoire de travail : $M ; dépôt lu : $REPO ($(git -C "$REPO" rev-parse --short HEAD)) ; BASE $BASE ; LOT $LOT"
cp "$D"/recette/*.sh "$D"/recette/*.py "$M/"
cp -r "$D/recette/reps" "$D/recette/candidats" "$M/"
mkdir -p "$M/ref"; cp -r "$D/patches" "$M/ref/patches"
echo "sources copiées : $(find "$M/reps" "$M/candidats" -type f | wc -l) fichiers ; patches de référence : $(find "$M/ref/patches" -name '*.patch' | wc -l)"

echo; echo "== 1. génération 02-08"
bash "$M/gen-all.sh" || { echo "gen-all en échec"; exit 1; }
bash "$M/sim-gov.sh" > "$M/sortie/sim-gov.txt" 2>&1
cp "$D/patches/01-settings-chemin-de-confiance.patch" "$M/patches/"

echo; echo "== 2. sha256 régénérés contre dossier commité"
# 07 embarque la projection skills.registry.json, dont generatedAt est l'horodatage du passage :
# comme `build-skills-registry --check`, la comparaison neutralise ce seul champ (signalé), ainsi
# que la ligne `index` du diff, hash de blob dérivé du contenu (donc de generatedAt).
norm() { sed -E -e 's/"generatedAt": "[^"]*"/"generatedAt": "<ts>"/' -e 's/^index [0-9a-f]+\.\.[0-9a-f]+/index <blob>/' "$1" | sha256sum | cut -c1-64; }
ecarts=0
for p in "$M"/patches/0*.patch; do
  n=$(basename "$p"); a=$(sha256sum < "$p" | cut -c1-64); b=$(sha256sum < "$D/patches/$n" 2>/dev/null | cut -c1-64)
  if [ "$a" = "$b" ]; then echo "IDENTIQUE  $a  $n"
  elif [ -f "$D/patches/$n" ] && [ "$(norm "$p")" = "$(norm "$D/patches/$n")" ]; then echo "IDENTIQUE hors generatedAt  $n (régénéré $a ; dossier $b)"
  else echo "DIFFÉRENT  $a  $n (dossier : ${b:-absent})"; ecarts=$((ecarts+1)); fi
done
echo "écarts : $ecarts"

echo; echo "== 3. apply-check cumulatif 01-08 sur BASE, 06-08 sur LOT"
bash "$M/apply-check.sh" "$REPO" "$BASE" "$M"/patches/0[1-8]-*.patch > "$M/patches/01-08-apply-check.txt" 2>&1; echo "BASE rc=$?"
bash "$M/apply-check.sh" "$REPO" "$LOT" "$M"/patches/0[6-8]-*.patch > "$M/patches/06-08-apply-check-lot.txt" 2>&1; echo "LOT rc=$?"
grep -E "^== |rc=" "$M/patches/01-08-apply-check.txt"

echo; echo "== 4. simulation des workflows (02-05)"
bash "$M/sim-run.sh"

echo; echo "== 5. contre-épreuves"
bash "$M/contre-preuve.sh"

echo; echo "== 6. skills et carte des départements (07, 08)"
cat "$M/sortie/sim-gov.txt"

echo; echo "== 7. motifs de secrets dans les patches et sorties (attendu : aucun)"
grep -rEn "ghp_[A-Za-z0-9]{20}|github_pat_|gho_[A-Za-z0-9]{20}|BEGIN [A-Z ]*PRIVATE KEY|sk-ant-|xox[bp]-" "$M/patches" "$M/apres" || echo "aucun"
echo; echo "== 8. dépôts de simulation sans remote"
for r in "$M/simulation/wf" "$M/simulation/full"; do echo "$r : $(git -C "$r" remote -v | wc -l) remote(s)"; done
echo; echo "fin du rejeu : $M (conservé)"
