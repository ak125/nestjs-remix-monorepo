#!/usr/bin/env bash
# ==============================================================================
# purchase-path-probe.sh — alerte et synthèse de la sonde du parcours d'achat
# (mandat AU, décision 52 ; alerte décision 67 ; robot exclu des mesures, décision 36)
#
# La sonde elle-même : frontend/tests/purchase-probe/purchase-path.probe.ts, lancée
# toutes les 15 min par .github/workflows/purchase-path-probe.yml (runner GitHub,
# donc de l'extérieur, comme un client). Ce script n'ouvre aucun navigateur.
#
# Usage :
#   purchase-path-probe.sh alert <résultat.json>
#       Après chaque passage. Ouvre UNE issue d'incident (assignée à l'owner, donc
#       un e-mail) quand ce passage ET le passage précédent ont échoué, et
#       qu'aucun incident n'est déjà ouvert ; la ferme au premier passage réussi.
#       Fichier absent ou illisible = passage courant en échec (« sonde »).
#       Le passage précédent est jugé sur le résultat de SON parcours (result.json
#       de son artefact), jamais sur la conclusion de son run : un run rouge à
#       l'installation ou à l'alerte ne dit rien du parcours (mandat HT, rapport
#       HI § 3). Résultat absent ou illisible = INCONNU, ni vert ni rouge : on
#       remonte au passage décisif d'avant (au plus PROBE_PREVIOUS_LOOKBACK). Si
#       aucun des passages examinés n'a de résultat lisible, l'échec courant alerte
#       quand même (la sonde est aveugle : un inconnu n'est pas un vert).
#   purchase-path-probe.sh report <résultat.json> <parcours-achat.json>
#       Après chaque passage. Écrit l'agrégat des 24 h au format parcours-achat.v1
#       (disponibilité, temps par étape p50/p95/max/dernier, dernier passage et nombre
#       d'échecs consécutifs), lu par le rapport unique : .github/scripts/
#       morning-health-digest.sh (mandat AM), qui télécharge l'artefact du dernier run.
#       Disponibilité = parcours réussis / parcours ayant un verdict (result.json), et
#       non runs verts / runs (mandat IO, rapport IB § 3). Sont comptés à part :
#       runs_install_failed, parcours jamais lancé (étape JOURNEY_STEP sautée) ;
#       runs_without_detail, résultat absent ou illisible pour une autre raison.
#       version_reloads : passages où l'ouverture du panier, coupée par un rechargement
#       de version du site, a été reprise (champ version_reload du résultat).
#       Le même bilan est affiché dans le résumé du run (GITHUB_STEP_SUMMARY).
#
# Environnement :
#   GH_TOKEN, REPO (owner/nom)                        requis
#   GITHUB_RUN_ID                                     requis pour alert (passage courant)
#   PROBE_WORKFLOW   défaut purchase-path-probe.yml
#   PROBE_BRANCH     défaut main
#   PROBE_ASSIGNEE   défaut ak125 (destinataire de l'e-mail d'incident)
#   PROBE_ARTIFACT   défaut purchase-path-probe-result
#   PROBE_EXPECTED_RUNS_24H  défaut 96 (une exécution toutes les 15 min)
#   PROBE_PREVIOUS_LOOKBACK  défaut 4 (passages précédents examinés au plus, alert)
#   PROBE_GH_ATTEMPTS        défaut 3 (tentatives d'un appel gh sur erreur 5xx ou réseau)
#   PROBE_GH_RETRY_DELAY     défaut 10 (secondes ; attente = délai × n° de tentative)
#
# Codes de sortie : 0 traité (un parcours en échec sort 0 : son verdict est porté
# par l'étape « Parcours » et par l'issue) ; 3 configuration ; 4 API GitHub en échec
# après les tentatives (rien n'a été décidé, ce n'est pas un verdict du parcours).
#
# Données : uniquement étapes, durées, statuts et liens de runs. Le dépôt est
# public ; la sonde ne voit aucune donnée client et n'en écrit aucune ici.
# ==============================================================================
set -euo pipefail

