#!/usr/bin/env bash
# Codex contrôleur — relecture après coup, en lecture seule, de ce qui est fusionné sur main.
#
# routine:
#   id: codex-controleur
#   owner: Marwane
#   departement: 23-ia-agents
#   kpi: absent (useful_capabilities_not_complexity, producteur absent)
#   trigger: minuteur systemd utilisateur de la machine DEV, une fois par jour
#            (automecanik-codex-controleur.timer, livré non installé)
#   approach: liste les PR fusionnées sur main depuis le dernier passage réussi (curseur gardé
#             hors dépôt), les fait relire une par une par `codex exec` en lecture seule dans un
#             worktree jetable à jour de main, avec la consigne permanente (consigne.md) et la
#             sortie sous schéma (constats.schema.json) ; range les constats bruts hors dépôt et
#             écrit un résumé du jour. Ne bloque, n'écrit, ne corrige et ne publie rien.
#   evidence: $ETAT/bruts/<jour>/<objet>/ (méta et last.json de la dernière relecture réussie, chaque
#             tentative dans tentatives/<NN>/) + $ETAT/resume-<jour>.md ;
#             dernier état dans ~/.local/state/automecanik/cron/codex-controleur.json (cron_report),
#             affiché par le hook SessionStart
#   escalation: quota épuisé, version de Codex inattendue ou échec = arrêt propre, curseur
#               inchangé, état « error »/« warn » visible au début de chaque session Claude ;
#               reprise au passage suivant sans rien sauter ; arrêt = systemctl --user disable --now
#               automecanik-codex-controleur.timer
#   secret: aucun dans le dépôt ; compte Codex de la machine DEV (auth.json jamais lu par la routine)
#
# Usage :
#   codex-controleur.sh init --depuis 2026-11-19T00:00:00Z   crée le curseur (refus s'il existe)
#   codex-controleur.sh quotidien [--max N]                   relit les PR fusionnées depuis le curseur
#   codex-controleur.sh lot --nom NOM --liste FICHIER [--departement NN]
#                                                             audit d'un lot de fichiers (curseur intact)
#   codex-controleur.sh ignorer --pr N --motif TEXTE          marque une PR comme non relue, avec motif
#   codex-controleur.sh resumer [--jour AAAA-MM-JJ]           régénère le résumé d'un jour (aujourd'hui par défaut)
#   codex-controleur.sh commande                              affiche la commande Codex effective
# Codes de sortie : 0 fait ; 1 échec ; 2 usage ; 4 version de Codex inattendue ; 5 quota épuisé ;
#   6 curseur absent ; 7 passage déjà en cours.
# Apostrophes typographiques voulues dans les textes français.
# shellcheck disable=SC1112
set -euo pipefail
umask 077   # constats bruts privés : ils peuvent citer le contenu des fichiers lus

ICI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONSIGNE="$ICI/consigne.md"
SCHEMA="$ICI/constats.schema.json"
DEPOT="${CODEX_CONTROLEUR_DEPOT:-$(cd "$ICI/../../.." && pwd)}"
ETAT="${CODEX_CONTROLEUR_ETAT:-${XDG_STATE_HOME:-$HOME/.local/state}/automecanik/codex-controleur}"
BIN="${CODEX_CONTROLEUR_BIN:-codex}"
VERSION="${CODEX_CONTROLEUR_VERSION:-0.177.1}"
MODELE="${CODEX_CONTROLEUR_MODELE:-gpt-6.3-astra}"
EFFORT="${CODEX_CONTROLEUR_EFFORT:-high}"
MAX_PR="${CODEX_CONTROLEUR_MAX_PR:-40}"
DIFF_MAX="${CODEX_CONTROLEUR_DIFF_MAX:-400000}"   # octets ; au-delà, plan de lecture chemin par chemin
BRANCHE="${CODEX_CONTROLEUR_BRANCHE:-main}"
JOB="codex-controleur"
# Fichiers générés retirés du diff joint (Codex peut toujours les lire dans le worktree).
EXCLUS=(':(exclude)package-lock.json' ':(exclude)**/package-lock.json' ':(exclude)audit/registry/**'
        ':(exclude).claude/knowledge/REPO_MAP.md' ':(exclude)audit/dependencies/**'
        ':(exclude)audit/cleanup/pr-8-controlled-cleanup-candidates.json'
        ':(exclude)audit/cleanup/pr-8-deletion-proof.md' ':(exclude)audit/module-boundaries.json')
# Codes d'erreur de Codex qui signalent la fin du quota ou une limite de débit (relevés dans le
# binaire 0.170.0) : arrêt propre, reprise au passage suivant.
QUOTA_RE='usage_limit_(reached|exceeded)|usage limit|quota_exceeded|quota exceeded|credits_depleted|rate_limit_exceeded|spend_limit_exceeded'
usage() { sed -n '/^# Usage :/,/^# Codes de sortie/p' "${BASH_SOURCE[0]}" >&2; exit 2; }
OUTIL="codex-controleur"
# shellcheck source=commun.sh
source "$ICI/commun.sh"   # SENSIBLE_RE, die, horodate, gh_depot, rapport, garder_depot, verrou, preparer_worktree

CMD="${1:-}"; shift || true
DEPUIS=""; NOM=""; LISTE=""; DEPT=""; PR=""; MOTIF=""; JOUR=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --depuis) DEPUIS="${2:-}"; shift 2 ;;
    --max) MAX_PR="${2:-}"; shift 2 ;;
    --nom) NOM="${2:-}"; shift 2 ;;
    --liste) LISTE="${2:-}"; shift 2 ;;
    --departement) DEPT="${2:-}"; shift 2 ;;
    --pr) PR="${2:-}"; shift 2 ;;
    --motif) MOTIF="${2:-}"; shift 2 ;;
    --jour) JOUR="${2:-}"; shift 2 ;;
    *) usage ;;
  esac
done
[[ "$MAX_PR" =~ ^[1-9][0-9]*$ ]] || die "--max doit être un entier positif" 2

garder_depot   # avant toute écriture

CURSEUR="$ETAT/curseur.json"   # {"depuis": ISO, "faites": [{"pr": N, "fusion": ISO, "statut": ...}]}
mkdir -p "$ETAT/bruts"
# umask ne resserre pas un dossier déjà là (créé avant, ou par un autre outil) : droits posés ici.
chmod 700 "$ETAT" "$ETAT/bruts"

