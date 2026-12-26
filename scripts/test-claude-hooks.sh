#!/usr/bin/env bash
#
# test-claude-hooks.sh — tests bash plain pour les nouveaux hooks Claude.
#
# Pattern repo `scripts/test-<thing>.sh` (cohérent avec test-internal-links.sh,
# test-payment-tunnel.sh, etc.). Pas de bats — non installé.
#
# Couvre 3 cas par hook neuf :
#   1. Nominal (entrée attendue → comportement attendu)
#   2. Fichier inexistant / input vide
#   3. CLAUDE_HOOKS_DISABLE=1 (rollback rapide)

set -u

PASS=0
FAIL=0
FAILED_TESTS=()

REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || echo /opt/automecanik/app)"
cd "$REPO_ROOT" || exit 1

assert_exit() {
  local description="$1"
  local expected_exit="$2"
  local actual_exit="$3"
  if [ "$expected_exit" = "$actual_exit" ]; then
    PASS=$((PASS+1))
    echo "  PASS: $description"
  else
    FAIL=$((FAIL+1))
    FAILED_TESTS+=("$description (expected exit=$expected_exit, got $actual_exit)")
    echo "  FAIL: $description (expected exit=$expected_exit, got $actual_exit)"
  fi
}

assert_contains() {
  local description="$1"
  local needle="$2"
  local haystack="$3"
  if echo "$haystack" | grep -q "$needle"; then
    PASS=$((PASS+1))
    echo "  PASS: $description"
  else
    FAIL=$((FAIL+1))
    FAILED_TESTS+=("$description (missing: '$needle')")
    echo "  FAIL: $description (missing: '$needle')"
  fi
}

assert_not_contains() {
  local description="$1"
  local needle="$2"
  local haystack="$3"
  if echo "$haystack" | grep -q "$needle"; then
    FAIL=$((FAIL+1))
    FAILED_TESTS+=("$description (unexpected: '$needle')")
    echo "  FAIL: $description (unexpected: '$needle')"
  else
    PASS=$((PASS+1))
    echo "  PASS: $description"
  fi
}

assert_size_lt() {
  local description="$1"
  local max="$2"
  local actual="$3"
  if [ "$actual" -lt "$max" ]; then
    PASS=$((PASS+1))
    echo "  PASS: $description ($actual < $max)"
  else
    FAIL=$((FAIL+1))
    FAILED_TESTS+=("$description ($actual >= $max)")
    echo "  FAIL: $description ($actual >= $max)"
  fi
}

# ============================================================
# Hook 1 : posttool-lint-check.sh
# ============================================================

echo ""
echo "=== posttool-lint-check.sh ==="

# Cas 1 : édition CLAUDE.md → invoque validate-agents-md.sh (warn stderr possible)
INPUT='{"tool_name":"Edit","tool_input":{"file_path":"/opt/automecanik/app/CLAUDE.md"}}'
echo "$INPUT" | bash scripts/claude-hooks/posttool-lint-check.sh > /tmp/h1-out 2> /tmp/h1-err
assert_exit "posttool CLAUDE.md edit → exit 0 (warn-only)" "0" "$?"

# Cas 2 : input vide → exit 0
echo "" | bash scripts/claude-hooks/posttool-lint-check.sh > /tmp/h1b-out 2> /tmp/h1b-err
assert_exit "posttool empty input → exit 0" "0" "$?"

# Cas 3 : rollback CLAUDE_HOOKS_DISABLE=1
INPUT='{"tool_name":"Edit","tool_input":{"file_path":"/opt/automecanik/app/CLAUDE.md"}}'
CLAUDE_HOOKS_DISABLE=1 bash scripts/claude-hooks/posttool-lint-check.sh <<<"$INPUT" > /tmp/h1c-out 2>&1
assert_exit "posttool CLAUDE_HOOKS_DISABLE=1 → exit 0 silent" "0" "$?"

# Cas 4 (sanity) : fichier non-matching → exit 0, no output
echo '{"tool_name":"Edit","tool_input":{"file_path":"/opt/automecanik/app/log.md"}}' \
  | bash scripts/claude-hooks/posttool-lint-check.sh > /tmp/h1d-out 2> /tmp/h1d-err
assert_exit "posttool non-matching file → exit 0" "0" "$?"

# Cas 5 : édition d'un SKILL.md → le validateur tourne sur CE skill (`--skill <nom>`,
# racine lue dans le chemin). Avant : argument positionnel ignoré, clé lue hors `tool_input`.
rm -f /tmp/skills-frontmatter.log
echo "{\"tool_name\":\"Edit\",\"tool_input\":{\"file_path\":\"$REPO_ROOT/.claude/skills/db-migration/SKILL.md\"}}" \
  | bash scripts/claude-hooks/posttool-lint-check.sh > /tmp/h1e-out 2> /tmp/h1e-err
assert_exit "posttool SKILL.md edit → exit 0 (warn-only)" "0" "$?"
assert_contains "posttool SKILL.md edit → validateur lancé sur 1 skill" "evaluating 1 skill" "$(cat /tmp/skills-frontmatter.log 2>/dev/null)"

# ============================================================
# Hook 2 : sessionstart-workspace-context.sh
# ============================================================

echo ""
echo "=== sessionstart-workspace-context.sh ==="

# Hermétique : les alertes cron de la machine (hors manifest) ne doivent pas fausser
# la borne de taille du manifest mesurée ci-dessous.
export CRON_STATE_DIR
CRON_STATE_DIR=$(mktemp -d)
# Utilisé jusqu'à la fin de la suite : supprimé à la sortie, quel que soit le code de retour.
trap 'rm -rf -- "$CRON_STATE_DIR"' EXIT

# Cas 1 : nominal depuis repo root → output contient sections attendues
OUT=$(bash scripts/claude-hooks/sessionstart-workspace-context.sh 2>/tmp/h2-err)
EXIT=$?
assert_exit "sessionstart nominal → exit 0" "0" "$EXIT"
assert_contains "sessionstart contient ## Workspace" "## Workspace" "$OUT"
assert_contains "sessionstart contient ## TOP" "## TOP" "$OUT"
assert_contains "sessionstart contient ## DO NOT start" "## DO NOT start" "$OUT"

# Cas 2 : borne taille — output < 2000 bytes
SIZE=$(echo -n "$OUT" | wc -c)
assert_size_lt "sessionstart output bounded" "2000" "$SIZE"

# Cas 2b : la surface annoncée = les skills présents sur disque, pas une liste recopiée
ROOT_SKILLS=$(find .claude/skills -mindepth 2 -maxdepth 2 -name SKILL.md | wc -l)
assert_contains "sessionstart racine → surface = $ROOT_SKILLS skills sur disque" "^Surface : $ROOT_SKILLS skills" "$OUT"

# Cas 2c : workspaces/* n'a pas de package.json — le workspace est détecté par son .claude/
WS_SKILLS=$(find workspaces/seo-batch/.claude/skills -mindepth 2 -maxdepth 2 -name SKILL.md | wc -l)
OUT_WS=$(cd workspaces/seo-batch && bash ../../scripts/claude-hooks/sessionstart-workspace-context.sh 2>/dev/null)
assert_contains "sessionstart workspaces/seo-batch → workspace détecté" "^workspaces/seo-batch" "$OUT_WS"
assert_contains "sessionstart workspaces/seo-batch → surface = $WS_SKILLS skills sur disque" "^Surface : $WS_SKILLS skills" "$OUT_WS"

# Cas 3 : rollback CLAUDE_HOOKS_DISABLE=1 → output vide, exit 0
OUT=$(CLAUDE_HOOKS_DISABLE=1 bash scripts/claude-hooks/sessionstart-workspace-context.sh 2>/tmp/h2c-err)
EXIT=$?
assert_exit "sessionstart CLAUDE_HOOKS_DISABLE=1 → exit 0" "0" "$EXIT"
if [ -z "$OUT" ]; then
  PASS=$((PASS+1))
  echo "  PASS: sessionstart CLAUDE_HOOKS_DISABLE=1 → output vide"
else
  FAIL=$((FAIL+1))
  FAILED_TESTS+=("sessionstart CLAUDE_HOOKS_DISABLE=1 should emit nothing")
  echo "  FAIL: sessionstart CLAUDE_HOOKS_DISABLE=1 should emit nothing"
fi

# ============================================================
# Hook 2b : état des crons — cron_report (lib) → alerte SessionStart
# ============================================================

echo ""
echo "=== cron_report + alertes cron SessionStart ==="

# cron_report dans un sous-shell isolé : run_report <state_dir> <max_age|-> <args cron_report…>
run_report() {
  local dir="$1" max_age="$2"; shift 2
  (
    CRON_STATE_DIR="$dir"
    CRON_REPORT_MAX_AGE_S=""
    [ "$max_age" = "-" ] || CRON_REPORT_MAX_AGE_S="$max_age"
    # shellcheck disable=SC1091
    source scripts/cron/lib-supabase-report.sh
    cron_report "$@"
  )
}
state() { jq -c "$2" "$1" 2>/dev/null; }
run_hook() { CRON_STATE_DIR="$1" bash scripts/claude-hooks/sessionstart-workspace-context.sh 2>/dev/null; }

D=$(mktemp -d)

# Lib — enregistrement nominal
run_report "$D" - t-ok ok 3 '{"a":1}' "" 2>/tmp/cr-err
assert_exit "cron_report ok → exit 0" "0" "$?"
assert_contains "cron_report ok → status, streak 1, métriques fournies CONSERVÉES (bug \${4:-{}}), max_age null" \
  '"ok",1,1,null' "$(state "$D/t-ok.json" '[.status,.streak,.metrics.a,.max_age_s]')"

# Lib — série : même statut → streak incrémenté, début conservé ; changement → reset
run_report "$D" 1800 t-err error 1 '{}' "boom" 2>/dev/null
SINCE1=$(state "$D/t-err.json" '.since')
run_report "$D" 1800 t-err error 1 '{}' "boom" 2>/dev/null
assert_contains "cron_report error×2 → streak 2" '^2$' "$(state "$D/t-err.json" '.streak')"
assert_contains "cron_report error×2 → since du 1er échec conservé" "^${SINCE1}$" "$(state "$D/t-err.json" '.since')"
assert_contains "cron_report → max_age_s déclaré enregistré" '^1800$' "$(state "$D/t-err.json" '.max_age_s')"
run_report "$D" 1800 t-err ok 1 '{}' "" 2>/dev/null
assert_contains "cron_report error→ok → streak remis à 1" '^1$' "$(state "$D/t-err.json" '.streak')"

# Lib — métriques invalides → {} ; statut invalide / dossier non inscriptible → signalé, exit 0
run_report "$D" - t-met ok 1 'pas du json' "" 2>/dev/null
assert_contains "cron_report metrics invalides → {}" '^{}$' "$(state "$D/t-met.json" '.metrics')"
run_report "$D" - t-bad degraded 1 '{}' "" 2>/tmp/cr-err
assert_exit "cron_report statut invalide → exit 0" "0" "$?"
assert_contains "cron_report statut invalide → signalé sur stderr" "NON enregistré" "$(cat /tmp/cr-err)"
assert_exit "cron_report statut invalide → aucun fichier" "absent" "$([ -e "$D/t-bad.json" ] && echo present || echo absent)"
run_report "/proc/cron-report-test" - t-ro ok 1 '{}' "" 2>/tmp/cr-err
assert_exit "cron_report dossier non inscriptible → exit 0" "0" "$?"
assert_contains "cron_report dossier non inscriptible → signalé sur stderr" "non inscriptible" "$(cat /tmp/cr-err)"

# Hook — état sain et frais → aucune alerte
H=$(mktemp -d)
run_report "$H" 1800 sync-ok ok 2 '{}' "" 2>/dev/null
OUT=$(run_hook "$H"); EXIT=$?
assert_exit "sessionstart état cron sain → exit 0" "0" "$EXIT"
assert_not_contains "sessionstart état cron sain → aucune alerte" "⚠️ cron" "$OUT"

# Hook — échec en cours → ÉCHEC + raison
run_report "$H" 1800 sync-ko error 0 '{}' "working tree sale — resync refusée" 2>/dev/null
OUT=$(run_hook "$H")
assert_contains "sessionstart cron en error → alerte ÉCHEC" "cron sync-ko : ÉCHEC depuis" "$OUT"
assert_contains "sessionstart cron en error → raison citée" "working tree sale" "$OUT"
assert_contains "sessionstart manifest toujours émis malgré l'alerte" "## Workspace" "$OUT"

# Hook — cron muet au-delà de max_age_s (aucun tick depuis 4000 s pour 1800 attendus)
jq -n --argjson ts "$(( $(date +%s) - 4000 ))" \
  '{job:"sync-mute",status:"ok",ts:$ts,since:$ts,streak:1,duration_s:1,max_age_s:1800,summary:"",metrics:{}}' \
  > "$H/sync-mute.json"
OUT=$(run_hook "$H")
assert_contains "sessionstart cron muet → alerte MUET" "cron sync-mute : MUET depuis" "$OUT"

# Hook — état corrompu → signalé, hook non bloqué
echo '{pas du json' > "$H/zz-corrupt.json"
OUT=$(run_hook "$H"); EXIT=$?
assert_exit "sessionstart état corrompu → exit 0" "0" "$EXIT"
assert_contains "sessionstart état corrompu → signalé" "état illisible" "$OUT"

# Hook — plus de 3 alertes → borné à 3 lignes + résumé
run_report "$H" - warn-x warn 0 '{}' "disque 85 %" 2>/dev/null
OUT=$(run_hook "$H")
assert_contains "sessionstart >3 alertes → résumé +N" "+1 autre(s)" "$OUT"

# Hook — avertissement seul → AVERTISSEMENT
W=$(mktemp -d)
run_report "$W" - disk warn 0 '{}' "disque 85 %" 2>/dev/null
OUT=$(run_hook "$W")
assert_contains "sessionstart cron en warn → alerte AVERTISSEMENT" "cron disk : AVERTISSEMENT depuis" "$OUT"

rm -rf "$D" "$H" "$W"

# Crons de nettoyage Claude : chaque passage enregistre son issue, lue par le hook SessionStart.
# Bac à sable : HOME, journal, état et fichier de réglages factices ; aucun processus visé
# (motif sans correspondance).
echo ""
echo "=== clean-orphan-claude.sh + clean-settings-local.sh : issue enregistrée ==="

CB=$(mktemp -d)
mkdir -p "$CB/home/.claude/ide" "$CB/state"
run_orphan() { # run_orphan <state_dir> <journal> [args…]
  local dir="$1" log="$2"; shift 2
  HOME="$CB/home" CRON_STATE_DIR="$dir" CLAUDE_ORPHAN_LOG="$log" \
    CLAUDE_ORPHAN_PATTERN="zz-aucun-processus-$$" \
    bash scripts/claude-hooks/clean-orphan-claude.sh "$@" >/dev/null 2>&1
}

run_orphan "$CB/state" "$CB/orphan.log"
assert_exit "clean-orphan-claude nominal → exit 0" "0" "$?"
assert_contains "clean-orphan-claude nominal → état ok" '^"ok"$' "$(state "$CB/state/clean-orphan-claude.json" '.status')"
assert_contains "clean-orphan-claude nominal → cadence déclarée (30 min)" '^1800$' "$(state "$CB/state/clean-orphan-claude.json" '.max_age_s')"
assert_contains "clean-orphan-claude nominal → métriques enregistrées" '^0$' "$(state "$CB/state/clean-orphan-claude.json" '.metrics.killed')"