: "${PROBE_WORKFLOW:=purchase-path-probe.yml}"
: "${PROBE_BRANCH:=main}"
: "${PROBE_ASSIGNEE:=ak125}"
: "${PROBE_ARTIFACT:=purchase-path-probe-result}"
: "${PROBE_EXPECTED_RUNS_24H:=96}"
: "${PROBE_PREVIOUS_LOOKBACK:=4}"
: "${PROBE_GH_ATTEMPTS:=3}"
: "${PROBE_GH_RETRY_DELAY:=10}"
SERVER="${GITHUB_SERVER_URL:-https://github.com}"
INCIDENT_PREFIX="🔴 Parcours d'achat PROD en échec"
# Nom de l'étape qui lance le parcours dans purchase-path-probe.yml (contrôlé par le test).
JOURNEY_STEP="Parcours d'achat (PROD, sans payer)"

die() { echo "[purchase-path-probe] $*" >&2; exit 3; }
log() { echo "[purchase-path-probe] $*" >&2; }

require_env() {
  [ -n "${GH_TOKEN:-}" ] || die "GH_TOKEN manquant"
  [ -n "${REPO:-}" ] || die "REPO manquant (owner/nom)"
  command -v gh >/dev/null || die "gh absent"
  command -v jq >/dev/null || die "jq absent"
}

run_url() { echo "$SERVER/$REPO/actions/runs/$1"; }

# ------------------------------------------------------------------------------
# Appels gh (mandat HT ; rapport HI § 3 : un 504 de l'API GraphQL sur « gh issue
# list » a mis l'étape Alerte en rouge, sans nouvelle tentative).
# Erreur transitoire = 5xx ou réseau : nouvelle tentative après délai × n° de
# tentative, PROBE_GH_ATTEMPTS au plus. Toute autre erreur (4xx, artefact absent)
# n'est pas retentée. Codes : 0 ; GH_TRANSIENT_EXHAUSTED (75) si l'erreur reste
# transitoire à la dernière tentative ; sinon le code de gh.
GH_TRANSIENT_RE='HTTP 5[0-9][0-9]|Bad Gateway|Service Unavailable|Gateway Timeout|error connecting to|i/o timeout|connection reset|connection refused|TLS handshake timeout|unexpected EOF|context deadline exceeded|request canceled|server misbehaving|no such host'
GH_TRANSIENT_EXHAUSTED=75
EXIT_GH_FAILED=4

gh_retry() {
  local max="${GH_MAX_ATTEMPTS:-$PROBE_GH_ATTEMPTS}" attempt=1 rc errf out
  errf=$(mktemp)
  while :; do
    rc=0
    out=$(gh "$@" 2>"$errf") || rc=$?
    if [ "$rc" -eq 0 ]; then
      rm -f "$errf"
      [ -z "$out" ] || printf '%s\n' "$out"
      return 0
    fi
    if ! grep -qiE "$GH_TRANSIENT_RE" "$errf"; then
      log "gh $1 $2 : erreur non transitoire (code $rc), sans nouvelle tentative : $(tr '\n' ' ' <"$errf" | cut -c1-300)"
      rm -f "$errf"
      return "$rc"
    fi
    if [ "$attempt" -ge "$max" ]; then
      log "gh $1 $2 : erreur transitoire à la tentative $attempt/$max, abandon : $(tr '\n' ' ' <"$errf" | cut -c1-300)"
      rm -f "$errf"
      return "$GH_TRANSIENT_EXHAUSTED"
    fi
    log "gh $1 $2 : erreur transitoire (tentative $attempt/$max), nouvel essai dans $((PROBE_GH_RETRY_DELAY * attempt)) s : $(tr '\n' ' ' <"$errf" | cut -c1-300)"
    sleep "$((PROBE_GH_RETRY_DELAY * attempt))"
    attempt=$((attempt + 1))
  done
}

# Échec persistant : message explicite et code 4, jamais un succès silencieux.
gh_fail() {
  echo "[purchase-path-probe] ÉCHEC de l'API GitHub sur « $* » : rien n'a été décidé (aucune issue ouverte, commentée ni fermée après ce point). Ce n'est pas un verdict du parcours ; code de sortie $EXIT_GH_FAILED." >&2
  exit "$EXIT_GH_FAILED"
}

