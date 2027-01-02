#!/usr/bin/env bash
# Tests de codex-controleur.sh, sans réseau ni Codex réel : dépôt d'origine nu local, faux `gh`
# (liste des PR fusionnées) et faux `codex` (version, constats, quota, échec) dans $FIX/bin.
# Usage : bash scripts/ops/codex-controleur/codex-controleur.test.sh
# Apostrophes typographiques voulues dans les textes français.
# shellcheck disable=SC1112
set -euo pipefail

ICI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT="$ICI/codex-controleur.sh"
FIX="$(mktemp -d)"
trap '[[ -n "${GARDER:-}" ]] || rm -rf "$FIX"' EXIT
export GIT_CONFIG_GLOBAL="$FIX/gitconfig" GIT_CONFIG_NOSYSTEM=1
git config --global user.name test; git config --global user.email test@example.invalid
git config --global commit.gpgsign false; git config --global init.defaultBranch main

ok=0; ko=0
check() { if [[ "$2" == "$3" ]]; then ok=$((ok + 1)); else ko=$((ko + 1)); echo "ÉCHEC $1 : attendu « $3 », obtenu « $2 »"; fi; }
contient() { if grep -qF -- "$3" "$2" 2> /dev/null; then ok=$((ok + 1)); else ko=$((ko + 1)); echo "ÉCHEC $1 : « $3 » absent de $2"; fi; }
absent() { if ! grep -qF -- "$3" "$2" 2> /dev/null; then ok=$((ok + 1)); else ko=$((ko + 1)); echo "ÉCHEC $1 : « $3 » présent dans $2"; fi; }

# --- Dépôt : origine nue + clone de travail, trois « PR » fusionnées (une avec package-lock.json) ---
git init -q --bare "$FIX/origine.git"
git clone -q "$FIX/origine.git" "$FIX/depot" 2> /dev/null
mkdir -p "$FIX/depot/scripts/cron"
cp "$ICI/../../cron/lib-supabase-report.sh" "$FIX/depot/scripts/cron/"
echo base > "$FIX/depot/a.txt"; git -C "$FIX/depot" add -A; git -C "$FIX/depot" commit -qm base
declare -A SHA
for n in 101 102 103; do
  echo "pr $n" >> "$FIX/depot/a.txt"
  [[ "$n" != 101 ]] || echo '{"lock":"énorme"}' > "$FIX/depot/package-lock.json"
  git -C "$FIX/depot" add -A; git -C "$FIX/depot" commit -qm "feat: PR $n"
  SHA[$n]="$(git -C "$FIX/depot" rev-parse HEAD)"
done
git -C "$FIX/depot" push -q origin main 2> /dev/null
jq -n --arg a "${SHA[101]}" --arg b "${SHA[102]}" --arg c "${SHA[103]}" '[
  {number:103, title:"PR 103", mergedAt:"2026-11-19T09:00:00Z", mergeCommit:{oid:$c}},
  {number:101, title:"PR 101", mergedAt:"2026-11-19T07:00:00Z", mergeCommit:{oid:$a}},
  {number:102, title:"PR 102", mergedAt:"2026-11-19T08:00:00Z", mergeCommit:{oid:$b}}]' > "$FIX/prs.json"

# --- Faux outils ---
mkdir -p "$FIX/bin"
# Faux gh fidèle au vrai sur la résolution du dépôt : sans -R ni GH_REPO, il lit le dépôt du
# répertoire courant et échoue hors dépôt avec le message de gh 2.101.0 (mandat EF) ; avec -R, il
# n'accepte que l'URL du remote origin du dépôt de travail. « pr list » applique, comme le vrai,
# le filtre de date « merged:>=<ISO> » de --search.
cat > "$FIX/bin/gh" <<'EOF'
#!/usr/bin/env bash
echo "$*" >> "$FIX/gh.log"
if [[ "${1:-}" == "-R" ]]; then
  [[ "$2" == "$FIX/origine.git" ]] || { echo "dépôt inattendu : $2" >&2; exit 1; }
  shift 2
elif [[ -z "${GH_REPO:-}" ]] && ! git rev-parse --git-dir > /dev/null 2>&1; then
  echo "failed to run git: fatal: not a git repository (or any of the parent directories): .git" >&2
  exit 1
fi
case "$1 $2" in
  "pr list")
    s=""; prev=""; for a in "$@"; do [[ "$prev" == "--search" ]] && s="$a"; prev="$a"; done
    d=""; [[ "$s" != "merged:>="* ]] || d="${s#merged:>=}"
    jq --arg d "$d" 'map(select(.mergedAt >= $d))' "$FIX/prs.json" ;;
  "pr view") jq -r --argjson n "$3" '.[]|select(.number==$n)|.mergedAt' "$FIX/prs.json" ;;
  *) exit 1 ;;
esac
EOF
cat > "$FIX/bin/codex" <<'EOF'
#!/usr/bin/env bash
if [[ "${1:-}" == "--version" ]]; then echo "codex-cli ${FAUX_VERSION:-0.177.1}"; exit 0; fi
out=""; prev=""; for a in "$@"; do [[ "$prev" == "-o" ]] && out="$a"; prev="$a"; done
prompt="${*: -1}"
objet="$(sed -n 's/^PR #\([0-9]*\) fusionnée.*/\1/p;s/.*lot « \([^»]*\) ».*/lot-\1/p' <<< "$prompt" | head -n1)"
{ echo "=== objet $objet"; printf '%s\n' "$@" | head -n -1; echo "GH_TOKEN=${GH_TOKEN:+présent}"; echo "GITHUB_TOKEN=${GITHUB_TOKEN:+présent}";
  echo "STDIN:"; cat; } >> "$FIX/codex.log"
echo '{"type":"thread.started"}'
if [[ -f "$FIX/quota" && "$objet" == "$(cat "$FIX/quota")" ]]; then
  echo '{"type":"turn.failed","error":{"message":"You have hit your usage limit (usage_limit_reached)"}}'
  echo "ERROR: usage_limit_reached" >&2; exit 1
fi
if [[ -f "$FIX/panne" && "$objet" == "$(cat "$FIX/panne")" ]]; then echo "erreur de transport" >&2; exit 1; fi
# Échec après consommation : un tour terminé avec ses compteurs, puis sortie en erreur sans constats.
if [[ -f "$FIX/conso-echec" && "$objet" == "$(cat "$FIX/conso-echec")" ]]; then
  echo '{"type":"turn.completed","usage":{"input_tokens":1000,"cached_input_tokens":900,"output_tokens":50,"reasoning_output_tokens":20}}'
  echo "erreur après consommation" >&2; exit 1
fi
# Interruption : le passage est tué (SIGKILL, comme un arrêt forcé par systemd) avant tout compteur.
if [[ -f "$FIX/interrompu" && "$objet" == "$(cat "$FIX/interrompu")" ]]; then kill -KILL "$PPID"; exit 137; fi
# Copie de premier niveau impossible (disque plein, droits) : le dossier de l'objet, parent de
# tentatives/, devient non inscriptible pendant le passage ; la tentative reste inscriptible.
if [[ -f "$FIX/publication-ko" && "$objet" == "$(cat "$FIX/publication-ko")" ]]; then
  chmod 500 "$(dirname "$(dirname "$(dirname "$out")")")"
fi
# Texte d'un fichier lu qui contient les mots du quota : ne doit pas déclencher l'arrêt.
echo '{"type":"item.completed","item":{"type":"command_execution","aggregated_output":"QUOTA_RE=usage_limit_reached"}}'
echo '{"type":"turn.completed","usage":{"input_tokens":1000,"cached_input_tokens":900,"output_tokens":50,"reasoning_output_tokens":20}}'
preuve="e"; [[ -f "$FIX/sensible" && "$objet" == "$(cat "$FIX/sensible")" ]] && preuve="client jean.dupont@exemple.fr"
jq -n --arg o "$objet" --arg p "$preuve" '{findings:[{file:"a.txt",line:1,severity:"medium",category:"bug",title:("constat "+$o),
  evidence:$p,proposed_fix:"f",confidence:"high"}], files_read:["a.txt"], notes:""}' > "$out"
