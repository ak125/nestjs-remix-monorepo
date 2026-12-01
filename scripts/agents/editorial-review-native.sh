#!/usr/bin/env bash
# =============================================================================
# Point d'entrée versionné, opt-in, de la garde de sortie editorial-review (lot R27).
#
# Branche editorial-review-stop-gate.mjs en hook Stop pour une seule session, par une couche de
# session, sans fichier de réglages global, utilisateur ou projet :
#   claude : --settings '<JSON>'                  (--output-format stream-json exigé, non ajouté)
#   codex  : exec --json -c 'hooks.Stop=<TOML>'   (rien sous ~/.codex, aucun profil, aucun .codex/)
# Une session claude ou codex lancée sans ce lanceur ne charge pas la garde.
#
# La commande du hook ne dépend que du worktree (« '<node>' '<garde>' --env ») : la garde lit ses
# paramètres dans l'environnement exporté ici. Codex accorde sa confiance commande par commande
# (interface native Review hooks) ; ce lanceur ne la contourne pas.
#
# Le flux natif reste la sortie standard, inchangé ; il est copié au fil de l'eau dans
# <traces>/codex-exec.jsonl ou <traces>/claude-stream.jsonl. Pour Codex, la garde y relève
# l'étape 6 du contrat (acceptation par --emit, puis deux passages sans --emit l'un après l'autre).
# Après la fin de la CLI, hors de l'agent :
#   1. la réponse finale native est extraite du flux copié, à l'octet (garde --extraire), dans
#      <traces>/reponse-finale.txt ; pour Codex, elle est comparée au fichier -o s'il est donné ;
#   2. la garde --verifier la confronte à la dernière trace et la recontrôle en mode strict
#      (Codex : étape 6 recomptée sur le flux complet) ; rapport dans <traces>/verification.json.
# Une trace ne remplace jamais la réponse : seule la réponse extraite du flux natif est vérifiée.
#
# Voie Claude Wiki (claude-wiki), explicite, distincte de la voie libre claude et codex : la réponse
# est livrée par l'outil natif StructuredOutput, dont le schéma est imposé par le lanceur (claude
# --json-schema, schéma donné par la garde --schema ; un --json-schema de l'appelant est refusé) :
# champs « segments » et « manifeste » (la garde compose le document : prose, puis le bloc final
# sérialisé depuis le manifeste ; le document contrôlé devient l'entrée effective de l'appel), ou
# forme historique, le seul champ « markdown ». La garde est branchée en hook PreToolUse (matcher
# StructuredOutput), pas en Stop : avec une livraison par outil, le Stop ne reçoit aucun
# last_assistant_message. Même contrôle strict, mêmes originaux fixés, même borne ; une reprise est
# un refus natif de l'appel, et l'agent rappelle l'outil dans la même session. Le flux natif n'est
# pas sur stdout : il est écrit tel quel dans <traces>/claude-stream.jsonl (preuve). Après la fin,
# la garde --extraire claude-wiki lit le champ markdown du terminal natif réussi (un seul result
# success, en dernier, même session, structured_output = result = document rejoué de l'entrée brute
# du dernier appel à StructuredOutput), puis --verifier --structure le confronte aux traces (une
# par appel, même ordre, mêmes octets, même forme). Le hook lit aussi ce flux (EDITORIAL_REVIEW_STRUCTURE)
# et la vérification le recompte : chaque fichier rendu par un Read réussi avant l'appel a son entrée
# dans lectures[] (§10), sinon reprise.
# Sur 0 ou 3, et seulement alors, stdout est exactement ce Markdown validé, à l'octet, fin
# comprise ; sinon stdout reste vide. L'invite de l'appelant ne porte que sa tâche métier : la
# consigne de transport (seul canal de livraison, champ opaque, échappement JSON unique) est dans
# la description du schéma natif, lue par le modèle avec l'outil ; le lanceur ne modifie pas
# l'invite. Au plus trois appels contrôlés (essai initial et deux reprises) : borne atteinte,
# appel non contrôlable ou appel après une décision terminale, la garde refuse l'appel et arrête
# la session ({"continue":false}) ; aucun structured_output n'est produit, code 1.
#
# Niveau exigé (codex seulement) : --exiger appliquee. Pour un appelant qui a choisi la relecture
# appliquée (recette racine), une relecture partielle n'est pas livrée. Le lanceur exporte
# EDITORIAL_REVIEW_EXIGE=appliquee pour la garde (sinon il l'efface : une valeur héritée ne
# s'applique jamais) et passe --exiger appliquee à --verifier. La garde refuse alors une PARTIELLE
# comme une reprise, dans la même borne de deux reprises : son motif reprend le diagnostic du
# contrôle condition par condition (C1, C2…) et demande les relectures réelles des éléments
# manquants par la lecture officielle, seule dans sa commande : nl -ba <chemin absolu> | sed -n 'a,bp'.
# Chaque ligne déclarée lue doit être rendue par une telle commande du journal natif, terminée en
# code 0, sur le même fichier physique, sortie égale au fichier ; une autre forme ne prouve rien. Codes :
# 0 (relecture appliquée vérifiée) ou 1 (non livrée : borne atteinte sur une partielle, lecture non
# prouvée…) ; jamais 3. Sans --exiger, rien ne change (voies claude, claude-wiki et codex : une
# partielle honnête est livrée en code 3).
# Recette racine Codex, relecture appliquée exigée (invite métier inchangée) :
#   editorial-review-native.sh codex --exiger appliquee --traces <dossier neuf> --root <dépôt> \
#     [--root <instantané>...] --bin <codex> -- -m <modèle> -s read-only --ephemeral -C <dépôt> \
#     -o <dossier>/<nom>.last.txt "<invite>"
#
# Code : 0 relecture appliquée, 3 relecture partielle, toutes deux vérifiées. 1 sinon : CLI ou
# copie du flux en échec, réponse finale non extraite, -o différent du dernier agent_message, ou
# vérification en échec (hook absent ou sans trace, borne de reprises atteinte, réponse finale
# différente de la dernière livraison contrôlée, étape 6 non prouvée, terminal natif absent, en
# erreur, d'une autre session ou en désaccord, niveau exigé non atteint…). 2 : usage refusé, CLI non
# lancée (option manquante, chemin à guillemet, barre oblique inverse ou caractère de contrôle,
# racine à deux-points, dossier de traces existant, claude sans --output-format stream-json,
# claude-wiki avec --json-schema, --exiger autre que appliquee ou hors de la voie codex).
#
# Usage :
#   editorial-review-native.sh claude      --traces <dossier neuf> --root <dossier>... [--bin <claude>] -- <arguments, dont --output-format stream-json>
#   editorial-review-native.sh claude-wiki --traces <dossier neuf> --root <dossier>... [--bin <claude>] -- <arguments, dont --output-format stream-json --verbose, sans --json-schema>
#   editorial-review-native.sh codex       [--exiger appliquee] --traces <dossier neuf> --root <dossier>... [--bin <codex>]  -- <arguments de codex exec, sans --json>
#   editorial-review-native.sh --help
# Pour codex, donner -o en chemin absolu.
# =============================================================================
set -u

