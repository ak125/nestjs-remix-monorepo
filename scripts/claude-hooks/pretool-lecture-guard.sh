#!/usr/bin/env bash
# PreToolUse (Edit|Write et Bash) : refuse d'écrire tant que la session n'a pas ouvert la fiche
# du département, puis le skill et les procédures de sa ligne.
#
# La preuve se lit dans la trace de la session (transcript_path), sur 24 heures : un fichier lu en
# entier (Read, même en plusieurs morceaux, ou cat simple) sans erreur, un skill chargé, ou une
# commande /skill tapée. Un nom cité dans un texte, un suivi ou une autre commande ne compte pas.
# Le chemin touché dit le chantier ; ailleurs, c'est la fiche ouverte qui le dit.
# Limites : un fichier écrit par un programme (python, node, script), le choix d'une fiche sans
# rapport, et surtout si la méthode lue est vraiment suivie.
# Exit 0 = permis, Exit 2 = refusé (stderr rendu à l'agent).

if ! command -v jq &>/dev/null; then
  echo "BLOCKED: jq requis pour les hooks de securite. Installer: apt install jq" >&2
  exit 2
fi

set -euo pipefail
# Une panne de la garde refuse : tout autre code que 2 laisserait passer.
trap 'rc=$?; case $rc in 0 | 2) ;; *) echo "BLOCKED: garde de lecture en panne (code $rc), prevenir le pilote." >&2; exit 2 ;; esac' EXIT

INPUT=$(cat)
if ! jq -es 'length == 1 and (.[0].tool_input | type) == "object"' <<<"$INPUT" >/dev/null 2>&1; then
  echo "BLOCKED: enveloppe PreToolUse illisible. Garde de lecture en echec ferme." >&2
  exit 2
fi
field() { jq -r "$1 // empty" <<<"$INPUT"; }

FICHES=${LECTURE_GUARD_FICHES:-/home/deploy/pilotage-automecanik/docs-export/departements}
# Une lecture impossible ne dispense pas : lire, diagnostiquer et prévenir restent libres.
SORTIE="Lecture impossible : noter « non lue », prévenir le pilote, qui rétablit la source. Danger urgent : lui transmettre tout de suite le passage et le risque. Ne pas contourner."

