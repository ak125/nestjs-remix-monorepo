#!/usr/bin/env bash
#
# Validateur AGENTS.md / CLAUDE.md (anti-pattern + structure).
# Mémoire associée : feedback_no_hardcoded_infra_in_agentsmd.md
#
# Usage :
#   scripts/agents/validate-agents-md.sh --all             # tout valider
#   scripts/agents/validate-agents-md.sh --staged          # diff staged (pre-commit)
#   scripts/agents/validate-agents-md.sh --diff <ref>      # diff vs ref (CI)
#   scripts/agents/validate-agents-md.sh --file <path>     # un fichier (anti-pattern)
#   scripts/agents/validate-agents-md.sh --file <path> --type agents-md  # + structure
#   scripts/agents/validate-agents-md.sh --self-test       # tests négatifs embarqués
#   scripts/agents/validate-agents-md.sh --skill-wiring    # liens et sources des skills
#
# Exit codes :
#   0 — PASS (ou WARN, affichage seulement)
#   1 — BLOCK (au moins une violation BLOCK)
#   2 — usage error

set -uo pipefail

SCRIPT_NAME="validate-agents-md.sh"
MEMORY_HINT="feedback_no_hardcoded_infra_in_agentsmd.md"

# Exclusions de path (submodules, worktrees, build, deps)
EXCLUDE_REGEX='(^|/)(backend/content/automecanik-wiki|\.worktrees|node_modules|dist|\.git|\.husky/_)(/|$)'

# Anti-pattern regexes (sur lignes ajoutées en mode diff)
# Toute adresse IPv4 brute : une machine se nomme par son rôle (« hôte DEV », « hôte PROD »),
# le dépôt est public (ADR-075 D4). La règle ne liste aucune adresse : en écrire une ici la
# publierait. Non signalés : quatre segments collés à une lettre ou à un chiffre (v1.2.3.4) ou
# pris dans une suite de cinq segments ou plus. Signalées aussi, sans être des machines : les
# adresses de boucle locale, non routables ou de plages privées, même sans port, et une version
# à quatre segments sans préfixe. Les écrire autrement (« boucle locale », v<numéro>).
RE_IPV4='(^|[^[:alnum:].]|[^0-9]\.)([0-9]{1,3}\.){3}[0-9]{1,3}($|[^[:alnum:].]|\.($|[^0-9]))'
RE_URL_INFRA='https?://[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+(:[0-9]+)?|localhost:[0-9]+|127\.0\.0\.1:[0-9]+'
RE_SECRET='(token|api[_-]?key|secret)[[:space:]]*[:=][[:space:]]*[A-Za-z0-9_.-]+'
RE_UUID='[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}'
RE_ADR_TODO='ADR-[0-9]+.*\(à créer'
RE_STATE_FIGE='\b(ABSENTE|PRÉSENTE|PRESENTE|DOWN)\b'

# WARN regexes
RE_URL_OTHER='https?://'
RE_STATE_FLOU='\b(UP|OFF|ON)\b'
# WARN — dérive doctrine contenu : RAG présenté comme source de CONTENU (canon : contenu = WIKI,
# RAG = chatbot only, ADR-031/046 ; pendant prose de la garde code-only seo-no-rag-as-content-source).
# Patterns volontairement précis pour NE PAS flagger la prose corrective ("/content-gen abandonné",
# "RAG = chatbot only") : on exige un verbe de production suivi de "depuis le RAG", ou l'invocation
# `--print … /content-gen` (proposer d'exécuter le générateur RAG-source legacy).
RE_RAG_AS_CONTENT='(g[ée]n[èe]r|produi|fonctionne|pipeline|source).*depuis le RAG'
# NB : démarre par une classe [-] (et non `--`) sinon grep interprète le motif comme une option.
RE_CONTENT_GEN_INVOKE='[-]-print.*/content-gen'

BLOCKS=0
WARNS=0
FILES_SCANNED=0

# ─── Helpers ──────────────────────────────────────────────────────────────────

is_excluded() {
  echo "$1" | grep -qE "$EXCLUDE_REGEX"
}

is_agents_md() {
  echo "$1" | grep -qE '(^|/)agents/[^/]+/AGENTS\.md$'
}

is_claude_md() {
  echo "$1" | grep -qE '(^|/)CLAUDE\.md$'
}

emit_block() {
  printf '[%s] %s:%s: BLOCK — %s\n' "$1" "$2" "$3" "$4"
  BLOCKS=$((BLOCKS + 1))
}

