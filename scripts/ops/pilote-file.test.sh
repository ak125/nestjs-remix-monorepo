#!/usr/bin/env bash
# Test de pilote-file.sh sur FIXTURES (jamais le dépôt réel) : constats, filtrage des propositions,
# bornage et dédoublonnage des commentaires, reprise de la section, cumul du coût, mode à blanc.
# `gh` est remplacé par un faux qui ne sait que lire (corps d'issue, listes, contenu d'un fichier) ;
# toute autre commande gh fait échouer le test (preuve que --a-blanc n'écrit rien).
# Le contrôle du producteur demande ast-grep à la version épinglée de package.json dans PATH
# (en local : PATH="<racine>/node_modules/.bin:$PATH" bash scripts/ops/pilote-file.test.sh).
set -uo pipefail

ICI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FIX="$(mktemp -d "${TMPDIR:-/tmp}/pilote-file-test.XXXXXX")"
trap 'rm -rf "$FIX"' EXIT
FAIL=0
check() { if [[ "$2" == "$3" ]]; then echo "  ok    — $1 ($3)"; else echo "  ÉCHEC — $1 : attendu « $2 », obtenu « $3 »"; FAIL=1; fi; }

mkdir -p "$FIX/bin"
cat > "$FIX/bin/gh" <<'SH'
#!/usr/bin/env bash
if [[ "$1 $2" == "issue view" ]]; then cat "$FAKE_BODY"; exit $?; fi
if [[ "$1 $2" == "issue list" ]]; then cat "$FAKE_ISSUES"; exit 0; fi
if [[ "$1 $2" == "pr list" ]]; then cat "$FAKE_PRS"; exit 0; fi
if [[ "$1" == "api" && "$2" == repos/*/contents/*/department-kpi.rules.ts\?* ]]; then cat "$FAKE_SOURCE_REGLES"; exit $?; fi
if [[ "$1" == "api" && "$2" == repos/*/contents/*/command-center-kpi.service.ts\?* ]]; then cat "$FAKE_SOURCE_KPI"; exit $?; fi
echo "faux gh : commande interdite dans le test : $*" >&2; echo "$*" >> "$FAKE_LOG"; exit 99
SH
chmod +x "$FIX/bin/gh"
export PATH="$FIX/bin:$PATH" REPO="exemple/depot" FAKE_LOG="$FIX/gh.log" FAKE_BODY="$FIX/corps.md"
: > "$FAKE_LOG"

TITRE="Pilotage de la file (pilote-file, ADR-128 D6)"
cat > "$FIX/issues.json" <<JSON
[
 {"number":1,"title":"$TITRE","labels":[],"createdAt":"2026-11-01T00:00:00Z","updatedAt":"2026-11-15T06:00:00Z","author":{"login":"app/github-actions","is_bot":true},"comments":[]},
 {"number":10,"title":"Fix: SEO sitemap","labels":[],"createdAt":"2026-11-14T00:00:00Z","updatedAt":"2026-11-14T00:00:00Z","author":{"login":"a","is_bot":false},"comments":[]},
 {"number":11,"title":"fix   seo sitemap","labels":[{"name":"dept:07-seo"}],"createdAt":"2026-11-14T00:00:00Z","updatedAt":"2026-11-14T00:00:00Z","author":{"login":"a","is_bot":false},"comments":[]},
 {"number":12,"title":"Deux départements","labels":[{"name":"dept:07-seo"},{"name":"dept:21-runtime"}],"createdAt":"2026-11-14T00:00:00Z","updatedAt":"2026-11-14T00:00:00Z","author":{"login":"a","is_bot":false},"comments":[]},
 {"number":13,"title":"Bloquée","labels":[{"name":"dept:21-runtime"},{"name":"statut:bloqué"}],"createdAt":"2026-11-14T00:00:00Z","updatedAt":"2026-11-14T00:00:00Z","author":{"login":"a","is_bot":false},"comments":[]},
 {"number":14,"title":"Ancienne, relancée par le pilote seul","labels":[{"name":"dept:22-data"}],"createdAt":"2026-10-01T00:00:00Z","updatedAt":"2026-11-15T05:00:30Z","author":{"login":"a","is_bot":false},"comments":[{"author":{"login":"github-actions"},"body":"<!-- pilote-file:sans_mouvement -->\nx","createdAt":"2026-11-15T05:00:00Z"}]},
 {"number":15,"title":"Ancienne mais commentée par un humain hier","labels":[{"name":"dept:22-data"}],"createdAt":"2026-10-01T00:00:00Z","updatedAt":"2026-11-14T12:00:00Z","author":{"login":"a","is_bot":false},"comments":[{"author":{"login":"h"},"body":"avance","createdAt":"2026-11-14T12:00:00Z"}]},
 {"number":16,"title":"Sans département déjà commentée","labels":[],"createdAt":"2026-11-14T00:00:00Z","updatedAt":"2026-11-14T00:00:00Z","author":{"login":"a","is_bot":false},"comments":[{"author":{"login":"github-actions"},"body":"<!-- pilote-file:sans_departement -->\nx","createdAt":"2026-11-14T00:00:00Z"}]}
]
JSON
cat > "$FIX/prs.json" <<'JSON'
[
 {"number":100,"title":"a","body":"Refs #10","author":{"login":"a"},"isDraft":false},
 {"number":101,"title":"b","body":"Closes https://github.com/exemple/depot/issues/11","author":{"login":"a"},"isDraft":false},
 {"number":102,"title":"c","body":"Aucun rattachement, voir PR 100","author":{"login":"app/dependabot"},"isDraft":true},
 {"number":103,"title":"d","body":null,"author":{"login":"a"},"isDraft":false}
]
JSON