# Constat inexploitable : une transformation jq de la sortie valide.
if [[ -f "$FIX/constat-ko" ]]; then jq "$(cat "$FIX/constat-ko")" "$out" > "$out.ko" && mv -f "$out.ko" "$out"; fi
EOF
chmod +x "$FIX/bin/gh" "$FIX/bin/codex"

# Lancement depuis un répertoire hors dépôt, comme l'unité systemd (démarrée dans $HOME).
mkdir -p "$FIX/hors-depot"
lance() { # dossier d'état, puis arguments ; affiche le code de sortie
  local etat="$1"; shift
  (cd "$FIX/hors-depot" && env FIX="$FIX" PATH="$FIX/bin:$PATH" GH_TOKEN=jeton-de-test GITHUB_TOKEN=jeton-de-test \
    XDG_STATE_HOME="$FIX/state-$(basename "$etat")" CODEX_CONTROLEUR_DEPOT="$FIX/depot" \
    CODEX_CONTROLEUR_ETAT="$etat" "${FAUX[@]}" bash "$SCRIPT" "$@" > "$etat.out" 2>&1) && echo 0 || echo $?
}
FAUX=()
faites() { jq -c '[.faites[] | select(.statut=="relue") | .pr]' "$1/curseur.json"; }
cron() { jq -r '.status' "$FIX/state-$(basename "$1")/automecanik/cron/codex-controleur.json"; }

# 1. Sans curseur : code 6, rien relu.
E="$FIX/e1"
check "sans curseur" "$(lance "$E" quotidien)" 6
contient "sans curseur, message" "$E.out" "curseur absent"

# 2. init : format vérifié, double init refusée.
check "init format" "$(lance "$E" init --depuis 2026-11-19)" 2
check "init" "$(lance "$E" init --depuis 2026-11-19T06:30:00Z)" 0
check "init deux fois" "$(lance "$E" init --depuis 2026-11-18T00:00:00Z)" 1
check "curseur intact" "$(jq -r .depuis "$E/curseur.json")" "2026-11-19T06:30:00Z"

# 3. Version inattendue : code 4, rien relu, état « error ».
FAUX=(FAUX_VERSION=0.170.0)
check "version" "$(lance "$E" quotidien)" 4
contient "version, message" "$E.out" "version de Codex inattendue"
check "version, rien relu" "$(faites "$E")" "[]"
check "version, rapport" "$(cron "$E")" "error"
[[ ! -e "$FIX/codex.log" ]] && check "version, Codex non lancé" ok ok || check "version, Codex non lancé" lancé "non lancé"
FAUX=()

# 4. Quota à la PR 102 : 101 relue, arrêt code 5, curseur sur 101 ; reprise : 102 et 103 seules.
echo 102 > "$FIX/quota"
check "quota" "$(lance "$E" quotidien)" 5
contient "quota, message" "$E.out" "quota Codex épuisé à la PR #102"
check "quota, curseur" "$(faites "$E")" "[101]"
check "quota, depuis" "$(jq -r .depuis "$E/curseur.json")" "2026-11-19T07:00:00Z"
check "quota, rapport" "$(cron "$E")" "warn"
rm -f "$FIX/quota"; : > "$FIX/codex.log"
check "reprise" "$(lance "$E" quotidien)" 0
check "reprise, curseur" "$(faites "$E")" "[101,102,103]"
check "reprise, objets relus" "$(grep -c '^=== objet ' "$FIX/codex.log")" 2
absent "reprise, 101 non relue" "$FIX/codex.log" "=== objet 101"
check "reprise, rapport" "$(cron "$E")" "ok"
J="$E/bruts/$(date -u +%Y-%m-%d)"
contient "résumé écrit" "$E/resume-$(date -u +%Y-%m-%d).md" "constat 103"
check "méta, tokens" "$(jq -r '.entree,.cache' "$J/pr103/meta.json" | paste -sd/)" "1000/900"
check "méta, consigne" "$(jq -r .consigne_sha256 "$J/pr103/meta.json")" "$(sha256sum "$ICI/consigne.md" | cut -d' ' -f1)"
# Texte « usage_limit_reached » lu dans un fichier par Codex : pas pris pour un quota (103 relue).

# Dépôt GitHub explicite : chaque appel gh porte -R <origin du dépôt de travail> (mandat EF).
check "gh, dépôt explicite (pr list)" "$(grep -c "^-R $FIX/origine.git pr list " "$FIX/gh.log")" "$(grep -c 'pr list ' "$FIX/gh.log")"

# 5. Plus rien de neuf : code 0, Codex non lancé.
: > "$FIX/codex.log"
check "rien de neuf" "$(lance "$E" quotidien)" 0
check "rien de neuf, Codex non lancé" "$(wc -c < "$FIX/codex.log")" 0

# 6. Cadre de lecture seule : options présentes, jetons GitHub retirés de l'environnement de Codex.
L="$FIX/codex-cadre.log"; : > "$FIX/codex.log"
E2="$FIX/e2"; lance "$E2" init --depuis 2026-11-19T00:00:00Z > /dev/null
check "cadre, passage" "$(lance "$E2" quotidien --max 1)" 0
cp "$FIX/codex.log" "$L"
for opt in "-s" "read-only" "--ignore-user-config" "--ignore-rules" "--ephemeral" "--json" \
  'default_permissions="controleur"' 'approval_policy="never"' "shell_environment_policy.inherit=\"core\"" "--output-schema" \
  "--disable" "plugins" "hooks" "gpt-6.3-astra" 'model_reasoning_effort="high"'; do
  contient "cadre, option $opt" "$L" "$opt"
done
absent "cadre, GH_TOKEN retiré" "$L" "GH_TOKEN=présent"
absent "cadre, GITHUB_TOKEN retiré" "$L" "GITHUB_TOKEN=présent"
absent "cadre, jeton jamais transmis" "$L" "jeton-de-test"
absent "cadre, aucun serveur MCP" "$L" "mcp_servers"
# Diff joint : package-lock.json retiré, a.txt présent.
contient "diff, fichier modifié" "$L" "+pr 101"
absent "diff, package-lock.json retiré" "$L" "énorme"

# 7. --max : une seule PR relue, état « warn », les autres reportées.
check "max, curseur" "$(faites "$E2")" "[101]"
check "max, rapport" "$(cron "$E2")" "warn"
contient "max, message" "$E2.out" "2 reportées"

# 8. Échec générique sur 102 : arrêt code 1, curseur inchangé, 103 non relue.
echo 102 > "$FIX/panne"
check "panne" "$(lance "$E2" quotidien)" 1
check "panne, curseur" "$(faites "$E2")" "[101]"
check "panne, rapport" "$(cron "$E2")" "error"
# 9. ignorer : la PR qui échoue est marquée avec motif, la suivante est relue.
check "ignorer sans motif" "$(lance "$E2" ignorer --pr 102)" 2
check "ignorer" "$(lance "$E2" ignorer --pr 102 --motif 'diff illisible')" 0
contient "ignorer, dépôt explicite (pr view)" "$FIX/gh.log" "-R $FIX/origine.git pr view 102 "
check "ignorer, statut" "$(jq -r '.faites[]|select(.pr==102)|.statut+":"+.motif' "$E2/curseur.json")" "ignoree:diff illisible"
check "après ignorer" "$(lance "$E2" quotidien)" 0
check "après ignorer, curseur" "$(faites "$E2")" "[101,103]"
rm -f "$FIX/panne"

