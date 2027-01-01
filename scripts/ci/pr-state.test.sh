#!/usr/bin/env bash
# Test hors ligne de scripts/ci/pr-state.sh (mandat HA) : un faux gh dans un dossier temporaire,
# aucun accès réseau ni GitHub. Usage : bash scripts/ci/pr-state.test.sh ; code 0 si tout passe.
# Non branché en CI : le brancher demande de modifier un workflow, hors du mandat HA.
set -uo pipefail
S="$(cd "$(dirname "$0")" && pwd)/pr-state.sh"
command -v jq >/dev/null || { echo "jq absent" >&2; exit 2; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; D="$T/bin"; mkdir -p "$D"; fail=0

cat > "$D/gh" <<'STUB'
#!/usr/bin/env bash
# faux gh : « pr view N » rend la fixture N.<k> (k = rang de l'appel, la dernière ensuite) ; « api » rend
# une protection de base (requis : A, DoD x) ou une comparaison (retard 2, avance 1), filtrée par --jq.
D="$(dirname "$0")"; jqarg=.; prev=; for a in "$@"; do [ "$prev" = --jq ] && jqarg=$a; prev=$a; done
case "$1 $2" in
  "pr view")
    k=$(cat "$STUB_STATE/n.$3" 2>/dev/null || echo 0); echo $((k+1)) > "$STUB_STATE/n.$3"
    f="$D/pr$3.$k.json"; [ -f "$f" ] || f=$(ls "$D"/pr$3.*.json 2>/dev/null | sort | tail -1)
    [ -n "$f" ] && [ -f "$f" ] || exit 1; cat "$f" ;;
  api\ *)
    case "$*" in
      *branches/*) echo '{"protection":{"required_status_checks":{"contexts":["A","DoD x"]}}}' ;;
      *compare/*)  echo '{"behind_by":2,"ahead_by":1}' ;;
    esac | jq -r "$jqarg" ;;
  *) echo "faux gh : appel inattendu : $*" >&2; exit 9 ;;
esac
STUB
chmod +x "$D/gh"

# pr <n> <k> <surcharges jq> <rollup JSON> : écrit la fixture n.k
pr() {
  jq -n --argjson n "$1" --argjson roll "$4" '{number:$n, title:("t\($n)"), state:"OPEN", isDraft:false, baseRefName:"main",
    headRefOid:("a"*40), mergeable:"MERGEABLE", mergeStateStatus:"CLEAN", labels:[{name:"circuit:faible"}],
    autoMergeRequest:null, reviewDecision:"", latestReviews:[], statusCheckRollup:$roll} | '"$3" > "$D/pr$1.$2.json"
}
ck() { printf '{"__typename":"CheckRun","workflowName":"W","name":"%s","status":"%s","conclusion":"%s","startedAt":"%s"}' "$@"; }
DOD_KO=$(ck "DoD x" COMPLETED FAILURE 2026-01-01T00:00:00Z); DOD_OK=$(ck "DoD x" COMPLETED SUCCESS 2026-01-01T01:00:00Z)
# 1 : échec DoD relancé avec succès ; A en cours au premier relevé, réussi au second
pr 1 0 . "[$DOD_KO,$DOD_OK,$(ck A IN_PROGRESS '' 2026-01-01T01:00:00Z)]"
pr 1 1 . "[$DOD_KO,$DOD_OK,$(ck A COMPLETED SUCCESS 2026-01-01T01:00:00Z)]"
# 2 : circuit élevé sans approbation, statut externe en erreur, requis A non enregistré
pr 2 0 '.labels=[{name:"circuit:eleve"}]' "[$DOD_OK,{\"__typename\":\"StatusContext\",\"context\":\"ext\",\"state\":\"ERROR\",\"startedAt\":\"2026-01-01T01:00:00Z\"}]"
# 3 : requis A non enregistré seulement
pr 3 0 . "[$DOD_OK]"
# 5 : brouillon, fusion automatique armée
pr 5 0 '.isDraft=true | .autoMergeRequest={mergeMethod:"SQUASH"}' "[$DOD_OK,$(ck A COMPLETED SUCCESS 2026-01-01T01:00:00Z)]"
# 6 : fusionnée
pr 6 0 '.state="MERGED"' "[$DOD_OK,$(ck A COMPLETED SUCCESS 2026-01-01T01:00:00Z)]"

HAUT='.author.login="ak125" | .labels=[{name:"circuit:eleve"}]'
VERT="$DOD_OK,$(ck A COMPLETED SUCCESS 2026-01-01T01:00:00Z)"
CIRCUIT=$(ck '🚦 Circuit de fusion' COMPLETED SUCCESS 2026-01-01T01:00:00Z)
pr 7 0 "$HAUT" "[$VERT,$(jq '.workflowName=.name' <<< "$CIRCUIT")]"
pr 10 0 "$HAUT" "[$VERT,$CIRCUIT]"
pr 8 0 "$HAUT" "[$VERT,$(ck '🚦 Circuit de fusion' COMPLETED SKIPPED 2026-01-01T01:00:00Z)]"
pr 9 0 '.autoMergeRequest={mergeMethod:"SQUASH"}' "[$VERT]"

# LIMITE : secondes avant l'arrêt forcé du script (code 124), pour qu'une boucle sans fin soit un échec
run() { STUB_STATE=$(mktemp -d -p "$T"); export STUB_STATE; PATH="$D:$PATH" timeout "${LIMITE:-30}" bash "$S" "$@" 2>"$T/err"; echo "rc=$?"; }
chk() { if grep -qF -- "$2" <<<"$1"; then echo "ok    $3"; else echo "ÉCHEC $3 (attendu : $2)"; printf '%s\n' "$1" | sed 's/^/      /'; fail=1; fi; }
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
o=$(run 5);                              chk "$o" "la passer prête" "brouillon"
                                         chk "$o" "ARMÉE" "fusion automatique armée"
o=$(run 6);                              chk "$o" "rc=0" "fusionnée : code 0"
                                         chk "$o" "rien (déjà fusionnée)" "fusionnée : rien ne manque"
o=$(run 7); chk "$o" "rc=0" "validation sans revue native sur sa PR"
            chk "$o" "approbations GitHub aucune" "aucune approbation inventée"
o=$(run 8); chk "$o" "rc=1" "un contrôle sauté ne valide rien"
o=$(run 10); chk "$o" "rc=1" "contrôle homonyme dans un autre workflow"
o=$(run 9); chk "$o" "rc=1" "fusion automatique encore active"
o=$(run 1 2);                            chk "$o" "rc=1" "plusieurs PR : l'écartée l'emporte"
o=$(run 4);                              chk "$o" "rc=2" "PR illisible : code 2"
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
exit $fail