echo "== constats =="
D="$FIX/run1"; mkdir -p "$D/brut"; cp "$FIX/issues.json" "$D/brut/issues.json"
jq -n --slurpfile i "$FIX/issues.json" --slurpfile p "$FIX/prs.json" --arg t "$TITRE" \
  '{issues:$i[0], prs:$p[0], maintenant:"2026-11-15T06:00:00Z", jours_sans_mouvement:7, titre_pilote:$t}' \
  | jq -f "$ICI/pilote-file.constats.jq" > "$D/etat.json"
E="$D/etat.json"
check "issue de pilotage reconnue" "1" "$(jq -c .pilote_issue "$E")"
check "issue de pilotage exclue de la file" "7" "$(jq -c .compteurs.issues_ouvertes "$E")"
check "sans département" "[10,16]" "$(jq -c .constats.sans_departement "$E")"
check "plusieurs départements" "[12]" "$(jq -c '[.constats.departement_multiple[].issue]' "$E")"
check "bloquées" "[13]" "$(jq -c .constats.bloquees "$E")"
check "sans mouvement (le commentaire du pilote ne compte pas)" "[14]" "$(jq -c '[.constats.sans_mouvement[].issue]' "$E")"
check "titres identiques après normalisation" "[[10,11]]" "$(jq -c .constats.doublons_titre "$E")"
check "PR sans issue" "[102,103]" "$(jq -c '[.constats.prs_sans_issue[].pr]' "$E")"
check "mandats expirés non couverts" "false" "$(jq -c .constats.mandats_expires.couvert "$E")"

DEPTS='[{"label":"dept:07-seo","intitule":"SEO"},{"label":"dept:21-runtime","intitule":"Runtime"},{"label":"dept:22-data","intitule":"Data"}]'
jq --argjson d "$DEPTS" '. + {pilote_issue: null, empreinte: ("a" * 64), nouveau: true, departements: $d}' "$E" > "$E.tmp" && mv "$E.tmp" "$E"

echo "== publier --a-blanc, première exécution =="
cat > "$D/propositions.json" <<'JSON'
{"recapitulatif":"File chargée ; demander à @owner l'arbitrage.","propositions":[
 {"issue":10,"type":"sans_departement","proposition":"Le titre parle du sitemap, ping @quelquun.","departement_suggere":"dept:07-seo"},
 {"issue":16,"type":"sans_departement","proposition":"déjà commentée","departement_suggere":"dept:07-seo"},
 {"issue":11,"type":"doublon","proposition":"Même objet que 10.","doublon_de":10},
 {"issue":12,"type":"departement_multiple","proposition":"Garder runtime.","departement_suggere":"dept:21-runtime"},
 {"issue":13,"type":"blocage","proposition":"Demander la cause."},
 {"issue":14,"type":"sans_mouvement","proposition":"Relancer."},
 {"issue":999,"type":"sans_departement","proposition":"issue inventée"},
 {"issue":11,"type":"sans_departement","proposition":"11 a déjà un département"},
 {"issue":10,"type":"doublon","proposition":"doublon de soi","doublon_de":10},
 {"issue":13,"type":"blocage","proposition":"label inconnu","departement_suggere":"dept:99-inexistant"}
]}
JSON
jq -n '{jour:"2026-11-15",run_id:"1",sessions_ouvertes:1,modele:"m",cli_version:"v",total_cost_usd:0.25,
        usage:{input_tokens:1000,output_tokens:200,cache_creation_input_tokens:10,cache_read_input_tokens:5},erreur:null}' > "$D/cout.json"
