#!/usr/bin/env bash
# ==============================================================================
# gammes-ads-suivi.sh — passage planifié de scripts/ops/gammes-ads-suivi.mjs (mandat KS)
#
# Compare les dossiers de gamme Ads de RAW (sources/seo-keywords/gammes/) au tableau
# docs/gammes/SUIVI.md. Avec --apply, propose en PR brouillon la ligne de chaque gamme absente
# du tableau ; sans option, essai à blanc : aucune écriture, aucun état enregistré.
#
# Tourne sur la machine DEV : RAW est un dépôt privé, lu avec la session gh de la machine.
# Rien n'est fusionné ; la PR ouverte est toujours un brouillon.
#
# État enregistré avec --apply (cron_report, lu par le hook SessionStart) :
#   ok    : chaque dossier de gamme de RAW a sa ligne au tableau
#   warn  : une proposition attend une décision, ou le tableau est absent de main (BLOQUÉ)
#   error : lecture impossible, source incohérente ou précondition manquante
#
# Crontab, une fois par jour (la ligne reste inerte tant que ce fichier n'est pas sur main) :
#   23 6 * * * cd <checkout principal> && [ -x scripts/cron/gammes-ads-suivi.sh ] && /usr/bin/bash scripts/cron/gammes-ads-suivi.sh --apply >> /tmp/gammes-ads-suivi.log 2>&1
#
# Sortie : celle du script (0, 1, 3) ; 1 si une précondition manque ; 2 = usage.
# ==============================================================================
set -uo pipefail

MODE=()
case "${1:-}" in
  --apply) MODE=(--appliquer) ;;
  "") ;;
  *) echo "usage : gammes-ads-suivi.sh [--apply]" >&2; exit 2 ;;
esac

export PATH="${PATH:-}:/usr/local/bin:/usr/bin:/bin"
APP_DIR="${APP_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
LOG_TAG="gammes-ads-suivi"
LOCK_FILE="${LOCK_FILE:-/tmp/${LOG_TAG}.lock}"
START=$(date +%s)
# Cadence quotidienne : deux passages manqués = tâche considérée arrêtée (alerte SessionStart).
CRON_REPORT_MAX_AGE_S=180000

cd "$APP_DIR" 2>/dev/null || { echo "[$LOG_TAG] FATAL: $APP_DIR introuvable" >&2; exit 1; }

# shellcheck disable=SC1091
source scripts/cron/lib-supabase-report.sh 2>/dev/null || true

log() { echo "[$LOG_TAG] $(date -u +%FT%TZ) $1"; }
# cron_report ne fait jamais échouer le script et signale lui-même un état non écrit.
report() {
  [ "${#MODE[@]}" -gt 0 ] || return 0
  if ! command -v cron_report >/dev/null 2>&1; then
    echo "[$LOG_TAG] ⚠️ cron_report indisponible (scripts/cron/lib-supabase-report.sh non chargée) — issue du passage NON enregistrée" >&2
    return 0
  fi
  cron_report "$LOG_TAG" "$1" "$(( $(date +%s) - START ))" "$2" "$3"
}
abort() {
  log "ÉCHEC : $1" >&2
  report "error" '{}' "$1"
  exit 1
}

exec 9>"$LOCK_FILE"
flock -n 9 || { log "passage précédent encore actif — rien lancé"; exit 0; }

command -v gh >/dev/null 2>&1 || abort "gh absent"
command -v node >/dev/null 2>&1 || abort "node absent"
gh auth token >/dev/null 2>&1 || abort "session gh non authentifiée"

OUT=$(node scripts/ops/gammes-ads-suivi.mjs "${MODE[@]}" 2>&1)
RC=$?
printf '%s\n' "$OUT"
SUMMARY=$(printf '%s\n' "$OUT" | sed -n 's/^RÉSUMÉ : //p' | head -1)
[ -n "$SUMMARY" ] || SUMMARY="aucun résumé rendu par le script (sortie $RC)"

case "$RC" in
  0) if [[ "$SUMMARY" == *", 0 gamme(s) manquante(s) ;"* ]]; then STATUS=ok; else STATUS=warn; fi ;;
  3) STATUS=warn ;;
  *) STATUS=error ;;
esac
report "$STATUS" "{\"sortie\":$RC}" "$SUMMARY"
exit "$RC"
