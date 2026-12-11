#!/usr/bin/env bash
# Test du hook PreToolUse pretool-bash-guard.sh (mandats HN et HR). Une ligne par cas : nom,
# code de sortie attendu (2 = refusé, 0 = autorisé), commande.
# Aucun appel réel : le hook reçoit une enveloppe JSON sur stdin et rend un code de
# sortie ; aucun push, aucun dépôt touché. Fichiers temporaires : un dossier mktemp
# (node_modules en lien pour le Guard 5b), retiré en sortie.
# SIMULATION : ni Claude Code ni son exécuteur de hooks ne sont exercés ; l'enveloppe est
# celle documentée (code.claude.com/docs/en/hooks).
# Usage : bash scripts/claude-hooks/pretool-bash-guard.test.sh
#   HOOK_ROOT=<racine> : éprouver une autre version du hook (ex. le commit de base).
set -uo pipefail
HERE="${HOOK_ROOT:-$(cd "$(dirname "$0")/../.." && pwd)}"
HOOK="$HERE/scripts/claude-hooks/pretool-bash-guard.sh"
FAIL=0; N=0
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/plain" "$TMP/linked" "$TMP/target"
ln -s "$TMP/target" "$TMP/linked/node_modules"
# La commande passe à jq en argument (jq -n), le cwd aussi ; sans cwd, un dossier vide.
env_of() { jq -cn --arg c "$1" --arg d "${2:-$TMP/plain}" '{cwd: $d, tool_name: "Bash", tool_input: {command: $c}}'; }
# Commande longue : première ligne + 1 Mo, passée à jq par stdin.
long_env() { { printf '%s\n' "$1"; head -c 1048576 /dev/zero | tr '\0' x; } | jq -cRs '{tool_name: "Bash", tool_input: {command: .}}'; }
run() { local rc; printf '%s' "$1" | bash "$HOOK" >/dev/null 2>"$TMP/stderr"; rc=$?; echo "$rc"; }
check() { N=$((N + 1)); if [[ "$2" == "$3" ]]; then echo "  ok    — $1 ($3)"; else echo "  ÉCHEC — $1 : attendu « $2 », obtenu « $3 »"; FAIL=1; fi; }
cmd() { check "$1" "$2" "$(run "$(env_of "$3" "${4:-}")")"; }
# Refus par le Guard 1 lui-même (son message), pas par une garde suivante (ex. Guard 3).
# Argument : la commande, ou une enveloppe déjà construite (long_env).
g1() { local e="$2" rc; [[ "$e" == "{"* ]] || e=$(env_of "$e"); rc=$(run "$e"); if [[ "$rc" == 2 ]] && grep -q '^BLOCKED: git push origin main est interdit' "$TMP/stderr"; then rc="2+G1"; fi; check "$1" "2+G1" "$rc"; }

echo "== Guard 1 : push vers main refusé (exit 2)"
g1 "push origin main"                    "git push origin main"
g1 "push -u origin main"                 "git push -u origin main"
g1 "push --force origin main"            "git push --force origin main"
g1 "push HEAD:main"                      "git push origin HEAD:main"
g1 "push feat:main"                      "git push origin feat:main"
g1 "push origin main puis && echo"       "git push origin main && echo ok"
g1 "push origin main + 1 Mo"              "$(long_env 'git push origin main')"

echo "== Guard 1 : contournements du premier correctif (rapport HN), refusés"
g1 "redirection 2>&1 avant la cible"      "git push 2>&1 origin main"
g1 "redirection &> avant la cible"        "git push &>/dev/null origin main"
g1 "valeur -o avec ;"                     'git push -o "a;b" origin main'
g1 "valeur -o avec |"                     "git push -o 'x|y' origin main"
g1 "push HEAD:heads/main"                 "git push origin HEAD:heads/main"
g1 "push heads/main"                      "git push origin heads/main"
g1 "push origin main + retour à la ligne" $'git push origin main\n'