# Chemin dans le dépôt : sous le premier parent qui porte le journal des principes. Vide = dehors.
dans_depot() {
  local racine
  racine=$(dirname -- "$1")
  while [ ! -f "$racine/.claude/governance/journal-des-principes.md" ]; do
    case "$racine" in /|.) return 0 ;; esac
    racine=$(dirname -- "$racine")
  done
  # Copie de travail : le chemin dans la copie dit le chantier.
  sed -E 's#^\.claude/worktrees/[^/]+/##' <<<"${1#"$racine"/}"
}
# Fichiers que git retiendra vraiment, un par règle. « ! » = forme non comprise, à préciser ;
# « . » = aucun fichier à nous ; « libre » = simple essai ou abandon.
portee_git() {  # <geste> <dossier> [arguments...]
  local geste=$1 d=$2 racine liste='' ref src reglages tout=0 avec=0 reprise=0 suppr=0 noms=() ; shift 2
  racine=$(git -C "$d" rev-parse --show-toplevel 2>/dev/null) || { echo '!'; return 0; }
  # Autre dépôt (pilotage, WIKI, RAW) : la fiche ouverte dit le chantier.
  [ -f "$racine/.claude/governance/journal-des-principes.md" ] || { echo ''; return 0; }
  noms_git() { git -C "$d" -c core.quotepath=off -c diff.relative=false diff --no-renames --name-only "$@" 2>/dev/null; }
  # Un chemin à espace ou à caractère protégé n'est plus lisible ici.
  lisibles() { case "${noms[*]}" in *$'\x01'* | *\\*) return 1 ;; esac; }
  # Chaque chemin nommé doit désigner quelque chose.
  trouves() {
    local n
    for n in "${noms[@]}"; do
      [ -n "$(git -C "$d" ls-files --cached --others --exclude-standard -- "$n" 2>/dev/null | head -1)" ] \
        || [ -n "$(noms_git HEAD -- "$n" | head -1)" ] || return 1
    done
  }
  case "$geste" in
    add)
      while [ $# -gt 0 ]; do case "$1" in
        # « -f » prend aussi des fichiers ignorés : à faire seul, le commit lit ensuite l'index réel.
        -A | --all | -u | --update | --sparse | -v | --) ;;
        -*) echo '!'; return 0 ;;
        *) noms+=("$1") ;;
      esac; shift; done
      lisibles || { echo '!'; return 0; }
      trouves || { echo '!'; return 0; }
      # Sur-ensemble : tout ce qui a changé sous ces chemins.
      liste=$(noms_git HEAD -- "${noms[@]}"; git -C "$d" -c core.quotepath=off ls-files --full-name --others --exclude-standard -- "${noms[@]:-:/}") || { echo '!'; return 0; }
      [ -n "$liste" ] || { echo '.'; return 0; } ;;
    commit)
      while [ $# -gt 0 ]; do case "$1" in
        --) shift; noms+=("$@"); break ;;
        --dry-run) echo libre; return 0 ;;
        --all) tout=1 ;;
        --amend) reprise=1 ;;
        -i | --include) avec=1 ;;
        -o | --only | --quiet | --signoff | --verbose | --no-verify | --no-edit | --reset-author | --allow-empty | --no-gpg-sign | --gpg-sign* | -S*) ;;
        -F | -C | --message | --file | --author | --date | --trailer | --reuse-message) shift ;;
        --message=* | --file=* | --author=* | --date=* | --trailer=* | --reuse-message=*) ;;
        -*)
          [[ $1 =~ ^-[aqsvn]*[mF]?$ ]] || { echo '!'; return 0; }
          [[ $1 != *a* ]] || tout=1
          [[ $1 != *[mF] ]] || shift ;;
        *) noms+=("$1") ;;
      esac; [ $# -eq 0 ] || shift; done
      lisibles || { echo '!'; return 0; }
      trouves || { echo '!'; return 0; }
      if git -C "$d" rev-parse -q --verify MERGE_HEAD >/dev/null 2>&1; then
        # Fusion : seuls les fichiers qui diffèrent des deux côtés sont à nous.
        [ "$tout" = 0 ] && [ "${#noms[@]}" = 0 ] || { echo '!'; return 0; }
        liste=$(comm -12 <(noms_git --cached HEAD | sort) <(noms_git --cached MERGE_HEAD | sort))
        [ -n "$liste" ] || { echo '.'; return 0; }
      elif [ "${#noms[@]}" -gt 0 ]; then liste=$(noms_git HEAD -- "${noms[@]}") || liste=''
        [ "$avec" = 0 ] || liste+=$'\n'$(noms_git --cached)
      elif [ "$tout" = 1 ]; then liste=$(noms_git HEAD) || liste=''
      else liste=$(noms_git --cached) || liste=''; fi
      [ "$reprise" = 0 ] || liste+=$'\n'$(git -C "$d" -c core.quotepath=off show --no-renames --format= --name-only HEAD 2>/dev/null) ;;
    push)
      while [ $# -gt 0 ]; do case "$1" in
        -n | --dry-run) echo libre; return 0 ;;
        -d | --delete) suppr=1 ;;
        -u | --set-upstream | -q | --quiet | -v | --verbose | -f | --force | --force-with-lease* | --force-if-includes | --no-verify | --progress | --porcelain) ;;
        -*) echo '!'; return 0 ;;
        *) noms+=("$1") ;;
      esac; shift; done
      lisibles || { echo '!'; return 0; }
      # Une suppression de branche ne porte aucun fichier.
      [ "$suppr" = 0 ] || { echo '.'; return 0; }
      if [ "${#noms[@]}" -lt 2 ]; then
        # Sans branche nommée, un réglage d'envoi peut choisir autre chose que la branche courante.
        reglages=$(git -C "$d" config --get-regexp '^(push\.default|remote\.pushdefault|remote\..*\.(push|mirror)|branch\..*\.pushremote)$' \
          | grep -vE '^push\.default (simple|current|upstream|tracking)$' || true)
        [ -z "$reglages" ] || { echo '!'; return 0; }
        noms=(origin HEAD)
      fi
      for ref in "${noms[@]:1}"; do
        src=${ref#+}; src=${src%%:*}
        [ -n "$src" ] || continue
        git -C "$d" rev-parse -q --verify "$src^{commit}" >/dev/null 2>&1 || { echo '!'; return 0; }
        liste+=$'\n'$(noms_git "origin/main...$src") || { echo '!'; return 0; }
      done
      [ -n "${liste//$'\n'/}" ] || { echo '.'; return 0; } ;;
    merge | cherry-pick)
      while [ $# -gt 0 ]; do case "$1" in
        --abort | --quit) echo libre; return 0 ;;
        --continue) portee_git commit "$d"; return 0 ;;
        -m) shift ;;
        -x | -n | -q | -e | --no-commit | --no-edit | --no-ff | --ff-only | --ff | --squash | --quiet) ;;
        -*) echo '!'; return 0 ;;
        *) noms+=("$1") ;;
      esac; [ $# -eq 0 ] || shift; done
      lisibles || { echo '!'; return 0; }
      [ "${#noms[@]}" -gt 0 ] || { echo '!'; return 0; }
      for ref in "${noms[@]}"; do
        git -C "$d" rev-parse -q --verify "$ref^{commit}" >/dev/null 2>&1 || { echo '!'; return 0; }
        if [ "$geste" = merge ]; then
          # Ce qui est déjà sur main n'est pas notre travail.
          git -C "$d" merge-base --is-ancestor "$ref" origin/main 2>/dev/null && continue
          liste+=$'\n'$(noms_git "origin/main...$ref") || { echo '!'; return 0; }
        else liste+=$'\n'$(noms_git "$ref^" "$ref") || { echo '!'; return 0; }; fi
      done
      [ -n "${liste//$'\n'/}" ] || { echo '.'; return 0; } ;;
    apply | am)
      while [ $# -gt 0 ]; do case "$1" in
        --check | --stat | --numstat | --summary | --abort | --quit) echo libre; return 0 ;;
        --index | --cached | -3 | --3way | -q | --quiet | -v | -R | --reverse | --signoff | -s) ;;
        -*) echo '!'; return 0 ;;
        *) noms+=("$1") ;;
      esac; shift; done
      lisibles || { echo '!'; return 0; }
      [ "${#noms[@]}" -gt 0 ] || { echo '!'; return 0; }
      liste=$(git -C "$d" -c core.quotepath=off apply --numstat "${noms[@]}" 2>/dev/null | cut -f3-) || { echo '!'; return 0; }
      # Un renommage cache l'ancien nom.
      [[ $liste != *'=>'* ]] || { echo '!'; return 0; } ;;
    *) echo '!'; return 0 ;;
  esac
  liste=$(sed '/^$/d' <<<"$liste")
  [ -n "$liste" ] || { echo '!'; return 0; }
  sed -E '\#^docs/gammes/[^/]+/08-medias\.md$#{s#.*#docs/gammes/_/08-medias.md#;b}
    s#^(docs/(gammes|pages)|workspaces/[^/]+|services/[^/]+|backend/supabase/migrations|scripts/claude-hooks|\.claude|[^/]+)/.*#\1/_#' <<<"$liste" | sort -u
}

