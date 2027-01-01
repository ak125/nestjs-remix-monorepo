#!/usr/bin/env bash
# Test de purchase-path-probe.sh sur FIXTURES : faux `gh` sur le PATH, aucun accès
# réseau, aucun dépôt réel. Le faux gh sert les listes d'issues et de runs du
# scénario, copie les artefacts de résultat, et journalise toute écriture
# (issue create / comment / close) ; toute autre commande échoue.
# Pannes simulées (mandat HT) : FAKE_ERR_CMD (« issue list », « run download »…)
# échoue FAKE_ERR_TIMES fois avec FAKE_ERR_MSG (défaut : le 504 GraphQL du run
# 48768415312, rapport HI § 3), puis répond normalement. Chaque appel est noté
# dans calls.
# Apostrophes typographiques voulues dans les textes français.
# shellcheck disable=SC1112
set -uo pipefail

ICI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# PURCHASE_PROBE_SCRIPT : rejouer ce test sur une autre version du script (avant/après).
SCRIPT="${PURCHASE_PROBE_SCRIPT:-$ICI/purchase-path-probe.sh}"
FIX="$(mktemp -d "${TMPDIR:-/tmp}/purchase-path-probe-test.XXXXXX")"
trap '[[ -n "${KEEP_FIX:-}" ]] || rm -rf "$FIX"' EXIT
FAIL=0
check() { if [[ "$2" == "$3" ]]; then echo "  ok    — $1 ($3)"; else echo "  ÉCHEC — $1 : attendu « $2 », obtenu « $3 »"; FAIL=1; fi; }
contient() { if grep -qF -- "$2" "$3"; then echo "  ok    — $1"; else echo "  ÉCHEC — $1 : « $2 » absent"; FAIL=1; fi; }
absent() { if grep -qF -- "$2" "$3"; then echo "  ÉCHEC — $1 : « $2 » présent"; FAIL=1; else echo "  ok    — $1"; fi; }

mkdir -p "$FIX/bin"
cat > "$FIX/bin/gh" <<'SH'
#!/usr/bin/env bash
a=("$@")
echo "${a[0]} ${a[1]}" >> "$FAKE_DIR/calls"
if [[ -n "${FAKE_ERR_CMD:-}" && "${a[0]} ${a[1]}" == "$FAKE_ERR_CMD" ]]; then
  n=$(cat "$FAKE_DIR/err-count" 2>/dev/null || echo 0)
  if ((n < ${FAKE_ERR_TIMES:-0})); then
    echo $((n + 1)) > "$FAKE_DIR/err-count"
    echo "${FAKE_ERR_MSG:-HTTP 504: 504 Gateway Timeout (https://api.github.com/graphql)}" >&2
    exit 1
  fi