# 10. Lot : constats rangés, curseur intact ; fichier absent refusé ; quota pendant un lot = 5.
printf 'a.txt\n' > "$FIX/lot.txt"
avant="$(cat "$E2/curseur.json")"
check "lot" "$(lance "$E2" lot --nom T1 --liste "$FIX/lot.txt" --departement 23)" 0
check "lot, curseur intact" "$(cat "$E2/curseur.json")" "$avant"
check "lot, constats" "$(jq '.findings|length' "$E2/bruts/$(date -u +%Y-%m-%d)/lot-T1/last.json")" 1
contient "lot, objet" "$E2/bruts/$(date -u +%Y-%m-%d)/lot-T1/prompt.txt" "du département 23"
printf 'absent.txt\n' > "$FIX/lot2.txt"
check "lot, fichier absent" "$(lance "$E2" lot --nom T2 --liste "$FIX/lot2.txt")" 1
echo lot-T3 > "$FIX/quota"
check "lot, quota" "$(lance "$E2" lot --nom T3 --liste "$FIX/lot.txt")" 5
rm -f "$FIX/quota"
# Constat qui cite un courriel : passage réussi, constat retenu hors du résumé, bruts privés.
echo lot-T4 > "$FIX/sensible"
check "lot, donnée sensible" "$(lance "$E2" lot --nom T4 --liste "$FIX/lot.txt")" 0
rm -f "$FIX/sensible"
check "sensible, alerte" "$(jq -r .alerte "$E2/bruts/$(date -u +%Y-%m-%d)/lot-T4/meta.json")" "donnee_sensible_possible"
R2="$E2/resume-$(date -u +%Y-%m-%d).md"
absent "sensible, courriel hors résumé" "$R2" "jean.dupont"
contient "sensible, mention" "$R2" "Constats retenus hors du résumé"
contient "sensible, autres lots intacts" "$R2" "constat lot-T1"
check "bruts privés" "$(stat -c %a "$E2/bruts")" 700
E3="$FIX/e3"; mkdir -p "$E3/bruts"; chmod 755 "$E3" "$E3/bruts"
lance "$E3" init --depuis 2026-11-19T00:00:00Z > /dev/null
check "état existant resserré" "$(stat -c %a "$E3") $(stat -c %a "$E3/bruts")" "700 700"
check "lot, nom invalide" "$(lance "$E2" lot --nom 'a b' --liste "$FIX/lot.txt")" 2

# 11. Verrou : un second passage simultané est refusé (code 7).
exec 8> "$E2/.verrou"; flock -n 8
check "verrou" "$(lance "$E2" quotidien)" 7
exec 8>&-

# 12. Aucun worktree jetable laissé derrière, ni dans l'état, ni dans le dépôt.
check "worktrees retirés (dépôt)" "$(git -C "$FIX/depot" worktree list | wc -l)" 1
check "worktrees retirés (état)" "$(find "$E" "$E2" -maxdepth 1 -name 'wt-*' | wc -l)" 0

# 13. Unités livrées : calendrier quotidien rattrapé, passage « quotidien », jamais au boot.
U="$ICI/automecanik-codex-controleur"
contient "minuteur, calendrier" "$U.timer" "OnCalendar=*-*-* 05:30:00 UTC"
contient "minuteur, rattrapage" "$U.timer" "Persistent=true"
absent "minuteur, pas OnBootSec" "$U.timer" "OnBootSec"
contient "service, oneshot" "$U.service" "Type=oneshot"
contient "service, sous-commande" "$U.service" "codex-controleur.sh quotidien"
contient "service, plafond" "$U.service" "TimeoutStartSec="
# Clone dédié : script et dépôt de travail dans %h/codex-controleur/app, jamais le checkout partagé.
contient "service, script du clone" "$U.service" \
  "ExecStart=/usr/bin/bash %h/codex-controleur/app/scripts/ops/codex-controleur/codex-controleur.sh quotidien"
contient "service, dépôt du clone" "$U.service" "Environment=CODEX_CONTROLEUR_DEPOT=%h/codex-controleur/app"
absent "service, pas le checkout partagé" "$U.service" "/opt/automecanik/app"

# 14. Usage invalide.
check "sous-commande inconnue" "$(lance "$E2" nimporte)" 2
check "max invalide" "$(lance "$E2" quotidien --max 0)" 2

# 15. Checkout partagé refusé comme dépôt de travail, avant toute écriture (aucun dossier d'état créé).
FAUX=(CODEX_CONTROLEUR_DEPOT=/opt/automecanik/app)
E4="$FIX/e4"
check "checkout partagé refusé" "$(lance "$E4" quotidien)" 2
contient "checkout partagé, message" "$E4.out" "dépôt refusé"
check "checkout partagé, rien créé" "$([[ -e "$E4" ]] && echo oui || echo non)" non
FAUX=()

# 16. Fusion à deux parents (#2273) : diff contre le premier parent, --stat compris ; une PR dont le
#     diff est vide (seuls des fichiers générés) n'est pas marquée relue.
git -C "$FIX/depot" checkout -q -b cote
echo "côté 104" > "$FIX/depot/b.txt"; git -C "$FIX/depot" add -A; git -C "$FIX/depot" commit -qm "feat: côté 104"
git -C "$FIX/depot" checkout -q main
echo "main avant 104" > "$FIX/depot/c.txt"; git -C "$FIX/depot" add -A; git -C "$FIX/depot" commit -qm "feat: main avant 104"
git -C "$FIX/depot" merge -q --no-ff -m "Merge PR 104" cote
SHA[104]="$(git -C "$FIX/depot" rev-parse HEAD)"
echo '{"lock":"régénéré"}' > "$FIX/depot/package-lock.json"
git -C "$FIX/depot" add -A; git -C "$FIX/depot" commit -qm "chore: PR 105, lock seul"
SHA[105]="$(git -C "$FIX/depot" rev-parse HEAD)"
git -C "$FIX/depot" push -q origin main 2> /dev/null
check "fusion à deux parents (fixture)" "$(git -C "$FIX/depot" rev-list --parents -n1 "${SHA[104]}" | wc -w)" 3
jq -n --arg a "${SHA[104]}" --arg b "${SHA[105]}" '[
  {number:104, title:"PR 104", mergedAt:"2026-11-19T10:00:00Z", mergeCommit:{oid:$a}},
  {number:105, title:"PR 105", mergedAt:"2026-11-19T11:00:00Z", mergeCommit:{oid:$b}}]' > "$FIX/prs.json"
E5="$FIX/e5"; lance "$E5" init --depuis 2026-11-19T10:00:00Z > /dev/null; : > "$FIX/codex.log"
check "deux parents, diff vide refusé" "$(lance "$E5" quotidien)" 1
J5="$E5/bruts/$(date -u +%Y-%m-%d)"
contient "deux parents, patch du côté fusionné" "$J5/pr104/entree.diff" "+côté 104"
contient "deux parents, --stat" "$J5/pr104/entree.diff" "b.txt | 1 +"
absent "deux parents, premier parent hors diff" "$J5/pr104/entree.diff" "main avant 104"
contient "deux parents, diff transmis à Codex" "$FIX/codex.log" "+côté 104"
contient "diff vide, message" "$E5.out" "diff vide pour #105"
check "diff vide, PR en attente" "$(jq -c '[.faites[].pr]' "$E5/curseur.json")" "[104]"
check "diff vide, depuis" "$(jq -r .depuis "$E5/curseur.json")" "2026-11-19T10:00:00Z"
check "diff vide, rapport" "$(cron "$E5")" "error"
absent "diff vide, Codex non lancé" "$FIX/codex.log" "=== objet 105"

# 17. ignorer hors de l'ordre de fusion (#2275) : la PR ignorée entre dans .faites, .depuis ne
#     dépasse pas la plus ancienne PR en attente, que la recherche « merged:>= » trouve encore.
for n in 106 107; do
  echo "pr $n" >> "$FIX/depot/a.txt"; git -C "$FIX/depot" add -A; git -C "$FIX/depot" commit -qm "feat: PR $n"
  SHA[$n]="$(git -C "$FIX/depot" rev-parse HEAD)"