# --- 1. Le geste écrit-il ? -------------------------------------------------------------------
LIBRE=0
RELS=()  # chemins touchés ; vide = hors du dépôt, la fiche ouverte dit le chantier ; ? et ! = portée à préciser
if [ "$(field .tool_name)" = "Bash" ]; then
  # Lire, tester et chercher restent libres. Retirés avant de chercher une écriture, sauf commande
  # relayée (ssh, bash) : le corps des « << » et le texte entre guillemets sans $( ).
  CMD=$(field .tool_input.command | sed -E 's#[0-9&]*>>?[[:space:]]*(/dev/null|&[0-9-])##g')
  BRUT=$CMD
  if ! grep -qE '(^|[^[:alnum:]_./-])(/[a-z/]+/)?(ssh|eval|(ba|z|da)?sh)([[:space:]]|$)' <<<"$CMD"; then
    BRUT=$(awk '
      fin != "" { l = $0; sub(/^\t+/, "", l); if (l == fin) fin = ""; next }
      { print }
      match($0, /<<-?[ ]*["\047\\]?[A-Za-z_][A-Za-z0-9_]*/) && !/<<</ {
        fin = substr($0, RSTART, RLENGTH); gsub(/[^A-Za-z0-9_]/, "", fin) }' <<<"$CMD")
    CMD=$(jq -Rrs "gsub(\"(?<d>\\\"(\\\\\\\\.|[^\\\"\\\\\\\\])*\\\")|(?<s>'[^']*'(\\\\\\\\''[^']*')*)\"; if .d != null and (.d | test(\"[\$][(]|\`\")) then .d else \"''\" end)" <<<"$BRUT")
    # Un texte entre guillemets reste un seul mot ; \x01 marque ce qui a été remplacé.
    BRUT=$(jq -Rrs 'gsub("(?<q>\"(\\\\.|[^\"\\\\])*\"|\u0027[^\u0027]*\u0027(\\\\\u0027\u0027[^\u0027]*\u0027)*)"; .q | if test("[$][(]|`") then . else gsub(if test("[$]") then "[\\s;|&<>()]" else "[\\s;|&<>(){}]" end; "\u0001") end)' <<<"$BRUT")
  fi
  # Message « $(cat <<EOF … ) », corps retiré : un seul mot. Variables posées dans la même commande.
  BRUT=$(jq -Rrs 'gsub("\"?[$][(]\\s*cat\\s*<<[^\\n]*\\n\\s*[)]\"?"; "MESSAGE")' <<<"$BRUT")
  BRUT=${BRUT//\$HOME/$HOME}
  # Trois passes : une variable peut en citer une autre.
  for _ in 1 2 3; do
    while IFS='=' read -r nom val; do
      BRUT=${BRUT//"\${$nom}"/$val}
      BRUT=$(sed -E "s#[$]$nom([^A-Za-z0-9_]|\$)#${val//[#&\\]/_}\1#g" <<<"$BRUT")
    done < <(grep -oE '(^|[;&[:space:]])[A-Za-z_][A-Za-z0-9_]*=("?[$][(]mktemp|"?[^][:space:];&|$`"()]+)' <<<"$BRUT" | sed -E 's/^[;&[:space:]]+//; s/"//g; s/=[$][(]mktemp.*/=\/tmp\/mktemp/')
  done
  D='(^|[;&|(){}[:space:]"'"'"'])'
  GIT="${D}git([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*[[:space:]]+(commit|apply|am|push|merge|cherry-pick)([[:space:];&|)]|\$)"
  WRITES=">|${D}(tee|cp|mv|patch|install|rsync)[[:space:]]|sed[[:space:]]+(-[^[:space:]]+[[:space:]]+)*-[a-zA-Z]*i|perl[[:space:]]+-[a-zA-Z]*i|gh[[:space:]]+pr[[:space:]]+create|$GIT"
  grep -qE "$WRITES" <<<"$CMD" || exit 0
  # Une ligne par cible : « f <chemin absolu> <chemin reconnu à son nom> » ou « g <geste> <dossier> ».
  CIBLES=$(jq -Rrs --arg base "$(field .cwd)" '
    # Fichiers de sed et perl : sans le programme, donné après -e ou en premier.
    def fichiers: (map(test("^-[a-zA-Z]*e$")) | any) as $e
      | reduce .[] as $w ({saute: ($e | not), prog: false, f: []};
          if .prog then .prog = false
          elif $w | test("^-[a-zA-Z]*e$") then .prog = true
          elif $w | startswith("-") then .
          elif .saute then .saute = false
          else .f += [$w] end) | .f;
    def abs($cwd): if startswith("/") then . else $cwd + "/" + . end;
    reduce (gsub("[\"\u0027]"; "") | splits("&&|[|][|]|[;|\n]")) as $seg ({cwd: $base, t: [], ajouts: [], flou: false};
      .cwd as $cwd | [$seg | splits("[\\s(){}]+") | select(. != "")] as $m
      | ($m | map(. as $x | $x | IN("tee", "sed", "perl", "patch", "install", "rsync", "cp", "mv")) | index(true)) as $i
      | ($m | index("git")) as $g
      | if $m[0] == "cd" then .cwd = ($m[1] // "" | abs($cwd))
        else .t += ([[$seg | scan(">>?\\s*([^\\s<>&)]+)")[0]]
            + (if $i == null then [] elif $m[$i] == "cp" then $m[-1:]
               elif $m[$i] == "sed" and ($m | any(test("^-[a-zA-Z]*i")) | not) then []
               elif $m[$i] | IN("sed", "perl") then $m[$i + 1:] | fichiers
               else $m[$i + 1:] | map(select(startswith("-") | not)) end)
            | .[] | ["f", abs($cwd)]])
          | if ($m[0:3] == ["gh", "pr", "create"]) then
              (($m | index("--head")) // ($m | index("-H"))) as $h
              | .t += [["g", "push", $cwd] + (if $h then ["origin", $m[$h + 1] // "?"] else [] end)]
            elif $g == null then (if $m | any(test("^GIT_(?!AUTHOR_|COMMITTER_)[A-Z0-9_]*=")) then .flou = true else . end)
            else ([$seg | gsub("[0-9]*>>?\\s*[^\\s<>&)]+|<<?<?-?\\s*[^\\s)]+"; " ") | splits("[\\s(){}]+") | select(. != "")]) as $n
              | ($n | index("git")) as $g
              | (reduce $n[$g + 1:][] as $w ({d: $cwd, v: null, o: null, a: [], non: ($n[:$g] | any(test("^GIT_(?!AUTHOR_|COMMITTER_)")))};
                if .v != null then .a += [$w]
                elif .o != null then (if .o == "-C" then .d = ($w | abs($cwd))
                    # Un réglage passé dans la commande peut changer la sélection ; seule l identité est neutre.
                    elif $w | test("^user\\.(name|email)=") then . else .non = true end) | .o = null
                elif $w | IN("-C", "-c") then .o = $w
                elif $w | IN("--no-pager", "-P") then .
                elif $w | startswith("-") then .non = true
                else .v = $w end)) as $x
              | if $x.v | IN("commit", "push", "merge", "apply", "am", "cherry-pick") then
                  # Ce qui précède dans la même commande a pu changer la sélection.
                  .t += [["g", (if $x.non or .flou then "!" else $x.v end), $x.d] + $x.a] + .ajouts
                elif $x.v == "add" then .ajouts += [["g", "add", $x.d] + $x.a]
                elif $x.v | IN("status", "diff", "log", "show", "fetch", "rev-parse", "ls-files", "ls-tree", "cat-file", "grep", "merge-base", "blame", null) then .
                elif ($x.v | IN("checkout", "switch")) and ($x.a | length == 2 and (.[0] | IN("-b", "-c"))) then .
                elif $x.v == "config" and ($x.a | length == 1 or .[0] == "--get") then .
                elif $x.v == "branch" and $x.a == ["--show-current"] then .
                else .flou = true end end end)
    | .t | unique[]
    | if .[0] == "f" then . + [(.[1] | sub("^.*/\\.claude/worktrees/[^/]+/"; "")
        | capture("^(.*?/)?(?<r>(docs/(gammes|pages)|workspaces|services|backend|frontend|packages|scripts|\\.claude|\\.github)(/.*)?|CLAUDE\\.md|AGENTS\\.md)$").r) // "-"] else . end
    | join("\t")' <<<"$BRUT")
  while IFS=$'\t' read -ra mots; do
    genre=${mots[0]:-} un=${mots[1]:-} deux=${mots[2]:-}
    case "$genre" in
      f)
        case "$un" in
          */.claude/plans/* | */.claude/projects/*) continue ;;
          *'$'* | *'`'*) if [ "$deux" = - ]; then RELS+=('?'); else RELS+=("$deux"); fi; continue ;;
        esac
        rel=$(dans_depot "$un")
        [ -n "$rel" ] || [ "$deux" = - ] || rel=$deux
        RELS+=("$rel") ;;
      g)
        while IFS= read -r rel; do
          if [ "$rel" = libre ]; then LIBRE=1; else RELS+=("$rel"); fi
        done < <(portee_git "$un" "$deux" "${mots[@]:3}") ;;
    esac
  done <<<"$CIBLES"
  # Une écriture dont la cible reste inconnue.
  [ "${#RELS[@]}" -gt 0 ] || [ "$LIBRE" = 1 ] || RELS=('?')
  [ "${#RELS[@]}" -gt 0 ] || exit 0
else
  FILE=$(field .tool_input.file_path)
  # Mémoire et plans propres à Claude Code : ce n'est pas du travail remis.
  case "$FILE" in */.claude/plans/* | */.claude/projects/*/memory/*) exit 0 ;; esac
  RELS=("$(dans_depot "$FILE")")
fi

# --- 2. Lectures prouvées dans la trace -------------------------------------------------------
TRACE=$(field .transcript_path)
if [ ! -r "$TRACE" ]; then
  echo "BLOCKED: trace de session illisible, lectures non prouvees. Reprendre dans une session dont la trace fonctionne. $SORTIE" >&2
  exit 2
fi
# Une ligne par preuve : « skill <nom> », « lu <chemin> », ou « lu <journal>#P52 » pour une règle
# du journal, trop long pour être relu en entier à chaque travail.
PROOFS=$({ grep -E '"tool_use"|"tool_result"|<command-name>' "$TRACE" || true; } | jq -Rnr '
  def texte: if type == "array" then map(.text? // "") | join("\n") else tostring end;
  # Fichiers placés en arguments d un cat simple : ni <<, ni redirection, ni tube, ni $( ).
  def cats: if test("<<|[>|`]|[$][(]") then [] else
      reduce (gsub("\"[^\"]*[;&\n][^\"]*\""; "") | splits("[;&\n]+") | [splits("\\s+") | select(. != "") | gsub("[\"\u0027]"; "")]) as $m
        ({cwd: "", f: []}; .cwd as $cwd
        | if $m[0] == "cd" then .cwd = ($m[1] // "") + "/"
          elif $m[0] == "cat" then .f += [$m[1:][] | select(startswith("-") | not) | if startswith("/") then . else $cwd + . end]
          else . end) | .f end;
  # Message de l outil, en début de ligne : fichier absent ou sortie coupée.
  def manque: test("(^|\n)cat: [^\n]*: (No such file or directory|Is a directory|Permission denied)|^\\s*<persisted-output>|(^|\n)Output too large [(]")
    or test("(^|\n)[^a-z\n]*((output|lines|characters) )?truncated"; "i");
  def couvre($total): sort | reduce .[] as $r (0; if $r[0] <= . + 1 and $r[1] > . then $r[1] else . end) >= $total;
  # Un seul instant de contrôle : ni avant 24 heures, ni dans le futur, ni date impossible.
  def date: (.timestamp? // "" | tostring) as $brut
    | ($brut | sub("\\.[0-9]+Z$"; "Z")) as $t
    | ($t | fromdateiso8601? // null) as $s
    | if $s != null and ($s | todateiso8601) == $t
      then $s + ($brut | (capture("(?<f>\\.[0-9]+)Z$").f | "0" + . | tonumber)? // 0) else null end;
  now as $instant
  | reduce (inputs | fromjson? | select(type == "object")
      # Une preuve sans date ne compte pas.
      | select(date as $s | $s != null and $s >= $instant - 86400 and $s <= $instant)) as $l
    ({use: {}, parts: {}, out: []};
    ($l.message.content? // null) as $c
    | ($l.toolUseResult? | if type == "object" then .file? else null end) as $f
    | if ($c | type) == "string" then
        if $l.type == "user" and ($c | startswith("<command-")) then
          .out += [$c | capture("<command-name>/(?<n>[^<]+)</command-name>") | "skill " + .n]
        else . end
      elif ($c | type) == "array" then
        reduce ($c[] | select(type == "object")) as $b (.;
          if $b.type == "tool_use" and ($b.name | IN("Skill", "Read", "Bash")) then .use[$b.id] = $b
          elif $b.type == "tool_result" and ($b.is_error != true) and .use[$b.tool_use_id] != null then
            .use[$b.tool_use_id] as $u | ($b.content | texte) as $r
            | if $u.name == "Skill" then .out += ["skill " + ($u.input.skill // "" | tostring)]
              elif $u.name == "Bash" then
                if $r | manque
                then . else .out += [$u.input.command // "" | tostring | cats[] | "lu " + .] end
              else ($u.input.file_path // "" | tostring) as $p
                | (if ($f | type) == "object" and ($f.totalLines? // null) != null then
                    .parts[$p] += [[$f.startLine, $f.startLine + $f.numLines - 1]]
                    | if .parts[$p] | couvre($f.totalLines) then .out += ["lu " + $p] else . end
                  elif $u.input.limit or $u.input.offset then .
                  else .out += ["lu " + $p] end)
                | if $p | endswith("journal-des-principes.md") then
                    # Une règle compte si le morceau va jusqu à la règle suivante.
                    ([$r | scan("- \\*\\*(P[0-9]+)\\.\\*\\*")[0]] | .[:-1]) as $regles
                    | .out += [$regles[] | "lu " + $p + "#" + .]
                  else . end
              end
          else . end)
      else . end)
  | .out[]' | sed -E '/departements\/[0-9]{2}-historique/d')
# Journal lu en entier : toutes ses règles.
PROOFS+=$(sed -nE 's/^(lu .*journal-des-principes\.md)$/\n\1#P45\n\1#P46\n\1#P52/p' <<<"$PROOFS")
has() { grep -qE "$1" <<<"$PROOFS"; }

# --- 3. Ce qui manque -------------------------------------------------------------------------
DI=automecanik-digital-intelligence
MISSING=()
# verifie <departements admis> <skill ou ''> [procedures...]
verifie() {
  MISSING=()
  local skill=${2:-} proc
  has "^lu .*departements/$1-[a-z-]+\.md\$" \
    || MISSING+=("la fiche du departement ($FICHES/NN-*.md, NN parmi : $1)")
  # Un skill reserve a la commande tapee ne se charge pas par l'outil Skill : l'ouvrir compte.
  [ -z "$skill" ] || has "^skill ([^ ]*:)?$skill\$" || has "^lu .*skills/$skill/SKILL\.md\$" \
    || MISSING+=("le skill $skill (outil Skill, ou ouvrir son SKILL.md)")
  shift "$(( $# < 2 ? $# : 2 ))"
  for proc in "$@"; do
    has "^lu (.*/)?${proc//./\\.}\$" || MISSING+=("la procedure $proc${skill:+ (skill $skill ou pilotage)}")
  done
  [ "${#MISSING[@]}" -eq 0 ]
}

# Ligne du tableau des 24 départements (skill de pilotage, section 1). Ce qui n'y vaut que pour une
# partie du travail, ou une simple rubrique d'un long document, reste à la relecture.
J=journal-des-principes.md
departement() {
  case "$1" in
    01 | 1[34578] | 19 | 24) verifie "$1" '' 16-methodes-courtes.md ;;
    02) verifie 02 '' 09-gestes-reserves.md ;;
    04) verifie 04 '' 14-reception-csv-ads.md ;;
    05) verifie 05 frontend-design "$J#P45" "$J#P46" ;;
    06) verifie 06 $DI 13-ecrire-pour-google.md references/pages-r.md references/gamme.md "$J#P52" ;;
    07) verifie 07 $DI 10-seo-google.md 13-ecrire-pour-google.md ;;
    08) verifie 08 $DI references/medias.md "$J#P52" ;;
    09) verifie 09 '' CERVEAU.md ;;
    10) verifie 10 vehicle-ops 10-seo-google.md ;;
    11) verifie 11 '' "$J#P52" ;;
    12 | 16) verifie "$1" supplier-price-load supplier-brand-price-load-procedure.md ;;
    20) verifie 20 responsive-audit ;;
    21) verifie 21 runtime-truth-audit 09-gestes-reserves.md rules/deployment.md ;;
    22) verifie 22 project-state-report ;;
    23) verifie 23 capability-acceptance 11-tokens-code-mode.md ;;
    *) verifie "$1" ;;
  esac
}