fi
case "${a[0]} ${a[1]}" in
  "api repos/$REPO/actions/runs/"*/jobs) # étapes du run : jobs/<id>.json, sinon 404
    id="${a[1]%/jobs}"; id="${id##*/}"
    [[ -f "$FAKE_DIR/jobs/$id.json" ]] || { echo "gh: Not Found (HTTP 404)" >&2; exit 1; }
    cat "$FAKE_DIR/jobs/$id.json" ;;
  "issue list") cat "$FAKE_DIR/issues.json" ;;
  "run list") cat "$FAKE_DIR/runs.json" ;;
  "run download")
    id="${a[2]}"; dest=""
    for ((i = 3; i < ${#a[@]}; i++)); do [[ "${a[i]}" == "-D" ]] && dest="${a[i+1]}"; done
    if [[ -d "$FAKE_DIR/artifacts/$id" ]]; then mkdir -p "$dest" && cp "$FAKE_DIR/artifacts/$id"/* "$dest/"; exit 0; fi
    [[ -f "$FAKE_DIR/artifacts/$id.json" ]] || { echo "no valid artifacts found to download" >&2; exit 1; }
    mkdir -p "$dest" && cp "$FAKE_DIR/artifacts/$id.json" "$dest/result.json" ;;
  "issue create")
    echo "issue create ${a[*]:2}" >> "$FAKE_WRITES"
    for ((i = 2; i < ${#a[@]}; i++)); do [[ "${a[i]}" == "--body-file" ]] && cp "${a[i+1]}" "$FAKE_DIR/body.md"; done
    echo "https://github.com/exemple/depot/issues/77" ;;
  "issue comment"|"issue close") echo "${a[*]}" >> "$FAKE_WRITES" ;;
  *) echo "faux gh : commande interdite : ${a[*]}" >&2; echo "INTERDIT ${a[*]}" >> "$FAKE_WRITES"; exit 99 ;;
esac
SH
chmod +x "$FIX/bin/gh"
# Délai de nouvelle tentative nul : le test ne dort pas (le délai réel est 10 s × n°).
export PATH="$FIX/bin:$PATH" GH_TOKEN=faux REPO=exemple/depot GITHUB_RUN_ID=1000 PROBE_GH_RETRY_DELAY=0

ok_result() {
  cat <<'JSON'
{"schema":"purchase-path-probe/v1","ok":true,"failed_step":null,"failed_label":null,"failure":null,
 "steps":[{"step":"accueil","ok":true,"ms":900},{"step":"vehicule","ok":true,"ms":2000},{"step":"gamme","ok":true,"ms":1500},
          {"step":"produit","ok":true,"ms":700},{"step":"ajout_panier","ok":true,"ms":400},{"step":"panier","ok":true,"ms":600},
          {"step":"commande","ok":true,"ms":450},{"step":"paiement","ok":true,"ms":900},{"step":"telephone","ok":true,"ms":700},{"step":"nettoyage","ok":true,"ms":60}]}
JSON
}
ko_result() { # $1 = étape en échec
  jq -n --arg s "$1" '{schema:"purchase-path-probe/v1",ok:false,failed_step:$s,failed_label:"Ajout au panier",
    failure:"expect(received).toBeLessThan(expected)\nPOST /api/cart/items `500` contact@exemple.fr",
    steps:[{step:"accueil",ok:true,ms:1000},{step:"vehicule",ok:true,ms:3000},{step:"gamme",ok:true,ms:2000},
           {step:"produit",ok:true,ms:800},{step:$s,ok:false,ms:15000},{step:"nettoyage",ok:true,ms:50}]}'
}
NO_ISSUE='[]'
OPEN_ISSUE='[{"number":42,"title":"🔴 Parcours d'"'"'achat PROD en échec — étape « Ajout au panier »","author":{"login":"app/github-actions"}},
            {"number":43,"title":"🔴 Parcours d'"'"'achat PROD en échec — copie humaine","author":{"login":"quelquun"}}]'
runs() { # liste "id:conclusion" ; le passage courant (1000) est toujours en cours
  local out='[{"databaseId":1000,"status":"in_progress","conclusion":"","createdAt":"2026-11-16T10:00:00Z"}]' i=0 pair
  for pair in "$@"; do
    i=$((i + 1))
    out=$(jq --argjson id "${pair%%:*}" --arg c "${pair#*:}" --arg t "2026-11-16T09:$(printf '%02d' $((59 - i)))" \
      '. + [{databaseId:$id,status:"completed",conclusion:$c,createdAt:($t + ":00Z")}]' <<<"$out")
  done
  echo "$out"
}
# Artefacts des passages précédents (mandat HT : le précédent est jugé sur le
# result.json de son artefact) : « id=json » (result.json), « id=@installation »
# (run rouge à l'installation : agrégat seul, pas de result.json), « id=@illisible ».
artefacts() { # dir id=valeur...
  local dir="$1" pair id v; shift; mkdir -p "$dir/artifacts"
  for pair in "$@"; do
    id="${pair%%=*}"; v="${pair#*=}"
    case "$v" in
      @installation) mkdir -p "$dir/artifacts/$id"
        echo '{"schema":"parcours-achat.v1","last_run":{"ok":false,"failed_step":"sonde"}}' > "$dir/artifacts/$id/parcours-achat.json" ;;
      @illisible) echo '{"schema":"purchase-path-probe/v1","ok":' > "$dir/artifacts/$id.json" ;;
      *) echo "$v" > "$dir/artifacts/$id.json" ;;
    esac
  done
}
scenario() { # nom issues runs-json résultat-json|"" [id=artefact]... → code
  local dir="$FIX/$1"; mkdir -p "$dir"
  echo "$2" > "$dir/issues.json"; echo "$3" > "$dir/runs.json"; : > "$dir/writes"; : > "$dir/calls"
  local res=""; if [[ -n "$4" ]]; then res="$dir/result.json"; echo "$4" > "$res"; fi
  shift 4; artefacts "$dir" "$@"
  FAKE_DIR="$dir" FAKE_WRITES="$dir/writes" bash "$SCRIPT" alert "$res" 2> "$dir/stderr"
  echo $? > "$dir/code"
}
appels() { grep -cxF -- "$2" "$FIX/$1/calls"; }

echo "alert"
scenario a1 "$NO_ISSUE" "$(runs 999:failure)" "$(ok_result)"
check "succès sans incident : aucune écriture" "0" "$(wc -l < "$FIX/a1/writes")"
check "succès sans incident : code" "0" "$(cat "$FIX/a1/code")"

scenario a2 "$NO_ISSUE" "$(runs 999:success 998:failure)" "$(ko_result ajout_panier)" "999=$(ok_result)" "998=$(ko_result gamme)"
check "1er échec (précédent réussi) : aucune alerte" "0" "$(wc -l < "$FIX/a2/writes")"
contient "1er échec : journalisé" "alerte au 2e" "$FIX/a2/stderr"

scenario a3 "$NO_ISSUE" "$(runs 999:failure 998:success)" "$(ko_result ajout_panier)" "999=$(ko_result ajout_panier)" "998=$(ok_result)"
check "2e échec consécutif : une issue créée" "1" "$(grep -c '^issue create' "$FIX/a3/writes")"
contient "titre : préfixe + étape" "--title 🔴 Parcours d'achat PROD en échec — étape « Ajout au panier »" "$FIX/a3/writes"
contient "assignée à l'owner (e-mail)" "--assignee ak125" "$FIX/a3/writes"
contient "corps : lien du passage courant" "/exemple/depot/actions/runs/1000" "$FIX/a3/body.md"
contient "corps : lien du passage précédent" "/exemple/depot/actions/runs/999" "$FIX/a3/body.md"
absent "corps : arobase neutralisée (aucune mention)" "@" "$FIX/a3/body.md"
absent "corps : pas d'accent grave de l'erreur brute" '`500`' "$FIX/a3/body.md"
contient "corps : tableau des étapes" "| ajout_panier | ⛔ | 15000 |" "$FIX/a3/body.md"

scenario a4 "$NO_ISSUE" "$(runs 999:cancelled 998:skipped 997:timed_out)" "$(ko_result panier)" "999=$(ok_result)" "998=$(ok_result)" "997=$(ko_result panier)"
check "annulés/sautés ignorés, précédent décisif timed_out : alerte" "1" "$(grep -c '^issue create' "$FIX/a4/writes")"
check "annulés/sautés : artefacts non téléchargés" "1" "$(appels a4 'run download')"

scenario a5 "$OPEN_ISSUE" "$(runs 999:failure)" "$(ko_result panier)"
check "incident déjà ouvert : une seule alerte par incident" "0" "$(wc -l < "$FIX/a5/writes")"

scenario a6 "$OPEN_ISSUE" "$(runs 999:failure)" "$(ok_result)"
contient "rétabli : commentaire sur l'incident du bot" "issue comment 42" "$FIX/a6/writes"
contient "rétabli : incident fermé" "issue close 42" "$FIX/a6/writes"
absent "issue humaine homonyme jamais touchée" " 43 " "$FIX/a6/writes"

scenario a7 "$NO_ISSUE" "$(runs 999:failure)" "" "999=$(ko_result panier)"
contient "résultat absent après un échec : alerte « sonde »" "étape « Exécution de la sonde (aucun résultat) »" "$FIX/a7/writes"

scenario a8 "$NO_ISSUE" "[]" "$(ko_result gamme)"
check "tout premier passage en échec : pas d'alerte" "0" "$(wc -l < "$FIX/a8/writes")"

for d in a1 a2 a3 a4 a5 a6 a7 a8; do absent "$d : aucune commande gh interdite" "INTERDIT" "$FIX/$d/writes"; done

echo "alert — appels gh : nouvelles tentatives bornées (mandat HT, rapport HI § 3)"
export FAKE_ERR_CMD="issue list" FAKE_ERR_TIMES=2
scenario h1 "$NO_ISSUE" "$(runs 999:failure)" "$(ok_result)"
check "5xx puis succès : code 0" "0" "$(cat "$FIX/h1/code")"
check "5xx puis succès : 3 appels « issue list » (2 en 504, 1 réussi)" "3" "$(appels h1 'issue list')"
contient "5xx puis succès : tentative journalisée" "erreur transitoire (tentative 1/3)" "$FIX/h1/stderr"
contient "5xx puis succès : erreur d'origine citée" "HTTP 504" "$FIX/h1/stderr"
contient "5xx puis succès : verdict normal ensuite" "passage réussi, aucun incident ouvert" "$FIX/h1/stderr"

export FAKE_ERR_TIMES=99
scenario h2 "$NO_ISSUE" "$(runs 999:failure)" "$(ko_result panier)" "999=$(ko_result panier)"
check "5xx persistant : code 4 (distinct d'un parcours en échec, qui sort 0)" "4" "$(cat "$FIX/h2/code")"
check "5xx persistant : 3 tentatives, pas plus" "3" "$(appels h2 'issue list')"
contient "5xx persistant : message explicite" "ÉCHEC de l'API GitHub sur « gh issue list »" "$FIX/h2/stderr"
check "5xx persistant : aucune écriture" "0" "$(wc -l < "$FIX/h2/writes")"

export FAKE_ERR_CMD="run list"
scenario h3 "$NO_ISSUE" "$(runs 999:failure)" "$(ko_result panier)" "999=$(ko_result panier)"
check "5xx persistant sur « run list » : code 4, aucune issue" "4 0" "$(cat "$FIX/h3/code") $(wc -l < "$FIX/h3/writes")"

export FAKE_ERR_CMD="run download"
scenario h4 "$NO_ISSUE" "$(runs 999:failure)" "$(ko_result panier)" "999=$(ko_result panier)"
check "5xx persistant sur l'artefact précédent : code 4, pas « inconnu »" "4 0" "$(cat "$FIX/h4/code") $(wc -l < "$FIX/h4/writes")"
absent "5xx sur l'artefact : pas traité comme inconnu" "résultat inconnu" "$FIX/h4/stderr"

export FAKE_ERR_CMD="issue create" FAKE_ERR_TIMES=1
scenario h5 "$NO_ISSUE" "$(runs 999:failure)" "$(ko_result panier)" "999=$(ko_result panier)"
check "5xx sur « issue create » : une seule tentative (anti-doublon), code 4" "4 1" "$(cat "$FIX/h5/code") $(appels h5 'issue create')"

export FAKE_ERR_CMD="issue list" FAKE_ERR_TIMES=1 FAKE_ERR_MSG="HTTP 403: Resource not accessible by integration"
scenario h6 "$NO_ISSUE" "$(runs 999:failure)" "$(ok_result)"
check "403 : erreur non transitoire, une seule tentative, code 4" "4 1" "$(cat "$FIX/h6/code") $(appels h6 'issue list')"
contient "403 : journalisée comme non transitoire" "erreur non transitoire" "$FIX/h6/stderr"
unset FAKE_ERR_CMD FAKE_ERR_TIMES FAKE_ERR_MSG

echo "alert — passage précédent jugé sur le résultat de son parcours (mandat HT, rapport HI § 3)"
scenario p1 "$NO_ISSUE" "$(runs 999:failure 998:success)" "$(ko_result panier)" "999=$(ok_result)" "998=$(ok_result)"
check "précédent rouge à l'alerte, parcours réussi : pas d'alerte" "0" "$(wc -l < "$FIX/p1/writes")"
contient "précédent rouge à l'alerte : 1er échec" "parcours réussi au passage 999" "$FIX/p1/stderr"

scenario p2 "$NO_ISSUE" "$(runs 999:failure 998:success)" "$(ko_result panier)" "999=$(ko_result panier)" "998=$(ok_result)"
check "précédent rouge, parcours en échec : alerte" "1" "$(grep -c '^issue create' "$FIX/p2/writes")"

scenario p3 "$NO_ISSUE" "$(runs 999:failure 998:success)" "$(ko_result panier)" "999=@installation" "998=$(ok_result)"
check "précédent rouge à l'installation, avant-dernier réussi : pas d'alerte" "0" "$(wc -l < "$FIX/p3/writes")"
contient "précédent rouge à l'installation : inconnu journalisé" "passage 999 : result.json absent ou illisible" "$FIX/p3/stderr"
contient "précédent rouge à l'installation : décision sur le passage d'avant" "parcours réussi au passage 998" "$FIX/p3/stderr"

scenario p4 "$NO_ISSUE" "$(runs 999:failure 998:failure)" "$(ko_result panier)" "999=@installation" "998=$(ko_result panier)"
check "précédent rouge à l'installation, avant-dernier en échec : alerte" "1" "$(grep -c '^issue create' "$FIX/p4/writes")"
contient "p4 : passage précédent = dernier parcours lu" "Passage précédent (parcours en échec) : https://github.com/exemple/depot/actions/runs/998" "$FIX/p4/body.md"
contient "p4 : passage inconnu cité" "sans résultat de parcours lisible (installation, artefact absent ou illisible) : https://github.com/exemple/depot/actions/runs/999" "$FIX/p4/body.md"

scenario p5 "$NO_ISSUE" "$(runs 999:success 998:failure)" "$(ko_result panier)" "999=@illisible" "998=$(ko_result gamme)"
check "précédent illisible (run vert) : pas pris pour un vert, alerte sur l'avant-dernier" "1" "$(grep -c '^issue create' "$FIX/p5/writes")"

scenario p6 "$NO_ISSUE" "$(runs 999:success 998:success)" "$(ko_result panier)" "999=@illisible" "998=$(ok_result)"
check "précédent illisible, avant-dernier réussi : pas d'alerte" "0" "$(wc -l < "$FIX/p6/writes")"

scenario p7 "$NO_ISSUE" "$(runs 999:failure 998:failure 997:success 996:failure 995:success)" "$(ko_result panier)" \
  "999=@installation" "998=@illisible" "997=@illisible" "996=@installation" "995=$(ok_result)"
check "aucun résultat lisible parmi 4 passages : alerte (sonde aveugle)" "1" "$(grep -c '^issue create' "$FIX/p7/writes")"
check "p7 : 4 artefacts lus au plus (PROBE_PREVIOUS_LOOKBACK)" "4" "$(appels p7 'run download')"
contient "p7 : corps explicite" "aucun des 4 passages précédents n'a de résultat de parcours lisible" "$FIX/p7/body.md"
absent "p7 : pas de « passage précédent » inventé" "Passage précédent (parcours" "$FIX/p7/body.md"

scenario p8 "$NO_ISSUE" "$(runs 999:failure 998:success)" "" "999=@installation" "998=$(ok_result)"
check "courant et précédent rouges à l'installation, avant réussi : pas d'alerte" "0" "$(wc -l < "$FIX/p8/writes")"

for d in h1 h2 h3 h4 h5 h6 p1 p2 p3 p4 p5 p6 p7 p8; do absent "$d : aucune commande gh interdite" "INTERDIT" "$FIX/$d/writes"; done

echo "report (parcours-achat.v1, lu par le rapport unique)"
# Contrôle d'entrée du rapport unique, lu dans le script du digest (mandat AM) pour que
# ce test échoue si l'un des deux côtés change de format.
DIGEST="$ICI/../../.github/scripts/morning-health-digest.sh"
PA_VALID=$(sed -n "/^PA_VALID='/,/'\$/p" "$DIGEST" 2>/dev/null | sed "1s/^PA_VALID='//; \$s/'\$//")
check "contrôle PA_VALID lu dans le digest" "1" "$([[ -n "$PA_VALID" ]] && echo 1 || echo 0)"
# Conclusion de l'étape du parcours pour un run, au format de l'API (relevé du run
# 48683681659, panne d'installation : étape « skipped »). Le nom est celui du workflow.
ETAPE="Parcours d'achat (PROD, sans payer)"
etape() { # scénario id conclusion
  mkdir -p "$FIX/$1/jobs"
  jq -n --arg n "$ETAPE" --arg c "$3" '{total_count:1,jobs:[{name:"Accueil → paiement (sans payer)",conclusion:"failure",steps:[
    {name:"Installer Playwright",conclusion:(if $c == "skipped" then "failure" else "success" end)},{name:$n,conclusion:$c}]}]}' > "$FIX/$1/jobs/$2.json"
}
# Ne pas écrire dans le résumé du job qui lance ce test.
unset GITHUB_STEP_SUMMARY
report() { # nom runs-json résultat-courant|"" [id=artefact]... → out.json, code
  local dir="$FIX/$1"; mkdir -p "$dir/artifacts"
  echo '[]' > "$dir/issues.json"; echo "$2" > "$dir/runs.json"; : > "$dir/writes"
  local res=""; if [[ -n "$3" ]]; then res="$dir/result.json"; echo "$3" > "$res"; fi
  shift 3
  artefacts "$dir" "$@"
  FAKE_DIR="$dir" FAKE_WRITES="$dir/writes" bash "$SCRIPT" report "$res" "$dir/out.json" 2> "$dir/stderr"
  echo $? > "$dir/code"
}
val() { jq -r "$2" "$FIX/$1/out.json" 2>/dev/null; }
valide() { jq -e "$PA_VALID" "$FIX/$1/out.json" >/dev/null 2>&1 && echo oui || echo non; }

# r1 : passage courant réussi ; 4 décisifs avant (dont 1 échec), 1 annulé ignoré, 1 artefact
# absent : sans verdict, il n'entre pas dans le taux, même si son run est vert (mandat IO).
report r1 "$(runs 1:success 2:success 3:failure 4:success 5:cancelled)" "$(ok_result)" \
  "1=$(ok_result)" "2=$(ok_result)" "3=$(ko_result ajout_panier)"
check "r1 : code 0" "0" "$(cat "$FIX/r1/code")"
check "r1 : accepté par le contrôle du digest" "oui" "$(valide r1)"
check "r1 : 3 parcours réussis sur 4 verdicts, annulé ignoré" "3/4" "$(val r1 '"\(.runs_ok)/\(.runs_total)"')"
check "r1 : disponibilité" "75" "$(val r1 .availability_pct)"
check "r1 : artefact manquant compté" "1" "$(val r1 .runs_without_detail)"
check "r1 : dernier passage réussi, 0 échec consécutif" "true 0" "$(val r1 '"\(.last_run.ok) \(.last_run.consecutive_failures)"')"
check "r1 : p50 accueil sur les étapes réussies (900,900,1000,900)" "900" "$(val r1 '.steps[] | select(.name=="accueil") | .p50_ms')"
check "r1 : max accueil" "1000" "$(val r1 '.steps[] | select(.name=="accueil") | .max_ms')"
check "r1 : 10 étapes, dans l'ordre du parcours" "accueil,vehicule,gamme,produit,ajout_panier,panier,commande,paiement,telephone,nettoyage" "$(val r1 '[.steps[].name] | join(",")')"
check "r1 : lien du passage courant" "https://github.com/exemple/depot/actions/runs/1000" "$(val r1 .last_run.url)"
absent "r1 : aucune écriture" "issue" "$FIX/r1/writes"
absent "r1 : aucun texte d'erreur publié" "contact" "$FIX/r1/out.json"

# r2 : 3e échec de suite (le dernier succès est le 3e passage précédent).
report r2 "$(runs 1:failure 2:timed_out 3:success)" "$(ko_result ajout_panier)"
check "r2 : accepté par le contrôle du digest" "oui" "$(valide r2)"
check "r2 : 3 échecs consécutifs, étape nommée" "false 3 ajout_panier" "$(val r2 '"\(.last_run.ok) \(.last_run.consecutive_failures) \(.last_run.failed_step)"')"
check "r2 : étape en échec ok=false" "false" "$(val r2 '.steps[] | select(.name=="ajout_panier") | .ok')"
check "r2 : étape non atteinte absente sans historique" "0" "$(val r2 '[.steps[] | select(.name=="paiement")] | length')"

# r3 : 1er échec après un succès → 1 (le digest n'alerte qu'à 2, décision 67).
report r3 "$(runs 1:success 2:failure)" "$(ko_result panier)"
check "r3 : 1 échec consécutif" "1" "$(val r3 .last_run.consecutive_failures)"

# r4 : résultat absent → échec de la sonde ; tout premier passage.
report r4 "[]" ""
check "r4 : accepté par le contrôle du digest" "oui" "$(valide r4)"
check "r4 : sonde en échec, aucun verdict : 0 %, jamais 100" "false sonde 0/0 0" "$(val r4 '"\(.last_run.ok) \(.last_run.failed_step) \(.runs_ok)/\(.runs_total) \(.availability_pct)"')"

# r5/r6 : « run list » du rapport en 504 (mandat HT).
export FAKE_ERR_CMD="run list" FAKE_ERR_TIMES=1
report r5 "$(runs 1:success)" "$(ok_result)" "1=$(ok_result)"
check "r5 : 504 puis succès, rapport écrit" "0 oui" "$(cat "$FIX/r5/code") $(valide r5)"
export FAKE_ERR_TIMES=99
report r6 "$(runs 1:success)" "$(ok_result)" "1=$(ok_result)"
check "r6 : 504 persistant, code 4" "4" "$(cat "$FIX/r6/code")"
contient "r6 : message explicite" "ÉCHEC de l'API GitHub sur « gh run list »" "$FIX/r6/stderr"
unset FAKE_ERR_CMD FAKE_ERR_TIMES

echo "report — taux sur le verdict du parcours, rechargements, installation (mandat IO)"
check "nom de l'étape du parcours : le même dans le workflow et dans le script" "1 1" \
  "$(grep -cF -- "- name: $ETAPE" "$ICI/../../.github/workflows/purchase-path-probe.yml") $(grep -cxF -- "JOURNEY_STEP=\"$ETAPE\"" "$SCRIPT")"
recharge() { jq -c '.version_reload = {step:"panier",error:"page.goto: net::ERR_ABORTED",reloaded_path:"/pieces/x.html"}'; }
compte() { val "$1" '"\(.runs_ok)/\(.runs_total) \(.availability_pct) recharge=\(.version_reloads) installation=\(.runs_install_failed) inconnu=\(.runs_without_detail)"'; }

# v1 : deux runs rouges pour une autre raison (alerte en 504) mais parcours réussis ; un run
# vert dont le parcours a échoué : seul le verdict compte (les couleurs donneraient 2/4).
report v1 "$(runs 1:failure 2:failure 3:success)" "$(ok_result)" "1=$(ok_result)" "2=$(ok_result)" "3=$(ko_result panier)"
check "v1 : verdict du parcours, pas couleur du run" "3/4 75 recharge=0 installation=0 inconnu=0" "$(compte v1)"

# v2 : rechargements comptés, réussis ou non après la reprise ; null et champ absent ignorés.
report v2 "$(runs 1:success 2:failure 3:success)" "$(ok_result | recharge)" \
  "1=$(ok_result | recharge)" "2=$(ko_result panier | recharge)" "3=$(ok_result | jq -c '.version_reload = null')"
check "v2 : 3 rechargements affichés, un panier en échec après reprise reste un échec" "3/4 75 recharge=3 installation=0 inconnu=0" "$(compte v2)"

# v3 : 1 = panne d'installation ; 2 = parcours lancé, aucun résultat écrit ; 3 = résultat
# tronqué ; 4 = étapes illisibles (404). Seul 1 est une panne d'installation.
etape v3 1 skipped; etape v3 2 failure; etape v3 3 failure
report v3 "$(runs 1:failure 2:failure 3:failure 4:failure 5:success)" "$(ok_result)" \
  "1=@installation" "2=@installation" "3=@illisible" "5=$(ok_result)"
check "v3 : panne d'installation à part, le reste inconnu, hors du taux" "2/2 100 recharge=0 installation=1 inconnu=3" "$(compte v3)"
check "v3 : accepté par le contrôle du digest" "oui" "$(valide v3)"

# v4 : le passage courant lui-même en panne d'installation ; échecs consécutifs inchangés
# (couleur des runs), donc alerte du rapport unique inchangée.
etape v4 1000 skipped
report v4 "$(runs 1:failure 2:success)" "" "1=$(ko_result panier)" "2=$(ok_result)"
check "v4 : courant en panne d'installation" "1/2 50 recharge=0 installation=1 inconnu=0" "$(compte v4)"
check "v4 : dernier passage et échecs consécutifs inchangés" "false sonde 2" "$(val v4 '"\(.last_run.ok) \(.last_run.failed_step) \(.last_run.consecutive_failures)"')"

# v5 : résumé du run.
export GITHUB_STEP_SUMMARY="$FIX/resume.md"
etape v5 1 skipped
report v5 "$(runs 1:failure 2:success)" "$(ok_result | recharge)" "1=@installation" "2=$(ok_result)"
unset GITHUB_STEP_SUMMARY
contient "v5 : résumé, disponibilité" "Disponibilité : 100 % (2/2 parcours réussis)" "$FIX/resume.md"
contient "v5 : résumé, nombre de rechargements" "Rechargements de version repris au panier : 1" "$FIX/resume.md"
contient "v5 : résumé, pannes d'installation" "hors disponibilité) : 1" "$FIX/resume.md"

for d in r1 r2 r3 r4 r5 r6 v1 v2 v3 v4 v5; do absent "$d : aucune commande gh interdite" "INTERDIT" "$FIX/$d/writes"; done

echo "report — volume (mandat EY : aucune donnée de taille variable en argument de jq)"
# Résultat au format d'un artefact réel (indenté, libellés, requêtes bloquées) : ~2,9 Ko
# par défaut, comme les ~2,4 Ko observés le 26 nov. 2026. $1 graine, $2 étape en échec
# ("" = réussi), $3 longueur du jeton de chaque requête bloquée (défaut 43).
realiste() {
  jq -n --argjson g "$1" --arg ko "${2:-}" --argjson pad "${3:-43}" '
    [["accueil","Page d accueil"],["vehicule","Choix du véhicule"],["gamme","Page gamme × véhicule"],
     ["produit","Fiche produit"],["ajout_panier","Ajout au panier"],["panier","Page panier"],
     ["commande","Page commande (livraison)"],["paiement","Section paiement (sans payer)"]] as $parcours
    | ([$parcours[][0]] | index($ko)) as $i
    | (if $i == null then $parcours else $parcours[0:($i + 1)] end) + [["nettoyage","Nettoyage panier et session"]]
    | to_entries
    | map({step: .value[0], label: .value[1], ok: (.value[0] != $ko), ms: (300 + ((.key * 37 + $g * 13) % 4000))}) as $steps
    | {schema: "purchase-path-probe/v1", started_at: "2026-11-25T06:25:56.444Z", finished_at: "2026-11-25T06:26:09.278Z",
       origin: "https://www.exemple.test", user_agent_token: "AutoMecanik-PurchaseProbe-bot/1.0",
       ok: ($ko == ""), failed_step: (if $ko == "" then null else $ko end),
       failed_label: (if $ko == "" then null else "étape" end), failure: (if $ko == "" then null else "délai dépassé" end),
       steps: $steps, total_ms: ([$steps[].ms] | add),
       blocked_writes: [range(8) as $k | {request: ("POST /cdn-cgi/challenge-platform/h/g/precursor/0:" + ("x" * $pad) + "/\($g)-\($k)"), count: 1}],
       bypass_header_leaks: []}'
}
volume() { # nom N échecs-récents octets-par-requête-bloquée → N passages précédents, tous détaillés
  local dir="$FIX/$1" n="$2" ko="$3" pad="$4" i; mkdir -p "$dir/artifacts"
  jq -n --argjson n "$n" --argjson ko "$ko" '[{databaseId: 100000, status: "in_progress", conclusion: "", createdAt: "2026-11-26T06:25:00Z"}]
    + [range(1; $n + 1) | {databaseId: ., status: "completed", conclusion: (if . <= $ko then "failure" else "success" end),
       createdAt: (1795674300 - . * 900 | todate)}]' > "$dir/runs.json"
  for ((i = 1; i <= n; i++)); do
    if ((i <= ko)); then realiste "$i" panier "$pad"; else realiste "$i" "" "$pad"; fi > "$dir/artifacts/$i.json"
  done
  echo '[]' > "$dir/issues.json"; : > "$dir/writes"
  if ((ko > 0)); then realiste 0 panier "$pad"; else realiste 0 "" "$pad"; fi > "$dir/result.json"
  FAKE_DIR="$dir" FAKE_WRITES="$dir/writes" GITHUB_RUN_ID=100000 bash "$SCRIPT" report "$dir/result.json" "$dir/out.json" 2> "$dir/stderr"
  echo $? > "$dir/code"
  # Volume des passages précédents tel que le script les agrège (tableau indenté).
  cat "$dir"/artifacts/*.json | jq -s . | wc -c > "$dir/octets"
}
# MAX_ARG_STRLEN (noyau Linux) : 131 072 octets par argument ; ARG_MAX courant : 2 Mio.
volume v96 96 0 43
check "v96 : passages précédents au-delà d'un argument (128 Kio)" "1" "$(($(cat "$FIX/v96/octets") > 131072))"
check "v96 : code 0" "0" "$(cat "$FIX/v96/code")"
absent "v96 : pas de « Argument list too long »" "Argument list too long" "$FIX/v96/stderr"
check "v96 : accepté par le contrôle du digest" "oui" "$(valide v96)"
check "v96 : 97/97, 100 %, tous détaillés" "97/97 100 0" "$(val v96 '"\(.runs_ok)/\(.runs_total) \(.availability_pct) \(.runs_without_detail)"')"
check "v96 : max accueil sur les 97 passages" "$(cat "$FIX/v96/artifacts/"*.json "$FIX/v96/result.json" | jq -s '[.[].steps[] | select(.step == "accueil") | .ms] | max')" \
  "$(val v96 '.steps[] | select(.name=="accueil") | .max_ms')"
check "v96 : dernier passage réussi" "true 0" "$(val v96 '"\(.last_run.ok) \(.last_run.consecutive_failures)"')"

volume v200 200 2 2000
check "v200 : passages précédents au-delà de 2 Mio (ARG_MAX)" "1" "$(($(cat "$FIX/v200/octets") > 2097152))"
check "v200 : code 0" "0" "$(cat "$FIX/v200/code")"
absent "v200 : pas de « Argument list too long »" "Argument list too long" "$FIX/v200/stderr"
check "v200 : accepté par le contrôle du digest" "oui" "$(valide v200)"
check "v200 : 198/201, 98.5 %, tous détaillés" "198/201 98.5 0" "$(val v200 '"\(.runs_ok)/\(.runs_total) \(.availability_pct) \(.runs_without_detail)"')"
check "v200 : 3 échecs consécutifs, étape nommée" "false 3 panier" "$(val v200 '"\(.last_run.ok) \(.last_run.consecutive_failures) \(.last_run.failed_step)"')"

# g1 : sortie complète sur un petit jeu d'entrées ; generated_at (heure du passage) seul
# exclu. Temps par étape identiques à ceux du script d'origine (1d15ecf1ba51, mandat EY) ;
# taux sur les 4 verdicts et compteurs du mandat IO.
report g1 "$(runs 1:success 2:failure 3:timed_out 4:cancelled 5:success)" "$(realiste 0 panier)" \
  "1=$(realiste 1)" "2=$(realiste 2 ajout_panier)" "5=$(realiste 5)"
G1_ATTENDU=$(cat <<'JSON'
{
  "availability_pct": 50,
  "last_run": {
    "at": "2026-11-25T06:26:09.278Z",
    "consecutive_failures": 1,
    "failed_step": "panier",
    "ok": false,
    "url": "https://github.com/exemple/depot/actions/runs/1000"
  },
  "runs_expected": 96,
  "runs_install_failed": 0,
  "runs_ok": 2,
  "runs_total": 4,
  "runs_without_detail": 1,
  "schema": "parcours-achat.v1",
  "steps": [
    {
      "last_ms": 300,
      "max_ms": 365,
      "name": "accueil",
      "ok": true,
      "p50_ms": 313,
      "p95_ms": 365
    },
    {
      "last_ms": 337,
      "max_ms": 402,
      "name": "vehicule",
      "ok": true,
      "p50_ms": 350,
      "p95_ms": 402
    },
    {
      "last_ms": 374,
      "max_ms": 439,
      "name": "gamme",
      "ok": true,
      "p50_ms": 387,
      "p95_ms": 439
    },
    {
      "last_ms": 411,
      "max_ms": 476,
      "name": "produit",
      "ok": true,
      "p50_ms": 424,
      "p95_ms": 476
    },
    {
      "last_ms": 448,
      "max_ms": 513,
      "name": "ajout_panier",
      "ok": true,
      "p50_ms": 461,
      "p95_ms": 513
    },
    {
      "last_ms": 485,
      "max_ms": 550,
      "name": "panier",
      "ok": false,
      "p50_ms": 498,
      "p95_ms": 550
    },
    {
      "last_ms": null,
      "max_ms": 587,
      "name": "commande",
      "ok": false,
      "p50_ms": 535,
      "p95_ms": 587
    },
    {
      "last_ms": null,
      "max_ms": 624,
      "name": "paiement",
      "ok": false,
      "p50_ms": 572,
      "p95_ms": 624
    },
    {
      "last_ms": 522,
      "max_ms": 661,
      "name": "nettoyage",
      "ok": true,
      "p50_ms": 522,
      "p95_ms": 661
    }
  ],
  "version_reloads": 0,
  "window_hours": 24
}
JSON
)
check "g1 : code 0" "0" "$(cat "$FIX/g1/code")"
check "g1 : parcours-achat.v1 complet, champ pour champ" "$(jq -cS . <<<"$G1_ATTENDU")" \
  "$(jq -cS 'del(.generated_at)' "$FIX/g1/out.json" 2>/dev/null)"

for d in v96 v200 g1; do absent "$d : aucune commande gh interdite" "INTERDIT" "$FIX/$d/writes"; done

[[ $FAIL -eq 0 ]] && echo "OK — tous les cas passent" || echo "ÉCHEC"
exit "$FAIL"