emit_warn() {
  printf '[%s] %s:%s: WARN — %s\n' "$1" "$2" "$3" "$4"
  WARNS=$((WARNS + 1))
}

# ─── Check structure (AGENTS.md uniquement, fichier complet) ──────────────────

check_structure() {
  local f="$1"

  # BLOCK — checks essentiels (anti-stub, AEC, rôle minimum)
  if ! grep -q "CONTRAT DE SORTIE" "$f"; then
    emit_block "STRUCTURE" "$f" 1 "en-tête AEC (CONTRAT DE SORTIE) manquant"
  fi
  if ! grep -Eq "^## Rôle\b|^## Ton rôle\b|^## Role\b" "$f"; then
    emit_block "STRUCTURE" "$f" 1 'section rôle absente (## Rôle / ## Ton rôle / ## Role)'
  fi
  local lines
  lines=$(wc -l < "$f" | tr -d ' ')
  if [ "$lines" -lt 60 ]; then
    emit_block "STRUCTURE" "$f" 1 "longueur < 60 lignes (anti-stub) — actuellement $lines"
  fi

  # WARN — sections canoniques recommandées (review manuelle, pas blocant)
  if ! grep -Eq "^## Hiérarchie\b|^## Reporte à\b|^## Hierarchy\b" "$f"; then
    emit_warn "STRUCTURE" "$f" 1 'section "## Hiérarchie" recommandée (ou "## Reporte à")'
  fi
  if ! grep -Eq "^## Infrastructure\b|^## Services disponibles\b|^## MCP" "$f"; then
    emit_warn "STRUCTURE" "$f" 1 'section "## Infrastructure" recommandée (ou "## Services disponibles")'
  fi
  if ! grep -Eq "^## Format" "$f"; then
    emit_warn "STRUCTURE" "$f" 1 'section "## Format ..." recommandée (rapport / sortie)'
  fi
  if ! grep -Eq "^## Règles\b|^## Règles de comportement\b|^## Rules\b" "$f"; then
    emit_warn "STRUCTURE" "$f" 1 'section "## Règles" recommandée'
  fi
}

# ─── Check anti-pattern (sur contenu — lignes ajoutées ou fichier complet) ────

check_antipattern_lines() {
  local f="$1"
  local label="$2"
  local content="$3"

  # BLOCK — filtre case-insensitive, vérifications par-ligne aussi case-insensitive
  while IFS= read -r line; do
    [ -z "$line" ] && continue
    local lineno
    lineno=$(printf '%s\n' "$line" | sed 's/:.*//')
    local body
    body=$(printf '%s\n' "$line" | sed 's/^[0-9]*://')
    if echo "$body" | grep -Eq "$RE_IPV4"; then
      emit_block "$label" "$f" "$lineno" "adresse IPv4 brute (nommer la machine par son rôle)"
    fi
    if echo "$body" | grep -Eiq "$RE_URL_INFRA"; then
      emit_block "$label" "$f" "$lineno" "URL infra sensible (IP+port / localhost / 127.0.0.1)"
    fi
    if echo "$body" | grep -Eiq "$RE_SECRET"; then
      emit_block "$label" "$f" "$lineno" "token/clé/secret inline"
    fi
    if echo "$body" | grep -Eiq "$RE_UUID"; then
      emit_block "$label" "$f" "$lineno" "UUID complet"
    fi
    if echo "$body" | grep -Eq "$RE_ADR_TODO"; then
      emit_block "$label" "$f" "$lineno" "ADR référencée comme « à créer »"
    fi
    if echo "$body" | grep -Eq "$RE_STATE_FIGE"; then
      emit_block "$label" "$f" "$lineno" "assertion d'état infra figée"
    fi
  done < <(printf '%s\n' "$content" | grep -niE "$RE_IPV4|$RE_URL_INFRA|$RE_SECRET|$RE_UUID|$RE_ADR_TODO|$RE_STATE_FIGE" 2>/dev/null || true)

  # WARN — URL hors infra (non bloquante : github.com/ADR vault légitime)
  while IFS= read -r line; do
    [ -z "$line" ] && continue
    local lineno
    lineno=$(printf '%s\n' "$line" | sed 's/:.*//')
    local body
    body=$(printf '%s\n' "$line" | sed 's/^[0-9]*://')
    # On WARN seulement si ce n'est pas déjà BLOCK (URL infra)
    if echo "$body" | grep -Eq "$RE_URL_OTHER" \
      && ! echo "$body" | grep -Eq "$RE_URL_INFRA"; then
      emit_warn "$label" "$f" "$lineno" "URL HTTP(S) hors infra — review manuelle"
    fi
    if echo "$body" | grep -Eq "$RE_STATE_FLOU"; then
      emit_warn "$label" "$f" "$lineno" "mot d'état flou (UP/OFF/ON)"
    fi
  done < <(printf '%s\n' "$content" | grep -nE "$RE_URL_OTHER|$RE_STATE_FLOU" 2>/dev/null || true)

  # WARN — dérive doctrine contenu (RAG-comme-source / invocation du générateur RAG-source legacy)
  while IFS= read -r line; do
    [ -z "$line" ] && continue
    local lineno
    lineno=$(printf '%s\n' "$line" | sed 's/:.*//')
    local body
    body=$(printf '%s\n' "$line" | sed 's/^[0-9]*://')
    if echo "$body" | grep -Eiq "$RE_RAG_AS_CONTENT"; then
      emit_warn "$label" "$f" "$lineno" "RAG comme source de contenu — canon : contenu = WIKI (RAW→WIKI→projection), RAG = chatbot only (ADR-031/046)"
    fi
    if echo "$body" | grep -Eq "$RE_CONTENT_GEN_INVOKE"; then
      emit_warn "$label" "$f" "$lineno" "invocation du générateur RAG-source /content-gen (legacy) — préférer le pipeline WIKI / seo-content-loop"
    fi
  done < <(printf '%s\n' "$content" | grep -niE "$RE_RAG_AS_CONTENT|$RE_CONTENT_GEN_INVOKE" 2>/dev/null || true)
}