done
git -C "$FIX/depot" push -q origin main 2> /dev/null
jq -n --arg a "${SHA[106]}" --arg b "${SHA[107]}" '[
  {number:106, title:"PR 106", mergedAt:"2026-11-19T12:00:00Z", mergeCommit:{oid:$a}},
  {number:107, title:"PR 107", mergedAt:"2026-11-19T13:00:00Z", mergeCommit:{oid:$b}}]' > "$FIX/prs.json"
E6="$FIX/e6"; lance "$E6" init --depuis 2026-11-19T11:30:00Z > /dev/null; : > "$FIX/codex.log"
check "ignorer la plus récente" "$(lance "$E6" ignorer --pr 107 --motif 'hors ordre')" 0
check "ignorer, depuis intact" "$(jq -r .depuis "$E6/curseur.json")" "2026-11-19T11:30:00Z"
check "ignorer, PR dans faites" "$(jq -r '.faites[]|select(.pr==107)|.statut' "$E6/curseur.json")" "ignoree"
check "après ignorer, plus ancienne relue" "$(lance "$E6" quotidien)" 0
check "après ignorer, curseur" "$(faites "$E6")" "[106]"
contient "après ignorer, 106 transmise" "$FIX/codex.log" "=== objet 106"
absent "après ignorer, 107 non relue" "$FIX/codex.log" "=== objet 107"
check "après ignorer, depuis" "$(jq -r .depuis "$E6/curseur.json")" "2026-11-19T12:00:00Z"
check "worktrees retirés (dépôt, fin)" "$(git -C "$FIX/depot" worktree list | wc -l)" 1

# 18. Dépôt Git commun et dossier d'état (#2274). $FIX/partage tient lieu de checkout partagé
#     (CODEX_CONTROLEUR_PROTEGE, qui s'ajoute à /opt/automecanik/app sans le retirer).
git clone -q "$FIX/origine.git" "$FIX/partage" 2> /dev/null; chmod 755 "$FIX/partage"
git -C "$FIX/partage" worktree add -q --detach "$FIX/wt-lie" 2> /dev/null
git clone -q "$FIX/partage" "$FIX/clone-indep" 2> /dev/null
ln -s "$FIX/partage" "$FIX/lien-partage"
FAUX=(CODEX_CONTROLEUR_PROTEGE="$FIX/partage" CODEX_CONTROLEUR_DEPOT="$FIX/wt-lie")
E7="$FIX/e7"
check "worktree lié refusé" "$(lance "$E7" quotidien)" 2
contient "worktree lié, message" "$E7.out" "worktree lié"
check "worktree lié, rien créé" "$([[ -e "$E7" ]] && echo oui || echo non)" non
check "worktree lié, worktrees du partage" "$(git -C "$FIX/partage" worktree list | wc -l)" 2
FAUX=(CODEX_CONTROLEUR_PROTEGE="$FIX/partage" CODEX_CONTROLEUR_DEPOT="$FIX/clone-indep")
E8="$FIX/e8"
check "clone indépendant accepté" "$(lance "$E8" init --depuis 2026-11-19T00:00:00Z)" 0
check "clone indépendant, curseur" "$(jq -r .depuis "$E8/curseur.json")" "2026-11-19T00:00:00Z"
FAUX=(CODEX_CONTROLEUR_PROTEGE="$FIX/partage")
check "état = checkout refusé" "$(lance "$FIX/partage" init --depuis 2026-11-19T00:00:00Z)" 2
contient "état = checkout, message" "$FIX/partage.out" "dossier d'état refusé"
check "état = checkout, droits préservés" "$(stat -c %a "$FIX/partage")" 755
check "état = checkout, rien créé" "$([[ -e "$FIX/partage/bruts" || -e "$FIX/partage/curseur.json" ]] && echo oui || echo non)" non
FAUX=(CODEX_CONTROLEUR_PROTEGE="$FIX/partage" CODEX_CONTROLEUR_ETAT="$FIX/partage/sous/etat")
check "état sous le checkout refusé" "$(lance "$FIX/e9" init --depuis 2026-11-19T00:00:00Z)" 2
check "état sous le checkout, rien créé" "$([[ -e "$FIX/partage/sous" ]] && echo oui || echo non)" non
FAUX=(CODEX_CONTROLEUR_PROTEGE="$FIX/partage" CODEX_CONTROLEUR_ETAT="$FIX/lien-partage/etat")
check "état par lien symbolique refusé" "$(lance "$FIX/e10" init --depuis 2026-11-19T00:00:00Z)" 2
contient "état par lien, message" "$FIX/e10.out" "dossier d'état refusé"
check "état par lien, rien créé" "$([[ -e "$FIX/partage/etat" ]] && echo oui || echo non)" non
check "état par lien, droits préservés" "$(stat -c %a "$FIX/partage")" 755
FAUX=()

# 19. Projections générées d'audit retirées du diff (complément 1) : un commit qui touche un fichier
#     ordinaire et une projection plus grosse que DIFF_MAX garde le diff du fichier ordinaire.
mkdir -p "$FIX/depot/audit/cleanup"
printf '{"candidats":"%s"}' "$(head -c 6000 /dev/zero | tr '\0' x)" \
  > "$FIX/depot/audit/cleanup/pr-8-controlled-cleanup-candidates.json"
echo "# preuve projection 108" > "$FIX/depot/audit/cleanup/pr-8-deletion-proof.md"
echo '{"frontieres":"projection 108"}' > "$FIX/depot/audit/module-boundaries.json"
echo "pr 108" >> "$FIX/depot/a.txt"; git -C "$FIX/depot" add -A; git -C "$FIX/depot" commit -qm "feat: PR 108"
SHA[108]="$(git -C "$FIX/depot" rev-parse HEAD)"
git -C "$FIX/depot" push -q origin main 2> /dev/null
check "projection plus grosse que DIFF_MAX (fixture)" \
  "$([[ "$(stat -c %s "$FIX/depot/audit/cleanup/pr-8-controlled-cleanup-candidates.json")" -gt 4000 ]] && echo oui || echo non)" oui
jq -n --arg a "${SHA[108]}" '[{number:108, title:"PR 108", mergedAt:"2026-11-19T14:00:00Z", mergeCommit:{oid:$a}}]' > "$FIX/prs.json"
E11="$FIX/e11"; lance "$E11" init --depuis 2026-11-19T14:00:00Z > /dev/null; : > "$FIX/codex.log"
FAUX=(CODEX_CONTROLEUR_DIFF_MAX=4000)
check "projections retirées, passage" "$(lance "$E11" quotidien)" 0
FAUX=()
J11="$E11/bruts/$(date -u +%Y-%m-%d)/pr108/entree.diff"
contient "projections retirées, patch ordinaire" "$J11" "+pr 108"
contient "projections retirées, en-tête du patch" "$J11" "diff --git a/a.txt b/a.txt"
absent "projections retirées, candidats" "$J11" "pr-8-controlled-cleanup-candidates.json"
absent "projections retirées, preuve" "$J11" "pr-8-deletion-proof.md"
absent "projections retirées, frontières" "$J11" "module-boundaries.json"
check "projections retirées, curseur" "$(faites "$E11")" "[108]"

# 20. Petit diff : parcours inchangé, diff joint en entier, sans plan de lecture.
contient "petit diff, patch joint" "$J/pr103/entree.diff" "diff --git a/a.txt b/a.txt"
absent "petit diff, pas de plan" "$J/pr103/entree.diff" "PLAN DE LECTURE"
contient "petit diff, note" "$J/pr103/prompt.txt" "joint en entrée standard"