mkdir -p "$CB/state-dry"
run_orphan "$CB/state-dry" "$CB/orphan.log" --dry-run
assert_exit "clean-orphan-claude --dry-run → exit 0" "0" "$?"
assert_exit "clean-orphan-claude --dry-run → aucun état enregistré" "absent" \
  "$([ -e "$CB/state-dry/clean-orphan-claude.json" ] && echo present || echo absent)"

# Arrêt en erreur : un verrou IDE périmé à retirer, journal dans un dossier inexistant.
echo '{"pid": 4999999}' > "$CB/home/.claude/ide/perime.lock"
run_orphan "$CB/state" "$CB/absent/orphan.log"
assert_exit "clean-orphan-claude en erreur → code de sortie conservé" "1" "$?"
assert_contains "clean-orphan-claude en erreur → état error" '^"error"$' "$(state "$CB/state/clean-orphan-claude.json" '.status')"
OUT=$(run_hook "$CB/state")
assert_contains "clean-orphan-claude en erreur → alerte SessionStart" "cron clean-orphan-claude : ÉCHEC depuis" "$OUT"
rm -f "$CB/home/.claude/ide/perime.lock"

run_settings() { # run_settings <fichier de réglages>
  CRON_STATE_DIR="$CB/state" CLAUDE_SETTINGS_LOCAL_FILE="$1" \
    bash scripts/claude-hooks/clean-settings-local.sh >/dev/null 2>&1
}
settings_state() { state "$CB/state/clean-settings-local.json" "$1"; }

run_settings "$CB/absent.json"
assert_exit "clean-settings-local fichier absent → exit 0" "0" "$?"
assert_contains "clean-settings-local fichier absent → état ok" '^"ok"$' "$(settings_state '.status')"
assert_contains "clean-settings-local → cadence déclarée (8 jours)" '^691200$' "$(settings_state '.max_age_s')"

# Fichier long et valide : 150 permissions Bash du même préfixe, une clé à préserver.
jq -n '{permissions: {allow: ([range(150)] | map("Bash(git log -\(.))") + ["WebFetch(domain:example.org)"]),
        additionalDirectories: ["/tmp"]}}' > "$CB/long.json"
run_settings "$CB/long.json"
assert_exit "clean-settings-local fichier long → exit 0" "0" "$?"
assert_contains "clean-settings-local fichier long → permissions regroupées" '^\["Bash(git:\*)","WebFetch(domain:example.org)"\]$' \
  "$(state "$CB/long.json" '.permissions.allow')"
assert_contains "clean-settings-local fichier long → autres clés préservées" '^\["/tmp"\]$' \
  "$(state "$CB/long.json" '.permissions.additionalDirectories')"
assert_contains "clean-settings-local fichier long → résumé enregistré" 'nettoyé' "$(settings_state '.summary')"

# Fichier long et illisible : le nettoyage s'arrête, l'état passe en erreur.
for i in $(seq 1 120); do echo "{pas du json"; done > "$CB/casse.json"
run_settings "$CB/casse.json"
assert_exit "clean-settings-local fichier illisible → exit non nul" "nonzero" "$([ "$?" -ne 0 ] && echo nonzero || echo zero)"
assert_contains "clean-settings-local fichier illisible → état error" '^"error"$' "$(settings_state '.status')"
OUT=$(run_hook "$CB/state")
assert_contains "clean-settings-local en erreur → alerte SessionStart" "cron clean-settings-local : ÉCHEC depuis" "$OUT"

rm -rf "$CB"

# sync-dev-runtime.sh de bout en bout, dans un bac à sable : dépôt git local, aucun réseau,
# `npm run build` factice, santé HTTP remplacée par une URL file:// qui répond.
echo ""
echo "=== sync-dev-runtime.sh : issue enregistrée (bac à sable) ==="

SB=$(mktemp -d)
commit_sb() { git -c user.name=test -c user.email=test@example.invalid commit -qm "$1"; }
git init -q --bare "$SB/origin.git"
git clone -q "$SB/origin.git" "$SB/app" 2>/dev/null
(
  cd "$SB/app" || exit 1
  git checkout -q -B main
  mkdir -p scripts/cron scripts/ops
  cp "$REPO_ROOT/scripts/cron/lib-supabase-report.sh" scripts/cron/
  cp "$REPO_ROOT/scripts/ops/sync-dev-runtime.sh" scripts/ops/
  # build : note les arguments que la synchro lui passe (lus après le cas 1).
  printf '{"name":"sandbox","private":true,"scripts":{"build":"echo >\\"$TMPDIR/build-args\\""}}\n' > package.json
  # Lockfile fixe : aucun cas ne le modifie, la synchro ne lance donc jamais `npm ci` (cas 16+).
  printf '{"name":"sandbox","lockfileVersion":3,"packages":{}}\n' > package-lock.json
  git add -A && commit_sb init && git push -q origin main
)
mkdir -p "$SB/app/backend/dist"
git clone -q -b main "$SB/origin.git" "$SB/up" 2>/dev/null
mkdir -p "$SB/tmp" "$SB/crash" "$SB/fake"
# systemctl et journalctl factices : le faux systemctl rend $SB/unit-state (défaut : unit
# non installée) ou échoue si $SB/unit-fail existe ; le faux journalctl rend $SB/unit-journal.
# stop et start sont notés dans $SB/order (cas 23+) ; $SB/unit-stop-fail fait échouer stop.
cat > "$SB/fake/systemctl" <<EOF
#!/bin/sh
case "\$2" in stop|start) echo "\$2" >> "$SB/order"; [ -e "$SB/unit-\$2-fail" ] && exit 1; exit 0 ;; esac
[ -e "$SB/unit-fail" ] && { echo "Failed to connect to bus" >&2; exit 1; }
[ -f "$SB/unit-state" ] && exec cat "$SB/unit-state"
printf 'LoadState=not-found\nActiveState=inactive\nSubState=dead\nControlGroup=\n'
EOF
printf '#!/bin/sh\ncat "%s/unit-journal" 2>/dev/null\nexit 0\n' "$SB" > "$SB/fake/journalctl"
chmod +x "$SB/fake/"*
# TMPDIR : logs de build et sauvegardes untracked restent dans le bac à sable, jamais
# mêlés à ceux des vrais ticks cron dans /tmp. CRASH_DIR, SYSTEMCTL, JOURNALCTL : les dumps
# et le service DEV de la machine n'influencent pas l'issue. SB_HEALTH_URL : santé simulée
# à terre (cas 4).
# GIT_CONFIG_* : le sous-module du bac à sable (cas 10+) est un dépôt local, que git refuse
# de cloner par défaut (protocol.file) — autorisé pour ces seuls ticks, jamais en config globale.
# HERMES_NPM_* : jamais le cache ni le script Hermes de la machine ; absents jusqu'au cas 16.
run_sync() {
  APP_DIR="$SB/app" HEALTH_URL="${SB_HEALTH_URL:-file://$SB/app/package.json}" CRASH_DIR="$SB/crash" \
    CRON_STATE_DIR="$SB/state" TMPDIR="$SB/tmp" \
    HERMES_NPM_WARM="${SB_WARM:-$SB/absent-warm}" HERMES_NPM_CACHE="${SB_HCACHE:-$SB/absent-cache}" \
    SYSTEMCTL="$SB/fake/systemctl" JOURNALCTL="$SB/fake/journalctl" \
    GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=protocol.file.allow GIT_CONFIG_VALUE_0=always \
    bash "$SB/app/scripts/ops/sync-dev-runtime.sh" >"$SB/out" 2>"$SB/err"
}

# 1. Collision untracked écartée (alerte sans abort) → tick au bout, issue `warn`
( cd "$SB/up" && echo amont > collide.txt && git add collide.txt && commit_sb "ajout amont" && git push -q origin main )
echo local > "$SB/app/collide.txt"
run_sync; EXIT=$?
assert_exit "sync bac à sable : collision untracked → tick au bout (exit 0)" "0" "$EXIT"
assert_contains "sync bac à sable : alerte sans abort → issue warn (plus ok)" '"warn"' "$(state "$SB/state/sync-dev-runtime.json" '.status')"
assert_contains "sync bac à sable : l'alerte est dans l'état enregistré" "1 alerte(s) : fichiers untracked en collision" "$(state "$SB/state/sync-dev-runtime.json" '.summary')"
# Le build de la synchro exclut le backend : son `prebuild: rimraf dist` supprimait le
# répertoire surveillé par nodemon, DEV:3000 restait à terre (2026-09-11, 07:20 et 13:50).
assert_contains "sync bac à sable : build lancé sans le backend (backend/dist appartient au stack dev)" \
  '^--filter=!@fafa/backend$' "$(cat "$SB/tmp/build-args" 2>/dev/null)"

# 2. Tick suivant sans alerte → `ok`, série remise à 1
run_sync; EXIT=$?
assert_exit "sync bac à sable : tick no-op → exit 0" "0" "$EXIT"
assert_contains "sync bac à sable : tick sans alerte → issue ok, série 1" '"ok",1' "$(state "$SB/state/sync-dev-runtime.json" '[.status,.streak]')"

# 3. Alerte puis abort (build cassé) → `error` portant l'abort ET l'alerte précédente
( cd "$SB/up" && echo amont2 > collide2.txt \
  && printf '{"name":"sandbox","private":true,"scripts":{"build":"false"}}\n' > package.json \
  && git add -A && commit_sb "casse le build" && git push -q origin main )
echo local2 > "$SB/app/collide2.txt"
run_sync; EXIT=$?
assert_exit "sync bac à sable : build cassé → abort (exit 1)" "1" "$EXIT"
assert_contains "sync bac à sable : abort → issue error + alerte précédente" \
  "npm run build échoué.*alertes précédentes : fichiers untracked en collision" "$(state "$SB/state/sync-dev-runtime.json" '.summary')"

# Sonde runtime (6e axe), à chaque tick. Faux processus du stack : node prend le titre d'un
# process npm, avec le même remplissage d'octets nuls que npm, et écrit son pid ; un 3e
# argument lui fait lancer une tâche enfant de ce titre.
# Toujours lancé en arrière-plan (`&`) : le `exec` remplace le sous-shell du job, si bien que
# le parent de node est le banc — ou PID 1 quand le job est détaché par `( … & )`.
spawn_titled() { # $1 cwd, $2 titre, $3 fichier pid, [$4 titre de l'enfant]
  cd "$1" && exec node -e '
      const [title, pidfile, child] = process.argv.slice(1);
      process.title = title;
      if (child) require("child_process").spawn(process.execPath,
        ["-e", "process.title = process.argv[1]; setTimeout(() => {}, 120000)", child], { stdio: "ignore" });
      require("fs").writeFileSync(pidfile, String(process.pid));
      setTimeout(() => {}, 120000);' "$2" "$3" "${4:-}"
}
wait_pid() { local i; for i in $(seq 50); do [ -s "$1" ] && { sleep 0.3; cat "$1"; return; }; sleep 0.1; done; }
kill_tree() {
  local p
  for p in "$@"; do pkill -P "$p"; kill "$p"; wait "$p"; done 2>/dev/null
}
sync_state() { state "$SB/state/sync-dev-runtime.json" "$1"; }

run_sync
assert_contains "sonde : tick de référence (git synchronisé, rien à signaler) → ok" '"ok"' "$(sync_state '.status')"

# 4. Runtime à terre, git synchronisé → `warn` (cas réel du 2026-09-11 : DEV:3000 à terre de
#    07:20 à 11:11 sans signal — le no-op ne sondait pas la santé)
SB_HEALTH_URL="file://$SB/absent" run_sync; EXIT=$?
assert_exit "sonde : runtime à terre → tick au bout (alert-only, exit 0)" "0" "$EXIT"
assert_contains "sonde : runtime à terre → issue warn « runtime DOWN »" '"warn".*runtime DOWN' "$(sync_state '[.status,.summary]')"

# 5. Stack sain : une racine « npm run dev » et sa tâche → `ok`
spawn_titled "$SB/app/backend" "npm run dev" "$SB/root1.pid" "npm run dev:watch" &
ROOT1=$(wait_pid "$SB/root1.pid")
assert_contains "sonde : le faux stack porte le titre exact de npm" "^npm run dev$" "$(ps -o args= -p "$ROOT1")"
assert_contains "sonde : le faux stack complète son titre d'octets nuls, comme npm" "^npm run dev@@*$" "$(tr '\0' '@' < "/proc/$ROOT1/cmdline")"
run_sync
assert_contains "sonde : stack sain (1 racine + sa tâche) → ok" '"ok"' "$(sync_state '.status')"

# 6. Deux racines supervisées → stacks concurrents
spawn_titled "$SB/app" "npm run dev" "$SB/root2.pid" &
ROOT2=$(wait_pid "$SB/root2.pid")
run_sync
assert_contains "sonde : 2 racines supervisées → warn CONCURRENTS" '"warn".*stacks dev CONCURRENTS : 2 racine' "$(sync_state '[.status,.summary]')"
kill_tree "$ROOT1" "$ROOT2"

# 7. Superviseur mort : racine reparentée à PID 1, seule → MORT, pas CONCURRENTS
( spawn_titled "$SB/app/backend" "npm run dev" "$SB/orphan.pid" & )
ORPHAN=$(wait_pid "$SB/orphan.pid")
assert_contains "sonde : précondition — le processus détaché est reparenté à PID 1" "^ *1$" "$(ps -o ppid= -p "$ORPHAN")"
run_sync
assert_contains "sonde : racine orpheline → warn superviseur MORT" '"warn".*superviseur dev MORT' "$(sync_state '[.status,.summary]')"
assert_not_contains "sonde : orpheline seule → pas de CONCURRENTS" "CONCURRENTS" "$(sync_state '.summary')"

# 8. Orpheline + stack relancé à côté → les deux alertes
spawn_titled "$SB/app/backend" "npm run dev" "$SB/root3.pid" "npm run dev:watch" &
ROOT3=$(wait_pid "$SB/root3.pid")
run_sync
assert_contains "sonde : orpheline + stack relancé → CONCURRENTS (1 supervisée, 1 orpheline)" \
  "superviseur dev MORT.*CONCURRENTS : 1 racine(s) supervisée(s).*et 1 orpheline" "$(sync_state '.summary')"
kill_tree "$ORPHAN" "$ROOT3"
run_sync
assert_contains "sonde : faux stacks arrêtés → ok" '"ok"' "$(sync_state '.status')"

# 9. Crash dump du stack : signalé à chaque tick tant qu'il a moins de 24 h, puis plus
touch "$SB/crash/_usr_bin_node.1000.crash" "$SB/crash/_usr_bin_python3.1000.crash"
run_sync
assert_contains "sonde : dump node frais → warn crash dump" '"warn".*_usr_bin_node.1000.crash' "$(sync_state '[.status,.summary]')"
assert_not_contains "sonde : dump hors stack (python) ignoré" "python3" "$(sync_state '.summary')"
run_sync
assert_contains "sonde : dump encore frais au tick suivant → toujours warn (série 2, pas effacé)" '"warn",2' "$(sync_state '[.status,.streak]')"
touch -d '25 hours ago' "$SB/crash/_usr_bin_node.1000.crash"
run_sync
assert_contains "sonde : dump de plus de 24 h → ok" '"ok"' "$(sync_state '.status')"