# ─── Modes d'invocation ───────────────────────────────────────────────────────

check_skill_wiring() {
  local root="$1"
  local workspace link resolved mapping relative

  # Les sources restent dans leur workspace ; aucun corps de skill n'est exécuté.
  for workspace in "$root" "$root"/workspaces/*; do
    link="$workspace/.agents/skills"
    if [ ! -d "$workspace/.claude/skills" ] && [ ! -e "$link" ] && [ ! -L "$link" ]; then
      continue
    fi
    resolved=$(realpath -e -- "$link" 2>/dev/null || true)
    if [ ! -L "$link" ] || [ "$(readlink -- "$link" 2>/dev/null)" != '../.claude/skills' ] \
      || [ "$resolved" != "$workspace/.claude/skills" ]; then
      emit_block "SKILL_WIRING" "$link" 1 \
        'lien relatif ../.claude/skills requis, résolu vers les sources du même workspace'
    fi
  done

  mapping="$root/.claude/knowledge/workspaces.md"
  if [ ! -f "$mapping" ]; then
    emit_block "SKILL_WIRING" "$mapping" 1 'consignes communes de sélection introuvables'
    return
  fi
  FILES_SCANNED=$((FILES_SCANNED + 1))
  # Lire les chemins réellement documentés, sans maintenir un second registre.
  while IFS= read -r relative; do
    [ -n "$relative" ] || continue
    if [ ! -f "$root/$relative" ]; then
      emit_block "SKILL_WIRING" "$relative" 1 'source de skill référencée introuvable'
    fi
  done < <(grep -oE '`(\.claude|workspaces)/[^`[:space:]]+/SKILL\.md`' "$mapping" \
    | tr -d '`' | sort -u)
}

run_all() {
  check_skill_wiring "$(git rev-parse --show-toplevel)"
  while IFS= read -r f; do
    is_excluded "$f" && continue
    FILES_SCANNED=$((FILES_SCANNED + 1))
    if is_agents_md "$f"; then
      check_structure "$f"
    fi
    # En mode --all, on NE check PAS l'anti-pattern (diff-only par construction)
  done < <(find . -type f \( -name 'AGENTS.md' -o -name 'CLAUDE.md' \) 2>/dev/null | sort)
}

run_diff() {
  local ref="$1"
  local files
  files=$(git diff --name-only "$ref"...HEAD -- 'AGENTS.md' 'CLAUDE.md' '**/AGENTS.md' '**/CLAUDE.md' 2>/dev/null)
  while IFS= read -r f; do
    [ -z "$f" ] && continue
    is_excluded "$f" && continue
    [ ! -f "$f" ] && continue
    FILES_SCANNED=$((FILES_SCANNED + 1))
    if is_agents_md "$f"; then
      check_structure "$f"
    fi
    local added
    added=$(git diff "$ref"...HEAD -- "$f" | grep -E '^\+[^+]' | sed 's/^.//')
    [ -n "$added" ] && check_antipattern_lines "$f" "ADDED" "$added"
  done <<< "$files"
}

