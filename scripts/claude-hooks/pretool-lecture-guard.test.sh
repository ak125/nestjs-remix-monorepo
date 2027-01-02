#!/usr/bin/env bash
# Tests de pretool-lecture-guard.sh. Traces fictives, dossier temporaire, aucun acces reseau.
set -uo pipefail
GUARD="$(cd "$(dirname "$0")" && pwd)/pretool-lecture-guard.sh"
T=$(mktemp -d); trap 'rm -rf -- "$T"' EXIT
R="$T/depot"; mkdir -p "$R/.claude/governance"; : > "$R/.claude/governance/journal-des-principes.md"
N=0
# Les cas tournent dans des tubes (sous-shells) : les comptes vont dans un fichier.
bon() { echo ok >> "$T/comptes"; }; mauvais() { echo ko >> "$T/comptes"; }
D=/x/docs-export/departements
S=/x/.claude/skills/automecanik-digital-intelligence
A=/x/.claude/skills/automecanik-pilotage
J=/x/.claude/governance/journal-des-principes.md
export LECTURE_GUARD_FICHES="$T/fiches"; mkdir "$T/fiches"; : > "$T/fiches/01-a.md"

use()  { N=$((N+1)); jq -nc --arg n "$1" --argjson i "$2" --argjson e "${3:-false}" --arg id "t$N" \
  '{type:"assistant",timestamp:(now|todate),message:{content:[{type:"tool_use",id:$id,name:$n,input:$i}]}},
   {type:"user",timestamp:(now|todate),message:{content:[{type:"tool_result",tool_use_id:$id,is_error:$e,content:"r"}]}}'; }
lu()   { use Read "$(jq -nc --arg p "$1" '{file_path:$p}')" "${2:-false}"; }
bash_() { use Bash "$(jq -nc --arg p "$1" '{command:$p}')"; }
skill() { use Skill "$(jq -nc --arg p "$1" '{skill:$p}')" "${2:-false}"; }
slash() { jq -nc --arg n "$1" '{type:"user",timestamp:(now|todate),message:{content:("<command-message>x</command-message>\n<command-name>/"+$n+"</command-name>")}}'; }
texte() { jq -nc --arg n "$1" '{type:"user",timestamp:(now|todate),message:{content:$n}}'; }

# cas <attendu> <nom> <outil> <chemin ou commande> ; trace sur stdin
cas() { cat > "$T/trace.jsonl"; lancer "$1" "$2" "$3" "$4" "$T/trace.jsonl"; }
lancer() {
  local rc=0
  jq -nc --arg o "$3" --arg v "$4" --arg t "$5" \
    --arg d "${CWD:-$R}" '{tool_name:$o,cwd:$d,transcript_path:$t,tool_input:(if $o=="Bash" then {command:$v} else {file_path:$v} end)}' \
    | bash "$GUARD" 2>"$T/err" || rc=$?
  if [ "$rc" = "$1" ]; then bon; else mauvais; echo "ECHEC ($rc, attendu $1) : $2"; cat "$T/err"; fi
}
G="$R/docs/gammes/filtre-a-huile/04-r1.md"; M="$R/docs/gammes/filtre-a-huile/08-medias.md"

cas 2 "gamme, rien lu" Write "$G" </dev/null
{ lu $D/06-contenu-editorial.md; skill automecanik-digital-intelligence; lu $A/13-ecrire-pour-google.md; lu $S/references/pages-r.md; lu $J; lu $S/references/gamme.md; } | cas 0 "gamme, tout lu" Write "$G"
{ lu $D/06-contenu-editorial.md; slash automecanik-digital-intelligence; lu $A/13-ecrire-pour-google.md; lu $S/references/pages-r.md; lu $J; lu $S/references/gamme.md; } | cas 0 "skill par commande tapee" Edit "$G"
{ lu $D/06-contenu-editorial.md; skill automecanik-digital-intelligence; } | cas 2 "procedure manquante" Write "$G"
grep -q 'references/gamme.md' "$T/err" && bon || { mauvais; echo "ECHEC : le message ne nomme pas la procedure"; }
{ lu $D/06-contenu-editorial.md; lu $S/references/gamme.md; } | cas 2 "skill manquant" Write "$G"
{ skill automecanik-digital-intelligence; lu $S/references/gamme.md; } | cas 2 "fiche manquante" Write "$G"
{ lu $D/06-contenu-editorial.md; skill automecanik-digital-intelligence true; lu $S/references/gamme.md; } | cas 2 "skill en erreur (Unknown skill)" Write "$G"
{ lu $D/06-contenu-editorial.md true; skill automecanik-digital-intelligence; lu $S/references/gamme.md; } | cas 2 "fiche en erreur" Write "$G"
texte "J'ai lu $D/06-contenu-editorial.md, charge automecanik-digital-intelligence et <command-name>/automecanik-digital-intelligence</command-name>, $S/references/gamme.md" | cas 2 "noms cites dans un texte" Write "$G"
bash_ "echo $D/06-contenu-editorial.md" | cas 2 "chemin affiche, pas lu" Bash "git commit -m x"
{ lu $D/13-commercial-et-ventes.md; skill automecanik-digital-intelligence; lu $S/references/gamme.md; } | cas 2 "mauvais departement" Write "$G"
{ lu $D/06-historique-de-la-fiche-avant-le-plan-v2.md; skill automecanik-digital-intelligence; lu $S/references/gamme.md; } | cas 2 "historique au lieu de la fiche" Write "$G"
{ bash_ "cat $D/06-historique-de-la-fiche-avant-le-plan-v2.md $D/06-contenu-editorial.md"; skill automecanik-digital-intelligence; lu $A/13-ecrire-pour-google.md; lu $S/references/pages-r.md; lu $J; lu $S/references/gamme.md; } | cas 0 "fiche et historique ensemble" Write "$G"
{ lu $D/08-media-et-fafa.md; skill automecanik-digital-intelligence; lu $S/references/gamme.md; } | cas 2 "medias : mauvaise procedure" Write "$M"
{ lu $D/08-media-et-fafa.md; skill automecanik-digital-intelligence; lu $S/references/medias.md; lu $J; } | cas 0 "medias : bonne procedure" Write "$M"
{ lu $D/09-knowledge-raw-et-wiki.md; skill wiki-proposal-writer; } | cas 0 "wiki" Write "$R/workspaces/wiki/a.md"
{ lu $D/09-knowledge-raw-et-wiki.md; skill autre-wiki-proposal-writer; } | cas 2 "skill au nom voisin" Write "$R/workspaces/wiki/a.md"
{ lu $D/10-catalogue-et-compatibilite.md; lu /x/.claude/skills/db-migration/SKILL.md; } | cas 2 "migration sans 12 ni 09" Write "$R/backend/supabase/migrations/1.sql"
{ lu $D/10-catalogue-et-compatibilite.md; lu /x/.claude/skills/db-migration/SKILL.md; lu $A/12-migration-sql.md; lu $A/09-gestes-reserves.md; } | cas 2 "migration, 10 sans sa ligne" Write "$R/backend/supabase/migrations/1.sql"
lu $D/10-catalogue-et-compatibilite.md | cas 2 "migration sans skill" Write "$R/backend/supabase/migrations/1.sql"
{ lu $D/23-ia-agents-et-automatisation.md; skill capability-acceptance; lu $A/11-tokens-code-mode.md; } | cas 0 "outillage, ligne du 23" Edit "$R/CLAUDE.md"
lu $D/23-ia-agents-et-automatisation.md | cas 2 "outillage, fiche 23 seule" Edit "$R/CLAUDE.md"
{ lu $D/13-commercial-et-ventes.md; lu $A/16-methodes-courtes.md; } | cas 0 "autre code, ligne du 13" Edit "$R/backend/src/a.ts"
cas 2 "autre code, rien lu" Edit "$R/backend/src/a.ts" </dev/null
cas 2 "dossier temporaire, rien lu" Write "$T/rapport.md" </dev/null
lu $D/08-media-et-fafa.md | cas 2 "video en dossier temporaire, fiche seule" Write "$T/scene.py"
{ lu $D/08-media-et-fafa.md; skill automecanik-digital-intelligence; lu $S/references/medias.md; lu $J; } | cas 0 "video en dossier temporaire, tout lu" Write "$T/scene.py"
cas 0 "memoire de Claude Code" Write "$T/.claude/projects/x/memory/a.md" </dev/null
use Read "$(jq -nc --arg p $D/13-commercial-et-ventes.md '{file_path:$p,limit:5}')" | cas 2 "lecture partielle" Write "$T/rapport.md"
bash_ "cat $D/13-commercial-et-ventes.md | head -5" | cas 2 "cat coupe" Write "$T/rapport.md"
{ lu $D/06-contenu-editorial.md; lu $D/03-priorites.md; } | cas 0 "deux fiches, une complete" Write "$T/rapport.md"
cas 2 "Bash ecrit par redirection" Bash "cat > a.py <<'X'" </dev/null
cas 2 "Bash sed -i" Bash "sed -i s/a/b/ f" </dev/null
cas 2 "Bash tee" Bash "echo a | tee f" </dev/null
cas 0 "Bash redirection vers rien" Bash "ls a 2>/dev/null; ls b >/dev/null 2>&1" </dev/null
cas 2 "mandat, rien lu" Write "$T/mandats/PB/rapport.md" </dev/null
{ lu $D/13-commercial-et-ventes.md; lu $A/16-methodes-courtes.md; } | cas 0 "mandat, fiche et methode lues" Write "$T/mandats/PB/rapport.md"
cas 0 "Bash de lecture" Bash "git log --oneline; cat a" </dev/null
cas 0 "Bash git commit-tree" Bash "git commit-tree x" </dev/null
cas 2 "commit sans fiche" Bash "cd $R && git -C . commit -m x" </dev/null
cas 2 "commit, option -c" Bash "git -c user.name=a commit -m x" </dev/null
bash_ "cat $D/13-commercial-et-ventes.md $A/16-methodes-courtes.md" | cas 0 "ecriture avec fiche et methode" Bash "echo a > frontend/x.ts"
{ lu $D/13-commercial-et-ventes.md; lu $A/16-methodes-courtes.md; printf '{"type":"assist'; } | cas 0 "derniere ligne en cours d'ecriture" Bash "echo a > frontend/x.ts"
# Les 24 departements : fiche seule refusee (sauf 03, sans procedure imposee), ligne complete acceptee.
while read -r nn sk pr; do
  seule=2; [ "$nn" = 03 ] && seule=0
  lu "$D/$nn-nom.md" | cas "$seule" "$nn, fiche seule" Write "$T/rapport.md"
  { lu "$D/$nn-nom.md"; [ "$sk" = - ] || skill "$sk"; for x in $pr; do lu "/x/$x"; done; } | cas 0 "$nn, ligne complete" Write "$T/rapport.md"
done <<'X'
01 - 16-methodes-courtes.md
02 - 09-gestes-reserves.md
03 -
04 - 14-reception-csv-ads.md
05 frontend-design .claude/governance/journal-des-principes.md
06 automecanik-digital-intelligence 13-ecrire-pour-google.md references/pages-r.md references/gamme.md .claude/governance/journal-des-principes.md
07 automecanik-digital-intelligence 10-seo-google.md 13-ecrire-pour-google.md
08 automecanik-digital-intelligence references/medias.md .claude/governance/journal-des-principes.md
09 - CERVEAU.md
10 vehicle-ops 10-seo-google.md
11 - .claude/governance/journal-des-principes.md
12 supplier-price-load ops/supplier-brand-price-load-procedure.md
13 - 16-methodes-courtes.md
14 - 16-methodes-courtes.md
15 - 16-methodes-courtes.md
16 supplier-price-load ops/supplier-brand-price-load-procedure.md
17 - 16-methodes-courtes.md
18 - 16-methodes-courtes.md
19 - 16-methodes-courtes.md
20 responsive-audit
21 runtime-truth-audit 09-gestes-reserves.md .claude/rules/deployment.md
22 project-state-report
23 capability-acceptance 11-tokens-code-mode.md
24 - 16-methodes-courtes.md
X
# Une lecture doit avoir eu lieu : cat sur autre chose, redirige, absent, ou simple mention.
F13="$D/13-commercial-et-ventes.md $A/16-methodes-courtes.md"
bash_ "cat notes.txt; ls $F13" | cas 2 "cat d'un autre fichier, chemins listes" Write "$T/rapport.md"
bash_ "cat $F13 > /dev/null" | cas 2 "cat vers rien" Write "$T/rapport.md"
bash_ "cat $F13 | md5sum" | cas 2 "cat vers un autre outil" Write "$T/rapport.md"
bash_ "cat $F13 || true" | cas 2 "cat protege par ||" Write "$T/rapport.md"
use Bash "$(jq -nc --arg p "cat $F13; true" '{command:$p}')" | jq -c 'if .type=="user" then .message.content[0].content="cat: x: No such file or directory" else . end' | cas 2 "cat de fichiers absents" Write "$T/rapport.md"
use Bash "$(jq -nc --arg p "cat $F13" '{command:$p}')" | jq -c 'if .type=="user" then .message.content[0].content="<persisted-output>\nOutput too large (48KB)" else . end' | cas 2 "cat coupe par l'outil" Write "$T/rapport.md"
{ lu $D/03-priorites.md; bash_ "cat > suivi.md <<X
$D/08-media-et-fafa.md automecanik-digital-intelligence $S/references/medias.md
X"; } | cas 2 "suivi qui nomme les fichiers" Write "$M"
bash_ "cd /x && cat $F13" | cas 0 "cat apres cd" Write "$T/rapport.md"
# Lecture par morceaux : il faut tout le fichier.
morceau() { use Read "$(jq -nc --arg p "$1" --argjson o "$2" --argjson l "$3" '{file_path:$p,offset:$o,limit:$l}')" \
  | jq -c --arg r "${5:-r}" --argjson o "$2" --argjson l "$3" --argjson t "$4" 'if .type=="user" then .message.content[0].content=$r | .toolUseResult={file:{startLine:$o,numLines:$l,totalLines:$t}} else . end'; }
{ morceau $D/13-commercial-et-ventes.md 1 100 150; morceau $D/13-commercial-et-ventes.md 101 50 150; lu $A/16-methodes-courtes.md; } | cas 0 "fiche lue en deux morceaux" Write "$T/rapport.md"
{ morceau $D/13-commercial-et-ventes.md 1 100 150; morceau $D/13-commercial-et-ventes.md 110 41 150; lu $A/16-methodes-courtes.md; } | cas 2 "morceaux avec un trou" Write "$T/rapport.md"
{ lu $D/11-expertise.md; morceau $J 220 60 873 "- **P52.** a
- **P53.** b"; } | cas 0 "regle P52 lue dans le journal" Write "$T/rapport.md"
{ lu $D/11-expertise.md; morceau $J 220 5 873 "- **P52.** a"; } | cas 2 "regle P52 coupee" Write "$T/rapport.md"
# Une lecture de la veille ne compte plus.
date_() { jq -c --arg d "$(date -u -d "$1" +%Y-%m-%dT%H:%M:%S.123Z)" '.timestamp=$d'; }
{ lu $D/13-commercial-et-ventes.md; lu $A/16-methodes-courtes.md; } | date_ '-2 hours' | cas 0 "lecture du jour" Write "$T/rapport.md"
{ lu $D/13-commercial-et-ventes.md; lu $A/16-methodes-courtes.md; } | date_ '-30 hours' | cas 2 "lecture de la veille" Write "$T/rapport.md"
# Par Bash, le dossier touche compte aussi.
lu $D/03-priorites.md | cas 2 "Bash sur une gamme" Bash "cat > docs/gammes/x/08-medias.md <<'X'
a
X"
lu $D/03-priorites.md | cas 2 "Bash sur une migration" Bash "sed -i s/a/b/ backend/supabase/migrations/1.sql"
lu $D/03-priorites.md | cas 2 "03 n'ecrit pas dans le depot" Edit "$R/frontend/app/a.tsx"
for c in 'cp a b' 'mv a b' 'perl -pi -e s/a/b/ f' 'patch -p1 f' 'git push origin x' 'git merge x' 'git cherry-pick x' 'gh pr create -t x' "ssh h 'echo a > b'"; do cas 2 "ecriture : $c" Bash "$c" </dev/null; done
for c in "awk '\$1>3' f" "git log --format='%an <%ae>'" "grep '=>' f" "psql -c 'select 1 where 2>1'" "node -e 'x=>x'"; do cas 0 "lecture : $c" Bash "$c" </dev/null; done
# Danger : la fiche 11 et P52 suffisent sur une gamme, jamais la fiche 11 seule.
{ lu $D/11-expertise.md; lu $J; } | cas 0 "danger, gamme" Write "$G"
{ lu $D/11-expertise.md; lu $J; } | cas 0 "danger, image" Write "$M"
lu $D/11-expertise.md | cas 2 "danger, fiche seule" Write "$G"
LECTURE_GUARD_FICHES="$T/vide" cas 2 "fiches absentes de la machine" Write "$G" </dev/null
grep -q 'Aucune fiche dans' "$T/err" && grep -q 'pilote' "$T/err" && bon || { mauvais; echo "ECHEC : sortie non dite"; }
LECTURE_GUARD_FICHES="$T/vide" cas 0 "fiches absentes, diagnostic libre" Bash "git status; cat a" </dev/null
# Seconde relecture : depot par Bash, commandes relayees, apostrophes, messages de l'outil.
for c in 'cat > frontend/app/a.tsx' 'cp a CLAUDE.md' 'cp /tmp/a /opt/automecanik/app/AGENTS.md' 'cd backend/supabase/migrations && sed -i s/a/b/ 1.sql' 'cd backend/supabase; cp a migrations/1.sql' 'echo a >> .github/workflows/ci.yml' 'sed -i s/a/b/ .claude/skills/x/scripts/a.mjs'; do
  lu $D/03-priorites.md | cas 2 "03 seule : $c" Bash "$c"
done
lu $D/03-priorites.md | cas 0 "03 copie une page du depot dehors" Bash "cat .claude/skills/x/SKILL.md > /tmp/copie.md"
cas 2 "corps relaye par bash" Bash "bash <<'X'
sed -i s/a/b/ f
X" </dev/null
cas 2 "corps relaye par ssh" Bash "ssh h bash -s <<'X'
sed -i s/a/b/ f
X" </dev/null
cas 2 "apostrophe francaise" Bash "echo \"l'essai\" > f.md; echo 'ok'" </dev/null
cas 0 "fleche entre guillemets" Bash 'grep "a => b" f' </dev/null
cas 2 "ecriture dans \$( )" Bash 'echo "$(echo a > f)"' </dev/null
sortie() { use Bash "$(jq -nc --arg p "$1" '{command:$p}')" | jq -c --arg r "$2" 'if .type=="user" then .message.content[0].content=$r else . end'; }
sortie "cat $F13" "a
(output truncated: 48000 characters)" | cas 2 "sortie coupee, autre forme" Write "$T/rapport.md"
sortie "cat $F13" "a
... [120 lines truncated] ..." | cas 2 "sortie coupee, lignes" Write "$T/rapport.md"
sortie "cat $F13" "Si l'outil repond « No such file or directory » ou « Output too large », relire." | cas 0 "texte qui cite une erreur" Write "$T/rapport.md"
bash_ "cd /x/docs-export/departements && cat 13-commercial-et-ventes.md && cat $A/16-methodes-courtes.md" | cas 0 "cat par chemin court" Write "$T/rapport.md"
bash_ "echo \"note ; cat $F13\"" | cas 2 "cat cite dans un echo" Write "$T/rapport.md"
# L'urgence du 11 ne vaut que pour les gammes.
for f in workspaces/marketing/a.md services/remotion-renderer/a.ts docs/pages/a.md; do
  { lu $D/11-expertise.md; lu $J; } | cas 2 "urgence hors gamme : $f" Write "$R/$f"
done
{ lu $D/06-contenu-editorial.md; skill automecanik-digital-intelligence; lu $S/references/gamme.md; } | cas 2 "gamme sans 13, pages-r ni P52" Write "$G"
# Copie de travail sous .claude/worktrees : le chemin dans la copie dit le chantier.
W=/opt/automecanik/app/.claude/worktrees/x
{ lu $D/05-design.md; skill frontend-design; lu $J; } | cas 0 "copie de travail, 05 complet" Bash "sed -i s/a/b/ $W/frontend/app/a.tsx"
{ lu $D/11-expertise.md; lu $J; } | cas 0 "copie de travail, urgence du 11" Bash "cd $W && sed -i s/a/b/ docs/gammes/x/04-r1.md"
lu $D/03-priorites.md | cas 2 "copie de travail, 03 seule" Bash "sed -i s/a/b/ $W/frontend/app/a.tsx"
# Avis de Codex : urgence limitee a docs/gammes, migration cumulee, preuve datee.
U() { lu $D/11-expertise.md; lu $J; }
MIG() { lu /x/.claude/skills/db-migration/SKILL.md; lu $A/12-migration-sql.md; lu $A/09-gestes-reserves.md; }
SQL="$R/backend/supabase/migrations/1.sql"
U | cas 2 "11 et P52, frontend" Edit "$R/frontend/app/a.tsx"
U | cas 2 "11 et P52, prefixe voisin" Write "$R/docs/gammes-annexes/a.md"
U | cas 2 "11 et P52, lot mixte" Bash "sed -i s/a/b/ docs/gammes/x/04-r1.md frontend/app/a.tsx"
U | cas 0 "11 et P52, rapport hors depot" Write "$T/rapport.md"
U | cas 2 "11 et P52, cible inconnue" Bash 'cp a $DEST/b'
U | cas 2 "11 et P52, migration" Write "$SQL"
{ U; MIG; } | cas 0 "11, migration avec les trois lectures" Write "$SQL"
{ lu $D/03-priorites.md; MIG; } | cas 2 "03, migration" Write "$SQL"
{ lu $D/06-contenu-editorial.md; MIG; } | cas 2 "06 sans sa ligne, migration" Write "$SQL"
{ lu $D/10-catalogue-et-compatibilite.md; skill vehicle-ops; lu $A/10-seo-google.md; MIG; } | cas 0 "10 complet, migration" Write "$SQL"
U | jq -c 'del(.timestamp)' | cas 2 "preuves sans date" Write "$G"
# Commit : les fichiers indexes du bon depot disent le chantier.
V="$T/depot-git"; mkdir -p "$V/.claude/governance" "$V/docs/gammes/x" "$V/frontend" "$V/backend/supabase/migrations"
g() { git -C "$V" -c user.name=t -c user.email=t@t "$@" >/dev/null 2>&1; }
git init -q -b main "$V"; : > "$V/.claude/governance/journal-des-principes.md"; : > "$V/frontend/a.ts"; g add -A; g commit -m a; g update-ref refs/remotes/origin/main HEAD
echo a > "$V/docs/gammes/x/04-r1.md"; g add -A
U | cas 0 "commit du 11, gamme seule" Bash "git -C $V commit -m x"
U | cas 0 "commit du 11 apres cd" Bash "cd $V && git commit -m x"
U | CWD="$V" cas 0 "commit du 11, dossier courant" Bash "git commit -m x"
U | cas 2 "commit du 11, depot inconnu" Bash 'cd $W && git commit -m x'
echo b > "$V/frontend/a.ts"
U | cas 0 "fichier modifie mais non indexe" Bash "git -C $V commit -m x"
U | cas 2 "commit -a du 11, lot mixte" Bash "git -C $V commit -am x"
g add -A; U | cas 2 "commit du 11, lot mixte" Bash "git -C $V commit -m x"
U | cas 2 "fusion du 11" Bash "git -C $V merge x"
g reset -q; g add docs; g commit -m gamme
U | cas 0 "push du 11, gamme seule" Bash "git -C $V push origin main"
lu $D/03-priorites.md | cas 2 "push du 03" Bash "git -C $V push origin main"
g add frontend; g commit -m front; U | cas 2 "push du 11, lot mixte" Bash "git -C $V push origin main"
echo c > "$V/backend/supabase/migrations/1.sql"; g add -A
{ lu $D/13-commercial-et-ventes.md; lu $A/16-methodes-courtes.md; } | cas 2 "commit d'une migration, lectures absentes" Bash "git -C $V commit -m x"
{ lu $D/13-commercial-et-ventes.md; lu $A/16-methodes-courtes.md; MIG; } | cas 0 "commit d'une migration, tout lu" Bash "git -C $V commit -m x"
# Seconde copie : ce que git retient vraiment, et non ce qui est indexe ou courant.
V="$T/depot-git2"; mkdir -p "$V/.claude/governance" "$V/docs/gammes/x" "$V/frontend" "$V/backend/supabase/migrations"
git init -q -b main "$V"; : > "$V/.claude/governance/journal-des-principes.md"; : > "$V/frontend/a.ts"; : > "$V/backend/supabase/migrations/1.sql"; : > "$V/docs/gammes/x/04-r1.md"
g add -A; g commit -m a; g update-ref refs/remotes/origin/main HEAD; git -C "$V" config user.name t; git -C "$V" config user.email t@t
C13() { lu $D/13-commercial-et-ventes.md; lu $A/16-methodes-courtes.md; }
TOUT() { lu $D/06-contenu-editorial.md; skill automecanik-digital-intelligence; lu $A/13-ecrire-pour-google.md; lu $S/references/pages-r.md; lu $J; lu $S/references/gamme.md; MIG; }
DOC="docs/gammes/x/04-r1.md"; MSQL="backend/supabase/migrations/1.sql"
echo b > "$V/$DOC"; g add docs; echo b > "$V/frontend/a.ts"; echo b > "$V/$MSQL"
dans() { CWD="$V" cas "$@"; }
MSG=$'git commit -m "$(cat <<\'EOF\'\nTitre\n\ncorps frontend/a.ts\nEOF\n)"'
for c in "git commit -m x" "git commit -qm 'deux mots'" "git commit -m x -- $DOC" "git commit -m x $DOC" "git commit -F /tmp/msg" "$MSG" "$MSG -- $DOC" "git add $DOC && git commit -m x" "git add docs; git commit -m x 2>&1 | tail -2" "git add --sparse docs/gammes/x/* && git commit --reset-author -qF /tmp/m" "git config user.name; git commit -m x" "git status && git commit -m x > /dev/null"; do
  U | dans 0 "11, document seul : $c" Bash "$c"; done
for c in "git commit -m x -- frontend/a.ts" "git commit -m x frontend/a.ts" "$MSG -- frontend/a.ts" "git commit -i -m x frontend/a.ts" "git commit -am x" "git commit --all -m x" "git add frontend && git commit -m x" "git add -A && git commit -m x" "git add . ; git commit -m x"; do
  U | dans 2 "11, frontend retenu : $c" Bash "$c"
  TOUT | dans 0 "06 et migration, lus : $c" Bash "$c"; done
C13 | dans 2 "migration nommee, lectures absentes" Bash "git commit -m x -- $MSQL"
TOUT | dans 0 "migration nommee, tout lu" Bash "git commit -m x -- $MSQL"
# Selection non etablie : a preciser, meme avec une ligne complete.
for c in "git stash && git commit -m x" "git reset -q; git commit -m x" "git config core.worktree /a && git commit -m x" "git commit -p -m x" "git commit --pathspec-from-file=l -m x" "git commit -m x -- absent.ts" "GIT_INDEX_FILE=i git commit -m x" "git --git-dir=/a commit -m x" "git checkout autre && git push" 'git commit -m x -- $F' "git push --all origin" "git push origin absente" "git push --mirror" "git merge absente" "git apply -" 'cp a $DEST/b'; do
  TOUT | dans 2 "a preciser : $c" Bash "$c"
  grep -q 'non etablis' "$T/err" && bon || { mauvais; echo "ECHEC : message pour $c"; }; done
# Formes rares : commande a reecrire, meme melangees a un document permis.
M2="backend/supabase/migrations/2 essai.sql"; echo b > "$V/$M2"; g add "$M2"
for c in "git commit -m x -- \"$M2\" $DOC" "git commit -m x -- '$M2' $DOC" "git commit -m x -- ${M2// /\\ } $DOC" "git add '$M2' $DOC && git commit -m x" "bash -c 'git commit -m x -- \"$M2\" $DOC'" "git add -f -- $DOC && git commit -m x" "git add --force docs; git commit -m x" "git commit -m x -- absent.ts $DOC"; do
  TOUT | dans 2 "forme rare : $c" Bash "$c"
  grep -q 'non etablis' "$T/err" && bon || { mauvais; echo "ECHEC : message pour $c"; }; done
U | dans 0 "message a plusieurs mots" Bash "git commit -m \"deux mots; et (trois)\" -- $DOC"
for c in "git commit -q -m 'fix: poulie d'\\''arbre (a cames); l'\\''alias > rien' -m 'deux' -- $DOC" "git commit -m 'sans {accolade}' $DOC"; do U | dans 0 "message : $c" Bash "$c"; done
U | dans 2 "message a apostrophe, frontend nomme" Bash "git commit -q -m 'poulie d'\\''arbre' -- frontend/a.ts"
g rm -q --cached "$M2"; rm "$V/$M2"
# Essais a blanc et abandons : libres.
for c in "git commit --dry-run --short -m x -- frontend/a.ts" "git push --dry-run origin main" "git merge --abort" "git apply --check p.diff"; do dans 0 "libre : $c" Bash "$c" </dev/null; done
# Variable posee dans la commande : suivie jusqu'au fichier.
U | dans 0 "rapport, dossier temporaire en variable" Bash 'T=$(mktemp -d); echo a > $T/r.txt'
U | dans 0 "rapport, chemin en variable" Bash 'O=/tmp/rapports && echo a > "${O}/r.txt"'
U | dans 0 "variable qui en cite une autre" Bash 'M=/tmp/n; F=$M/r.md; echo a > $F'
U | dans 2 "frontend en variable" Bash 'F=frontend; echo a > $F/a.ts'
# Un renommage porte aussi l'ancien fichier.
g stash -q; g checkout -q -b renomme; g mv $MSQL docs/gammes/x/1.sql
U | dans 2 "renommage d'une migration" Bash "git commit -m x"
g reset -q --hard; g checkout -q main
# Envois : la branche nommee, pas la branche courante.
g checkout -q -b gamme; echo c > "$V/$DOC"; g commit -qam gamme
g checkout -q -b sql; echo c > "$V/$MSQL"; g commit -qam sql; g checkout -q gamme
for c in "git push" "git push origin gamme" "git push -u origin HEAD" "git push origin gamme:refs/heads/x" "git push origin :vieille" "git push origin --delete vieille" "gh pr create -t x -b y" "gh pr create --head gamme -t x"; do U | dans 0 "11, envoi du document : $c" Bash "$c"; done
for c in "git push origin sql" "git push origin gamme sql" "git push origin +sql:x" "gh pr create --head sql -t x" "git merge sql" "git cherry-pick sql"; do
  U | dans 2 "11, migration envoyee : $c" Bash "$c"
  C13 | dans 2 "13 sans les lectures : $c" Bash "$c"
  TOUT | dans 0 "06, tout lu : $c" Bash "$c"; done
g checkout -q sql
U | dans 0 "11, document envoye depuis l'autre branche" Bash "git push origin gamme"
U | dans 2 "11, branche courante avec migration" Bash "git push"
C13 | dans 0 "main reprise par fusion" Bash "git merge origin/main"
git -C "$V" config push.default matching
TOUT | dans 2 "push sans branche, reglage large" Bash "git push"
git -C "$V" config --unset push.default
for c in "branch.sql.pushRemote secondaire" "remote.pushDefault secondaire" "remote.secondaire.push refs/heads/sql:refs/heads/sql" "remote.origin.mirror true"; do
  git -C "$V" config ${c% *} "${c#* }"
  TOUT | dans 2 "push sans branche : $c" Bash "git push"
  TOUT | dans 0 "branche nommee : $c" Bash "git push origin sql"
  git -C "$V" config --unset "${c% *}"; done
# Fusion en cours : ce qui vient seulement de l'autre cote n'est pas a nous.
g checkout -q gamme; git -C "$V" merge -q --no-commit --no-ff sql >/dev/null 2>&1
U | dans 0 "fin de fusion, rien a nous" Bash "git commit --no-edit"
echo d > "$V/frontend/a.ts"; g add frontend
U | dans 2 "fin de fusion, frontend ajoute" Bash "git commit --no-edit"
g merge --abort; g reset -q --hard
# Preuves : 24 heures au plus, jamais dans le futur, date possible.
a_date() { jq -c --arg d "$1" '.timestamp=$d'; }
dans_s() { jq -nr --argjson s "$1" 'now + $s | floor | todate'; }
U | a_date "$(dans_s 90000)" | cas 2 "preuve a venir, 25 h" Write "$G"
U | a_date "$(dans_s 60)" | cas 2 "preuve a venir, une minute" Write "$G"
U | a_date "$(dans_s 0)" | cas 0 "preuve de maintenant" Write "$G"
U | a_date "$(dans_s -86340)" | cas 0 "preuve de 23 h 59" Write "$G"
U | a_date "$(dans_s -86401)" | cas 2 "preuve de plus de 24 h" Write "$G"
# Un reglage passe dans la commande : portee a preciser, meme avec toutes les lectures.
for c in "git -c remote.pushDefault=secondaire -c remote.secondaire.push=refs/heads/sql:refs/heads/sql push" "git -c push.default=matching push" "git -c core.worktree=/a commit -m x" "git --config-env=push.default=X push" "git -cpush.default=matching push" "GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=push.default GIT_CONFIG_VALUE_0=matching git push" "export GIT_CONFIG_GLOBAL=/a; git push"; do
  TOUT | dans 2 "reglage dans la commande : $c" Bash "$c"
  grep -q 'non etablis' "$T/err" && bon || { mauvais; echo "ECHEC : message pour $c"; }; done
for c in "git -c user.name=t -c user.email=t@t push origin sql" "GIT_AUTHOR_NAME=t git push origin sql" "export GIT_COMMITTER_NAME=t; git push origin sql"; do TOUT | dans 0 "identite : $c" Bash "$c"; done
# La fraction de seconde compte, aux deux bornes, pour la lecture comme pour le resultat.
frac() { jq -nr --argjson s "$1" --arg f "$2" 'now + $s | floor | todate | sub("Z$"; $f + "Z")'; }
pile() { while [ "$(date +%-N)" -gt 300000000 ]; do sleep 0.05; done; }
pile; U | a_date "$(frac 0 .999)" | cas 2 "preuve a venir, meme seconde" Write "$G"
pile; U | jq -c --arg d "$(frac 0 .999)" 'if .type=="user" then .timestamp=$d else . end' | cas 2 "resultat a venir, meme seconde" Write "$G"
pile; U | a_date "$(frac -86400 .999)" | cas 0 "moins de 24 h, a la fraction pres" Write "$G"
pile; U | a_date "$(frac -86400 .000)" | cas 2 "24 h passees, a la fraction pres" Write "$G"
U | a_date "2026-02-31T10:00:00Z" | cas 2 "date impossible" Write "$G"
U | jq -c --arg d "$(dans_s 90000)" 'if .type=="user" then .timestamp=$d else . end' | cas 2 "resultat a venir" Write "$G"
# Le programme de sed ou perl n'est pas un fichier.
for c in "sed -i 's/a b/c; d/' docs/gammes/x/a.md" "sed -i -e s/a/b/ docs/gammes/x/a.md" "perl -pi -e 's/a/b/' docs/gammes/x/a.md"; do U | cas 0 "11 : $c" Bash "$c"; done
U | cas 2 "11 : sed sur le frontend" Bash "sed -i 's/a b/c; d/' frontend/a.ts"
# Une panne de la garde refuse aussi.
mkdir "$T/casse"; sed 's/^FICHES=.*/false/' "$GUARD" > "$T/casse/g.sh"
rc=0; echo '{"tool_name":"Bash","tool_input":{"command":"a > b"}}' | bash "$T/casse/g.sh" 2>"$T/err" || rc=$?
[ "$rc" = 2 ] && grep -q panne "$T/err" && bon || { mauvais; echo "ECHEC : panne ($rc)"; }
lancer 2 "trace absente" Bash "git commit -m x" "$T/absente"
rc=0; echo 'pas du json' | bash "$GUARD" 2>/dev/null || rc=$?
[ "$rc" = 2 ] && bon || { mauvais; echo "ECHEC : enveloppe illisible"; }

ok=$(grep -c ok "$T/comptes"); ko=$(grep -c ko "$T/comptes")
echo "$ok reussis, $ko echecs"; [ "$ko" = 0 ] && [ "$ok" = 346 ]