: > "$FAKE_BODY"
PILOTE_MAX_COMMENTAIRES=3 bash "$ICI/pilote-file.sh" publier --sortie "$D" --a-blanc > "$D/sortie.txt"
check "retenues" "6" "$(jq '.retenues | length' "$D/propositions-retenues.json")"
check "écartées (inventée, hors constat, doublon de soi, label inconnu)" "4" "$(jq '.rejetees | length' "$D/propositions-retenues.json")"
check "commentaires bornés à 3, la 16 déjà commentée sautée" "10,11,12" "$(jq -r .issue "$D/commentaires.jsonl" | paste -sd,)"
check "mention @ neutralisée dans les commentaires" "0" "$(jq -r .corps "$D/commentaires.jsonl" | grep -cP '@(?!\x{200B})' || true)"
check "mention @ neutralisée dans le corps" "0" "$(grep -cP '@(?!\x{200B})' "$D/corps.md" || true)"
check "aucun lien #N actif dans le corps" "0" "$(grep -cP '(?<!`)#[0-9]+' "$D/corps.md" || true)"
check "empreinte inscrite" "1" "$(grep -c 'pilote-file:empreinte:aaaa' "$D/corps.md")"
check "ligne de coût du jour" '{"jour":"2026-11-15","executions":1,"sessions":1,"usd":0.25}' \
  "$(jq -c '.[0] | {jour,executions,sessions,usd}' "$D/cout-jours.json")"
check "aucune écriture GitHub en à blanc" "0" "$(wc -l < "$FAKE_LOG")"

echo "== deuxième exécution sans session : section reprise, coût cumulé =="
D2="$FIX/run2"; mkdir -p "$D2/brut"; cp "$FIX/issues.json" "$D2/brut/issues.json"
jq '.pilote_issue = 1 | .nouveau = false' "$E" > "$D2/etat.json"
jq -n '{jour:"2026-11-15",run_id:"2",sessions_ouvertes:0,modele:"m",cli_version:"v",total_cost_usd:0,
        usage:{input_tokens:0,output_tokens:0,cache_creation_input_tokens:0,cache_read_input_tokens:0},erreur:null}' > "$D2/cout.json"
cp "$D/corps.md" "$FAKE_BODY"
bash "$ICI/pilote-file.sh" publier --sortie "$D2" --a-blanc > "$D2/sortie.txt"
check "section de propositions reprise" "$(sed -n '/propositions:debut/,/propositions:fin/p' "$D/corps.md" | md5sum)" \
  "$(sed -n '/propositions:debut/,/propositions:fin/p' "$D2/corps.md" | md5sum)"
check "coût cumulé sur le jour" '{"executions":2,"sessions":1,"usd":0.25,"input_tokens":1000}' \
  "$(jq -c '.[-1] | {executions,sessions,usd,input_tokens}' "$D2/cout-jours.json")"
check "aucun commentaire sans session" "0" "$(wc -l < "$D2/commentaires.jsonl")"
check "aucune écriture GitHub en à blanc" "0" "$(wc -l < "$FAKE_LOG")"

export FAKE_ISSUES="$FIX/issues.json" FAKE_PRS="$FIX/prs.json" FAKE_SOURCE_KPI="$FIX/source-kpi.ts" \
       FAKE_SOURCE_REGLES="$FIX/regles-neutres.ts"
