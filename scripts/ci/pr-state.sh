#!/usr/bin/env bash
 # pr-state.sh [--repo owner/dépôt] [--attendre s] [--intervalle s] [--json] (--toutes | PR...)
 # Diagnostic en lecture seule avec gh, Git et les dépendances Node du dépôt de confiance.
 # GH_HOST pour Enterprise (nom DNS, port facultatif). Comparaisons HTTPS sur cet hôte uniquement.
 # --toutes inclut les brouillons et omet les distances. --json produit {at, repo, rows}.
 # En attente globale, les PR sorties de la file sont revérifiées par numéro et conservées.
 # Les revues et contrôles sont relus à chaque passage. Seul le circuit élevé de main
 # peut reporter un accord via le moteur du train et les objets Git disponibles.
 # Accord élevé vérifié pour le compte du dépôt seulement si les workflows de main le confirment. Sans règles ni chemins complets, aucune PR prête.
 # Une PR hors requis en échec reste écartée ici, indépendamment de la politique du train.
 # 0 prête pour examen ou fusionnée, 1 écartée, 2 usage/lecture, 3 attente.
 # --attendre 0 fait un relevé unique. Sinon attendre les contrôles en cours ou requis absents, lectures et pauses comprises.
 # Chaque appel gh ou git est limité à 60 s. Après expiration, pas de nouvelle lecture
 # ni de distance. Les durées vont jusqu’à 2147483 s, intervalle de 5 s minimum.
 # Huit PR prêtes confirmées ensemble au maximum. Relire les suivantes par numéro.
 # Aucun verdict ne donne de droit de fusion, de clôture ou de déploiement.
 set -uo pipefail
export GH_PAGER=cat PAGER=cat

REPO="${REPO:-ak125/nestjs-remix-monorepo}"
WAIT=0
STEP=20
PRS=()
ALL=0
FORMAT=text
usage() { sed -n '2,16p' "$0" >&2; exit 2; }
# Option qui attend une valeur : absente (dernier argument) ou suivie d'une autre option, erreur
# d'usage. Sans ce contrôle, « shift 2 » échoue sans rien décaler et la boucle ne finit jamais.
valeur() {
  if [ $# -lt 2 ] || [[ "$2" == -* ]]; then echo "valeur manquante après $1" >&2; exit 2; fi
}
while [ $# -gt 0 ]; do
  case "$1" in
    --toutes) ALL=1; shift ;;
    --json) FORMAT=json; shift ;;
    --repo) valeur "$@"; REPO="$2"; shift 2 ;;
    --attendre) valeur "$@"; WAIT="$2"; shift 2 ;;
    --intervalle) valeur "$@"; STEP="$2"; shift 2 ;;
    -h|--help) usage ;;
    -*) echo "option inconnue : $1" >&2; usage ;;
    *) PRS+=("${1#\#}"); shift ;;
  esac
done
(( (ALL == 1 && ${#PRS[@]} == 0) || (ALL == 0 && ${#PRS[@]} > 0) )) || usage
[[ "$REPO" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]] || { echo "dépôt invalide : $REPO" >&2; exit 2; }
[[ "$WAIT" =~ ^[0-9]+$ ]] && [[ "$STEP" =~ ^[0-9]+$ ]] && [ "$STEP" -ge 5 ] ||
  { echo "--attendre et --intervalle attendent des secondes (intervalle ≥ 5)" >&2; exit 2; }
for n in "${PRS[@]}"; do [[ "$n" =~ ^[1-9][0-9]*$ ]] || { echo "numéro de PR invalide : $n" >&2; exit 2; }; done
command -v gh >/dev/null && command -v node >/dev/null || { echo "gh et node sont requis" >&2; exit 2; }
# Un import statique manquant échoue avant le gestionnaire du diagnostic.
# Garder argv et les signaux du processus Node. Le code 1 reste réservé à une PR écartée.
dir=$(dirname -- "$0") || exit 2
exec node --input-type=module -e '
  import { pathToFileURL } from "node:url";
  try {
    await import(pathToFileURL(process.argv[1]).href);
  } catch {
    console.error("Chargement du diagnostic impossible. Vérifier les modules et les dépendances Node.");
    process.exitCode = 2;
  }
' -- "$dir/pr-state.mjs" "$REPO" "$WAIT" "$STEP" "$FORMAT" "${PRS[@]}"