gh_must() {
  local rc=0
  gh_retry "$@" || rc=$?
  [ "$rc" -eq 0 ] || gh_fail "gh $1 $2"
}

# Échec décisif d'un run : un passage annulé ou sauté ne dit rien du parcours.
DECISIVE='select(.status == "completed" and (.conclusion | IN("success","failure","timed_out","startup_failure")))'

open_incident() {
  gh_must issue list --repo "$REPO" --state open --limit 100 --json number,title,author \
    | jq -r --arg p "$INCIDENT_PREFIX" \
        '[.[] | select((.title | startswith($p)) and (.author.login | test("github-actions")))] | sort_by(.number) | .[0].number // empty'
}

# Verdict du parcours d'un passage, lu dans result.json de son artefact :
# « ok », « echec » ou « inconnu » (artefact absent, result.json absent ou
# illisible : run rouge à l'installation, expiré…). Un inconnu n'est jamais un vert.
run_verdict() {
  local id="$1" dir rc=0 verdict=inconnu
  dir=$(mktemp -d)
  gh_retry run download "$id" --repo "$REPO" -n "$PROBE_ARTIFACT" -D "$dir" >/dev/null || rc=$?
  if [ "$rc" -eq "$GH_TRANSIENT_EXHAUSTED" ]; then
    rm -rf "$dir"
    gh_fail "gh run download $id"
  fi
  if [ "$rc" -ne 0 ]; then
    log "passage $id : artefact « $PROBE_ARTIFACT » non téléchargé (code $rc) — résultat inconnu"
  elif ! jq -e '.schema == "purchase-path-probe/v1" and (.ok | type == "boolean")' "$dir/result.json" >/dev/null 2>&1; then
    log "passage $id : result.json absent ou illisible dans l'artefact — résultat inconnu"
  else
    verdict=$(jq -r 'if .ok then "ok" else "echec" end' "$dir/result.json")
  fi
  rm -rf "$dir"
  echo "$verdict"
}

# Résultat de parcours lisible : schéma v1 et verdict booléen.
result_readable() {
  [ -n "$1" ] && jq -e '.schema == "purchase-path-probe/v1" and (.ok | type == "boolean")' "$1" >/dev/null 2>&1
}