run_staged() {
  local files
  files=$(git diff --cached --name-only -- 'AGENTS.md' 'CLAUDE.md' '**/AGENTS.md' '**/CLAUDE.md' 2>/dev/null)
  while IFS= read -r f; do
    [ -z "$f" ] && continue
    is_excluded "$f" && continue
    [ ! -f "$f" ] && continue
    FILES_SCANNED=$((FILES_SCANNED + 1))
    if is_agents_md "$f"; then
      check_structure "$f"
    fi
    local added
    added=$(git diff --cached -- "$f" | grep -E '^\+[^+]' | sed 's/^.//')
    [ -n "$added" ] && check_antipattern_lines "$f" "STAGED" "$added"
  done <<< "$files"
}

run_file() {
  local f="$1"
  local force_type="${2:-}"
  [ ! -f "$f" ] && { echo "❌ fichier introuvable : $f" >&2; exit 2; }
  FILES_SCANNED=1
  if [ "$force_type" = "agents-md" ] || is_agents_md "$f"; then
    check_structure "$f"
  fi
  local content
  content=$(cat "$f")
  check_antipattern_lines "$f" "FILE" "$content"
}

# ─── Self-test (tests négatifs embarqués) ─────────────────────────────────────

run_self_test() {
  local tmp
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT

  local failed=0

  test_case() {
    local name="$1"
    local expected_exit="$2"
    local actual_exit="$3"
    if [ "$expected_exit" = "$actual_exit" ]; then
      printf '  ✓ %s\n' "$name"
    else
      printf '  ✗ %s (attendu exit=%s, obtenu exit=%s)\n' "$name" "$expected_exit" "$actual_exit"
      failed=$((failed + 1))
    fi
  }

  # 1. BLOCK IP — adresses de documentation (RFC 5737). Ligne 1 : adresse nue, seule la règle
  #    IPv4 la voit. Ligne 2 : URL d'infra, vue par la règle URL.
  local out1 ec1
  printf 'Voir la machine 203.0.113.7 pour audit\nVoir http://198.51.100.9:3000 pour audit\n' > "$tmp/ip.md"
  out1=$(bash "$0" --file "$tmp/ip.md" 2>&1); ec1=$?
  if [ "$ec1" = "1" ] \
    && printf '%s' "$out1" | grep -q 'ip\.md:1: BLOCK — adresse IPv4 brute' \
    && ! printf '%s' "$out1" | grep -q 'ip\.md:1: BLOCK — URL infra' \
    && printf '%s' "$out1" | grep -q 'ip\.md:2: BLOCK — URL infra'; then
    printf '  ✓ %s\n' "BLOCK IP brute (adresse nue, puis URL d'infra)"
  else
    printf '  ✗ %s (exit=%s)\n' "BLOCK IP brute (adresse nue, puis URL d'infra)" "$ec1"
    failed=$((failed + 1))
  fi

  # 2. BLOCK UUID
  echo 'agent_id: 12345678-aaaa-bbbb-cccc-1234567890ab' > "$tmp/uuid.md"
  bash "$0" --file "$tmp/uuid.md" >/dev/null 2>&1
  test_case "BLOCK UUID complet" 1 $?

  # 3. BLOCK secret (case-insensitive)
  echo 'config: API_KEY=abc123foo' > "$tmp/secret.md"
  bash "$0" --file "$tmp/secret.md" >/dev/null 2>&1
  test_case "BLOCK token/clé inline" 1 $?

  # 4. BLOCK ADR à créer
  echo 'Voir ADR-99 (à créer Phase X)' > "$tmp/adr.md"
  bash "$0" --file "$tmp/adr.md" >/dev/null 2>&1
  test_case "BLOCK ADR à créer" 1 $?

  # 5. BLOCK structure (AGENTS.md sans Hiérarchie)
  cat > "$tmp/stub.md" <<'EOF'
# Stub agent
**CONTRAT DE SORTIE : test.**
## Rôle
foo
EOF
  bash "$0" --file "$tmp/stub.md" --type agents-md >/dev/null 2>&1
  test_case "BLOCK structure AGENTS.md incomplète" 1 $?

  # 6. WARN URL github
  echo 'Voir https://github.com/ak125/governance-vault/issues/42' > "$tmp/url.md"
  bash "$0" --file "$tmp/url.md" >/dev/null 2>&1
  test_case "WARN URL github (non bloquant)" 0 $?

  # 7. PASS — fichier markdown banal sans AGENTS.md schema requis. Une version préfixée et une
  #    suite de cinq segments ne sont pas des adresses.
  echo 'Note interne sans secret ni IP. Version v1.2.3.4, section 1.2.3.4.5.' > "$tmp/clean.md"
  bash "$0" --file "$tmp/clean.md" >/dev/null 2>&1
  test_case "PASS — fichier propre" 0 $?

  # 8. PASS — non-régression : "présente" lowercase = français normal,
  #    pas une assertion d'état infra. Le filtre case-sensitive per-ligne
  #    doit rejeter (seul ABSENTE/PRÉSENTE/DOWN uppercase = vraie assertion).
  echo 'La documentation présente les modules backend.' > "$tmp/fr-presente.md"
  bash "$0" --file "$tmp/fr-presente.md" >/dev/null 2>&1
  test_case "PASS — 'présente' lowercase (FR normal, pas assertion)" 0 $?

  # 9. PASS — non-régression : "down" lowercase dans une phrase FR
  #    n'est pas une assertion d'état infra (qui s'écrit "DOWN" par convention).
  echo "Quand l'API est down, les jobs s'accumulent." > "$tmp/fr-down.md"
  bash "$0" --file "$tmp/fr-down.md" >/dev/null 2>&1
  test_case "PASS — 'down' lowercase (FR normal, pas assertion)" 0 $?

  # 10. WARN — dérive doctrine contenu : "génère … depuis le RAG" = WARN (non bloquant, exit 0)
  local out10 ec10
  printf 'Le pipeline genere le contenu depuis le RAG.\n' > "$tmp/rag-content.md"
  out10=$(bash "$0" --file "$tmp/rag-content.md" 2>&1); ec10=$?
  if [ "$ec10" = "0" ] && printf '%s' "$out10" | grep -q "RAG comme source de contenu"; then
    printf '  ✓ %s\n' "WARN RAG-comme-source-de-contenu (non bloquant)"
  else
    printf '  ✗ %s (exit=%s, WARN attendu)\n' "WARN RAG-comme-source-de-contenu" "$ec10"
    failed=$((failed + 1))
  fi

  # 11. WARN — invocation du générateur RAG-source legacy `--print … /content-gen` (le motif démarre
  #     par `--`, piège grep-option → vérifie la classe [-] du regex).
  local out11 ec11
  printf 'cd /opt/automecanik/app && claude --print "/content-gen <alias> --r3"\n' > "$tmp/rag-invoke.md"
  out11=$(bash "$0" --file "$tmp/rag-invoke.md" 2>&1); ec11=$?
  if [ "$ec11" = "0" ] && printf '%s' "$out11" | grep -q "générateur RAG-source /content-gen"; then
    printf '  ✓ %s\n' "WARN invocation /content-gen legacy (non bloquant)"
  else
    printf '  ✗ %s (exit=%s, WARN attendu)\n' "WARN invocation /content-gen legacy" "$ec11"
    failed=$((failed + 1))
  fi

  # 12. PASS — non-régression : la prose CORRECTIVE ("/content-gen abandonné", "RAG = chatbot only")
  #     ne doit PAS déclencher le WARN (pas de faux positif sur la doctrine elle-même).
  local out12
  printf 'Le mode RAG-source /content-gen est abandonne ; contenu = WIKI (RAG = chatbot only).\n' > "$tmp/rag-corrective.md"
  out12=$(bash "$0" --file "$tmp/rag-corrective.md" 2>&1)
  if printf '%s' "$out12" | grep -qE "RAG comme source de contenu|générateur RAG-source"; then
    printf '  ✗ %s (faux positif sur prose corrective)\n' "PASS prose-corrective-non-flaggée"
    failed=$((failed + 1))
  else
    printf '  ✓ %s\n' "PASS prose-corrective-non-flaggée"
  fi

  # 13–20. La découverte est vérifiée séparément de l'invocation native.
  local fixture="$tmp/skill-wiring"
  mkdir -p "$fixture/.agents" "$fixture/.claude/skills/example" \
    "$fixture/.claude/knowledge" "$fixture/workspaces/seo/.agents" \
    "$fixture/workspaces/seo/.claude/skills/local"
  printf '# Example\n' > "$fixture/.claude/skills/example/SKILL.md"
  printf '# Local\n' > "$fixture/workspaces/seo/.claude/skills/local/SKILL.md"
  printf '| Test | `.claude/skills/example/SKILL.md` |\n' \
    > "$fixture/.claude/knowledge/workspaces.md"
  ln -s ../.claude/skills "$fixture/.agents/skills"
  ln -s ../.claude/skills "$fixture/workspaces/seo/.agents/skills"

  wiring_exit() (
    BLOCKS=0
    check_skill_wiring "$fixture" >/dev/null
    [ "$BLOCKS" -eq 0 ]
  )
  wiring_exit
  test_case "PASS — liens racine et workspace, source référencée" 0 $?

  rm "$fixture/workspaces/seo/.agents/skills"
  wiring_exit
  test_case "BLOCK — lien de workspace absent" 1 $?
  ln -s ../.claude/skills "$fixture/workspaces/seo/.agents/skills"

  mv "$fixture/workspaces/seo/.claude/skills" "$fixture/workspaces/seo/.claude/skills.saved"
  wiring_exit
  test_case "BLOCK — source de workspace supprimée, lien devenu pendant" 1 $?
  mv "$fixture/workspaces/seo/.claude/skills.saved" "$fixture/workspaces/seo/.claude/skills"

  rm "$fixture/.agents/skills"
  ln -s ../missing "$fixture/.agents/skills"
  wiring_exit
  test_case "BLOCK — lien cassé" 1 $?

  rm "$fixture/.agents/skills"
  ln -s "$tmp" "$fixture/.agents/skills"
  wiring_exit
  test_case "BLOCK — lien hors du workspace" 1 $?

  rm "$fixture/.agents/skills"
  mkdir "$fixture/.agents/skills"
  wiring_exit
  test_case "BLOCK — répertoire copié au lieu du lien" 1 $?
  rmdir "$fixture/.agents/skills"
  ln -s ../.claude/skills "$fixture/.agents/skills"

  rm "$fixture/.claude/skills/example/SKILL.md"
  wiring_exit
  test_case "BLOCK — source de skill référencée absente" 1 $?
  printf '# Example\n' > "$fixture/.claude/skills/example/SKILL.md"

  rm "$fixture/.claude/knowledge/workspaces.md"
  wiring_exit
  test_case "BLOCK — consignes communes absentes" 1 $?

  if [ $failed -eq 0 ]; then
    echo "✅ all 20 self-tests passed"
    exit 0
  else
    echo "❌ $failed self-test(s) failed"
    exit 1
  fi
}

