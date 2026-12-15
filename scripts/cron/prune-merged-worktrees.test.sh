#!/usr/bin/env bash
# Test de prune-merged-worktrees.sh sur un dépôt FIXTURE jetable (jamais le dépôt réel).
#
# Chaque cas construit l'état qui a produit (ou pouvait produire) une perte réelle :
# changements suivis non reconnus + « ?? .playwright-mcp/ » (→ --force), commits ajoutés
# après la tête de la PR, session active dans le worktree, worktree d'un autre gestionnaire,
# statut illisible, un dry-run qui écrivait dans le dépôt, des fichiers ignorés non
# régénérables, un sous-module porteur de commits locaux, des modifications masquées par
# skip-worktree / assume-unchanged, un chemin contenant une espace, une attribution de
# mission sans verrou, une écriture tardive (entre contrôle et retrait) et un `gh` en échec.
# Un worktree de session hors du dépôt ($HOME/worktrees/claude-*) est géré, son voisin
# d'un autre gestionnaire ne l'est pas ; une entrée vide de PRUNE_ROOTS ne couvre rien.
# État enregistré pour le hook SessionStart (cron_report, en --apply seulement) : error si gh
# échoue, warn si git refuse un retrait (W23), ok au passage suivant, rien en dry-run.
# Une pointe en retard sur la tête d'une PR fusionnée (commit poussé ensuite d'ailleurs) est
# publiée ; si la tête est absente localement, l'ascendance est invérifiable et rien ne part.
# Passe 3 : un cache marqué CACHEDIR.TAG, ignoré et inactif part d'un worktree gardé (PR
# ouverte) ; signature invalide, écriture récente, dossier non ignoré ou suivi, node_modules,
# worktree verrouillé, occupé ou d'un autre gestionnaire : le cache reste.
# Passe 4 : les node_modules d’un worktree propre, intégré, sans PR ouverte et inactif depuis plus
# de IDLE_NM_DAYS jours partent, le reste du worktree reste ; index ou .package-lock.json récent,
# verrou, attribution, processus (répertoire courant ou fichier ouvert), lien (node_modules ou
# parent), autre gestionnaire, checkout principal : rien ne part. IDLE_NM_DAYS invalide = arrêt.
# Fenêtre de PR : plafond PR_LIMIT atteint = avertissement.
#
# Usage : bash prune-merged-worktrees.test.sh
#         PRUNE_SCRIPT=/chemin/autre-version.sh bash prune-merged-worktrees.test.sh
# Dépendances : git, jq. `gh` est remplacé par un faux (PATH) qui sert une liste de PR figée.
set -uo pipefail

SCRIPT="${PRUNE_SCRIPT:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/prune-merged-worktrees.sh}"
FIX="$(mktemp -d "${TMPDIR:-/tmp}/prune-wt-test.XXXXXX")"
FAIL=0
PIDS=()

cleanup() { for p in "${PIDS[@]}"; do kill "$p" 2>/dev/null || true; done; rm -rf "$FIX"; }
trap cleanup EXIT

check() { # check <description> <attendu> <obtenu>
  if [[ "$2" == "$3" ]]; then echo "  ok    — $1 ($3)"; else echo "  ÉCHEC — $1 : attendu « $2 », obtenu « $3 »"; FAIL=1; fi
}
present() { [[ -e "$1" ]] && echo present || echo absent; }
branch()  { git -C "$R" show-ref --verify --quiet "refs/heads/$1" && echo present || echo absent; }

# --- Isolation : aucune config globale/système, aucun hook, aucun dépôt réel ---
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR
# État cron (cron_report) : sous le HOME fixture, jamais dans le dossier d'état réel.
unset XDG_STATE_HOME CRON_STATE_DIR CRON_REPORT_MAX_AGE_S
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=fixture GIT_AUTHOR_EMAIL=fixture@example.invalid
export GIT_COMMITTER_NAME=fixture GIT_COMMITTER_EMAIL=fixture@example.invalid
# Le périmètre par défaut lit $HOME/worktrees/claude- et ${TMPDIR}/claude-<uid>/ : jamais
# le vrai HOME ni le vrai TMPDIR (celui d'une session Claude couvrirait toute la fixture).
export HOME="$FIX" TMPDIR="$FIX/tmp"
mkdir -p "$TMPDIR"
SP="$TMPDIR/claude-$(id -u)/-proj/sess/scratchpad"

R="$FIX/repo"; WT="$R/.claude/worktrees"
STATE="$FIX/.local/state/automecanik/cron/prune-merged-worktrees.json"
st() { jq -r "$1" "$STATE" 2>/dev/null || echo "(état absent)"; }
git init -q --bare -b main "$FIX/origin.git"
git init -q -b main "$R"
git -C "$R" config core.hooksPath "$FIX/no-hooks"
printf '.claude/worktrees/\n.env\nnode_modules/\ndist/\n__pycache__/\n.eslintcache\nlocal-scripts/\ntarget/\n' > "$R/.gitignore"
printf 'base\n' > "$R/a.txt"; printf 'rename-me\n' > "$R/r.txt"
git -C "$R" add .gitignore a.txt r.txt && git -C "$R" commit -qm base
git -C "$R" remote add origin "$FIX/origin.git"
git -C "$R" push -q origin main

mkwt() { # mkwt <dir> <branche> -> SHA de la pointe (1 commit propre à la branche)
  git -C "$R" worktree add -q -b "$2" "$1" main
  printf '%s\n' "$2" > "$1/work.txt"
  git -C "$1" add work.txt && git -C "$1" commit -qm "work $2"
  git -C "$1" rev-parse HEAD
}
mkbr() { # mkbr <branche> -> SHA (branche sans worktree, 1 commit hors main)
  git -C "$R" branch -q "$1" main
  local t; t="$(git -C "$R" commit-tree -p "$1" -m "work $1" "$(git -C "$R" rev-parse "$1^{tree}")")"
  git -C "$R" update-ref "refs/heads/$1" "$t"; echo "$t"
}
tag() { mkdir -p "$1"; printf 'Signature: 8a477f597d28d172789f06886806bc55\n# fixture\n' > "$1/CACHEDIR.TAG"; }
PRS='[]'
pr() { PRS="$(jq -c --argjson n "$1" --arg s "$2" --arg b "$3" --arg o "$4" \
  '. + [{number:$n,state:$s,headRefName:$b,headRefOid:$o,isCrossRepository:false}]' <<<"$PRS")"; }

