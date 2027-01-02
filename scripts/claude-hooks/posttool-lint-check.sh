#!/usr/bin/env bash
# PostToolUse hook for Edit/Write tools
# After editing backend/frontend/skills/CLAUDE.md/AGENTS.md files, warns if validators fail.
# Exit 0 = ok (file already written ; warn-only contract).

# Rollback rapide : si CLAUDE_HOOKS_DISABLE=1, court-circuiter sans git revert.
if [ "${CLAUDE_HOOKS_DISABLE:-0}" = "1" ]; then
  exit 0
fi

if ! command -v jq &>/dev/null; then
  echo "WARN: jq not installed — hook bypassed. Install: apt install jq" >&2
  exit 0
fi

set -euo pipefail

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty' 2>/dev/null || echo "")

if [ -z "$FILE_PATH" ]; then
  exit 0
fi

REPO_ROOT="/opt/automecanik/app"

# Signaler sans bloquer. Claude ne voit jamais le stderr d'un hook qui sort en 0 : l'avis
# passe aussi en `additionalContext` (JSON sur stdout), lu avec le résultat de l'outil.
# https://code.claude.com/docs/en/hooks
signaler() {
  echo "$1" >&2
  jq -nc --arg m "$1" '{hookSpecificOutput: {hookEventName: "PostToolUse", additionalContext: $m}}'
}

# .claude/skills/**/*.md → validate-skills-frontmatter.js
# Branche le validateur existant au PostToolUse pour feedback immédiat (sinon il ne tourne
# en pré-commit et en CI sur la totalité du registre racine).
# Validators existants réutilisés tels quels — no wrapper.
# Le validateur ignore tout argument positionnel : il prend `--skill <nom>` et résout
# `.claude/skills/` depuis son propre emplacement. Racine et nom sont donc lus dans le
# chemin édité (worktree compris) ; les skills de workspace n'ont pas de validateur → sautés.
if [[ "$FILE_PATH" =~ ^(.*)/\.claude/skills/([^/]+)/.*\.md$ ]]; then
  SKILL_ROOT="${BASH_REMATCH[1]}"
  SKILL_NAME="${BASH_REMATCH[2]}"
  VALIDATOR="$SKILL_ROOT/scripts/governance/validate-skills-frontmatter.js"
  if [ -f "$FILE_PATH" ] && [ -f "$VALIDATOR" ]; then
    if ! RESULT=$(node "$VALIDATOR" --skill "$SKILL_NAME" 2>&1); then
      signaler "WARN skill frontmatter: $FILE_PATH
$(tail -n 5 <<<"$RESULT")
→ corriger avant pre-commit (validate-skills-frontmatter.js)"
    fi
  fi
  exit 0
fi

# CLAUDE.md | AGENTS.md → validate-agents-md.sh --file <path>
# Validateur anti-pattern (pas d'IP/URL/UUID/clé hardcodée) — feedback immédiat.
if echo "$FILE_PATH" | grep -qE '(/|^)(CLAUDE|AGENTS)\.md$'; then
  if [ -f "$REPO_ROOT/scripts/agents/validate-agents-md.sh" ]; then
    if ! RESULT=$(bash "$REPO_ROOT/scripts/agents/validate-agents-md.sh" --file "$FILE_PATH" 2>&1); then
      signaler "WARN AGENTS/CLAUDE.md: $FILE_PATH
$(tail -n 5 <<<"$RESULT")
→ corriger avant pre-commit (validate-agents-md.sh --file)"
    fi
  fi
  exit 0
fi

# TypeScript backend/frontend : ESLint du projet, erreurs seulement.
# Même politique que scripts/git-hooks/run.sh : outils du worktree s'il a ses dépendances,
# sinon ceux du checkout principal. Dans ce second cas le contenu, passé par stdin, est lu
# sous le chemin équivalent du checkout principal, donc avec la configuration de celui-ci.
# `project:false` : le parser refuse sinon un fichier absent du tsconfig ; aucune règle
# activée n'a besoin des types. Ni import inutilisé (normal entre deux éditions) ni format.
[[ "$FILE_PATH" =~ \.tsx?$ ]] && [ -f "$FILE_PATH" ] || exit 0
TOP=$(git -C "$(dirname "$FILE_PATH")" rev-parse --show-toplevel 2>/dev/null || true)
if [ -n "$TOP" ] && [[ "${FILE_PATH#"$TOP"/}" =~ ^(backend|frontend)/(.+)$ ]]; then
  WORKSPACE="${BASH_REMATCH[1]}"
  REL="${BASH_REMATCH[2]}"
  LINT_ROOT="$TOP"
  [ -x "$LINT_ROOT/node_modules/.bin/eslint" ] || LINT_ROOT="$REPO_ROOT"
  ESLINT="$LINT_ROOT/node_modules/.bin/eslint"
  if [ ! -x "$ESLINT" ]; then
    signaler "LINT non exécuté : ESLint absent de $TOP et de $REPO_ROOT."
    exit 0
  fi
  OPTS=()
  [ "$WORKSPACE" = backend ] && OPTS=(--parser-options=project:false)
  RC=0
  RESULT=$(cd "$LINT_ROOT/$WORKSPACE" && "$ESLINT" --quiet --format json "${OPTS[@]}" \
    --stdin --stdin-filename "$LINT_ROOT/$WORKSPACE/$REL" <"$FILE_PATH" 2>/dev/null) || RC=$?
  # 0 = propre, 1 = erreurs relevées ; le reste est une panne d'ESLint, pas un fichier propre.
  if [ "$RC" -gt 1 ] || ! ERRORS=$(jq -r '
      [.[].messages[] | select(.ruleId // "" | test("no-unused-vars$|^prettier/") | not)]
      | if length == 0 then empty else
          "\(length) erreur(s)", (.[:5][] | "  l. \(.line // 0) \(.ruleId // "syntaxe") : \(.message | split("\n")[0] | .[:160])")
        end' <<<"$RESULT" 2>/dev/null); then
    signaler "LINT non exécuté : ESLint en échec (code $RC) sur $FILE_PATH."
    exit 0
  fi
  [ -n "$ERRORS" ] && signaler "LINT $FILE_PATH : $ERRORS
Contrôle complet : npm run lint."
fi

exit 0