echo "== Guard 1 : autres formes vers main, refusées"
g1 "cible entre guillemets doubles"       'git push origin "main"'
g1 "cible entre guillemets simples"       "git push origin 'HEAD:main'"
g1 "sous-shell"                           "(git push origin main)"
g1 "push HEAD:refs/heads/main"            "git push origin HEAD:refs/heads/main"
g1 "push +main"                           "git push origin +main"
g1 "cible puis 2>&1"                      "git push origin main 2>&1"
g1 "deux lignes"                          $'git push origin main\necho ok'
g1 "espaces multiples"                    "git   push   origin   main"
g1 "push refs/heads/x:refs/heads/main"    "git push origin refs/heads/x:refs/heads/main"
g1 "cible puis || true"                   "git push origin main || true"
g1 "push --set-upstream origin main"      "git push --set-upstream origin main"
g1 "push origin -- main"                  "git push origin -- main"
g1 "cible collée à ;echo"                 "git push origin main;echo ok"
g1 "echo d'un push vers main"             'echo "git push origin main"'
g1 "cible collée à >log"                  "git push origin main>log"
g1 "push de branche puis push vers main"  "git push -u origin hf/x && git push origin main"
g1 "bash -c"                              'bash -c "git push origin main"'
g1 "eval"                                 'eval "git push origin main"'
g1 "guillemet non fermé"                  'git push origin main "oops'

echo "== Guard 1 : cible non prouvée par la lecture, refusée comme avant"
g1 "cible par substitution \$( )"         'git push origin $(echo x) main'
g1 "cible par accents graves"             'git push origin `echo x` main'
g1 "cible par accolades"                  "git push origin {main,dev}"
g1 "push sans refspec"                    "git push && gh pr create --base main"
g1 "push de HEAD"                         "git push -u origin HEAD && gh pr create --base main"
g1 "push --all"                           "git push --all origin && echo main"
g1 "push lancé par xargs"                 "echo main | xargs git push origin && echo main"
g1 "option git avant push (-c)"           "git push origin x && git -c remote.origin.push=HEAD:main push origin y"
g1 "push dans sh -c, mot coupé"           $'git push origin x && sh -c \'git pu""sh origin main\''
g1 "citation ANSI-C \\x6d"                 "git push origin \$'\\x6dain' && echo main"
g1 "citation ANSI-C octale"               "git push origin \$'\\155ain' && echo main"
g1 "continuation de ligne entre guillemets" $'git push origin x main-y "ma\\\nin"'
g1 "tilde"                                "git push origin ~main"

echo "== Guard 1 : pas un push vers main (exit 0)"
cmd "push de branche puis gh pr create --base main" 0 "git push -u origin hf/x && gh pr create --draft --base main --head hf/x"
cmd "push origin maintenance"             0 "git push origin maintenance"
cmd "gh pr create --base main seul"       0 "gh pr create --base main"
cmd "push de fix/main-x"                  0 "git push origin fix/main-x"
cmd "push de la branche du mandat HR"     0 "git push -u origin hr/bash-guard-push-target"

echo "== enveloppe illisible (exit 2)"
check "pas du JSON"                       2 "$(run 'not json')"

echo "== Guard 2 : docker destructif sur la production"
cmd "docker compose down du conteneur servi" 2 "docker compose down nestjs-remix-monorepo"
cmd "docker stop hors production"         0 "docker stop scratch-db"

echo "== Guard 3 : push forcé"
cmd "push --force d'une branche"          2 "git push --force origin fix/x"

echo "== Guard 4 : reset --hard"
cmd "reset --hard"                        2 "git reset --hard HEAD~1"

echo "== Guard 5b : npm à travers un node_modules en lien"
cmd "npm ci, node_modules en lien"        2 "npm ci" "$TMP/linked"

echo "== Guard 5 : gestion de paquets"
cmd "npm install d'un paquet"             2 "npm install lodash"

echo "== Guard 6 : tag, fusion, approbation"
cmd "tag v1.2.3"                          2 "git tag v1.2.3"
cmd "fusion d'une PR"                     2 "gh pr merge 12 --squash"
cmd "désarmement de l'auto-fusion"        0 "gh pr merge 12 --disable-auto"

echo "== Guard 7 : avertissement sans refus"
cmd "lecture pleine d'un artefact registry" 0 "cat audit/registry/canonical.json"
N=$((N + 1)); if grep -q '^WARNING:' "$TMP/stderr"; then echo "  ok    — avertissement Guard 7 sur stderr"; else echo "  ÉCHEC — avertissement Guard 7 absent"; FAIL=1; fi

echo
if [[ "$FAIL" == 0 ]]; then echo "OK — $N cas"; else echo "ÉCHEC — voir ci-dessus ($N cas)"; fi
exit "$FAIL"