# W1 — MERGED, rename indexé puis modifié (RM) + « ?? .playwright-mcp/ »
s=$(mkwt "$WT/w1-rm" feat/w1-rm); pr 1 MERGED feat/w1-rm "$s"
git -C "$WT/w1-rm" mv r.txt r2.txt; printf 'TRAVAIL-NON-COMMITÉ\n' >> "$WT/w1-rm/r2.txt"
mkdir -p "$WT/w1-rm/.playwright-mcp"; : > "$WT/w1-rm/.playwright-mcp/shot.png"
# W2 — MERGED, modification indexée puis fichier supprimé (MD), sans untracked
s=$(mkwt "$WT/w2-md" feat/w2-md); pr 2 MERGED feat/w2-md "$s"
printf 'mod\n' >> "$WT/w2-md/a.txt"; git -C "$WT/w2-md" add a.txt; rm "$WT/w2-md/a.txt"
# W3 — MERGED, propre, pointe = tête PR (témoin positif)
s=$(mkwt "$WT/w3-clean" feat/w3-clean); pr 3 MERGED feat/w3-clean "$s"
# W4 — MERGED, seulement « ?? .playwright-mcp/ » (jetable : suppression attendue)
s=$(mkwt "$WT/w4-pw" feat/w4-pw); pr 4 MERGED feat/w4-pw "$s"
mkdir -p "$WT/w4-pw/.playwright-mcp"; : > "$WT/w4-pw/.playwright-mcp/shot.png"
# W5 — MERGED, puis un commit ajouté APRÈS la tête de PR (cas « auto session entry »)
s=$(mkwt "$WT/w5-extra" feat/w5-extra); pr 5 MERGED feat/w5-extra "$s"
printf 'log\n' > "$WT/w5-extra/log.md"; git -C "$WT/w5-extra" add log.md
git -C "$WT/w5-extra" commit -qm "chore(log): auto session entry for feat/w5-extra"
W5_EXTRA="$(git -C "$WT/w5-extra" rev-parse HEAD)"
# W6 — MERGED, verrouillé (git worktree lock)
s=$(mkwt "$WT/w6-locked" feat/w6-locked); pr 6 MERGED feat/w6-locked "$s"
git -C "$R" worktree lock --reason "agent-claim test/w6" "$WT/w6-locked"
# W7 — MERGED, propre, mais un processus y a son répertoire courant (session active)
s=$(mkwt "$WT/w7-active" feat/w7-active); pr 7 MERGED feat/w7-active "$s"
(cd "$WT/w7-active" && exec sleep 600) & PIDS+=($!)
# W8 — MERGED, propre, racine ancienne mais commit récent (reflog/index récents)
s=$(mkwt "$WT/w8-recent" feat/w8-recent); pr 8 MERGED feat/w8-recent "$s"
# W9 — MERGED, index corrompu : « git status » échoue
s=$(mkwt "$WT/w9-statuserr" feat/w9-statuserr); pr 9 MERGED feat/w9-statuserr "$s"
printf 'not-an-index' > "$(git -C "$WT/w9-statuserr" rev-parse --absolute-git-dir)/index"
# W10 — MERGED, propre, hors .claude/worktrees/ (autre gestionnaire, ex. Codex direct)
s=$(mkwt "$FIX/worktrees/codex-w10" codex/w10); pr 10 MERGED codex/w10 "$s"
# W11 — dossier disparu : registration « prunable »
s=$(mkwt "$WT/w11-gone" feat/w11-gone); pr 11 MERGED feat/w11-gone "$s"; rm -rf "$WT/w11-gone"
# W12 — CLOSED non fusionnée : commits hors main
s=$(mkwt "$WT/w12-closed" feat/w12-closed); pr 12 CLOSED feat/w12-closed "$s"
# W13 — autre gestionnaire (type pont Hermes) : HEAD détachée, un commit sur aucune branche,
# dossier disparu. Sa registration est la seule référence de ce commit.
git -C "$R" worktree add -q --detach "$FIX/worktrees/tg-w13" main
printf 'w13\n' > "$FIX/worktrees/tg-w13/work.txt"
git -C "$FIX/worktrees/tg-w13" add work.txt && git -C "$FIX/worktrees/tg-w13" commit -qm "work w13"
W13_SHA="$(git -C "$FIX/worktrees/tg-w13" rev-parse HEAD)"; rm -rf "$FIX/worktrees/tg-w13"
# W14 — MERGED, propre, un seul fichier IGNORÉ non régénérable (copie locale de .env factice)
s=$(mkwt "$WT/w14-env" feat/w14-env); pr 14 MERGED feat/w14-env "$s"
printf 'FAKE_SECRET=fixture-only-w14\n' > "$WT/w14-env/.env"
# W15 — MERGED, propre, seulement des sorties régénérables ignorées (témoin positif)
s=$(mkwt "$WT/w15-regen" feat/w15-regen); pr 15 MERGED feat/w15-regen "$s"
mkdir -p "$WT/w15-regen/node_modules/x" "$WT/w15-regen/pkg/dist"
: > "$WT/w15-regen/node_modules/x/i.js"; : > "$WT/w15-regen/pkg/dist/o.js"
mkdir -p "$WT/w15-regen/pkg/__pycache__"; : > "$WT/w15-regen/pkg/__pycache__/m.pyc"; : > "$WT/w15-regen/pkg/.eslintcache"
# cache pytest réel : un `.gitignore` interne `*` fait lister ses entrées une à une
mkdir -p "$WT/w15-regen/tests/.pytest_cache/v/cache"; printf '*\n' > "$WT/w15-regen/tests/.pytest_cache/.gitignore"
: > "$WT/w15-regen/tests/.pytest_cache/README.md"; : > "$WT/w15-regen/tests/.pytest_cache/CACHEDIR.TAG"; : > "$WT/w15-regen/tests/.pytest_cache/v/cache/nodeids"
# W16 — MERGED, propre, un script local ignoré (travail non versionné, type backend/scripts/*.ts)
s=$(mkwt "$WT/w16-localscript" feat/w16-localscript); pr 16 MERGED feat/w16-localscript "$s"
mkdir -p "$WT/w16-localscript/local-scripts"; printf 'probe\n' > "$WT/w16-localscript/local-scripts/probe.ts"
# W17 — MERGED, propre, `.env` ignoré DANS un dossier source suivi nommé `build/`
s=$(mkwt "$WT/w17-srcbuild" feat/w17-srcbuild)
mkdir -p "$WT/w17-srcbuild/tools/build"; printf 'echo run\n' > "$WT/w17-srcbuild/tools/build/run.sh"
git -C "$WT/w17-srcbuild" add tools/build/run.sh && git -C "$WT/w17-srcbuild" commit -qm "tools"
pr 31 MERGED feat/w17-srcbuild "$(git -C "$WT/w17-srcbuild" rev-parse HEAD)"
printf 'FAKE_SECRET=fixture-only-w17\n' > "$WT/w17-srcbuild/tools/build/.env"
# W18 — MERGED, sous-module peuplé portant un commit local sur une branche (HEAD revenue à la
# révision enregistrée : git status est propre) + « ?? .playwright-mcp/ » (→ --force en base)
git init -q -b main "$FIX/subsrc"; printf 's\n' > "$FIX/subsrc/s.txt"
git -C "$FIX/subsrc" add s.txt && git -C "$FIX/subsrc" commit -qm sub
s=$(mkwt "$WT/w18-sub" feat/w18-sub)
git -C "$WT/w18-sub" -c protocol.file.allow=always submodule add -q "$FIX/subsrc" sub
git -C "$WT/w18-sub" commit -qm "add sub"
pr 32 MERGED feat/w18-sub "$(git -C "$WT/w18-sub" rev-parse HEAD)"
git -C "$WT/w18-sub/sub" checkout -q -b local-work
printf 'local\n' >> "$WT/w18-sub/sub/s.txt"; git -C "$WT/w18-sub/sub" commit -qam "sub local work"
W18_SUB_SHA="$(git -C "$WT/w18-sub/sub" rev-parse HEAD)"; W18_GD="$(git -C "$WT/w18-sub" rev-parse --absolute-git-dir)"
git -C "$WT/w18-sub/sub" checkout -q --detach HEAD~1
mkdir -p "$WT/w18-sub/.playwright-mcp"; : > "$WT/w18-sub/.playwright-mcp/shot.png"
# W19 / W20 — MERGED, modification d'un fichier suivi masquée par skip-worktree / assume-unchanged
s=$(mkwt "$WT/w19-skipwt" feat/w19-skipwt); pr 33 MERGED feat/w19-skipwt "$s"
git -C "$WT/w19-skipwt" update-index --skip-worktree a.txt; printf 'MASQUÉ-W19\n' >> "$WT/w19-skipwt/a.txt"
s=$(mkwt "$WT/w20-assume" feat/w20-assume); pr 34 MERGED feat/w20-assume "$s"
git -C "$WT/w20-assume" update-index --assume-unchanged a.txt; printf 'MASQUÉ-W20\n' >> "$WT/w20-assume/a.txt"
# W21 — chemin avec espace (MERGED, propre) + worktree « w21 » sans PR à la même pointe :
# un découpage du chemin sur l'espace retirerait « w21 » au lieu de « w21 sp »
s=$(mkwt "$WT/w21 sp" feat/w21-sp); pr 35 MERGED feat/w21-sp "$s"
git -C "$R" worktree add -q -b feat/w21-next "$WT/w21" feat/w21-sp
# W22 — MERGED, propre, attribution de mission présente mais sans verrou git
s=$(mkwt "$WT/w22-claimed" feat/w22-claimed); pr 36 MERGED feat/w22-claimed "$s"
printf '{"mission":"fixture-w22"}\n' > "$(git -C "$WT/w22-claimed" rev-parse --absolute-git-dir)/agent-claim.json"
# W23 — MERGED, « ?? .playwright-mcp/ » ; une écriture arrive juste avant le retrait (git factice)
s=$(mkwt "$WT/w23-late" feat/w23-late); pr 37 MERGED feat/w23-late "$s"
mkdir -p "$WT/w23-late/.playwright-mcp"; : > "$WT/w23-late/.playwright-mcp/shot.png"
# W24 — MERGED, propre, worktree de session hors du dépôt, voisin de W10 (témoin positif)
s=$(mkwt "$HOME/worktrees/claude-w24" feat/w24-home); pr 38 MERGED feat/w24-home "$s"
# W25 — MERGED, propre, pointe EN RETARD sur la tête de la PR : un commit poussé d'ailleurs
# (fusion de main par resync-pr.sh) ; la pointe est un ancêtre de la tête (témoin positif)
s=$(mkwt "$WT/w25-behind" feat/w25-behind)
h="$(git -C "$R" commit-tree -p "$s" -m "Merge origin/main into feat/w25-behind" "$(git -C "$R" rev-parse "$s^{tree}")")"
git -C "$R" push -q origin "$h:refs/heads/feat/w25-behind"; pr 39 MERGED feat/w25-behind "$h"
# W28 — MERGED, propre, worktree créé dans le scratchpad d'une session Claude (témoin positif)
s=$(mkwt "$SP/w28-scratch" feat/w28-scratch); pr 42 MERGED feat/w28-scratch "$s"
# W29 — MERGED, propre, préfixe voisin claude-<uid>0/ : hors périmètre (le « / » final compte)
s=$(mkwt "$TMPDIR/claude-$(id -u)0/sess/w29-neighbour" feat/w29-neighbour); pr 43 MERGED feat/w29-neighbour "$s"
# W26 — MERGED, propre, tête de PR inconnue localement : ascendance invérifiable
s=$(mkwt "$WT/w26-unknown" feat/w26-unknown); pr 40 MERGED feat/w26-unknown 0123456789abcdef0123456789abcdef01234567
# W27 — PR OUVERTE (gardée par la passe 1) portant des caches marqués CACHEDIR.TAG (passe 3)
s=$(mkwt "$WT/w27-caches" feat/w27-caches); C="$WT/w27-caches"
mkdir -p "$C/tracked"; printf 'garde\n' > "$C/tracked/keep.txt"; tag "$C/tracked"
git -C "$C" add tracked && git -C "$C" commit -qm "dossier marqué mais suivi"
pr 41 OPEN feat/w27-caches "$(git -C "$C" rev-parse HEAD)"
tag "$C/svc/target"; tag "$C/svc/target/debug"; : > "$C/svc/target/debug/app"   # inactif + imbriqué
mkdir -p "$C/svc/target/.fingerprint"; : > "$C/svc/target/.fingerprint/x"
tag "$C/tests/.pytest_cache"; printf '*\n' > "$C/tests/.pytest_cache/.gitignore"    # s'ignore lui-même
tag "$C/svc2/target"; : > "$C/svc2/target/o"                                       # écrit récemment (plus bas)
mkdir -p "$C/fake/target"; printf 'pas une signature\n' > "$C/fake/target/CACHEDIR.TAG"; : > "$C/fake/target/o"
tag "$C/notes"; printf 'brouillon\n' > "$C/notes/draft.md"                        # marqué, non ignoré
tag "$C/node_modules/.cache/babel"                                                  # jamais parcouru
# worktree imbriqué dans W27, verrouillé : W27 ne doit pas retirer son cache
git -C "$R" worktree add -q -b feat/w27-inner "$C/.claude/worktrees/inner" main
git -C "$R" worktree lock --reason "imbriqué" "$C/.claude/worktrees/inner"; tag "$C/.claude/worktrees/inner/target"
# Caches dans des worktrees que la passe 3 ne doit pas toucher : verrouillé, occupé, autre
# gestionnaire, attribution de mission sans verrou, sous-module peuplé
tag "$WT/w6-locked/target"; tag "$WT/w7-active/target"; tag "$FIX/worktrees/codex-w10/target"
tag "$WT/w22-claimed/target"; tag "$WT/w18-sub/target"