# ------------------------------------------------------------------------------
cmd_alert() {
  local result="${1:-}"
  require_env
  [ -n "${GITHUB_RUN_ID:-}" ] || die "GITHUB_RUN_ID manquant"

  local ok=false step="sonde" label="Exécution de la sonde (aucun résultat)" failure="résultat absent ou illisible" steps_md=""
  if [ -n "$result" ] && jq -e '.schema == "purchase-path-probe/v1"' "$result" >/dev/null 2>&1; then
    ok=$(jq -r '.ok == true' "$result")
    step=$(jq -r '.failed_step // "inconnue"' "$result")
    label=$(jq -r '.failed_label // "inconnue"' "$result")
    # Une ligne, sans gabarit Markdown ni mention : texte de l'erreur Playwright de la sonde.
    failure=$(jq -r '.failure // ""' "$result" | tr '\n`' '  ' | sed 's/@/(at)/g' | cut -c1-300)
    steps_md=$(jq -r '.steps[] | "| \(.step) | \(if .ok then "✅" else "⛔" end) | \(.ms) |"' "$result")
  fi

  local incident
  incident=$(open_incident)

  if [ "$ok" = "true" ]; then
    if [ -n "$incident" ]; then
      # Écriture non idempotente (un 5xx peut cacher un commentaire posté) : une
      # seule tentative ; en cas d'échec, le passage réussi suivant recommence.
      GH_MAX_ATTEMPTS=1 gh_must issue comment "$incident" --repo "$REPO" \
        --body "✅ Rétabli : parcours complet réussi au passage $(run_url "$GITHUB_RUN_ID")."
      gh_must issue close "$incident" --repo "$REPO" --reason completed
      log "incident #$incident fermé (rétabli)"
    else
      log "passage réussi, aucun incident ouvert"
    fi
    return 0
  fi

  if [ -n "$incident" ]; then
    # Une seule alerte par incident : pas de commentaire à chaque échec (chaque
    # commentaire renverrait un e-mail). L'historique est dans les runs.
    log "échec à l'étape « $step », incident #$incident déjà ouvert — pas de nouvelle alerte"
    return 0
  fi

  # Passages décisifs précédents, du plus récent au plus ancien, PROBE_PREVIOUS_LOOKBACK
  # au plus. Chacun est jugé sur le résultat de son parcours (run_verdict), pas sur la
  # conclusion de son run (rapport HI § 3 : un run rouge à l'alerte ou à l'installation
  # comptait comme un parcours en échec).
  local candidates
  candidates=$(gh_must run list --repo "$REPO" --workflow "$PROBE_WORKFLOW" --branch "$PROBE_BRANCH" --limit 20 \
      --json databaseId,status,conclusion,createdAt \
    | jq -r --argjson cur "$GITHUB_RUN_ID" --argjson n "$PROBE_PREVIOUS_LOOKBACK" \
        "[.[] | select(.databaseId != \$cur) | $DECISIVE] | sort_by(.createdAt) | reverse | .[:\$n][] | .databaseId")

  local id verdict prev_id="" prev_verdict="" examined=0 unknown_urls=""
  for id in $candidates; do
    examined=$((examined + 1))
    verdict=$(run_verdict "$id")
    if [ "$verdict" = "ok" ] || [ "$verdict" = "echec" ]; then
      prev_id="$id"
      prev_verdict="$verdict"
      break
    fi
    unknown_urls="$unknown_urls $(run_url "$id")"
  done

  if [ "$examined" -eq 0 ]; then
    log "1er échec consécutif (étape « $step »), aucun passage précédent — alerte au 2e"
    return 0
  fi
  if [ "$prev_verdict" = "ok" ]; then
    log "1er échec consécutif (étape « $step ») : parcours réussi au passage $prev_id — alerte au 2e"
    return 0
  fi
  if [ -z "$prev_verdict" ]; then
    log "aucun résultat lisible parmi les $examined passages précédents : inconnu, pas vert — alerte"
  fi

  local body
  body=$(mktemp)
  {
    if [ -n "$prev_id" ]; then
      echo "Le parcours d'achat simulé échoue **deux passages de suite** (décision 52, alerte décision 67)."
    else
      echo "Le parcours d'achat simulé échoue et **aucun des $examined passages précédents n'a de résultat de parcours lisible** : la sonde est aveugle depuis au moins $examined passages (un résultat inconnu ne compte pas comme réussi)."
    fi
    echo
    echo "- Étape en échec : **$label** (\`$step\`)"
    echo "- Erreur : $failure"
    echo "- Passage courant : $(run_url "$GITHUB_RUN_ID")"
    [ -z "$prev_id" ] || echo "- Passage précédent (parcours en échec) : $(run_url "$prev_id")"
    [ -z "$unknown_urls" ] || echo "- Passages sans résultat de parcours lisible (installation, artefact absent ou illisible) :$unknown_urls"
    echo
    if [ -n "$steps_md" ]; then
      echo "| Étape | Issue | Durée (ms) |"
      echo "|---|---|---|"
      echo "$steps_md"
      echo
    fi
    echo "Robot : UA \`AutoMecanik-PurchaseProbe-bot/1.0\`, aucun paiement, panier vidé et session fermée à chaque passage."
    echo "Cette issue se ferme seule au premier passage réussi ; aucune autre alerte n'est envoyée tant qu'elle reste ouverte."
  } >"$body"
  local url
  # Écriture non idempotente : une seule tentative (un 5xx peut cacher une issue créée ;
  # le passage suivant la verra ouverte, ou la créera s'il échoue encore).
  url=$(GH_MAX_ATTEMPTS=1 gh_must issue create --repo "$REPO" --title "$INCIDENT_PREFIX — étape « $label »" \
    --assignee "$PROBE_ASSIGNEE" --body-file "$body")
  rm -f "$body"
  log "incident ouvert : $url"
}