echo 'export const neutre = 1;' > "$FAKE_SOURCE_REGLES"
echo "const k = { id: 'useful_capabilities_not_complexity' };" > "$FAKE_SOURCE_KPI"
echo "== session : rien de nouveau ⇒ aucune session, coût nul =="
D3="$FIX/run3"; mkdir -p "$D3/brut"; bash "$ICI/pilote-file.sh" controle --sortie "$D3" > /dev/null || exit 1
jq '.nouveau=false | .empreinte_precedente=.empreinte' "$D3/etat.json" > "$D3/idem"
mv "$D3/idem" "$D3/etat.json"
env -u ANTHROPIC_API_KEY -u CLAUDE_CODE_OAUTH_TOKEN bash "$ICI/pilote-file.sh" session --sortie "$D3" > /dev/null
check "sessions ouvertes" "0" "$(jq .sessions_ouvertes "$D3/cout.json")"
echo "== session : nouveau sans secret ⇒ échec visible =="
jq '.nouveau = true | .empreinte_precedente=null' "$D3/etat.json" > "$D3/tmp" && mv "$D3/tmp" "$D3/etat.json"
rc=0; env -u ANTHROPIC_API_KEY -u CLAUDE_CODE_OAUTH_TOKEN bash "$ICI/pilote-file.sh" session --sortie "$D3" > /dev/null 2>&1 || rc=$?
check "code de sortie non nul" "1" "$rc"
check "erreur tracée dans cout.json" "secret CLAUDE_CODE_OAUTH_TOKEN (ou ANTHROPIC_API_KEY) absent" "$(jq -r .erreur "$D3/cout.json")"
jq '.empreinte_precedente = ("b" * 64)' "$D3/etat.json" > "$D3/etat.tmp" && mv "$D3/etat.tmp" "$D3/etat.json"
bash "$ICI/pilote-file.sh" publier --sortie "$D3" --a-blanc > /dev/null
check "échec ⇒ empreinte précédente gardée (retente au tour suivant)" "1" "$(grep -c 'pilote-file:empreinte:bbbb' "$D3/corps.md")"
check "échec affiché dans le corps" "1" "$(grep -c 'session Claude : échec' "$D3/corps.md")"

