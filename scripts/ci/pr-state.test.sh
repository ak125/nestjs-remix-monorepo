#!/usr/bin/env bash
# HA hors CI. bash scripts/ci/pr-state.test.sh utilise un faux gh sans réseau par défaut.
set -uo pipefail
S="$(cd "$(dirname "$0")" && pwd)/pr-state.sh"
command -v jq >/dev/null || { echo "jq absent" >&2; exit 2; }
# Contrat réel optionnel, lecture seule depuis un dépôt de confiance avec gh connecté.
# Usage explicite : bash scripts/ci/pr-state.test.sh --github NUMERO
if [ "$#" -gt 0 ]; then
  [[ $# == 2 && "$1" == --github && "$2" =~ ^[1-9][0-9]*$ ]] || exit 2
  set -e
  for mode in "$2" --toutes; do
    rc=0
    result=$(bash "$S" --json "$mode") || rc=$?
    case "$rc" in 0|1|3) ;; *) exit 1 ;; esac
    jq -er --arg mode "$mode" '
      .rows | select(type=="array" and all(.verdict!="ILLISIBLE")) |
      if $mode=="--toutes" then select(all(.state=="OPEN"))
      else select(length==1 and .[0].number==($mode|tonumber)) end |
      "ok    GitHub " + $mode + " (" + (length|tostring) + " PR)"' <<<"$result"
  done
  exit 0