usage() {
  printf 'editorial-review-native.sh : %s\n' "$1" >&2
  printf 'usage : editorial-review-native.sh <claude|claude-wiki|codex> [--exiger appliquee (codex)] --traces <dossier neuf> --root <dossier>... [--bin <cli>] -- <arguments>\n' >&2
  exit 2
}

if [ $# -eq 1 ] && { [ "$1" = --help ] || [ "$1" = -h ]; }; then
  cat <<'AIDE'
Garde de sortie editorial-review, branchée pour une seule session.
  editorial-review-native.sh claude      --traces <dossier neuf> --root <dossier>... [--bin <claude>] -- <arguments, dont --output-format stream-json>
  editorial-review-native.sh claude-wiki --traces <dossier neuf> --root <dossier>... [--bin <claude>] -- -p '<tâche>' --output-format stream-json --verbose
  editorial-review-native.sh codex       [--exiger appliquee] --traces <dossier neuf> --root <dossier>... [--bin <codex>]  -- <arguments de codex exec, sans --json, -o absolu>
codex --exiger appliquee : relecture appliquée exigée par l'appelant ; une partielle est reprise
  (même borne : deux reprises), motif = diagnostic C1…C7 du contrôle et relectures réelles par
  la lecture officielle, seule dans sa commande : nl -ba <chemin absolu> | sed -n 'a,bp' ; chaque
  ligne déclarée lue doit être rendue par une telle lecture du journal natif (code 0, même fichier
  physique, sortie égale au fichier). Codes : 0 ou 1, jamais 3. Recette racine :
  editorial-review-native.sh codex --exiger appliquee --traces <dossier neuf> --root <dépôt> [--root <instantané>...] --bin <codex> -- -m <modèle> -s read-only --ephemeral -C <dépôt> -o <absolu>.last.txt "<invite>"
  Sans --exiger : inchangé, une partielle honnête est livrée en code 3.
claude-wiki : l'invite ne porte que la tâche ; la réponse est livrée par StructuredOutput
  (segments et manifeste, document composé par la garde, ou le seul champ markdown), schéma et
  consigne de transport imposés par le lanceur (--json-schema refusé).
  stdout = le seul Markdown validé, à l'octet ; flux natif dans <traces>/claude-stream.jsonl.
  Au plus trois appels contrôlés ; au-delà ou après une décision terminale, session arrêtée.
Codes : 0 relecture appliquée, 3 partielle (toutes deux vérifiées) ; 1 non livrée ; 2 usage refusé.
Rapport : <traces>/verification.json ; réponse : <traces>/reponse-finale.txt.
AIDE
  exit 0
fi

# Chemins insérés tels quels dans une chaîne JSON, une chaîne TOML et une commande shell.
safe() {
  case "$1" in
    *[\"\'\\]* | *[[:cntrl:]]*) usage "chemin refusé : $1" ;;
  esac
}

cli=${1-}
case "$cli" in
  claude | codex) shift; bin=$cli ;;
  claude-wiki) shift; bin=claude ;;
  *) usage "CLI attendue : claude, claude-wiki ou codex" ;;
