#!/usr/bin/env bash
# Contrôles des skills en un seul appel, avec un résumé court et les codes de retour.
#
# Enchaîne, depuis la racine du dépôt, sans rien écrire dans le dépôt :
#   1. node scripts/governance/validate-skills-frontmatter.js --json
#   2. node scripts/governance/build-skills-registry.js --check   (ne régénère rien)
#   3. node --import tsx --test scripts/governance/__tests__/skills-third-party-lock.test.ts
#   4. node scripts/governance/check-instruction-refs.js   (chemins, commandes et workflows cités
#      par les consignes, renvoi d'AGENTS.md, visibilité des skills ; écarts anciens gelés)
#   5. node --test scripts/governance/__tests__/check-instruction-refs.test.mjs
#   6. les tests de hook nommés en arguments (défaut : stop-log-session-suggest.test.sh,
#      le hook Stop qui suggérait autrefois le skill session-log, retiré le 2026-12-11)
# 1 à 3 sont les étapes de .github/workflows/skills-canon-gate.yml qui touchent les skills ; 4 et 5
# tournent aussi dans governance-check de ci.yml. Le registre se régénère à part :
#   node scripts/governance/build-skills-registry.js
#
# En échec, montrer les diagnostics, le nombre de lignes omises et la fin.
# CHECK_SKILLS_KEEP_FAILURES=1 conserve le dossier privé existant en cas d'échec
# pour approfondir sans relance. Le supprimer après lecture. Sinon, nettoyage à la sortie.
#
# Usage : bash scripts/governance/check-skills.sh [nom-du-test-de-hook.test.sh ...]
# --staged : avis pré-commit ciblé sur les chemins de l’index, lecture du worktree.
# Sortie : 0 si tous les contrôles rendent 0, 1 sinon, 2 si le script ne peut pas démarrer.
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)" || { echo "ARRÊT — racine du dépôt introuvable"; exit 2; }
cd "$ROOT" || exit 2
rapide=0
registre=1
if [ "${1:-}" = --staged ]; then
  rapide=1
  # Ne pas laisser Git citer les accents ni interpréter un retour à la ligne comme un autre chemin.
  chemins=$(git diff --cached --name-only --no-renames -z | tr '\n' '?' | tr '\0' '\n') || exit 2
  # Le registre ne couvre que les skills racine. Les workspaces ont leurs propres règles.
  racine='^(\.claude/skills/|skills-lock\.json$|\.spec/00-canon/ai-registry/skill|scripts/governance/(validate-skills|build-skills|check-skills))'
  consignes='^(workspaces/[^/]+/)?((AGENTS(\.override)?|CLAUDE)\.md$|\.claude/(rules/|skills/|settings\.json$)|\.agents/skills)'
  controles='^\.claude/knowledge/workspaces\.md$|^audit/baselines/instruction-refs-baseline\.json$|^scripts/(governance/(check-instruction-refs|__tests__/(check-instruction-refs|skills-third-party-lock))|claude-hooks/|agents/validate-agents-md)'
  # Un script npm ou un job cité peut disparaître sans renommage du fichier.
  cibles='(^|/)package\.json$|^\.github/workflows/[^/]+\.ya?ml$|^\.husky/pre-commit$'
  if ! grep -Eq "$racine" <<<"$chemins"; then
    registre=0
    if ! grep -Eq "$consignes|$controles|$cibles" <<<"$chemins"; then
      # Un renommage peut casser une citation sans toucher à la consigne.
      grep -Eq '^(scripts/|\.github/workflows/)' <<<"$chemins" || exit 0
      git diff --cached --no-renames --quiet --diff-filter=D -- scripts/ .github/workflows/
      case $? in 0) exit 0 ;; 1) ;; *) exit 2 ;; esac
    fi
  fi
  git diff --quiet || echo "Avis : modifications non indexées, lecture du worktree. Vérifier le diff indexé."
fi
OUT="$(mktemp -d "${TMPDIR:-/tmp}/check-skills.XXXXXX")" || { echo "ARRÊT — mktemp -d impossible"; exit 2; }
[ -n "$OUT" ] && [ -d "$OUT" ] || { echo "ARRÊT — dossier de sortie invalide"; exit 2; }
trap 'rm -rf "$OUT"' EXIT

