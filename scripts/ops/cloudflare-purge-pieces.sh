#!/usr/bin/env bash
# Purge Cloudflare des pages pièces, après une mise en PROD.
#
# Cloudflare garde le HTML de /pieces/ 24 h. Après un changement de version, une page gardée porte
# le numéro de version de l'ancien site : après un ajout au panier, le navigateur recharge la page
# au lieu d'ouvrir le panier (mandat IK, 12 déc. 2026).
#
# Un seul préfixe, jamais toute la zone : les anciens /assets gardés par Cloudflare servent encore
# aux pages déjà ouvertes.
#
# Appelé par .github/workflows/release-prod.yml, après « Validate PROD » ou après un retour arrière
# vérifié. Un échec ici ne dit rien de la version servie : l'étape est en continue-on-error.
#
# Entrées (environnement) :
#   CLOUDFLARE_API_TOKEN  jeton limité à la zone, droit « Cache Purge » ; jamais affiché
#   CLOUDFLARE_ZONE_ID    identifiant de la zone
# Sortie : 0 = purge acceptée par Cloudflare ; 1 = purge non faite, avec annotation et résumé du job.
#
# API : https://developers.cloudflare.com/api/cache/methods/purge/
set -euo pipefail

readonly PREFIXE='www.automecanik.com/pieces/'

resume() {
  if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
    printf '%s\n' "$@" >>"$GITHUB_STEP_SUMMARY"
  fi
}

# $1 : la cause, sur une seule ligne.
echec() {
  local geste="Purger à la main dans Cloudflare : Caching > Configuration > Custom Purge > Prefix, valeur $PREFIXE"
  echo "::error title=Purge Cloudflare non faite::$1 La version servie n'est pas touchée. $geste"
  resume '### ❌ Purge Cloudflare non faite' '' "- Cause : $1" \
    "- La version servie n'est pas touchée ; des pages pièces de l'ancienne version peuvent rester servies jusqu'à 24 h." \
    "- $geste"
  exit 1
}

manquants=()
[ -n "${CLOUDFLARE_API_TOKEN:-}" ] || manquants+=(CLOUDFLARE_API_TOKEN)
[ -n "${CLOUDFLARE_ZONE_ID:-}" ] || manquants+=(CLOUDFLARE_ZONE_ID)
if [ "${#manquants[@]}" -gt 0 ]; then
  echec "Secret GitHub absent ou vide : ${manquants[*]}."
fi

# Un secret collé avec un espace ou un retour à la ligne : le dire par son nom, sans sa valeur.
if [[ "$CLOUDFLARE_API_TOKEN" =~ [^[:graph:]] ]]; then
  echec "CLOUDFLARE_API_TOKEN contient un espace ou un retour à la ligne."
fi
if [[ ! "$CLOUDFLARE_ZONE_ID" =~ ^[0-9a-f]{32}$ ]]; then
  echec "CLOUDFLARE_ZONE_ID n'a pas la forme attendue (32 caractères hexadécimaux)."
fi

reponse=$(mktemp)
trap 'rm -f "$reponse"' EXIT

# Le jeton passe à curl par l'entrée standard (--header @-), donc jamais dans la liste des processus.
# curl ne réessaie que les pannes passagères (délai, DNS, 408, 429, 5xx) ; refaire une purge est sans effet de bord.
code_curl=0
http=$(printf 'Authorization: Bearer %s\n' "$CLOUDFLARE_API_TOKEN" |
  curl --silent --show-error --request POST \
    --connect-timeout 10 --max-time 20 --retry 2 --retry-delay 5 --retry-max-time 60 \
    --header @- --header 'Content-Type: application/json' \
    --data "{\"prefixes\":[\"$PREFIXE\"]}" \
    --output "$reponse" --write-out '%{http_code}' \
    "https://api.cloudflare.com/client/v4/zones/$CLOUDFLARE_ZONE_ID/purge_cache") || code_curl=$?
if [ "$code_curl" -ne 0 ]; then
  echec "API Cloudflare injoignable (curl, code $code_curl)."
fi

# Sort en 0 seulement si « success » vaut exactement true ; sinon écrit les erreurs de l'API, sur une ligne.
if ! detail=$(node -e '
  const texte = require("node:fs").readFileSync(process.argv[1], "utf8");
  let r;
  try { r = JSON.parse(texte); } catch { r = null; }
  if (r?.success === true) process.exit(0);
  const erreurs = Array.isArray(r?.errors) ? r.errors : [];
  const ligne = erreurs.map((e) => e?.code + " " + e?.message).join(" ; ") || "réponse sans « success »: true ni erreur lisible";
  console.log(ligne.replace(/[\p{C}%]/gu, " ").slice(0, 300));
  process.exit(1);
' "$reponse"); then
  echec "Cloudflare a refusé la purge (HTTP $http) : ${detail:-réponse non lue}."
fi
if [ "$http" != 200 ]; then
  echec "Réponse inattendue de Cloudflare (HTTP $http)."
fi

echo "✅ Purge acceptée par Cloudflare : $PREFIXE"
resume '### ✅ Purge Cloudflare acceptée' '' "- Préfixe : $PREFIXE"