# 9b. Imputation par ProcCwd : le nom « _usr_bin_node » ne dit pas quel node a crashé. Un
#     jest de worktree (2026-10-24, 57 ticks en alerte) ne doit plus passer pour le stack.
dump() { printf 'ProblemType: Crash\nProcCmdline: node x\nProcCwd: %s\nSignal: 6\n' "$2" > "$SB/crash/$1"; }
dump _usr_bin_node.1001.crash "$SB/app/.claude/worktrees/wt/backend"
dump _usr_bin_node.1002.crash "/home/ailleurs/worktree/backend"
run_sync
assert_contains "sonde : dumps d'un worktree imbriqué et d'un autre checkout → ok" '"ok"' "$(sync_state '.status')"
assert_contains "sonde : dumps hors checkout journalisés, pas tus" "non imputés au stack.*1001.*1002" "$(cat "$SB/out")"
dump _usr_bin_node.1003.crash "$SB/app/backend"
run_sync
assert_contains "sonde : dump dont ProcCwd est le backend du checkout → warn" '"warn".*1003' "$(sync_state '[.status,.summary]')"
assert_not_contains "sonde : seul le dump du checkout est imputé" "1001\|1002" "$(sync_state '.summary')"
rm -f "$SB/crash/"*

# 9c. Stack dev d'un worktree imbriqué (.claude/worktrees) : autre checkout, autre dist
mkdir -p "$SB/app/.claude/worktrees/wt/backend"
spawn_titled "$SB/app/backend" "npm run dev" "$SB/root4.pid" &
ROOT4=$(wait_pid "$SB/root4.pid")
spawn_titled "$SB/app/.claude/worktrees/wt/backend" "npm run dev" "$SB/root5.pid" &
ROOT5=$(wait_pid "$SB/root5.pid")
run_sync
assert_contains "sonde : stack d'un worktree imbriqué à côté du stack servi → ok (pas CONCURRENTS)" '"ok"' "$(sync_state '.status')"
kill_tree "$ROOT5"

# 9d–9h. Supervision systemd (unit automecanik-dev.service), stack servi = ROOT4.
OWN_CG=$(sed -n 's/^0:://p' "/proc/$ROOT4/cgroup")
unit_state() { printf 'LoadState=loaded\nActiveState=%s\nSubState=%s\nControlGroup=%s\n' "$1" "$2" "$3" > "$SB/unit-state"; }
unit_state active running "$OWN_CG"
run_sync
assert_contains "sonde : stack dans le cgroup du service actif → ok" '"ok"' "$(sync_state '.status')"
unit_state active running "/user.slice/autre.service"
run_sync
assert_contains "sonde : unit installée, stack lancé hors du service → warn" '"warn".*stack DEV hors du service.*'"$ROOT4" "$(sync_state '[.status,.summary]')"
unit_state failed failed "$OWN_CG"
run_sync
assert_contains "sonde : service en échec → warn" '"warn".*en échec' "$(sync_state '[.status,.summary]')"
unit_state activating auto-restart "$OWN_CG"
run_sync
assert_contains "sonde : service en attente de redémarrage → warn" '"warn".*attente de redémarrage' "$(sync_state '[.status,.summary]')"
unit_state active running "$OWN_CG"
printf 'DEV_APP_CRASH count=1 exit=1 restart_in=2s\nautomecanik-dev.service: Scheduled restart job, restart counter is at 1.\n' > "$SB/unit-journal"
run_sync
assert_contains "sonde : crashs récupérés dans le journal → warn (relancés mais pas tus)" \
  "1 crash(s) de l'app relancé(s).*1 redémarrage(s) du stack" "$(sync_state '.summary')"
rm -f "$SB/unit-journal"
touch "$SB/unit-fail"
run_sync
assert_contains "sonde : état du service illisible → warn, pas un ok" '"warn".*illisible' "$(sync_state '[.status,.summary]')"
rm -f "$SB/unit-fail" "$SB/unit-state"
kill_tree "$ROOT4"
run_sync
assert_contains "sonde : unit non installée, rien qui tourne → ok" '"ok"' "$(sync_state '.status')"

# Sous-modules (axe git). Le writer seo-projection et le moteur de diagnostic lisent le wiki
# DEPUIS le sous-module de ce checkout ; le pin committé sur main en est l'unique autorité.
# `git merge --ff-only` déplace le pin sans toucher au sous-module : sans alignement, le
# contenu restait périmé et le tick suivant voyait le pin « modifié » → abort en boucle.
sb_git() { git -c user.name=test -c user.email=test@example.invalid -c protocol.file.allow=always "$@"; }
SM=content/wiki
git init -q --bare "$SB/wiki.git"
git clone -q "$SB/wiki.git" "$SB/wiki" 2>/dev/null
( cd "$SB/wiki" && git checkout -q -B main && echo v1 > export.json && git add -A && commit_sb "wiki v1" && git push -q origin main )
# Publie un commit wiki, puis épingle le sous-module dessus en amont (= PR de bump fusionnée).
bump_pin() {
  ( cd "$SB/wiki" && echo "$1" > export.json && git add -A && commit_sb "wiki $1" && git push -q origin main )
  ( cd "$SB/up" && sb_git submodule update -q --remote -- "$SM" && git add "$SM" && commit_sb "pin wiki $1" && git push -q origin main )
}
pin_sha()  { git -C "$SB/app" ls-tree HEAD -- "$SM" | awk '{print $3}'; }
head_sha() { git -C "$SB/app/$SM" rev-parse HEAD 2>/dev/null; }

# 10. Sous-module introduit en amont → initialisé sur son pin au même tick
#     (le même commit répare le build cassé au cas 3 : les cas suivants passent par le ff)
( cd "$SB/up" && printf '{"name":"sandbox","private":true,"scripts":{"build":"true"}}\n' > package.json \
  && sb_git submodule add -q -b main "$SB/wiki.git" "$SM" && git add -A && commit_sb "ajout sous-module wiki" && git push -q origin main )
run_sync; EXIT=$?
assert_exit "sous-module : introduit en amont → tick au bout (exit 0)" "0" "$EXIT"
assert_contains "sous-module : introduit en amont → initialisé sur le pin" "^$(pin_sha)$" "$(head_sha)"
assert_contains "sous-module : initialisation sans alerte → ok" '"ok"' "$(sync_state '.status')"

# 11. Pin déplacé en amont → sous-module aligné au même tick, contenu du pin servi
bump_pin v2
run_sync; EXIT=$?
assert_exit "sous-module : pin déplacé → tick au bout (exit 0)" "0" "$EXIT"
assert_contains "sous-module : pin déplacé → aligné au même tick" "^$(pin_sha)$" "$(head_sha)"
assert_contains "sous-module : le contenu lu est celui du pin" "^v2$" "$(cat "$SB/app/$SM/export.json")"
assert_contains "sous-module : alignement journalisé" "sous-module $SM aligné sur le pin" "$(cat "$SB/out")"
assert_contains "sous-module : alignement sans alerte → ok" '"ok"' "$(sync_state '.status')"

# 12. Sous-module resté en retard (tick précédent en échec) → rattrapé au no-op suivant,
#     sans abort « working tree sale » (le pin modifié n'est pas du travail local)
git -C "$SB/app/$SM" checkout -q HEAD~1
run_sync; EXIT=$?
assert_exit "sous-module en retard sur le pin → pas d'abort working tree sale (exit 0)" "0" "$EXIT"
assert_contains "sous-module en retard → rattrapé au tick no-op" "^$(pin_sha)$" "$(head_sha)"

# 13. Contenu modifié dans le sous-module + pin déplacé → le code est synchronisé, le
#     sous-module n'est pas touché (jamais de perte de travail), alerte à chaque tick
echo local > "$SB/app/$SM/export.json"
bump_pin v3
run_sync; EXIT=$?
assert_exit "sous-module modifié localement → le tick va au bout (exit 0)" "0" "$EXIT"
assert_contains "sous-module modifié localement → le code est quand même synchronisé" \
  "^$(git -C "$SB/up" rev-parse HEAD)$" "$(git -C "$SB/app" rev-parse HEAD)"
assert_contains "sous-module modifié localement → warn « contenu modifié localement »" \
  '"warn".*sous-module content/wiki : contenu modifié localement' "$(sync_state '[.status,.summary]')"
assert_contains "sous-module modifié localement → modification conservée" "^local$" "$(cat "$SB/app/$SM/export.json")"
git -C "$SB/app/$SM" checkout -q -- export.json
run_sync
assert_contains "sous-module rendu propre → aligné au tick suivant" "^$(pin_sha)$" "$(head_sha)"
assert_contains "sous-module rendu propre → ok" '"ok"' "$(sync_state '.status')"

# 14. HEAD du sous-module sur un commit non publié → jamais déplacé, alerte
( cd "$SB/app/$SM" && echo wip > wip.md && git add wip.md && commit_sb "travail local" )
LOCAL_SHA=$(head_sha)
run_sync
assert_contains "sous-module sur un commit non publié → warn « non publié »" \
  '"warn".*sous-module content/wiki : HEAD .* non publié' "$(sync_state '[.status,.summary]')"
assert_contains "sous-module sur un commit non publié → HEAD conservé" "^$LOCAL_SHA$" "$(head_sha)"
git -C "$SB/app/$SM" checkout -q "$(pin_sha)"

# 15. Dépôt wiki injoignable + pin déplacé → alerte, sous-module inchangé ; rattrapé ensuite
PREV_SHA=$(head_sha)
bump_pin v4
mv "$SB/wiki.git" "$SB/wiki.git.off"
run_sync; EXIT=$?
assert_exit "dépôt wiki injoignable → le tick va au bout (exit 0)" "0" "$EXIT"
assert_contains "dépôt wiki injoignable → warn « fetch échoué »" \
  '"warn".*sous-module content/wiki : fetch échoué' "$(sync_state '[.status,.summary]')"
assert_contains "dépôt wiki injoignable → sous-module inchangé" "^$PREV_SHA$" "$(head_sha)"
mv "$SB/wiki.git.off" "$SB/wiki.git"
run_sync
assert_contains "dépôt wiki de retour → aligné au tick suivant" "^$(pin_sha)$" "$(head_sha)"
assert_contains "dépôt wiki de retour → ok" '"ok"' "$(sync_state '.status')"

# Cache npm hors ligne des missions Hermes d'écriture : rechargé quand le lockfile de HEAD
# n'a pas encore été chargé (2026-10-28 : mission en échec ENOTCACHED après un bump de
# dépendance). Faux script de rechargement : note ses appels ; $SB/warm-mode le fait
# échouer (fail) ou refuser comme pendant une mission (busy).
HSTAMP="$SB/state/hermes-npm-cache.lock-sha256"
assert_contains "cache Hermes : machine sans Hermes (cas 1 à 15) → aucune empreinte" "^absente$" \
  "$([ -e "$HSTAMP" ] && echo présente || echo absente)"
cat > "$SB/fake/warm" <<EOF
#!/bin/sh
echo "\$1" >> "$SB/warm-calls"
case "\$(cat "$SB/warm-mode" 2>/dev/null)" in
  fail) echo "NOT OK: online install failed" >&2; exit 1 ;;
  busy) echo "refused: mission active" >&2; exit 1 ;;
esac
mkdir -p "$SB/hcache/_cacache"
echo "OK npm cache warm for \$1"
EOF
SB_WARM="$SB/fake/warm" SB_HCACHE="$SB/hcache"
LOCK_SHA=$(git -C "$SB/app" show HEAD:package-lock.json | sha256sum | cut -d' ' -f1)
warm_calls() { cat "$SB/warm-calls" 2>/dev/null | wc -l | tr -d ' '; }

# 16. Lockfile jamais chargé, tick no-op → rechargé sur le commit de HEAD, empreinte posée
run_sync; EXIT=$?
assert_exit "cache Hermes : premier tick → tick au bout (exit 0)" "0" "$EXIT"
assert_contains "cache Hermes : rechargé sur le commit exact de HEAD" "^$(git -C "$SB/app" rev-parse HEAD)$" "$(cat "$SB/warm-calls" 2>/dev/null)"
assert_contains "cache Hermes : empreinte du lockfile posée" "^$LOCK_SHA$" "$(cat "$HSTAMP" 2>/dev/null)"
assert_contains "cache Hermes : rechargement réussi → ok" '"ok"' "$(sync_state '.status')"

# 17. Même lockfile → pas de nouveau rechargement
run_sync
assert_contains "cache Hermes : lockfile déjà chargé → pas de rechargement" "^1$" "$(warm_calls)"

# 18. Lockfile non chargé sur le chemin de synchro → rechargé après la santé, même tick
echo stale > "$HSTAMP"
( cd "$SB/up" && echo x > hermes-trigger.txt && git add -A && commit_sb "commit amont" && git push -q origin main )
run_sync
assert_contains "cache Hermes : chemin de synchro → rechargé sur le nouveau HEAD" \
  "^$(git -C "$SB/up" rev-parse HEAD)$" "$(tail -n 1 "$SB/warm-calls" 2>/dev/null)"
assert_contains "cache Hermes : chemin de synchro → rechargé après la santé de DEV" \
  "DEV:3000 sain.*cache npm Hermes rechargé" "$(tr '\n' ' ' < "$SB/out")"

# 19. Rechargement en échec → warn, puis pas de nouvel essai avant 1 h, toujours signalé
echo stale > "$HSTAMP"
echo fail > "$SB/warm-mode"
run_sync; EXIT=$?
assert_exit "cache Hermes : rechargement en échec → tick au bout (alert-only, exit 0)" "0" "$EXIT"
assert_contains "cache Hermes : rechargement en échec → warn" '"warn".*cache npm Hermes : rechargement échoué' "$(sync_state '[.status,.summary]')"
assert_contains "cache Hermes : sortie du script remontée dans le log" "NOT OK: online install failed" "$(cat "$SB/err")"
run_sync
assert_contains "cache Hermes : échec il y a moins d'1 h → pas de nouvel essai" "^3$" "$(warm_calls)"
assert_contains "cache Hermes : échec il y a moins d'1 h → toujours signalé" '"warn".*moins d.1 h' "$(sync_state '[.status,.summary]')"

# 20. Mission en cours (verrou du contrôleur pris) → pas d'alerte, nouvel essai au tick suivant
touch -d '2 hours ago' "$HSTAMP.failed"
echo busy > "$SB/warm-mode"
run_sync
assert_contains "cache Hermes : mission en cours → ok, pas d'alerte" '"ok"' "$(sync_state '.status')"
assert_contains "cache Hermes : mission en cours → rechargement reporté" "mission en cours" "$(cat "$SB/out")"
rm -f "$SB/warm-mode"
run_sync
assert_contains "cache Hermes : mission terminée → rechargé au tick suivant" "^$LOCK_SHA$" "$(cat "$HSTAMP" 2>/dev/null)"
assert_contains "cache Hermes : succès → marque d'échec effacée" "^absente$" \
  "$([ -e "$HSTAMP.failed" ] && echo présente || echo absente)"

# 21. Cache effacé → rechargé même si le lockfile est déjà chargé
rm -rf "$SB/hcache/_cacache"
run_sync
assert_contains "cache Hermes : cache effacé → rechargé" "^6$" "$(warm_calls)"

# 22. Script de rechargement introuvable alors que le cache est à recharger → warn
echo stale > "$HSTAMP"
SB_WARM="$SB/absent-warm"
run_sync
assert_contains "cache Hermes : script introuvable → warn" '"warn".*introuvable' "$(sync_state '[.status,.summary]')"
unset SB_WARM SB_HCACHE

# npm ci de la synchro et stack DEV (incident 2026-11-15 : `npm ci` dans le checkout servi,
# stack en marche → recompilation sur un node_modules vide, 5 sorties sur stock_dto_1).
# Vrai `npm ci`, hors ligne, sur un lockfile écrit à la main ; postinstall et build notent
# leur passage dans $SB/order, à la suite des stop/start du faux systemctl.
export npm_config_offline=true npm_config_audit=false npm_config_fund=false \
  npm_config_update_notifier=false npm_config_cache="$SB/npm-cache"