# ligne_complete <departements admis> : une des fiches ouvertes a sa ligne entière ; sinon on nomme
# ce qui manque à la première.
ligne_complete() {
  local premier=() nn
  while read -r nn; do
    departement "$nn" && return 0
    [ "${#premier[@]}" -gt 0 ] || premier=("${MISSING[@]}")
  done < <(grep -oE 'departements/[0-9]{2}-[a-z-]+\.md$' <<<"$PROOFS" | grep -v historique | cut -c14-15 | awk '!v[$0]++' | grep -E "^$1\$")
  if [ "${#premier[@]}" -gt 0 ]; then MISSING=("${premier[@]}"); else verifie "$1" || true; fi
  return 1
}

# 03 choisit un ordre de travail et 11 juge une consigne : seuls, ils n'écrivent pas dans le dépôt.
# Le 11 garde le circuit court des gammes, le WIKI et les migrations.
ORDINAIRE='(0[1-24-9]|10|1[2-9]|2[0-4])'
permis() {
  case "$1" in
    # Portée non établie : aucune ligne, même complète, ne la remplace.
    '?' | '!') MISSING=(); return 1 ;;
    '' | .) ligne_complete '[0-9][0-9]' ;;
    # Danger sur une gamme : la fiche 11 et P52 suffisent. La relecture vérifie que seul le passage
    # dangereux change.
    docs/gammes/*/08-medias.md)
      departement 11 || verifie '0[4568]' $DI references/medias.md "$J#P52" ;;
    docs/gammes/?*) departement 11 || ligne_complete '0[5678]' ;;
    docs/gammes | docs/gammes/ | docs/pages | docs/pages/*) ligne_complete '0[5678]' ;;
    workspaces/marketing | workspaces/marketing/* | services/remotion-renderer | services/remotion-renderer/*)
      verifie '0[4568]' $DI references/medias.md "$J#P52" ;;
    workspaces/seo-batch | workspaces/seo-batch/*) departement 07 ;;
    workspaces/wiki | workspaces/wiki/*) verifie '(09|11)' wiki-proposal-writer ;;
    # La ligne du département porteur, plus les trois lectures de toute écriture en base. L'ordre
    # (12 puis 09) se vérifie à la remise.
    backend/supabase/migrations | backend/supabase/migrations/*)
      ligne_complete '(0[1-24-9]|1[0-9]|2[0-4])' \
        && verifie '[0-9][0-9]' db-migration 12-migration-sql.md 09-gestes-reserves.md ;;
    .claude | .claude/* | scripts/claude-hooks | scripts/claude-hooks/* | AGENTS.md | CLAUDE.md) ligne_complete '(02|23)' ;;
    *) ligne_complete "$ORDINAIRE" ;;
  esac
}
REFUS=''
for rel in "${RELS[@]}"; do permis "$rel" || { REFUS=${rel:-hors du depot}; break; }; done
[ -z "$REFUS" ] && exit 0

if [ "$REFUS" = '?' ] || [ "$REFUS" = '!' ]; then
  {
    echo "BLOCKED: fichiers touches non etablis. Aucune lecture ne manque a ce stade."
    if [ "$REFUS" = '?' ]; then echo "Nommer le fichier exact dans la commande, sans variable."
    else
      echo "Git : lancer « git add » seul, puis « git commit -m … » ou « git commit -m … -- <chemins> » ;"
      echo "pour un envoi, « git push origin <branche> ». Separer ces gestes de ceux qui changent l'index ou la branche."
    fi
    echo "$SORTIE"
  } >&2
  exit 2
fi
{
  echo "BLOCKED: travail commence sans les lectures obligatoires ($REFUS). Manque, dans cette session :"
  printf -- '- %s\n' "${MISSING[@]}"
  echo "Ouvrir en entier (Read, en plusieurs fois si besoin, ou cat seul), puis refaire le meme geste."
  compgen -G "$FICHES/[0-9][0-9]-*.md" >/dev/null || echo "Aucune fiche dans $FICHES."
  echo "$SORTIE"
} >&2
exit 2