# 21. Gros diff mêlant sources et fichiers générés, renommage, suppression, noms atypiques et très
#     gros fichier : plan de lecture chemin par chemin, sans invitation à un diff global ; ses
#     commandes, lancées telles quelles, rendent exactement le diff filtré, morceaux ≤ DIFF_MAX.
for i in $(seq 1 30); do echo "ligne $i du fichier à renommer, assez longue pour la similarité"; done > "$FIX/depot/vieux nom.txt"
echo "à supprimer" > "$FIX/depot/a-supprimer.txt"
for i in $(seq 1 600); do echo "ligne $i du gros fichier"; done > "$FIX/depot/gros.txt"
git -C "$FIX/depot" add -A; git -C "$FIX/depot" commit -qm "chore: préparation de PR 109"
P109="$(git -C "$FIX/depot" rev-parse HEAD)"
mkdir -p "$FIX/depot/src" "$FIX/depot/audit/registry"
echo "export const x = 109;" > "$FIX/depot/src/module.ts"
head -c 9000 /dev/zero | tr '\0' 'v' > "$FIX/depot/package-lock.json"
head -c 9000 /dev/zero | tr '\0' 'r' > "$FIX/depot/audit/registry/canonical.json"
git -C "$FIX/depot" mv "vieux nom.txt" "nouveau nom.txt"; echo "ligne ajoutée" >> "$FIX/depot/nouveau nom.txt"
git -C "$FIX/depot" rm -q a-supprimer.txt
echo tiret > "$FIX/depot/-commence par un tiret.txt"
ATYP="nom é 'apostrophe' \"guillemets\".txt"; echo atypique > "$FIX/depot/$ATYP"
awk '{ if (NR % 10 == 0) print $0 " (modifiée)"; else print }' "$FIX/depot/gros.txt" > "$FIX/gros.tmp"
mv "$FIX/gros.tmp" "$FIX/depot/gros.txt"
git -C "$FIX/depot" add -A; git -C "$FIX/depot" commit -qm "feat: PR 109"
SHA[109]="$(git -C "$FIX/depot" rev-parse HEAD)"
git -C "$FIX/depot" push -q origin main 2> /dev/null
jq -n --arg a "${SHA[109]}" '[{number:109, title:"PR 109", mergedAt:"2026-11-19T15:00:00Z", mergeCommit:{oid:$a}}]' > "$FIX/prs.json"
E12="$FIX/e12"; lance "$E12" init --depuis 2026-11-19T15:00:00Z > /dev/null; : > "$FIX/codex.log"
FAUX=(CODEX_CONTROLEUR_DIFF_MAX=3000)
check "gros diff, passage" "$(lance "$E12" quotidien)" 0
FAUX=()
check "gros diff, curseur" "$(faites "$E12")" "[109]"
P="$E12/bruts/$(date -u +%Y-%m-%d)/pr109"
contient "gros diff, plan joint" "$P/entree.diff" "PLAN DE LECTURE"
contient "gros diff, plan transmis à Codex" "$FIX/codex.log" "PLAN DE LECTURE"
contient "gros diff, note" "$P/prompt.txt" "ouvre un fichier complet ou ses dépendances"
absent "gros diff, plus d'invitation à un diff global" "$P/prompt.txt" "Diff trop long"
absent "gros diff, ni git show" "$P/prompt.txt" "git show"
absent "gros diff, package-lock.json retiré" "$P/entree.diff" "package-lock.json"
absent "gros diff, projection retirée" "$P/entree.diff" "audit/registry"
contient "gros diff, source" "$P/entree.diff" "ajouté · src/module.ts"
contient "gros diff, renommage" "$P/entree.diff" "vieux nom.txt → nouveau nom.txt"
contient "gros diff, similarité sans zéro initial" "$P/entree.diff" "renommé (similarité 99 %)"
contient "gros diff, suppression" "$P/entree.diff" "supprimé · a-supprimer.txt"
contient "gros diff, nom à tiret" "$P/entree.diff" "ajouté · -commence par un tiret.txt"
contient "gros diff, nom atypique" "$P/entree.diff" "ajouté · $ATYP"
contient "gros diff, commande citée" "$P/entree.diff" "':(literal)nom é '\''apostrophe'\'' \"guillemets\".txt'"
contient "gros diff, premier parent" "$P/entree.diff" "git diff $P109 ${SHA[109]} -- "
check "gros diff, gros fichier découpé" "$(grep -c "^  git diff $P109 ${SHA[109]} -- ':(literal)gros.txt' | sed -n " "$P/entree.diff")" \
  "$(grep -o 'gros.txt · [0-9]* octets, en [0-9]* morceaux' "$P/entree.diff" | sed 's/.*en \([0-9]*\) morceaux/\1/')"
[[ "$(grep -c "':(literal)gros.txt' | sed -n " "$P/entree.diff")" -gt 1 ]] && check "gros diff, plusieurs morceaux" ok ok \
  || check "gros diff, plusieurs morceaux" un plusieurs
: > "$FIX/plan-lu"; trop=0
while IFS= read -r c; do
  (cd "$FIX/depot" && bash -c "$c") > "$FIX/morceau"
  cat "$FIX/morceau" >> "$FIX/plan-lu"
  [[ "$c" != *"| sed -n"* || "$(stat -c %s "$FIX/morceau")" -le 3000 ]] || trop=$((trop + 1))
done < <(sed -n 's/^  \(git diff .*\)$/\1/p' "$P/entree.diff")
git -C "$FIX/depot" diff -M "$P109" "${SHA[109]}" -- . ':(exclude)package-lock.json' ':(exclude)audit/registry/**' > "$FIX/diff-filtre"
check "gros diff, lectures = diff filtré" "$(cmp -s "$FIX/plan-lu" "$FIX/diff-filtre" && echo égal || echo différent)" égal
check "gros diff, morceaux ≤ DIFF_MAX" "$trop" 0
contient "gros diff, source lue" "$FIX/plan-lu" "+export const x = 109;"
absent "gros diff, généré non lu" "$FIX/plan-lu" "vvvvvvvvvv"