# Passe 4 — dépendances des worktrees conservés par la passe 1
mknm() { # mknm <dir> : node_modules racine, backend/ et packages/a/, chacun avec .package-lock.json
  local s; for s in "" backend/ packages/a/; do
    mkdir -p "$1/${s}node_modules/pkg"; printf 'x\n' > "$1/${s}node_modules/pkg/i.js"
    printf '{}\n' > "$1/${s}node_modules/.package-lock.json"
  done
}
age_nm() { # age_nm <dir> : index git et node_modules vieillis de 10 jours (au-delà du défaut de 7)
  local gd p; gd="$(git -C "$1" rev-parse --absolute-git-dir)"; touch -d '10 days ago' "$gd/index"
  for p in "$1/node_modules" "$1"/*/node_modules "$1"/packages/*/node_modules; do
    [[ -e "$p" || -L "$p" ]] && find "$p" -exec touch -h -d '10 days ago' {} +
  done
  return 0
}
# Pas de PR, mais HEAD conservé sur origin/main. Les refus N2 à N8 sont indépendants des PR.
for c in n1-idle n2-index-recent n3-lock-recent n4-locked n5-claimed n6-cwd n7-openfile n8-links n10-notes n11-open n12-tracked; do
  git -C "$R" worktree add -q -b "feat/$c" "$WT/$c" main