esac

traces=""
exige=""
roots=()
while [ $# -gt 0 ]; do
  case "$1" in
    --traces) [ $# -ge 2 ] || usage "--traces sans dossier"; traces=$2; shift 2 ;;
    --exiger) [ $# -ge 2 ] && [ -n "$2" ] || usage "--exiger sans niveau"; exige=$2; shift 2 ;;
    --root) [ $# -ge 2 ] || usage "--root sans dossier"; roots+=("$2"); shift 2 ;;
    --bin) [ $# -ge 2 ] || usage "--bin sans exécutable"; bin=$2; shift 2 ;;
    --) shift; break ;;
    *) usage "argument inattendu avant -- : $1" ;;
  esac
done
[ -n "$traces" ] || usage "--traces manquant"
[ ${#roots[@]} -gt 0 ] || usage "--root manquant"
[ -e "$traces" ] && usage "dossier de traces existant : $traces (un dossier neuf par session)"
# Niveau exigé : voie codex seulement, dont le journal porte la preuve de lecture.
[ -z "$exige" ] || [ "$exige" = appliquee ] || usage "--exiger $exige refusé : seul niveau admis, appliquee"
[ -z "$exige" ] || [ "$cli" = codex ] || usage "--exiger refusé pour $cli : voie codex seulement (preuve de lecture relevée dans son journal natif)"

# Seuls le format du flux (claude) et le fichier -o (codex) sont relevés ; rien n'est réécrit.
format=""
out_file=""
schema_arg=""
args=("$@")
for ((i = 0; i < ${#args[@]}; i++)); do
  case "${args[i]}" in
    --output-format) format=${args[i + 1]-} ;;
    --output-format=*) format=${args[i]#*=} ;;
    -o | --output-last-message) out_file=${args[i + 1]-} ;;
    --output-last-message=*) out_file=${args[i]#*=} ;;
    --json-schema | --json-schema=*) schema_arg=${args[i]} ;;
  esac
done
[ "$cli" = codex ] || [ "$format" = stream-json ] || usage "$cli sans --output-format stream-json : réponse finale non extractible du flux"
[ "$cli" != claude-wiki ] || [ -z "$schema_arg" ] || usage "claude-wiki : $schema_arg refusé, le schéma de StructuredOutput est imposé par le lanceur"

here=$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd -P)
gate=$here/editorial-review-stop-gate.mjs
node_bin=$(command -v node) || usage "node introuvable"
safe "$here"
safe "$node_bin"
safe "$traces"
joined=""
root_args=()
for r in "${roots[@]}"; do
  safe "$r"
  case "$r" in *:*) usage "racine refusée (deux-points) : $r" ;; esac
  # Chemin absolu : le hook ne s'exécute pas forcément dans le dossier courant du lanceur.
  abs=$(realpath -ms -- "$r")
  joined=${joined:+$joined:}$abs
  root_args+=(--root "$abs")