# 22. Reprise le même jour après un échec qui a consommé : deux tentatives gardées à part, compteurs
#     de l'échec conservés, curseur avancé seulement par la relecture réussie, un seul objet pour le tri.
echo "pr 110" >> "$FIX/depot/a.txt"; git -C "$FIX/depot" add -A; git -C "$FIX/depot" commit -qm "feat: PR 110"
SHA[110]="$(git -C "$FIX/depot" rev-parse HEAD)"; git -C "$FIX/depot" push -q origin main 2> /dev/null
jq -n --arg a "${SHA[110]}" '[{number:110, title:"PR 110", mergedAt:"2026-11-19T16:00:00Z", mergeCommit:{oid:$a}}]' > "$FIX/prs.json"
E13="$FIX/e13"; lance "$E13" init --depuis 2026-11-19T16:00:00Z > /dev/null
echo 110 > "$FIX/conso-echec"
check "échec consommé" "$(lance "$E13" quotidien)" 1
rm -f "$FIX/conso-echec"
T="$E13/bruts/$(date -u +%Y-%m-%d)/pr110"
check "échec consommé, curseur inchangé" "$(faites "$E13")" "[]"
check "échec consommé, tentative" "$(jq -r '.issue + "/" + (.compteurs.entree|tostring) + "/" + (.compteurs.cache|tostring)' "$T/tentatives/01/tentative.json")" "echec/1000/900"
check "échec consommé, méta" "$(jq -r '"\(.code)/\(.entree)/\(.issue)"' "$T/meta.json")" "1/1000/echec"
check "échec consommé, pas de last.json" "$([[ -e "$T/last.json" ]] && echo oui || echo non)" non
check "reprise même jour" "$(lance "$E13" quotidien)" 0
check "reprise même jour, curseur" "$(faites "$E13")" "[110]"
check "reprise, tentative 1 intacte" "$(jq -r '.issue + "/" + (.compteurs.entree|tostring)' "$T/tentatives/01/tentative.json")" "echec/1000"
check "reprise, tentative 2" "$(jq -r '.issue + "/" + (.compteurs.sortie|tostring) + "/" + .fusion' "$T/tentatives/02/tentative.json")" "relue/50/${SHA[110]}"
check "reprise, méta = dernière tentative" "$(jq -r '"\(.code)/\(.tentative)/\(.consigne_sha256 != null)"' "$T/meta.json")" "0/02/true"
check "reprise, version du contrôleur" "$(jq -r '.controleur.commit' "$T/tentatives/02/tentative.json")" "$(git -C "$ICI" rev-parse HEAD)"
check "reprise, horodatage UTC" "$(jq -r '.debut | test("^[0-9-]{10}T[0-9:]{8}Z$")' "$T/tentatives/02/tentative.json")" true
R13="$E13/resume-$(date -u +%Y-%m-%d).md"
contient "résumé, consommation du jour" "$R13" "| 2 | 1 | 1 | 0 | 0 | 2000 | 1800 | 200 | 100 | 40 |"
contient "résumé, par objet" "$R13" "| pr110 | \`"
contient "résumé, tentative en échec comptée" "$R13" "| pr110 | 01 | echec |"
contient "résumé, raisonnement à part" "$R13" "Raisonnement (à part)"
contient "résumé, constats de la relecture" "$R13" "constat 110"
check "tri, un seul objet par PR" "$(find "$E13/bruts" -path '*/*/meta.json' -mindepth 3 -maxdepth 3 | wc -l)" 1
check "tri, clés lues (code, base)" "$(jq -r '"\(.code)/\(.base | type)"' "$T/meta.json")" "0/string"
check "tri, last.json de la relecture" "$(jq -r '.findings[0].title' "$T/last.json")" "constat 110"

# 23. Deux générations successives du résumé : mêmes comptes, aucun double comptage.
cp "$R13" "$FIX/resume-1.md"
check "régénération 1" "$(lance "$E13" resumer)" 0
cp "$R13" "$FIX/resume-2.md"
check "régénération 2" "$(lance "$E13" resumer --jour "$(date -u +%Y-%m-%d)")" 0
check "régénérations identiques" "$(diff <(grep -v '^Écrit le ' "$FIX/resume-1.md") <(grep -v '^Écrit le ' "$FIX/resume-2.md") > /dev/null && diff <(grep -v '^Écrit le ' "$FIX/resume-2.md") <(grep -v '^Écrit le ' "$R13") > /dev/null && echo oui || echo non)" oui
check "régénération, jour mal formé" "$(lance "$E13" resumer --jour 9-12)" 2
check "régénération, jour absent" "$(lance "$E13" resumer --jour 2001-01-01)" 1

# 24. Ancien dossier (meta.json sans les nouveaux champs) : lu sans erreur, sans réécriture ; un
#     compteur absent y reste inconnu ; relancé le même jour, sa tentative passe dans tentatives/01.
E15="$FIX/e15"; lance "$E15" init --depuis 2026-11-19T00:00:00Z > /dev/null
ancien() { # dossier code [usage]
  mkdir -p "$1"
  jq -n --argjson c "$2" '{base:"b0b0", modele:"gpt-6.2-astra", effort:"high", codex:"0.170.0",
    consigne_sha256:"777e", code:$c, duree_s:100, entree:0, cache:0, sortie:0, raisonnement:0}' > "$1/meta.json"
  echo '{"type":"thread.started"}' > "$1/evenements.jsonl"; : > "$1/stderr.txt"
  [[ -z "${3:-}" ]] || { echo "$3" >> "$1/evenements.jsonl"
    jq -n '{findings:[{file:"a.txt",line:1,severity:"low",category:"bug",title:"constat ancien",evidence:"e",
      proposed_fix:"f",confidence:"high"}], files_read:["a.txt"], notes:""}' > "$1/last.json"; }
}
U500='{"type":"turn.completed","usage":{"input_tokens":500,"cached_input_tokens":400,"output_tokens":30,"reasoning_output_tokens":10}}'
ancien "$E15/bruts/2026-11-20/pr2000" 0 "$U500"
ancien "$E15/bruts/2026-11-20/pr2001" 1
avant="$(cat "$E15"/bruts/2026-11-20/*/meta.json | sha256sum)"
check "ancien dossier, résumé" "$(lance "$E15" resumer --jour 2026-11-20)" 0
R15="$E15/resume-2026-11-20.md"
contient "ancien dossier, consommation" "$R15" "| 2 | 1 | 1 | 0 | 0 | ≥ 500 (inconnu pour 1) | ≥ 400 (inconnu pour 1) | ≥ 100 (inconnu pour 1) | ≥ 30 (inconnu pour 1) |"
contient "ancien dossier, période incomplète" "$R15" "objet(s) d’ancien format"
contient "ancien dossier, compteur inconnu" "$R15" "| pr2001 | 01 | echec | ? | ? | 100 s | ancien format | inconnu |"
contient "ancien dossier, constats" "$R15" "constat ancien"
check "ancien dossier, non réécrit" "$(cat "$E15"/bruts/2026-11-20/*/meta.json | sha256sum)" "$avant"
check "ancien dossier, pas de tentatives/" "$(find "$E15/bruts/2026-11-20" -name tentatives | wc -l)" 0
ancien "$E15/bruts/$(date -u +%Y-%m-%d)/lot-ANCIEN" 0 "$U500"
check "ancien dossier relancé" "$(lance "$E15" lot --nom ANCIEN --liste "$FIX/lot.txt")" 0
A="$E15/bruts/$(date -u +%Y-%m-%d)/lot-ANCIEN"
check "ancien dossier relancé, tentative 01 gardée" "$(jq -r '.format + "/" + .issue + "/" + (.compteurs.entree|tostring)' "$A/tentatives/01/tentative.json")" "anterieur/relue/500"
check "ancien dossier relancé, constats d'avant gardés" "$(jq -r '.findings[0].title' "$A/tentatives/01/last.json")" "constat ancien"
check "ancien dossier relancé, tentative 02" "$(jq -r '.issue + "/" + .tentative' "$A/meta.json")" "relue/02"
contient "ancien dossier relancé, résumé" "$E15/resume-$(date -u +%Y-%m-%d).md" "| lot-ANCIEN | 01 | relue | ? | ? | 100 s | ancien format | 500 |"

# 25. Commande Codex effective : même modèle, effort high.
check "commande" "$(lance "$E2" commande)" 0
contient "commande, modèle" "$E2.out" "gpt-6.3-astra"
contient "commande, effort high" "$E2.out" 'model_reasoning_effort=\"high\"'
contient "commande, lecture seule" "$E2.out" "read-only"