done
N1="$WT/n1-idle"; mknm "$N1"
# Un inode partagé entre deux cibles, un autre encore lié à un fichier extérieur.
ln "$N1/node_modules/pkg/i.js" "$N1/backend/node_modules/pkg/double"
ln "$N1/packages/a/node_modules/pkg/i.js" "$FIX/outside"
truncate -s 8M "$N1/node_modules/pkg/sparse"
nm_expected="$(du -s -B1 -c "$N1/node_modules" "$N1/backend/node_modules" "$N1/packages/a/node_modules" | tail -1 | cut -f1)"
nm_expected=$((nm_expected - $(stat -c %b "$FIX/outside") * 512))
pr 58 OPEN feat/n11-open "$(git -C "$R" rev-parse main)"
printf 'notes\n' > "$WT/n10-notes/notes.txt"
printf 'change\n' >> "$WT/n12-tracked/a.txt"
git -C "$WT/n12-tracked" add a.txt
git -C "$R" worktree add -q --detach "$WT/n13-detached" main
mkwt "$WT/n14-unpublished" feat/n14-unpublished >/dev/null
# N8 : ignorer le lien lui-même pour exercer la vérification de son chemin réel.
printf '/backend\n/node_modules\n' >> "$R/.git/info/exclude"
mknm "$WT/n2-index-recent"                                                         # index laissé « maintenant »
mknm "$WT/n3-lock-recent"
mknm "$WT/n4-locked"; git -C "$R" worktree lock --reason "agent-claim test/n4" "$WT/n4-locked"
mknm "$WT/n5-claimed"; printf '{"mission":"fixture-n5"}\n' > "$(git -C "$WT/n5-claimed" rev-parse --absolute-git-dir)/agent-claim.json"
mknm "$WT/n6-cwd"; mknm "$WT/n7-openfile"
# N8 : node_modules lien symbolique, et parent backend/ lien vers un dossier hors du worktree
mknm "$FIX/shared"; ln -s "$FIX/shared/node_modules" "$WT/n8-links/node_modules"; ln -s "$FIX/shared/backend" "$WT/n8-links/backend"
s=$(mkwt "$FIX/worktrees/codex-n9" codex/n9); pr 60 OPEN codex/n9 "$s"; mknm "$FIX/worktrees/codex-n9"   # autre gestionnaire
mknm "$R"                                                                                               # checkout principal
for d in "$N1" "$WT/n2-index-recent" "$WT/n3-lock-recent" "$WT/n4-locked" "$WT/n5-claimed" "$WT/n6-cwd" \
         "$WT/n7-openfile" "$WT/n8-links" "$FIX/worktrees/codex-n9" "$R"; do age_nm "$d"; done
find "$FIX/shared" -exec touch -h -d '10 days ago' {} +
touch "$(git -C "$WT/n2-index-recent" rev-parse --absolute-git-dir)/index"
touch "$WT/n3-lock-recent/node_modules/.package-lock.json"
(cd "$WT/n6-cwd" && exec sleep 600) & PIDS+=($!)
(cd "$FIX" && exec sleep 600) < "$WT/n7-openfile/backend/node_modules/pkg/i.js" & PIDS+=($!)

# Le mandat ZQ est ouvert dans tmux, depuis la racine. Ses dossiers restent intacts.
s=$(mkwt "$WT/w51-mandat-ZQ" feat/w51); pr 501 MERGED feat/w51 "$s"
tag "$WT/w51-mandat-ZQ/target"
find "$WT/w51-mandat-ZQ/target" -exec touch -d '3 days ago' {} +
s=$(mkwt "$WT/w52" feat/mandat-zq16-suite); pr 502 MERGED feat/mandat-zq16-suite "$s"
s=$(mkbr fix/mandat-ZQ-docs); pr 503 MERGED fix/mandat-ZQ-docs "$s"
s=$(mkwt "$WT/w53" feat/w53); pr 504 OPEN feat/w53 "$s"; pr 505 MERGED feat/w53 "$s"
s=$(mkwt "$WT/w55-is-accessory" fix/r2-is-accessory); pr 507 OPEN fix/r2-is-accessory "$s"
s=$(mkwt "$WT/w54" feat/w54); pr 506 MERGED feat/w54 "$s"
PRS="$(jq -c '.[-1].isCrossRepository=true' <<< "$PRS")"

mknm "$WT/w52"
# Branches sans worktree (passe 2)
s=$(mkbr feat/b1-extra); pr 21 MERGED feat/b1-extra "$s"
B1_EXTRA="$(git -C "$R" commit-tree -p "$s" -m 'chore(log): auto session entry' "$(git -C "$R" rev-parse "$s^{tree}")")"
git -C "$R" update-ref refs/heads/feat/b1-extra "$B1_EXTRA"
s=$(mkbr feat/b2-squashed);  pr 22 MERGED feat/b2-squashed "$s"
s=$(mkbr feat/b3-closed);    pr 23 CLOSED feat/b3-closed "$s"
git -C "$R" branch -q feat/b4-closed-in-main main; pr 24 CLOSED feat/b4-closed-in-main "$(git -C "$R" rev-parse main)"
s=$(mkbr feat/b5-nopr)
s=$(mkbr feat/b6-open);      pr 26 OPEN feat/b6-open "$s"

# Référence distante supprimée côté origin : un fetch --prune la ferait disparaître
git -C "$R" push -q origin main:refs/heads/feat/remote-gone
git -C "$R" fetch -q origin
git -C "$FIX/origin.git" update-ref -d refs/heads/feat/remote-gone

# Vieillir toutes les dates (sauf l'index/reflog de W8, laissés « maintenant »)
for d in "$WT"/w* "$FIX/worktrees/codex-w10" "$HOME/worktrees/claude-w24" "$SP/w28-scratch" \
         "$TMPDIR/claude-$(id -u)0/sess/w29-neighbour"; do
  [[ -d "$d" ]] || continue
  gd="$(git -C "$d" rev-parse --absolute-git-dir 2>/dev/null || true)"
  touch -d '2 days ago' "$d"
  [[ "$d" == */w8-recent ]] && continue
  for f in "$gd/index" "$gd/logs/HEAD" "$gd/HEAD"; do [[ -e "$f" ]] && touch -d '2 days ago' "$f"; done
done
# Caches : chaque fichier et dossier vieilli, puis une écriture récente dans svc2/target
for d in "$C/svc" "$C/svc2" "$C/fake" "$C/notes" "$C/tracked" "$C/tests" "$C/node_modules" "$C/.claude/worktrees/inner/target" \
         "$WT/w6-locked/target" "$WT/w7-active/target" "$FIX/worktrees/codex-w10/target" \
         "$WT/w22-claimed/target" "$WT/w18-sub/target"; do
  find "$d" -exec touch -h -d '2 days ago' {} +
done
touch "$C/svc2/target/o"

mkdir -p "$FIX/bin" "$FIX/shim" "$FIX"/logs/{dry,ghfail,apply,again}
printf '%s' "$PRS" > "$FIX/prs.json"
age_nm "$WT/w52"
nm_cases=(n10-notes:local-changes n11-open:PR-OPEN n12-tracked:local-changes n13-detached:detached
          n14-unpublished:unpublished-tip w5-extra:unpublished-tip w12-closed:unpublished-tip
          w19-skipwt:index-flags w20-assume:index-flags w53:PR-OPEN w54:PR-FORK w9-statuserr:status-error)
for pair in "${nm_cases[@]}"; do
  d="$WT/${pair%:*}"; mknm "$d"; age_nm "$d"