# --- Commande Codex : cadre éprouvé par l'essai CP (lecture seule, sans configuration utilisateur) ---
WT=""
paquet_codex() { # dossier packages/standalone de l'installation de Codex, s'il existe
  local b; b="$(readlink -f "$(command -v "$BIN")" 2>/dev/null)" || return 0
  while [[ "$b" != "/" && -n "$b" ]]; do
    [[ "$(basename "$b")" == "standalone" ]] && { echo "$b"; return 0; }
    b="$(dirname "$b")"
  done
}
commande_codex() { # remplit le tableau CODEX_CMD ; $1 = fichier last.json
  local git_commun pkg perms
  git_commun="${GIT_COMMUN:-$(git -C "$WT" rev-parse --path-format=absolute --git-common-dir)}"
  pkg="$(paquet_codex)"
  perms="{\":minimal\"=\"read\",\"$WT\"=\"read\",\"$git_commun\"=\"read\""
  [[ -z "$pkg" ]] || perms+=",\"$pkg\"=\"read\""
  perms+="}"
  CODEX_CMD=("$BIN" exec --ignore-user-config --ignore-rules --ephemeral -s read-only
    -c 'shell_environment_policy.inherit="core"'
    --disable apps --disable plugins --disable remote_plugin --disable hooks
    --disable browser_use --disable browser_use_external --disable computer_use
    --disable in_app_browser --disable image_generation --disable multi_agent
    --disable tool_suggest --disable skill_mcp_dependency_install --disable goals
    --json
    -c 'default_permissions="controleur"'
    -c 'approval_policy="never"'
    -c "permissions.controleur.filesystem=$perms"
    -m "$MODELE" -c "model_reasoning_effort=\"$EFFORT\""
    -C "$WT" --output-schema "$SCHEMA" -o "$1")
}

verifier_codex() {
  command -v "$BIN" > /dev/null || die "Codex introuvable ($BIN)" 4
  local v; v="$("$BIN" --version 2>&1 | head -n1)" || true
  [[ "$v" == "codex-cli $VERSION" ]] || {
    rapport error 0 "version de Codex inattendue : « $v », attendue codex-cli $VERSION ; rien relu" '{}'
    die "version de Codex inattendue : « $v », attendue codex-cli $VERSION" 4
  }
}

# Sortie exploitable : forme attendue, et chaque constat localisé, motivé et classé, vérifié ici sans
# dépendre du respect du schéma par le modèle. $s = constats.schema.json, seule source des valeurs
# admises pour la gravité, la catégorie et la confiance.
SORTIE_VALIDE='$s[0].properties.findings.items.properties as $p
  | (.findings|type=="array") and (.files_read|type=="array") and (.notes|type=="string")
  and all(.findings[]; (.line|type=="number" and . >= 1 and . == floor)
    and all(.file, .title, .evidence, .proposed_fix; type=="string" and test("\\S"))
    and (.severity | IN($p.severity.enum[])) and (.category | IN($p.category.enum[]))
    and (.confidence | IN($p.confidence.enum[])))'