lock_commit() { # $1 version, [$2 fragment JSON de dépendances]
  ( cd "$SB/up" \
    && printf '{"name":"sandbox","version":"%s","private":true%s,"scripts":{"build":"echo build >> %s/order; :","postinstall":"echo ci >> %s/order"}}\n' "$1" "${2:-}" "$SB" "$SB" > package.json \
    && printf '{"name":"sandbox","version":"%s","lockfileVersion":3,"requires":true,"packages":{"":{"name":"sandbox","version":"%s"}}}\n' "$1" "$1" > package-lock.json \
    && git add -A && commit_sb "lockfile $1" && git push -q origin main )
}
order() { tr '\n' ' ' < "$SB/order" 2>/dev/null; }
dist_mtime() { stat -c %Y "$SB/app/backend/dist/main.js" 2>/dev/null || echo 0; }

# 23. Lockfile modifié, unit active → stack arrêté avant npm ci, relancé après le build
unit_state active running "/user.slice/automecanik-dev.service"
rm -f "$SB/order"; touch -d '1 hour ago' "$SB/app/backend/dist/main.js"; DIST_BEFORE=$(dist_mtime)
lock_commit 1.0.1
run_sync; EXIT=$?
assert_exit "npm ci : unit active → tick au bout (exit 0)" "0" "$EXIT"
assert_contains "npm ci : unit active → arrêt, npm ci, build, relance, dans cet ordre" "^stop ci build start $" "$(order)"
assert_contains "npm ci : relance journalisée" "relancé après npm ci" "$(cat "$SB/out")"
assert_contains "npm ci : unit relancée → issue ok" '"ok"' "$(sync_state '.status')"
assert_contains "npm ci : unit relancée → backend/dist/main.js non touché" "^$DIST_BEFORE$" "$(dist_mtime)"

# 24. npm ci en échec, unit active → abort, et l'unit est quand même relancée (piège EXIT)
rm -f "$SB/order"
lock_commit 1.0.2 ',"dependencies":{"absent-pkg-sandbox":"1.0.0"}'
run_sync; EXIT=$?
assert_exit "npm ci en échec : abort (exit 1)" "1" "$EXIT"
assert_contains "npm ci en échec : unit relancée malgré l'abort, sans build" "^stop start $" "$(order)"
assert_contains "npm ci en échec : issue error" '"error".*npm ci échoué' "$(sync_state '[.status,.summary]')"

# 25. Arrêt de l'unit refusé → abort AVANT npm ci (le stack ne recompile pas sur un node_modules vide)
rm -f "$SB/order"; touch "$SB/unit-stop-fail"
lock_commit 1.0.3
run_sync; EXIT=$?
assert_exit "arrêt de l'unit refusé : abort (exit 1)" "1" "$EXIT"
assert_contains "arrêt de l'unit refusé : ni npm ci ni build ni relance" "^stop $" "$(order)"
assert_contains "arrêt de l'unit refusé : issue error" '"error".*npm ci non lancé' "$(sync_state '[.status,.summary]')"
rm -f "$SB/unit-stop-fail"

# 26. Lockfile modifié, unit non installée (stack de terminal) → npm ci sans stop ni start
rm -f "$SB/order" "$SB/unit-state"
lock_commit 1.0.4
run_sync; EXIT=$?
assert_exit "npm ci sans unit : tick au bout (exit 0)" "0" "$EXIT"
assert_contains "npm ci sans unit : ni stop ni start" "^ci build $" "$(order)"
assert_contains "npm ci sans unit : arrêt non tenté, journalisé" "inactif ou non installé" "$(cat "$SB/out")"
assert_contains "npm ci sans unit : backend/dist/main.js touché (relance par nodemon)" "^1$" \
  "$([ "$(dist_mtime)" -gt "$DIST_BEFORE" ] && echo 1 || echo 0)"
unset npm_config_offline npm_config_audit npm_config_fund npm_config_update_notifier npm_config_cache

rm -rf "$SB"

# backend/wait-and-start.js (dev:watch du stack DEV) : une modification de backend/.env relance
# l'app sans tuer le script — sa mort fait arrêter par run-p toute la chaîne (tsc, tsc-alias,
# nodemon). Vrai script, lancé dans un bac à sable : `ps`, `ss`, `systemctl` et `docker` y sont factices,
# sinon son nettoyage de démarrage verrait les processus de la machine. Le faux `ps` ne
# liste que $WS/ps-list : deux vrais processus du bac à sable, présentés comme des watchers.
WS=$(mktemp -d)
mkdir -p "$WS/backend/dist" "$WS/bin" "$WS/ailleurs"
cp "$REPO_ROOT/backend/wait-and-start.js" "$WS/backend/"
echo "SANDBOX=1" > "$WS/backend/.env"
printf '#!/bin/sh\ncat "%s/ps-list" 2>/dev/null\nexit 0\n' "$WS" > "$WS/bin/ps"
# Faux systemctl : état de l'unit lu dans $WS/unit-state, @SELF@ = cgroup de l'appelant
# (hérité de wait-and-start.js, comme le stack lancé par le service).
printf '#!/bin/sh\ncg=$(sed -n "s/^0:://p" /proc/self/cgroup)\nsed "s|@SELF@|$cg|" "%s/unit-state"\n' "$WS" > "$WS/bin/systemctl"
printf '#!/bin/sh\nexit 0\n' > "$WS/bin/ss"
printf '#!/bin/sh\necho "Up 1 hour"\n' > "$WS/bin/docker"
printf '#!/bin/sh\nexec node %s "$@"\n' "$(cd "$REPO_ROOT" && node -p 'require.resolve("nodemon/bin/nodemon.js")')" > "$WS/bin/nodemon"
chmod +x "$WS/bin/"*
# 2> avant < : sinon l'échec d'ouverture d'un boots.log encore absent s'affiche dans la sortie.
boots() { wc -l 2>/dev/null < "$WS/boots.log" || echo 0; }
wait_boots() { local i; for i in $(seq $(( $2 * 10 ))); do [ "$(boots)" -ge "$1" ] && return; sleep 0.1; done; }
alive() { [ -n "$(ps -o stat= -p "$1" 2>/dev/null | grep -v Z)" ] && echo vivant || echo mort; }
# stdin ouvert comme dans le terminal ; setsid : un groupe de processus à tuer d'un bloc.
mkfifo "$WS/stdin" && exec 7<>"$WS/stdin"
# Watcher « dev-compile-watch.js » de 100 s dans ce backend/ et dans un autre checkout : le
# nettoyage de démarrage ne tue que le premier (avant : kill -9 de toute la machine).
(cd "$WS/backend" && exec node -e 'setTimeout(() => {}, 120000)') &
OWN_W=$!
(cd "$WS/ailleurs" && exec node -e 'setTimeout(() => {}, 120000)') &
FOREIGN_W=$!
printf '%s 100 node scripts/ops/dev-compile-watch.js -p tsconfig.json\n' "$OWN_W" "$FOREIGN_W" > "$WS/ps-list"
# Lancé hors du service qui tient ce backend/ (terminal) : refus avant tout kill. Avant, le
# nettoyage tuait le stack du service, qui sortait en code 0 sans être relancé (2026-10-25).
# dist/main.js est encore absent : sans le refus, le script attendrait la compilation.
printf 'ActiveState=active\nWorkingDirectory=%s\nControlGroup=/user.slice/app.slice/automecanik-dev.service\n' "$WS/backend" > "$WS/unit-state"
(cd "$WS/backend" && PATH="$WS/bin:$PATH" timeout 10 node wait-and-start.js </dev/null >"$WS/out" 2>&1)
assert_exit "wait-and-start hors du service actif sur ce backend/ → refus" 1 "$?"
assert_contains "wait-and-start : motif du refus" "tourne sous automecanik-dev.service" "$(cat "$WS/out")"
assert_contains "wait-and-start : refus sans tuer le stack du service" "vivant" "$(alive "$OWN_W")"
# Stack du service : l'appelant est dans le cgroup de l'unit, le démarrage continue.
printf 'ActiveState=active\nWorkingDirectory=%s\nControlGroup=@SELF@\n' "$WS/backend" > "$WS/unit-state"
echo 'const fs = require("fs"); fs.appendFileSync(__dirname + "/../../boots.log", "boot\n"); fs.writeFileSync(__dirname + "/../../app.pid", String(process.pid)); setInterval(() => {}, 1e9);' > "$WS/backend/dist/main.js"
(cd "$WS/backend" && PATH="$WS/bin:$PATH" exec setsid node wait-and-start.js <&7 >"$WS/out" 2>&1) &
WPID=$!
wait_boots 1 30
assert_contains "wait-and-start : l'app démarre sous nodemon (bac à sable)" "^1$" "$(boots)"
assert_contains "wait-and-start : vieux watcher de CE backend/ tué au démarrage" "mort" "$(alive "$OWN_W")"
assert_contains "wait-and-start : watcher d'un autre checkout laissé en place" "vivant" "$(alive "$FOREIGN_W")"
assert_contains "wait-and-start : watcher épargné journalisé" "1 process(es) dev-compile-watch.js hors de" "$(cat "$WS/out")"
: > "$WS/ps-list"
kill "$FOREIGN_W" 2>/dev/null
wait "$OWN_W" "$FOREIGN_W" 2>/dev/null
echo "SANDBOX=2" >> "$WS/backend/.env"
wait_boots 2 15
assert_contains "wait-and-start : backend/.env modifié → l'app redémarre" "^2$" "$(boots)"
assert_contains "wait-and-start : backend/.env modifié → le script reste vivant (la chaîne dev survit)" "vivant" "$(alive "$WPID")"
# Crash contrôlé (kill -9 de l'app) : avant, nodemon attendait une modification de fichier et
# DEV:3000 restait à terre. Avec --exitcrash, wait-and-start.js relance nodemon après 2 s.
kill -9 "$(cat "$WS/app.pid")"
wait_boots 3 20
assert_contains "wait-and-start : app tuée (kill -9) → relancée sans intervention" "^3$" "$(boots)"
assert_contains "wait-and-start : crash journalisé DEV_APP_CRASH (compté par sync-dev-runtime)" "DEV_APP_CRASH count=1 exit=1" "$(cat "$WS/out")"
assert_contains "wait-and-start : après le crash, le script reste vivant" "vivant" "$(alive "$WPID")"
kill -- -"$WPID" 2>/dev/null
wait "$WPID" 2>/dev/null
exec 7>&-
rm -rf "$WS"

# scripts/ops/install-dev-service.sh : install et switch copient l'unit du checkout lancé ;
# depuis une copie (worktree), refus avant toute écriture. Copie dans un bac à sable :
# lancé depuis le checkout servi, `install` installerait réellement l'unit.
IS=$(mktemp -d)
mkdir -p "$IS/scripts/ops"
cp "$REPO_ROOT/scripts/ops/install-dev-service.sh" "$REPO_ROOT/scripts/ops/automecanik-dev.service" "$IS/scripts/ops/"
for sub in install switch; do
  XDG_CONFIG_HOME="$IS/config" bash "$IS/scripts/ops/install-dev-service.sh" "$sub" >"$IS/out" 2>&1
  assert_exit "install-dev-service $sub hors du checkout servi → refus" 1 "$?"
  assert_contains "install-dev-service $sub : motif du refus" "lancer depuis le checkout servi" "$(cat "$IS/out")"
done
assert_contains "install-dev-service : refus sans écriture d'unit" "absente" "$([ -e "$IS/config" ] && echo présente || echo absente)"
XDG_CONFIG_HOME="$IS/config" bash "$IS/scripts/ops/install-dev-service.sh" status >"$IS/out" 2>&1
assert_exit "install-dev-service status : lecture seule, exit 0" 0 "$?"
rm -rf "$IS"

# scripts/ops/dev-compile-watch.js (dev:compile du stack DEV) : UN seul processus compile et
# réécrit les @alias en chemins relatifs. Bac à sable : mini-projet TypeScript avec un alias,
# node_modules symlinké vers le repo (mêmes typescript et tsc-alias que le backend).
DW=$(mktemp -d)
mkdir -p "$DW/src/common"
# node_modules du dépôt (un worktree n'en a pas : on remonte jusqu'au checkout qui en a un).
DW_NM=""; d="$REPO_ROOT"
while [ "$d" != "/" ]; do [ -d "$d/node_modules/typescript" ] && { DW_NM="$d/node_modules"; break; }; d=$(dirname "$d"); done
[ -n "$DW_NM" ] || { FAIL=$((FAIL + 1)); FAILED_TESTS+=("dev-compile-watch : node_modules introuvable (npm ci requis)"); echo "  FAIL: dev-compile-watch : node_modules introuvable (npm ci requis)"; }
ln -s "$DW_NM" "$DW/node_modules"
cp "$REPO_ROOT/scripts/ops/dev-compile-watch.js" "$DW/"
cat > "$DW/tsconfig.json" <<'TSCONFIG'
{
  "compilerOptions": {
    "module": "commonjs",
    "target": "ES2022",
    "outDir": "./dist",
    "rootDir": "./src",
    "skipLibCheck": true,
    "types": [],
    "paths": { "@common/*": ["./src/common/*"] }
  },
  "include": ["src/**/*.ts"]
}
TSCONFIG
printf 'import { greet } from "@common/greet";\nexport const hello = greet("dev");\n' > "$DW/src/main.ts"
printf 'export const greet = (name: string) => `bonjour ${name}`;\n' > "$DW/src/common/greet.ts"
dw_wait() { local i; for i in $(seq $(( ${2:-30} * 10 ))); do grep -q "$1" "$DW/dist/main.js" 2>/dev/null && return 0; sleep 0.1; done; return 1; }
dw_residuals() { grep -rlE 'require\("@common/' --include='*.js' "$DW/dist" 2>/dev/null | wc -l; }
(cd "$DW" && exec node dev-compile-watch.js > "$DW/out" 2>&1) &
DWPID=$!
dw_wait 'require("./common/greet")' 90
assert_contains "dev-compile-watch : premier cycle, alias réécrit en relatif" 'require("./common/greet")' "$(cat "$DW/dist/main.js" 2>/dev/null)"
# Pas de second écrivain sur dist/ : le processus de compilation n'a aucun enfant.
assert_contains "dev-compile-watch : aucun second processus lancé (pas de watcher séparé)" "^0$" "$(pgrep -P "$DWPID" 2>/dev/null | wc -l)"
printf 'export const extra = "x";\n' > "$DW/src/common/extra.ts"
printf 'import { extra } from "@common/extra";\nexport const e = extra;\n' >> "$DW/src/main.ts"
dw_wait 'require("./common/extra")' 90
assert_contains "dev-compile-watch : module ajouté en cours de session, alias résolu" 'require("./common/extra")' "$(cat "$DW/dist/main.js" 2>/dev/null)"
assert_contains "dev-compile-watch : aucun @alias résiduel dans dist" "^0$" "$(dw_residuals)"
assert_contains "dev-compile-watch : le processus unique survit aux cycles" "vivant" "$(kill -0 "$DWPID" 2>/dev/null && echo vivant || echo mort)"
kill "$DWPID" 2>/dev/null
wait "$DWPID" 2>/dev/null
rm -rf "$DW"