# ------------------------------------------------------------------------------
# Étapes, dans l'ordre du parcours (frontend/tests/purchase-probe/purchase-path.probe.ts).
STEPS_JSON='["accueil","vehicule","gamme","produit","ajout_panier","panier","commande","paiement","telephone","nettoyage"]'

cmd_report() {
  local current="${1:-}" out="${2:-}"
  require_env
  [ -n "${GITHUB_RUN_ID:-}" ] || die "GITHUB_RUN_ID manquant"
  [ -n "$out" ] || die "usage : report <résultat.json> <sortie.json>"
  local now since tmp runs
  now=$(date -u +%FT%TZ)
  since=$(date -u -d '24 hours ago' +%FT%TZ)
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' RETURN

  # Passages décisifs des 24 h, hors passage courant, du plus récent au plus ancien.
  runs=$(gh_must run list --repo "$REPO" --workflow "$PROBE_WORKFLOW" --branch "$PROBE_BRANCH" \
      --created ">=$since" --limit 200 --json databaseId,status,conclusion,createdAt)
  # Données de taille variable passées à jq par fichier, jamais en argument : un
  # argument est borné à 128 Kio par le noyau (MAX_ARG_STRLEN), dépassé vers 50
  # passages détaillés de ~2,6 Ko (« Argument list too long », mandat EY).
  jq -c --argjson cur "$GITHUB_RUN_ID" \
    "[.[] | select(.databaseId != \$cur) | $DECISIVE] | sort_by(.createdAt) | reverse" <<<"$runs" >"$tmp/runs.json"

  # Détail des passages précédents : un artefact par passage (rétention courte),
  # 8 téléchargements en parallèle, avec les tentatives de gh_retry.
  export -f gh_retry log
  export GH_TRANSIENT_RE GH_TRANSIENT_EXHAUSTED PROBE_GH_ATTEMPTS PROBE_GH_RETRY_DELAY
  jq -r '.[].databaseId' "$tmp/runs.json" \
    | xargs -r -P 8 -I{} bash -c 'gh_retry run download "$1" --repo "$2" -n "$3" -D "$4/$1" >/dev/null 2>&1 || true' \
        _ {} "$REPO" "$PROBE_ARTIFACT" "$tmp"

  # Passages avec un verdict de parcours (verdicts) ou sans (noverdict).
  local id
  : >"$tmp/verdicts"
  : >"$tmp/noverdict"
  for id in $(jq -r '.[].databaseId' "$tmp/runs.json"); do
    if result_readable "$tmp/$id/result.json"; then
      jq -c . "$tmp/$id/result.json" >>"$tmp/verdicts"
    else
      echo "$id" >>"$tmp/noverdict"
    fi
  done

  # Passage courant : fichier absent ou illisible = échec de la sonde elle-même
  # (last_run), sans verdict de parcours (hors disponibilité).
  if result_readable "$current"; then
    jq -c . "$current" | tee -a "$tmp/verdicts" >"$tmp/cur.json"
  else
    jq -cn --arg now "$now" '{schema:"purchase-path-probe/v1", ok:false, failed_step:"sonde", finished_at:$now, steps:[]}' >"$tmp/cur.json"
    echo "$GITHUB_RUN_ID" >>"$tmp/noverdict"
  fi
  jq -s . "$tmp/verdicts" >"$tmp/verdicts.json"

  # Sans verdict : panne d'installation si GitHub dit que l'étape du parcours a été
  # sautée (une étape d'avant a échoué). Parcours lancé sans résultat, ou état non lu :
  # inconnu, jamais une panne d'installation (elle masquerait un échec du parcours).
  xargs -r -P 8 -I{} bash -c 'gh_retry api "repos/$2/actions/runs/$1/jobs" >"$3/$1.jobs" 2>/dev/null || true' \
    _ {} "$REPO" "$tmp" <"$tmp/noverdict"
  local install_failed=0 unknown=0
  while read -r id; do
    if jq -e --arg step "$JOURNEY_STEP" \
      '[.jobs[].steps[]? | select(.name == $step) | .conclusion] | length > 0 and all(. == "skipped")' "$tmp/$id.jobs" >/dev/null 2>&1; then
      install_failed=$((install_failed + 1))
    else
      unknown=$((unknown + 1))
    fi
  done <"$tmp/noverdict"

  # Format parcours-achat.v1, lu par .github/scripts/morning-health-digest.sh (mandat AM).
  # consecutive_failures : échecs décisifs consécutifs jusqu'au passage courant compris
  # (0 s'il a réussi) ; l'alerte part à 2 (décision 67) ; calcul inchangé, sur les runs.
  # runs_total : passages ayant un verdict. Aucun verdict sur 24 h : 0 %, jamais 100.
  # Agrégats seulement : aucun texte d'erreur, aucune donnée client (issue publique).
  # --slurpfile lie un tableau des valeurs du fichier : [0] rend la valeur unique.
  jq -n --slurpfile cur "$tmp/cur.json" --slurpfile verdicts "$tmp/verdicts.json" --slurpfile runs "$tmp/runs.json" \
        --argjson steps "$STEPS_JSON" --argjson expected "$PROBE_EXPECTED_RUNS_24H" \
        --argjson install_failed "$install_failed" --argjson unknown "$unknown" \
        --arg now "$now" --arg url "$(run_url "$GITHUB_RUN_ID")" '
    $cur[0] as $cur | $verdicts[0] as $verdicts | $runs[0] as $runs
    | def pct(p): sort | .[((length * p) | ceil) - 1];
    def stat(p): if length > 0 then pct(p) else null end;
    ($verdicts | length) as $total
    | ([$verdicts[] | select(.ok)] | length) as $ok
    | [$verdicts[] | (.steps // [])[]] as $all
    | {
        schema: "parcours-achat.v1",
        generated_at: $now,
        window_hours: 24,
        availability_pct: (if $total == 0 then 0 else ($ok * 1000 / $total | floor) / 10 end),
        runs_total: $total,
        runs_ok: $ok,
        runs_expected: $expected,
        runs_install_failed: $install_failed,
        runs_without_detail: $unknown,
        version_reloads: ([$verdicts[] | select(.version_reload | type == "object")] | length),
        steps: [
          $steps[] as $s
          | ([($cur.steps // [])[] | select(.step == $s)] | first) as $c
          | ([$all[] | select(.step == $s and .ok == true) | .ms]) as $ms
          | select($c != null or ($ms | length) > 0)
          | {name: $s, p50_ms: ($ms | stat(0.5)), p95_ms: ($ms | stat(0.95)),
             max_ms: (if ($ms | length) > 0 then ($ms | max) else null end),
             last_ms: ($c.ms // null), ok: ($c.ok == true)}
        ],
        last_run: {
          at: ($cur.finished_at // $now),
          ok: ($cur.ok == true),
          failed_step: (if $cur.ok == true then null else ($cur.failed_step // "inconnue") end),
          consecutive_failures: (if $cur.ok == true then 0
            else 1 + ([$runs[] | .conclusion == "success"] | index(true) // length) end),
          url: $url
        }
      }' >"$out"
  if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
    jq -r '"### Parcours d’achat simulé, \(.window_hours) h", "",
      "- Disponibilité : \(.availability_pct) % (\(.runs_ok)/\(.runs_total) parcours réussis)",
      "- Rechargements de version repris au panier : \(.version_reloads)",
      "- Pannes d’installation (parcours non lancé, hors disponibilité) : \(.runs_install_failed)",
      "- Passages sans résultat lisible (hors disponibilité) : \(.runs_without_detail)"' "$out" >>"$GITHUB_STEP_SUMMARY"
  fi
  log "rapport écrit : $(jq -c '{availability_pct, runs_ok, runs_total, version_reloads, runs_install_failed, runs_without_detail, last: .last_run.ok, cf: .last_run.consecutive_failures}' "$out")"
}

case "${1:-}" in
  alert) shift; cmd_alert "$@" ;;
  report) shift; cmd_report "$@" ;;
  *) echo "usage: $0 alert <résultat.json> | report <résultat.json> <parcours-achat.json>" >&2; exit 3 ;;
esac