done

schema=""
if [ "$cli" = claude-wiki ]; then
  schema=$("$node_bin" "$gate" --schema) || usage "schéma de StructuredOutput non obtenu de la garde"
fi

mkdir -p -- "$traces" || usage "dossier de traces non créé : $traces"
traces=$(realpath -ms -- "$traces")
hook="'$node_bin' '$gate' --env"
export EDITORIAL_REVIEW_TRACES=$traces
export EDITORIAL_REVIEW_ROOTS=$joined
final=$traces/reponse-finale.txt
report=$traces/verification.json

unset EDITORIAL_REVIEW_TRANSPORT
unset EDITORIAL_REVIEW_STRUCTURE
# Une exigence héritée de l'environnement ne s'applique jamais : seule --exiger la pose.
unset EDITORIAL_REVIEW_EXIGE
if [ "$cli" = claude ]; then
  unset EDITORIAL_REVIEW_JOURNAL
  flux=$traces/claude-stream.jsonl
  "$bin" --settings "{\"hooks\":{\"Stop\":[{\"hooks\":[{\"type\":\"command\",\"command\":\"$hook\"}]}]}}" "$@" | tee -- "$flux"
  status=("${PIPESTATUS[@]}")
  verify_args=()
elif [ "$cli" = claude-wiki ]; then
  unset EDITORIAL_REVIEW_JOURNAL
  export EDITORIAL_REVIEW_TRANSPORT=structured_output
  flux=$traces/claude-stream.jsonl
  # Le hook relève dans ce flux les fichiers rendus par Read avant l'appel (une entrée lectures[] par
  # fichier lu, §10) ; une session sans persistance n'a pas de transcript lisible.
  export EDITORIAL_REVIEW_STRUCTURE=$flux
  # Flux natif écrit tel quel en preuve, hors de stdout : stdout ne porte que le Markdown validé.
  "$bin" --settings "{\"hooks\":{\"PreToolUse\":[{\"matcher\":\"StructuredOutput\",\"hooks\":[{\"type\":\"command\",\"command\":\"$hook\"}]}]}}" --json-schema "$schema" "$@" > "$flux"
  status=("$?" 0)
  verify_args=(--structure "$flux")
else
  flux=$traces/codex-exec.jsonl
  export EDITORIAL_REVIEW_JOURNAL=$flux
  verify_args=(--journal "$flux")
  if [ -n "$exige" ]; then
    export EDITORIAL_REVIEW_EXIGE=$exige
    verify_args+=(--exiger "$exige")
  fi
  "$bin" exec --json -c "hooks.Stop=[{ hooks = [{ type = \"command\", command = \"$hook\" }] }]" "$@" | tee -- "$flux"
  status=("${PIPESTATUS[@]}")
fi

fail=()
[ "${status[0]}" -eq 0 ] || fail+=("$cli : code ${status[0]}")
[ "${status[1]}" -eq 0 ] || fail+=("copie du flux : code ${status[1]}")
v=1
if "$node_bin" "$gate" --extraire "$cli" "$flux" > "$final"; then
  if [ -n "$out_file" ] && [ "$cli" = codex ] && ! cmp -s -- "$out_file" "$final"; then
    fail+=("réponse finale altérée : $out_file ≠ dernier agent_message du flux ($final)")
  fi
  "$node_bin" "$gate" --traces "$traces" "${root_args[@]}" "${verify_args[@]}" --verifier "$final" > "$report"
  v=$?
  case $v in 0 | 3) ;; *) fail+=("vérification : code $v ($report)") ;; esac
else
  rm -f -- "$final"
  fail+=("réponse finale non extraite du flux $flux")
fi

if [ ${#fail[@]} -gt 0 ]; then
  printf 'editorial-review-native.sh : réponse non livrée (code 1) : %s\n' "${fail[@]}" >&2
  exit 1
fi
# Voie Claude Wiki : stdout = le Markdown validé, exactement les octets vérifiés, rien d'autre.
if [ "$cli" = claude-wiki ] && ! cat -- "$final"; then
  printf 'editorial-review-native.sh : réponse non livrée (code 1) : écriture sur stdout en échec (%s)\n' "$final" >&2
  exit 1
fi
printf 'editorial-review-native.sh : réponse finale vérifiée, code %s ; réponse %s ; rapport %s\n' "$v" "$final" "$report" >&2
exit "$v"