# 26. Interruption sans compteurs : le passage est tué pendant Codex. La tentative reste « en_cours »,
#     rien n'avance ; au passage suivant elle est close « interruption », compteurs inconnus, période
#     signalée incomplète, puis la PR est relue en tentative 02. (Dernier cas : le worktree jetable
#     du passage tué, que son piège de sortie n'a pas pu retirer, est nettoyé ici.)
echo "pr 111" >> "$FIX/depot/a.txt"; git -C "$FIX/depot" add -A; git -C "$FIX/depot" commit -qm "feat: PR 111"
SHA[111]="$(git -C "$FIX/depot" rev-parse HEAD)"; git -C "$FIX/depot" push -q origin main 2> /dev/null
jq -n --arg a "${SHA[111]}" '[{number:111, title:"PR 111", mergedAt:"2026-11-19T17:00:00Z", mergeCommit:{oid:$a}}]' > "$FIX/prs.json"
E14="$FIX/e14"; lance "$E14" init --depuis 2026-11-19T17:00:00Z > /dev/null
echo 111 > "$FIX/interrompu"
# Sous-shell à stderr muet : le shell de test n'annonce pas le « Killed » attendu.
check "interruption" "$( (lance "$E14" quotidien) 2> /dev/null)" 137
rm -f "$FIX/interrompu"
I="$E14/bruts/$(date -u +%Y-%m-%d)/pr111"
check "interruption, tentative en cours" "$(jq -r .issue "$I/tentatives/01/tentative.json")" en_cours
check "interruption, curseur inchangé" "$(faites "$E14")" "[]"
check "interruption, aucun objet pour le tri" "$([[ -e "$I/meta.json" ]] && echo oui || echo non)" non
find "$E14" -maxdepth 1 -name 'wt-*' -exec rm -rf {} +; git -C "$FIX/depot" worktree prune
check "interruption, résumé" "$(lance "$E14" resumer)" 0
check "interruption, close" "$(jq -r '.issue + "/" + (.compteurs.entree|tostring) + "/" + (.incomplet|tostring)' "$I/tentatives/01/tentative.json")" "interruption/null/true"
R14="$E14/resume-$(date -u +%Y-%m-%d).md"
contient "interruption, période incomplète" "$R14" "1 tentative(s) interrompue(s)"
contient "interruption, compteurs inconnus" "$R14" "| 1 | 0 | 0 | 0 | 1 | inconnu | inconnu | inconnu | inconnu | inconnu |"
check "après interruption" "$(lance "$E14" quotidien)" 0
check "après interruption, curseur" "$(faites "$E14")" "[111]"
check "après interruption, tentative 02" "$(jq -r .issue "$I/tentatives/02/tentative.json")" relue
contient "après interruption, total partiel" "$R14" "| 2 | 1 | 0 | 0 | 1 | ≥ 1000 (inconnu pour 1) |"
check "après interruption, worktrees retirés" "$(git -C "$FIX/depot" worktree list | wc -l)" 1

# 27. Copie de premier niveau impossible après une relecture valide (mandat GP, constat
#     12-10#pr2315#0) : arrêt net en code 1, PR non marquée, curseur inchangé, rapport « error » au
#     message clair, sans erreur arithmétique ; constats gardés dans tentatives/ ; au passage
#     suivant, la PR est relue et ses copies publiées.
echo "pr 112" >> "$FIX/depot/a.txt"; git -C "$FIX/depot" add -A; git -C "$FIX/depot" commit -qm "feat: PR 112"
SHA[112]="$(git -C "$FIX/depot" rev-parse HEAD)"; git -C "$FIX/depot" push -q origin main 2> /dev/null
jq -n --arg a "${SHA[112]}" '[{number:112, title:"PR 112", mergedAt:"2026-11-19T18:00:00Z", mergeCommit:{oid:$a}}]' > "$FIX/prs.json"
E16="$FIX/e16"; lance "$E16" init --depuis 2026-11-19T18:00:00Z > /dev/null
K="$E16/bruts/$(date -u +%Y-%m-%d)/pr112"
echo 112 > "$FIX/publication-ko"
check "copie impossible" "$(lance "$E16" quotidien)" 1
rm -f "$FIX/publication-ko"; [[ ! -d "$K" ]] || chmod 700 "$K"
check "copie impossible, curseur inchangé" "$(faites "$E16")" "[]"
check "copie impossible, depuis" "$(jq -r .depuis "$E16/curseur.json")" "2026-11-19T18:00:00Z"
check "copie impossible, rapport" "$(cron "$E16")" "error"
contient "copie impossible, message" "$E16.out" "constats de la PR #112 non publiés pour le tri"
absent "copie impossible, sans erreur arithmétique" "$E16.out" "syntax error"
check "copie impossible, rien pour le tri" "$([[ -e "$K/meta.json" || -e "$K/last.json" ]] && echo oui || echo non)" non
check "copie impossible, constats gardés" "$(jq -r '.findings[0].title' "$K/tentatives/01/last.json" 2> /dev/null)" "constat 112"
check "copie impossible, aucun temporaire" "$(find "$K" -maxdepth 1 -name '.*' -type f 2> /dev/null | wc -l)" 0
check "après copie impossible" "$(lance "$E16" quotidien)" 0
check "après copie impossible, curseur" "$(faites "$E16")" "[112]"
check "après copie impossible, copies publiées" \
  "$(jq -r '"\(.code)/\(.tentative)"' "$K/meta.json" 2> /dev/null)/$(jq -r '.findings[0].title' "$K/last.json" 2> /dev/null)" "0/02/constat 112"

# 28. Lot relu, puis relancé le même jour en échec (mandat GP, constat 12-10#pr2315#4) : les copies
#     de premier niveau de la relecture réussie restent en place, ses constats restent au résumé et
#     au tri ; seule une nouvelle relecture réussie les remplace.
E17="$FIX/e17"; lance "$E17" init --depuis 2026-11-19T00:00:00Z > /dev/null
L5="$E17/bruts/$(date -u +%Y-%m-%d)/lot-T5"; R17="$E17/resume-$(date -u +%Y-%m-%d).md"
check "lot relu" "$(lance "$E17" lot --nom T5 --liste "$FIX/lot.txt")" 0
echo lot-T5 > "$FIX/panne"
check "lot relancé en échec" "$(lance "$E17" lot --nom T5 --liste "$FIX/lot.txt")" 1
rm -f "$FIX/panne"
check "relance en échec, méta de la relecture" "$(jq -r '"\(.code)/\(.tentative)"' "$L5/meta.json")" "0/01"
check "relance en échec, constats au premier niveau" "$(jq -r '.findings[0].title' "$L5/last.json" 2> /dev/null)" "constat lot-T5"
contient "relance en échec, constats au résumé" "$R17" "constat lot-T5"
# Même sélection que l'inventaire de codex-tri.sh : meta.json, code 0, last.json non vide.
vus_par_le_tri() { local m n=0; for m in "$1"/bruts/*/*/meta.json; do
  [[ -s "$(dirname "$m")/last.json" && "$(jq -r '.code' "$m")" == 0 ]] && n=$((n + 1)); done; echo "$n"; }
check "relance en échec, objet vu par le tri" "$(vus_par_le_tri "$E17")" 1
check "nouvelle relecture" "$(lance "$E17" lot --nom T5 --liste "$FIX/lot.txt")" 0
check "nouvelle relecture, copies remplacées" "$(jq -r '"\(.code)/\(.tentative)"' "$L5/meta.json")" "0/03"
check "nouvelle relecture, un seul objet pour le tri" "$(vus_par_le_tri "$E17")" 1

# Lectures d'un plan : chaque commande lancée telle quelle à la racine du dépôt, mises bout à bout.
lire_plan() { # entree.diff fichier-de-sortie
  local c; : > "$2"
  while IFS= read -r c; do (cd "$FIX/depot" && bash -c "$c") >> "$2"; done \
    < <(sed -n 's/^  \(git diff .*\)$/\1/p' "$1")
}