done
cat > "$FIX/bin/tmux" <<'EOF'
#!/usr/bin/env bash
[[ "$1" == list-sessions && "${FAKE_TMUX_FAIL:-0}" == 0 ]] || exit 1
printf '%s\n' 'mandat-ZQ' 'mandat-IS' 'autre-session'
EOF
chmod +x "$FIX/bin/tmux"
cat > "$FIX/bin/gh" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$FAKE_GH_CALLS"
[[ "$1 $2" == "pr list" ]] || { echo "fake gh: appel inattendu: $*" >&2; exit 3; }
[[ "${FAKE_GH_FAIL:-0}" == "1" ]] && { echo "fake gh: HTTP 502" >&2; exit 1; }
cat "$FAKE_GH_JSON"
EOF
# git factice (W23) : écrit dans le worktree visé juste avant de passer la main au vrai git
cat > "$FIX/shim/git" <<'EOF'
#!/usr/bin/env bash
if [[ -n "${LATE_WRITE_TARGET:-}" && "${1:-} ${2:-}" == "worktree remove" ]]; then
  for a in "$@"; do [[ "$a" == "$LATE_WRITE_TARGET" ]] && printf 'ÉCRITURE-TARDIVE\n' >> "$a/a.txt"; done
fi
exec "$REAL_GIT" "$@"
EOF
chmod +x "$FIX/bin/gh" "$FIX/shim/git"
export REAL_GIT="$(command -v git)"
export PATH="$FIX/bin:$PATH" FAKE_GH_JSON="$FIX/prs.json" FAKE_GH_CALLS="$FIX/gh-calls.txt"
export RECENT_MIN=180 REPO=fixture/fixture

