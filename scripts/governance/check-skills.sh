#!/usr/bin/env bash
# Contrôles des skills en un seul appel, avec un résumé court et les codes de retour.
#
# Enchaîne, depuis la racine du dépôt, sans rien écrire dans le dépôt :
#   1. node scripts/governance/validate-skills-frontmatter.js --json
#   2. node scripts/governance/build-skills-registry.js --check   (ne régénère rien)
#   3. tsx --test scripts/governance/__tests__/skills-third-party-lock.test.ts
#   4. node scripts/governance/check-instruction-refs.js   (chemins, commandes et workflows cités
#      par les consignes, renvoi d'AGENTS.md, visibilité des skills ; écarts anciens gelés)
#   5. node --test scripts/governance/__tests__/check-instruction-refs.test.mjs
#   6. les tests de hook nommés en arguments (défaut : stop-log-session-suggest.test.sh,
#      le hook Stop qui suggérait autrefois le skill session-log, retiré le 2026-12-11)
# 1 à 3 sont les étapes de .github/workflows/skills-canon-gate.yml qui touchent les skills ; 4 et 5
# ne tournent qu'ici. Le registre se régénère à part :
#   node scripts/governance/build-skills-registry.js
#
# Une ligne par contrôle, puis RÉSUMÉ. Un contrôle en échec affiche les 15 dernières
# lignes de sa sortie. Les sorties vont dans un dossier mktemp sous ${TMPDIR:-/tmp},
# supprimé à la fin.
#
# Usage : bash scripts/governance/check-skills.sh [nom-du-test-de-hook.test.sh ...]
# Sortie : 0 si tous les contrôles rendent 0, 1 sinon, 2 si le script ne peut pas démarrer.
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)" || { echo "ARRÊT — racine du dépôt introuvable"; exit 2; }
cd "$ROOT" || exit 2
OUT="$(mktemp -d "${TMPDIR:-/tmp}/check-skills.XXXXXX")" || { echo "ARRÊT — mktemp -d impossible"; exit 2; }
[ -n "$OUT" ] && [ -d "$OUT" ] || { echo "ARRÊT — dossier de sortie invalide"; exit 2; }
trap 'rm -rf "$OUT"' EXIT

TSX="$ROOT/node_modules/.bin/tsx"
[ -x "$TSX" ] || TSX="npx --no-install tsx"
HOOK_TESTS=("$@")
[ ${#HOOK_TESTS[@]} -eq 0 ] && HOOK_TESTS=(stop-log-session-suggest.test.sh)

TOTAL=0; OK=0; FAILED=()
report() { # $1 libellé, $2 code de retour, $3 détail, $4 fichier de sortie
  TOTAL=$((TOTAL + 1))
  if [ "$2" -eq 0 ]; then OK=$((OK + 1)); printf '[ok    rc=%s] %s : %s\n' "$2" "$1" "$3"
  else FAILED+=("$1"); printf '[ÉCHEC rc=%s] %s : %s\n' "$2" "$1" "$3"; tail -n 15 "$4" | sed 's/^/    | /'; fi
}

echo "check-skills — $(date -u +%FT%TZ) — HEAD $(git rev-parse --short HEAD 2>/dev/null || echo '?')"

# 1. Validateur du frontmatter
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

# 3. Verrou des skills tiers
$TSX --test scripts/governance/__tests__/skills-third-party-lock.test.ts > "$OUT/lock.txt" 2>&1; rc=$?
pass=$(grep -E '^(# |ℹ )pass ' "$OUT/lock.txt" | awk '{print $3}'); fail=$(grep -E '^(# |ℹ )fail ' "$OUT/lock.txt" | awk '{print $3}')
report "verrou des skills tiers (tsx --test)" "$rc" "${pass:-?} réussis, ${fail:-?} en échec" "$OUT/lock.txt"

# 4. Consignes : ce qu'elles citent existe
node scripts/governance/check-instruction-refs.js > "$OUT/refs.txt" 2>&1; rc=$?
report "consignes : citations et visibilité" "$rc" "$(tail -n 1 "$OUT/refs.txt")" "$OUT/refs.txt"

# 5. Tests de cette garde, sur dépôts jetables
node --test scripts/governance/__tests__/check-instruction-refs.test.mjs > "$OUT/refs-test.txt" 2>&1; rc=$?
pass=$(grep -E '^(# |ℹ )pass ' "$OUT/refs-test.txt" | awk '{print $3}'); fail=$(grep -E '^(# |ℹ )fail ' "$OUT/refs-test.txt" | awk '{print $3}')
report "tests de la garde des consignes" "$rc" "${pass:-?} réussis, ${fail:-?} en échec" "$OUT/refs-test.txt"

# 6. Tests de hook
for t in "${HOOK_TESTS[@]}"; do
  f="scripts/claude-hooks/$t"
  if [ ! -f "$f" ]; then echo "$f introuvable" > "$OUT/hook.txt"; report "test de hook $t" 2 "introuvable" "$OUT/hook.txt"; continue; fi
  bash "$f" > "$OUT/hook.txt" 2>&1; rc=$?
  n_ok=$(grep -cE '^[[:space:]]+ok[[:space:]]' "$OUT/hook.txt"); n_ko=$(grep -cE 'ÉCHEC' "$OUT/hook.txt"); n_skip=$(grep -cE 'NON EXÉCUTÉ' "$OUT/hook.txt")
  report "test de hook $t" "$rc" "$n_ok ok, $n_ko en échec, $n_skip non exécutés" "$OUT/hook.txt"
done

if [ ${#FAILED[@]} -eq 0 ]; then echo "RÉSUMÉ : $OK/$TOTAL contrôles ok (exit 0)"; exit 0; fi
echo "RÉSUMÉ : $OK/$TOTAL contrôles ok ; en échec : $(IFS=';'; echo "${FAILED[*]}") (exit 1)"
exit 1