# Même résolution que scripts/git-hooks/run.sh, également pour un appel direct.
modules="$ROOT/node_modules"
if [ ! -d "$modules" ]; then
  commun=$(git rev-parse --path-format=absolute --git-common-dir) || exit 2
  principal=${commun%/.git}
  if [ "$principal" != "$ROOT" ] && [ -d "$principal/node_modules/.bin" ] &&
     cmp -s "$ROOT/package-lock.json" "$principal/package-lock.json"; then
    modules="$principal/node_modules"
    export NODE_PATH="$modules${NODE_PATH:+:$NODE_PATH}"
    echo "check-skills : dépendances du checkout principal, verrou identique."
  fi
fi
HOOK_TESTS=("$@")
[ ${#HOOK_TESTS[@]} -eq 0 ] && HOOK_TESTS=(stop-log-session-suggest.test.sh)

TOTAL=0; OK=0; FAILED=()
# Deux lectures locales du même fichier. Garder les premiers et derniers diagnostics
# en plus de la fin, une seule fois et dans l'ordre, même si les plages se recouvrent.
extrait_echec() {
  awk '
    BEGIN {
      erreur = "error|erreur|fatal|fail|échec|not ok|✖|introuvable|manquant|violation|blocked|refus"
      avis = "warn|avertiss|^[[:space:]]*\\["
    }
    NR == FNR {
      n = FNR
      texte = tolower($0)
      # Un avis de chemin « introuvable » reste un avis, même en nombre.
      if (texte ~ erreur && texte !~ /^[[:space:]]*\[avis[[:space:]]/) {
        if (++hits <= 3) garder[FNR] = 1
        derniers[hits % 3] = FNR
      } else if (texte ~ avis) {
        if (!premier) premier = FNR
        dernier = FNR
      }
      next
    }
    FNR == 1 {
      for (i in derniers) garder[derniers[i]] = 1
      garder[premier] = garder[dernier] = 1
    }
    FNR == 1 || FNR > n - 15 || FNR in garder {
      if (FNR > precedente + 1) printf "    | … %d lignes omises\n", FNR - precedente - 1
      ligne = $0
      if (length(ligne) > 180) {
        debut = match(tolower(ligne), erreur) > 60 ? RSTART - 40 : 1
        ligne = (debut > 1 ? "… " : "") substr($0, debut, 174)
        if (debut + 174 <= length($0)) ligne = ligne " …"
      }
      print "    | " ligne
      precedente = FNR
    }
  ' "$1" "$1"
}

report() { # $1 libellé, $2 code de retour, $3 détail, $4 fichier de sortie
  TOTAL=$((TOTAL + 1))
  if [ "$2" -eq 0 ]; then
    OK=$((OK + 1))
    printf '[ok    rc=%s] %s : %s\n' "$2" "$1" "$3"
  else
    FAILED+=("$1")
    printf '[ÉCHEC rc=%s] %s' "$2" "$1"
    # Les contrôles du registre et des consignes donnent déjà la dernière ligne en détail.
    case "$4" in
      "$OUT/registry.txt"|"$OUT/refs.txt") ;;
      *) printf ' : %s' "$3" ;;
    esac
    printf '\n'
    extrait_echec "$4" || echo "    | Extrait indisponible ($4)" >&2
  fi
}

echo "check-skills — $(date -u +%FT%TZ) — HEAD $(git rev-parse --short HEAD 2>/dev/null || echo '?')"

# 1. Validateur du frontmatter
if [ "$registre" -eq 1 ]; then
node scripts/governance/validate-skills-frontmatter.js --json > "$OUT/validator.json" 2> "$OUT/validator.err"; rc=$?
detail=$(node -e '
  const r = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
  const bad = (r.results || []).filter(x => x.verdict !== "ok").map(x => x.skill + "=" + x.verdict);
  console.log("ok=" + r.ok + ", " + r.totalSkills + " skills, " + r.failureCount + " en échec" + (bad.length ? " (" + bad.join(", ") + ")" : ""));
' "$OUT/validator.json" 2>/dev/null) || detail="rapport JSON illisible"
cat "$OUT/validator.json" "$OUT/validator.err" > "$OUT/validator.all" 2>/dev/null
report "validateur du frontmatter" "$rc" "$detail" "$OUT/validator.all"

# 2. Registre des skills à jour (lecture seule)
node scripts/governance/build-skills-registry.js --check > "$OUT/registry.txt" 2>&1; rc=$?
report "registre des skills --check" "$rc" "$(grep -v '^[[:space:]]*$' "$OUT/registry.txt" | tail -n 1)" "$OUT/registry.txt"
fi

# 3. Verrou des skills tiers
if [ "$rapide" -eq 0 ]; then
# Node charge tsx sans le socket du CLI, dont le chemin peut dépasser la limite Unix.
# Résoudre le module dans le checkout sélectionné, exécuter le test du worktree.
(cd "$modules/.." && node --import tsx --test "$ROOT/scripts/governance/__tests__/skills-third-party-lock.test.ts") > "$OUT/lock.txt" 2>&1; rc=$?
pass=$(grep -E '^(# |ℹ )pass ' "$OUT/lock.txt" | awk '{print $3}'); fail=$(grep -E '^(# |ℹ )fail ' "$OUT/lock.txt" | awk '{print $3}')
report "verrou des skills tiers (node --import tsx --test)" "$rc" "${pass:-?} réussis, ${fail:-?} en échec" "$OUT/lock.txt"
fi

# 4. Consignes : ce qu'elles citent existe
node scripts/governance/check-instruction-refs.js > "$OUT/refs.txt" 2>&1; rc=$?
report "consignes : citations et visibilité" "$rc" "$(tail -n 1 "$OUT/refs.txt")" "$OUT/refs.txt"

# 5. Tests de cette garde, sur dépôts jetables
if [ "$rc" -eq 0 ]; then awk '/^\[avis / && ++n <= 10' "$OUT/refs.txt"; fi
if [ "$rapide" -eq 0 ]; then
node --test scripts/governance/__tests__/check-instruction-refs.test.mjs > "$OUT/refs-test.txt" 2>&1; rc=$?
pass=$(grep -E '^(# |ℹ )pass ' "$OUT/refs-test.txt" | awk '{print $3}'); fail=$(grep -E '^(# |ℹ )fail ' "$OUT/refs-test.txt" | awk '{print $3}')
report "tests de la garde des consignes" "$rc" "${pass:-?} réussis, ${fail:-?} en échec" "$OUT/refs-test.txt"

# 6. Tests de hook
for t in "${HOOK_TESTS[@]}"; do
  f="scripts/claude-hooks/$t"
  # Un fichier par contrôle, y compris si le même hook est demandé deux fois.
  sortie_hook="$OUT/hook-$((TOTAL + 1)).txt"
  if [ ! -f "$f" ]; then echo "$f introuvable" > "$sortie_hook"; report "test de hook $t" 2 "introuvable" "$sortie_hook"; continue; fi
  bash "$f" > "$sortie_hook" 2>&1; rc=$?
  n_ok=$(grep -cE '^[[:space:]]+ok[[:space:]]' "$sortie_hook"); n_ko=$(grep -cE '^[[:space:]]+ÉCHEC' "$sortie_hook"); n_skip=$(grep -cE 'NON EXÉCUTÉ' "$sortie_hook")
  report "test de hook $t" "$rc" "$n_ok ok, $n_ko en échec, $n_skip non exécutés" "$sortie_hook"
done
fi

if [ ${#FAILED[@]} -eq 0 ]; then echo "RÉSUMÉ : $OK/$TOTAL contrôles ok (exit 0)"; exit 0; fi
if [ "${CHECK_SKILLS_KEEP_FAILURES:-0}" = 1 ]; then
  trap - EXIT
  printf 'Détails privés à supprimer après lecture : %s\n' "$OUT"
fi
echo "RÉSUMÉ : $OK/$TOTAL contrôles ok ; en échec : $(IFS=';'; echo "${FAILED[*]}") (exit 1)"
exit 1