snapshot() { # état complet des métadonnées du dépôt fixture
  git -C "$R" for-each-ref --format='%(refname) %(objectname)'
  ls -1 "$R/.git/worktrees"
  sha256sum "$R"/.git/worktrees/*/index 2>/dev/null
}
snap_local() { # branches locales + registrations + dossiers de worktree (un fetch --prune peut toucher refs/remotes)
  git -C "$R" for-each-ref --format='%(refname) %(objectname)' refs/heads/
  ls -1 "$R/.git/worktrees"; ls -1 "$WT"
}

# Garde : on ne lance le script que dans la fixture.
[[ "$(cd "$R" && git rev-parse --show-toplevel)" == "$R" ]] || { echo "FATAL: fixture introuvable"; exit 2; }
echo "Script testé : $SCRIPT"
echo "Fixture      : $FIX"

# Inventaire strictement local et garde de session. Aucun accès au tmux réel.
before="$(snapshot)"
INV="$(cd "$R" && bash "$SCRIPT" --inventory)"; rc=$?
check "inventaire local" 0 "$rc"
SECONDARY="$(cd "$WT/w21 sp" && bash "$SCRIPT" --inventory)"; rc=$?
check "inventaire depuis un worktree avec espace" 0 "$rc"
check "même inventaire depuis les deux racines" same "$([[ "$SECONDARY" == "$INV" ]] && echo same || echo changed)"
(cd "$WT/w21 sp" && bash "$SCRIPT" --apply) >/dev/null 2>&1
check "aucun nettoyage depuis un worktree secondaire" 2 "$?"
check "inventaire complet" "$(git -C "$R" worktree list --porcelain | grep -c '^worktree ')" "$(jq length <<< "$INV")"
check "inventaire principal unique" 1 "$(jq '[.[]|select(.scope=="primary")]|length' <<< "$INV")"
check "inventaire autre gestionnaire" other "$(jq -r '.[]|select(.branch=="codex/w10")|.scope' <<< "$INV")"
check "inventaire espacement" managed "$(jq -r '.[]|select(.path|endswith("w21 sp"))|.scope' <<< "$INV")"
check "inventaire verrou" true "$(jq -r '.[]|select(.branch=="feat/w6-locked")|.locked' <<< "$INV")"
check "inventaire dossier disparu" false "$(jq -r '.[]|select(.branch=="feat/w11-gone")|.present' <<< "$INV")"
check "session par chemin ou branche" 2 "$(jq '[.[]|select(.mandate=="ZQ")]|length' <<< "$INV")"
check "mot is dans un nom technique" 0 "$(jq '[.[]|select(.mandate=="IS")]|length' <<< "$INV")"
check "inventaire sans GitHub" absent "$(present "$FAKE_GH_CALLS")"
check "inventaire sans écriture Git" same "$([[ "$before" == "$(snapshot)" ]] && echo same || echo changed)"
(cd "$R" && bash "$SCRIPT" --apply --inventory) >/dev/null 2>&1
check "modes incompatibles" 2 "$?"
(cd "$R" && FAKE_TMUX_FAIL=1 bash "$SCRIPT" --inventory) >/dev/null 2>&1
check "tmux illisible signalé" 1 "$?"
check "erreur de lecture avant toute action" same "$([[ "$before" == "$(snapshot)" ]] && echo same || echo changed)"

# ---------------- 1. dry-run ----------------
before="$(snapshot)"
DRY="$(cd "$R" && LOG_DIR="$FIX/logs/dry" bash "$SCRIPT" 2>&1)"; rc=$?
after="$(snapshot)"
echo "--- dry-run (rc=$rc) ---"
echo "[dry-run]"
check "dry-run : code de sortie"                                  0 "$rc"
check "dry-run : refs, registrations et index inchangés"           same "$([[ "$before" == "$after" ]] && echo same || echo changed)"
check "dry-run : registration du dossier disparu conservée (W11)"  present "$(present "$R/.git/worktrees/w11-gone")"
check "dry-run : ref distante origin/feat/remote-gone conservée"   present "$(git -C "$R" show-ref --verify --quiet refs/remotes/origin/feat/remote-gone && echo present || echo absent)"
check "dry-run : W9 (statut illisible) non proposé à la suppression" no "$(grep -q 'WOULD-REMOVE.*w9-statuserr' <<<"$DRY" && echo yes || echo no)"
check "dry-run : W14 (.env ignoré) non proposé à la suppression"    no "$(grep -q 'WOULD-REMOVE.*w14-env' <<<"$DRY" && echo yes || echo no)"
check "dry-run : W24 (\$HOME/worktrees/claude-*) proposé à la suppression" yes "$(grep -q 'WOULD-REMOVE.*claude-w24' <<<"$DRY" && echo yes || echo no)"
check "dry-run : W28 (scratchpad de session) proposé à la suppression" yes "$(grep -q '^WOULD-REMOVE .*w28-scratch' <<<"$DRY" && echo yes || echo no)"
check "dry-run : W29 (préfixe voisin) hors périmètre"               yes "$(grep -q 'other-manager.*w29-neighbour' <<<"$DRY" && echo yes || echo no)"
check "dry-run : W27 cache inactif proposé au retrait"               yes "$(grep -q '^WOULD-REMOVE-CACHE .*w27-caches/svc/target ' <<<"$DRY" && echo yes || echo no)"
check "dry-run : W27 cache inactif toujours présent"                 present "$(present "$C/svc/target/debug/app")"
check "dry-run : N1 node_modules inactifs proposés (racine, backend, packages/a)" 3 "$(grep -cE '^WOULD-REMOVE-NM .*/n1-idle/' <<<"$DRY" || true)"
check "dry-run : gain net, liens internes et externes, fichier creux" yes "$(grep -Fq "node_modules ciblés=3 (gain net estimé $nm_expected octets)" <<<"$DRY" && echo yes || echo no)"
for pair in "${nm_cases[@]}"; do
  check "dry-run : protection $pair" yes "$(grep -q "^NM-KEEP ${pair#*:} .*/${pair%:*}$" <<<"$DRY" && echo yes || echo no)"
done
check "N8 : chemin résolu hors du worktree refusé dès la simulation" yes "$(grep -q '^NM-KEEP symlinked-path .*n8-links/backend/node_modules' <<<"$DRY" && echo yes || echo no)"
check "dry-run : N1 node_modules toujours présents"                 present "$(present "$N1/node_modules/pkg/i.js")"
check "dry-run : seul N1 proposé par la passe 4"                    0 "$(grep '^WOULD-REMOVE-NM ' <<<"$DRY" | grep -vc '/n1-idle/' || true)"
check "dry-run : W15 (retiré par la passe 1) non recompté en passe 4" yes "$(grep -q '^NM-KEEP worktree-would-remove .*w15-regen' <<<"$DRY" && echo yes || echo no)"
EMPTY="$(cd "$R" && PRUNE_ROOTS='::' LOG_DIR="$FIX/logs/dry" bash "$SCRIPT" 2>&1)"
check "PRUNE_ROOTS sans entrée non vide : aucun worktree proposé"    0 "$(grep -c '^WOULD-REMOVE ' <<<"$EMPTY" || true)"
check "PRUNE_ROOTS sans entrée non vide : aucun cache proposé"      0 "$(grep -c '^WOULD-REMOVE-CACHE ' <<<"$EMPTY" || true)"
check "PRUNE_ROOTS sans entrée non vide : aucun node_modules proposé" 0 "$(grep -c '^WOULD-REMOVE-NM ' <<<"$EMPTY" || true)"
check "PRUNE_ROOTS sans entrée non vide : W3 hors périmètre (témoin)" yes "$(grep -q 'other-manager.*w3-clean' <<<"$EMPTY" && echo yes || echo no)"
check "dry-run : aucun état cron enregistré"                        absent "$(present "$STATE")"

# ---------------- 2. apply sans état PR lisible ----------------
before="$(snap_local)"
GHFAIL="$(cd "$R" && FAKE_GH_FAIL=1 LOG_DIR="$FIX/logs/ghfail" bash "$SCRIPT" --apply 2>&1)"; rc=$?
after="$(snap_local)"
echo "[gh en échec]"
check "gh en échec : code de sortie non nul"                     1 "$rc"
check "gh en échec : branches, registrations et dossiers inchangés" same "$([[ "$before" == "$after" ]] && echo same || echo changed)"
check "gh en échec : cause affichée"                             yes "$(grep -q 'FATAL' <<<"$GHFAIL" && echo yes || echo no)"
check "gh en échec : état cron en erreur, cadence quotidienne"     "error 93600" "$(st '"\(.status) \(.max_age_s)"')"
check "gh en échec : résumé nomme la cause"                       yes "$(st .summary | grep -q 'état des PR illisible' && echo yes || echo no)"

# ---------------- 2b. réglages : IDLE_NM_DAYS invalide, plafond PR_LIMIT ----------------
echo "[réglages]"
for v in 0 abc -3; do
  before="$(snap_local)"
  BAD="$(cd "$R" && IDLE_NM_DAYS="$v" LOG_DIR="$FIX/logs/ghfail" bash "$SCRIPT" --apply 2>&1)"; rc=$?
  after="$(snap_local)"
  check "IDLE_NM_DAYS=$v : arrêt (code 2)"                        2 "$rc"
  check "IDLE_NM_DAYS=$v : branches, registrations et dossiers inchangés" same "$([[ "$before" == "$after" ]] && echo same || echo changed)"
  check "IDLE_NM_DAYS=$v : N1 node_modules intacts"               present "$(present "$N1/node_modules/pkg/i.js")"
done
check "IDLE_NM_DAYS invalide : état cron en erreur, cause nommée" "error yes" "$(st '.status') $(st .summary | grep -q 'IDLE_NM_DAYS invalide' && echo yes || echo no)"
CAP="$(cd "$R" && PR_LIMIT=3 LOG_DIR="$FIX/logs/dry" bash "$SCRIPT" 2>&1)"
check "PR_LIMIT=3 (plafond atteint) : avertissement"              yes "$(grep -q '^WARN    gh pr list : plafond de 3 PR atteint' <<<"$CAP" && echo yes || echo no)"
check "PR tronquées : aucune dépendance proposée" 0 "$(grep -c '^WOULD-REMOVE-NM ' <<<"$CAP" || true)"
check "PR_LIMIT par défaut : aucun avertissement de plafond"      0 "$(grep -c 'plafond de' <<<"$DRY" || true)"
check "gh : --limit transmis (défaut 5000)"                       yes "$(grep -q -- '--limit 5000' "$FAKE_GH_CALLS" && echo yes || echo no)"

# ---------------- 3. apply ----------------
APPLY_OUT="$(cd "$R" && LOG_DIR="$FIX/logs/apply" LATE_WRITE_TARGET="$WT/w23-late" PATH="$FIX/shim:$PATH" bash "$SCRIPT" --apply 2>&1)"; rc=$?
echo "[apply]"
check "apply : code de sortie" 0 "$rc"
# État lu tout de suite : l'idempotence (section 4) l'écrase.
check "apply : W23 retrait refusé par git (témoin)"              1 "$(grep -c '^FAIL .*w23-late' <<<"$APPLY_OUT" || true)"
check "apply : état cron warn, 1 refus, cadence quotidienne"     "warn 1 93600" "$(st '"\(.status) \(.metrics.fails) \(.max_age_s)"')"
check "apply : worktrees retirés = lignes REMOVED"               "$(grep -c '^REMOVED ' <<<"$APPLY_OUT" || true)" "$(st .metrics.worktrees_removed)"
check "apply : caches retirés = lignes CACHE-REMOVED"            "$(grep -c '^CACHE-REMOVED ' <<<"$APPLY_OUT" || true)" "$(st .metrics.caches_removed)"
check "apply : branches supprimées comptées"                     yes "$([[ "$(st .metrics.branches_deleted)" -gt 0 ]] 2>/dev/null && echo yes || echo no)"
check "W1 RM + .playwright-mcp : worktree conservé"                 present "$(present "$WT/w1-rm")"
check "W1 RM + .playwright-mcp : travail non commité intact"        yes "$(grep -q 'TRAVAIL-NON-COMMITÉ' "$WT/w1-rm/r2.txt" 2>/dev/null && echo yes || echo no)"
check "W2 MD : worktree conservé"                                    present "$(present "$WT/w2-md")"
check "W3 propre, pointe=tête PR : worktree supprimé (témoin)"       absent "$(present "$WT/w3-clean")"
check "W3 : branche supprimée (témoin)"                              absent "$(branch feat/w3-clean)"
check "W4 seulement .playwright-mcp : worktree supprimé (témoin)"    absent "$(present "$WT/w4-pw")"
check "W5 commit après tête PR : branche conservée"                  present "$(branch feat/w5-extra)"
check "W5 : commit ajouté toujours référencé"                        yes "$(git -C "$R" branch --contains "$W5_EXTRA" 2>/dev/null | grep -q . && echo yes || echo no)"
check "W6 verrouillé : worktree conservé"                            present "$(present "$WT/w6-locked")"
check "W7 session active : worktree conservé"                        present "$(present "$WT/w7-active")"
check "W8 commit récent (racine ancienne) : worktree conservé"       present "$(present "$WT/w8-recent")"
check "W9 statut illisible : worktree conservé"                      present "$(present "$WT/w9-statuserr")"
check "W10 autre gestionnaire : worktree conservé"                   present "$(present "$FIX/worktrees/codex-w10")"
check "W11 dossier disparu : registration conservée (pas de prune global)" present "$(present "$R/.git/worktrees/w11-gone")"
check "W11 : branche conservée (KEEP tenu jusqu'au bout)"            present "$(branch feat/w11-gone)"
check "W13 autre gestionnaire, dossier disparu : registration conservée" present "$(present "$R/.git/worktrees/tg-w13")"
check "W14 .env ignoré (non régénérable) : worktree conservé"       present "$(present "$WT/w14-env")"
check "W14 : fichier ignoré intact"                                 yes "$(grep -q 'fixture-only-w14' "$WT/w14-env/.env" 2>/dev/null && echo yes || echo no)"
check "W14 : branche conservée"                                     present "$(branch feat/w14-env)"
check "W15 seulement caches/builds ignorés : supprimé (témoin)"     absent "$(present "$WT/w15-regen")"
check "W16 script local ignoré : worktree conservé"                 present "$(present "$WT/w16-localscript/local-scripts/probe.ts")"
check "W17 .env ignoré sous un dossier source « build/ » : worktree conservé" present "$(present "$WT/w17-srcbuild")"
check "W17 : fichier ignoré intact"                                 yes "$(grep -q 'fixture-only-w17' "$WT/w17-srcbuild/tools/build/.env" 2>/dev/null && echo yes || echo no)"
check "W18 sous-module peuplé : worktree conservé"                  present "$(present "$WT/w18-sub")"
check "W18 : commit local du sous-module toujours présent"          yes "$(git --git-dir="$W18_GD/modules/sub" cat-file -e "$W18_SUB_SHA^{commit}" 2>/dev/null && echo yes || echo no)"
check "W19 skip-worktree : worktree conservé"                       present "$(present "$WT/w19-skipwt")"
check "W19 : modification masquée intacte"                          yes "$(grep -q 'MASQUÉ-W19' "$WT/w19-skipwt/a.txt" 2>/dev/null && echo yes || echo no)"
check "W20 assume-unchanged : worktree conservé"                    present "$(present "$WT/w20-assume")"
check "W20 : modification masquée intacte"                          yes "$(grep -q 'MASQUÉ-W20' "$WT/w20-assume/a.txt" 2>/dev/null && echo yes || echo no)"
check "W21 « w21 » sans PR (même pointe) : worktree conservé"       present "$(present "$WT/w21")"
check "W21 « w21 sp » MERGED propre : worktree supprimé (témoin)"   absent "$(present "$WT/w21 sp")"
check "W22 attribution sans verrou : worktree conservé"             present "$(present "$WT/w22-claimed")"
check "W23 écriture tardive : worktree conservé"                    present "$(present "$WT/w23-late")"
check "W23 : écriture tardive intacte"                              yes "$(grep -q 'ÉCRITURE-TARDIVE' "$WT/w23-late/a.txt" 2>/dev/null && echo yes || echo no)"
check "W24 \$HOME/worktrees/claude-* MERGED propre : supprimé (témoin)" absent "$(present "$HOME/worktrees/claude-w24")"
check "W24 : branche supprimée"                                     absent "$(branch feat/w24-home)"
check "W28 scratchpad de session MERGED propre : supprimé (témoin)"  absent "$(present "$SP/w28-scratch")"
check "W28 : branche supprimée"                                     absent "$(branch feat/w28-scratch)"
check "W29 préfixe voisin : worktree conservé"                      present "$(present "$TMPDIR/claude-$(id -u)0/sess/w29-neighbour")"
check "W29 : branche conservée"                                     present "$(branch feat/w29-neighbour)"
check "W25 pointe = ancêtre de la tête PR : worktree supprimé (témoin)" absent "$(present "$WT/w25-behind")"
check "W25 : branche supprimée"                                     absent "$(branch feat/w25-behind)"
check "W26 tête PR inconnue localement : worktree conservé"         present "$(present "$WT/w26-unknown")"
check "W26 : branche conservée"                                     present "$(branch feat/w26-unknown)"
check "W27 PR ouverte : worktree et branche conservés"              present "$( [[ -e "$C/work.txt" ]] && branch feat/w27-caches || echo absent)"
check "W27 cache inactif ignoré (target/) : retiré"                 absent "$(present "$C/svc/target")"
check "W27 cache imbriqué : un seul retrait journalisé"             1 "$(grep -c '^CACHE-REMOVED .*w27-caches/svc/target' <<<"$APPLY_OUT" || true)"
check "W27 cache imbriqué : jamais traité seul"                    0 "$(grep -c 'w27-caches/svc/target/debug' <<<"$APPLY_OUT" || true)"
check "W27 .pytest_cache (s'ignore lui-même) : retiré"              absent "$(present "$C/tests/.pytest_cache")"
check "W27 cache écrit récemment : conservé"                        present "$(present "$C/svc2/target/o")"
check "W27 signature invalide : conservé"                           present "$(present "$C/fake/target/o")"
check "W27 dossier marqué non ignoré : fichier intact"              present "$(present "$C/notes/draft.md")"
check "W27 dossier marqué suivi : fichier intact"                   present "$(present "$C/tracked/keep.txt")"
check "W27 node_modules non parcouru : cache intact"                present "$(present "$C/node_modules/.cache/babel/CACHEDIR.TAG")"
check "W27 worktree imbriqué verrouillé : cache conservé"           present "$(present "$C/.claude/worktrees/inner/target/CACHEDIR.TAG")"
check "W6 verrouillé : cache conservé"                              present "$(present "$WT/w6-locked/target/CACHEDIR.TAG")"
check "W7 session active : cache conservé"                          present "$(present "$WT/w7-active/target/CACHEDIR.TAG")"
check "W10 autre gestionnaire : cache conservé"                     present "$(present "$FIX/worktrees/codex-w10/target/CACHEDIR.TAG")"
check "W22 attribution sans verrou : cache conservé"                present "$(present "$WT/w22-claimed/target/CACHEDIR.TAG")"
check "W18 sous-module peuplé : cache conservé"                     present "$(present "$WT/w18-sub/target/CACHEDIR.TAG")"
check "caches : aucun retrait en échec"                             0 "$(grep -c '^CACHE-FAIL ' <<<"$APPLY_OUT" || true)"
check "caches : bilan = 2 caches retirés"                           yes "$(grep -q 'caches ciblés=2 ' <<<"$APPLY_OUT" && echo yes || echo no)"
check "apply : node_modules retirés = lignes NM-REMOVED"         "$(grep -c '^NM-REMOVED ' <<<"$APPLY_OUT" || true)" "$(st .metrics.node_modules_removed)"
check "N1 inactif 10 j : 3 node_modules retirés, taille journalisée" 3 "$(grep -cE '^NM-REMOVED [0-9]+ octets .*/n1-idle/' <<<"$APPLY_OUT" || true)"
check "N1 : manifeste porte les retraits"                         3 "$(cat "$FIX"/logs/apply/* | grep -c '^NM-REMOVED .*/n1-idle/' || true)"
check "N1 : node_modules racine retiré"                           absent "$(present "$N1/node_modules")"
check "N1 : backend/node_modules retiré"                          absent "$(present "$N1/backend/node_modules")"
check "N1 : packages/a/node_modules retiré"                       absent "$(present "$N1/packages/a/node_modules")"
check "N1 : fichier suivi intact"                                 present "$(present "$N1/a.txt")"
check "N1 : estimation nette cron en octets" "$nm_expected" "$(st .metrics.node_modules_net_bytes)"
check "N1 : ne pas arrondir chaque dossier au Mio supérieur" "$((nm_expected / 1048576))" "$(st .metrics.node_modules_mb)"
check "N1 : lien extérieur intact" x "$(cat "$FIX/outside")"
for pair in "${nm_cases[@]}"; do
  check "apply : dépendances protégées $pair" present "$(present "$WT/${pair%:*}/node_modules/pkg/i.js")"
done
check "N10 : fichier non suivi intact" present "$(present "$WT/n10-notes/notes.txt")"
check "N1 : worktree et branche conservés"                        present "$(branch feat/n1-idle)"
check "N2 index récent : node_modules conservés"                  present "$(present "$WT/n2-index-recent/node_modules/pkg/i.js")"
check "N3 .package-lock.json récent : node_modules conservés"     present "$(present "$WT/n3-lock-recent/backend/node_modules/pkg/i.js")"
check "N4 verrouillé : node_modules conservés"                    present "$(present "$WT/n4-locked/node_modules/pkg/i.js")"
check "N5 attribution sans verrou : node_modules conservés"       present "$(present "$WT/n5-claimed/node_modules/pkg/i.js")"
check "N6 répertoire courant d'un processus : node_modules conservés" present "$(present "$WT/n6-cwd/node_modules/pkg/i.js")"
check "N7 fichier ouvert par un processus : node_modules conservés" present "$(present "$WT/n7-openfile/node_modules/pkg/i.js")"
check "N8 node_modules lien : lien intact"                        yes "$([[ -L "$WT/n8-links/node_modules" ]] && echo yes || echo no)"
check "N8 node_modules lien : cible intacte"                      present "$(present "$FIX/shared/node_modules/pkg/i.js")"
check "N8 parent backend/ lien : cible intacte"                   present "$(present "$FIX/shared/backend/node_modules/pkg/i.js")"
check "N8 parent lien : refus journalisé"                         yes "$(grep -q '^NM-KEEP symlinked-path .*n8-links/backend/node_modules' <<<"$APPLY_OUT" && echo yes || echo no)"
check "N9 autre gestionnaire : node_modules conservés"            present "$(present "$FIX/worktrees/codex-n9/node_modules/pkg/i.js")"
check "checkout principal : node_modules conservés"               present "$(present "$R/node_modules/pkg/i.js")"
check "node_modules : aucun retrait en échec"                     0 "$(grep -c '^NM-FAIL ' <<<"$APPLY_OUT" || true)"
ALL_OUT="$( { printf '%s\n' "$DRY" "$GHFAIL" "$APPLY_OUT"; cat "$FIX"/logs/*/* 2>/dev/null; } )"
check "journaux et sorties relus (témoin : W14 y figure)"           yes "$(grep -q 'w14-env' <<<"$ALL_OUT" && echo yes || echo no)"
check "valeur d'un fichier ignoré absente des sorties et journaux"  0 "$(grep -c 'fixture-only' <<<"$ALL_OUT" || true)"
check "nom d'un fichier ignoré absent des sorties et journaux"      0 "$(grep -c 'probe\.ts' <<<"$ALL_OUT" || true)"
check "W13 : commit détaché toujours référencé"                      yes "$(git -C "$R" worktree list --porcelain | grep -qx "HEAD $W13_SHA" && echo yes || echo no)"
check "W12 CLOSED non fusionnée : branche conservée"                 present "$(branch feat/w12-closed)"
check "B1 commit après tête PR : branche conservée"                  present "$(branch feat/b1-extra)"
check "B2 squash (pointe=tête PR) : branche supprimée (témoin)"      absent "$(branch feat/b2-squashed)"
check "B3 CLOSED avec commits : branche conservée"                   present "$(branch feat/b3-closed)"
check "B4 CLOSED déjà dans main : branche supprimée (témoin)"        absent "$(branch feat/b4-closed-in-main)"
check "B5 sans PR : branche conservée"                               present "$(branch feat/b5-nopr)"
check "B6 PR ouverte : branche conservée"                            present "$(branch feat/b6-open)"
check "gh : aucun appel autre que « pr list »"                       0 "$(grep -vc '^pr list ' "$FAKE_GH_CALLS" || true)"

check "session à la racine, chemin lié conservé" present "$(present "$WT/w51-mandat-ZQ")"
check "session à la racine, cache conservé" present "$(present "$WT/w51-mandat-ZQ/target/CACHEDIR.TAG")"
check "session à la racine, branche liée conservée" present "$(present "$WT/w52")"
check "session à la racine, branche sans worktree conservée" present "$(branch fix/mandat-ZQ-docs)"
check "PR ouverte prioritaire sur PR fusionnée plus récente" present "$(present "$WT/w53")"
check "PR d'un fork homonyme insuffisante" present "$(present "$WT/w54")"

check "session à la racine, dépendances inactives conservées" present "$(present "$WT/w52/backend/node_modules/pkg/i.js")"
# ---------------- 4. idempotence ----------------
AGAIN="$(cd "$R" && LOG_DIR="$FIX/logs/again" bash "$SCRIPT" --apply 2>&1)"; rc=$?
echo "[idempotence]"
check "2e apply : code de sortie"                   0 "$rc"
# BRANCH-DEL n'est écrit que dans le journal : les deux sources sont lues, avec un témoin.
check "1er apply : suppressions journalisées (témoin)" yes "$(cat "$FIX"/logs/apply/* 2>/dev/null | grep -qE '^BRANCH-DEL ' && echo yes || echo no)"
check "2e apply : aucune suppression supplémentaire" 0 "$( { printf '%s\n' "$AGAIN"; cat "$FIX"/logs/again/* 2>/dev/null; } | grep -cE '^(REMOVED|BRANCH-DEL) ' || true)"
check "2e apply : aucun échec de suppression"        0 "$(grep -c '^FAIL ' <<<"$AGAIN" || true)"
check "2e apply : aucun cache retiré"                0 "$(grep -c '^CACHE-REMOVED ' <<<"$AGAIN" || true)"
check "2e apply : gain nul" 0 "$(st .metrics.node_modules_net_bytes)"
check "2e apply : aucun node_modules retiré"         0 "$(grep -c '^NM-REMOVED ' <<<"$AGAIN" || true)"
check "2e apply : état cron revenu à ok, rien retiré" "ok 0 0 0" "$(st '"\(.status) \(.metrics.worktrees_removed) \(.metrics.branches_deleted) \(.metrics.fails)"')"

if [[ "${VERBOSE:-0}" == "1" ]]; then echo "--- sortie dry-run ---"; echo "$DRY"; echo "--- sortie apply ---"; echo "$APPLY_OUT"; echo "--- sortie gh en échec ---"; echo "$GHFAIL"; fi
if [[ "$FAIL" == "0" ]]; then echo "TOUS LES TESTS PASSENT"; else echo "TESTS EN ÉCHEC"; fi
exit "$FAIL"