# ─── Main ─────────────────────────────────────────────────────────────────────

usage() {
  cat <<EOF
Usage: $SCRIPT_NAME <mode>

Modes :
  --all                  Structure des agents + raccordement statique des skills
  --staged               Scan diff staged (pre-commit hook)
  --diff <ref>           Scan diff vs ref (ex: origin/main)
  --file <path>          Scan anti-pattern d'un fichier
  --file <path> --type agents-md   + check structure
  --self-test            Tests négatifs embarqués
  --skill-wiring         Liens de découverte et sources référencées (pas de runtime)

Voir mémoire $MEMORY_HINT pour les règles.
EOF
}

main() {
  if [ $# -eq 0 ]; then
    usage
    exit 2
  fi

  case "$1" in
    --all) run_all ;;
    --staged) run_staged ;;
    --diff)
      [ $# -lt 2 ] && { echo "❌ --diff <ref> requis" >&2; exit 2; }
      run_diff "$2"
      ;;
    --file)
      [ $# -lt 2 ] && { echo "❌ --file <path> requis" >&2; exit 2; }
      local force_type=""
      if [ $# -ge 4 ] && [ "$3" = "--type" ]; then
        force_type="$4"
      fi
      run_file "$2" "$force_type"
      ;;
    --self-test) run_self_test ;;
    --skill-wiring) check_skill_wiring "$(git rev-parse --show-toplevel)" ;;
    -h|--help) usage; exit 0 ;;
    *) echo "❌ mode inconnu : $1" >&2; usage; exit 2 ;;
  esac

  echo
  echo "Coverage manifest:"
  echo "  files_read_count: $FILES_SCANNED"
  echo "  blocks: $BLOCKS"
  echo "  warns: $WARNS"

  if [ "$BLOCKS" -gt 0 ]; then
    echo "  final_status: BLOCK"
    echo
    echo "→ voir mémoire $MEMORY_HINT pour les règles"
    exit 1
  elif [ "$WARNS" -gt 0 ]; then
    echo "  final_status: WARN (revue manuelle)"
    exit 0
  else
    echo "  final_status: PASS"
    exit 0
  fi
}

main "$@"