echo "== session : un seul secret transmis à la CLI, environnement vidé =="
mkdir -p "$FIX/npx"
cat > "$FIX/npx/npx" <<'SH'
#!/usr/bin/env bash
env | cut -d= -f1 | grep -E 'TOKEN|KEY' | sort | tr '\n' ' ' >&2   # capturé dans session.stderr
cat > /dev/null
dir="$(dirname "$0")"
echo appel >> "$dir/appels"
while (( $# )); do
  if [[ "$1" == --max-budget-usd ]]; then echo "$2" > "$dir/budget"; break; fi
  shift
done
if [[ -e "$dir/echec" ]]; then
  echo '{"is_error":true,"subtype":"test","total_cost_usd":0.17,"usage":{"input_tokens":12}}'
  exit 1
fi
echo '{"type":"result","subtype":"success","is_error":false,"structured_output":{"propositions":[{"issue":10,"type":"sans_departement","proposition":"SEO"}]},"total_cost_usd":0.1,"usage":{"input_tokens":10,"output_tokens":5}}'
SH
chmod +x "$FIX/npx/npx"
D4="$FIX/run4"; mkdir -p "$D4"; cp "$D3/etat.json" "$D4/etat.json"
PATH="$FIX/npx:$PATH" CLAUDE_CODE_OAUTH_TOKEN=jeton-factice ANTHROPIC_API_KEY=cle-factice GH_TOKEN=gh-factice \
  bash "$ICI/pilote-file.sh" session --sortie "$D4" > /dev/null
check "jeton d'abonnement préféré, seul transmis" "CLAUDE_CODE_OAUTH_TOKEN " "$(cat "$D4/session.stderr")"
check "mode tracé dans cout.json" "abonnement" "$(jq -r .authentification "$D4/cout.json")"
PATH="$FIX/npx:$PATH" ANTHROPIC_API_KEY=cle-factice GH_TOKEN=gh-factice \
  env -u CLAUDE_CODE_OAUTH_TOKEN bash "$ICI/pilote-file.sh" session --sortie "$D4" > /dev/null
check "clé API seule transmise à défaut" "ANTHROPIC_API_KEY " "$(cat "$D4/session.stderr")"
check "mode tracé dans cout.json" "cle-api" "$(jq -r .authentification "$D4/cout.json")"
check "aucune valeur de secret dans la sortie" "0" "$(grep -rlE 'jeton-factice|cle-factice' "$D4" | wc -l)"

echo "== controle : producteur du KPI du rôle 23 (ADR-128 D2) =="
D5="$FIX/run5"; mkdir -p "$D5"; : > "$FAKE_BODY"; : > "$FAKE_LOG"
echo 'const k = { pages_generating_atc: 1, metric_reliability: 2 };' > "$FAKE_SOURCE_KPI"
# Même chaîne que la routine. Le faux npx compte même les tentatives en échec.
export PATH="$FIX/npx:$PATH" CLAUDE_CODE_OAUTH_TOKEN=jeton-factice
unset ANTHROPIC_API_KEY
: > "$FIX/npx/appels"
routine="$ICI/pilote-file.sh"
appel() { wc -l < "$FIX/npx/appels"; }
tour() {
  local d="$1" rc=0
  bash "$routine" controle --sortie "$d" > /dev/null || exit 1
  bash "$routine" session --sortie "$d" > "$d/session.log" 2>&1 || rc=$?
  check "code de session ${d##*/}" "${2:-0}" "$rc"
  bash "$routine" publier --sortie "$d" --a-blanc > /dev/null || exit 1
  cp "$d/corps.md" "$FAKE_BODY"
}
marque() { grep -o 'pilote-file:empreinte:[0-9a-f]\{64\}' "$FAKE_BODY" | cut -d: -f3; }
tour "$D5"
initial="$(jq -r .empreinte "$D5/etat.json")"
check "KPI lu dans la carte" "useful_capabilities_not_complexity" "$(jq -r .kpi.id "$D5/etat.json")"
check "absence confirmée, aucune suspension ni erreur" '["absent",1,null,null]' \
  "$(jq -cs '[.[0].kpi.producteur,.[1].sessions_ouvertes,.[1].suspension,.[1].erreur]' "$D5/etat.json" "$D5/cout.json")"
check "appel unique" 1 "$(appel)"
check "budget transmis sans modification" 1 "$(cat "$FIX/npx/budget")"
rc=0
FAKE_BODY="$FIX/introuvable" bash "$routine" controle --sortie "$FIX/historique" > /dev/null 2>&1 || rc=$?
check "lecture impossible de l’historique ⇒ arrêt" 1 "$rc"
mkdir -p "$FIX/sans-auth"
cp "$D5/etat.json" "$FIX/sans-auth/"
rc=0
env -u ANTHROPIC_API_KEY -u CLAUDE_CODE_OAUTH_TOKEN bash "$routine" session --sortie "$FIX/sans-auth" >/dev/null 2>&1 || rc=$?
check "avertissement sans identifiant ⇒ vraie erreur, aucun appel" "1 1" "$rc $(appel)"
# La publication précédente reste la référence du deuxième passage.
check "avertissement dans le corps" 1 "$(grep -c 'KPI du département 23 indisponible' "$FAKE_BODY")"
check "exécution affichée sans suspension" 1 "$(grep -c 'session Claude : ouverte' "$FAKE_BODY")"
check "empreinte après réussite" "$initial" "$(marque)"
check "information sans fausse suspension" null "$(jq -r .suspension "$D5/cout.json")"
check "une proposition" 1 "$(wc -l < "$D5/commentaires.jsonl")"
tour "$FIX/identique"
check "file identique, aucun appel supplémentaire" 1 "$(appel)"
check "empreinte inchangée" "$initial" "$(marque)"
check "aucun commentaire rejoué" 0 "$(wc -l < "$FIX/identique/commentaires.jsonl")"
check "pas de faux succès" 1 "$(grep -c 'non ouverte (rien de nouveau)' "$FAKE_BODY")"

jq '.[1].comments += [{body:"<!-- pilote-file:sans_departement -->",author:{login:"github-actions"},createdAt:"2026-11-15T08:00:00Z"}]
  | .[2].title = "Nouveau sujet"' "$FIX/issues.json" > "$FIX/modifie.json"
export FAKE_ISSUES="$FIX/modifie.json"
tour "$FIX/nouveau"
check "changement réel" 2 "$(appel)"
check "aucune répétition du commentaire" 0 "$(wc -l < "$FIX/nouveau/commentaires.jsonl")"
precedente="$(marque)"
check "nouvelle empreinte distincte" true "$(jq --arg i "$initial" '.nouveau and .empreinte != $i' "$FIX/nouveau/etat.json")"
echo '// useful_capabilities_not_complexity' > "$FAKE_SOURCE_KPI"
export FAKE_ISSUES="$FIX/issues.json"
touch "$FIX/npx/echec"
tour "$FIX/echec" 1
check "échec CLI visible et coût conservé" '[1,0.17,12,true,true]' "$(jq -c '[.sessions_ouvertes,.total_cost_usd,.usage.input_tokens,(.erreur!=null),(.avertissement!=null)]' "$FIX/echec/cout.json")"
check "motif d’échec visible" 1 "$(grep -c 'session Claude : échec' "$FAKE_BODY")"
check "ancienne empreinte après échec" "$precedente" "$(marque)"
rm "$FIX/npx/echec"
tour "$FIX/reprise"
check "reprise après échec" 4 "$(appel)"
check "retour à la première empreinte" "$initial" "$(marque)"

for champ in 'del(.kpi.producteur)' '.kpi.producteur=null' '.kpi.producteur="inconnu"' '.kpi.id+="x"' \
  'del(.kpi.source)' '.kpi.departement="22"' '.nouveau=null' '.empreinte="invalide"' 'del(.file)' 'del(.kpi.id)'; do
  d="$(mktemp -d "$FIX/invalide.XXXXXX")"
  jq "$champ" "$D5/etat.json" > "$d/etat.json"
  rc=0; bash "$routine" session --sortie "$d" > "$d/log" 2>&1 || rc=$?
  check "refus $champ" "1 état du contrôle invalide" "$rc $(jq -r .erreur "$d/cout.json")"
done
rc=0; PILOTE_DEPARTEMENT=22 bash "$routine" session --sortie "$FIX/sans-auth" > /dev/null 2>&1 || rc=$?
check "département changé après contrôle ⇒ arrêt" 1 "$rc"
check "états invalides sans appel" 4 "$(appel)"

# Cartes de test seulement, sans écriture dans le dépôt.
racine="$FIX/copie"; carte=.spec/00-canon/ai-registry/agent-operating-map.yaml
mkdir -p "$racine/scripts/ops" "$racine/$(dirname "$carte")"
cp "$ICI"/pilote-file.{sh,*.jq,*.yml,*.json,*.md} "$racine/scripts/ops/"
cp "$ICI/../../package.json" "$racine/"
routine="$racine/scripts/ops/pilote-file.sh"
: > "$FAKE_BODY"
echo 'departments: []' > "$racine/$carte"
rc=0; bash "$routine" controle --sortie "$FIX/carte" >/dev/null 2>&1 || rc=$?
check "carte invalide ⇒ arrêt" 1 "$rc"
rc=0
bash "$routine" session --sortie "$FIX/invalide-carte" >/dev/null 2>&1 || rc=$?
check "état manquant ⇒ arrêt" 1 "$rc"
rc=0; bash "$routine" session --sortie "$FIX/sans-auth" >/dev/null 2>&1 || rc=$?
check "carte devenue invalide en session ⇒ arrêt" 1 "$rc"
for dep in 22 23; do
  sed -e 's/kpi_primary: metric_reliability$/kpi_primary: useful_capabilities_not_complexity/' \
      -e '/business_number: 23/,/kpi_primary:/s/kpi_primary: useful_capabilities_not_complexity$/kpi_primary: autre_kpi/' \
      "$ICI/../../$carte" > "$racine/$carte"
  PILOTE_DEPARTEMENT="$dep" tour "$FIX/d2-$dep"
  check "KPI hors exception $dep" "$([[ "$dep" == 22 ]] && echo useful_capabilities_not_complexity || echo autre_kpi)" "$(jq -r .kpi.id "$FIX/d2-$dep/etat.json")"
  check "D2 maintenu pour $dep hors exception" '[0,true,null]' "$(jq -c '[.sessions_ouvertes,(.suspension!=null),.avertissement]' "$FIX/d2-$dep/cout.json")"
  check "suspension sans nouvelle empreinte" "" "$(marque)"
  check "suspension affichée" 1 "$(grep -c 'session Claude : suspendue' "$FAKE_BODY")"
done
echo "<!-- pilote-file:empreinte:$precedente -->" > "$FAKE_BODY"
PILOTE_DEPARTEMENT=23 tour "$FIX/suspendue"
check "D2 garde l’empreinte précédente" "$precedente" "$(marque)"
check "D2 sans appel" 4 "$(appel)"
routine="$ICI/pilote-file.sh"
for source in "$FAKE_SOURCE_KPI" "$FAKE_SOURCE_REGLES"; do
  : > "$FAKE_BODY"
  if [[ "$source" == "$FAKE_SOURCE_REGLES" ]]; then
    echo "const id = 'useful_capabilities_not_complexity';" > "$source"
  else
    echo "const k = { id: 'useful_capabilities_not_complexity', value: 3 };" > "$source"
  fi
  tour "$FIX/present-$(basename "$source")"
  check "producteur présent" "présent" "$(jq -r .kpi.producteur "$FIX/present-$(basename "$source")/etat.json")"
  check "session sans avertissement" '[1,null,null]' "$(jq -c '[.sessions_ouvertes,.avertissement,.suspension]' "$FIX/present-$(basename "$source")/cout.json")"
  echo 'export const neutre = 1;' > "$source"
done
check "deux définitions, deux appels" 6 "$(appel)"
unset CLAUDE_CODE_OAUTH_TOKEN
check "aucune écriture GitHub" 0 "$(wc -l < "$FAKE_LOG")"


echo "== controle : une définition réelle, pas une simple mention (mandat BP, complément 1) =="
# evaluer <service> [département] [règles] → présent | absent | arrêt (code, message)
evaluer() {
  local d; d="$(mktemp -d "$FIX/eval.XXXXXX")"; local rc=0
  FAKE_SOURCE_KPI="$1" PILOTE_DEPARTEMENT="${2:-23}" FAKE_SOURCE_REGLES="${3:-$FAKE_SOURCE_REGLES}" \
    bash "$ICI/pilote-file.sh" controle --sortie "$d" > /dev/null 2> "$d/stderr" || rc=$?
  if [[ "$rc" -ne 0 ]]; then echo "arrêt $rc : $(tail -n1 "$d/stderr")"
  elif [[ -f "$d/etat.json" ]]; then jq -r .kpi.producteur "$d/etat.json"
  else echo "sans état"; fi
}
SERVICE=backend/src/modules/admin/services/command-center-kpi.service.ts
REGLES=backend/src/modules/admin/services/command-center-action-rules/department-kpi.rules.ts
K=useful_capabilities_not_complexity
S="$FIX/sources"; mkdir -p "$S"
cat > "$S/commentaire.ts" <<TS
// $K : KPI du rôle 23, cité en commentaire.
/* Bloc : id: '$K' ; const id = '$K'; */
/**
 *   - \`$K\` : id: "$K"
 */
export const autre = { id: 'payments_kept' };
TS
cat > "$S/liste.ts" <<TS
export const KPI_IDS = ['payments_kept', '$K'];
export function lire(id: string) { return [id, "$K"]; }
TS
cat > "$S/chaine.ts" <<TS
const s = "id: '$K'";
const t = 'const id = "$K"';
const g = \`{ id: '$K' }\`;
const h = \`\${s} id: '$K'\`;
TS
cat > "$S/autres-formes.ts" <<TS
const a = { $K: 3 };
const b = { kpi: '$K', kpiId: '$K', label: '$K' };
const c = (x: boolean, id: string) => (x ? id : '$K');
const d = { id: '${K}_v2' };
const e = { id: 'x', note: '$K' };
const f = { id: \`$K\` };
let id = '$K';
TS
cat > "$S/definition.ts" <<TS
export const PROPRE = /^[\p{L}'’ -]{1,60}\$/u;   // apostrophe dans une expression régulière
const titre = \`fenêtre \${PROPRE.source} \${\`imbriqué\`} j\`;
// id: '$K' en commentaire avant la vraie définition
export function toKpi(): unknown {
  const base = {
    id: '$K',
    label: titre,
  };
  return base;
}
TS
printf "const k = { label: 'x', id: \"%s\" };\n" "$K" > "$S/guillemets-doubles.ts"
cat > "$S/regle.ts" <<TS
export function toKpi(n: number): unknown {
  const id = '$K';
  return { id, value: n };
}
TS
: > "$S/vide.ts"
printf 'const k = { id: \x27%s\x27 }; // \xff\xfe\n' "$K" > "$S/non-utf8.ts"
printf "const k = { id: '%s' }; /* commentaire non fermé\n" "$K" > "$S/non-ferme.ts"
check "seulement en commentaire ⇒ absent" "absent" "$(evaluer "$S/commentaire.ts")"
check "seulement dans une liste ⇒ absent" "absent" "$(evaluer "$S/liste.ts")"
check "seulement dans une chaîne ou un gabarit ⇒ absent" "absent" "$(evaluer "$S/chaine.ts")"
check "clé, autre clé, ternaire, préfixe, gabarit, let ⇒ absent" "absent" "$(evaluer "$S/autres-formes.ts")"
for m in commentaire liste chaine autres-formes; do
  check "$m.ts lu comme fichier des règles ⇒ absent" "absent" "$(evaluer "$FAKE_SOURCE_REGLES" 23 "$S/$m.ts")"
done
check "définition id: '<kpi>' dans le service ⇒ présent" "présent" "$(evaluer "$S/definition.ts")"
check "définition id: \"<kpi>\" dans le service ⇒ présent" "présent" "$(evaluer "$S/guillemets-doubles.ts")"
check "définition const id = '<kpi>' dans les règles ⇒ présent" "présent" "$(evaluer "$FAKE_SOURCE_REGLES" 23 "$S/regle.ts")"
check "service vide ⇒ arrêt" "arrêt 1 : pilote-file : $SERVICE vide" "$(evaluer "$S/vide.ts")"
check "règles vides ⇒ arrêt" "arrêt 1 : pilote-file : $REGLES vide" "$(evaluer "$S/definition.ts" 23 "$S/vide.ts")"
check "service illisible (lecture refusée) ⇒ arrêt" "arrêt 1 : pilote-file : lecture de $SERVICE impossible" \
  "$(evaluer "$S/inexistant.ts")"
check "règles illisibles (lecture refusée) ⇒ arrêt" "arrêt 1 : pilote-file : lecture de $REGLES impossible" \
  "$(evaluer "$S/definition.ts" 23 "$S/inexistant.ts")"
check "source non UTF-8 ⇒ arrêt" \
  "arrêt 1 : pilote-file : $SERVICE non analysé par ast-grep (encodage ?) : producteur non évalué" "$(evaluer "$S/non-utf8.ts")"
check "commentaire non fermé ⇒ arrêt, pas « absent »" \
  "arrêt 1 : pilote-file : $REGLES : erreur de syntaxe ligne 1 : producteur non évalué" \
  "$(evaluer "$S/definition.ts" 23 "$S/non-ferme.ts")"
rc=0; (cd "$FIX" && FAKE_SOURCE_KPI="$S/definition.ts" bash "$ICI/pilote-file.sh" controle --sortie ./relatif \
  > /dev/null 2>&1) || rc=$?
check "--sortie relative ⇒ présent, sans arrêt" "0 présent" "$rc $(jq -r .kpi.producteur "$FIX/relatif/etat.json" 2>/dev/null)"
check "contrôle en lecture seule" "0" "$(wc -l < "$FAKE_LOG")"

echo "== controle : ast-grep absent ou d'une autre version ⇒ arrêt, jamais « absent » =="
SANS_AG=""; IFS=: read -ra _parts <<< "$PATH"
for p in "${_parts[@]}"; do [[ -x "$p/ast-grep" ]] || SANS_AG="${SANS_AG:+$SANS_AG:}$p"; done
V_AG="$(jq -r '.devDependencies["@ast-grep/cli"]' "$ICI/../../package.json")"
check "ast-grep absent du PATH ⇒ arrêt" \
  "arrêt 1 : pilote-file : ast-grep absent du PATH (version épinglée $V_AG, package.json) : producteur non évalué" \
  "$(PATH="$SANS_AG" evaluer "$S/definition.ts")"
mkdir -p "$FIX/ag-autre"; printf '#!/usr/bin/env bash\necho "ast-grep 0.0.1"\n' > "$FIX/ag-autre/ast-grep"
chmod +x "$FIX/ag-autre/ast-grep"
check "ast-grep d'une autre version ⇒ arrêt" \
  "arrêt 1 : pilote-file : ast-grep trouvé « ast-grep 0.0.1 », version épinglée $V_AG : producteur non évalué" \
  "$(PATH="$FIX/ag-autre:$PATH" evaluer "$S/definition.ts")"

echo "== controle : cas réels, les deux fichiers de la version testée =="
R_SERVICE="$ICI/../../$SERVICE" R_REGLES="$ICI/../../$REGLES"
ancienne() { grep -qF "$1" "$R_SERVICE" && echo présent || echo absent; }   # règle d'origine (grep -F)
for cas in "13 payments_kept présent" "07 pages_generating_atc présent" "20 diagnostic_to_product présent" \
           "22 metric_reliability présent" "23 $K absent"; do
  read -r dep kpi attendu <<< "$cas"
  check "rôle $dep : $kpi $attendu" "$attendu" "$(evaluer "$R_SERVICE" "$((10#$dep))" "$R_REGLES")"
  check "rôle $dep : même état qu'avec l'ancienne règle (grep -F sur le service)" "$attendu" "$(ancienne "$kpi")"
done

[[ "$FAIL" -eq 0 ]] && echo "RÉSULTAT : tous les contrôles passent" || echo "RÉSULTAT : ÉCHEC"
exit "$FAIL"