# 29. Gros diff où un chemin change de type (mandat GP, constat 12-10#pr2315#1) : fichier remplacé
#     par un répertoire du même nom (PR 113), puis l'inverse (PR 114). Le plan n'est plus refusé,
#     la file avance, et ses lectures égalent toujours le diff filtré.
for i in $(seq 1 200); do echo "ligne $i du fichier typ"; done > "$FIX/depot/typ"
git -C "$FIX/depot" add -A; git -C "$FIX/depot" commit -qm "chore: préparation de PR 113"
P113="$(git -C "$FIX/depot" rev-parse HEAD)"
git -C "$FIX/depot" rm -q typ; mkdir -p "$FIX/depot/typ/sous"
echo "nouveau contenu" > "$FIX/depot/typ/b"; echo "plus bas" > "$FIX/depot/typ/sous/c"
git -C "$FIX/depot" add -A; git -C "$FIX/depot" commit -qm "feat: PR 113, fichier vers répertoire"
SHA[113]="$(git -C "$FIX/depot" rev-parse HEAD)"
git -C "$FIX/depot" rm -rq typ; for i in $(seq 1 200); do echo "ligne $i redevenue fichier"; done > "$FIX/depot/typ"
git -C "$FIX/depot" add -A; git -C "$FIX/depot" commit -qm "feat: PR 114, répertoire vers fichier"
SHA[114]="$(git -C "$FIX/depot" rev-parse HEAD)"; git -C "$FIX/depot" push -q origin main 2> /dev/null
jq -n --arg a "${SHA[113]}" --arg b "${SHA[114]}" '[
  {number:113, title:"PR 113", mergedAt:"2026-11-19T19:00:00Z", mergeCommit:{oid:$a}},
  {number:114, title:"PR 114", mergedAt:"2026-11-19T20:00:00Z", mergeCommit:{oid:$b}}]' > "$FIX/prs.json"
E18="$FIX/e18"; lance "$E18" init --depuis 2026-11-19T19:00:00Z > /dev/null
FAUX=(CODEX_CONTROLEUR_DIFF_MAX=1000)
check "type changé, passage" "$(lance "$E18" quotidien)" 0
FAUX=()
check "type changé, curseur" "$(faites "$E18")" "[113,114]"
for n in 113 114; do
  Q="$E18/bruts/$(date -u +%Y-%m-%d)/pr$n/entree.diff"
  contient "type changé $n, plan" "$Q" "PLAN DE LECTURE"
  contient "type changé $n, descendants exclus" "$Q" "':(exclude,literal)typ/'"
  contient "type changé $n, libellé" "$Q" "(chemins sous typ/ lus à part)"
  [[ "$n" == 113 ]] && pp="$P113" || pp="${SHA[113]}"
  lire_plan "$Q" "$FIX/plan-lu"
  git -C "$FIX/depot" diff -M "$pp" "${SHA[$n]}" -- . > "$FIX/diff-filtre"
  check "type changé $n, lectures = diff filtré" "$(cmp -s "$FIX/plan-lu" "$FIX/diff-filtre" && echo égal || echo différent)" égal
done

# 30. Ligne plus longue que le seuil (mandat GP, constat 12-10#pr2315#2) : jamais coupée, remise
#     seule dans un morceau signalé ; le texte remis à Codex le dit ; tout autre morceau reste
#     ≤ DIFF_MAX et les lectures égalent le diff filtré.
P115="$(git -C "$FIX/depot" rev-parse HEAD)"
{ for i in $(seq 1 100); do echo "ligne courte $i"; done; head -c 10000 /dev/zero | tr '\0' z; echo
  for i in $(seq 1 100); do echo "fin $i"; done; } > "$FIX/depot/long.txt"
git -C "$FIX/depot" add -A; git -C "$FIX/depot" commit -qm "feat: PR 115, ligne longue"
SHA[115]="$(git -C "$FIX/depot" rev-parse HEAD)"; git -C "$FIX/depot" push -q origin main 2> /dev/null
jq -n --arg a "${SHA[115]}" '[{number:115, title:"PR 115", mergedAt:"2026-11-19T21:00:00Z", mergeCommit:{oid:$a}}]' > "$FIX/prs.json"
E19="$FIX/e19"; lance "$E19" init --depuis 2026-11-19T21:00:00Z > /dev/null
FAUX=(CODEX_CONTROLEUR_DIFF_MAX=3000)
check "ligne longue, passage" "$(lance "$E19" quotidien)" 0
FAUX=()
V="$E19/bruts/$(date -u +%Y-%m-%d)/pr115"
contient "ligne longue, en-tête du plan" "$V/entree.diff" "sauf une ligne plus longue que le seuil, jamais coupée"
contient "ligne longue, morceau signalé" "$V/entree.diff" "(morceau de 10002 octets, au-delà du seuil : une seule ligne plus longue que 3000 octets, jamais coupée)"
contient "ligne longue, objet remis à Codex" "$V/prompt.txt" "une ligne plus longue que ce seuil n'est jamais coupée"
: > "$FIX/plan-lu"; trop=0; signales=0
while IFS= read -r c; do
  (cd "$FIX/depot" && bash -c "$c") > "$FIX/morceau"; cat "$FIX/morceau" >> "$FIX/plan-lu"
  t="$(stat -c %s "$FIX/morceau")"
  if [[ "$t" -gt 3000 ]]; then
    # Au-delà du seuil : une seule ligne, et le plan le signale sous sa commande.
    if [[ "$(wc -l < "$FIX/morceau")" -eq 1 ]] && grep -A1 -F -- "  $c" "$V/entree.diff" | grep -qF "(morceau de $t octets"; then
      signales=$((signales + 1)); else trop=$((trop + 1)); fi
  fi
done < <(sed -n 's/^  \(git diff .*\)$/\1/p' "$V/entree.diff")
git -C "$FIX/depot" diff -M "$P115" "${SHA[115]}" -- . > "$FIX/diff-filtre"
check "ligne longue, lectures = diff filtré" "$(cmp -s "$FIX/plan-lu" "$FIX/diff-filtre" && echo égal || echo différent)" égal
check "ligne longue, morceau d'une ligne signalé" "$signales" 1
check "ligne longue, aucun autre morceau > DIFF_MAX" "$trop" 0
# Gros diff ordinaire (cas 21) : ni mention de ligne longue, ni exclusion de descendants.
absent "gros diff ordinaire, pas de ligne longue" "$P/entree.diff" "jamais coupée"
absent "gros diff ordinaire, objet inchangé" "$P/prompt.txt" "jamais coupée"
absent "gros diff ordinaire, pas d'exclusion" "$P/entree.diff" ":(exclude,literal)"

# 31. Constat sans localisation ni preuve exploitable : passage refusé (code 1), PR en attente, puis
#     relue au passage suivant. Le schéma remis à Codex porte les mêmes contraintes.
SCH="$(dirname "$SCRIPT")/constats.schema.json"
check "schéma, ligne au moins 1" "$(jq '.properties.findings.items.properties.line.minimum' "$SCH")" 1
check "schéma, champs non vides" \
  "$(jq -c '[.properties.findings.items.properties | to_entries[] | select(.value.pattern == "\\S") | .key] | sort' "$SCH")" \
  '["evidence","file","proposed_fix","title"]'
E20="$FIX/e20"; lance "$E20" init --depuis 2026-11-19T21:00:00Z > /dev/null
AVANT="$(sha256sum < "$E20/curseur.json")"
for ko_constat in '.findings[0].file=""' '.findings[0].line=0' '.findings[0].line=-3' '.findings[0].line=null' \
  '.findings[0].title=" "' '.findings[0].evidence=""' '.findings[0].proposed_fix="\n"' 'del(.findings[0].evidence)' \
  '.findings[0].line=1.5' 'del(.findings[0].severity)' '.findings[0].severity="hig"' '.findings[0].category="x"' \
  '.findings[0].confidence=null' '.findings += [.findings[0] | .file=""]'; do
  echo "$ko_constat" > "$FIX/constat-ko"
  check "constat refusé, $ko_constat" "$(lance "$E20" quotidien)" 1
  contient "constat refusé, message, $ko_constat" "$E20.out" "sortie refusée"
done
check "constat refusé, curseur intact" "$(sha256sum < "$E20/curseur.json")" "$AVANT"
check "constat refusé, rapport" "$(cron "$E20")" "error"
echo '.findings=[]' > "$FIX/constat-ko"
check "aucun constat, accepté" "$(lance "$E20" quotidien)" 0
check "aucun constat, PR relue" "$(faites "$E20")" "[115]"
rm -f "$FIX/constat-ko"

echo "codex-controleur : $ok vérifications réussies, $ko en échec"
[[ "$ko" -eq 0 ]]