# --- Gros diff : plan de lecture chemin par chemin, contre le premier parent ---
# Au-delà de DIFF_MAX, le diff filtré n'est pas joint en bloc : l'entrée liste tous les chemins
# qu'il contient (mêmes exclusions), chacun avec son statut et la commande qui rend ses seuls
# hunks contre le premier parent. Un chemin plus long que DIFF_MAX est découpé en morceaux d'au
# plus DIFF_MAX octets, coupés de préférence au début d'un hunk ; une ligne plus longue que le
# seuil n'est jamais coupée : elle forme seule son morceau, signalé dans le plan (mandat GP). Le
# seuil règle la quantité lue à la fois ; il ne retire aucun changement : la concaténation des
# lectures doit égaler le diff filtré, sinon le plan est refusé et la PR reste en attente.
# Un chemin qui est un fichier d'un côté et un répertoire de l'autre (type changé) : le pathspec
# « :(literal)x » rendrait aussi x/…, listés à part ; ses descendants en sont exclus (mandat GP).
citer() { local s="${1//\'/\'\\\'\'}"; printf "'%s'" "$s"; }   # mot shell POSIX entre apostrophes
morceaux() { # $1 = fichier de diff ; une ligne « début fin octets » par morceau d'au plus DIFF_MAX
  # octets, sauf un morceau d'une seule ligne plus longue que DIFF_MAX
  LC_ALL=C awk -v max="$DIFF_MAX" '
    { lg[NR] = length($0) + 1; hk[NR] = ($0 ~ /^@@ /) }
    END {
      s = 1; b = 0; dh = 0
      for (i = 1; i <= NR; i++) {
        if (b + lg[i] > max && i > s) {
          c = (dh > s) ? dh : i
          o = 0; for (k = s; k < c; k++) o += lg[k]
          print s, c - 1, o
          b = 0; for (k = c; k < i; k++) b += lg[k]
          s = c; dh = 0
          if (b + lg[i] > max && i > s) { print s, i - 1, b; s = i; b = 0 }
        }
        if (hk[i] && i > s) dh = i
        b += lg[i]
      }
      if (s <= NR) print s, NR, b
    }' "$1"
}
plan_lecture() { # $1 = premier parent, $2 = fusion, $3 = taille du diff filtré, $4 = dossier ; plan sur stdout
  local parent="$1" sha="$2" taille="$3" tmp="$4/plan.tmp" cat="$4/plan-concat.tmp" filtre="$4/plan-filtre.tmp"
  local st p q r lab cmd octets nb total i=0 deb fin oct sous
  local -a ent=() pathspec
  local -A reps=()   # répertoires parents des chemins du diff : un chemin qui en est un a changé de type
  while IFS= read -r -d '' st; do
    IFS= read -r -d '' p || return 1
    q=""; if [[ "$st" == [RC]* ]]; then IFS= read -r -d '' q || return 1; fi
    ent+=("$st" "$p" "$q")
    for r in "$p" "$q"; do while [[ "$r" == */* ]]; do r="${r%/*}"; reps["$r"]=1; done; done
  done < <(git -C "$WT" diff -z --name-status -M "$parent" "$sha" -- . "${EXCLUS[@]}")
  total=$(( ${#ent[@]} / 3 ))
  [[ "$total" -gt 0 ]] || return 1
  # Diff filtré de référence, lu d'abord : il dit si une ligne dépasse le seuil (texte du plan et
  # de l'objet), puis sert au contrôle final.
  git -C "$WT" diff -M "$parent" "$sha" -- . "${EXCLUS[@]}" > "$filtre"
  LIGNE_LONGUE=""
  ! LC_ALL=C awk -v max="$DIFF_MAX" 'length($0) + 1 > max { t = 1; exit } END { exit !t }' "$filtre" || LIGNE_LONGUE=1
  : > "$cat"
  echo "PLAN DE LECTURE — diff filtré de $taille octets, au-delà du seuil de $DIFF_MAX octets : il n'est pas joint en bloc."
  echo "Premier parent $parent, commit de fusion $sha, $total chemins pertinents (mêmes fichiers générés retirés que pour un diff joint)."
  echo "Chaque commande se lance à la racine du worktree et rend les hunks d'un seul chemin contre le premier parent."
  if [[ -z "$LIGNE_LONGUE" ]]; then
    echo "Un chemin plus long que le seuil est découpé en morceaux d'au plus $DIFF_MAX octets : lis-les tous, dans l'ordre."
  else
    echo "Un chemin plus long que le seuil est découpé en morceaux d'au plus $DIFF_MAX octets, sauf une ligne plus longue que le seuil, jamais coupée : elle forme seule un morceau, signalé sous sa commande. Lis-les tous, dans l'ordre."
  fi
  echo
  while [[ "$i" -lt "$total" ]]; do
    st="${ent[$((i * 3))]}"; p="${ent[$((i * 3 + 1))]}"; q="${ent[$((i * 3 + 2))]}"; i=$((i + 1))
    if [[ -n "$q" ]]; then
      pathspec=(":(literal)$p" ":(literal)$q")
      cmd="git diff -M $parent $sha -- $(citer ":(literal)$p") $(citer ":(literal)$q")"
    else
      pathspec=(":(literal)$p"); cmd="git diff $parent $sha -- $(citer ":(literal)$p")"
    fi
    sous=""
    for r in "$p" "$q"; do
      [[ -n "$r" && -n "${reps[$r]:-}" ]] || continue
      pathspec+=(":(exclude,literal)$r/"); cmd+=" $(citer ":(exclude,literal)$r/")"; sous+="${sous:+, }$r/"
    done
    git -C "$WT" diff ${q:+-M} "$parent" "$sha" -- "${pathspec[@]}" > "$tmp"
    cat "$tmp" >> "$cat"
    octets="$(stat -c %s "$tmp")"
    case "$st" in
      A) lab="ajouté" ;; M) lab="modifié" ;; D) lab="supprimé" ;; T) lab="type changé" ;;
      R*) lab="renommé (similarité $((10#${st#R})) %)" ;; C*) lab="copié (similarité $((10#${st#C})) %)" ;; *) lab="statut $st" ;;
    esac
    # Caractères de contrôle d'un nom remplacés dans le libellé ; la commande, citée, reste exacte.
    p="${p//[[:cntrl:]]/?}"; q="${q//[[:cntrl:]]/?}"
    # Type changé : le libellé dit que les chemins sous le répertoire sont lus à part.
    sous="${sous//[[:cntrl:]]/?}"
    [[ -z "$sous" ]] || lab+=" (chemins sous $sous lus à part)"
    if [[ "$octets" -le "$DIFF_MAX" ]]; then
      echo "$i/$total · $lab · $p${q:+ → $q} · $octets octets"
      echo "  $cmd"
    else
      nb="$(morceaux "$tmp" | wc -l)"
      echo "$i/$total · $lab · $p${q:+ → $q} · $octets octets, en $nb morceaux"
      while read -r deb fin oct; do
        echo "  $cmd | sed -n '$deb,${fin}p;${fin}q'"
        [[ "$oct" -le "$DIFF_MAX" ]] \
          || echo "    (morceau de $oct octets, au-delà du seuil : une seule ligne plus longue que $DIFF_MAX octets, jamais coupée)"
      done < <(morceaux "$tmp")
    fi
  done
  # Contrôle : les lectures du plan, mises bout à bout, rendent exactement le diff filtré.
  cmp -s "$filtre" "$cat" || return 1
  rm -f "$tmp" "$cat" "$filtre"
}

# --- Tentatives : chaque passage Codex est gardé à part, jamais écrasé par une relance ---
# $d/tentatives/<NN>/ : tentative.json (écrit « en_cours » avant le lancement de Codex, complété
# après), evenements.jsonl, stderr.txt, last.json. $d/meta.json et $d/last.json sont des copies
# de la dernière relecture réussie (à défaut, meta.json de la dernière tentative terminée), aux
# chemins lus par le tri (bruts/*/*/meta.json), publiées par publier() : un dossier tentatives/
# n'ajoute aucun objet à ce motif. Compteur absent = null, jamais 0.
SANS_COMPTEURS='{"entree":null,"cache":null,"sortie":null,"raisonnement":null,"tours":0,"tours_echoues":0}'
compteurs() { # $1 = evenements.jsonl ; somme des usages de turn.completed, null si un tour n'en donne pas
  [[ -f "$1" ]] || { echo "$SANS_COMPTEURS"; return 0; }
  # Ligne tronquée (passage tué en pleine écriture) ignorée, pas fatale.
  jq -cR 'fromjson? // empty | select(type == "object")' "$1" 2> /dev/null | jq -sc '
    def somme($k): if length == 0 or any(.[]; .[$k] == null) then null else map(.[$k]) | add end;
    [.[] | select(.type == "turn.completed") | (.usage // {})] as $u
    | {entree: ($u | somme("input_tokens")), cache: ($u | somme("cached_input_tokens")),
       sortie: ($u | somme("output_tokens")), raisonnement: ($u | somme("reasoning_output_tokens")),
       tours: ($u | length), tours_echoues: ([.[] | select(.type == "turn.failed")] | length)}' \
    || echo "$SANS_COMPTEURS"
}
CONTROLEUR_JSON=""
version_controleur() { # commit du script exécuté, empreinte de codex-controleur.sh + commun.sh
  [[ -z "$CONTROLEUR_JSON" ]] || return 0
  local c m e
  c="$(git -C "$ICI" rev-parse -q --verify HEAD 2> /dev/null || true)"
  # GIT_OPTIONAL_LOCKS=0 : git status n'écrit pas l'index du clone.
  m="$(GIT_OPTIONAL_LOCKS=0 git -C "$ICI" status --porcelain -- . 2> /dev/null || true)"
  e="$(cat "$ICI/codex-controleur.sh" "$ICI/commun.sh" | sha256sum | cut -d' ' -f1)"
  CONTROLEUR_JSON="$(jq -nc --arg c "$c" --arg m "$m" --arg e "$e" \
    '{commit: (if $c == "" then null else $c end), modifie: (if $c == "" then null else ($m != "") end),
      scripts_sha256: $e}')"
}
INCOMPLET='(.issue == "interruption") or (.compteurs.entree == null) or (.compteurs.cache == null)
  or (.compteurs.sortie == null) or ((.compteurs.tours_echoues // 0) > 0)'
# Dossier d'ancien format (meta.json au premier niveau, sans tentatives/) : sa dernière tentative,
# seule gardée, passe dans tentatives/01 avant qu'une relance du même jour ne l'écrase.
reprendre_ancien() { # $1 = dossier de l'objet
  local d="$1" t f
  [[ ! -d "$d/tentatives" ]] || return 0
  [[ -f "$d/meta.json" || -f "$d/evenements.jsonl" ]] || return 0
  t="$d/tentatives/01"; mkdir -p "$t"
  for f in evenements.jsonl stderr.txt last.json meta.json; do [[ ! -e "$d/$f" ]] || mv -f "$d/$f" "$t/$f"; done
  ancienne_tentative "$d" "$t" > "$t/tentative.json"
}
ancienne_tentative() { # $1 = dossier de l'objet, $2 = dossier des fichiers ; tentative.json synthétisé
  local d="$1" t="$2" o q="" l=""
  o="$(basename "$d")"
  if [[ -f "$t/stderr.txt" ]] && grep -qiE "$QUOTA_RE" "$t/stderr.txt"; then q=1; fi
  [[ ! -s "$t/last.json" ]] || l=1
  jq -n --arg o "$o" --arg j "$(basename "$(dirname "$d")")" --argjson c "$(compteurs "$t/evenements.jsonl")" \
    --arg l "$l" --arg q "$q" --slurpfile m <(cat "$t/meta.json" 2> /dev/null || echo null) "
    (\$m[0] // {}) as \$m
    | {format: \"anterieur\", objet: \$o, jour: \$j, tentative: \"01\",
       pr: (\$o | capture(\"^pr(?<n>[0-9]+)\$\").n // null | if . == null then null else tonumber end),
       lot: (\$o | capture(\"^lot-(?<n>.+)\$\").n // null), fusion: null, premier_parent: null,
       base: (\$m.base // null), debut: null, fin: null, duree_s: (\$m.duree_s // null), controleur: null,
       consigne_sha256: (\$m.consigne_sha256 // null), modele: (\$m.modele // null),
       effort: (\$m.effort // null), codex: (\$m.codex // null), code: (\$m.code // null),
       issue: (if \$m.code == null then \"interruption\" elif \$m.code == 0 and \$l == \"1\" then \"relue\"
               elif \$q == \"1\" then \"quota\" else \"echec\" end),
       compteurs: \$c, ecrasement_possible: true}
    | . + (if \$m.alerte then {alerte: \$m.alerte} else {} end)
    | .incomplet = ($INCOMPLET)"
}
# Tentatives restées « en_cours » : sous le verrou, aucun passage ne tourne, celui qui les portait
# a été tué. Elles sont closes « interruption », compteurs relus dans leurs événements, et les
# résumés de leurs jours régénérés.
clore_interrompues() {
  local f t j jours=""
  for f in "$ETAT"/bruts/*/*/tentatives/*/tentative.json; do
    [[ -f "$f" ]] || continue
    [[ "$(jq -r '.issue' "$f" 2> /dev/null)" == "en_cours" ]] || continue
    t="$(dirname "$f")"
    jq --argjson c "$(compteurs "$t/evenements.jsonl")" --arg le "$(horodate)" \
      ".issue = \"interruption\" | .compteurs = \$c | .close_le = \$le | .incomplet = ($INCOMPLET)" \
      "$f" > "$f.tmp" && mv -f "$f.tmp" "$f"
    j="$(basename "$(dirname "$(dirname "$(dirname "$t")")")")"
    [[ " $jours " == *" $j "* ]] || jours+=" $j"
  done
  for j in $jours; do resumer "$ETAT/bruts/$j" "$ETAT/resume-$j.md"; done
}

# Un passage Codex : $1 = dossier de l'objet, $2 = texte de l'objet, $3 = entrée standard (ou
# vide). Globales lues : FUSION et PARENT (vides pour un lot), BASE. Écrit TENTATIVE (dossier de
# la tentative). Retour : 0 constats valides et publiés au premier niveau ; 5 quota ; 3 constats
# valides mais copies de premier niveau non publiées ; 1 autre échec.
passage() {
  local d="$1" objet="$2" entree="${3:-/dev/null}" debut t0 code=0 empreinte n t rc issue
  mkdir -p "$d"
  reprendre_ancien "$d"
  # Empreinte prise sur le texte réellement joint au prompt, pas sur le fichier en fin de passage.
  { cat "$CONSIGNE"; printf '\nOBJET DU PASSAGE\n%s\n' "$objet"; } > "$d/prompt.txt"
  empreinte="$(sed '/^OBJET DU PASSAGE$/,$d' "$d/prompt.txt" | head -c -1 | sha256sum | cut -d' ' -f1)"
  n=1; while [[ -e "$d/tentatives/$(printf '%02d' "$n")" ]]; do n=$((n + 1)); done
  t="$d/tentatives/$(printf '%02d' "$n")"; TENTATIVE="$t"; mkdir -p "$t"
  version_controleur
  debut="$(horodate)"; t0=$(date +%s)
  jq -n --arg o "$(basename "$d")" --arg j "$(basename "$(dirname "$d")")" --arg n "$(basename "$t")" \
    --arg fusion "${FUSION:-}" --arg parent "${PARENT:-}" --arg base "$BASE" --arg debut "$debut" \
    --argjson ctrl "$CONTROLEUR_JSON" --arg consigne "$empreinte" --arg modele "$MODELE" \
    --arg effort "$EFFORT" --arg version "$VERSION" --argjson c "$SANS_COMPTEURS" \
    '{format: 2, objet: $o, jour: $j, tentative: $n,
      pr: ($o | capture("^pr(?<n>[0-9]+)$").n // null | if . == null then null else tonumber end),
      lot: ($o | capture("^lot-(?<n>.+)$").n // null),
      fusion: (if $fusion == "" then null else $fusion end),
      premier_parent: (if $parent == "" then null else $parent end), base: $base,
      debut: $debut, fin: null, duree_s: null, controleur: $ctrl, consigne_sha256: $consigne,
      modele: $modele, effort: $effort, codex: $version, issue: "en_cours", code: null,
      compteurs: ($c | .tours = null | .tours_echoues = null), incomplet: true}' > "$t/tentative.json"
  commande_codex "$t/last.json"
  env -u GH_TOKEN -u GITHUB_TOKEN -u GH_ENTERPRISE_TOKEN "${CODEX_CMD[@]}" "$(cat "$d/prompt.txt")" \
    < "$entree" > "$t/evenements.jsonl" 2> "$t/stderr.txt" || code=$?
  # Quota : cherché dans les seules erreurs (stderr, événements error/turn.failed), jamais dans le
  # texte des fichiers que Codex a lus (ce script contient lui-même ces mots).
  # Erreurs lues d'abord dans une variable : `grep -q` en bout de tube, avec pipefail, ferait
  # échouer le tube (SIGPIPE de l'écrivain) précisément quand le motif est trouvé.
  local erreurs alerte="" texte
  erreurs="$(cat "$t/stderr.txt"; jq -c 'select(.type=="error" or .type=="turn.failed")' \
    "$t/evenements.jsonl" 2> /dev/null || true)"
  if [[ "$code" -ne 0 || ! -s "$t/last.json" ]] && grep -qiE "$QUOTA_RE" <<< "$erreurs"; then
    rc=5; issue=quota
  elif [[ "$code" -ne 0 || ! -s "$t/last.json" ]] \
    || ! jq -e --slurpfile s "$SCHEMA" "$SORTIE_VALIDE" "$t/last.json" > /dev/null 2>&1; then
    rc=1; issue=echec
    [[ "$code" -ne 0 || ! -s "$t/last.json" ]] \
      || echo "codex-controleur : sortie refusée (forme, ou constat sans fichier, ligne, titre, preuve, correction ou classement valide) : $t/last.json" >&2
  else
    rc=0; issue=relue
    texte="$(jq -r '.notes, (.findings[] | tostring)' "$t/last.json")"
    if grep -qE "$SENSIBLE_RE" <<< "$texte"; then alerte=donnee_sensible_possible; fi
  fi
  jq --arg fin "$(horodate)" --argjson duree $(( $(date +%s) - t0 )) --argjson code "$code" \
    --arg issue "$issue" --arg alerte "$alerte" --argjson c "$(compteurs "$t/evenements.jsonl")" \
    ".fin = \$fin | .duree_s = \$duree | .code = \$code | .issue = \$issue | .compteurs = \$c
     | (if \$alerte == \"\" then . else .alerte = \$alerte end) | .incomplet = ($INCOMPLET)" \
    "$t/tentative.json" > "$t/tentative.tmp" && mv -f "$t/tentative.tmp" "$t/tentative.json"
  # Copies non publiées : une relecture réussie devient l'échec 3 ; un échec garde son code.
  if ! publier "$d" "$t" "$rc"; then [[ "$rc" -ne 0 ]] || rc=3; fi
  return "$rc"
}

# Copies de premier niveau ($d/meta.json, $d/last.json), seules lues par le tri et le résumé
# (mandat GP, constats 12-10#pr2315#0 et #4). Une relecture réussie les remplace toutes deux ;
# un échec ne touche jamais celles d'une relecture réussie précédente et n'écrit, sinon, que
# meta.json. Chaque copie est écrite dans un fichier temporaire du même dossier, relue, puis
# renommée : aucune copie partielle n'est visible. Ordre des renommages : entre les deux, le
# résumé ne montre jamais des constats qu'une alerte « donnee_sensible_possible » devait retenir.
# $1 = dossier de l'objet, $2 = dossier de la tentative, $3 = code du passage (0 = relue).
# Retour non nul : copie non publiée, message sur stderr ; à l'appelant d'arrêter.
publier() {
  local d="$1" t="$2" rc="$3" m="" l="" n
  n="$(basename "$t")"
  if [[ "$rc" -ne 0 && -s "$d/last.json" ]]; then return 0; fi
  # Copie de méta : champs d'avant (compteurs null si inconnus) et repères de tentative.
  m="$(mktemp "$d/.meta.XXXXXX")" \
    && jq '{base, modele, effort, codex, consigne_sha256, code, duree_s,
         entree: .compteurs.entree, cache: .compteurs.cache, sortie: .compteurs.sortie,
         raisonnement: .compteurs.raisonnement}
        + (if .alerte then {alerte} else {} end)
        + {tentative, issue, debut, fin, fusion, premier_parent, controleur, incomplet}' \
      "$t/tentative.json" > "$m" \
    && jq -e --arg n "$n" '.tentative == $n' "$m" > /dev/null 2>&1 \
    || { rm -f "$m"; echo "$OUTIL : copie de premier niveau $d/meta.json non écrite (tentative $n)" >&2; return 1; }
  if [[ "$rc" -eq 0 ]]; then
    l="$(mktemp "$d/.last.XXXXXX")" && cp -- "$t/last.json" "$l" && cmp -s "$t/last.json" "$l" \
      || { rm -f "$m" "$l"; echo "$OUTIL : copie de premier niveau $d/last.json non écrite (tentative $n)" >&2; return 1; }
    # Alerte nouvelle : méta d'abord (le résumé retient déjà les anciens constats) ; sinon
    # constats d'abord (sans alerte, rien à retenir dans les nouveaux).
    if jq -e '.alerte' "$m" > /dev/null 2>&1; then
      mv -f "$m" "$d/meta.json" && mv -f "$l" "$d/last.json"
    else
      mv -f "$l" "$d/last.json" && mv -f "$m" "$d/meta.json"
    fi || { rm -f "$m" "$l"; echo "$OUTIL : copies de premier niveau de $d non publiées (tentative $n)" >&2; return 1; }
  else
    mv -f "$m" "$d/meta.json" || { rm -f "$m"; echo "$OUTIL : copie de premier niveau $d/meta.json non publiée (tentative $n)" >&2; return 1; }
  fi
}

# Toutes les tentatives d'un jour, une par ligne JSON, chacune une seule fois : celles de
# tentatives/ ou, pour un dossier d'ancien format, sa seule dernière tentative.
releve_jour() { # $1 = dossier du jour
  local o f
  for o in "$1"/*/; do
    o="${o%/}"
    if [[ -d "$o/tentatives" ]]; then
      for f in "$o"/tentatives/*/tentative.json; do [[ ! -f "$f" ]] || jq -c . "$f"; done
    elif [[ -f "$o/meta.json" || -f "$o/prompt.txt" ]]; then
      # prompt.txt sans meta.json : passage d'ancien format tué pendant Codex.
      ancienne_tentative "$o" "$o" | jq -c .
    fi
  done
}

# Résumé du jour (hors dépôt), régénéré entièrement à partir des tentatives : rien n'y est cumulé,
# une régénération rend les mêmes comptes. Constats : dernière tentative relue de chaque objet.
resumer() { # $1 = dossier du jour, $2 = fichier résumé
  local jour="$1" out="$2" o tent sev
  tent="$(releve_jour "$jour" | jq -sc 'sort_by(.objet, .tentative)')"
  sev="$(for o in "$jour"/*/; do
      [[ -s "$o/last.json" ]] || continue
      jq -c --arg o "$(basename "$o")" '{($o): [.findings[]?.severity]}' "$o/last.json" 2> /dev/null || true
    done | jq -sc 'add // {}')"
  {
    echo "# Codex contrôleur — résumé du $(basename "$jour")"
    echo
    echo "Écrit le $(horodate)"
    echo
    jq -r --argjson sev "$sev" -f <(cat <<'JQ'
def n: if . == null then "inconnu" else tostring end;
def hc: if .compteurs.entree != null and .compteurs.cache != null
        then .compteurs.entree - .compteurs.cache else null end;
def tot(f): [.[] | f] as $v | [$v[] | select(. != null)] as $k
  | if ($v | length) == 0 then "0"
    elif ($k | length) == ($v | length) then ($k | add | tostring)
    elif ($k | length) == 0 then "inconnu"
    else "≥ \($k | add) (inconnu pour \(($v | length) - ($k | length)))" end;
def nb(i): [.[] | select(.issue == i)] | length;
def vals(f): [.[] | f | select(. != null) | tostring] | unique | join(", ");
def ctrl: if .controleur == null then (if .format == "anterieur" then "ancien format" else "?" end)
          else (.controleur.commit // "?")[0:12] + (if .controleur.modifie then " (modifié)" else "" end) end;
def sv($o; s): [($sev[$o] // [])[] | select(. == s)] | length;
def incomplets:
  [ (nb("interruption") + nb("en_cours") | if . > 0 then "- \(.) tentative(s) interrompue(s) : compteurs partiels ou absents." else empty end),
    ([.[] | select(.compteurs.entree == null or .compteurs.cache == null or .compteurs.sortie == null)] | length
     | if . > 0 then "- \(.) tentative(s) sans compteur complet (inconnu, jamais compté 0)." else empty end),
    ([.[] | select((.compteurs.tours_echoues // 0) > 0)] | length
     | if . > 0 then "- \(.) tentative(s) avec un tour en échec, dont Codex ne rapporte pas la consommation." else empty end),
    ([.[] | select(.format == "anterieur")] | length
     | if . > 0 then "- \(.) objet(s) d’ancien format : seule leur dernière tentative a été gardée, d’autres ont pu être écrasées." else empty end) ];
if length == 0 then "Aucune tentative ce jour." else
  "Codex \(vals(.codex)) · modèle \(vals(.modele)), effort \(vals(.effort)) · consigne \(vals(.consigne_sha256 | if . == null then null else .[0:12] end))",
  "",
  "## Consommation du jour",
  "",
  "| Tentatives | Relues | Échecs | Quota | Interruptions | Entrées totales | Entrées en cache | Entrées hors cache | Sorties | Raisonnement (à part) |",
  "|---|---|---|---|---|---|---|---|---|---|",
  "| \(length) | \(nb("relue")) | \(nb("echec")) | \(nb("quota")) | \(nb("interruption") + nb("en_cours")) | \(tot(.compteurs.entree)) | \(tot(.compteurs.cache)) | \(tot(hc)) | \(tot(.compteurs.sortie)) | \(tot(.compteurs.raisonnement)) |",
  "",
  "Hors cache = entrées totales moins entrées en cache, tentative par tentative. Le raisonnement est donné à part, jamais ajouté aux sorties. Chaque tentative compte une fois, avec ou sans constat, échec compris ; un compteur absent reste inconnu.",
  "",
  (incomplets | if length > 0 then ("Période incomplète :", .[], "") else empty end),
  "## Par objet",
  "",
  "| Objet | Base | Tentatives | Dernière issue | Constats | critical | high | medium | low | info | Durée | Entrées | Cache | Hors cache | Sorties | Raisonnement |",
  "|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|",
  (group_by(.objet)[] | .[0].objet as $o | .[-1] as $der
    | "| \($o) | `\(($der.base // "?")[0:12])` | \(length) | \($der.issue) | \(if $sev[$o] then ($sev[$o] | length | tostring) else "—" end) | \(sv($o; "critical")) | \(sv($o; "high")) | \(sv($o; "medium")) | \(sv($o; "low")) | \(sv($o; "info")) | \(tot(.duree_s)) s | \(tot(.compteurs.entree)) | \(tot(.compteurs.cache)) | \(tot(hc)) | \(tot(.compteurs.sortie)) | \(tot(.compteurs.raisonnement)) |"),
  "",
  "## Par tentative",
  "",
  "| Objet | N° | Issue | Début (UTC) | Fin (UTC) | Durée | Contrôleur | Entrées | Cache | Hors cache | Sorties | Raisonnement |",
  "|---|---|---|---|---|---|---|---|---|---|---|---|",
  (.[] | "| \(.objet) | \(.tentative) | \(.issue) | \(.debut // "?") | \(.fin // "?") | \(.duree_s | n) s | \(ctrl) | \(.compteurs.entree | n) | \(.compteurs.cache | n) | \(hc | n) | \(.compteurs.sortie | n) | \(.compteurs.raisonnement | n) |")
end
JQ
) <<< "$tent"
    echo
    for o in "$jour"/*/; do
      [[ -s "$o/last.json" ]] || continue
      echo "## $(basename "$o")"
      echo
      if [[ "$(jq -r '.alerte // ""' "$o/meta.json" 2> /dev/null)" != "" ]]; then
        echo "Constats retenus hors du résumé : un secret ou une donnée personnelle y figure peut-être."
        echo "Lire \`$o/last.json\` et trier avant tout partage."
        echo
        continue
      fi
      jq -r '.findings | sort_by({"critical":0,"high":1,"medium":2,"low":3,"info":4}[.severity])
        | if length == 0 then "Aucun constat." else
          (["| Gravité | Catégorie | Fichier:ligne | Constat |", "|---|---|---|---|"]
           + map("| \(.severity) | \(.category) | `\(.file):\(.line)` | \(.title | gsub("\\|"; "/")) |"))
          | join("\n") end' "$o/last.json"
      echo
    done
  } > "$out"
}

lire_curseur() { [[ -f "$CURSEUR" ]] || die "curseur absent ($CURSEUR) : lancer « init --depuis <ISO> »" 6; }
# Seule une PR relue avance .depuis : quotidien les relit dans l'ordre de fusion, aucune PR plus
# ancienne n'est donc en attente. Une PR ignorée peut être plus récente qu'une PR en attente :
# elle entre dans .faites sans déplacer .depuis, que filtre la recherche « merged:>= ».
marquer() { # pr fusion statut [motif]
  local tmp; tmp="$(mktemp "$ETAT/.curseur.XXXXXX")"
  jq --argjson pr "$1" --arg f "$2" --arg s "$3" --arg m "${4:-}" --arg t "$(horodate)" \
    '.faites += [{pr:$pr, fusion:$f, statut:$s, motif:$m, le:$t}]
     | if $s == "relue" then .depuis = ([.depuis, $f]|max) else . end' \
    "$CURSEUR" > "$tmp" && mv -f "$tmp" "$CURSEUR"
}

case "$CMD" in
  init)
    [[ "$DEPUIS" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$ ]] \
      || die "--depuis attendu au format 2026-11-19T00:00:00Z" 2
    [[ ! -f "$CURSEUR" ]] || die "curseur déjà présent ($CURSEUR) : rien changé"
    jq -n --arg d "$DEPUIS" '{depuis:$d, faites:[]}' > "$CURSEUR"
    echo "curseur créé : PR fusionnées à partir du $DEPUIS"
    ;;

  ignorer)
    [[ "$PR" =~ ^[0-9]+$ && -n "$MOTIF" ]] || die "ignorer exige --pr N et --motif TEXTE" 2
    lire_curseur; verrou
    f="$(gh_depot pr view "$PR" --json mergedAt --jq '.mergedAt')" || die "PR #$PR illisible"
    [[ -n "$f" && "$f" != "null" ]] || die "PR #$PR non fusionnée"
    marquer "$PR" "$f" ignoree "$MOTIF"
    echo "PR #$PR marquée non relue : $MOTIF"
    ;;

  commande)
    WT="<WORKTREE>"; GIT_COMMUN="<DEPOT>/.git"
    commande_codex "<SORTIE>/last.json"
    printf '%q ' "${CODEX_CMD[@]}" "<CONSIGNE + OBJET>"; echo " < <DIFF ou /dev/null>"
    ;;

  quotidien)
    lire_curseur; verrou; verifier_codex; clore_interrompues
    t0=$(date +%s); jour="$ETAT/bruts/$(date -u +%Y-%m-%d)"; mkdir -p "$jour"
    depuis="$(jq -r '.depuis' "$CURSEUR")"
    liste="$jour/prs.json"
    gh_depot pr list --state merged --base "$BRANCHE" --search "merged:>=$depuis" --limit 500 \
      --json number,title,mergedAt,mergeCommit > "$liste.brut" || die "liste des PR fusionnées illisible"
    [[ "$(jq length "$liste.brut")" -lt 500 ]] || die "liste tronquée à 500 PR : relancer avec un curseur plus récent"
    jq --slurpfile c "$CURSEUR" '[$c[0].faites[].pr] as $f
      | map(select((.number as $n | $f | index($n)) | not)) | sort_by(.mergedAt, .number)' \
      "$liste.brut" > "$liste"
    total="$(jq length "$liste")"
    if [[ "$total" -eq 0 ]]; then
      rapport ok $(( $(date +%s) - t0 )) "aucune PR fusionnée depuis $depuis" '{"relues":0,"restantes":0}'
      echo "aucune PR fusionnée depuis $depuis"; exit 0
    fi
    preparer_worktree
    relues=0; constats=0; arret=""
    while read -r ligne; do
      [[ "$relues" -lt "$MAX_PR" ]] || { arret="plafond de $MAX_PR PR atteint"; break; }
      n="$(jq -r '.number' <<< "$ligne")"; f="$(jq -r '.mergedAt' <<< "$ligne")"
      sha="$(jq -r '.mergeCommit.oid // empty' <<< "$ligne")"; titre="$(jq -r '.title' <<< "$ligne")"
      d="$jour/pr$n"
      git -C "$WT" merge-base --is-ancestor "$sha" HEAD 2> /dev/null \
        || { arret="commit de fusion de #$n absent de origin/$BRANCHE"; break; }
      # Diff contre le premier parent : sur une fusion à deux parents, git show rend un diff
      # combiné, vide pour une fusion propre ; le premier parent est l'état de main avant la PR.
      parent="$(git -C "$WT" rev-parse -q --verify "$sha^1")" \
        || { arret="commit de fusion de #$n sans premier parent"; break; }
      mkdir -p "$d"
      git -C "$WT" diff --stat --patch "$parent" "$sha" -- . "${EXCLUS[@]}" > "$d/diff.tmp"
      if [[ ! -s "$d/diff.tmp" ]]; then
        arret="diff vide pour #$n contre le premier parent (fichiers générés retirés) ; PR laissée en attente, la retirer par « ignorer --pr $n --motif … » si voulu"
        break
      fi
      note="Diff du commit de fusion contre son premier parent joint en entrée standard (fichiers générés retirés : package-lock.json, audit/registry, audit/dependencies, REPO_MAP.md, audit/cleanup/pr-8-controlled-cleanup-candidates.json, audit/cleanup/pr-8-deletion-proof.md, audit/module-boundaries.json)."
      taille="$(stat -c %s "$d/diff.tmp")"
      if [[ "$taille" -gt "$DIFF_MAX" ]]; then
        if ! plan_lecture "$parent" "$sha" "$taille" "$d" > "$d/plan.txt"; then
          rm -f "$d/plan.txt" "$d/plan.tmp" "$d/plan-concat.tmp" "$d/plan-filtre.tmp" "$d/diff.tmp"
          arret="plan de lecture de #$n incohérent (lectures par chemin différentes du diff filtré) ; PR laissée en attente"
          break
        fi
        mv -f "$d/plan.txt" "$d/diff.tmp"
        longue=""
        [[ -z "$LIGNE_LONGUE" ]] || longue=" (une ligne plus longue que ce seuil n'est jamais coupée : elle forme seule un morceau, signalé dans le plan)"
        note="Diff long ($taille octets une fois les fichiers générés retirés, au-delà de $DIFF_MAX) : l'entrée standard porte un plan de lecture, la liste complète des chemins pertinents (mêmes fichiers générés retirés) avec, pour chacun, son statut et la commande qui lit ses hunks contre le premier parent, en morceaux d'au plus $DIFF_MAX octets pour un très gros fichier$longue. Lis tous les chemins du plan ; ouvre un fichier complet ou ses dépendances quand ta conclusion en dépend."
      fi
      { git -C "$WT" log -1 --format='commit %H%n%s%n' "$sha"; cat "$d/diff.tmp"; } > "$d/entree.diff"
      rm -f "$d/diff.tmp"
      objet="PR #$n fusionnée sur $BRANCHE le $f : « $titre ». Commit de fusion $sha. $note"
      FUSION="$sha"; PARENT="$parent"
      rc=0; passage "$d" "$objet" "$d/entree.diff" || rc=$?
      if [[ "$rc" -eq 5 ]]; then arret="quota Codex épuisé à la PR #$n"; break; fi
      if [[ "$rc" -eq 3 ]]; then
        arret="constats de la PR #$n non publiés pour le tri (copie de premier niveau impossible dans $d, disque plein ou droits ?) ; constats gardés dans $TENTATIVE, PR laissée en attente"
        break
      fi
      if [[ "$rc" -ne 0 ]]; then arret="échec du passage de la PR #$n (voir $TENTATIVE/stderr.txt)"; break; fi
      # Compte lu dans la copie publiée, avant de marquer : la PR n'est relue que si le tri la voit.
      nb="$(jq -e '.findings | length' "$d/last.json" 2> /dev/null)" && [[ "$nb" =~ ^[0-9]+$ ]] \
        || { arret="constats publiés de la PR #$n illisibles ($d/last.json) ; PR laissée en attente"; break; }
      marquer "$n" "$f" relue
      relues=$((relues + 1)); constats=$((constats + nb))
    done < <(jq -c '.[]' "$liste")
    resumer "$jour" "$ETAT/resume-$(basename "$jour").md"
    restantes=$((total - relues))
    metr="$(jq -nc --argjson r "$relues" --argjson s "$restantes" --argjson c "$constats" \
      '{relues:$r, restantes:$s, constats:$c}')"
    duree=$(( $(date +%s) - t0 ))
    case "$arret" in
      "") rapport ok "$duree" "$relues PR relues, $constats constats ; résumé $ETAT/resume-$(basename "$jour").md" "$metr"
          echo "$relues PR relues, $constats constats" ;;
      "plafond"*) rapport warn "$duree" "$relues PR relues, $restantes reportées ($arret)" "$metr"
          echo "$relues PR relues, $restantes reportées : $arret"; exit 0 ;;
      "quota"*) rapport warn "$duree" "$arret ; $relues relues, $restantes reprises au prochain passage" "$metr"
          die "$arret ; $relues relues, $restantes reprises au prochain passage" 5 ;;
      *) rapport error "$duree" "$arret ; $relues relues, $restantes en attente" "$metr"
          die "$arret ; $relues relues, $restantes en attente" 1 ;;
    esac
    ;;

  lot)
    [[ "$NOM" =~ ^[A-Za-z0-9._-]+$ && -f "$LISTE" ]] || die "lot exige --nom [A-Za-z0-9._-]+ et --liste FICHIER" 2
    verrou; verifier_codex; clore_interrompues
    preparer_worktree
    jour="$ETAT/bruts/$(date -u +%Y-%m-%d)"; d="$jour/lot-$NOM"
    manquants="$(while read -r p; do [[ -z "$p" || -e "$WT/$p" ]] || echo "$p"; done < "$LISTE")"
    [[ -z "$manquants" ]] || die "fichiers du lot absents de origin/$BRANCHE : $(echo "$manquants" | head -n3 | tr '\n' ' ')"
    objet="Audit d'un lot de fichiers${DEPT:+ du département $DEPT}, lot « $NOM », sur main $BASE. Aucun diff : relis ces fichiers en entier, puis leur contexte dans le dépôt.
$(grep -v '^$' "$LISTE")"
    FUSION=""; PARENT=""
    rc=0; passage "$d" "$objet" || rc=$?
    # Résumé écrit aussi après un échec : la tentative et sa consommation y comptent.
    resumer "$jour" "$ETAT/resume-$(basename "$jour").md"
    [[ "$rc" -ne 5 ]] || die "quota Codex épuisé pendant le lot $NOM" 5
    [[ "$rc" -ne 3 ]] || die "constats du lot $NOM non publiés pour le tri (copie de premier niveau impossible dans $d) ; constats gardés dans $TENTATIVE"
    [[ "$rc" -eq 0 ]] || die "échec du lot $NOM (voir $TENTATIVE/stderr.txt)"
    echo "lot $NOM : $(jq '.findings|length' "$d/last.json") constats ($d/last.json)"
    ;;

  resumer)
    [[ -z "$JOUR" || "$JOUR" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || die "--jour attendu au format 2026-12-09" 2
    JOUR="${JOUR:-$(date -u +%Y-%m-%d)}"
    [[ -d "$ETAT/bruts/$JOUR" ]] || die "aucun constat brut pour le $JOUR ($ETAT/bruts/$JOUR)"
    verrou; clore_interrompues
    resumer "$ETAT/bruts/$JOUR" "$ETAT/resume-$JOUR.md"
    echo "résumé régénéré : $ETAT/resume-$JOUR.md"
    ;;

  *) usage ;;
esac