# backend/tsconfig.json garde "incremental": true : sous `npm run dev`, un changement ne réécrit que les
# fichiers concernés. Sans lui, le premier changement après le démarrage réécrit TOUT dist/ (4 152 fichiers
# sur le backend : la tempête qui abattait tsc-alias --watch le 2026-09-11). Bac à sable qui rejoue la
# séquence de dev:compile (build + alias, puis le watcher) avec le réglage lu dans backend/tsconfig.json.
DI=$(mktemp -d)
mkdir -p "$DI/src/common"
ln -s "$DW_NM" "$DI/node_modules"
cp "$REPO_ROOT/scripts/ops/dev-compile-watch.js" "$DI/"
DI_INCR=$(jq -r '.compilerOptions.incremental // false' "$REPO_ROOT/backend/tsconfig.json")
printf '{"compilerOptions":{"incremental":%s,"module":"commonjs","target":"ES2022","outDir":"./dist","rootDir":"./src","declaration":true,"skipLibCheck":true,"types":[],"paths":{"@common/*":["./src/common/*"]}},"include":["src/**/*.ts"]}\n' "$DI_INCR" > "$DI/tsconfig.json"
printf 'import { greet } from "@common/greet";\nexport const hello = greet("dev");\n' > "$DI/src/main.ts"
printf 'export const greet = (name: string) => `bonjour ${name}`;\n' > "$DI/src/common/greet.ts"
(cd "$DI" && node node_modules/.bin/tsc --build && node node_modules/.bin/tsc-alias -p tsconfig.json) > "$DI/build.log" 2>&1
(cd "$DI" && exec node dev-compile-watch.js > "$DI/out" 2>&1) &
DIPID=$!
di_cycles() { local n; n=$(grep -c 'Watching for file changes' "$DI/out" 2>/dev/null); echo "${n:-0}"; }
di_wait() { local i; for i in $(seq 900); do [ "$(di_cycles)" -ge "$1" ] && return 0; sleep 0.1; done; return 1; }
di_wait 1
DI_MAIN0=$(stat -c %y "$DI/dist/main.js" 2>/dev/null)
sleep 1.2
echo '// commentaire' >> "$DI/src/common/greet.ts"
di_wait 2
sleep 1
assert_contains "dev-compile-watch : backend incrémental, un changement ne réécrit pas les fichiers non concernés" "^intact$" "$([ -n "$DI_MAIN0" ] && [ "$DI_MAIN0" = "$(stat -c %y "$DI/dist/main.js" 2>/dev/null)" ] && echo intact || echo réécrit)"
kill "$DIPID" 2>/dev/null
wait "$DIPID" 2>/dev/null
rm -rf "$DI"

# ============================================================
# Hook 3 : stop-claude-md-suggest.sh
# ============================================================

echo ""
echo "=== stop-claude-md-suggest.sh ==="

# Cas 1 : nominal sur branche feature → exit 0 (peut émettre ou non selon count fix)
bash scripts/claude-hooks/stop-claude-md-suggest.sh > /tmp/h3-out 2> /tmp/h3-err
assert_exit "stop-claude-md-suggest nominal → exit 0" "0" "$?"

# Cas 2 : rollback CLAUDE_HOOKS_DISABLE=1
CLAUDE_HOOKS_DISABLE=1 bash scripts/claude-hooks/stop-claude-md-suggest.sh > /tmp/h3b-out 2> /tmp/h3b-err
assert_exit "stop-claude-md-suggest CLAUDE_HOOKS_DISABLE=1 → exit 0" "0" "$?"
if [ ! -s /tmp/h3b-out ] && [ ! -s /tmp/h3b-err ]; then
  PASS=$((PASS+1))
  echo "  PASS: stop-claude-md-suggest CLAUDE_HOOKS_DISABLE=1 → silent"
else
  FAIL=$((FAIL+1))
  FAILED_TESTS+=("stop-claude-md-suggest should emit nothing when disabled")
  echo "  FAIL: stop-claude-md-suggest disabled should emit nothing"
fi

# Cas 3 : sur branche 'main' simulée (HEAD detached) → exit 0 (skip)
ORIG_HEAD=$(git rev-parse HEAD)
git checkout --detach >/dev/null 2>&1
bash scripts/claude-hooks/stop-claude-md-suggest.sh > /tmp/h3c-out 2> /tmp/h3c-err
RC=$?
git checkout - >/dev/null 2>&1
assert_exit "stop-claude-md-suggest detached HEAD → exit 0 skip" "0" "$RC"

# ============================================================
# Validator : validate-top-priorities.sh
# ============================================================

echo ""
echo "=== validate-top-priorities.sh ==="

bash scripts/governance/validate-top-priorities.sh .claude/top-priorities.md > /tmp/v1-out 2>&1
assert_exit "validate-top-priorities nominal → exit 0" "0" "$?"

# Cas 2 : fichier inexistant
bash scripts/governance/validate-top-priorities.sh /tmp/nonexistent.md > /tmp/v2-out 2>&1
assert_exit "validate-top-priorities missing file → exit 1" "1" "$?"

# Cas 3 : sur-dépassement borne TOP (créer fichier temporaire)
cat > /tmp/top-bloat.md <<'EOF'
## TOP
- a
- b
- c
- d
- e
- f
- g

## DO_NOT_START
- x

## ACTIVE_INCIDENTS
- y

## STRUCTURAL_CONSTRAINTS
- z
EOF
bash scripts/governance/validate-top-priorities.sh /tmp/top-bloat.md > /tmp/v3-out 2>&1
assert_exit "validate-top-priorities TOP>5 → exit 1" "1" "$?"
assert_contains "validate-top-priorities flags TOP overflow" "TOP a 7" "$(cat /tmp/v3-out)"

# ============================================================
# Guard : pretool-bash-guard.sh — Guard 6 (tag v* = PROD deploy trigger)
# ============================================================

echo ""
echo "=== pretool-bash-guard.sh (Guard 6 tag PROD) ==="

run_bash_guard() {
  echo "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"$1\"}}" | bash scripts/claude-hooks/pretool-bash-guard.sh >/dev/null 2>&1
  echo $?
}