fi
unset PLAFOND DETAIL_LU ARRIVEE PROTECTION_FINALE GH_HOST TEST_WEB TEST_API VARIATION CONFIRM COURSE FINAL_CHECK
# Chemin absolu avant tout changement de répertoire. Aucune écriture
# ni suppression si mktemp échoue ou ne fournit pas le dossier demandé.
private_dir() {
  local parent="$1" path
  [[ "$parent" = /* ]] || return 1
  path=$(mktemp -d -- "$parent/pr-state.XXXXXXXXXX") || return 1
  [[ "$path" = "$parent"/pr-state.?????????? && -d "$path" && ! -L "$path" && -O "$path" ]] || return 1
  printf '%s\n' "$path"
}
tmp_root=$(cd -P -- "${TMPDIR:-/tmp}" && pwd -P) || exit 2
T=$(private_dir "$tmp_root") || exit 2
readonly T
trap 'rm -rf -- "$T"' EXIT
D="$T/bin"
readonly D
# Un deux-points transformerait le dossier privé en plusieurs entrées PATH.
[[ "$D" != *:* ]] || exit 2
mkdir -- "$D" || exit 2
fail=0

cat > "$D/gh" <<'STUB' || exit 2
#!/usr/bin/env bash
set -eu
if [[ ${1:-} == --pr-state-probe ]]; then echo gh; exit 0; fi
D="$(dirname "$0")"
[ "$1" = api ] || exit 9
if [[ "$2" == --method && "${4:-}" == *compare/* ]]; then
  echo appel >> "$STUB_STATE/compares"
fi
case "${INCIDENT:-}:$2:${4:-}" in
  graphql:graphql:*|base:--method:*branches/*|compare:--method:*compare/*)
    echo 'MARQUEUR_test_document_invalide'
    exit 0 ;;
  commande:--method:*branches/*)
    echo 'MARQUEUR_test_commande' >&2
    exit 1 ;;
esac
case "${SLOW:-}:$2:${4:-}" in
  graphql:graphql:*|base:--method:*branches/*|compare:--method:*compare/*)
    trap '' TERM
    exec sleep 8 ;;
esac
case "$2" in
  graphql)
    repo=
    for arg in "$@"; do
      case "$arg" in owner=*) owner=${arg#owner=};; name=*) repo="$owner/${arg#name=}";; esac
    done
    file="$STUB_STATE/query.graphql"
    for arg in "$@"; do
      if [[ $arg == query=* ]]; then
        if [[ $arg == *"query ConfirmTargets("* ]]; then
          export FINAL_CHECK=1
          file="$STUB_STATE/final.graphql"
          # La confirmation peut inclure des identités légères, mais jamais
          # plus de huit ensembles complets d’avis et de contrôles.
          if [[ -n "${PLAFOND:-}" ]]; then
            n=$(grep -cF '...Evidence' <<<"$arg")
            [[ "$n" -eq "$PLAFOND" ]] || exit 9
          fi
        fi
        if [[ $arg == *"page0:pullRequests("* ]]; then
          export CONFIRM=1
          [[ $arg != *"page1:pullRequests("* || " $* " == *" after1=a "* ]] || exit 9
          file="$STUB_STATE/confirm.graphql"
        fi
        printf '%s' "${arg#query=}" > "$file"
      fi
    done
    if [[ "$repo" == AK125/nestjs-remix-monorepo ]]; then repo=ak125/nestjs-remix-monorepo; fi
    if grep -q 'pullRequests(' "$file"; then
      page=0
      for arg in "$@"; do
        case "$arg" in
          --paginate|--slurp) exit 9 ;;
          endCursor=a) page=1 ;;
          endCursor=*) exit 9 ;;
        esac
      done
      if [[ "${SLOW:-}" == pages ]]; then sleep 0.65; fi
      # Une ouverture après les lectures de détail doit invalider la file.
      if [[ -n "${CONFIRM:-}" ]]; then
        if [[ -n "${DEPART:-}" ]]; then
          jq -n --arg repo "$repo" '{data:{repository:{nameWithOwner:$repo,page0:{
            totalCount:0,pageInfo:{hasNextPage:false,endCursor:null},nodes:[]}}}}'
          exit
        fi
        if [[ -e "$STUB_STATE/final.graphql" ]]; then export DETAIL_LU=1; fi
      fi
      if [[ -n "${DEPART:-}" ]]; then
        if [[ ! -f "$STUB_STATE/premier" ]]; then
          : > "$STUB_STATE/premier"
          jq --arg repo "$repo" '{data:{repository:{nameWithOwner:$repo,pullRequests:{
            totalCount:1,pageInfo:{hasNextPage:false,endCursor:"a"},nodes:[.]}}}}' "$D/pr1.0.json"
        else
          jq -n --arg repo "$repo" '{data:{repository:{nameWithOwner:$repo,pullRequests:{
            totalCount:0,pageInfo:{hasNextPage:false,endCursor:null},nodes:[]}}}}'
        fi
        exit
      fi
      jq -s --arg repo "$repo" --arg bad "${BAD_PAGE:-}" --argjson page "$page" '
        def page($more; $cursor; $rows):
          {data:{repository:{nameWithOwner:$repo,pullRequests:{totalCount:9,
            pageInfo:{hasNextPage:$more,endCursor:$cursor},nodes:$rows}}}};
        .[0] as $draft | .[1] as $open |
        [page(true; "a"; [$draft] + [range(101;108) as $id | $open | .number=$id |
            (if $id==107 then .headRefOid=("b"*40) | .commits.nodes[0].commit.oid=.headRefOid else . end) |
            .commits.nodes[0].commit |= (
              .associatedPullRequests.nodes[0].number=$id |
              .statusCheckRollup.contexts.nodes[].checkSuite.matchingPullRequests.nodes[0].number=$id)]),
         page(false; "b"; [$open])] |
        if $bad=="merged" then .[1].data.repository.pullRequests.nodes[0].state="MERGED"
        elif $bad=="duplicate" then .[1].data.repository.pullRequests.nodes[0].number=5
        elif $bad=="missing" then .[:1]
        elif $bad=="count" then .[1].data.repository.pullRequests.totalCount=10
        elif $bad=="cursor" then .[0].data.repository.pullRequests.pageInfo.endCursor=null
        elif $bad=="extra" then .[0].data.repository.pullRequests.pageInfo.hasNextPage=false
        elif $bad=="partial" then .[1].errors=[{message:"partial"}]
        elif $bad=="malformed" then .[1].errors={message:"partial"}
        elif $bad=="repeat" then .[1].data.repository.pullRequests.pageInfo.endCursor="a"
        elif $bad=="overflow" then .[1].data.repository.pullRequests.pageInfo.hasNextPage=true
        elif $bad=="une" then [page(false; "a"; [$open])] | .[0].data.repository.pullRequests.totalCount=1
        elif $bad=="empty" then [page(false; null; [])] | .[0].data.repository.pullRequests.totalCount=0
        else . end |
        if env.VARIATION then
          .[] .data.repository.pullRequests.nodes[] |= (
            .isDraft=false | .mergeStateStatus="CLEAN" |
            .headRefOid=(("d"*37)+((100+.number)|tostring)) | .commits.nodes[0].commit.oid=.headRefOid |
            if .reviews.totalCount==1 then .reviews.nodes[0].commit.oid=.headRefOid else . end)
        else . end |
        if env.CONFIRM=="1" then
          {data:{repository:{nameWithOwner:$repo, page0:.[0].data.repository.pullRequests,
            page1:.[1].data.repository.pullRequests}}} |
          if .data.repository.page1==null then del(.data.repository.page1) else . end |
          if env.ARRIVEE=="oui" and (env.DETAIL_LU=="1" or $bad=="empty") then
            .data.repository.page0.totalCount+=1
          else . end |
          if env.VARIATION=="echange" then .data.repository.page0.nodes[0].number=99
          elif env.VARIATION=="tete" then .data.repository.page1.nodes[0].headRefOid=("c"*40)
          elif env.VARIATION=="base" then .data.repository.page0.nodes[1].baseRef.target.oid=("e"*40)
          elif env.VARIATION=="brouillon" then .data.repository.page0.nodes[0].isDraft=true
          elif env.VARIATION=="fin" then .data.repository.page1.pageInfo.hasNextPage=true
          elif env.VARIATION=="total" then .data.repository.page0.totalCount=10
          elif env.VARIATION=="absent" then del(.data.repository.page1)
          elif env.VARIATION=="erreur" then .errors=[{message:"partial"}]
          elif env.VARIATION=="malformed" then .errors={message:"partial"}
          else . end
        else .[$page] end' "$D/pr5.0.json" "$D/pr70.0.json" > "$STUB_STATE/page.${CONFIRM:+confirm}$page"
      cat "$STUB_STATE/page.${CONFIRM:+confirm}$page"
      exit
    fi
    if [[ -n "${DEPART:-}" ]]; then
      jq --arg repo "$repo" --arg etat "$DEPART" '{data:{repository:{nameWithOwner:$repo,p1:(.state=$etat)}}}' "$D/pr1.0.json"
      exit
    fi
    results=()
    while read -r n; do
      k=$(cat "$STUB_STATE/n.$n" 2>/dev/null || echo 0)
      echo $((k+1)) > "$STUB_STATE/n.$n"
      if [[ $k -gt 0 && -n "${FINAL_CHECK:-}" ]]; then k=$((k-1)); fi
      f="$D/pr$n.$k.json"; [ -f "$f" ] || f="$D/pr$n.0.json"
      if [[ -e "$STUB_STATE/page.0" ]]; then
        f="$STUB_STATE/relue.$n"
        jq --argjson n "$n" '.data.repository.pullRequests.nodes[]? | select(.number==$n)' "$STUB_STATE"/page.[01] > "$f"
      fi
      results+=("$f")
    done < <(grep -oE 'p[0-9]+:pullRequest' <<<"$*" | tr -cd '0-9\n')
    jq -s --arg repo "$repo" --arg bad "${BAD_TARGET:-}" '
      {data:{repository:((map({key:("p"+(.number|tostring)),value:.})|from_entries)+{nameWithOwner:$repo})}} |
      if $bad=="malformed" or (env.FINAL_CHECK=="1" and env.COURSE=="malformed") then
        .errors={message:"partial"}
      elif $bad=="empty" then .errors=[]
      elif $bad=="null" then .errors=null
      else . end |
      .data.repository |= (
        if env.FINAL_CHECK=="1" and length==10 and env.COURSE=="retrait-tardif" then
          .p191.reviews.nodes[0].state="DISMISSED"
        elif env.FINAL_CHECK=="1" and length==10 and env.COURSE=="rouge-tardif" then
          .p191.commits.nodes[0].commit.statusCheckRollup.contexts.nodes[1].conclusion="FAILURE"
        elif env.FINAL_CHECK=="1" then
          if env.COURSE=="retrait" then .[] |= (if type=="object" and .reviews.totalCount==1 then .reviews.nodes[0].state="DISMISSED" else . end)
          elif env.COURSE=="rouge" then .[] |= (if type=="object" then .commits.nodes[0].commit.statusCheckRollup.contexts.nodes[1].conclusion="FAILURE" else . end)
          elif env.COURSE=="tete" then .p191.headRefOid=("b"*40)
          elif env.COURSE=="derniere" then .p199.headRefOid=("b"*40)
          elif env.COURSE=="base" then .p191.baseRef.target.oid=("f"*40)
          elif env.COURSE=="etat" then .p191.state="CLOSED"
          elif env.COURSE=="brouillon" then .p191.isDraft=true
          elif env.COURSE=="decision" then .p191.reviewDecision="CHANGES_REQUESTED"
          elif env.COURSE=="absente" then del(.p191)
          elif env.COURSE=="erreur" then null
          else . end
        elif $bad=="wrong" then .p70.number=71
        elif $bad=="string" then .p70.number="70"
        elif $bad=="swap" then .p70.number=6 | .p6.number=70
        elif $bad=="extra" then .p71=.p70
        elif $bad=="repo" then .nameWithOwner="autre/projet"
        elif $bad=="chunk" and has("p86") then .p86.number=87
        else . end)' "${results[@]}" ;;
  --method)
    [ "$3" = GET ] || exit 9
    case "$4" in
      *branches/*) [ -z "${BAD_BASE:-}" ] || exit 1
        if [[ -n "${PROTECTION_FINALE:-}" ]]; then
          if [[ -f "$STUB_STATE/protection" ]]; then
            [[ "$PROTECTION_FINALE" != panne ]] || exit 1
            export PROTECTION_CASE="$PROTECTION_FINALE"
          fi
          : > "$STUB_STATE/protection"
        fi
        jq -n '
          {name:"main",protected:true,commit:{sha:env.BASE_SHA},
           protection:{required_status_checks:{
             contexts:["A","DoD x","🚦 Circuit de fusion"],
             checks:[{context:"A",app_id:(if env.ANY_APP=="1" then null else 1 end)},
                     {context:"DoD x",app_id:1},{context:"🚦 Circuit de fusion",app_id:1}]}}} |
          env.PROTECTION_CASE as $cas |
          if $cas=="wrong-base" then .name="autre"
          elif $cas=="disabled" then .protected=false
          else .protection.required_status_checks |= (
            if $cas=="ajout" then .checks+=[{context:"Nouveau",app_id:1}] | .contexts+=["Nouveau"]
            elif $cas=="retrait" then .checks= .checks[1:] | .contexts= .contexts[1:]
            elif $cas=="origine" then .checks[0].app_id=42
            elif $cas=="ordre" then .checks|=reverse | .contexts|=reverse
            elif $cas=="no-checks" then del(.checks)
            elif $cas=="no-contexts" then del(.contexts)
            elif $cas=="fewer-checks" then del(.checks[0])
            elif $cas=="fewer-contexts" then del(.contexts[0])
            elif $cas=="other" then .contexts[0]="B"
            elif $cas=="duplicate-check" then .checks[0]=.checks[1]
            elif $cas=="duplicate-context" then .contexts[0]=.contexts[1]
            elif $cas=="both-duplicate" then .contexts[0]=.contexts[1] | .checks[0]=.checks[1]
            elif $cas=="bad-name" then .contexts[0]=5 | .checks[0].context=5
            elif $cas=="blank" then .contexts[0]=" " | .checks[0].context=" "
            elif $cas=="reverse" then .contexts |= reverse
            else . end)
          end' ;;
      *compare/*)
        [ -z "${BAD_CMP:-}" ] || exit 1
        pair=${4#*/compare/}
        base=${pair%%...*}
        head=${pair#*...}
        head=${head%%\?*}
        repo=${4#repos/}
        jq -cn --arg repo "${repo%%/compare/*}" --arg base "$base" --arg head "$head" '
          (if env.CMP_DATA then env.CMP_DATA|fromjson else {behind_by:0,ahead_by:1} end) |
          .base_commit.sha=$base | .total_commits=.ahead_by |
          .status=(if .ahead_by==0 and .behind_by==0 then "identical"
                   elif .ahead_by==0 then "behind"
                   elif .behind_by==0 then "ahead" else "diverged" end) |
          .merge_base_commit.sha=(if .behind_by==0 then $base elif .ahead_by==0 then $head else "f"*40 end) |
          ($repo + "/compare/" + $base + "..." + $head) as $path |
          .url=("https://"+(env.TEST_API // "api.github.com")+"/repos/"+$path) |
          .html_url=("https://"+(env.TEST_WEB // "github.com")+"/"+$path) |
          .commits=(if .ahead_by==0 then [] elif .ahead_by==1 then [{sha:$head}] else [{sha:("e"*40)}] end) |
          if env.BAD_PAIR=="head" then .url=(.url[:-40]+("d"*40)) | .html_url=(.html_url[:-40]+("d"*40))
          elif env.BAD_PAIR=="repo" then .url=("https://api.github.com/repos/inconnu/"+$path)
          elif env.BAD_PAIR=="site" then .html_url=(.html_url+"?autre")
          elif env.BAD_PAIR=="sans-url" then del(.url)
          elif env.BAD_PAIR=="first-base" then .commits[0].sha=$base
          elif env.BAD_PAIR=="first-ancestor" then .commits[0].sha=.merge_base_commit.sha
          elif env.BAD_PAIR=="first-head" then .commits[0].sha=$head
          elif env.BAD_PAIR=="first-invalid" then .commits[0].sha=["x"]
          elif env.BAD_PAIR=="commit" then .commits[0].sha=("d"*40)
          elif env.BAD_PAIR=="vide" then .commits=[]
          elif env.BAD_PAIR=="base" then .base_commit.sha=("d"*40)
          elif env.BAD_PAIR=="status" then .status="behind"
          elif env.BAD_PAIR=="total" then .total_commits=42
          elif env.BAD_PAIR=="ancestor" then .merge_base_commit.sha=$head
          elif env.BAD_PAIR=="absent" then del(.merge_base_commit)
          else . end' ;;
      *) exit 9 ;;
    esac ;;
  *) exit 9 ;;
esac
STUB
chmod +x "$D/gh" || exit 2

# Garder le vrai Git, sauf pour simuler une commande qui ne répond plus.
export REAL_GIT
REAL_GIT=$(type -P git) || exit 2
[[ $REAL_GIT = /* && -x $REAL_GIT ]] || exit 2
cat > "$D/git" <<'STUB' || exit 2
#!/usr/bin/env bash
if [[ ${1:-} == --pr-state-probe ]]; then echo git; exit 0; fi
if [ "$1" = "${FAIL_GIT:-}" ]; then exit 128; fi
if [ "$1" = "${SLOW_GIT:-}" ]; then
  trap '' TERM
  exec sleep 8
fi
exec "$REAL_GIT" "$@"
STUB
chmod +x "$D/git" || exit 2

# Aucun repli sur gh ou git du PATH appelant. Seules les commandes
# nécessaires aux doubles et au diagnostic sont visibles dans run.
for tool in bash node jq sed timeout tr grep cat sleep dirname; do
  path=$(type -P "$tool") || exit 2
  [[ $path = /* && -x $path ]] || exit 2
  ln -s -- "$path" "$D/$tool" || exit 2
done
for stub in gh git; do
  if [[ $(PATH="$D" "$D/$stub" --pr-state-probe) != "$stub" ]]; then
    echo "Double $stub inexécutable. Vérifier TMPDIR." >&2
    exit 2
  fi
done
echo "ok    doubles gh et git exécutables sans repli sur le PATH appelant"

# Neutraliser aussi les répertoires d’objets, modèles, hooks et options
# transmis par un appelant Git avant toute commande dans le banc hors ligne.
clear_git_environment() {
  local key
  for key in "${!GIT_@}"; do unset -v "$key" || return 1; done
  return 0
}
clear_git_environment || exit 2
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.invalid
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.invalid
export GIT_TEMPLATE_DIR="" GIT_ATTR_NOSYSTEM=1 GIT_ALLOW_PROTOCOL=file
(
  set -e
  mkdir -- "$T/objets-temoins"
  export GIT_OBJECT_DIRECTORY="$T/objets-temoins" GIT_INDEX_FILE="$T/index-temoin"
  export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=core.bare GIT_CONFIG_VALUE_0=true
  clear_git_environment
  [[ ! -v GIT_CONFIG_COUNT && ! -v GIT_CONFIG_KEY_0 && ! -v GIT_CONFIG_VALUE_0 ]]
  export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_TEMPLATE_DIR=
  git init -q -b main "$T/isolement"
  cd "$T/isolement"
  echo essai > fichier
  git add fichier
  oid=$(git rev-parse :fichier)
  test -f ".git/objects/${oid:0:2}/${oid:2}"
  test -f .git/index
  test ! -e "$T/index-temoin"
  test -z "$(find "$T/objets-temoins" -mindepth 1 -print -quit)"
)
if [ "$?" -ne 0 ]; then exit 2; fi
echo "ok    objets, index et options Git isolés de l’appelant"
policies() {
  local dir=.spec/00-canon/repository-registry
  mkdir -p "$dir" .github/workflows &&
  printf '%s\n' 'jobs:' '  plan:' '    env: {OWNER_LOGIN: ak125}' '    steps: [{id: plan}]' '  act:' '    steps: [{id: execute, env: {OWNER_LOGIN: ak125}}]' > .github/workflows/merge-train.yml &&
  echo 'jobs: {circuit: {env: {OWNER_LOGIN: ak125}, steps: [{}]}}' > .github/workflows/merge-circuits.yml &&
  echo 'jobs: {decide: {env: {OWNER_LOGIN: ak125}, steps: [{}]}}' > .github/workflows/merge-circuits-relais.yml &&
  git add .github/workflows &&
  echo 'entries: [{glob: "intermediaire", owner: test, domain: test, risk: medium}, {glob: "**", owner: test, domain: test, risk: low}]' > "$dir/ownership.yaml" &&
  echo '/prive @ak125' > .github/CODEOWNERS &&
  git add .github/CODEOWNERS "$dir/ownership.yaml"
}
git init -q -b main "$T/base" && cd "$T/base" && policies && git commit -qm règles || exit 2
BASE_SHA=$(git rev-parse HEAD) || exit 2
export BASE_SHA
# L’arbre modifié n’a aucune autorité sur le classement.
echo '/public @ak125' > .github/CODEOWNERS

# pr <n> <k> <surcharges jq> <rollup JSON> : écrit la fixture n.k
pr() {
  jq -n --argjson n "$1" --argjson roll "$4" '{
    number:$n, title:("t\($n)"), state:"OPEN", isDraft:false, isCrossRepository:false,
    baseRefName:"main", baseRef:{target:{oid:env.BASE_SHA}},headRefOid:("a"*40),
    changedFiles:1, files:{totalCount:1,nodes:[{path:"public",changeType:"MODIFIED"}]},
    mergeable:"MERGEABLE", mergeStateStatus:"CLEAN", labels:{totalCount:1,nodes:[{name:"circuit:faible"}]},
    autoMergeRequest:{enabledAt:"2026-01-01T01:00:00Z"}, reviewDecision:null, reviews:{totalCount:0,nodes:[]},
    commits:{nodes:[{commit:{oid:("a"*40),associatedPullRequests:{totalCount:1,nodes:[{number:$n}]},statusCheckRollup:{contexts:{
      totalCount:(($roll|length)+1), nodes:(($roll + [{__typename:"CheckRun",name:"🚦 Circuit de fusion",status:"COMPLETED",conclusion:"SUCCESS"}])
        | to_entries | map(.value+{databaseId:(.key+1),checkSuite:{matchingPullRequests:{totalCount:1,nodes:[{number:$n}]},app:{databaseId:1},workflowRun:{event:"pull_request",runNumber:(.key+1),workflow:{name:"W",id:"W_1"}}}}))}}}}]}
  } | '"$3" > "$D/pr$1.$2.json" || exit 2
}
ck() { printf '{"__typename":"CheckRun","workflowName":"W","name":"%s","status":"%s","conclusion":"%s","createdAt":"%s"}' "$@"; }
DOD_KO=$(ck "DoD x" COMPLETED FAILURE 2026-01-01T00:00:00Z); DOD_OK=$(ck "DoD x" COMPLETED SUCCESS 2026-01-01T01:00:00Z)
# 1 : échec DoD relancé avec succès ; A en cours au premier relevé, réussi au second
pr 1 0 '.commits.nodes[0].commit.statusCheckRollup.contexts.nodes[2].conclusion=null' "[$DOD_KO,$DOD_OK,$(ck A IN_PROGRESS '' 2026-01-01T01:00:00Z)]"
pr 1 1 . "[$DOD_KO,$DOD_OK,$(ck A COMPLETED SUCCESS 2026-01-01T01:00:00Z)]"
# 2 : circuit élevé sans approbation, statut externe en erreur, requis A non enregistré
pr 2 0 '.files.nodes[0].path="prive" | .labels.nodes[0].name="circuit:eleve"' "[$DOD_OK,{\"__typename\":\"StatusContext\",\"context\":\"ext\",\"state\":\"ERROR\",\"createdAt\":\"2026-01-01T01:00:00Z\"}]"
# 3 : requis A non enregistré seulement
pr 3 0 '.headRefOid=("3"*40) | .commits.nodes[0].commit.oid=.headRefOid' "[$DOD_OK]"
# 5 : brouillon, fusion automatique armée
pr 5 0 '.isDraft=true | .autoMergeRequest={enabledAt:"2026-01-01T01:00:00Z"}' "[$DOD_OK,$(ck A COMPLETED SUCCESS 2026-01-01T01:00:00Z)]"
# 6 : fusionnée
pr 6 0 '.state="MERGED"' "[$DOD_OK,$(ck A COMPLETED SUCCESS 2026-01-01T01:00:00Z)]"

pr 70 0 . "[$DOD_OK,$(ck A COMPLETED SUCCESS 2026-01-01T01:00:00Z)]"

# LIMITE : secondes avant l'arrêt forcé du script (code 124), pour qu'une boucle sans fin soit un échec
run() {
  STUB_STATE=$(private_dir "$T") || exit 2
  export STUB_STATE
  local rc=0
  PATH="$D" timeout --kill-after=2 "${LIMITE:-30}" bash "$S" "$@" 2>"$T/err" || rc=$?
  # Même une sortie interrompue sans saut de ligne ne peut modifier le statut.
  printf '\nrc=%d\n' "$rc"
}
matches_result() {
  if [[ "$2" == rc=* ]]; then
    [[ "${1##*$'\n'}" == "$2" ]]
  else
    grep -qF -- "$2" <<<"$1"
  fi
}
chk() {
  if matches_result "$1" "$2"; then
    echo "ok    $3"
  else
    echo "ÉCHEC $3 (attendu : $2)"
    printf '%s\n' "$1" | sed 's/^/      /'
    fail=1
  fi
}
# Un timeout ou un message antérieur ne peut simuler le statut attendu.
for bad in rc=124 rc=137 rc=10 $'rc=1\nrc=0' 'message rc=1'; do
  if matches_result "$bad" rc=1; then exit 1; fi
done
echo "ok    statut final exact malgré un préfixe ou un message trompeur"
chk $'rc=124\nrc=1' rc=1 "seul le statut final fait foi"

# Chargement avant la moindre requête, dans un répertoire isolé.
boot="$T/modules absents #1"
mkdir -- "$boot" || exit 2
cp -- "$S" "$boot/pr-state.sh" || exit 2
for fault in entree import syntaxe; do
  case "$fault" in
    import) echo 'import "./absent.mjs";' > "$boot/pr-state.mjs" || exit 2;;
    syntaxe) echo 'const broken =' > "$boot/pr-state.mjs" || exit 2;;
  esac
  o=$(S="$boot/pr-state.sh" run --json 7)
  chk "$o" "rc=2" "erreur de chargement, aucune PR écartée ($fault)"
  chk "$(cat "$T/err")" "Chargement du diagnostic impossible" "cause de chargement explicite ($fault)"
done

# Exercices sans redirection vers le résultat d’un mktemp simulé.
if (mktemp() { return 1; }; private_dir "$T"); then exit 1; fi
echo "ok    refus d’une erreur de création du répertoire temporaire"
if (mktemp() { return 0; }; private_dir "$T"); then exit 1; fi
echo "ok    refus d’un chemin temporaire vide même avec succès"
if (mktemp() { echo /; }; private_dir "$T"); then exit 1; fi
echo "ok    refus d’un chemin hors du répertoire temporaire"

# Vérifier les requêtes complètes émises par le programme, avant toute réponse simulée.
# Le parseur GraphQL est livré avec la version de Prettier du dépôt.
check_query() {
  local mode="$1"; shift
  run "$@" >/dev/null
  local path="$STUB_STATE/query.graphql"
  (cd "$(dirname "$S")/../.." && node --input-type=module - "$path" "$mode" <<'NODE'
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";
import { format } from "prettier";
const [path, mode] = process.argv.slice(2);
const query = readFileSync(path, "utf8");
const parse = (text) => format(text, { parser: "graphql" });
const parsed = await parse(query);
if (mode === "toutes") {
  const confirm = await parse(readFileSync(path.replace(/query\.graphql$/, "confirm.graphql"), "utf8"));
  assert.match(confirm, /page0:\s*pullRequests\(/);
  assert.match(confirm, /page1:\s*pullRequests\(/);
  assert.match(confirm, /after:\s*\$after1/);
  assert.ok(!confirm.includes("statusCheckRollup"));
  assert.match(parsed, /pullRequests\(/);
  assert.match(parsed, /after:\s*\$endCursor/);
  assert.match(parsed, /states:\s*OPEN\b/);
  assert.match(parsed, /first:\s*8\b/);
  assert.match(parsed, /pageInfo\s*\{\s*hasNextPage\s+endCursor\s*\}/);
} else {
  for (const id of [5, 6]) assert.ok(parsed.includes("p" + id + ": pullRequest("));
  assert.ok(!parsed.includes("$endCursor"));
}
assert.match(parsed, /autoMergeRequest\s*\{\s*enabledAt\s*\}/);
assert.match(parsed, /submittedAt/);
assert.match(parsed, /statusCheckRollup/);
for (const field of ["associatedPullRequests", "matchingPullRequests"]) {
  assert.ok(parsed.includes(field + "(first: 1)"));
}
assert.match(parsed, /StatusContext/);
assert.match(parsed, /CheckRun/);
assert.match(parsed, /workflow\s*\{\s*id\s*\}/);
await assert.rejects(parse(query + "}"), SyntaxError);
await assert.rejects(parse(query.trimEnd().slice(0, -1)), SyntaxError);
NODE
  ) && echo "ok    syntaxe GraphQL $mode et deux témoins invalides" || fail=1
}
check_query cible 5 6
check_query toutes --toutes
run --json 70 >/dev/null
(cd "$(dirname "$S")/../.." && node --input-type=module - "$STUB_STATE/final.graphql" <<'NODE'
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";
import { format } from "prettier";
const query = await format(readFileSync(process.argv[2], "utf8"), { parser: "graphql" });
assert.match(query, /query ConfirmTargets/);
for (const part of ["reviews(", "submittedAt", "statusCheckRollup", "contexts(", "conclusion", "matchingPullRequests("]) assert.ok(query.includes(part));
assert.ok(query.includes("p70: pullRequest(") && query.includes("headRefOid"));
NODE
) || exit 1
for bad in wrong string swap extra repo; do
  o=$(BAD_TARGET=$bad run --json 70 6)
  chk "$o" "rc=2" "dépôt ou alias incohérent en mode ciblé ($bad)"
done
# Une tête partagée dans deux lots contredit les associations individuelles.
for n in {71..86}; do
  pr "$n" 0 '.headRefOid=(("0"*40)+($n|tostring))[-40:] | .commits.nodes[0].commit.oid=.headRefOid' "[$DOD_OK,$(ck A COMPLETED SUCCESS 2026-01-01T01:00:00Z)]"
done
o=$(PLAFOND=8 run --json {71..86})
chk "$o" "rc=3" "deux lots, aucune confirmation au-delà du plafond"
chk "$(sed '$d' <<<"$o" | jq -c '[.rows[] | select(.verdict=="PRÊTE") | .number]')" '[71,72,73,74,75,76,77,78]' "huit dossiers vérifiés ensemble"
chk "$(sed '$d' <<<"$o" | jq -c '[.rows[] | select(.verdict=="ATTENDRE") | .number]')" '[79,80,81,82,83,84,85,86]' "reste visible sans faux feu vert"
chk "$o" 'lecture ciblée' "raison de mise en attente"
o=$(PLAFOND=8 run --json {79..86})
chk "$o" 'rc=0' "confirmation des huit autres par lecture ciblée"
for n in {201..223}; do
  pr "$n" 0 '.isDraft=true | .headRefOid=(("0"*40)+($n|tostring))[-40:] | .commits.nodes[0].commit.oid=.headRefOid' "[$DOD_OK,$(ck A COMPLETED SUCCESS 2026-01-01T01:00:00Z)]"
done
o=$(PLAFOND=1 run --json {201..223} 71)
chk "$o" "rc=1" "23 brouillons et une seule confirmation détaillée"
chk "$(sed '$d' <<<"$o" | jq -c '[.rows|length, (.[] | select(.verdict=="PRÊTE")|.number)]')" '[24,71]' "identités conservées, dernière cible confirmée"
pr 86 0 '.headRefOid=(("0"*38)+"71") | .commits.nodes[0].commit.oid=.headRefOid' "[$DOD_OK,$(ck A COMPLETED SUCCESS 2026-01-01T01:00:00Z)]"
for ordre in direct inverse; do
  if [[ $ordre == direct ]]; then o=$(run --json {71..86}); else o=$(run --json {86..71}); fi
  chk "$o" "rc=3" "tête partagée entre lots ($ordre)"
  chk "$(sed '$d' <<<"$o" | jq -c '[.rows[] | select(.reasons | join(" ") | contains("tête partagée")) | .number] | sort')" "[71,86]" "les deux PR liées attendent ($ordre)"
done
o=$(BAD_TARGET=chunk run --json {71..86}); chk "$o" "rc=2" "numéro incorrect dans le deuxième lot ciblé"

o=$(run 1);                              chk "$o" "rc=3" "contrôle en cours sans attente : code 3"
                                         chk "$o" "en attente : A" "nom du contrôle en attente"
o=$(run --attendre 30 --intervalle 5 1); chk "$o" "rc=0" "avec attente bornée : prête, code 0"
                                         chk "$o" "PRÊTE" "verdict PRÊTE"
                                         chk "$o" "1 échec(s) antérieur(s) remplacé(s)" "échec relancé non compté"
                                         chk "$(cat "$T/err")" "relecture dans 5 s" "attente annoncée sur stderr"
o=$(run 2);                              chk "$o" "rc=1" "écartée : code 1"
                                         chk "$o" "approbation owner absente" "circuit élevé sans approbation"
                                         chk "$o" "en échec : ext" "statut externe en échec"
                                         chk "$o" "requis non enregistré(s) : A" "requis non enregistré"
o=$(run 3);                              chk "$o" "rc=3" "requis non enregistré seul : code 3"
o=$(run 5);                              chk "$o" "brouillon, vérifier" "brouillon"
                                         chk "$o" "ARMÉE" "fusion automatique armée"
o=$(run 6);                              chk "$o" "rc=0" "fusionnée : code 0"
                                         chk "$o" "livraison à vérifier séparément" "fusion distincte de la livraison"
o=$(run 1 2);                            chk "$o" "rc=1" "plusieurs PR : l'écartée l'emporte"
o=$(run 4);                              chk "$o" "rc=2" "PR illisible : code 2"
for endpoint in graphql base compare; do
  o=$(SLOW=$endpoint LIMITE=3 run --attendre 1 5)
  chk "$o" "rc=2" "délai partagé de lecture dépassé sur $endpoint"
done
o=$(SLOW=graphql LIMITE=3 run --attendre 1 --toutes)
chk "$o" "rc=2" "délai de lecture en mode --toutes"
for budget in 8 20; do
  o=$(LIMITE=$((budget + 2)) run --attendre "$budget" 1)
  chk "$o" "rc=0" "dernière lecture dans le budget de $budget s avec intervalle par défaut"
  pause=$(sed -n 's/^relecture dans \([0-9]*\) s$/\1/p' "$T/err")
  if ! [[ "$pause" =~ ^[0-9]+$ ]] || ((pause < 5 || pause >= budget)); then exit 1; fi
  echo "ok    pause de 5 s minimum et réserve pour la relecture ($budget s)"
done
o=$(LIMITE=3 run --attendre 1 3)
chk "$o" "rc=3" "attente inachevée sans relance hors délai"
for option in --attendre --intervalle; do
  o=$(LIMITE=3 run "$option" 2147484 6)
  chk "$o" "rc=2" "durée hors limites pour $option"
done
o=$(run --intervalle 1 1);               chk "$o" "rc=2" "intervalle < 5 : code 2"
o=$(run);                                chk "$o" "rc=2" "sans PR : code 2"
# Option sans valeur (revue HOLD de #2321, mandat IM) : erreur d'usage, jamais une boucle sans fin
for opt in --repo --attendre --intervalle; do
  o=$(LIMITE=5 run 6 "$opt");            chk "$o" "rc=2" "$opt en dernier, sans valeur : code 2 sans boucler"
                                         chk "$(cat "$T/err")" "valeur manquante après $opt" "$opt en dernier : message"
  o=$(LIMITE=5 run "$opt");              chk "$o" "rc=2" "$opt seul : code 2 sans boucler"
  suiv=--attendre; [ "$opt" = --attendre ] && suiv=--intervalle
  o=$(LIMITE=5 run "$opt" "$suiv" 5 6);  chk "$o" "rc=2" "$opt suivi de $suiv : code 2"
                                         chk "$(cat "$T/err")" "valeur manquante après $opt" "$opt suivi de $suiv : message"
done
o=$(LIMITE=5 run --repo a/b --attendre 5 --intervalle 5 6)
                                         chk "$o" "rc=0" "les trois options avec leur valeur : code 0"
                                         chk "$o" "— a/b" "valeur de --repo prise en compte"
green="[$DOD_OK,$(ck A COMPLETED SUCCESS 2026-01-01T01:00:00Z)]"
exact='.files.nodes[0].path="prive" | .labels.nodes[0].name="circuit:eleve" | .reviews={totalCount:1,nodes:[{author:{login:"ak125"},state:"APPROVED",commit:{oid:.headRefOid},submittedAt:"2026-01-01T00:00:00Z"}]}'
# La liste de contrôles peut précéder la mise à jour du statut GitHub.
pr 52 0 '.mergeStateStatus="UNSTABLE"' "$green"
pr 52 1 . "$green"
# Le dernier relevé confirme la transition UNSTABLE → CLEAN.
pr 52 2 . "$green"
pr 53 0 '.mergeStateStatus="UNKNOWN"' "$green"
pr 54 0 '.mergeStateStatus="BLOCKED"' "$green"
pr 55 0 '.mergeStateStatus="DIRTY"' "$green"
pr 56 0 '.mergeable="UNKNOWN"' "$green"
pr 57 0 '.mergeStateStatus="HAS_HOOKS"' "$green"
o=$(run 52 --json); chk "$o" 'rc=3' "UNSTABLE malgré des contrôles verts, aucun feu vert"
chk "$o" 'GitHub UNSTABLE' "statut contradictoire identifié"
o=$(run --attendre 20 --intervalle 5 52); chk "$o" "rc=0" "attendre la confirmation de GitHub après UNSTABLE"
for n in 53 56 57; do
  o=$(run "$n"); chk "$o" 'rc=3' "état GitHub à confirmer ($n)"
done
for n in 54 55; do
  o=$(run "$n"); chk "$o" 'rc=1' "blocage GitHub malgré les contrôles verts ($n)"
done
pr 40 0 '.labels.nodes[0].name="circuit:moyen" | .files.nodes[0].path="prive"' "$green"
pr 41 0 '.files.nodes[0].changeType="RENAMED"' "$green"
pr 42 0 '.files.totalCount=2 | .changedFiles=2' "$green"
pr 43 0 '.changedFiles=2' "$green"
pr 44 0 '.labels.nodes[0].name="circuit:moyen"' "$green"
o=$(run 40 --json)
chk "$o" '"circuit":"eleve"' "zone réservée malgré le label moyen et l’arbre local modifié"
chk "$o" "approbation owner absente" "pas de feu vert sans avis propriétaire"
chk "$o" "rc=1" "PR armée mais classée élevée"
for n in 41 42 43 44; do
  o=$(run "$n"); chk "$o" "rc=3" "renommage, liste partielle ou étiquette incohérente ($n)"
done
pr 7 0 "$exact" "$green"
pr 8 0 "$exact | .reviews.nodes[0].author.login=\"autre\"" "$green"
pr 9 0 "$exact | .reviews.nodes[0].state=\"DISMISSED\"" "$green"
pr 10 0 "$exact | .reviews.nodes[0].commit.oid=(\"c\"*40)" "$green"
# Le champ du bilan peut valoir null mais ne doit jamais manquer.
for fault in 'del(.statusCheckRollup)' '.statusCheckRollup=false' '.statusCheckRollup=0' '.statusCheckRollup=""' '.statusCheckRollup={}' '.statusCheckRollup.contexts=null'; do
  pr 170 0 ".commits.nodes[0].commit |= ($fault)" "$green"
  o=$(run --json 170)
  chk "$o" "rc=2" "bilan incomplet ou invalide ($fault)"
  chk "$o" '"verdict":"ILLISIBLE"' "erreur de lecture du bilan ($fault)"
done
for rollup in 'null' '{"contexts":{"totalCount":0,"nodes":[]}}'; do
  pr 171 0 ".commits.nodes[0].commit.statusCheckRollup=$rollup" "$green"
  o=$(run --json 171)
  chk "$o" "rc=3" "bilan explicitement vide ($rollup)"
  chk "$o" '"verdict":"ATTENDRE"' "aucun succès présumé ($rollup)"
done
# Fin du bilan.
pr 11 0 '.commits.nodes[0].commit.statusCheckRollup.contexts.totalCount=101' "$green"
pr 12 0 '.commits.nodes[0].commit.statusCheckRollup.contexts.nodes[1].checkSuite.app.databaseId=2' "$green"
pr 13 0 '.autoMergeRequest=null | .labels.nodes[0].name="circuit:moyen"' "$green"
pr 14 0 '.reviews.totalCount=101' "$green"
pr 15 0 '.commits.nodes[0].commit.oid=("b"*40)' "$green"
pr 16 0 '.commits.nodes[0].commit.statusCheckRollup.contexts.nodes[1].conclusion="STALE"' "$green"
pr 17 0 '.commits.nodes[0].commit.statusCheckRollup.contexts.nodes[2].conclusion="SKIPPED"' "$green"
pr 18 0 '.baseRefName="branche-amont"' "$green"
o=$(run 17); chk "$o" "rc=1" "circuit sauté"
o=$(run 18); chk "$o" "hors du train" "PR empilée"
o=$(run 7); chk "$o" "owner exact" "approbation sur la tête"; chk "$o" "rc=0" "accord exact"
o=$(run --repo AK125/nestjs-remix-monorepo 7)
chk "$o" "rc=0" "propriétaire canonique malgré la casse de la requête"
chk "$o" "owner exact" "approbation réelle du compte renvoyé par GitHub"
o=$(run --repo AK125/nestjs-remix-monorepo 8)
chk "$o" "rc=1" "aucune attribution à un autre auteur malgré la casse"
for n in 8 9; do o=$(run "$n"); chk "$o" "rc=1" "autre auteur ou retrait ($n)"; done
o=$(run 10); chk "$o" "rc=3" "objet Git indisponible"; chk "$o" "report non vérifiable" "aucun report présumé"
for n in 11 14 15; do o=$(run "$n"); chk "$o" "rc=2" "relevé incomplet ou tête mobile ($n)"; done
o=$(run 12); chk "$o" "rc=3" "App inattendue"
o=$(run 13); chk "$o" "fusion non armée" "circuit vert sans armement"; chk "$o" "rc=3" "armement en attente"
o=$(run 16); chk "$o" "rc=1" "contrôle périmé"
o=$(BAD_BASE=1 run 7); chk "$o" "rc=2" "protection inaccessible"
o=$(BAD_CMP=1 run 7); chk "$o" "rc=2" "comparaison inaccessible"
o=$(BAD_CMP=1 run --toutes --json); chk "$o" '"draft":true' "file complète avec brouillon"; chk "$o" "rc=2" "comparaison indisponible en file"
o=$(CMP_DATA='{"behind_by":2,"ahead_by":1}' run --json --toutes)
chk "$(sed '$d' <<<"$o" | jq -r '.rows[]|select(.number==107)|.verdict')" ATTENDRE "retard malgré CLEAN en file"
o=$(run --toutes 7); chk "$o" "rc=2" "modes incompatibles"
o=$(run --toutes --json)
chk "$(sed '$d' <<<"$o" | jq -r '.rows | [length, .[0].number, .[-1].number, all(.state=="OPEN")] | @csv')" "9,5,70,true" "deux pages ouvertes dont une PR en brouillon"
chk "$(sed '$d' <<<"$o" | jq -c '[.rows[] | select(.verdict=="PRÊTE") | .number]')" "[107]" "seule la tête distincte est prête sur les deux pages"
chk "$(sed '$d' <<<"$o" | jq -c '[.rows[] | select(.ci.circuit=="pending") | .number]')" "[5,101,102,103,104,105,106,70]" "aucun circuit vert transféré même depuis un brouillon"
o=$(SLOW=pages LIMITE=4 run --attendre 1 --toutes)
chk "$o" "rc=2" "budget commun aux deux pages de la file"
o=$(BAD_PAGE=empty run --toutes --json)
chk "$o" '"rows":[]' "file vide complète et sans curseur"
# Une enveloppe GraphQL avec errors est invalide, même si data est complète.
for bad in malformed empty null; do
  o=$(BAD_TARGET=$bad run --json 70)
  chk "$o" 'rc=2' "champ errors invalide en lecture ciblée ($bad)"
done
o=$(COURSE=malformed run --json 70)
chk "$o" 'rc=2' "champ errors invalide à la confirmation ciblée"
for bad in merged duplicate missing count cursor extra partial malformed repeat overflow; do
  o=$(BAD_PAGE=$bad run --toutes --json)
  chk "$o" "rc=2" "pagination incohérente ou incomplète refusée ($bad)"
done
# Permutation à taille constante entre deux pages de résultats.
for variation in stable echange tete base brouillon fin total absent erreur malformed; do
  o=$(VARIATION="$variation" run --toutes --json)
  if [[ $variation == stable ]]; then
    chk "$o" 'rc=3' "file complète et stable, confirmation bornée"
    chk "$(sed '$d' <<<"$o" |jq -c '[.rows|length,([.[]|select(.verdict=="PRÊTE")]|length)]')" '[9,8]' "neuf lignes et huit confirmations"
  else
    chk "$o" 'rc=2' "file modifiée ou confirmation incomplète ($variation)"
  fi
done
# Révision après comparaison, y compris si un second lot a été nécessaire.
for id in {191..199}; do
  pr "$id" 0 '.headRefOid=(("a"*37)+(.number|tostring)) | .commits.nodes[0].commit.oid=.headRefOid' "$green"
done
for course in tete derniere base etat brouillon decision absente erreur; do
  o=$(COURSE="$course" run --json {191..199})
  chk "$o" 'rc=2' "changement pendant la comparaison ($course)"
  chk "$o" '"verdict":"ILLISIBLE"' "aucun accord transféré ($course)"
done
o=$(run --json {191..199})
chk "$o" 'rc=3' "neuf têtes stables après deux lots et neuf comparaisons"
o=$(COURSE=tete run --json 191)
chk "$o" 'rc=2' "nouveau commit pendant une comparaison unique"
# Simuler le retrait ou l’échec uniquement quand la réponse couvre les
# neuf PR ensemble. Une confirmation des seules identités ne les voit pas.
pr 191 0 '.headRefOid=(("a"*37)+"191") | .commits.nodes[0].commit.oid=.headRefOid | '"$exact" "$green"
o=$(run --json {191..199})
chk "$o" 'rc=3' "avis stable sur le premier des neuf résultats"
for course in retrait-tardif rouge-tardif; do
  o=$(COURSE="$course" run --json {191..199})
  chk "$o" 'rc=2' "preuve du premier lot modifiée à la confirmation ($course)"
  chk "$o" '"verdict":"ILLISIBLE"' "aucune admission sur preuve tardive ($course)"
done
# Avis et contrôles après comparaison, décision globale toujours nulle.
pr 200 0 "$exact" "$green"
pr 70 0 "$exact" "$green"
for mode in 200 --toutes; do
  attendu=0; [[ $mode == --toutes ]] && attendu=3
  o=$(VARIATION=stable run --json "$mode")
  chk "$o" "rc=$attendu" "avis conservé sur la même tête ($mode)"
  for course in retrait rouge; do
    o=$(VARIATION=stable COURSE="$course" run --json "$mode")
    chk "$o" "rc=2" "changement de preuve finale ($mode, $course)"
    chk "$o" '"verdict":"ILLISIBLE"' "aucun avis ou succès périmé ($mode, $course)"
  done
done
pr 70 0 . "$green"
# Fin des avis et contrôles.
# Protection après les comparaisons, sans modification du commit.
for mode in 70 --toutes; do
  attendu=0; [[ $mode == --toutes ]] && attendu=3
  o=$(VARIATION=stable PROTECTION_FINALE=ordre run --json "$mode")
  chk "$o" "rc=$attendu" "mêmes exigences en ordre inverse ($mode)"
  for cas in ajout retrait origine panne disabled; do
    o=$(VARIATION=stable PROTECTION_FINALE="$cas" run --json "$mode")
    chk "$o" "rc=2" "protection finale modifiée ou inaccessible ($mode, $cas)"
    chk "$o" '"verdict":"ILLISIBLE"' "aucun accord sur protection périmée ($mode, $cas)"
  done
done
# Fin de la protection.
# Ultime contrôle des identités, après la vérification des preuves.
for taille in empty une deux; do
  o=$(BAD_PAGE="$taille" VARIATION=stable run --json --toutes)
  attendu=0; [[ $taille == deux ]] && attendu=3
  chk "$o" "rc=$attendu" "file stable en fin de relevé ($taille)"
  o=$(BAD_PAGE="$taille" VARIATION=stable ARRIVEE=oui run --json --toutes)
  chk "$o" "rc=2" "ouverture tardive d’un brouillon ($taille)"
done
# Fin du contrôle de file.
# Fin des révisions.
# Fin des permutations.
# Départ de la dernière PR pendant une attente globale.
for etat in CLOSED MERGED OPEN; do
  o=$(DEPART="$etat" run --toutes --json --attendre 10 --intervalle 5)
  case "$etat" in
    CLOSED) chk "$o" "rc=1" "fermeture sans fusion conservée"; chk "$o" '"state":"CLOSED"' "sortie de file explicitée" ;;
    MERGED) chk "$o" "rc=0" "fusion vérifiée par numéro"; chk "$o" '"verdict":"FUSIONNÉE"' "fusion conservée dans le résultat" ;;
    OPEN) chk "$o" "rc=2" "disparition contradictoire refusée" ;;
  esac
done
# Deux événements peuvent porter le même contrôle requis sur la même tête (#2370).
events='.commits.nodes[0].commit.statusCheckRollup.contexts |= (
  .nodes[2].checkSuite.workflowRun={workflow:{name:"Circuit",id:"W_2"},event:"pull_request_target",runNumber:7} |
  .nodes += [(.nodes[2] | .databaseId=4 | .checkSuite.workflowRun.event="pull_request_review")] |
  .totalCount=4)'
target='.commits.nodes[0].commit.statusCheckRollup.contexts.nodes[2]'
failed="$events | $target.conclusion=\"FAILURE\""
pr 19 0 "$exact | $failed" "$green"
pr 20 0 "$failed | .commits.nodes[0].commit.statusCheckRollup.contexts |= (
  .nodes += [(.nodes[2] | .databaseId=5 | .checkSuite.workflowRun.runNumber=8 | .conclusion=\"SUCCESS\")] |
  .nodes |= reverse | .totalCount=5)" "$green"
pr 21 0 "$events | $target.status=\"IN_PROGRESS\" | $target.conclusion=null" "$green"
pr 22 0 "$failed | $target.checkSuite.app.databaseId=2" "$green"
o=$(run 19); chk "$o" "rc=1" "une revue verte ne remplace pas le contrôle de la PR"
chk "$o" "pull_request_target" "événement requis en échec identifié"
o=$(run 19 --json); chk "$o" '"circuit":"failure"' "état JSON cohérent"
chk "$o" '"replaced":0' "échec toujours actif"
o=$(run 20); chk "$o" "rc=0" "relance verte sur le même événement, ordre inversé"
chk "$o" "1 échec(s) antérieur(s) remplacé(s)" "seul l’ancien essai du même événement est remplacé"
o=$(run 21 --json); chk "$o" "rc=3" "autre événement encore en attente"
chk "$o" '"circuit":"pending"' "circuit incomplet même après la revue"
o=$(run 22 --json); chk "$o" '"circuit":"success"' "autre application exclue du contrôle requis"
chk "$o" '"optional":["🚦 Circuit de fusion"]' "échec de l’autre application toujours visible"
chk "$o" "rc=1" "un nom requis ne masque pas une autre application en échec"
# Des noms identiques ne prouvent pas une relance du même workflow.
second='.commits.nodes[0].commit.statusCheckRollup.contexts.nodes[3].checkSuite.workflowRun'
sameEvent="$failed | $second.event=\"pull_request_target\""
pr 29 0 "$sameEvent | $second.workflow.id=\"W_3\"" "$green"
pr 30 0 "$sameEvent | $second.runNumber=8 | $second.workflow.name=\"Autre nom\"" "$green"
pr 31 0 "$sameEvent | $second.workflow.id=null | $target.checkSuite.workflowRun.workflow.id=null" "$green"
pr 32 0 "$sameEvent | $second.workflow.id=\"W_3\" | .commits.nodes[0].commit.statusCheckRollup.contexts.nodes |= reverse" "$green"
# Un numéro d’exécution identique ne départage pas deux tâches homonymes.
pr 33 0 "$sameEvent" "$green"
pr 34 0 "$sameEvent | .commits.nodes[0].commit.statusCheckRollup.contexts.nodes |= reverse" "$green"
pr 35 0 "$sameEvent | $target.checkSuite.workflowRun.runNumber=null | $second.runNumber=8" "$green"
pr 36 0 "$sameEvent | $target.status=\"IN_PROGRESS\" | $target.conclusion=null" "$green"
pr 37 0 "$sameEvent | $target.databaseId=8 | $second.runNumber=8" "$green"
o=$(run 36 --json); chk "$o" '"circuit":"pending"' "homonyme en cours dans une même exécution"
# Un succès par numéro d’exécution ne suffit pas si le train de main
# retient encore la tâche 8 (relance tardive d’une ancienne exécution).
o=$(run 37 --json)
chk "$o" "rc=1" "la sélection du train reste bloquante"
chk "$o" '"circuit":"failure"' "échec conservé malgré un numéro d’exécution supérieur"
pr 46 0 "$sameEvent | $target.databaseId=8 | $second.runNumber=8 |
  $target.status=\"IN_PROGRESS\" | $target.conclusion=null" "$green"
o=$(run 46 --json); chk "$o" "rc=3" "attendre aussi la tâche encore en cours pour le train"
# Le premier relevé conserve une attente du train sans tâche visible en cours.
# Les deux témoins deviennent verts au deuxième relevé uniquement.
pr 46 1 "$sameEvent | $target.databaseId=8 | $second.runNumber=8 | $target.conclusion=\"SUCCESS\"" "$green"
pr 3 1 '.headRefOid=("3"*40) | .commits.nodes[0].commit.oid=.headRefOid' "$green"
o=$(run --attendre 20 --intervalle 5 --json 46 3)
chk "$o" "rc=0" "attente du train et du premier enregistrement d’un contrôle requis"
chk "$(cat "$T/err")" "relecture dans 5 s" "relecture même sans tâche visible en cours"
pr 47 0 '.commits.nodes[0].commit.statusCheckRollup.contexts |= (
  .nodes += [(.nodes[1] | .databaseId=7 | .checkSuite.workflowRun.runNumber=1 | .conclusion="FAILURE")] |
  .totalCount=4)' "$green"
o=$(run 47 --json); chk "$o" '"failed":["A"]' "autre contrôle requis retenu par le train"
chk "$o" "rc=1" "aucun faux vert hors circuit"
for n in 29 31 32 33 34 35; do
  o=$(run "$n" --json)
  chk "$o" '"circuit":"failure"' "homonyme ou source inconnue, échec conservé ($n)"
  chk "$o" 'rc=1' "aucun faux vert sur les workflows ($n)"
done
o=$(run 30); chk "$o" "rc=0" "même workflow renommé, relance verte"
# Les contrôles facultatifs ne sont pas comparés par le moteur du train.
# Même protection si un échec ou une attente arrive après un succès plus récent.
optional='.commits.nodes[0].commit.statusCheckRollup.contexts |= (
  .nodes += [(.nodes[1] | .name="facultatif" | .databaseId=8 | .checkSuite.workflowRun.runNumber=1 | .conclusion="FAILURE"),
             (.nodes[1] | .name="facultatif" | .databaseId=7)] | .totalCount=5)'
checks='.commits.nodes[0].commit.statusCheckRollup.contexts.nodes'
# Deux tâches du même nom dans une exécution rendent la correspondance
# ambiguë, même si un succès plus récent porte un identifiant supérieur.
ambigu="$sameEvent | .commits.nodes[0].commit.statusCheckRollup.contexts |= (
  .nodes += [(.nodes[3] | .databaseId=5 | .checkSuite.workflowRun.runNumber=8)] |
  .totalCount=5)"
for sens in normal inverse; do
  cas="$ambigu"
  if [[ $sens == inverse ]]; then cas="$cas | $checks |= reverse"; fi
  pr 150 0 "$cas" "$green"
  o=$(run 150 --json)
  chk "$o" '"circuit":"failure"' "homonyme encore en échec malgré un succès ultérieur ($sens)"
  chk "$o" '"replaced":0' "aucun remplacement déduit d’un nom ambigu ($sens)"
  chk "$o" "rc=1" "échec de l’autre tâche conservé ($sens)"
  pr 151 0 "$cas | (${checks}[] | select(.databaseId==3)) |= (.status=\"IN_PROGRESS\" | .conclusion=null)" "$green"
  o=$(run 151 --json)
  chk "$o" "rc=3" "homonyme encore en attente malgré un succès ultérieur ($sens)"
  pr 152 0 "$cas | (${checks}[] | select(.databaseId==3)) |= (.conclusion=\"SUCCESS\")" "$green"
  o=$(run 152 --json)
  chk "$o" "rc=0" "tous les homonymes réussis ($sens)"
  pr 153 0 "$cas | (${checks}[] | select(.databaseId>=3)) |= (.name=\"facultatif\") |
    .commits.nodes[0].commit.statusCheckRollup.contexts |= (
      .nodes += [(.nodes[] | select(.databaseId==5) | .name=\"🚦 Circuit de fusion\" | .databaseId=6)] |
      .totalCount=6)" "$green"
  o=$(run 153 --json)
  chk "$o" '"optional":["facultatif"]' "échec facultatif homonyme toujours visible ($sens)"
done
# Même SHA et même source sur deux PR. Ni l’ordre des lignes ni celui
# des exécutions ne permettent de transférer un résultat entre elles.
for sens in normal inverse; do
  tri='.'
  if [[ $sens == inverse ]]; then tri="$checks |= reverse"; fi
  for lien in '{totalCount:1,nodes:[{number:999}]}' '{totalCount:2,nodes:[{number:161}]}' '{totalCount:0,nodes:[]}' 'null'; do
    pr 161 0 "$sameEvent | $second.runNumber=8 |
      ${checks}[3].checkSuite.matchingPullRequests=$lien | $tri" "$green"
    o=$(run 161 --json)
    chk "$o" '"circuit":"failure"' "succès étranger ou ambigu sans remplacement ($sens, $lien)"
    chk "$o" "rc=1" "échec initial conservé ($sens, $lien)"
  done
  pr 162 0 "$sameEvent | $second.runNumber=8 |
    .commits.nodes[0].commit.associatedPullRequests.totalCount=2 | $tri" "$green"
  o=$(run 162 --json)
  chk "$o" "rc=1" "commit partagé, aucune substitution ($sens)"
  pr 163 0 "$target.checkSuite.matchingPullRequests.nodes[0].number=999 | $tri" "$green"
  o=$(run 163 --json)
  chk "$o" "rc=3" "un succès d’une autre PR ne suffit pas ($sens)"
done
# La suite reste liée à la PR, même sans workflow ou pour un autre événement.
for meta in 'null' '{event:"push"}' '{event:null}'; do
  pr 164 0 "$target.checkSuite.workflowRun=$meta |
    $target.checkSuite.matchingPullRequests.nodes[0].number=999" "$green"
  o=$(run 164 --json)
  chk "$o" "rc=3" "succès étranger non transféré ($meta)"
  pr 165 0 "$target.checkSuite.workflowRun=$meta" "$green"
  o=$(run 165 --json)
  chk "$o" "rc=0" "association exacte sans dépendre de l’événement ($meta)"
  pr 166 0 "$target.checkSuite.workflowRun=$meta | $target.checkSuite.matchingPullRequests=null" "$green"
  o=$(run 166 --json)
  chk "$o" "rc=3" "association invérifiable, succès écarté ($meta)"
done
pr 48 0 "$optional" "$green"
pr 49 0 "$optional | $checks |= reverse" "$green"
pr 50 0 "$optional | ${checks}[3].status=\"IN_PROGRESS\" | ${checks}[3].conclusion=null" "$green"
pr 51 0 "$optional | ${checks}[4].databaseId=9" "$green"
for n in 48 49; do
  o=$(run "$n" --json)
  chk "$o" '"optional":["facultatif"]' "relance facultative tardive visible ($n)"
  chk "$o" "rc=1" "échec facultatif postérieur bloquant ($n)"
done
o=$(run 50); chk "$o" "rc=3" "relance facultative tardive en cours"
o=$(run 51); chk "$o" "rc=0" "ancien échec facultatif remplacé sans ambiguïté"
# Rejeu réduit de #2378, run 49408890455 (1001). Vérifié aussi sur
# #2339 (49403779903). Les deux tentatives existent dans Actions mais
# statusCheckRollup ne renvoie plus la tâche de la première après relance.
# runAttempt appartient au workflowRun, pas à chaque tâche homonyme.
# L’échec d’une exécution plus ancienne (998) reste dans les deux relevés.
snapshot="$failed | $target.checkSuite.workflowRun.runNumber=998 |
  $target.databaseId=152069232647 |
  .commits.nodes[0].commit.statusCheckRollup.contexts |= (
    .nodes += [(.nodes[2] | .checkSuite.workflowRun.runNumber=1001)] |
    .totalCount=5)"
job='.commits.nodes[0].commit.statusCheckRollup.contexts.nodes[4]'
pr 38 0 "$snapshot | $job.databaseId=152079696600" "$green"
pr 39 0 "$snapshot | $job.databaseId=152083733292 | $job.conclusion=\"SUCCESS\"" "$green"
o=$(run 38 --json)
chk "$o" '"circuit":"failure"' "première tentative bloquante malgré la revue verte"
chk "$o" '"id":152079696600' "tâche à examiner avant relance, exécution 1001"
o=$(run 39 --json)
chk "$o" '"circuit":"success"' "tentative suivante, même numéro 1001 et nouveau relevé"
chk "$o" "rc=0" "aucune conservation de la tâche remplacée entre deux relevés"
# Un statut classique partage le nom d’un check, mais reste une source distincte.
classic='.commits.nodes[0].commit.statusCheckRollup.contexts |= (
  .nodes += [{__typename:"StatusContext",context:"A",state:"FAILURE",createdAt:"2026-01-01T00:00:00Z"}] |
  .totalCount=4)'
# Les conclusions de CheckRun ne sont pas des états de StatusContext.
for sens in '.' 'reverse'; do
  for fault in '.state="NEUTRAL"' '.state="SKIPPED"' '.state="INCONNU"' 'del(.state)' '.state=null' '.state=1' '.state="SUCCESS"|.context=["A"]'; do
    pr 177 0 "$classic | .commits.nodes[0].commit.statusCheckRollup.contexts |= (
      .nodes += [(.nodes[3] | .createdAt=\"2026-01-01T00:00:01Z\" | $fault)] |
      .nodes |= $sens | .totalCount=5)" "$green"
    o=$(run --json 177)
    chk "$o" "rc=2" "statut classique invalide ($fault, $sens)"
    chk "$o" '"verdict":"ILLISIBLE"' "remplacement non probant ($fault, $sens)"
  done
done
for etat in EXPECTED PENDING ERROR FAILURE SUCCESS; do
  pr 177 0 "$classic | .commits.nodes[0].commit.statusCheckRollup.contexts.nodes[3].state=\"$etat\"" "$green"
  o=$(run --json 177)
  case "$etat" in
    EXPECTED|PENDING) chk "$o" "rc=3" "statut classique en attente ($etat)" ;;
    ERROR|FAILURE) chk "$o" "rc=1" "statut classique en échec ($etat)" ;;
    SUCCESS) chk "$o" "rc=0" "statut classique réussi" ;;
  esac
done
for conclusion in NEUTRAL SKIPPED; do
  pr 177 0 ".commits.nodes[0].commit.statusCheckRollup.contexts.nodes[1].conclusion=\"$conclusion\"" "$green"
  o=$(run --json 177)
  chk "$o" "rc=0" "conclusion valide sur un CheckRun hors circuit ($conclusion)"
done
# Fin des statuts classiques.
# Contrôler chaque tâche avant d’éliminer les exécutions remplacées.
for sens in '.' 'reverse'; do
  for fault in '.status="INCONNU"' '.status="completed"' '.status="SUCCESS"' 'del(.status)' \
    '.conclusion="EXPECTED"' '.conclusion="UNKNOWN"' '.conclusion="success"' \
    '.conclusion=null' 'del(.conclusion)' '.status="QUEUED"|.conclusion="INVALID"' \
    '.status="IN_PROGRESS"|del(.conclusion)'; do
    pr 178 0 ".commits.nodes[0].commit.statusCheckRollup.contexts |= (
      .nodes[0] |= ($fault) | .nodes |= $sens)" "[$DOD_KO,$DOD_OK,$(ck A COMPLETED SUCCESS 2026-01-01T01:00:00Z)]"
    o=$(run --json 178)
    chk "$o" "rc=2" "tâche invalide avant remplacement ($fault, $sens)"
    chk "$o" '"verdict":"ILLISIBLE"' "tâche illisible conservée ($fault, $sens)"
  done
done
for etat in REQUESTED QUEUED IN_PROGRESS WAITING PENDING; do
  pr 178 0 ".commits.nodes[0].commit.statusCheckRollup.contexts.nodes[0] |= (.status=\"$etat\" | .conclusion=null)" "$green"
  o=$(run --json 178)
  chk "$o" "rc=3" "tâche inachevée ($etat)"
done
# Import Firewall 152377127302, conclusion reçue avant le statut final.
pr 178 0 '.commits.nodes[0].commit.statusCheckRollup.contexts.nodes[0].status="IN_PROGRESS"' "$green"
o=$(run --json 178)
chk "$o" "rc=3" "succès prématuré en attente"
for conclusion in ACTION_REQUIRED TIMED_OUT CANCELLED FAILURE STARTUP_FAILURE STALE; do
  pr 178 0 ".commits.nodes[0].commit.statusCheckRollup.contexts.nodes[0].conclusion=\"$conclusion\"" "$green"
  o=$(run --json 178)
  chk "$o" "rc=1" "conclusion défavorable ($conclusion)"
done
# Fin des tâches.
# Identité de remplacement. Deux champs malformés identiques ne
# prouvent pas que le second résultat remplace le premier.
for sens in '.' 'reverse'; do
  for fault in '.workflowRun.workflow.id=["W"]' '.workflowRun.workflow.id=4' \
    '.workflowRun.workflow.id=" "' '.workflowRun.workflow.id="W\n2"' \
    '.workflowRun.event=["push"]' '.workflowRun.event=" "' '.workflowRun.event=true' \
    '.app.databaseId="1"' '.app.databaseId=-5' '.app.databaseId=1.5' \
    '.workflowRun.runNumber="2"' '.workflowRun.runNumber=0'; do
    pr 179 0 ".commits.nodes[0].commit.statusCheckRollup.contexts.nodes |= (
      (.[0,1].checkSuite) |= ($fault) | $sens)" "[$DOD_KO,$DOD_OK,$(ck A COMPLETED SUCCESS 2026-01-01T01:00:00Z)]"
    o=$(run --json 179)
    chk "$o" "rc=2" "identité invalide ($fault, $sens)"
    chk "$o" '"verdict":"ILLISIBLE"' "remplacement non établi ($fault, $sens)"
  done
done
# Fin des identités.
# Expiration pendant la première comparaison ciblée. Ne pas confondre
# l’absence de temps pour les suivantes avec une lecture réussie.
pr 180 0 '.headRefOid=("b"*40) | .commits.nodes[0].commit.oid=.headRefOid' "$green"
pr 181 0 '.headRefOid=("c"*40) | .commits.nodes[0].commit.oid=.headRefOid' "$green"
run --json 5 180 181 6 > "$T/expiration"  # témoin sans délai
chk "$(cat "$T/expiration")" "rc=1" "le brouillon est bien écarté sans délai"
SLOW=compare LIMITE=5 run --json --attendre 2 5 180 181 6 > "$T/expiration"
o=$(cat "$T/expiration")
chk "$o" "rc=2" "première comparaison interrompue"
chk "$(sed '$d' <<<"$o" | jq -c '[.rows[].verdict]')" '["ILLISIBLE","ILLISIBLE","ILLISIBLE","FUSIONNÉE"]' "aucune PR prête sans comparaison après expiration"
chk "$(cat "$STUB_STATE/compares")" "appel" "une comparaison a démarré"
[[ $(wc -l < "$STUB_STATE/compares") -eq 1 ]] || exit 1
echo "ok    pas de nouvel appel hors délai"
# Fin de l’expiration.
# Distance de comparaison. Une branche ne peut pas avoir un nombre
# négatif de commits d’avance ou de retard. Zéro est une réponse normale.
for cle in ahead_by behind_by; do
  for invalid in '-1' '0.5' '"2"' 'null' '9007199254740992'; do
    o=$(CMP_DATA="$(jq -cn --arg cle "$cle" --argjson n "$invalid" '{behind_by:2,ahead_by:1}|.[$cle]=$n')" run --json 70)
    chk "$o" "rc=2" "distance invalide ($cle=$invalid)"
    chk "$o" '"verdict":"ILLISIBLE"' "pas de résultat prêt avec distance invalide ($cle=$invalid)"
  done
done
same='.headRefOid=env.BASE_SHA | .commits.nodes[0].commit.oid=.headRefOid'
empty='.changedFiles=0 | .files={totalCount:0,nodes:[]} | .labels.nodes[0].name="circuit:eleve"'
pr 184 0 "$same" "$green"
for n in 184 70; do
  retard=0
  if [[ $n == 70 ]]; then retard=1; fi
  data="{\"behind_by\":$retard,\"ahead_by\":0}"
  o=$(CMP_DATA="$data" run --json "$n")
  chk "$o" "rc=2" "diff impossible sans commit propre ($n)"
  chk "$o" '"verdict":"ILLISIBLE"' "aucun résultat prêt pour un diff impossible ($n)"
done
pr 5 0 "$same" "$green"
o=$(run --json --toutes)
chk "$o" "rc=2" "diff impossible en lecture globale"
chk "$(sed '$d' <<<"$o" | jq -r '.rows[0].verdict')" "ILLISIBLE" "tête identique avec modifications dans la file"
pr 5 0 '.isDraft=true' "$green"
pr 184 0 "$same | $empty" "$green"
pr 186 0 "$empty" "$green"
for valeur in '0 0' '0 1' '1 0' '2 1'; do
  read -r retard avance <<< "$valeur"
  n=70
  autre=184
  code=0
  if (( retard )); then code=3; fi
  if [[ $avance == 0 ]]; then n=186; code=1; fi
  if [[ $valeur == '0 0' ]]; then n=184; autre=70; fi
  data="{\"behind_by\":$retard,\"ahead_by\":$avance}"
  o=$(CMP_DATA="$data" run --json "$n")
  chk "$o" "rc=$code" "distances valides ($valeur)"
  chk "$o" "retard $retard, avance $avance" "distances affichées ($valeur)"
  if [[ $avance == 0 ]]; then
    chk "$o" '"verdict":"ÉCARTÉE"' "diff vide sans approbation ($valeur)"
  fi
  o=$(CMP_DATA="$data" run --json "$autre")
  chk "$o" "rc=2" "distances incompatibles avec les SHA ($valeur)"
  chk "$o" '"verdict":"ILLISIBLE"' "aucun résultat prêt pour une paire incohérente ($valeur)"
done
# Hôte de comparaison fourni par gh, sans accepter l’hôte suggéré par la réponse.
for paire in 'github.com api.github.com' 'git.example.test git.example.test/api/v3' 'git.example.test:8443 git.example.test:8443/api/v3' 'demo.ghe.com api.demo.ghe.com'; do
  read -r site service <<<"$paire"
  o=$(GH_HOST=${site^^} TEST_API="$service" TEST_WEB="$site" run --json 70)
  chk "$o" 'rc=0' "hôte configuré ($site)"
  chk "$o" "retard 0, avance 1" "comparaison ciblée ($site)"
  for faux in api site paire tete; do
    api=$service
    web=$site
    faute=
    case $faux in
      api) api="autre.test/api/v3" ;;
      site) web="autre.test" ;;
      paire) api="autre.test/api/v3"; web="autre.test" ;;
      tete) faute="head" ;;
    esac
    o=$(GH_HOST="$site" TEST_API="$api" TEST_WEB="$web" BAD_PAIR="$faute" run --json 70)
    chk "$o" 'rc=2' "réponse étrangère ($site, $faux)"
    chk "$o" '"verdict":"ILLISIBLE"' "refus de la comparaison ($site, $faux)"
  done
done
for hote in 'git.example.test/' 'x@exemple.test' 'https://git.example.test' 'git..test' 'git.test:65536' 'a.test?x' 'a.test#x'; do
  o=$(GH_HOST="$hote" run --json 70)
  chk "$o" 'rc=2' "hôte invalide ($hote)"
done
# Fin des hôtes.
for cas in base status total ancestor absent head repo site sans-url commit vide; do
  o=$(BAD_PAIR=$cas run --json 70)
  chk "$o" "rc=2" "réponse de comparaison incohérente ($cas)"
  chk "$o" '"verdict":"ILLISIBLE"' "aucune validation sur une comparaison invalide ($cas)"
done
o=$(CMP_DATA='{"behind_by":2,"ahead_by":61}' run --json 70)
chk "$o" "rc=3" "première page distincte de la tête pour plusieurs commits"
o=$(BAD_PAIR=head CMP_DATA='{"behind_by":2,"ahead_by":61}' run --json 70)
chk "$o" "rc=2" "même première page, autre tête"
for cas in first-base first-ancestor first-head first-invalid; do
  for retard in 0 2; do
    o=$(BAD_PAIR=$cas CMP_DATA="{\"behind_by\":$retard,\"ahead_by\":61}" run --json 70)
    chk "$o" "rc=2" "premier commit incohérent ($cas, retard $retard)"
    chk "$o" '"verdict":"ILLISIBLE"' "distance non validée ($cas, retard $retard)"
  done
done
# Fin des distances.

# Un seul commit doit répondre à commits(last: 1).
for fault in '.commits.nodes += [.commits.nodes[0]]' '.commits.nodes += [{commit:{oid:("b"*40)}}]' '.commits.nodes=[]' '.commits.nodes={"0":.commits.nodes[0]}' '.commits.nodes=[null]' 'del(.commits)'; do
  pr 185 0 "$fault" "$green"
  o=$(run --json 185)
  chk "$o" "rc=2" "dernier commit ambigu ou absent ($fault)"
  chk "$o" '"verdict":"ILLISIBLE"' "pas de résultat prêt sans tête unique ($fault)"
done
pr 185 0 '.' "$green"
o=$(run --json 185)
chk "$o" 'rc=0' 'dernier commit unique'
chk "$o" '"verdict":"PRÊTE"' 'tête unique vérifiée'
# Fin du commit.

# État BEHIND. Un retard nul contredit l’état annoncé par GitHub.
pr 187 0 '.mergeStateStatus="BEHIND"' "$green"
o=$(CMP_DATA='{"behind_by":0,"ahead_by":1}' run --json 187)
chk "$o" "rc=2" "BEHIND avec avance seule"
chk "$o" '"verdict":"ILLISIBLE"' "BEHIND sans retard ne valide pas une PR"
o=$(CMP_DATA='{"behind_by":2,"ahead_by":1}' run --json 187)
chk "$o" 'rc=3' 'BEHIND avec retard confirmé'
chk "$o" 'synchroniser' 'branche actualisable par le train'
pr 5 0 '.mergeStateStatus="BEHIND" | .headRefOid=("5"*40) | .commits.nodes[0].commit.oid=.headRefOid' "$green"
o=$(CMP_DATA='{"behind_by":2,"ahead_by":1}' run --json --toutes)
chk "$(sed '$d' <<<"$o" | jq -r '.rows[0].verdict')" ATTENDRE 'retard en file'
chk "$o" 'synchroniser' 'raison du retard en file'
o=$(PROTECTION_FINALE=ajout CMP_DATA='{"behind_by":2,"ahead_by":1}' run --json 187)
chk "$o" 'rc=2' 'protection modifiée malgré le retard'
pr 5 0 '.mergeStateStatus="BEHIND" | .headRefOid=env.BASE_SHA | .commits.nodes[0].commit.oid=.headRefOid | .changedFiles=0 | .files={totalCount:0,nodes:[]}' "$green"
for mode in 5 --toutes; do
  o=$(CMP_DATA='{"behind_by":0,"ahead_by":0}' run --json "$mode")
  chk "$o" 'rc=2' "BEHIND et références identiques ($mode)"
  chk "$(sed '$d' <<<"$o" | jq -r '.rows[0].verdict')" 'ILLISIBLE' "retard impossible ($mode)"
done
pr 5 0 '.isDraft=true' "$green"
# Fin du retard.

# Tâche active au moment d’un succès plus récent de la même source.
for sens in normal inverse; do
  tri='.'
  if [[ $sens == inverse ]]; then tri='reverse'; fi
  for cible in A facultatif '🚦 Circuit de fusion'; do
    for etat in IN_PROGRESS QUEUED COMPLETED; do
      cas=".commits.nodes[0].commit.statusCheckRollup.contexts |= (
        .nodes += [(.nodes[1] | .name=\"$cible\" | .databaseId=6 |
          .checkSuite.workflowRun.runNumber=6 | .status=\"$etat\" |
          .conclusion=(if .status==\"COMPLETED\" then \"FAILURE\" else null end)),
          (.nodes[1] | .name=\"$cible\" | .databaseId=7 | .checkSuite.workflowRun.runNumber=7)] |
        .totalCount=5 | .nodes |= $tri)"
      pr 188 0 "$cas" "$green"
      o=$(run --json 188)
      if [[ $etat == COMPLETED ]]; then
        chk "$o" 'rc=0' "résultat terminé remplacé ($cible, $sens)"
      else
        chk "$o" 'rc=3' "tâche active conservée ($cible, $etat, $sens)"
        chk "$o" '"verdict":"ATTENDRE"' "pas de succès prématuré ($cible, $etat, $sens)"
      fi
    done
  done
done
# Fin des tâches actives.
# Échec en attente d’un résultat probant, y compris pour les statuts classiques.
for tri in '.' 'reverse'; do
  for cible in A facultatif; do
    for etat in IN_PROGRESS QUEUED NEUTRAL SKIPPED SUCCESS PENDING EXPECTED CLASSIC_SUCCESS; do
      case "$etat" in
        PENDING|EXPECTED|CLASSIC_SUCCESS)
          paire="{__typename:\"StatusContext\",context:\"$cible\",state:\"FAILURE\",createdAt:\"2026-01-01T00:00:00Z\"},
            {__typename:\"StatusContext\",context:\"$cible\",state:\"${etat#CLASSIC_}\",createdAt:\"2026-01-01T00:00:01Z\"}"
          ;;
        *)
          paire="(.nodes[1] | .name=\"$cible\" | .databaseId=6 |
            .checkSuite.workflowRun.runNumber=6 | .conclusion=\"FAILURE\"),
            (.nodes[1] | .name=\"$cible\" | .databaseId=7 | .checkSuite.workflowRun.runNumber=7 |
            if (\"$etat\"==\"IN_PROGRESS\" or \"$etat\"==\"QUEUED\") then
              .status=\"$etat\" | .conclusion=null else .conclusion=\"$etat\" end)"
          ;;
      esac
      pr 189 0 ".commits.nodes[0].commit.statusCheckRollup.contexts |= (
        .nodes += [$paire] | .totalCount=5 | .nodes |= $tri)" "$green"
      o=$(run --json 189)
      if [[ $etat == *SUCCESS ]]; then
        chk "$o" 'rc=0' "succès confirmé ($cible, $etat, $tri)"
        chk "$o" '"replaced":1' "échec remplacé ($cible, $etat, $tri)"
      else
        chk "$o" 'rc=1' "échec toujours bloquant ($cible, $etat, $tri)"
        chk "$o" '"replaced":0' "aucun succès confirmé ($cible, $etat, $tri)"
      fi
    done
  done
done
# Fin des échecs.
# Deux listes de protection indépendantes, sans hypothèse sur leur ordre.
for cas in no-checks no-contexts fewer-checks fewer-contexts other duplicate-check duplicate-context both-duplicate bad-name blank wrong-base disabled; do
  o=$(PROTECTION_CASE=$cas run --json 70)
  chk "$o" "rc=2" "protection incomplète ($cas)"
  chk "$o" '"verdict":"ILLISIBLE"' "pas de feu vert avec protection incohérente ($cas)"
done
o=$(PROTECTION_CASE=reverse run --json 70)
chk "$o" "rc=0" "mêmes contrôles requis dans un autre ordre"
# Fin des protections.
for invalid in '"2026-02-30T00:00:00Z"' '"2026-02-01"' '"2026-02-01T24:00:00Z"' '2028' 'null'; do
  pr 95 0 "$classic | .commits.nodes[0].commit.statusCheckRollup.contexts |= (
    .nodes += [(.nodes[3] | .state=\"SUCCESS\" | .createdAt=$invalid)] | .totalCount=5)" "$green"
  o=$(run --json 95)
  chk "$o" "rc=2" "statut de remplacement mal daté ($invalid)"
  chk "$o" "ILLISIBLE" "aucun vert par normalisation de la date ($invalid)"
done
for moment in 2026-01-01T00:00:00Z 2025-12-31T23:59:59.999Z 2026-01-01T00:00:00.001Z; do
  pr 96 0 "$classic | .commits.nodes[0].commit.statusCheckRollup.contexts |= (
    .nodes += [(.nodes[3] | .state=\"SUCCESS\" | .createdAt=\"$moment\")] | .totalCount=5)" "$green"
  o=$(run --json 96)
  if [[ "$moment" == 2026-01-01T00:00:00.001Z ]]; then
    chk "$o" "rc=0" "seul un succès strictement postérieur remplace le statut"
  else
    chk "$o" "rc=1" "échec conservé face à un succès antérieur ou simultané ($moment)"
  fi
done
pr 23 0 "$classic" "$green"
o=$(run 23 --json); chk "$o" '"optional":["A"]' "statut externe homonyme en échec"
chk "$o" "rc=1" "le statut externe ne disparaît pas derrière un contrôle vert"
pr 24 0 "$classic | .commits.nodes[0].commit.statusCheckRollup.contexts |= (
  .nodes += [(.nodes[3] | .state=\"SUCCESS\" | .createdAt=\"2026-01-01T01:00:00Z\")] |
  .nodes |= reverse | .totalCount=5)" "$green"
o=$(run 24); chk "$o" "rc=0" "un statut externe remplacé ne bloque plus"
pr 25 0 "$classic | .commits.nodes[0].commit.statusCheckRollup.contexts.nodes[1].checkSuite.app=null" "$green"
o=$(run 25 --json); chk "$o" '"optional":["A"]' "un check sans application ne remplace pas un statut classique"
pr 26 0 "$classic | .commits.nodes[0].commit.statusCheckRollup.contexts.nodes |= (
  .[1].checkSuite.app=null | .[1].conclusion=\"FAILURE\" | .[3].state=\"SUCCESS\")" "$green"
o=$(run 26 --json); chk "$o" '"optional":["A"]' "un statut vert ne remplace pas un check sans application"
chk "$o" "rc=1" "l’échec du check sans application reste visible"
# Le train de main ne reçoit que des CheckRun. Un statut seul ne suffit jamais.
statusOnly="$classic | .commits.nodes[0].commit.statusCheckRollup.contexts |= (
  .nodes[3].state=\"SUCCESS\" | del(.nodes[1]) | .totalCount=3)"
pr 27 0 "$statusOnly" "$green"
o=$(ANY_APP=1 run 27 --json); chk "$o" "rc=3" "statut seul insuffisant même sans application imposée"
chk "$o" '"missing":["A"]' "CheckRun manquant comme dans le train"
o=$(ANY_APP=1 run 24); chk "$o" "rc=0" "statut et CheckRun verts, source libre"
pr 45 0 "$statusOnly | .commits.nodes[0].commit.statusCheckRollup.contexts.nodes[2].state=\"FAILURE\"" "$green"
o=$(ANY_APP=1 run 45 --json); chk "$o" '"failed":["A"]' "un statut seul en échec reste bloquant"
o=$(run 27); chk "$o" "rc=3" "statut seul insuffisant si une application est imposée"
o=$(ANY_APP=1 run 23 --json); chk "$o" '"failed":["A"]' "statut rouge et check vert, même exigence de source libre"
o=$(ANY_APP=1 run 26 --json); chk "$o" '"failed":["A"]' "check rouge et statut vert, même exigence de source libre"
pr 28 0 "$statusOnly | .commits.nodes[0].commit.statusCheckRollup.contexts.nodes[2].state=\"PENDING\"" "$green"
o=$(ANY_APP=1 run 28); chk "$o" "rc=3" "statut requis en attente"
for kind in faible moyen inconnu; do
  case "$kind" in
    faible) route='.files.nodes[0].path="public" | .labels.nodes[0].name="circuit:faible"'; expected=faible;;
    moyen) route='.files.nodes[0].path="intermediaire" | .labels.nodes[0].name="circuit:moyen"'; expected=moyen;;
    inconnu) route='.files.nodes[0].changeType="RENAMED"'; expected="";;
  esac
  pr 87 0 "$exact | .reviews.nodes[0].commit.oid=(\"c\"*40) | $route" "$green"
  o=$(run --json 87)
  chk "$o" "\"circuit\":\"$expected\"" "classement témoin ($kind)"
  chk "$o" '"cancelled":false' "aucune annulation déduite sans comparaison ($kind)"
  chk "$o" '"valid":false' "aucun accord transféré sans comparaison ($kind)"
  chk "$o" 'report hors périmètre' "motif distinct de la péremption ($kind)"
done
# Le propriétaire du dépôt ne remplace pas l’approbateur du train.
(
  set -e
  git init -q -b main "$T/owner"
  cd "$T/owner"
  export BASE_SHA
  for mode in plan action circuit relais sans-compte surcharge; do
    policies
    wf=.github/workflows
    case "$mode" in
      plan) sed -i 's/    env: {OWNER_LOGIN: ak125}/    env: {OWNER_LOGIN: autre}/' "$wf/merge-train.yml" ;;
      action) sed -i '/id: execute/s/ak125/autre/' "$wf/merge-train.yml" ;;
      circuit) sed -i 's/ak125/autre/' "$wf/merge-circuits.yml" ;;
      relais) sed -i 's/ak125/autre/' "$wf/merge-circuits-relais.yml" ;;
      sans-compte) sed -i '/^    env:/d' "$wf/merge-train.yml" ;;
      surcharge) sed -i 's/id: plan/id: plan, env: {OWNER_LOGIN: autre}/' "$wf/merge-train.yml" ;;
    esac
    git add .github/workflows
    git commit -qm "$mode"
    BASE_SHA=$(git rev-parse HEAD)
    pr 169 0 "$exact" "$green"
    o=$(OWNER_LOGIN=ak125 run --json 169)
    chk "$o" "rc=3" "compte non confirmé sur main ($mode)"
    chk "$o" '"valid":false' "aucune approbation du mauvais compte ($mode)"
  done
  exit "$fail"
)
if [ "$?" -ne 0 ]; then fail=1; fi
# Fin du contrat du train.
for missing in 'null' '{}' '{"oid":"abc"}' '{"oid":123}' ; do
  pr 88 0 "$exact | .reviews.nodes[0].commit=$missing" "$green"
  o=$(run --json 88)
  chk "$o" '"cancelled":false' "aucune annulation sans commit de revue ($missing)"
  chk "$o" '"valid":false' "aucun accord sans commit de revue ($missing)"
  chk "$o" "commit de revue indisponible" "preuve de revue manquante ($missing)"
  chk "$o" "rc=3" "attente de la preuve de revue ($missing)"
done
# Le train choisit le dernier avis. Aucun tri local ne doit inventer un accord.
for etat in CHANGES_REQUESTED DISMISSED; do
  pair="$exact | .reviews.totalCount=2 | .reviews.nodes += [(.reviews.nodes[0] |
    .state=\"$etat\" | .submittedAt=\"2026-01-01T00:00:01Z\")]"
  pr 172 0 "$pair" "$green"
  o=$(run --json 172)
  chk "$o" "rc=1" "avis défavorable après accord ($etat)"
  pr 173 0 "$pair | .reviews.nodes[1].submittedAt=\"2025-12-31T23:59:59Z\" | .reviews.nodes |= reverse" "$green"
  o=$(run --json 173)
  chk "$o" "rc=0" "nouvel accord explicite bien ordonné ($etat)"
  for anomalie in '.reviews.nodes |= reverse' '.reviews.nodes[1].submittedAt=null' '.reviews.nodes[1].submittedAt="2026-01-01T00:00:00.000Z"'; do
    pr 174 0 "$pair | $anomalie" "$green"
    o=$(run --json 174)
    chk "$o" "rc=3" "chronologie à vérifier ($etat, $anomalie)"
    chk "$o" '"valid":false' "pas de validation si ordre incertain ($etat, $anomalie)"
    chk "$o" '"cancelled":false' "pas de péremption déduite ($etat, $anomalie)"
  done
done
# Fin de la chronologie.
# Décision globale nullable sur GitHub. Un avis exact ne répare pas
# une réponse partielle, même avec des contrôles intégralement verts.
for niveau in '.' "$exact"; do
  for fault in 'del(.reviewDecision)' '.reviewDecision=""' '.reviewDecision="INCONNU"' '.reviewDecision=1'; do
    pr 175 0 "$niveau | $fault" "$green"
    o=$(run --json 175)
    chk "$o" "rc=2" "décision globale invérifiable ($fault)"
    chk "$o" '"verdict":"ILLISIBLE"' "pas de validation sans décision lisible ($fault)"
  done
  for valeur in 'null' '"APPROVED"' '"REVIEW_REQUIRED"' '"CHANGES_REQUESTED"'; do
    pr 175 0 "$niveau | .reviewDecision=$valeur" "$green"
    o=$(run --json 175)
    case "$valeur" in
      null|'"APPROVED"') chk "$o" "rc=0" "décision compatible ($valeur)" ;;
      *) chk "$o" "rc=1" "décision bloquante ($valeur)" ;;
    esac
  done
done
# Fin de la décision globale.
# État explicite et provenance avant de conclure à une sortie du train.
for fault in 'del(.state)' '.state=null' '.state="INCONNU"' '.state=1' \
  'del(.baseRefName)' '.baseRefName=""' '.baseRefName=1' \
  'del(.isCrossRepository)' '.isCrossRepository="false"' \
  '.baseRefName="autre" | del(.isDraft)' 'del(.headRefOid) | .state="MERGED"' \
  '.state="CLOSED" | .headRefOid=["a"*40]' '.isCrossRepository=true | .headRefOid="?"'; do
  pr 176 0 "$fault" "$green"
  o=$(run --json 176)
  chk "$o" "rc=2" "réponse partielle en lecture ciblée ($fault)"
  chk "$o" '"verdict":"ILLISIBLE"' "aucune sortie déduite ($fault)"
done
for etat in MERGED CLOSED OPEN; do
  pr 176 0 ".state=\"$etat\"" "$green"
  o=$(run --json 176)
  case "$etat" in
    MERGED) chk "$o" "rc=0" "fusion ciblée" ; chk "$o" '"verdict":"FUSIONNÉE"' "fusion explicite" ;;
    CLOSED) chk "$o" "rc=1" "fermeture ciblée" ; chk "$o" '"verdict":"ÉCARTÉE"' "fermeture explicite" ;;
    OPEN) chk "$o" "rc=0" "ouverte ciblée" ; chk "$o" '"verdict":"PRÊTE"' "ouverte contrôlée" ;;
  esac
done
pr 176 0 '.isCrossRepository=true' "$green"
o=$(run --json 176)
chk "$o" "rc=1" "PR externe explicitement hors train"
# Fin des états ciblés.
# Avis illisible avant ou après l’approbation, ne présumer ni validation ni retrait.
for fault in 'del(.state)' '.state=null' '.state=""' '.state="INCONNU"' '.state=1'; do
  for tri in '.' '.reviews.nodes |= reverse'; do
    pr 167 0 "$exact | .reviews.totalCount=2 | .reviews.nodes += [(.reviews.nodes[0] | $fault)] | $tri" "$green"
    o=$(run --json 167)
    chk "$o" "rc=3" "état de revue à confirmer ($fault, $tri)"
    chk "$o" '"valid":false' "aucune validation sur avis illisible ($fault, $tri)"
    chk "$o" '"cancelled":false' "aucune annulation supposée ($fault, $tri)"
  done
done
for state in COMMENTED PENDING; do
  pr 168 0 "$exact | .reviews.totalCount=2 | .reviews.nodes += [{state:\"$state\"}]" "$green"
  o=$(run --json 168)
  chk "$o" "rc=0" "avis sans décision sur un accord exact ($state)"
done
# Fin des états de revue.
for state in DISMISSED CHANGES_REQUESTED APPROVED; do
  pr 98 0 "$exact | .reviews.totalCount=2 | .reviews.nodes += [(.reviews.nodes[0] | .author.login=\"autre\" | .state=\"$state\")]" "$green"
  o=$(run --json 98)
  chk "$o" rc=1 "auteur inattendu ($state)"
  chk "$o" '"valid":false' "accord refusé ($state)"
  pr 89 0 "$exact | .reviews.totalCount=2 | .reviews.nodes += [(.reviews.nodes[0] | .commit=null | .state=\"$state\")]" "$green"
  o=$(run --json 89)
  chk "$o" "rc=3" "ancien accord exact insuffisant si un avis est ambigu ($state)"
  chk "$o" '"valid":false' "avis décisif sans SHA à clarifier ($state)"
done
pr 90 0 "$exact | .reviews.totalCount=2 | .reviews.nodes += [(.reviews.nodes[0] | .commit=null | .state=\"COMMENTED\")]" "$green"
o=$(run --json 90)
chk "$o" "rc=0" "commentaire sans commit sans effet sur un accord exact"
for invalid in 'null' '""' '"absent"' '123' '"2026-02-30T00:00:00Z"'; do
  pr 91 0 "$exact | .reviews.nodes[0].submittedAt=$invalid" "$green"
  o=$(run --json 91)
  chk "$o" "rc=3" "approbation sans date vérifiable ($invalid)"
  chk "$o" '"valid":false' "aucune autorisation sans date de revue ($invalid)"
  chk "$o" '"cancelled":false' "date manquante sans annulation ($invalid)"
  pr 92 0 ".autoMergeRequest.enabledAt=$invalid" "$green"
  o=$(run --json 92)
  chk "$o" "rc=3" "autorisation sans date d’armement vérifiable ($invalid)"
  chk "$o" '"armed":false' "armement non confirmé sans date ($invalid)"
  pr 92 0 "$exact | .autoMergeRequest.enabledAt=$invalid" "$green"
  o=$(run --json 92)
  chk "$o" "rc=3" "date d’armement invalide malgré l’accord exact ($invalid)"
  chk "$o" "date d’armement indisponible" "anomalie signalée en circuit élevé ($invalid)"
done
for invalid in 'del(.autoMergeRequest)' '.autoMergeRequest=false'; do
  pr 92 0 "$exact | $invalid" "$green"
  o=$(run --json 92)
  chk "$o" "rc=3" "réponse d’armement incomplète ($invalid)"
done
pr 92 0 "$exact | .autoMergeRequest=null" "$green"
o=$(run --json 92)
chk "$o" "rc=0" "circuit élevé sans demande d’armement avec accord exact"
chk "$o" '"armed":false' "absence explicite de demande"
pr 93 0 "$exact | .reviews.nodes[0].submittedAt=\"2024-02-29T18:22:21.500Z\"" "$green"
o=$(run --json 93)
chk "$o" "rc=0" "approbation datée valide avec fraction de seconde"
pr 94 0 '.autoMergeRequest.enabledAt="2024-02-29T18:22:21Z"' "$green"
o=$(run --json 94)
chk "$o" "rc=0" "armement daté valide"
# Git peut retourner "missing" avec le code 0 malgré une erreur de lecture.
(
  set -e
  git init -q -b main "$T/alternat"
  cd "$T/alternat"
  o=$(run --json 70)
  chk "$o" "rc=3" "objet absent sans erreur de lecture"
  printf '%s\n' "$T/objets-inaccessibles" > .git/objects/info/alternates
  git --no-replace-objects cat-file '--batch-check=%(objecttype)' <<< "$BASE_SHA" > "$T/sortie" 2> "$T/diagnostic"
  test -s "$T/diagnostic"
  test "$(cat "$T/sortie")" = "$BASE_SHA missing"
  o=$(run --json 70)
  chk "$o" "rc=2" "répertoire alternatif inaccessible"
  chk "$o" '"verdict":"ILLISIBLE"' "erreur Git distincte d’un objet absent"
  if [[ $o == *objets-inaccessibles* ]] || grep -q objets-inaccessibles "$T/err"; then exit 1; fi
  echo "ok    chemin privé de l’erreur Git non divulgué"
  exit "$fail"
)
if [ "$?" -ne 0 ]; then fail=1; fi
# Fin des objets.
# Une réponse malformée ou une erreur CLI peut contenir des données privées.
for incident in base graphql compare commande; do
  for format in texte json; do
    args=(70)
    if [[ $format == json ]]; then args+=(--json); fi
    o=$(INCIDENT="$incident" run "${args[@]}")
    chk "$o" "rc=2" "lecture refusée ($incident, $format)"
    if [[ $incident != graphql ]]; then
      chk "$o" "ILLISIBLE" "erreur visible ($incident, $format)"
    fi
    if [[ $o == *MARQUEUR* ]] || grep -qF MARQUEUR "$T/err"; then
      echo "ÉCHEC extrait de réponse divulgué ($incident, $format)"
      fail=1
    else
      echo "ok    contenu privé absent des deux flux ($incident, $format)"
    fi
  done
done
# Fin du masquage.
# Aucune valeur brute invalide dans les champs de sortie du diagnostic.
for fault in '.headRefOid="MARQUEUR"' '.headRefOid={test:"MARQUEUR"}' \
  '.state="CLOSED" | .headRefOid=["MARQUEUR"]' '.isCrossRepository=true | .headRefOid="MARQUEUR"' \
  '.title={test:"MARQUEUR"}' '.mergeStateStatus=["MARQUEUR"]' \
  '.state="CLOSED" | .reviewDecision="MARQUEUR"' '.baseRefName="autre" | .reviewDecision=["MARQUEUR"]'; do
  pr 182 0 "$fault" "$green"
  for format in texte json; do
    args=(182)
    if [[ $format == json ]]; then args+=(--json); fi
    o=$(run "${args[@]}")
    chk "$o" "rc=2" "métadonnée de PR invalide ($format, $fault)"
    chk "$o" "ILLISIBLE" "ligne de diagnostic conservée ($format, $fault)"
    if [[ $o == *MARQUEUR* ]] || grep -qF MARQUEUR "$T/err"; then
      echo "ÉCHEC métadonnée invalide publiée ($format, $fault)"
      fail=1
    else
      echo "ok    métadonnée invalide écartée ($format, $fault)"
    fi
  done
done
# Fin des sorties.
# DRAFT figure encore dans le schéma historique. isDraft fait foi.
for etat in CLEAN BEHIND DRAFT; do
  pr 5 0 ".isDraft=true | .mergeStateStatus=\"$etat\"" "$green"
  o=$(CMP_DATA='{"behind_by":2,"ahead_by":1}' run --json 5)
  chk "$o" "rc=1" "brouillon ciblé ($etat)"
  chk "$o" '"verdict":"ÉCARTÉE"' "brouillon lisible ($etat)"
done
o=$(run --json --toutes)
chk "$o" "rc=1" "la file reste lisible avec un brouillon DRAFT"
chk "$(sed '$d' <<<"$o" | jq -r '.rows[0].verdict')" "ÉCARTÉE" "brouillon DRAFT hors train"
pr 183 0 '.mergeStateStatus="DRAFT"' "$green"
o=$(run --json 183)
chk "$o" "rc=3" "état DRAFT contradictoire à confirmer"
# Fin des brouillons.
# Règles indisponibles ou invalides sur la base exacte.
(
  set -e
  git init -q -b main "$T/regles"
  cd "$T/regles"
  export BASE_SHA
  for fault in absent syntaxe vide entree zones fichier valide; do
    policies
    policy=.spec/00-canon/repository-registry/ownership.yaml
    case "$fault" in
      syntaxe) echo 'entries: [' > "$policy";;
      vide) echo 'entries: []' > "$policy";;
      entree) echo 'entries: [{glob: "**", risk: low}]' > "$policy";;
      zones) echo '# aucune règle' > .github/CODEOWNERS;;
      fichier) git rm -q -f -- .github/CODEOWNERS;;
    esac
    git add -u
    git commit --allow-empty -qm "$fault"
    BASE_SHA=$(git rev-parse HEAD)
    if [[ "$fault" == absent ]]; then BASE_SHA=$(printf '%040d' 1); fi
    pr 97 0 . "$green"
    o=$(run --json 97)
    case "$fault" in
      absent)
        chk "$o" "rc=3" "base absente, attendre les objets Git"
        chk "$o" "règles de main indisponibles" "preuve Git à compléter";;
      valide) chk "$o" "rc=0" "règles valides lues dans la base";;
      *)
        chk "$o" "rc=2" "base présente mais règles illisibles ($fault)"
        chk "$o" "ILLISIBLE" "erreur de gouvernance signalée ($fault)";;
    esac
  done
  exit "$fail"
)
if [ "$?" -ne 0 ]; then fail=1; fi
for author in 'null' '{}' '{"login":""}' '{"login":" "}' '{"login":42}'; do
  for state in APPROVED DISMISSED CHANGES_REQUESTED; do
    pr 98 0 "$exact | .reviews.totalCount=2 | .reviews.nodes += [(.reviews.nodes[0] | .author=$author | .state=\"$state\")]" "$green"
    o=$(run --json 98)
    chk "$o" "rc=3" "auteur indisponible après approbation ($state, $author)"
    chk "$o" '"valid":false' "aucun accord présumé ($state, $author)"
    chk "$o" '"cancelled":false' "aucune annulation présumée ($state, $author)"
  done
done
pr 99 0 "$exact | .reviews.totalCount=2 | .reviews.nodes += [(.reviews.nodes[0] | .author=null | .state=\"COMMENTED\")]" "$green"
o=$(run --json 99)
chk "$o" "rc=0" "aucune ambiguïté pour un simple commentaire anonyme"
# Accélérer seulement le plafond de 60 s des lectures de règles dans ce
# sous-processus de test. Node interrompt vraiment le Git lent, sans
# modifier l’horloge globale de 80 s ni fabriquer le code de l’erreur.
cat > "$T/base/timeout.cjs" <<'NODE' || exit 2
const cp = require("node:child_process");
const spawn = cp.spawnSync;
cp.spawnSync = (file, args, options) => {
  if (file === "git" && args.includes("cat-file") && options.timeout === 60000)
    options = { ...options, timeout: 100 };
  return spawn(file, args, options);
};
require("node:module").syncBuiltinESMExports();
NODE
o=$(NODE_OPTIONS=--require=./timeout.cjs SLOW_GIT=--no-replace-objects LIMITE=4 run --attendre 80 7)
chk "$o" "rc=2" "expiration de la lecture des règles avant le délai global"
chk "$o" "délai Git épuisé" "panne de lecture distincte des objets manquants"
# Dépôt isolé et vraie fusion automatique. Le changement suivant invalide l'accord.
(
  set -e
  export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
  export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.invalid
  export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.invalid
  git init -q -b main "$T/repo"; cd "$T/repo"
  policies
  seq 1 20 > commun
  echo 'commun merge=temoin' > .gitattributes
  git add commun .gitattributes
  echo base > base; git add base; git commit -qm base
  git switch -qc lot; sed -i '1s/1/lot/' commun; echo lot > lot; git add lot commun; git commit -qm lot
  approved=$(git rev-parse HEAD)
  git switch -q main; sed -i '20s/20/main/' commun; echo autre > autre; git add autre commun; git commit -qm autre
  BASE_SHA=$(git rev-parse HEAD)
  export BASE_SHA
  # Le manifeste réserve stdout aux assertions. Conserver le journal Git sur stderr.
  git switch -q lot; git merge -q --no-edit main >&2
  for n in 19 20; do
    if [ "$n" = 20 ]; then echo modification >> lot; git commit -qam suite; fi
    head=$(git rev-parse HEAD)
    pr "$n" 0 "$exact | .headRefOid=\"$head\" | .commits.nodes[0].commit.oid=.headRefOid |
        .baseRef.target.oid=\"$BASE_SHA\" | .reviews.nodes[0].commit.oid=\"$approved\"" "$green"
    o=$(run "$n")
    if [ "$n" = 19 ]; then
      chk "$o" "owner empreinte" "synchronisation pure, accord réutilisé"
      chk "$o" "rc=0" "accord reporté"
      git config --local merge.temoin.driver false
      before=$(git count-objects -v)
      previous=$(git status --porcelain=v1)
      o=$(run "$n")
      chk "$o" "owner empreinte" "pilote de fusion local ignoré pour le report"
      chk "$o" "rc=0" "fusion identique malgré la configuration de travail"
      test "$(git config --local merge.temoin.driver)" = false
      test "$before" = "$(git count-objects -v)"
      test "$previous" = "$(git status --porcelain=v1)"
      echo "ok    configuration, objets et état du dépôt conservés"
      git config --local --unset merge.temoin.driver
      o=$(GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=merge.temoin.driver GIT_CONFIG_VALUE_0=false run "$n")
      chk "$o" "owner empreinte" "pilote de fusion hérité ignoré pour le report"
      chk "$o" "rc=0" "fusion identique malgré la configuration héritée"
      git clone -q --no-local --depth=1 "$T/repo" "$T/shallow"
      git -C "$T/shallow" fetch -q --depth=1 origin main
      test "$(git -C "$T/shallow" rev-parse --is-shallow-repository)" = true
      o=$(cd "$T/shallow" && run "$n")
      chk "$o" "report non vérifiable" "historique incomplet, aucun avis déclaré périmé"
      chk "$o" "rc=3" "clone superficiel, preuve Git à compléter"
      git -C "$T/shallow" fetch -q --unshallow origin
      o=$(cd "$T/shallow" && run "$n")
      chk "$o" "owner empreinte" "report vérifiable après récupération des parents"
      chk "$o" "rc=0" "historique complété sans nouvelle approbation"
      for op in init rev-parse rev-list merge-base merge-tree diff-tree; do
        o=$(FAIL_GIT=$op run "$n")
        chk "$o" "rc=2" "panne Git pendant $op distincte des objets absents"
        chk "$o" "ILLISIBLE" "report illisible si $op échoue"
      done
      o=$(TMPDIR="$T/inexistant" run "$n")
      chk "$o" "rc=2" "dépôt temporaire impossible à créer"
      chk "$o" "ILLISIBLE" "erreur locale avant la comparaison"
      for op in rev-parse merge-tree diff-tree; do
        o=$(SLOW_GIT=$op LIMITE=3 run --attendre 1 "$n")
        chk "$o" "rc=2" "Git bloqué pendant $op, délai respecté et lecture refusée"
      done
    else
      chk "$o" "approbation périmée" "modification réelle, accord périmé"
      chk "$o" "rc=1" "nouvelle revue requise"
    fi
  done
  exit "$fail"
)
fixture_status=$?
if [ "$fixture_status" -ne 0 ]; then fail=1; fi
exit $fail