# BLOCK : créations/pushes de tag v* (déclencheur deploy PROD)
assert_exit "bash-guard: git tag v1.2.3 → BLOCK"           "2" "$(run_bash_guard 'git tag v1.2.3')"
assert_exit "bash-guard: git tag -a v1.2.3 -m rel → BLOCK" "2" "$(run_bash_guard 'git tag -a v1.2.3 -m rel')"
assert_exit "bash-guard: git tag -s v2.0.0 → BLOCK"        "2" "$(run_bash_guard 'git tag -s v2.0.0')"
assert_exit "bash-guard: git push origin v1.2.3 → BLOCK"   "2" "$(run_bash_guard 'git push origin v1.2.3')"
assert_exit "bash-guard: git push --tags → BLOCK"          "2" "$(run_bash_guard 'git push --tags')"
# ALLOW : pas de faux positif sur les usages git courants
assert_exit "bash-guard: git tag (list) → allow"           "0" "$(run_bash_guard 'git tag')"
assert_exit "bash-guard: push feature branch → allow"      "0" "$(run_bash_guard 'git push origin feat/foo')"
assert_exit "bash-guard: git status → allow"               "0" "$(run_bash_guard 'git status')"
# BLOCK : autres moyens de créer un tag v* ou de lancer un déploiement PROD
assert_exit "bash-guard: tag au format réel → BLOCK"             "2" "$(run_bash_guard 'git tag v2026.11.13-r1-conseil-links-ce3ab80 ce3ab80')"
assert_exit "bash-guard: gh release create v* → BLOCK"           "2" "$(run_bash_guard 'gh release create v2026.11.13-x --target main')"
assert_exit "bash-guard: gh api création de refs/tags/v* → BLOCK" "2" "$(run_bash_guard 'gh api repos/o/r/git/refs -f ref=refs/tags/v1.2.3 -f sha=abc')"
assert_exit "bash-guard: gh workflow run release-prod.yml → BLOCK" "2" "$(run_bash_guard 'gh workflow run release-prod.yml --ref v1.2.3')"
assert_exit "bash-guard: gh workflow run deploy-prod.yml → BLOCK"  "2" "$(run_bash_guard 'gh workflow run deploy-prod.yml --ref v1.2.3')"
assert_exit "bash-guard: gh workflow enable deploy-prod.yml → BLOCK" "2" "$(run_bash_guard 'gh workflow enable deploy-prod.yml -R o/r')"
assert_exit "bash-guard: gh workflow run par nom affiché → BLOCK" "2" "$(run_bash_guard 'gh workflow run Release PROD --ref v1.2.3')"
assert_exit "bash-guard: gh api dispatches release-prod → BLOCK" "2" "$(run_bash_guard 'gh api -X POST repos/o/r/actions/workflows/release-prod.yml/dispatches -f ref=v1.2.3')"
assert_exit "bash-guard: gh api enable deploy-prod → BLOCK"      "2" "$(run_bash_guard 'gh api -X PUT repos/o/r/actions/workflows/deploy-prod.yml/enable')"
# BLOCK : le déclencheur est tags: v*, pas seulement vX.Y.Z
assert_exit "bash-guard: git tag vX (sans chiffre) → BLOCK"      "2" "$(run_bash_guard 'git tag vfoo abc123')"
assert_exit "bash-guard: git push origin vX → BLOCK"             "2" "$(run_bash_guard 'git push origin vfoo')"
assert_exit "bash-guard: git push refspec refs/tags/ → BLOCK"    "2" "$(run_bash_guard 'git push origin HEAD:refs/tags/vfoo')"
assert_exit "bash-guard: git push --follow-tags → BLOCK"         "2" "$(run_bash_guard 'git push --follow-tags origin fix/x')"
assert_exit "bash-guard: gh release create (tout) → BLOCK"       "2" "$(run_bash_guard 'gh release create vfoo')"
assert_exit "bash-guard: gh api releases en écriture → BLOCK"    "2" "$(run_bash_guard 'gh api repos/o/r/releases -f tag_name=vfoo')"
assert_exit "bash-guard: gh api git/refs --input → BLOCK"        "2" "$(run_bash_guard 'gh api repos/o/r/git/refs --input ref.json')"
assert_exit "bash-guard: gh workflow run casse libre → BLOCK"    "2" "$(run_bash_guard 'gh workflow run release-PROD.yml')"
assert_exit "bash-guard: gh workflow run par id → BLOCK"         "2" "$(run_bash_guard 'gh workflow run 417610500 --ref vfoo')"
assert_exit "bash-guard: gh api dispatches par id → BLOCK"       "2" "$(run_bash_guard 'gh api -X POST repos/o/r/actions/workflows/224452325/dispatches -f ref=vfoo')"
# ALLOW : lectures des tags et refs, branches contenant « v »
assert_exit "bash-guard: git tag -l 'v2026*' → allow"            "0" "$(run_bash_guard "git tag -l 'v2026*'")"
assert_exit "bash-guard: git tag --contains sha → allow"         "0" "$(run_bash_guard 'git tag --contains abc123')"
assert_exit "bash-guard: push branche fix/vlevel-x → allow"      "0" "$(run_bash_guard 'git push -u origin fix/vlevel-x')"
assert_exit "bash-guard: gh api lecture git/refs/tags → allow"   "0" "$(run_bash_guard 'gh api repos/o/r/git/refs/tags --jq .[].ref')"
assert_exit "bash-guard: gh release view → allow"                "0" "$(run_bash_guard 'gh release view v1.2.3')"
assert_exit "bash-guard: push branche puis gh pr view → allow"   "0" "$(run_bash_guard 'git push -u origin fix/x && gh pr view 12')"
assert_exit "bash-guard: git tag -l puis echo v → allow"         "0" "$(run_bash_guard 'git tag -l | grep -c v; echo vu')"
assert_exit "bash-guard: push branche ; git tag vfoo → BLOCK"    "2" "$(run_bash_guard 'git push origin fix/x; git tag vfoo')"
# ALLOW : lectures des workflows PROD
assert_exit "bash-guard: gh run list --workflow release-prod.yml → allow" "0" "$(run_bash_guard 'gh run list --workflow release-prod.yml -L 1')"
assert_exit "bash-guard: gh workflow view release-prod.yml → allow"      "0" "$(run_bash_guard 'gh workflow view release-prod.yml')"
assert_exit "bash-guard: gh api .state deploy-prod → allow"              "0" "$(run_bash_guard 'gh api repos/o/r/actions/workflows/deploy-prod.yml --jq .state')"
assert_exit "bash-guard: gh release list → allow"                        "0" "$(run_bash_guard 'gh release list')"
# Mots shell (guillemets, séparateurs, sauts de ligne) : enveloppe construite par jq,
# pour qu'un guillemet de la commande ne la rende pas illisible (BLOCK pour une autre raison).
run_bash_guard_cmd() {
  jq -nc --arg c "$1" '{tool_name:"Bash",tool_input:{command:$c}}' \
    | bash scripts/claude-hooks/pretool-bash-guard.sh >/dev/null 2>&1
  echo $?
}
assert_exit "bash-guard: --list dans un message → BLOCK"          "2" "$(run_bash_guard_cmd 'git tag -a vfoo -m "use --list here"')"
assert_exit "bash-guard: ; entre guillemets → BLOCK"              "2" "$(run_bash_guard_cmd 'git tag -m "a;b" vfoo')"
assert_exit "bash-guard: git -C dir tag vX → BLOCK"               "2" "$(run_bash_guard_cmd 'git -C /tmp/x tag vfoo')"
assert_exit "bash-guard: git tag en sous-shell → BLOCK"           "2" "$(run_bash_guard_cmd '(git tag vfoo)')"
assert_exit "bash-guard: push +vX → BLOCK"                        "2" "$(run_bash_guard_cmd 'git push origin +vfoo')"
assert_exit "bash-guard: push \"vX\" → BLOCK"                     "2" "$(run_bash_guard_cmd 'git push origin "vfoo"')"
assert_exit "bash-guard: push HEAD:vX → BLOCK"                    "2" "$(run_bash_guard_cmd 'git push origin HEAD:vfoo')"
assert_exit "bash-guard: push tag vX → BLOCK"                     "2" "$(run_bash_guard_cmd 'git push origin tag vfoo')"
assert_exit "bash-guard: push --mirror → BLOCK"                   "2" "$(run_bash_guard_cmd 'git push --mirror origin')"
assert_exit "bash-guard: push branche, saut de ligne, tag → BLOCK" "2" "$(run_bash_guard_cmd $'git push origin fix/x\ngit tag vfoo')"
assert_exit "bash-guard: gh api -fref= attaché → BLOCK"           "2" "$(run_bash_guard_cmd 'gh api repos/o/r/git/refs -fref=refs/tags/vfoo -fsha=abc')"
assert_exit "bash-guard: gh api --method=POST releases → BLOCK"   "2" "$(run_bash_guard_cmd 'gh api --method=POST repos/o/r/releases')"
assert_exit "bash-guard: gh api -XPOST git/refs → BLOCK"          "2" "$(run_bash_guard_cmd 'gh api -XPOST repos/o/r/git/refs')"
assert_exit "bash-guard: gh api graphql createRef → BLOCK"        "2" "$(run_bash_guard_cmd 'gh api graphql -f query="mutation{createRef(input:{}){clientMutationId}}"')"
assert_exit "bash-guard: gh release edit → BLOCK"                 "2" "$(run_bash_guard_cmd 'gh release edit vfoo --draft=false')"
assert_exit "bash-guard: guillemet non fermé → BLOCK"             "2" "$(run_bash_guard_cmd 'git push origin "fix/x')"
assert_exit "bash-guard: gh api -X GET avec -f → allow"           "0" "$(run_bash_guard_cmd 'gh api -X GET repos/o/r/git/refs/tags -f per_page=100')"
assert_exit "bash-guard: git tag -n -l \"v2026*\" → allow"        "0" "$(run_bash_guard_cmd 'git tag -n -l "v2026*"')"
assert_exit "bash-guard: heredoc de message (apostrophe) → allow" "0" "$(run_bash_guard_cmd $'git commit -F - <<\'EOF\'\nl\'owner relit gh api\nEOF')"
# Analyseur prod-trigger-check.py : here-documents lus dans le flux des mots, valeurs
# d'options, mots réanalysés, échec fermé.
assert_exit "bash-guard: faux marqueur \"<<EOF\" puis tag → BLOCK"  "2" "$(run_bash_guard_cmd $'echo "<<EOF"\ngit tag vfoo')"
assert_exit "bash-guard: here-document non terminé → BLOCK"        "2" "$(run_bash_guard_cmd $'git commit -F - <<EOF\nmsg push')"
assert_exit "bash-guard: -m -l (valeur, pas un mode) → BLOCK"      "2" "$(run_bash_guard_cmd 'git tag -m -l vfoo')"
assert_exit "bash-guard: bash -c 'git tag vX' → BLOCK"             "2" "$(run_bash_guard_cmd "bash -c 'git tag vfoo'")"
assert_exit "bash-guard: \"\$(git tag vX)\" → BLOCK"               "2" "$(run_bash_guard_cmd 'echo "$(git tag vfoo)"')"
assert_exit "bash-guard: bash <<< 'git tag vX' → BLOCK"            "2" "$(run_bash_guard_cmd "bash <<< 'git tag vfoo'")"
assert_exit "bash-guard: tag après heredoc terminé → BLOCK"        "2" "$(run_bash_guard_cmd $'cat <<EOF\ntexte\nEOF\ngit tag vfoo')"
assert_exit "bash-guard: commentaire # git tag vX → allow"         "0" "$(run_bash_guard_cmd $'git status # puis git tag vfoo')"
assert_exit "bash-guard: push branche 2>&1 → allow"                "0" "$(run_bash_guard_cmd 'git push -u origin fix/x 2>&1 | tail -3')"
assert_exit "bash-guard: git tag --contains vX → allow"            "0" "$(run_bash_guard_cmd 'git tag --contains vfoo')"
assert_exit "bash-guard: git tag -n5 vX* (liste) → allow"          "0" "$(run_bash_guard_cmd 'git tag -n5 "vfoo*"')"
assert_exit "bash-guard: bash -c, tag puis guillemet ouvert → BLOCK" "2" "$(run_bash_guard_cmd $'bash -c "git tag vfoo\necho \'x"')"
assert_exit "bash-guard: << dans \$((…)) puis tag → BLOCK"        "2" "$(run_bash_guard_cmd $'echo $((1<<2))\ngit tag vfoo\n2')"
assert_exit "bash-guard: here-document passé à bash → BLOCK"       "2" "$(run_bash_guard_cmd $'bash <<EOF\ngit tag vfoo\nEOF')"
assert_exit "bash-guard: here-document passé à bash par un pipe → BLOCK" "2" "$(run_bash_guard_cmd $'cat <<EOF | bash\ngit tag vfoo\nEOF')"
assert_exit "bash-guard: here-document de message puis push → allow" "0" "$(run_bash_guard_cmd $'cat <<EOF > m.txt\nle tag de release reste a l\'owner\nEOF\ngit push -u origin fix/x')"
assert_exit "bash-guard: message avec apostrophe et gh api → allow" "0" "$(run_bash_guard_cmd 'git commit -m "l'"'"'owner relit gh api"')"
# Fusion, armement de la fusion et approbation d'une PR par une session (mandat EZ) :
# même analyseur que le Guard 6, verdicts « merge » et « approve ».
run_bash_guard_err() {
  jq -nc --arg c "$1" '{tool_name:"Bash",tool_input:{command:$c}}' \
    | bash scripts/claude-hooks/pretool-bash-guard.sh 2>&1 >/dev/null
}
# BLOCK : gh pr merge sous toutes ses formes
assert_exit "bash-guard: gh pr merge <n> → BLOCK"                  "2" "$(run_bash_guard_cmd 'gh pr merge 12')"
assert_exit "bash-guard: gh pr merge --squash → BLOCK"             "2" "$(run_bash_guard_cmd 'gh pr merge 12 --squash')"
assert_exit "bash-guard: gh pr merge --merge → BLOCK"              "2" "$(run_bash_guard_cmd 'gh pr merge 12 --merge')"
assert_exit "bash-guard: gh pr merge --rebase → BLOCK"             "2" "$(run_bash_guard_cmd 'gh pr merge 12 --rebase')"
assert_exit "bash-guard: gh pr merge --admin → BLOCK"              "2" "$(run_bash_guard_cmd 'gh pr merge 12 --admin --squash')"
assert_exit "bash-guard: gh pr merge --auto → BLOCK"               "2" "$(run_bash_guard_cmd 'gh pr merge 12 --auto --squash')"
assert_exit "bash-guard: gh pr merge -R o/r --auto → BLOCK"        "2" "$(run_bash_guard_cmd 'gh pr merge -R o/r 12 --auto')"
assert_exit "bash-guard: gh pr merge sans numéro → BLOCK"          "2" "$(run_bash_guard_cmd 'gh pr merge --squash --delete-branch')"
assert_exit "bash-guard: gh pr -R o/r merge → BLOCK"               "2" "$(run_bash_guard_cmd 'gh pr -R o/r merge 12')"
assert_exit "bash-guard: --disable-auto en valeur de --body → BLOCK" "2" "$(run_bash_guard_cmd 'gh pr merge 12 --body "--disable-auto"')"
assert_exit "bash-guard: --disable-auto avec --auto → BLOCK"       "2" "$(run_bash_guard_cmd 'gh pr merge 12 --disable-auto --auto')"
assert_exit "bash-guard: push puis gh pr merge --auto → BLOCK"     "2" "$(run_bash_guard_cmd $'git push -u origin fix/x\ngh pr merge 12 --auto --squash')"
assert_exit "bash-guard: bash -c 'gh pr merge' → BLOCK"            "2" "$(run_bash_guard_cmd "bash -c 'gh pr merge 12 --auto'")"
assert_exit "bash-guard: \"\$(gh pr merge)\" → BLOCK"              "2" "$(run_bash_guard_cmd 'echo "$(gh pr merge 12 --squash)"')"
assert_exit "bash-guard: GH_TOKEN=x gh pr merge → BLOCK"           "2" "$(run_bash_guard_cmd 'GH_TOKEN=x gh pr merge 12')"
# BLOCK : écritures équivalentes par gh api (REST et GraphQL)
assert_exit "bash-guard: gh api -X PUT pulls/<n>/merge → BLOCK"    "2" "$(run_bash_guard_cmd 'gh api -X PUT repos/o/r/pulls/12/merge')"
assert_exit "bash-guard: gh api --method=PUT pulls/<n>/merge → BLOCK" "2" "$(run_bash_guard_cmd 'gh api --method=PUT repos/o/r/pulls/12/merge -f merge_method=squash')"
assert_exit "bash-guard: gh api graphql mergePullRequest → BLOCK"  "2" "$(run_bash_guard_cmd 'gh api graphql -f query="mutation{mergePullRequest(input:{pullRequestId:\"x\"}){clientMutationId}}"')"
assert_exit "bash-guard: gh api graphql enablePullRequestAutoMerge → BLOCK" "2" "$(run_bash_guard_cmd 'gh api graphql -f query="mutation{enablePullRequestAutoMerge(input:{pullRequestId:\"x\"}){clientMutationId}}"')"
assert_exit "bash-guard: gh api graphql enqueuePullRequest → BLOCK" "2" "$(run_bash_guard_cmd 'gh api graphql -f query="mutation{enqueuePullRequest(input:{pullRequestId:\"x\"}){clientMutationId}}"')"
assert_exit "bash-guard: gh api graphql, mergePullRequest coupé par des guillemets → BLOCK" "2" "$(run_bash_guard_cmd 'gh api graphql -f query="mutation{merge""PullRequest(input:{pullRequestId:\"x\"}){clientMutationId}}"')"
assert_exit "bash-guard: gh api graphql, mergePullRequest en here-document → BLOCK" "2" "$(run_bash_guard_cmd $'gh api graphql --input - <<\'EOF\'\n{"query":"mutation{mergePullRequest(input:{pullRequestId:\\"x\\"}){clientMutationId}}"}\nEOF')"
assert_exit "bash-guard: gh api graphql, enablePullRequestAutoMerge par un pipe → BLOCK" "2" "$(run_bash_guard_cmd 'jq -n "{query:\"mutation{enablePullRequestAutoMerge(input:{pullRequestId:\\\"x\\\"}){clientMutationId}}\"}" | gh api graphql --input -')"
# BLOCK : approbation
assert_exit "bash-guard: gh pr review --approve → BLOCK"           "2" "$(run_bash_guard_cmd 'gh pr review 12 --approve')"
assert_exit "bash-guard: gh pr review -a → BLOCK"                  "2" "$(run_bash_guard_cmd 'gh pr review 12 -a')"
assert_exit "bash-guard: gh pr review -ab (groupé) → BLOCK"        "2" "$(run_bash_guard_cmd 'gh pr review 12 -ab "ok"')"
assert_exit "bash-guard: gh pr review -R o/r --approve → BLOCK"    "2" "$(run_bash_guard_cmd 'gh pr review -R o/r 12 --approve --body "ok"')"
assert_exit "bash-guard: gh api reviews -f event=APPROVE → BLOCK"  "2" "$(run_bash_guard_cmd 'gh api repos/o/r/pulls/12/reviews -f event=APPROVE')"
assert_exit "bash-guard: gh api reviews -fevent=APPROVE attaché → BLOCK" "2" "$(run_bash_guard_cmd 'gh api -XPOST repos/o/r/pulls/12/reviews -fevent=APPROVE')"
assert_exit "bash-guard: gh api reviews/<id>/events APPROVE → BLOCK" "2" "$(run_bash_guard_cmd 'gh api -X POST repos/o/r/pulls/12/reviews/99/events -f event=APPROVE')"
assert_exit "bash-guard: gh api reviews, APPROVE en here-document → BLOCK" "2" "$(run_bash_guard_cmd $'gh api repos/o/r/pulls/12/reviews --input - <<\'EOF\'\n{"event":"APPROVE"}\nEOF')"
assert_exit "bash-guard: gh api reviews, APPROVE par un pipe → BLOCK" "2" "$(run_bash_guard_cmd 'jq -n "{event:\"APPROVE\"}" | gh api repos/o/r/pulls/12/reviews --input -')"
assert_exit "bash-guard: gh api graphql addPullRequestReview APPROVE → BLOCK" "2" "$(run_bash_guard_cmd 'gh api graphql -f query="mutation{addPullRequestReview(input:{pullRequestId:\"x\",event:APPROVE}){clientMutationId}}"')"
assert_exit "bash-guard: gh api graphql submitPullRequestReview APPROVE → BLOCK" "2" "$(run_bash_guard_cmd 'gh api graphql -f query="mutation{submitPullRequestReview(input:{pullRequestReviewId:\"x\",event:APPROVE}){clientMutationId}}"')"
assert_exit "bash-guard: gh api graphql, addPullRequestReview et APPROVE coupés par des guillemets → BLOCK" "2" "$(run_bash_guard_cmd 'gh api graphql -f query="mutation{addPull""RequestReview(input:{pullRequestId:\"x\",event:APP""ROVE}){clientMutationId}}"')"
assert_exit "bash-guard: gh api graphql, addPullRequestReview APPROVE en here-document → BLOCK" "2" "$(run_bash_guard_cmd $'gh api graphql --input - <<\'EOF\'\n{"query":"mutation{addPullRequestReview(input:{pullRequestId:\\"x\\",event:APPROVE}){clientMutationId}}"}\nEOF')"
assert_exit "bash-guard: gh api reviews, champ event=COMMENT mais corps APPROVE par --input → BLOCK" "2" "$(run_bash_guard_cmd $'gh api repos/o/r/pulls/12/reviews -f event=COMMENT --input - <<\'EOF\'\n{"event":"APPROVE"}\nEOF')"
# BLOCK : commande illisible (échec fermé)
assert_exit "bash-guard: gh pr merge, guillemet non fermé → BLOCK" "2" "$(run_bash_guard_cmd 'gh pr merge "12')"
assert_exit "bash-guard: gh pr review, guillemet non fermé → BLOCK" "2" "$(run_bash_guard_cmd 'gh pr review 12 --comment --body "x')"
# Motifs de refus
assert_contains "bash-guard: motif du refus de fusion"       "BLOCKED: fusion d'une PR ou armement de sa fusion" "$(run_bash_guard_err 'gh pr merge 12 --auto --squash')"
assert_contains "bash-guard: motif du refus d'approbation"   "BLOCKED: approbation d'une PR"                     "$(run_bash_guard_err 'gh pr review 12 --approve')"
assert_contains "bash-guard: motif d'une commande illisible" "BLOCKED: commande illisible"                       "$(run_bash_guard_err 'gh pr merge "12')"
# ALLOW : lectures
assert_exit "bash-guard: gh pr view → allow"                       "0" "$(run_bash_guard_cmd 'gh pr view 12 --json mergeable,reviewDecision')"
assert_exit "bash-guard: gh pr list --search review → allow"       "0" "$(run_bash_guard_cmd 'gh pr list --search "review:approved"')"
assert_exit "bash-guard: gh pr checks → allow"                     "0" "$(run_bash_guard_cmd 'gh pr checks 12')"
assert_exit "bash-guard: gh pr diff → allow"                       "0" "$(run_bash_guard_cmd 'gh pr diff 12')"
assert_exit "bash-guard: gh pr merge --help → allow"               "0" "$(run_bash_guard_cmd 'gh pr merge --help')"
assert_exit "bash-guard: gh api lecture pulls/<n>/merge → allow"   "0" "$(run_bash_guard_cmd 'gh api repos/o/r/pulls/12/merge')"
assert_exit "bash-guard: gh api lecture pulls/<n>/reviews → allow" "0" "$(run_bash_guard_cmd 'gh api repos/o/r/pulls/12/reviews --jq ".[] | select(.state==\"APPROVED\") | .commit_id"')"
assert_exit "bash-guard: gh api graphql lecture des revues → allow" "0" "$(run_bash_guard_cmd 'gh api graphql -f query="query{repository(owner:\"o\",name:\"r\"){pullRequest(number:12){reviews(first:5){nodes{state}}}}}"')"
# ALLOW : commentaires, revues non approuvantes
assert_exit "bash-guard: gh pr comment → allow"                    "0" "$(run_bash_guard_cmd 'gh pr comment 12 --body "review faite, le merge reste a l owner"')"
assert_exit "bash-guard: gh pr review --comment → allow"           "0" "$(run_bash_guard_cmd 'gh pr review 12 --comment --body "trois remarques"')"
assert_exit "bash-guard: gh pr review --request-changes → allow"   "0" "$(run_bash_guard_cmd 'gh pr review 12 --request-changes -b "a corriger"')"
assert_exit "bash-guard: -a en valeur de --body → allow"           "0" "$(run_bash_guard_cmd 'gh pr review 12 --comment --body "-a"')"
assert_exit "bash-guard: gh api reviews event=COMMENT → allow"     "0" "$(run_bash_guard_cmd 'gh api repos/o/r/pulls/12/reviews -f event=COMMENT -f body="rien a APPROVE ici"')"
assert_exit "bash-guard: gh api reviews, COMMENT en here-document → allow" "0" "$(run_bash_guard_cmd $'gh api repos/o/r/pulls/12/reviews --input - <<\'EOF\'\n{"event":"COMMENT","body":"x"}\nEOF')"
assert_exit "bash-guard: gh api commentaire d'issue → allow"       "0" "$(run_bash_guard_cmd 'gh api repos/o/r/issues/12/comments -f body="merge et review a l owner"')"
# ALLOW : ouverture et mise à jour de PR, push de branche, désarmement
assert_exit "bash-guard: gh pr create → allow"                     "0" "$(run_bash_guard_cmd 'gh pr create --title "fix: x" --body "review et merge par l owner"')"
assert_exit "bash-guard: gh pr edit → allow"                       "0" "$(run_bash_guard_cmd 'gh pr edit 12 --title "merge review"')"
assert_exit "bash-guard: push de branche merge/review → allow"     "0" "$(run_bash_guard_cmd 'git push -u origin fix/gh-merge-review')"
assert_exit "bash-guard: push puis gh pr create → allow"           "0" "$(run_bash_guard_cmd 'git push -u origin fix/x && gh pr create --fill')"
assert_exit "bash-guard: gh pr merge --disable-auto → allow"       "0" "$(run_bash_guard_cmd 'gh pr merge 12 --disable-auto')"
assert_exit "bash-guard: gh pr merge -R o/r --disable-auto → allow" "0" "$(run_bash_guard_cmd 'gh pr merge --disable-auto -R o/r 12')"
assert_exit "bash-guard: gh api graphql disablePullRequestAutoMerge → allow" "0" "$(run_bash_guard_cmd 'gh api graphql -f query="mutation{disablePullRequestAutoMerge(input:{pullRequestId:\"x\"}){clientMutationId}}"')"
assert_exit "bash-guard: gh api graphql, lecture en here-document → allow" "0" "$(run_bash_guard_cmd $'gh api graphql --input - <<\'EOF\'\n{"query":"query{repository(owner:\\"o\\",name:\\"r\\"){pullRequest(number:12){mergeable autoMergeRequest{enabledAt}}}}"}\nEOF')"
assert_exit "bash-guard: gh api graphql, revue COMMENT en here-document → allow" "0" "$(run_bash_guard_cmd $'gh api graphql --input - <<\'EOF\'\n{"query":"mutation{addPullRequestReview(input:{pullRequestId:\\"x\\",event:COMMENT,body:\\"vu\\"}){clientMutationId}}"}\nEOF')"
assert_exit "bash-guard: message de commit (gh, review, apostrophe) → allow" "0" "$(run_bash_guard_cmd $'git commit -F - <<\'EOF\'\nla review et le merge restent a l\'owner (gh)\nEOF')"
# Limite assumée : un texte qui cite la commande est lu comme la commande (comme pour git tag).
assert_exit "bash-guard: corps qui cite « gh pr merge 12 » → BLOCK" "2" "$(run_bash_guard_cmd 'gh pr comment 12 --body "ne pas lancer gh pr merge 12"')"
# Analyseur absent → BLOCK aussi pour ces formes, y compris une forme permise
G6_TMP=$(mktemp -d)
cp scripts/claude-hooks/pretool-bash-guard.sh "$G6_TMP/"
assert_exit "bash-guard: analyseur absent, gh pr merge --disable-auto → BLOCK" "2" "$(jq -nc --arg c 'gh pr merge 12 --disable-auto' '{tool_name:"Bash",tool_input:{command:$c}}' | bash "$G6_TMP/pretool-bash-guard.sh" >/dev/null 2>&1; echo $?)"
rm -rf "$G6_TMP"
# Analyseur absent ou en erreur → BLOCK (échec fermé, jamais exit 0)
G6_TMP=$(mktemp -d)
cp scripts/claude-hooks/pretool-bash-guard.sh "$G6_TMP/"
assert_exit "bash-guard: analyseur absent → BLOCK" "2" "$(jq -nc --arg c 'git push -u origin fix/x' '{tool_name:"Bash",tool_input:{command:$c}}' | bash "$G6_TMP/pretool-bash-guard.sh" >/dev/null 2>&1; echo $?)"
rm -rf "$G6_TMP"
# Sanity : guard existant (Guard 1) toujours actif
assert_exit "bash-guard: git push origin main → BLOCK (G1)" "2" "$(run_bash_guard 'git push origin main')"

# Enveloppe illisible → BLOCK (échec fermé ; avant : exit 0, toutes les gardes muettes)
run_bash_guard_raw() {
  printf '%s' "$1" | bash scripts/claude-hooks/pretool-bash-guard.sh >/dev/null 2>&1
  echo $?
}
assert_exit "bash-guard: stdin vide → BLOCK"                        "2" "$(run_bash_guard_raw '')"
assert_exit "bash-guard: JSON invalide → BLOCK"                     "2" "$(run_bash_guard_raw 'not json')"
assert_exit "bash-guard: JSON non objet → BLOCK"                    "2" "$(run_bash_guard_raw '["git push origin main"]')"
assert_exit "bash-guard: command à la racine (hors tool_input) → BLOCK" "2" "$(run_bash_guard_raw '{"tool_name":"Bash","command":"git status"}')"
assert_exit "bash-guard: tool_input non objet → BLOCK"              "2" "$(run_bash_guard_raw '{"tool_name":"Bash","tool_input":"git status"}')"
assert_exit "bash-guard: tool_input.command absent → BLOCK"         "2" "$(run_bash_guard_raw '{"tool_name":"Bash","tool_input":{}}')"
assert_exit "bash-guard: tool_input.command non chaîne → BLOCK"     "2" "$(run_bash_guard_raw '{"tool_name":"Bash","tool_input":{"command":42}}')"
assert_exit "bash-guard: tool_input.command blanc → BLOCK"          "2" "$(run_bash_guard_raw '{"tool_name":"Bash","tool_input":{"command":"  "}}')"
assert_exit "bash-guard: deux enveloppes concaténées → BLOCK"       "2" "$(run_bash_guard_raw '{"tool_input":{"command":"ls"}}{"tool_input":{"command":"ls"}}')"
assert_contains "bash-guard: motif de refus explicite" "enveloppe PreToolUse illisible" \
  "$(printf 'not json' | bash scripts/claude-hooks/pretool-bash-guard.sh 2>&1)"
assert_exit "bash-guard: enveloppe complète documentée → allow"     "0" "$(run_bash_guard_raw '{"session_id":"s","cwd":"/tmp","hook_event_name":"PreToolUse","tool_name":"Bash","tool_input":{"command":"git status","description":"d"}}')"

# Entrée longue sur plusieurs lignes : motif en ligne 1, ~1 Mo de lignes ensuite.
# Avant : `echo "$X" | grep -q` sous pipefail — grep sort au premier match, echo
# reçoit SIGPIPE, le test vaut faux et la garde laisse passer (exit 0).
LONG_PAD=$(awk 'BEGIN { for (i = 0; i < 100000; i++) print "# padding" }')
run_bash_guard_long() {
  jq -Rsc '{tool_name:"Bash",tool_input:{command:.}}' <<<"$1"$'\n'"$LONG_PAD" \
    | bash scripts/claude-hooks/pretool-bash-guard.sh >/dev/null 2>&1
  echo $?
}
assert_exit "bash-guard: git push origin main + 1 Mo → BLOCK"  "2" "$(run_bash_guard_long 'git push origin main')"
assert_exit "bash-guard: git push --force + 1 Mo → BLOCK"      "2" "$(run_bash_guard_long 'git push --force origin feat/x')"
assert_exit "bash-guard: git reset --hard + 1 Mo → BLOCK"      "2" "$(run_bash_guard_long 'git reset --hard')"
assert_exit "bash-guard: git tag v1.2.3 + 1 Mo → BLOCK"        "2" "$(run_bash_guard_long 'git tag v1.2.3')"
assert_exit "bash-guard: git status + 1 Mo → allow"            "0" "$(run_bash_guard_long 'git status')"

# Guard 5b : npm qui réécrit node_modules à travers un lien symbolique (incident DEV 2026-11-15).
# Bac à sable : un « checkout partagé » au node_modules réel, des dépôts git dont un node_modules
# est un lien vers lui, et un dossier hors git.
echo ""
echo "=== pretool-bash-guard.sh (Guard 5b npm + node_modules en lien) ==="
G5=$(mktemp -d)
mkdir -p "$G5/shared/node_modules/keep" "$G5/real/node_modules" "$G5/plain/sub"
for r in real lroot lback lpkg; do git init -q "$G5/$r"; done
mkdir -p "$G5/lback/backend" "$G5/lpkg/packages/x"
ln -s "$G5/shared/node_modules" "$G5/lroot/node_modules"
ln -s "$G5/shared/node_modules" "$G5/lback/backend/node_modules"
ln -s "$G5/shared/node_modules" "$G5/lpkg/packages/x/node_modules"
ln -s "$G5/shared/node_modules" "$G5/plain/sub/node_modules"
run_npm_guard() { # $1 = cwd de l'enveloppe ("" = absent), $2 = commande
  if [ -n "$1" ]; then
    jq -nc --arg d "$1" --arg c "$2" '{cwd:$d,tool_name:"Bash",tool_input:{command:$c}}'
  else
    jq -nc --arg c "$2" '{tool_name:"Bash",tool_input:{command:$c}}'
  fi | bash "$REPO_ROOT/scripts/claude-hooks/pretool-bash-guard.sh" >/dev/null 2>&1
  echo $?
}
assert_exit "bash-guard 5b: npm ci, node_modules racine en lien → BLOCK"       "2" "$(run_npm_guard "$G5/lroot" 'npm ci')"
assert_exit "bash-guard 5b: npm ci depuis backend/ (lien sur backend) → BLOCK" "2" "$(run_npm_guard "$G5/lback/backend" 'npm ci')"
assert_exit "bash-guard 5b: npm ci, lien sur packages/x → BLOCK"               "2" "$(run_npm_guard "$G5/lpkg" 'npm ci')"
assert_exit "bash-guard 5b: cd <lien> && npm ci depuis un checkout réel → BLOCK" "2" "$(run_npm_guard "$G5/real" "cd $G5/lroot && npm ci")"
assert_exit "bash-guard 5b: cd relatif puis npm ci → BLOCK"                    "2" "$(run_npm_guard "$G5" 'cd lroot; npm ci')"
assert_exit "bash-guard 5b: npm --prefix <lien> ci → BLOCK"                    "2" "$(run_npm_guard "$G5/real" "npm --prefix $G5/lroot ci")"
assert_exit "bash-guard 5b: npm -C <lien> clean-install → BLOCK"                "2" "$(run_npm_guard "$G5/real" "npm -C $G5/lroot clean-install")"
assert_exit "bash-guard 5b: npm i (alias), lien → BLOCK"                       "2" "$(run_npm_guard "$G5/lroot" 'npm i')"
assert_exit "bash-guard 5b: npm prune, lien → BLOCK"                           "2" "$(run_npm_guard "$G5/lroot" 'npm prune')"
assert_exit "bash-guard 5b: npm --silent ci, lien → BLOCK"                     "2" "$(run_npm_guard "$G5/lroot" 'npm --silent ci')"
assert_exit "bash-guard 5b: npm ci sans cwd, lancé dans le lien → BLOCK"       "2" "$(cd "$G5/lroot" && run_npm_guard '' 'npm ci')"
assert_contains "bash-guard 5b: motif du refus nomme le lien" "lien symbolique ($G5/lroot/node_modules" \
  "$(jq -nc --arg d "$G5/lroot" '{cwd:$d,tool_name:"Bash",tool_input:{command:"npm ci"}}' | bash scripts/claude-hooks/pretool-bash-guard.sh 2>&1)"
assert_exit "bash-guard 5b: npm ci, node_modules réel → allow"                 "0" "$(run_npm_guard "$G5/real" 'npm ci')"
assert_exit "bash-guard 5b: npm run ci (script, pas une install), lien → allow" "0" "$(run_npm_guard "$G5/lroot" 'npm run ci')"
assert_exit "bash-guard 5b: npm test, lien → allow"                            "0" "$(run_npm_guard "$G5/lroot" 'npm test')"
assert_exit "bash-guard 5b: npm ls, lien → allow"                              "0" "$(run_npm_guard "$G5/lroot" 'npm ls')"
assert_exit "bash-guard 5b: hors git, lien dans un sous-dossier voisin → allow" "0" "$(run_npm_guard "$G5/plain" 'npm ci')"
assert_exit "bash-guard 5b: npm install, node_modules réel → BLOCK (Guard 5 inchangé)" "2" "$(run_npm_guard "$G5/real" 'npm install x')"
assert_contains "bash-guard 5b: cible du lien intacte" "keep" "$(ls "$G5/shared/node_modules")"
rm -rf "$G5"

# ============================================================
# Guard : pretool-supabase-guard.sh — Guard 6 (DML direct sur tables gouvernées)
# ============================================================

echo ""
echo "=== pretool-supabase-guard.sh (Guard 6 DML) ==="

run_sql_guard() {
  echo "{\"tool_name\":\"mcp__supabase__execute_sql\",\"tool_input\":{\"query\":\"$1\"}}" | bash scripts/claude-hooks/pretool-supabase-guard.sh >/dev/null 2>&1
  echo $?
}

# BLOCK : DML brut sur pieces / pieces_price / __seo_*
assert_exit "sql-guard: UPDATE pieces_price → BLOCK"           "2" "$(run_sql_guard 'UPDATE pieces_price SET pri_dispo=1')"
assert_exit "sql-guard: UPDATE pieces → BLOCK"                 "2" "$(run_sql_guard 'UPDATE pieces SET x=1 WHERE id=1')"
assert_exit "sql-guard: DELETE FROM __seo_keywords → BLOCK"    "2" "$(run_sql_guard 'DELETE FROM __seo_keywords WHERE id=1')"
assert_exit "sql-guard: lowercase update public.pieces_price → BLOCK" "2" "$(run_sql_guard 'update public.pieces_price set x=1')"
# ALLOW : pas de faux positif (autre table pieces_*, SELECT, INSERT hors scope owner)
assert_exit "sql-guard: UPDATE pieces_relation_type → allow"  "0" "$(run_sql_guard 'UPDATE pieces_relation_type SET x=1')"
assert_exit "sql-guard: SELECT FROM pieces → allow"           "0" "$(run_sql_guard 'SELECT * FROM pieces')"
assert_exit "sql-guard: INSERT pieces_price → allow (scope=UPDATE/DELETE)" "0" "$(run_sql_guard 'INSERT INTO pieces_price (id) VALUES (1)')"
# Sanity : guard existant (Guard 1) toujours actif
assert_exit "sql-guard: DROP TABLE foo (no IF EXISTS) → BLOCK (G1)" "2" "$(run_sql_guard 'DROP TABLE foo')"

# Enveloppe illisible → BLOCK (échec fermé ; avant : exit 0, toutes les gardes muettes)
run_sql_guard_raw() {
  printf '%s' "$1" | bash scripts/claude-hooks/pretool-supabase-guard.sh >/dev/null 2>&1
  echo $?
}
assert_exit "sql-guard: stdin vide → BLOCK"                         "2" "$(run_sql_guard_raw '')"
assert_exit "sql-guard: JSON invalide → BLOCK"                      "2" "$(run_sql_guard_raw 'not json')"
assert_exit "sql-guard: JSON non objet → BLOCK"                     "2" "$(run_sql_guard_raw '["TRUNCATE foo"]')"
assert_exit "sql-guard: query à la racine (hors tool_input) → BLOCK" "2" "$(run_sql_guard_raw '{"tool_name":"mcp__supabase__execute_sql","query":"TRUNCATE foo"}')"
assert_exit "sql-guard: tool_input non objet → BLOCK"               "2" "$(run_sql_guard_raw '{"tool_name":"mcp__supabase__execute_sql","tool_input":"TRUNCATE foo"}')"
assert_exit "sql-guard: tool_input.query absent → BLOCK"            "2" "$(run_sql_guard_raw '{"tool_name":"mcp__supabase__execute_sql","tool_input":{"project_id":"p"}}')"
assert_exit "sql-guard: tool_input.query non chaîne → BLOCK"        "2" "$(run_sql_guard_raw '{"tool_name":"mcp__supabase__execute_sql","tool_input":{"query":["SELECT 1"]}}')"
assert_exit "sql-guard: tool_input.query blanc → BLOCK"             "2" "$(run_sql_guard_raw '{"tool_name":"mcp__supabase__execute_sql","tool_input":{"query":"  "}}')"
assert_exit "sql-guard: deux enveloppes concaténées → BLOCK"        "2" "$(run_sql_guard_raw '{"tool_input":{"query":"SELECT 1"}}{"tool_input":{"query":"SELECT 1"}}')"
assert_contains "sql-guard: motif de refus explicite" "enveloppe PreToolUse illisible" \
  "$(printf 'not json' | bash scripts/claude-hooks/pretool-supabase-guard.sh 2>&1)"
assert_exit "sql-guard: enveloppe execute_sql complète → allow"      "0" "$(run_sql_guard_raw '{"session_id":"s","cwd":"/tmp","hook_event_name":"PreToolUse","tool_name":"mcp__supabase__execute_sql","tool_input":{"project_id":"p","query":"SELECT 1"}}')"
assert_exit "sql-guard: enveloppe apply_migration complète → allow"  "0" "$(run_sql_guard_raw '{"session_id":"s","cwd":"/tmp","hook_event_name":"PreToolUse","tool_name":"mcp__supabase__apply_migration","tool_input":{"project_id":"p","name":"add_idx","query":"CREATE INDEX IF NOT EXISTS i ON t (c)"}}')"

# Migration longue : instruction en ligne 1, ~1 Mo de lignes ensuite (même défaut
# SIGPIPE que bash-guard). Les cas allow vérifient que la correction ne bloque pas à tort.
LONG_SQL_PAD=$(awk 'BEGIN { for (i = 0; i < 100000; i++) print "-- padding" }')
run_sql_guard_long() {
  jq -Rsc '{tool_name:"mcp__supabase__apply_migration",tool_input:{name:"m",query:.}}' <<<"$1"$'\n'"$LONG_SQL_PAD" \
    | bash scripts/claude-hooks/pretool-supabase-guard.sh >/dev/null 2>&1
  echo $?
}
assert_exit "sql-guard: DROP TABLE foo + 1 Mo → BLOCK"         "2" "$(run_sql_guard_long 'DROP TABLE foo;')"
assert_exit "sql-guard: TRUNCATE foo + 1 Mo → BLOCK"           "2" "$(run_sql_guard_long 'TRUNCATE foo;')"
assert_exit "sql-guard: DISABLE RLS + 1 Mo → BLOCK"            "2" "$(run_sql_guard_long 'ALTER TABLE foo DISABLE ROW LEVEL SECURITY;')"
assert_exit "sql-guard: UPDATE pieces_price + 1 Mo → BLOCK"    "2" "$(run_sql_guard_long 'UPDATE pieces_price SET pri_dispo=1;')"
assert_exit "sql-guard: DROP TABLE IF EXISTS + 1 Mo → allow"   "0" "$(run_sql_guard_long 'DROP TABLE IF EXISTS foo;')"
assert_exit "sql-guard: SELECT 1 + 1 Mo → allow"               "0" "$(run_sql_guard_long 'SELECT 1;')"

# ============================================================
# Guard : pretool-file-guard.sh — chemins protégés (format réel : tool_input.file_path)
# ============================================================

echo ""
echo "=== pretool-file-guard.sh ==="

run_file_guard() {
  echo "{\"tool_name\":\"Edit\",\"tool_input\":{\"file_path\":\"$1\"}}" | bash scripts/claude-hooks/pretool-file-guard.sh >/dev/null 2>&1
  echo $?
}

assert_exit "file-guard: .github/workflows/ci.yml → BLOCK"    "2" "$(run_file_guard "$REPO_ROOT/.github/workflows/ci.yml")"
assert_exit "file-guard: package-lock.json → BLOCK"           "2" "$(run_file_guard "$REPO_ROOT/package-lock.json")"
assert_exit "file-guard: backend/tsconfig.json → BLOCK"       "2" "$(run_file_guard "$REPO_ROOT/backend/tsconfig.json")"
assert_exit "file-guard: backend/src/app.module.ts → allow"   "0" "$(run_file_guard "$REPO_ROOT/backend/src/app.module.ts")"
assert_exit "file-guard: modules/payments/ → allow (warn)"    "0" "$(run_file_guard "$REPO_ROOT/backend/src/modules/payments/x.ts")"
# Module rm/ : chargé par app.module.ts, aucun refus propre à ce chemin ; les autres gardes y valent.
assert_exit "file-guard: modules/rm/ source → allow"          "0" "$(run_file_guard "$REPO_ROOT/backend/src/modules/rm/services/rm-builder.service.ts")"
assert_exit "file-guard: modules/rm/package.json → BLOCK"     "2" "$(run_file_guard "$REPO_ROOT/backend/src/modules/rm/package.json")"
assert_exit "file-guard: modules/rm/.env → BLOCK"             "2" "$(run_file_guard "$REPO_ROOT/backend/src/modules/rm/.env")"
assert_not_contains "file-guard: modules/rm/ → plus de motif « banni de production »" "BANNI" \
  "$(echo "{\"tool_name\":\"Edit\",\"tool_input\":{\"file_path\":\"$REPO_ROOT/backend/src/modules/rm/rm.module.ts\"}}" | bash scripts/claude-hooks/pretool-file-guard.sh 2>&1)"

# Enveloppe illisible → BLOCK (échec fermé ; avant : exit 0, toutes les gardes muettes)
run_file_guard_raw() {
  printf '%s' "$1" | bash scripts/claude-hooks/pretool-file-guard.sh >/dev/null 2>&1
  echo $?
}
assert_exit "file-guard: stdin vide → BLOCK"                        "2" "$(run_file_guard_raw '')"
assert_exit "file-guard: JSON invalide → BLOCK"                     "2" "$(run_file_guard_raw 'not json')"
assert_exit "file-guard: JSON non objet → BLOCK"                    "2" "$(run_file_guard_raw '"package-lock.json"')"
assert_exit "file-guard: file_path à la racine (hors tool_input) → BLOCK" "2" "$(run_file_guard_raw '{"tool_name":"Edit","file_path":"package-lock.json"}')"
assert_exit "file-guard: tool_input.file_path absent → BLOCK"       "2" "$(run_file_guard_raw '{"tool_name":"Write","tool_input":{"content":"x"}}')"
assert_exit "file-guard: tool_input.file_path non chaîne → BLOCK"   "2" "$(run_file_guard_raw '{"tool_name":"Edit","tool_input":{"file_path":["a"]}}')"
assert_exit "file-guard: deux enveloppes concaténées → BLOCK"       "2" "$(run_file_guard_raw '{"tool_input":{"file_path":"a.ts"}}{"tool_input":{"file_path":"b.ts"}}')"
assert_contains "file-guard: motif de refus explicite" "enveloppe PreToolUse illisible" \
  "$(printf 'not json' | bash scripts/claude-hooks/pretool-file-guard.sh 2>&1)"
assert_exit "file-guard: enveloppe complète documentée → allow"     "0" "$(run_file_guard_raw "{\"session_id\":\"s\",\"cwd\":\"/tmp\",\"hook_event_name\":\"PreToolUse\",\"tool_name\":\"Write\",\"tool_input\":{\"file_path\":\"$REPO_ROOT/backend/src/app.module.ts\",\"content\":\"x\"}}")"

echo "=== pretool-agent-guard.sh ==="

# Le runtime lance chaque hook depuis un processus parent éphémère : chaque `$(...)` ci-dessous
# reproduit ce parent différent. Le compteur doit suivre la session (`session_id`), pas `$PPID`.
AG_SID="hooktest-$$"
AG_BEFORE=$(ls /tmp/claude-agent-count-* 2>/dev/null | sort)
run_agent_guard() {
  printf '{"session_id":"%s","tool_name":"Agent","tool_input":{"subagent_type":"Explore"}}' "$AG_SID" \
    | CLAUDE_MAX_SUBAGENTS=1 bash scripts/claude-hooks/pretool-agent-guard.sh >/dev/null 2>&1
  echo $?
}

assert_exit "agent-guard: 1er subagent de la session (limite 1) → allow"         "0" "$(run_agent_guard)"
assert_exit "agent-guard: 2e subagent, même session, autre parent → BLOCK"       "2" "$(run_agent_guard)"
# Nettoyage : uniquement les compteurs créés par ces deux cas
comm -13 <(printf '%s\n' "$AG_BEFORE") <(ls /tmp/claude-agent-count-* 2>/dev/null | sort) | xargs -r rm -f

# ============================================================
# Réglages : onFailure "block" sur les gardes PreToolUse (contrôle statique)
# ============================================================

echo ""
echo "=== settings.json : onFailure \"block\" sur les gardes PreToolUse ==="

# Sans cette clé, une garde qui ne démarre pas, plante (code autre que 0 ou 2) ou dépasse
# son délai laisse passer l'action. Contrôle statique des fichiers suivis seulement : il
# ne prouve pas le comportement de Claude Code, qui n'est pas exercé par cette suite.
PRETOOL_GUARDS="pretool-agent-guard.sh pretool-bash-guard.sh pretool-file-guard.sh pretool-supabase-guard.sh"
SETTINGS_SEEN=0
while IFS= read -r settings_file; do
  SETTINGS_SEEN=$((SETTINGS_SEEN+1))
  assert_exit "$settings_file : les 4 gardes PreToolUse portent onFailure block" "$PRETOOL_GUARDS" \
    "$(jq -r '[.hooks.PreToolUse[]?.hooks[]? | select(.onFailure == "block") | .command | split("/") | last] | sort | join(" ")' "$settings_file" 2>&1)"
  assert_exit "$settings_file : aucun hook PreToolUse sans onFailure block" "0" \
    "$(jq -r '[.hooks.PreToolUse[]?.hooks[]? | select(.onFailure != "block")] | length' "$settings_file" 2>&1)"
done < <(git ls-files -- '.claude/settings.json' 'workspaces/*/.claude/settings.json')
assert_exit "settings.json suivis contrôlés : racine et 3 workspaces" "4" "$SETTINGS_SEEN"

# Racine des gardes : checkout de confiance de DEV s'il existe, sinon checkout de la session
# (runner CI, clone du PC, session cloud). Les commandes sont exécutées telles qu'écrites dans
# les réglages ; seul le chemin de DEV y est remplacé par "$RP_DEV", variable lue dans
# l'environnement. Elle désigne un dossier jetable dont le nom contient un espace : un chemin
# temporaire à espace (TMPDIR) ne peut donc ni couper la commande ni en changer le sens.
echo ""
echo "=== settings.json : racine portable des gardes PreToolUse ==="
RP_TMP=$(mktemp -d); RP="$RP_TMP/racine avec espace"; mkdir "$RP"
RP_DEV_CITE='"$RP_DEV"'
rp_garde() { # rp_garde <racine> <code de sortie> : 4 gardes factices, qui notent leur appel
  mkdir -p "$1/scripts/claude-hooks"
  for g in $PRETOOL_GUARDS; do printf 'echo "$0" >> "%s/appels"\nexit %s\n' "$RP" "$2" > "$1/scripts/claude-hooks/$g"; done
}
rp_garde "$RP/session" 41; rp_garde "$RP/dev" 42; mkdir -p "$RP/vide"
rp_codes() { # rp_codes <réglages> <dossier mis à la place de DEV> <CLAUDE_PROJECT_DIR>
  local c
  while IFS= read -r c; do
    c=${c//\/opt\/automecanik\/app/"$RP_DEV_CITE"}
    RP_DEV=$2 CLAUDE_PROJECT_DIR=$3 sh -c "$c" </dev/null >/dev/null 2>&1
    printf '%s ' "$?"
  done < <(jq -r '.hooks.PreToolUse[].hooks[].command' "$1")
}
# Sans racine connue (CLAUDE_PROJECT_DIR absente, ou définie à vide), la commande part d'un
# dossier où ./ et ./../.. portent des gardes qui acceptent. Elle doit s'arrêter sur son
# expansion de CLAUDE_PROJECT_DIR, sous sh comme sous bash, sans appeler de garde. Le code de
# sortie ne suffit pas : bash rend 127 pour cet arrêt comme pour un script introuvable. La cause
# se lit dans la sortie d'erreur, qui doit être celle que le même shell rend, dans le même
# environnement, pour cette expansion rejouée seule (témoin). Aucun libellé de shell n'est écrit
# ici ; une expansion qui, seule, n'arrête pas le shell fait échouer le cas.
rp_garde "$RP/libre" 0; rp_garde "$RP/libre/a/b" 0
rp_sans_racine() { # rp_sans_racine <réglages> <absente|vide> : un mot par shell et par commande
  local c s x code temoin etat=(-u CLAUDE_PROJECT_DIR)
  [ "$2" = vide ] && etat=(CLAUDE_PROJECT_DIR=)
  for s in sh bash; do
    printf '%s: ' "$s"
    while IFS= read -r c; do
      x=$(printf '%s\n' "$c" | grep -o '\${CLAUDE_PROJECT_DIR[^}]*}' | head -n 1)
      c=${c//\/opt\/automecanik\/app/"$RP_DEV_CITE"}; : > "$RP/appels"
      (cd "$RP/libre/a/b" && env "${etat[@]}" RP_DEV="$RP/absent" LC_ALL=C "$s" -c "$c" </dev/null >/dev/null 2>"$RP/err"); code=$?
      (cd "$RP/libre/a/b" && env "${etat[@]}" LC_ALL=C "$s" -c "r=\"$x\"" </dev/null >/dev/null 2>"$RP/temoin"); temoin=$?
      if [ -s "$RP/appels" ]; then printf 'appel '
      elif [ "$code" -eq 0 ]; then printf 'passe '
      elif [ "$temoin" -ne 0 ] && [ -s "$RP/temoin" ] && cmp -s "$RP/err" "$RP/temoin"; then printf 'variable '
      else printf 'autre:%s ' "$code"; fi
    done < <(jq -r '.hooks.PreToolUse[].hooks[].command' "$1")
  done
}
while IFS= read -r settings_file; do
  rp_projet="$RP/session/${settings_file%.claude/settings.json}"; mkdir -p "$rp_projet"
  assert_exit "$settings_file : DEV présent → gardes de DEV, jamais celles de la session" "42 42 42 42 " "$(rp_codes "$settings_file" "$RP/dev" "$rp_projet")"
  assert_exit "$settings_file : DEV absent → gardes du checkout de la session" "41 41 41 41 " "$(rp_codes "$settings_file" "$RP/absent" "$rp_projet")"
  assert_exit "$settings_file : DEV présent sans script → échec, pas de repli" "127 127 127 127 " "$(rp_codes "$settings_file" "$RP/vide" "$rp_projet")"
  assert_exit "$settings_file : aucune racine connue → arrêt sur la variable manquante, aucune garde appelée" "sh: variable variable variable variable bash: variable variable variable variable " "$(rp_sans_racine "$settings_file" absente)"
  assert_exit "$settings_file : CLAUDE_PROJECT_DIR définie à vide → même arrêt, aucune garde appelée" "sh: variable variable variable variable bash: variable variable variable variable " "$(rp_sans_racine "$settings_file" vide)"
done < <(git ls-files -- '.claude/settings.json' 'workspaces/*/.claude/settings.json')
rm -rf "$RP_TMP"

# ============================================================
# Résumé
# ============================================================

echo ""
echo "======================================"
echo "Tests : $PASS passed / $FAIL failed"
echo "======================================"

if [ "$FAIL" -gt 0 ]; then
  echo ""
  echo "Échecs :"
  for t in "${FAILED_TESTS[@]}"; do
    echo "  - $t"
  done
  exit 1
fi

exit 0
