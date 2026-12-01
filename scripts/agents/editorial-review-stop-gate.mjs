#!/usr/bin/env node
// =============================================================================
// Garde de sortie editorial-review : hook Stop (Codex, Claude Code), puis vérification après la fin.
//
// Frontière. Le hook Stop reçoit sur l'entrée standard le dernier message généré par l'agent
// (`last_assistant_message`), à la fin de son tour : la réponse finale, pas une sortie d'outil ni
// un fichier. La garde la contrôle avec check-editorial-review.mjs en mode strict, sans la
// normaliser, et en écrit les octets exacts dans une trace. Refusée, elle répond
// {"decision":"block","reason":…} : l'agent reprend dans la même session, la version refusée reste
// en trace. Après MAX_REPRISES refus, la garde laisse la session finir sur un refus tracé.
// L'agent ne reçoit aucun outil, mais rien ne confine les traces : elles sont écrites sous le même
// utilisateur que l'agent. Elles sont des preuves conservées, pas une enceinte ; la preuve de
// livraison se recalcule depuis le flux natif, hors de l'agent.
//
// La garde ne remplace pas la réponse : la sortie native (`codex exec -o` et dernier
// `agent_message` du flux --json ; `result` du flux stream-json de Claude Code) reste la
// livraison. Un plafond natif de reprises peut clore la session sans nouvelle décision de la
// garde : `--verifier <réponse finale extraite du flux natif>` recontrôle donc cette réponse en
// mode strict et la confronte à la dernière trace (mêmes octets, décision « livree »).
//
// Passages de livraison (étape 6 du contrat), avec `--journal <flux natif>`. Le contrat : une fois
// l'entrée acceptée, la passer encore deux fois au contrôle sans --emit, par deux commandes
// séparées lancées l'une après l'autre ; livrer si au moins un des deux passages est reçu et si
// aucun ne rend REJETEE. Codex ne donne pas de transcript au hook (transcript_path null) ; son flux
// `codex exec --json`, copié au fil de l'eau par le lanceur editorial-review-native.sh, porte
// chaque commande avec un événement item.started puis item.completed (sortie complète dans
// aggregated_output). Un rapport est lié à la réponse si sa sortie montre « editorial-review
// <version> — <ÉTAT> » puis « entrée : <n> o, sha256 <empreinte> » égales à la réponse ; il compte
// pour l'acceptation ou un passage reçu seulement si la commande rend le code du contrôle pour cet
// état (0 APPLIQUEE, 3 PARTIELLE). Avec --emit, si la sortie commence par la réponse émise, prouvée
// par sa longueur et son sha256 exacts, le rapport se lit après cette frontière seulement, même collé
// à une réponse sans saut final (reportZone). La garde exige, dans cet ordre relevé (jamais déduit) :
//   1. l'acceptation : la première commande du contrôle avec --emit et un tel rapport de la version
//      courante, démarrée après la fin du dernier REJETEE lié à ces octets (un REJETEE se corrige
//      et se repasse en entier, puis les passages reprennent : il n'est pas définitif) ;
//   2. au moins deux commandes du contrôle sans --emit (aide et usage exclus), terminées en code 0
//      ou 3, démarrées après la fin de l'acceptation, aucune avant la fin d'une précédente ;
//   3. au moins une d'entre elles reçue (même rapport lié, sans --emit) ;
//   4. aucun REJETEE lié à ces octets après l'acceptation (conséquence du point 1).
// Preuve incomplète (ligne illisible, commande du contrôle sans son couple started/completed
// identifié) : refus, pas de déduction. Sinon : reprise, dans la même borne.
// Limites déclarées. Plus conservateur que le contrat : sans passage reçu, le contrat livre en
// « relecture partielle » (cause « sortie du contrôle non capturée »), la garde refuse ; une
// commande terminée en échec (code autre que 0 ou 3) n'est pas comptée, et un rapport dont le code
// diffère (contrôle passé dans un tube, par exemple) n'est pas reçu. Une commande non reçue n'est
// pas prouvée porter cette réponse (le contrat ne le peut pas non plus).
// Le journal est une preuve des passages, pas la réponse : la réponse contrôlée reste
// `last_assistant_message`. Une commande forgée pour imiter un rapport n'est pas exclue : le
// contrôle strict de la réponse par la garde reste indépendant de ces passages.
// Motif de reprise avec journal (Codex), réponse acceptée mais passages manquants : il donne le
// chemin absolu de la trace de cette version, déjà écrite par la garde (l'agent ne l'écrit ni ne
// la modifie), et trois commandes du contrôle à lancer telles quelles, chacune dans un appel
// d'exécution distinct : --emit, puis deux fois sans --emit, avec les --root de la garde et
// l'entrée standard lue dans la trace (`< trace`, redirection en lecture, admise par la QA parent
// le 2026-11-03 pour cette variante ; elle ne requalifie aucune recette antérieure). Les chemins
// sont protégés pour le shell. La trace n'est que l'entrée de ces passages : la livraison reste le
// dernier message natif, recontrôlé au Stop suivant et lié aux passages par ses octets et son sha.
// Une réponse refusée par le contrôle, ou sans journal (Claude Code), garde le motif antérieur.
//
// Original fixé pendant les reprises (§1 « L'original reste intact » ; §10, `original`, « jamais
// modifié ») : à chaque Stop, le texte de l'original de chaque relecture est confronté à celui des
// livraisons déjà contrôlées de la même session (originalErrors). Original réécrit, relecture
// renommée ou retirée : refus, dans la même borne. Tout motif de reprise nomme, dès le premier refus,
// les originaux fixés (identifiant, octets, livraison). --verifier refait cette confrontation sur la réponse finale.
//
// Niveau exigé par l'appelant (`--exiger appliquee`, avec `--journal` ; lanceur `codex --exiger
// appliquee`, variable EDITORIAL_REVIEW_EXIGE). Sans lui, rien ne change : une relecture partielle
// honnête reste livrée (vérification en code 3). Avec lui, la garde :
//   - ne livre qu'un contrôle strict APPLIQUEE : une PARTIELLE est une reprise, dans la même borne ;
//     son motif reprend, condition par condition, les raisons du dernier rapport du contrôle
//     (C1 : « lignes non rendues 84-272 », « aucune plage déclarée »…) et demande les relectures
//     réelles des éléments manquants, par la lecture officielle (`nl -ba <chemin absolu> | sed -n 'a,bp'`) ;
//   - confronte chaque ligne déclarée lue (plages moins masquées, établies par le contrôle :
//     declaredReadings) aux lectures natives du journal (readingErrors) : commande de forme
//     officielle reconnue sur la chaîne entière (readingCommand, aucun shell interprété ni exécuté),
//     exit_code 0 et status « completed », chemin commandé = même fichier physique que la lecture
//     déclarée (realpath), sortie rendant exactement les lignes de la plage, égales au fichier. Une
//     plage reconstruite, une sortie sans numéros, une commande échouée ou un autre fichier au
//     contenu identique ne prouvent rien ;
//   - trace l'exigence (`exige`) : --verifier l'applique ensuite, même sans --exiger, refuse une
//     réponse finale en deçà et recompte la preuve de lecture sur le flux complet.
// Une lecture réellement impossible reste nommée par l'agent : la réponse reste partielle, la borne
// arrête la session (borne_atteinte) et la vérification échoue (code 1), sans boucle.
// Limites déclarées : la preuve repose sur les champs command, exit_code, status et
// aggregated_output écrits par la CLI dans son journal, pas sur la vue du modèle (une sortie tronquée
// pour le modèle mais complète au journal reste comptée) ; le fichier est confronté dans son état au
// moment du contrôle, pas à celui de la lecture ; une ligne-délimiteur de `nl` (`\:`) fait refuser
// la sortie ; toute autre forme de lecture, même exacte, n'est pas reconnue.
//
// `--extraire <claude|codex> <flux>` écrit sur stdout, à l'octet, la réponse finale native du flux
// (champ result du dernier événement result ; texte du dernier agent_message terminé), ou sort en 1.
//
// Voie Claude Wiki (`--transport structured_output`, lanceur `claude-wiki`). La réponse est livrée
// par l'outil natif StructuredOutput, imposé par `claude --json-schema` (schéma : `--schema`, objet
// racine plat : la CLI refuse oneOf à la racine ; chaque segment, union anyOf imbriquée de trois
// objets à un seul champ requis). Deux formes exclusives (wikiRender) : `segments`
// et `manifeste` (le bloc final en objet, écrit une seule fois ; prose en textes littéraux et
// références typées à l'original ou à la proposition d'une relecture par son id ; la garde compose
// le document mécaniquement), ou la forme historique, le seul champ `markdown` (chaîne opaque).
// Le hook Stop ne reçoit alors pas de last_assistant_message : la garde est un hook PreToolUse sur
// StructuredOutput, qui reçoit `tool_input` décodé une fois par la CLI (constaté sur Claude Code
// 2.1.332). Même contrôle strict, mêmes originaux fixés, même borne, sur le document composé ; une
// reprise est un refus natif (permissionDecision « deny », motif renvoyé au modèle en tool_result
// is_error), et l'agent rappelle l'outil dans la même session. Livrée, forme historique :
// {"continue":true}, sans permissionDecision (aucune permission accordée) ; nouvelle forme : le
// document contrôlé en entrée effective (updatedInput {markdown}), sans permissionDecision, que la
// CLI rend en structured_output (sondes 2 et 4 sur 2.1.332). Rien n'est décodé de nouveau ni réparé :
// les octets UTF-8 du document sont la livraison. La consigne de transport est dans les
// descriptions du schéma (WIKI_SCHEMA, WIKI_ENCODAGE) : l'invite de l'appelant ne porte que sa tâche.
// Borne définitive : au plus MAX_REPRISES + 1 appels contrôlés. Borne atteinte, entrée non
// contrôlable, ou appel qui suit une décision terminale (« hors_borne », même valide) : refus de
// l'appel et arrêt natif de la session ({"continue":false,"stopReason":…} avec le deny), code 0 ;
// aucune réponse n'aboutit et le compte des traces ne repart jamais de zéro. Chaque refus trace son
// motif (`motif`).
// `--extraire claude-wiki <flux>` écrit le champ markdown du terminal natif réussi
// (structuredFromStream), après avoir rejoué l'entrée brute de l'assistant (tool_use du flux) par
// wikiRender : le document rejoué doit être structured_output.markdown à l'octet ;
// `--verifier … --structure <flux>` le confronte en plus aux traces : historique exact (zéro à
// MAX_REPRISES « reprise » puis une « livree »), une trace par appel, même ordre, mêmes octets que
// le document rejoué de l'appel, même forme, même session ; chaque refus tracé = tool_result natif
// en erreur portant son motif à l'octet ; l'acceptation = l'appel réussi.
// Limite : la trace du hook, le tool_use du flux, structured_output et result viennent tous de la
// même lecture par la CLI de l'appel du modèle ; leur accord prouve que le texte contrôlé est celui
// que la CLI livre, pas que le modèle a encodé en JSON ce qu'il voulait écrire.
// Exhaustivité des lectures (§10, `lectures` : une entrée par fichier lu). Avec `--structure <flux>`
// (hook ; lanceur : EDITORIAL_REVIEW_STRUCTURE, le flux stream-json écrit au fil de l'eau, la session
// pouvant être sans transcript persistant), la garde relève dans le flux les fichiers rendus par un
// appel Read réussi de la session avant l'appel contrôlé (claudeReads) et exige une entrée de
// lectures[] pour chacun, par identité physique (omittedReads) ; sinon reprise, dans la même borne,
// motif = chemins, appels et lignes rendues, sans contenu. --verifier --structure recompte de même
// jusqu'à l'appel terminal. Le relevé s'appuie sur l'ordre constaté sur 2.1.332 : le tool_use de
// l'appel est écrit au flux avant le lancement du hook ; flux illisible, d'une autre session ou sans
// cet appel : non contrôlée, session arrêtée. Sans --structure, le hook garde l'ancien comportement
// (aucun relevé) et seule la vérification le fait. Limites : seule l'existence de l'entrée est
// exigée (plages et sections restent au contrôle) ; un rendu non textuel (image, PDF, notebook) ou
// vide n'est pas exigible quand les métadonnées propres au résultat (tool_use_result d'un événement à
// un seul tool_result) le disent ; sans elles, seul un contenu fait uniquement de blocs image ou
// document ne l'est pas, et tout autre rendu (texte, mixte, indéterminé, vide, notebook) reste
// exigible ; une lecture avant compaction reste une lecture de la session.
//
// Sortie du hook, identique pour les deux CLI : code 0 avec un objet JSON sur stdout, toujours
// ({"decision":"block","reason":…} pour une reprise, {"continue":true} sinon) ; code 1, stdout
// vide et cause sur stderr si l'entrée n'est pas contrôlable (arrêt laissé, trace « non_controlee ») ;
// jamais 2, qu'un hook Stop lit comme un blocage. Voie Claude Wiki : refus et arrêt décrits plus haut.
//
// Usage :
//   editorial-review-stop-gate.mjs --traces <dossier> --root <dossier>... [--journal <flux> [--exiger appliquee]]   (hook Stop)
//   editorial-review-stop-gate.mjs --traces <dossier> --root <dossier>... --transport structured_output [--structure <flux>]   (hook PreToolUse)
//   editorial-review-stop-gate.mjs --env                         (hook, paramètres du lanceur)
//   editorial-review-stop-gate.mjs --traces <dossier> --root <dossier>... [--journal <flux> [--exiger appliquee] | --structure <flux>] --verifier <fichier>
//   editorial-review-stop-gate.mjs --extraire <claude|codex|claude-wiki> <flux>
//   editorial-review-stop-gate.mjs --schema                      (schéma JSON de la voie Claude Wiki)
// --env lit EDITORIAL_REVIEW_TRACES, EDITORIAL_REVIEW_ROOTS (dossiers séparés par « : ») et, s'ils
// sont définis, EDITORIAL_REVIEW_JOURNAL, EDITORIAL_REVIEW_TRANSPORT (structured_output),
// EDITORIAL_REVIEW_STRUCTURE (avec ce transport seulement) et
// EDITORIAL_REVIEW_EXIGE (appliquee, avec le journal seulement ; autre valeur : code 1, aucune
// trace) : la commande du hook reste la même d'une session à l'autre.
// Un dossier de traces par exécution native. Vérification : 0 appliquee, 3 partielle (jamais sous
// --exiger appliquee), 1 sinon.
// =============================================================================
import { createHash } from "node:crypto";
import { existsSync, mkdirSync, readdirSync, readFileSync, realpathSync, writeFileSync } from "node:fs";
import { isAbsolute, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

import { checkOutput, declaredReadings, submittedOriginals } from "./check-editorial-review.mjs";

export const MAX_REPRISES = 2;
// Niveau qu'un appelant peut exiger (`--exiger`, lanceur `codex --exiger appliquee`). Sans
// exigence, une relecture partielle reste livrable, comme avant.
export const NIVEAUX = new Set(["appliquee"]);
// Voie Claude Wiki : champ markdown, chaîne opaque (forme historique, et seule forme de
// structured_output). Le schéma est donné à `claude --json-schema` par le lanceur (`--schema`) ; la
// garde et l'extraction exigent les mêmes formes (wikiRender).
export const WIKI_FIELD = "markdown";
export const WIKI_TOOL = "StructuredOutput";
// Consigne de transport générique, portée par le schéma natif (description lue par le modèle avec
// l'outil) et reprise dans les motifs de refus : l'appelant ne donne que sa tâche. Aucune barre
// oblique inverse n'y figure, pour qu'elle se lise de même dans le schéma sérialisé.
// La valeur décodée est le document, pas sa sérialisation JSON (recette R33, livraison 3 : document
// entier mis entre guillemets, sauts de ligne écrits en séquences, aucun saut réel).
export const WIKI_ENCODAGE =
  "la valeur de ce champ est le document lui-même, caractère pour caractère, pas une représentation JSON du document : elle commence par le premier caractère affiché, ses sauts de ligne sont de vrais sauts de ligne, elle n'est ni mise entre guillemets ni sérialisée une seconde fois. Seul l'appel l'encode, une fois : ce que JSON exige (guillemet, barre oblique inverse, saut de ligne, tabulation et autres caractères de contrôle) et tout caractère d'espacement ou invisible non ASCII voulu s'y écrivent par leur séquence d'échappement JSON (pour un caractère non ASCII : barre oblique inverse, lettre u, quatre chiffres hexadécimaux), que le décodage de l'appel rend en ce caractère même. Exemple : le document de deux lignes « Titre » puis « Texte » a pour valeur décodée 11 caractères, Titre, un saut de ligne, Texte ; la valeur guillemet, Titre, barre oblique inverse, lettre n, Texte, guillemet afficherait ces signes en clair sur une seule ligne. Une séquence voulue en clair dans le document (dans un bloc de code, par exemple) y reste en clair : sa barre oblique inverse est échappée une seule fois dans l'appel";
// Forme native du rendu (voie Claude Wiki) : le manifeste (bloc final, en objet) et la prose en
// segments. La garde compose le document, mécaniquement : prose (segments mis bout à bout), deux
// sauts de ligne, puis le bloc ```json du manifeste sérialisé par JSON.stringify(manifeste, null, 2).
// Un segment de prose est un texte littéral, ou une référence typée (original, proposition) à une
// relecture du manifeste par son id : la valeur du manifeste y est placée telle quelle, une seule
// source pour les deux affichages.
export const WIKI_SEGMENTS = "segments";
export const WIKI_MANIFESTE = "manifeste";
const SEGMENT_TEXTE = "texte";
const SEGMENT_REFS = ["original", "proposition"];
export const WIKI_SCHEMA = {
  type: "object",
  description: `Seul canal de livraison de la réponse finale : un appel à ${WIKI_TOOL}. Rien d'autre n'est affiché. Forme attendue : les deux champs ${WIKI_SEGMENTS} et ${WIKI_MANIFESTE}, sans autre champ ; la réponse affichée est la prose des segments, deux sauts de ligne, puis le bloc final, que la garde écrit depuis le manifeste. Forme historique, encore admise : le seul champ ${WIKI_FIELD}, réponse entière. Jamais les deux formes dans un même appel. Un appel refusé n'est pas livré ; son motif dit quoi corriger : redonner alors la réponse entière corrigée par un nouvel appel. Un arrêt de session met fin à la livraison.`,
  properties: {
    [WIKI_SEGMENTS]: {
      type: "array",
      description: `Prose de la réponse, avant le bloc final, en segments mis bout à bout dans l'ordre, sans rien ajouter entre eux ; au moins un segment. Chaque segment est un objet à un seul champ, l'une des trois formes ${SEGMENT_TEXTE}, ${SEGMENT_REFS.join(" ou ")} : les deux autres clés sont omises, jamais écrites, pas même avec la valeur null ; une clé en trop, même null, fait refuser l'appel. ${SEGMENT_TEXTE} : chaîne non vide, écrite telle qu'elle s'affiche, sauts de ligne et blancs compris ; l'appel l'encode une seule fois, ses sauts de ligne sont de vrais sauts de ligne. original ou proposition : l'identifiant (id) d'une relecture du manifeste ; la garde place à cet endroit, caractère pour caractère, le texte reproduit de son original (original.texte) ou sa proposition, sans que la prose les recopie. Un original désigné par chemin, sans texte reproduit, ne s'affiche pas par référence. Le bloc final ne figure jamais dans les segments.`,
      // Union imbriquée de trois formes exclusives : chacune a un seul champ chaîne, requis, et
      // aucun autre (additionalProperties false) ; aucune valeur n'en satisfait deux. anyOf, et non
      // oneOf : seul anyOf figure parmi les mots-clés de la dérivation stricte de la CLI (constaté
      // sur Claude Code 2.1.332) ; la validation Ajv de la CLI l'applique de même. La garde reste
      // seule juge (wikiRender) : chaîne non vide, référence résolue.
      items: {
        description: `Un segment : exactement un des trois champs ${SEGMENT_TEXTE}, ${SEGMENT_REFS.join(", ")} ; les autres clés omises, jamais null.`,
        anyOf: [SEGMENT_TEXTE, ...SEGMENT_REFS].map((champ) => ({
          type: "object",
          description: `Segment ${champ} : le seul champ ${champ}, chaîne ; ${[SEGMENT_TEXTE, ...SEGMENT_REFS].filter((c) => c !== champ).join(" et ")} omis, pas même null.`,
          properties: { [champ]: { type: "string" } },
          required: [champ],
          additionalProperties: false,
        })),
      },
    },
    [WIKI_MANIFESTE]: {
      type: "object",
      description: `Le bloc final JSON de la réponse (contrat editorial-review), en objet, écrit une seule fois : la garde le sérialise tel quel, indenté de deux espaces, dans un bloc de code json après la prose. Ses valeurs sont la source des références des segments. L'auteur reste responsable de chacune : rien n'y est ajouté, déduit ni corrigé.`,
    },
    [WIKI_FIELD]: {
      type: "string",
      description: `Forme historique, exclusive des deux autres champs. Réponse finale entière, exactement telle qu'elle doit être affichée, du premier au dernier caractère, bloc final compris, sans rien ajouter ni retirer à la fin ; ni résumé, ni chemin de fichier, ni renvoi à une réponse précédente, ni enveloppe ajoutée. Chaîne opaque : ${WIKI_ENCODAGE}.`,
    },
  },
  additionalProperties: false,
};
// Native : préfixe du tool_result d'un appel refusé par un hook PreToolUse (Claude Code 2.1.332,
// sondes A et B), suivi du motif du refus tel que la garde l'a donné.
export const WIKI_DENY_PREFIX = `PreToolUse:${WIKI_TOOL} hook error: `;
const isPlain = (v) => v !== null && typeof v === "object" && !Array.isArray(v);
// Identifiants qu'une référence ne désigne jamais : propriétés héritées d'un objet JavaScript.
const IDS_SPECIAUX = new Set(["__proto__", "constructor", "prototype"]);

// Entrée d'un appel à StructuredOutput, telle que décodée une fois par la CLI (tool_input du hook,
// input du tool_use du flux) : { markdown, forme } ou { erreur }. Forme historique : un seul champ
// markdown (chaîne), rendu tel quel. Nouvelle forme : exactement segments et manifeste ; chaque
// référence désigne une seule relecture du manifeste, et son original reproduit (texte) ou sa
// proposition (chaîne) ; aucun fichier n'est lu, rien n'est décodé, normalisé ni complété. Forme
// mixte, incomplète, champ inconnu, segment vide ou à plusieurs champs, référence orpheline,
// ambiguë (id porté par plusieurs relectures) ou à un identifiant spécial : erreur, jamais un rendu.
// La même fonction sert au hook et au rejeu de chaque appel depuis le flux natif (--verifier,
// --extraire) : la composition est déterministe et se recalcule sur l'entrée brute de l'assistant.
export function wikiRender(v) {
  if (!isPlain(v)) return { erreur: "objet attendu" };
  const keys = Object.keys(v);
  const inconnus = keys.filter((key) => ![WIKI_FIELD, WIKI_SEGMENTS, WIKI_MANIFESTE].includes(key));
  if (inconnus.length) return { erreur: `champ(s) inconnu(s) ${inconnus.map((key) => JSON.stringify(key)).join(", ")}` };
  if (keys.includes(WIKI_FIELD)) {
    if (keys.length !== 1) return { erreur: `forme mixte : ${WIKI_FIELD} avec ${keys.filter((key) => key !== WIKI_FIELD).join(" et ")}` };
    return typeof v[WIKI_FIELD] === "string" ? { markdown: v[WIKI_FIELD], forme: WIKI_FIELD } : { erreur: `${WIKI_FIELD} n'est pas une chaîne` };
  }
  if (keys.length !== 2) return { erreur: `forme incomplète : ${WIKI_SEGMENTS} et ${WIKI_MANIFESTE} attendus ensemble${keys.length ? `, seul ${keys[0]} reçu` : ", aucun champ reçu"}` };
  const { [WIKI_SEGMENTS]: segments, [WIKI_MANIFESTE]: manifeste } = v;
  const erreurs = [];
  if (!isPlain(manifeste)) erreurs.push(`${WIKI_MANIFESTE} n'est pas un objet`);
  if (!Array.isArray(segments) || segments.length === 0) erreurs.push(`${WIKI_SEGMENTS} n'est pas une liste non vide`);
  if (erreurs.length) return { erreur: erreurs.join(" ; ") };
  const relectures = Array.isArray(manifeste.relectures) ? manifeste.relectures : null;
  const parts = [];
  segments.forEach((s, n) => {
    const at = `segment ${n + 1}`;
    const champs = isPlain(s) ? Object.keys(s) : null;
    if (champs === null || champs.length !== 1 || ![SEGMENT_TEXTE, ...SEGMENT_REFS].includes(champs[0])) {
      erreurs.push(`${at} : objet à un seul champ ${SEGMENT_TEXTE}, ${SEGMENT_REFS.join(" ou ")} attendu`);
      return;
    }
    const [champ] = champs;
    const valeur = s[champ];
    if (typeof valeur !== "string" || valeur === "") {
      erreurs.push(`${at} : ${champ} n'est pas une chaîne non vide`);
      return;
    }
    if (champ === SEGMENT_TEXTE) {
      parts.push(valeur);
      return;
    }
    if (valeur !== valeur.trim() || IDS_SPECIAUX.has(valeur)) {
      erreurs.push(`${at} : identifiant ${JSON.stringify(valeur)} non admis pour une référence`);
      return;
    }
    const cibles = relectures === null ? [] : relectures.filter((r) => isPlain(r) && r.id === valeur);
    if (cibles.length !== 1) {
      erreurs.push(`${at} : ${champ} ${JSON.stringify(valeur)} ${cibles.length === 0 ? "orpheline, aucune relecture du manifeste ne porte cet id" : `ambiguë, ${cibles.length} relectures du manifeste portent cet id`}`);
      return;
    }
    const [rel] = cibles;
    if (champ === "proposition") {
      if (typeof rel.proposition === "string" && rel.proposition !== "") parts.push(rel.proposition);
      else erreurs.push(`${at} : la relecture ${JSON.stringify(valeur)} n'a pas de proposition (chaîne non vide)`);
      return;
    }
    if (isPlain(rel.original) && typeof rel.original.texte === "string" && rel.original.texte !== "") parts.push(rel.original.texte);
    else erreurs.push(`${at} : l'original de la relecture ${JSON.stringify(valeur)} n'a pas de texte reproduit (original.texte) ; un original désigné par chemin ne s'affiche pas par référence, aucun fichier n'est lu pour le rendu`);
  });
  if (erreurs.length) return { erreur: erreurs.join(" ; ") };
  return { markdown: `${parts.join("")}\n\n\`\`\`json\n${JSON.stringify(manifeste, null, 2)}\n\`\`\`\n`, forme: WIKI_SEGMENTS };
}
// Forme historique seule : structured_output et sa sérialisation restent un objet à un seul champ markdown.
const soleField = (v) => (isPlain(v) && Object.keys(v).length === 1 && typeof v[WIKI_FIELD] === "string" ? v[WIKI_FIELD] : null);
const LIVRABLE = new Set(["appliquee", "partielle"]);
const ALLOW = `${JSON.stringify({ continue: true })}\n`;
// Voie Claude Wiki, nouvelle forme livrée : le document composé et contrôlé devient l'entrée
// effective de l'appel (updatedInput, sans permissionDecision : aucune permission accordée). Relevé
// sur 2.1.332 (sondes 2 et 4) : structured_output = updatedInput, result = sa sérialisation, le
// tool_use du flux garde l'entrée brute de l'assistant.
const rendu = (markdown) => `${JSON.stringify({ hookSpecificOutput: { hookEventName: "PreToolUse", updatedInput: { [WIKI_FIELD]: markdown } } })}\n`;
// Voie Claude Wiki, décision terminale sans livraison : refus de l'appel et arrêt natif de la
// session (continue false ; sonde B sur 2.1.332 : aucun nouvel appel, result sans structured_output,
// terminal_reason « hook_stopped »).
const arret = (reason, k) =>
  `${JSON.stringify({ continue: false, stopReason: `editorial-review : livraison ${k} non livrée, session arrêtée par la garde`, hookSpecificOutput: { hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: reason } })}\n`;
const sha256 = (buf) => createHash("sha256").update(buf).digest("hex");
const CHECKER = fileURLToPath(new URL("./check-editorial-review.mjs", import.meta.url));
// Mot shell : tel quel s'il ne contient que des caractères sûrs, sinon entre apostrophes (une
// apostrophe interne devient '\'').
const shq = (s) => (/^[\w@%+=:,./-]+$/.test(s) ? s : `'${s.replace(/'/g, "'\\''")}'`);
const REPORT_RE = /^editorial-review (\S+) — ([A-Z]+)\r?\nentrée : (\d+) o, sha256 ([0-9a-f]{64})$/gm;

// Zone de la sortie où lire le rapport d'une commande du contrôle. Avec --emit, le contrôle écrit la
// réponse acceptée inchangée sur stdout et son rapport sur stderr ; aggregated_output les agrège dans
// l'ordre d'arrivée, sans séparateur : une réponse sans saut final colle le rapport à son dernier
// caractère (recette du 1er décembre 2026, item_31), et REPORT_RE, ancré en début de ligne, ne l'y voit
// pas. Frontière prouvée : les `octets` premiers octets UTF-8 de la sortie ont exactement le sha256 de
// l'entrée ; le rapport se lit alors dans le suffixe seul, à partir de cette frontière (le texte de la
// réponse émise n'est jamais lu comme un rapport). Sinon (rapport d'abord, sortie séparée, réponse
// tronquée ou altérée, commande sans --emit) : sortie entière, comme avant. Rend { zone, frontiere }
// (frontiere : octet où commence la zone, ou null).
function reportZone(out, emit, { octets, sha256: empreinte }) {
  if (!emit || !Number.isInteger(octets) || octets <= 0) return { zone: out, frontiere: null };
  const b = Buffer.from(out, "utf8");
  if (b.length < octets || sha256(b.subarray(0, octets)) !== empreinte) return { zone: out, frontiere: null };
  return { zone: b.subarray(octets).toString("utf8"), frontiere: octets };
}

// Arguments de chaque invocation du contrôle dans une commande. Le corps d'un here-document (la
// réponse passée au contrôle) n'est pas une commande : une réponse qui cite « --emit » ne change pas
// la nature du passage. Le chemin du contrôle peut être entre apostrophes ou guillemets.
function invocations(command) {
  let cmd = command;
  const doc = cmd.match(/<<-?\s*[\\'"]*([A-Za-z_]\w*)/);
  if (doc) {
    const start = cmd.indexOf("\n", doc.index);
    if (start !== -1) {
      const end = cmd.slice(start).search(new RegExp(`\\n${doc[1]}(?=["'\\s;|&)]|$)`));
      cmd = cmd.slice(0, start) + (end === -1 ? "" : cmd.slice(start + end + 1 + doc[1].length));
    }
  }
  return [...cmd.matchAll(/check-editorial-review\.mjs['"]?((?:[ \t]+[^\s|;&<>()]+)*)/g)].map((m) => m[1]);
}

const flag = (args, re) => args.some((a) => new RegExp(`(^|[\\s'"])(${re})(?=[\\s'"=]|$)`).test(a));

// Commandes du contrôle relevées dans le flux natif, avec la ligne de leur item.started (debut) et
// de leur item.completed (fin), liées ou non à la réponse `entree`.
export function controlCommands(journal, entree, version) {
  const seen = new Map();
  let illisibles = 0;
  journal.split("\n").forEach((line, n) => {
    if (!line.trim()) return;
    let ev = null;
    try {
      ev = JSON.parse(line);
    } catch {
      illisibles += 1;
      return;
    }
    const started = ev && ev.type === "item.started";
    const item = ev && (started || ev.type === "item.completed") && ev.item && ev.item.type === "command_execution" ? ev.item : null;
    if (!item || typeof item.command !== "string" || invocations(item.command).length === 0) return;
    const id = typeof item.id === "string" && item.id ? item.id : null;
    const key = id ?? `ligne-${n + 1}`;
    if (!seen.has(key)) seen.set(key, { id, debut: null, fin: null, doublon: false, command: item.command, item: null });
    const c = seen.get(key);
    const slot = started ? "debut" : "fin";
    if (c[slot] !== null || c.command !== item.command) c.doublon = true;
    else c[slot] = n + 1;
    if (!started) c.item = item;
  });
  const commandes = [...seen.entries()].map(([key, c]) => {
    const args = invocations(c.command);
    const code = c.item && Number.isInteger(c.item.exit_code) ? c.item.exit_code : null;
    const out = c.item && typeof c.item.aggregated_output === "string" ? c.item.aggregated_output : "";
    const emit = flag(args, "--emit");
    const { zone, frontiere } = reportZone(out, emit, entree);
    const lies = [...zone.matchAll(REPORT_RE)]
      .map(([, v, resultat, octets, empreinte]) => ({ version: v, resultat, octets: Number(octets), sha256: empreinte }))
      .filter((r) => r.octets === entree.octets && r.sha256 === entree.sha256);
    // Code rendu par le contrôle pour l'état lu : un rapport capturé ne suffit pas si la commande
    // s'est terminée autrement (échec, interruption, tube ou enchaînement après le contrôle).
    const livrable = lies.some((r) => r.version === version && ((r.resultat === "APPLIQUEE" && code === 0) || (r.resultat === "PARTIELLE" && code === 3)));
    return {
      commande: key,
      debut: c.debut,
      fin: c.fin,
      ordre_prouve: c.id !== null && c.debut !== null && c.fin !== null && c.debut < c.fin && !c.doublon,
      emit,
      // --emit : octet où le rapport suit la réponse émise, frontière prouvée (reportZone) ; sinon null.
      frontiere_emise: frontiere,
      aide: flag(args, "--help|-h") || code === 2,
      code,
      echec: code !== 0 && code !== 3,
      rapports_lies: lies.map((r) => `${r.version} ${r.resultat}`),
      accepte: emit && livrable,
      recu: !emit && livrable,
      rejete: lies.some((r) => r.resultat === "REJETEE"),
    };
  });
  return { commandes, illisibles };
}

const describeCommand = (c) =>
  `${c.commande} (${c.emit ? "--emit" : c.aide ? "aide ou usage" : "sans --emit"}, code ${c.code}, lignes ${c.debut ?? "?"}–${c.fin ?? "?"}, ${c.rapports_lies.length ? `rapport lié ${c.rapports_lies.join(", ")}` : "aucun rapport lié à cette réponse"})`;

export function deliveryErrors({ commandes, illisibles }, entree) {
  const erreurs = [];
  const cible = `cette réponse (${entree.octets} o, sha256 ${entree.sha256})`;
  const vus = commandes.length ? commandes.map(describeCommand).join(" ; ") : "aucune";
  if (illisibles) erreurs.push(`étape 6 : flux natif incomplet, ${illisibles} ligne(s) illisible(s) : ordre des passages non prouvé`);
  const sansOrdre = commandes.filter((c) => !c.ordre_prouve);
  if (sansOrdre.length) erreurs.push(`étape 6 : commande(s) du contrôle sans couple item.started puis item.completed identifié : ${sansOrdre.map((c) => c.commande).join(", ")} ; ordre des passages non prouvé`);
  if (erreurs.length) return erreurs;
  // Un REJETEE n'est pas définitif : après correction, nouveau passage complet (acceptation),
  // puis les deux passages de livraison. Seule compte une acceptation démarrée après lui.
  const rejet = commandes.filter((c) => c.rejete).sort((x, y) => x.fin - y.fin).at(-1);
  const acceptation = commandes.filter((c) => c.accepte && (!rejet || c.debut > rejet.fin)).sort((x, y) => x.fin - y.fin)[0];
  if (!acceptation && rejet) {
    return [`étape 6 : la commande ${rejet.commande} rend REJETEE pour ${cible} et aucune acceptation par --emit n'a démarré après elle : correction et nouveau passage complet exigés, puis les deux passages de livraison ; commandes du contrôle relevées : ${vus}`];
  }
  if (!acceptation) return [`étape 6 : aucune acceptation par --emit de ${cible} ; commandes du contrôle relevées : ${vus}`];
  const apres = commandes.filter((c) => !c.emit && !c.aide && !c.echec && c.debut > acceptation.fin).sort((x, y) => x.debut - y.debut);
  let finMax = 0;
  for (const [i, c] of apres.entries()) {
    if (i > 0 && c.debut < finMax) erreurs.push(`étape 6 : ${c.commande} démarre avant la fin d'une commande précédente du contrôle : lancées en parallèle, « l'une après l'autre » non prouvé`);
    finMax = Math.max(finMax, c.fin);
  }
  if (apres.length < 2) {
    erreurs.push(`étape 6 : ${apres.length} commande(s) du contrôle sans --emit terminée(s) en code 0 ou 3 après l'acceptation de ${cible} par ${acceptation.commande} ; deux exigées, lancées l'une après l'autre ; commandes du contrôle relevées : ${vus}`);
  } else if (!apres.some((c) => c.recu)) {
    erreurs.push(`étape 6 : aucun passage reçu pour ${cible} parmi ${apres.map((c) => c.commande).join(", ")} (refus plus conservateur que le contrat, qui livrerait en relecture partielle) ; commandes du contrôle relevées : ${vus}`);
  }
  return erreurs;
}

// Forme officielle d'une lecture prouvable, reconnue sur la chaîne entière de la commande native,
// sans interpréter de shell : `nl -ba <chemin absolu>`, éventuellement suivi de `| sed -n 'a,bp'`
// (plage entre apostrophes ou nue), rien d'autre. Chemin absolu : mot sûr (`/[\w@%+=:,./-]*`) ou
// entre apostrophes (espaces admises). L'enveloppe native de Codex (`<shell> -lc '<script>'`, ou
// `"<script>"` sans `"`, `$`, `` ` `` ni `\`, dont le contenu reste littéral) est retirée ; tout autre
// forme (chemin relatif, enchaînement, redirection, plusieurs fichiers, autre outil) ne prouve rien.
const ENVELOPPE_RE = /^(?:\/[\w./-]*\/)?(?:bash|zsh|sh) +-lc +(?:'([^']*)'|"([^"$`\\]*)")$/;
const LECTURE_RE = /^nl +-ba +(\/[\w@%+=:,./-]*|'\/[^']*') *(?:\| *sed +-n +(?:'(\d+),(\d+)p'|(\d+),(\d+)p))?$/;
export function readingCommand(command) {
  if (typeof command !== "string") return null;
  const env = command.match(ENVELOPPE_RE);
  const m = (env ? (env[1] ?? env[2]) : command).match(LECTURE_RE);
  if (!m) return null;
  const chemin = m[1].startsWith("'") ? m[1].slice(1, -1) : m[1];
  const debut = Number(m[2] ?? m[4] ?? 1);
  const fin = m[3] ?? m[5];
  if (debut < 1 || (fin !== undefined && Number(fin) < debut)) return null;
  return { chemin, debut, fin: fin === undefined ? Infinity : Number(fin) };
}

// Lectures natives du flux : item.completed de type command_execution, de forme officielle
// (readingCommand), terminé par la CLI avec exit_code 0 (entier) et status « completed » ; un statut
// textuel seul ne prouve rien. Sortie relevée ligne à ligne (`nl -ba` : espaces, numéro, tabulation,
// ligne telle quelle) ; une ligne non numérotée rend la sortie non conforme (`conforme: false`).
// Une ligne illisible du flux n'apporte aucune preuve (deliveryErrors la relève déjà).
export function nativeReadings(journal) {
  const lectures = [];
  for (const line of journal.split("\n")) {
    if (!line.trim()) continue;
    let ev = null;
    try {
      ev = JSON.parse(line);
    } catch {
      continue;
    }
    const item = ev && ev.type === "item.completed" && ev.item && ev.item.type === "command_execution" ? ev.item : null;
    const forme = item && readingCommand(item.command);
    if (!forme || item.exit_code !== 0 || item.status !== "completed" || typeof item.aggregated_output !== "string") continue;
    const brut = item.aggregated_output.endsWith("\n") ? item.aggregated_output.slice(0, -1) : item.aggregated_output;
    const lignes = [];
    let conforme = true;
    for (const l of brut === "" ? [] : brut.split("\n")) {
      const n = l.match(/^ *(\d+)\t/);
      if (n) lignes.push({ n: Number(n[1]), texte: l.slice(n[0].length) });
      else conforme = false;
    }
    lectures.push({ commande: typeof item.id === "string" ? item.id : null, ...forme, lignes, conforme });
  }
  return lectures;
}

// Lignes prouvées d'un fichier lu par une lecture native : le chemin commandé désigne le même
// fichier physique (realpath, alias réellement résolus) ; la sortie, conforme, rend exactement les
// lignes debut…min(fin, N) dans l'ordre, chacune égale, à l'octet, à celle du fichier. Sinon : aucune.
function provenLines(r, l, fichier) {
  let reel = null;
  try {
    reel = realpathSync(r.chemin);
  } catch {
    return [];
  }
  if (reel !== l.real || !r.conforme) return [];
  const attendues = Math.max(0, Math.min(r.fin, l.lignes) - r.debut + 1);
  if (r.lignes.length !== attendues) return [];
  return r.lignes.every(({ n, texte }, i) => n === r.debut + i && fichier[n - 1] === texte) ? r.lignes.map(({ n }) => n) : [];
}

const plagesDe = (nums) => {
  const out = [];
  let a = null;
  let prev = null;
  for (const n of [...nums].sort((x, y) => x - y)) {
    if (a !== null && n === prev + 1) {
      prev = n;
      continue;
    }
    if (a !== null) out.push(a === prev ? `${a}` : `${a}-${prev}`);
    a = prev = n;
  }
  if (a !== null) out.push(a === prev ? `${a}` : `${a}-${prev}`);
  return out;
};

export const LECTURE_OFFICIELLE = "nl -ba <chemin absolu> | sed -n 'a,bp'";

// Preuve de lecture, exigée seulement quand l'appelant exige « appliquee » : chaque ligne déclarée
// lue (plages moins masquées, établies par le contrôle) doit être rendue par une lecture native de
// ce fichier (nativeReadings, provenLines). Preuve = union des lectures prouvées. Un autre fichier
// au contenu identique, une commande échouée ou d'une autre forme ne prouvent rien ; rien n'est
// reconstruit, aucune commande du journal n'est exécutée.
export function readingErrors(message, journal, roots) {
  const lectures = declaredReadings(message, { roots, strict: true });
  if (lectures === null) return ["lectures : aucun bloc final lisible, lignes déclarées lues non confrontées au journal natif"];
  const natives = nativeReadings(journal);
  const erreurs = [];
  // Fichier introuvable : le contrôle le relève déjà (C1).
  for (const l of lectures.filter((x) => x.abs !== null)) {
    const fichier = l.texte.split("\n");
    const prouvees = new Set(natives.flatMap((r) => provenLines(r, l, fichier)));
    const manque = [...l.couvertes].filter((n) => !prouvees.has(n));
    if (manque.length) {
      erreurs.push(`lectures[${l.index}] ${l.chemin} : ligne(s) ${plagesDe(manque).join(", ")} déclarée(s) lue(s) sans lecture native prouvée de ce fichier (commande seule « ${LECTURE_OFFICIELLE} » sur ${l.abs}, code 0, sortie complète égale au fichier)`);
    }
  }
  return erreurs;
}

// Voie Claude Wiki : lectures natives de l'outil Read relevées dans le flux stream-json de la
// session, avant l'appel `jusqua` à StructuredOutput (tool_use_id de l'appel contrôlé) ; rien de ce
// qui le suit n'est lu. Chaque ligne relevée est un objet JSON de la session `session`, sinon échec
// (flux illisible ou étranger : aucune preuve). Une lecture compte si un tool_use Read de cette
// session, de chemin identifié, a un tool_result après lui, d'is_error absent ou faux : refus et
// échecs (is_error vrai) ne comptent pas, ni Glob, Grep, Skill ou un autre outil ; un tool_use_id
// rejoué (compaction) ne compte qu'une fois. Ne sont pas exigibles non plus : un rendu natif d'un
// autre type que texte (image, PDF, notebook, inchangé) et un rendu de zéro ligne. Sans métadonnées
// propres au résultat (plusieurs tool_result dans l'événement, ou tool_use_result absent), le type se
// lit sur le seul contenu de ce tool_result : non textuel seulement si chacun de ses blocs est d'un
// type explicitement non textuel (image, document) ; texte, mixte ou indéterminé reste exigible
// (contrôle fermé). Aucune déduction par l'extension du chemin. Chemin = celui de
// l'entrée du tool_use (sinon file.filePath du rendu), relatif résolu sur le cwd du dernier system
// init qui le précède ; identité = realpath, à défaut le chemin résolu ; aucun fichier n'est lu.
// Plage = lignes rendues (tool_use_result.file : startLine, numLines), connue seulement si l'événement
// ne porte que ce tool_result ; la ligne vide que Read numérote après le saut final n'en fait pas
// partie (contenu fini par un saut, plage close sur totalLines). Rend { cwd, lectures }.
export const READ_TOOL = "Read";
const identite = (p) => {
  try {
    return realpathSync(p);
  } catch {
    return resolve(p);
  }
};
const RENDUS_NON_TEXTE = new Set(["image", "document"]);
const rendNonTexte = (content) => Array.isArray(content) && content.length > 0 && content.every((b) => isPlain(b) && RENDUS_NON_TEXTE.has(b.type));
export function claudeReads(text, { session, jusqua }) {
  const appels = new Map();
  const vus = new Set();
  const lectures = [];
  let cwd = null;
  let ancre = false;
  const lignes = text.split("\n");
  for (let n = 0; n < lignes.length && !ancre; n += 1) {
    if (!lignes[n].trim()) continue;
    let ev;
    try {
      ev = JSON.parse(lignes[n]);
    } catch {
      throw new Error(`ligne ${n + 1} du flux illisible`);
    }
    if (!isPlain(ev) || ev.session_id !== session) throw new Error(`ligne ${n + 1} : événement sans session attestée ou d'une autre session que ${session}`);
    if (ev.type === "system" && ev.subtype === "init") cwd = typeof ev.cwd === "string" && isAbsolute(ev.cwd) ? ev.cwd : null;
    const contenu = isPlain(ev.message) && Array.isArray(ev.message.content) ? ev.message.content.filter(isPlain) : [];
    if (ev.type === "assistant") {
      for (const c of contenu.filter((x) => x.type === "tool_use")) {
        if (c.name === WIKI_TOOL && c.id === jusqua) ancre = true;
        else if (c.name === READ_TOOL && typeof c.id === "string" && !vus.has(c.id)) {
          vus.add(c.id);
          appels.set(c.id, { input: c.input, cwd, ligne: n + 1 });
        }
      }
    }
    if (ev.type !== "user") continue;
    const resultats = contenu.filter((x) => x.type === "tool_result");
    for (const c of resultats.filter((x) => appels.has(x.tool_use_id))) {
      const a = appels.get(c.tool_use_id);
      appels.delete(c.tool_use_id);
      if ("is_error" in c && typeof c.is_error !== "boolean") throw new Error(`ligne ${n + 1} : tool_result de ${c.tool_use_id} à is_error mal typé`);
      if (c.is_error === true) continue;
      const meta = resultats.length === 1 && isPlain(ev.tool_use_result) ? ev.tool_use_result : null;
      if (meta && typeof meta.type === "string" && meta.type !== "text") continue;
      if (meta === null && rendNonTexte(c.content)) continue;
      const file = meta && isPlain(meta.file) ? meta.file : null;
      const chemin = isPlain(a.input) && typeof a.input.file_path === "string" && a.input.file_path ? a.input.file_path : file && typeof file.filePath === "string" && file.filePath ? file.filePath : null;
      if (chemin === null) throw new Error(`ligne ${n + 1} : lecture ${c.tool_use_id} réussie sans chemin identifiable`);
      if (!isAbsolute(chemin) && a.cwd === null) throw new Error(`ligne ${a.ligne} : lecture ${c.tool_use_id} de chemin relatif sans cwd de session (system init)`);
      let plage = null;
      if (file && Number.isInteger(file.startLine) && Number.isInteger(file.numLines) && file.startLine >= 1) {
        let fin = file.startLine + file.numLines - 1;
        if (typeof file.content === "string" && file.content.endsWith("\n") && fin === file.totalLines) fin -= 1;
        if (fin < file.startLine) continue;
        plage = { debut: file.startLine, fin };
      }
      lectures.push({ tool_use_id: c.tool_use_id, chemin, identite: identite(isAbsolute(chemin) ? chemin : resolve(a.cwd, chemin)), plage });
    }
  }
  if (!ancre) throw new Error(`appel ${jusqua} à ${WIKI_TOOL} absent du flux natif : lectures antérieures non établies`);
  return { cwd, lectures };
}

// §10, `lectures` : « une entrée par fichier lu ». Fichiers rendus par Read (claudeReads) qu'aucune
// entrée de lectures[] ne désigne, comparés par identité physique : entrée résolue comme le contrôle
// la résout (racines), ou, seulement si aucune racine ne la résout, relative au cwd de la session :
// une entrée désigne un seul fichier, celui de declaredReadings. Seule l'existence de l'entrée est
// exigée ici ; plages et sections restent jugées par le contrôle. Le diagnostic donne chemins, appels et
// lignes rendues, jamais le contenu lu ; si le premier chemin ouvert est relatif, même suivi d'un alias
// absolu, il ajoute le chemin absolu physique lu (identité), seul à désigner ce fichier quelles que
// soient racines et cwd, et ne le répète pas parmi les alias.
export function omittedReads(message, { cwd, lectures }, roots) {
  const declarees = declaredReadings(message, { roots, strict: true });
  if (declarees === null) return lectures.length ? ["aucun bloc final lisible : lectures de la session non confrontées à lectures[]"] : [];
  const connues = new Set();
  for (const d of declarees) {
    if (d.real) connues.add(d.real);
    else if (typeof d.chemin === "string" && d.chemin && (isAbsolute(d.chemin) || cwd)) connues.add(identite(resolve(cwd ?? "/", d.chemin)));
  }
  const omis = new Map();
  for (const l of lectures.filter((x) => !connues.has(x.identite))) {
    if (!omis.has(l.identite)) omis.set(l.identite, { chemins: [], appels: [], lignes: new Set(), inconnue: false });
    const o = omis.get(l.identite);
    if (!o.chemins.includes(l.chemin)) o.chemins.push(l.chemin);
    o.appels.push(l.tool_use_id);
    if (l.plage === null) o.inconnue = true;
    else for (let i = l.plage.debut; i <= l.plage.fin; i += 1) o.lignes.add(i);
  }
  return [...omis].map(([physique, o]) => {
    // Premier chemin relatif : le chemin à reporter est le chemin absolu physique, nommé tel, même si
    // un alias absolu suit ; il n'est pas répété parmi les alias.
    const physiqueIndique = !isAbsolute(o.chemins[0]);
    const alias = o.chemins.slice(1).filter((c) => !physiqueIndique || c !== physique);
    const precisions = [...(alias.length ? [`aussi ouvert comme ${alias.join(", ")}`] : []), ...(physiqueIndique ? [`chemin absolu physique lu : ${physique}`] : [])];
    const autres = precisions.length ? ` (${precisions.join(" ; ")})` : "";
    const lignes = o.lignes.size ? `lignes rendues ${plagesDe(o.lignes).join(", ")}${o.inconnue ? ", plus une lecture aux lignes non relevées" : ""}` : "lignes rendues non relevées dans le flux";
    return `${o.chemins[0]}${autres} : ${o.appels.length} lecture(s) Read réussie(s) (${o.appels.join(", ")}), ${lignes}`;
  });
}

// Motif de reprise quand l'appelant exige un niveau que la réponse n'atteint pas : diagnostic du
// dernier rapport du contrôle, condition par condition, puis lectures réelles à faire.
function exigenceMotif(report, erreursLecture, exige) {
  const conditions = Object.entries(report.conditions || {}).flatMap(([c, e]) => {
    if (e.calculee === "non_remplie") return [`  - ${c} : ${e.raisons.length ? e.raisons.join(" ; ") : "non remplie"}`];
    if (e.declaree === "non_remplie") return [`  - ${c} : déclarée non remplie dans la réponse, calculée ${e.calculee} par le contrôle : la remplir réellement, ou garder la limite réelle nommée`];
    return [];
  });
  return [
    ...(conditions.length ? ["Conditions non remplies, dernier rapport du contrôle sur cette réponse :", ...conditions] : []),
    ...(erreursLecture.length ? ["Lignes déclarées lues, confrontées aux lectures natives de la session (commande, code de sortie, fichier, lignes sorties) :", ...erreursLecture.map((e) => `  - ${e}`)] : []),
    `Niveau « ${exige} » exigé par l'appelant (editorial-review-native.sh --exiger ${exige}) : une relecture partielle n'est pas livrée à cet appelant. Pour chaque élément manquant, relire réellement le fichier concerné, une commande par plage, cette commande seule (sans cd, ;, &&, redirection ni autre fichier), chemin absolu (entre apostrophes s'il contient une espace), en plages contiguës assez courtes pour ne pas être tronquées, jusqu'à sa dernière ligne : ${LECTURE_OFFICIELLE}. Seule une telle lecture terminée en code 0, dont la sortie rend toutes les lignes de la plage, prouve ces lignes ; une sortie sans numéros (sed, cat, jq), renumérotée (sed | nl), d'un chemin relatif ou d'un autre fichier, même identique, n'en prouve aucune. Ne déclarer dans lectures que les plages ainsi rendues ; ne jamais reconstruire une plage après coup ni déclarer une condition remplie sans l'avoir remplie. Corriger ensuite la réponse et la repasser au contrôle. Une lecture ou une condition réellement impossible (outil absent, commande interdite, échec de l'outil) se nomme comme limite réelle : la réponse reste alors partielle et n'est pas livrée à cet appelant.`,
  ];
}

// Réponse finale native d'un flux : `result` du dernier événement result (Claude Code
// stream-json), texte du dernier agent_message terminé (codex exec --json). Ligne illisible : échec.
export function finalFromStream(kind, text) {
  let last = null;
  let found = false;
  text.split("\n").forEach((line, n) => {
    if (!line.trim()) return;
    let ev;
    try {
      ev = JSON.parse(line);
    } catch {
      throw new Error(`ligne ${n + 1} du flux illisible`);
    }
    if (kind === "claude" && ev && ev.type === "result") {
      found = true;
      last = typeof ev.result === "string" ? ev.result : null;
    } else if (kind === "codex" && ev && ev.type === "item.completed" && ev.item && ev.item.type === "agent_message") {
      found = true;
      last = typeof ev.item.text === "string" ? ev.item.text : null;
    }
  });
  if (!found) throw new Error(kind === "claude" ? "aucun événement result dans le flux" : "aucun agent_message terminé dans le flux");
  if (last === null) throw new Error(kind === "claude" ? "dernier événement result sans champ result" : "dernier agent_message sans texte");
  return last;
}

// Voie Claude Wiki : champ markdown du terminal natif réussi d'un flux `claude -p --output-format
// stream-json --json-schema`. Chaque ligne n'est lue qu'une fois par JSON.parse ; la chaîne n'est
// ensuite ni décodée ni réparée. Exigé, sinon échec (aucun choix d'un résultat ancien) :
//   - un seul événement result, en dernière ligne, subtype success, is_error false, terminal_reason
//     « completed » s'il est donné (un arrêt par hook, « hook_stopped », ne livre rien), d'une
//     session nommée ; chaque événement porte cette session ; un system init de cette session ;
//   - structured_output à un seul champ markdown (chaîne), et result, sa sérialisation JSON, égal ;
//   - permission_denials présent ; ses refus de StructuredOutput désignent des appels du flux ;
//   - les appels à StructuredOutput du flux (assistant/tool_use) ont chacun un seul tool_result
//     après eux, d'is_error booléen ou absent ; refusé (is_error true) si et seulement s'il est dans
//     permission_denials ; un seul réussi, le dernier appel, dont l'entrée brute rejouée par
//     wikiRender (seul champ markdown, ou segments et manifeste recomposés) est égale à
//     structured_output, à l'octet.
// Rend { markdown, session_id, tool_use_id, appels } (appels : { id, markdown, forme, erreur, refuse,
// retour }, dans l'ordre du flux ; markdown = document rejoué de l'entrée brute, null si elle est
// invalide ; retour = contenu texte du tool_result).
export function structuredFromStream(text) {
  const events = [];
  text.split("\n").forEach((line, n) => {
    if (!line.trim()) return;
    try {
      events.push({ ev: JSON.parse(line), ligne: n + 1 });
    } catch {
      throw new Error(`ligne ${n + 1} du flux illisible`);
    }
  });
  const isObj = (v) => v !== null && typeof v === "object" && !Array.isArray(v);
  if (!events.every((e) => isObj(e.ev))) throw new Error("événement du flux qui n'est pas un objet JSON");
  const results = events.filter((e) => e.ev.type === "result");
  if (results.length !== 1) throw new Error(`${results.length} événement(s) result : un seul attendu, en dernière ligne`);
  const [{ ev: r, ligne }] = results;
  if (events.at(-1).ev !== r) throw new Error(`événement result en ligne ${ligne} suivi d'autres événements : flux non terminé par le résultat natif`);
  if (r.subtype !== "success" || r.is_error !== false) throw new Error(`résultat natif en échec (subtype ${JSON.stringify(r.subtype)}, is_error ${JSON.stringify(r.is_error)})`);
  const session = typeof r.session_id === "string" && r.session_id ? r.session_id : null;
  if (session === null) throw new Error("résultat natif sans session_id");
  // Session attestée sur chaque événement (relevé sur 2.1.332 : tous portent session_id).
  const etrangers = events.filter((e) => e.ev.session_id !== session).map((e) => e.ligne);
  if (etrangers.length) throw new Error(`événement(s) sans session attestée ou d'une autre session que ${session}, ligne(s) ${etrangers.join(", ")}`);
  if ("terminal_reason" in r && r.terminal_reason !== "completed") throw new Error(`résultat natif terminé par ${JSON.stringify(r.terminal_reason)} au lieu de "completed"`);
  if (!events.some((e) => e.ev.type === "system" && e.ev.subtype === "init" && e.ev.session_id === session)) throw new Error(`aucun system init de la session ${session}`);
  const sortie = soleField(r.structured_output);
  if (sortie === null) throw new Error(`structured_output absent ou invalide : objet à un seul champ ${WIKI_FIELD} (chaîne) attendu`);
  let serialise = null;
  try {
    serialise = typeof r.result === "string" ? soleField(JSON.parse(r.result)) : null;
  } catch {
    serialise = null;
  }
  if (serialise !== sortie) throw new Error("champ result du résultat natif différent de la sérialisation JSON de structured_output");
  const contents = (type) => events.filter((e) => e.ev.type === type && isObj(e.ev.message) && Array.isArray(e.ev.message.content)).flatMap((e) => e.ev.message.content.filter(isObj).map((c) => ({ c, ligne: e.ligne })));
  const appels = contents("assistant").filter(({ c }) => c.type === "tool_use" && c.name === WIKI_TOOL).map(({ c, ligne }) => ({ id: c.id, input: c.input, ligne }));
  if (appels.length === 0) throw new Error(`aucun appel à ${WIKI_TOOL} dans le flux`);
  const ids = appels.map((a) => a.id);
  if (ids.some((id) => typeof id !== "string" || !id) || new Set(ids).size !== ids.length) throw new Error(`appels à ${WIKI_TOOL} sans identifiant unique`);
  const retours = contents("user").filter(({ c }) => c.type === "tool_result" && ids.includes(c.tool_use_id));
  if (!Array.isArray(r.permission_denials) || !r.permission_denials.every(isObj)) throw new Error("permission_denials absent ou invalide dans le résultat natif");
  const refusesNatifs = r.permission_denials.filter((d) => d.tool_name === WIKI_TOOL).map((d) => d.tool_use_id);
  const inconnus = refusesNatifs.filter((id) => !ids.includes(id));
  if (inconnus.length) throw new Error(`permission_denials : refus de ${WIKI_TOOL} sans appel dans le flux (${inconnus.join(", ")})`);
  for (const a of appels) {
    const own = retours.filter((t) => t.c.tool_use_id === a.id);
    if (own.length !== 1 || own[0].ligne <= a.ligne) throw new Error(`appel ${a.id} (ligne ${a.ligne}) : ${own.length} tool_result, un seul attendu après lui`);
    const { c } = own[0];
    // Refus natif : is_error vrai (booléen), relevé dans permission_denials ; réussite : is_error absent ou faux.
    if ("is_error" in c && typeof c.is_error !== "boolean") throw new Error(`appel ${a.id} : is_error du tool_result mal typé (${JSON.stringify(c.is_error)}, booléen attendu)`);
    a.refuse = c.is_error === true;
    if (a.refuse !== refusesNatifs.includes(a.id)) throw new Error(`appel ${a.id} : tool_result ${a.refuse ? "en erreur absent de" : "réussi listé dans"} permission_denials`);
    a.retour = typeof c.content === "string" ? c.content : null;
  }
  const reussis = appels.filter((a) => !a.refuse);
  const terminal = appels.at(-1);
  if (reussis.length !== 1 || reussis[0] !== terminal) throw new Error(`${reussis.length} appel(s) à ${WIKI_TOOL} réussi(s) : un seul attendu, le dernier (${terminal.id})`);
  // Rejeu depuis l'entrée brute de l'assistant (tool_use du flux), jamais depuis une trace ni depuis
  // structured_output : forme historique, structured_output est cette entrée même ; nouvelle forme,
  // il est le document recomposé de ses segments et de son manifeste (updatedInput de la garde).
  for (const a of appels) a.rendu = wikiRender(a.input);
  const fin = terminal.rendu;
  if (fin.erreur !== undefined) throw new Error(`entrée de l'appel terminal ${terminal.id} invalide (${fin.erreur}) : aucun document rejouable`);
  if (fin.markdown !== sortie) {
    throw new Error(`entrée de l'appel terminal ${terminal.id}${fin.forme === WIKI_SEGMENTS ? ", recomposée depuis ses segments et son manifeste," : ""} différente de structured_output (comparées sans normalisation)`);
  }
  return {
    markdown: sortie,
    session_id: session,
    tool_use_id: terminal.id,
    appels: appels.map((a) => ({ id: a.id, markdown: a.rendu.markdown ?? null, forme: a.rendu.forme ?? null, erreur: a.rendu.erreur ?? null, refuse: a.refuse, retour: a.retour })),
  };
}

function deliveries(dir) {
  if (!existsSync(dir)) return [];
  return readdirSync(dir)
    .map((f) => f.match(/^livraison-(\d+)\.json$/))
    .filter(Boolean)
    .map((m) => Number(m[1]))
    .sort((a, b) => a - b);
}

// « wx » : une trace écrite n'est jamais remplacée par la garde.
function writeTrace(dir, k, bytes, record) {
  mkdirSync(dir, { recursive: true });
  if (bytes) writeFileSync(join(dir, `livraison-${k}.txt`), bytes, { flag: "wx" });
  writeFileSync(join(dir, `livraison-${k}.json`), `${JSON.stringify(record, null, 2)}\n`, { flag: "wx" });
}

// Original fixé pendant les reprises d'une livraison (§1 « L'original reste intact » ; §10,
// `original` : « Il n'est jamais modifié »). Le texte de l'original de chaque relecture soumise à la
// garde dans la même session est fixé à sa première soumission établie, sous son identifiant : une
// reprise le redonne tel quel. Comparaison sur les caractères du texte, fins de ligne CRLF ramenées
// à LF et un saut final retiré, jamais sur l'empreinte déclarée : sha256, fins_de_ligne, saut_final
// et provenance restent corrigeables. Un original non établi (fichier introuvable, plage fausse) ou
// rejeté comme inexact (pas le brouillon affiché, référence fausse) ne fixe rien : c'est lui qui se
// corrige. Une réponse sans un seul bloc lisible n'est pas comparée : le contrôle la rejette déjà.
// Le motif ne donne aucun chemin de trace (réponse refusée : « sans renvoyer à la version refusée ») ;
// l'original fixé est celui que l'agent a lui-même soumis dans la session.
const CONTROLEES = new Set(["reprise", "livree", "borne_atteinte"]);
const canonOriginal = (t) => t.replace(/\r\n/g, "\n").replace(/\n$/, "");
const around = (s, i) => JSON.stringify(s.slice(Math.max(0, i - 30), i + 30));

// Livraisons déjà contrôlées de la session, avec le texte tracé et l'empreinte tracée de chacune.
function earlierDeliveries(traces, ks, session) {
  return ks
    .map((k) => ({ k, record: JSON.parse(readFileSync(join(traces, `livraison-${k}.json`), "utf8")), txt: join(traces, `livraison-${k}.txt`) }))
    .filter(({ record, txt }) => record.session_id === session && CONTROLEES.has(record.decision) && existsSync(txt))
    .map(({ k, record, txt }) => ({ livraison: k, decision: record.decision, sha256: record.entree?.sha256 ?? null, texte: readFileSync(txt, "utf8") }));
}

// Voie Claude Wiki : valeur de markdown qui est elle-même un littéral de chaîne JSON (guillemets en
// tête et en fin, aucun saut de ligne réel, JSON.parse rend une chaîne) : le document a été sérialisé
// une seconde fois. Constat seulement : la valeur décodée n'est ni utilisée ni livrée.
function doublyEncoded(message) {
  if (message.length < 2 || !message.startsWith('"') || !message.endsWith('"') || message.includes("\n")) return false;
  try {
    return typeof JSON.parse(message) === "string";
  } catch {
    return false;
  }
}

export function originalErrors(earlier, message, roots, livraison = null) {
  const figes = new Map();
  for (const e of earlier) {
    for (const r of submittedOriginals(e.texte, { roots, strict: true }) ?? []) {
      if (r.id !== null && r.exact && !figes.has(r.id)) figes.set(r.id, { livraison: e.livraison, texte: canonOriginal(r.texte) });
    }
  }
  const current = submittedOriginals(message, { roots, strict: true });
  const erreurs = [];
  for (const [id, f] of current === null ? [] : figes) {
    const where = `relecture ${id} : original soumis en livraison ${f.livraison} (${Buffer.byteLength(f.texte, "utf8")} o)`;
    const now = current.filter((r) => r.id === id);
    if (now.length === 0) erreurs.push(`${where}, absent de cette réponse : aucune relecture ne porte plus cet identifiant ; une relecture déjà soumise ne disparaît pas et ne change pas d'identifiant pendant les reprises`);
    for (const r of now) {
      if (r.texte === null) erreurs.push(`${where}, non établi dans cette réponse : l'original désigné ou reproduit n'est plus ce texte`);
      else if (canonOriginal(r.texte) !== f.texte) {
        const t = canonOriginal(r.texte);
        let i = 0;
        while (i < t.length && i < f.texte.length && t[i] === f.texte[i]) i += 1;
        erreurs.push(`${where}, modifié dans cette réponse dès le caractère ${i + 1} : ${around(f.texte, i)} devenu ${around(t, i)}`);
      }
    }
  }
  // Originaux fixés pour la suite : ceux des livraisons précédentes, puis ceux que cette réponse
  // soumet pour la première fois.
  const retenus = [...figes.entries()].map(([id, f]) => ({ id, livraison: f.livraison, octets: Buffer.byteLength(f.texte, "utf8") }));
  for (const r of livraison !== null && current ? current : []) {
    if (r.id !== null && r.exact && !retenus.some((x) => x.id === r.id)) {
      retenus.push({ id: r.id, livraison, octets: Buffer.byteLength(canonOriginal(r.texte), "utf8") });
    }
  }
  return { erreurs, retenus };
}

export const TRANSPORTS = new Set(["stop", "structured_output"]);

export function gate(raw, { traces, roots, journal = null, transport = "stop", exige = null, structure = null }) {
  if (!TRANSPORTS.has(transport)) throw new Error(`transport inconnu : ${transport}`);
  // Flux stream-json de la session (lecture des Read) : voie Claude Wiki seulement.
  if (structure !== null && transport !== "structured_output") throw new Error("flux structuré (--structure) hors de la voie structured_output");
  // La preuve de lecture se relève dans le journal Codex : pas d'exigence sans lui.
  if (exige !== null && (!NIVEAUX.has(exige) || journal === null)) throw new Error(`niveau exigé ${JSON.stringify(exige)} : « appliquee » avec un journal natif attendu`);
  const outil = transport === "structured_output";
  const ks = deliveries(traces);
  const k = (ks.at(-1) ?? 0) + 1;
  let input = null;
  try {
    input = JSON.parse(raw);
  } catch {
    input = null;
  }
  const ok = input !== null && typeof input === "object" && !Array.isArray(input);
  const field = (name) => (ok && name in input ? input[name] : null);
  const base = {
    livraison: k,
    horodatage: new Date().toISOString(),
    session_id: field("session_id"),
    hook_event_name: field("hook_event_name"),
    ...(outil ? { transport, tool_name: field("tool_name"), tool_use_id: field("tool_use_id") } : { stop_hook_active: field("stop_hook_active") }),
    transcript_path: field("transcript_path"),
    ...(exige !== null ? { exige } : {}),
  };
  // Voie Claude Wiki : la réponse est le document de l'entrée de StructuredOutput, telle que décodée
  // par la CLI : son seul champ markdown (forme historique), ou la composition mécanique de ses
  // segments et de son manifeste (wikiRender) ; aucun autre décodage.
  const appel = outil ? wikiRender(field("tool_input")) : null;
  const segments = appel !== null && appel.forme === WIKI_SEGMENTS;
  const message = outil ? (appel.erreur === undefined ? appel.markdown : null) : typeof field("last_assistant_message") === "string" ? input.last_assistant_message : null;
  if (segments) base.forme = WIKI_SEGMENTS;
  let cause = null;
  if (!ok) cause = "entrée du hook illisible (objet JSON attendu)";
  else if (outil && input.hook_event_name !== "PreToolUse") cause = `événement ${JSON.stringify(input.hook_event_name)} au lieu de PreToolUse`;
  else if (outil && input.tool_name !== WIKI_TOOL) cause = `outil ${JSON.stringify(input.tool_name)} au lieu de ${WIKI_TOOL}`;
  else if (outil && (typeof input.tool_use_id !== "string" || !input.tool_use_id)) cause = "tool_use_id absent : l'appel n'est pas identifiable dans le flux natif";
  else if (outil && message === null) cause = `tool_input invalide : ${appel.erreur} ; formes admises : ${WIKI_SEGMENTS} et ${WIKI_MANIFESTE} seuls, ou le seul champ ${WIKI_FIELD} (chaîne)`;
  else if (!outil && input.hook_event_name !== "Stop") cause = `événement ${JSON.stringify(input.hook_event_name)} au lieu de Stop`;
  else if (message === null) cause = "last_assistant_message absent : le dernier message n'est pas contrôlable";
  const bytes = message === null ? null : Buffer.from(message, "utf8");
  const entree = bytes === null ? null : { octets: bytes.length, sha256: sha256(bytes) };
  // Voie Claude Wiki : au plus MAX_REPRISES + 1 appels contrôlés, tous refusés sauf le dernier. Un
  // appel qui suit une décision terminale (livree, borne_atteinte, non_controlee, hors_borne) ou une
  // trace d'une autre session, ou qui dépasse la borne, est refusé sans contrôle et la session
  // arrêtée, même si sa réponse est valide : le budget n'est jamais rouvert.
  if (outil && ks.length) {
    let hors = null;
    try {
      const prev = ks.map((n) => JSON.parse(readFileSync(join(traces, `livraison-${n}.json`), "utf8")));
      const fin = prev.find((r) => r.decision !== "reprise");
      const autre = prev.find((r) => r.session_id !== base.session_id || r.transport !== transport);
      if (fin) hors = `appel après la décision terminale « ${fin.decision} » de la livraison ${fin.livraison}`;
      else if (autre) hors = `appel après la trace ${autre.livraison}, d'une autre session ou d'un autre transport`;
      else if (k > MAX_REPRISES + 1) hors = `appel ${k} au-delà de la borne (${MAX_REPRISES + 1} appels contrôlés au plus)`;
    } catch (e) {
      hors = `traces précédentes illisibles (${traces}) : ${e.code || e.message}`;
    }
    if (hors !== null) {
      const motif = `editorial-review-stop-gate : livraison ${k} refusée sans contrôle, ${hors} ; réponse non livrée, session arrêtée.`;
      writeTrace(traces, k, bytes, { ...base, entree, decision: "hors_borne", cause: hors, motif });
      return { code: 0, stdout: arret(motif, k), stderr: `${motif}\n` };
    }
  }
  let report = null;
  if (!cause) {
    try {
      report = checkOutput(message, { roots, strict: true });
    } catch (e) {
      cause = `contrôle en échec : ${e.message}`;
    }
  }
  let releves = null;
  let flux = null;
  if (!cause && journal !== null) {
    try {
      flux = readFileSync(journal, "utf8");
      releves = controlCommands(flux, entree, report.version);
    } catch (e) {
      cause = `journal natif illisible (${journal}) : ${e.code || e.message}`;
    }
  }
  let erreursLecture = [];
  if (!cause && exige !== null) {
    try {
      erreursLecture = readingErrors(message, flux, roots);
    } catch (e) {
      cause = `preuve de lecture non établie : ${e.code || e.message}`;
    }
  }
  // Voie Claude Wiki : chaque fichier rendu par Read avant cet appel a son entrée dans lectures[].
  // Flux absent, illisible ou sans cet appel : non contrôlée (aucune preuve inventée).
  let lecturesOmises = [];
  if (!cause && outil && structure !== null) {
    try {
      lecturesOmises = omittedReads(message, claudeReads(readFileSync(structure, "utf8"), { session: base.session_id, jusqua: input.tool_use_id }), roots);
    } catch (e) {
      cause = `lectures natives non établies (${structure}) : ${e.code || e.message}`;
    }
  }
  const tracePath = resolve(traces, `livraison-${k}.txt`);
  let originaux = null;
  let earlier = [];
  if (!cause) {
    try {
      earlier = earlierDeliveries(traces, ks, base.session_id);
      originaux = originalErrors(earlier, message, roots, k);
    } catch (e) {
      cause = `traces précédentes illisibles (${traces}) : ${e.code || e.message}`;
    }
  }
  if (cause) {
    // Voie Claude Wiki : un appel non contrôlable est refusé et la session arrêtée (un hook en code 1
    // laisserait l'appel aboutir). Voie Stop : code 1, arrêt laissé, inchangé.
    if (outil) {
      const motif = `editorial-review-stop-gate : ${cause} ; livraison ${k} non contrôlée, réponse non livrée, session arrêtée.`;
      writeTrace(traces, k, bytes, { ...base, decision: "non_controlee", cause, motif });
      return { code: 0, stdout: arret(motif, k), stderr: `${motif}\n` };
    }
    writeTrace(traces, k, bytes, { ...base, ...(journal !== null ? { journal } : {}), decision: "non_controlee", cause });
    return { code: 1, stdout: "", stderr: `editorial-review-stop-gate : ${cause} ; livraison ${k} non contrôlée, arrêt laissé\n` };
  }
  // Niveau exigé par l'appelant : une partielle n'est pas livrable, et les lignes déclarées lues
  // doivent figurer au journal. Sans exigence : inchangé (appliquee ou partielle livrables).
  const niveauManque = exige !== null && LIVRABLE.has(report.resultat) && report.resultat !== exige;
  const controleOk = LIVRABLE.has(report.resultat) && !niveauManque && erreursLecture.length === 0 && lecturesOmises.length === 0;
  const erreursPassages = releves === null ? [] : deliveryErrors(releves, entree);
  const erreursOriginaux = originaux.erreurs;
  const decision = controleOk && erreursPassages.length === 0 && erreursOriginaux.length === 0 ? "livree" : k <= MAX_REPRISES ? "reprise" : "borne_atteinte";
  const releve = releves === null ? {} : { journal, commandes: releves.commandes, lignes_illisibles: releves.illisibles, erreurs_passages: erreursPassages };
  const record = { ...base, entree, resultat: report.resultat, erreurs: report.erreurs, ...releve, ...(exige !== null ? { erreurs_lecture: erreursLecture } : {}), ...(structure !== null ? { structure, lectures_omises: lecturesOmises } : {}), erreurs_originaux: erreursOriginaux, decision };
  if (decision === "livree") {
    writeTrace(traces, k, bytes, record);
    // Nouvelle forme : le document contrôlé, octet pour octet, devient l'entrée effective de l'appel.
    return { code: 0, stdout: segments ? rendu(message) : ALLOW, stderr: "" };
  }
  const motif = [
    `contrôle ${report.resultat.toUpperCase()} en mode strict`,
    ...(niveauManque ? [`niveau « ${exige} » exigé par l'appelant`] : []),
    ...(erreursLecture.length ? ["lignes déclarées lues sans lecture native prouvée"] : []),
    ...(lecturesOmises.length ? ["fichier(s) lu(s) sans entrée dans lectures[]"] : []),
    ...(controleOk && erreursPassages.length ? ["passages de livraison manquants"] : []),
    ...(erreursOriginaux.length ? ["original déjà soumis modifié"] : []),
  ].join(", ");
  const head = `editorial-review-stop-gate : réponse finale refusée, livraison ${k} (${entree.octets} o, sha256 ${entree.sha256}), ${motif}`;
  // Voie Claude Wiki : document sérialisé une seconde fois, cause exposée à la reprise comme à la
  // borne. Constat seulement : la valeur n'est ni décodée ni livrée.
  const serialise = outil && !segments && doublyEncoded(message)
    ? `Valeur de ${WIKI_FIELD} reçue sous forme de littéral de chaîne JSON (${entree.octets} o, guillemet en tête et en fin, aucun saut de ligne réel) : le document a été sérialisé une seconde fois. La valeur de ${WIKI_FIELD} est le document lui-même, pas le résultat de JSON.stringify du document ; elle n'a été ni décodée ni réparée.`
    : null;
  if (decision === "borne_atteinte") {
    // Voie Claude Wiki : l'appel est refusé et la session arrêtée (continue false), aucune réponse
    // n'aboutit. Voie Stop : arrêt laissé, inchangé.
    if (outil) {
      const fin = `${head} ; borne de ${MAX_REPRISES} reprises atteinte : réponse non livrée, session arrêtée.${serialise ? `\n${serialise}` : ""}`;
      writeTrace(traces, k, bytes, { ...record, motif: fin });
      return { code: 0, stdout: arret(fin, k), stderr: `${fin}\n` };
    }
    writeTrace(traces, k, bytes, record);
    return { code: 0, stdout: ALLOW, stderr: `${head} ; borne de ${MAX_REPRISES} reprises atteinte : arrêt laissé, réponse non livrée\n` };
  }
  const etape6 = "étape 6 du contrat : entrée acceptée par --emit, puis deux passages sans --emit, par deux commandes séparées lancées l'une après l'autre";
  // Seuls manquent les passages : controleOk implique alors un journal (sans journal, une réponse
  // acceptée au contenu fixé est livrée plus haut). Un original modifié se corrige dans la réponse.
  const passagesSeuls = controleOk && erreursOriginaux.length === 0;
  const commande = (emit) => ["node", shq(CHECKER), ...(emit ? ["--emit"] : []), ...roots.flatMap((r) => ["--root", shq(resolve(r))]), "<", shq(tracePath)].join(" ");
  // Canal de livraison : dernier message (Stop) ou nouvel appel à StructuredOutput (voie Claude Wiki).
  // Nouvelle forme : même forme redonnée (segments et manifeste), le document étant recomposé par la garde.
  const canal = !outil
    ? "comme dernier message"
    : segments
      ? `par un nouvel appel à ${WIKI_TOOL} sous la même forme (${WIKI_SEGMENTS} et ${WIKI_MANIFESTE}, document recomposé par la garde)`
      : `dans le seul champ ${WIKI_FIELD} d'un nouvel appel à ${WIKI_TOOL} (${WIKI_ENCODAGE})`;
  const suite = passagesSeuls
    ? [
        `Cette réponse n'est pas livrée ; elle reste conservée en trace, octet pour octet, dans ${tracePath} (fichier écrit par la garde : ne pas l'écrire ni le modifier). Suivre pour cette même réponse l'${etape6}. Lancer les trois commandes suivantes telles quelles, chacune dans un appel d'exécution distinct, l'une après la fin de la précédente, sans tube ni session interactive : une commande envoyée à une session interactive n'est pas relevée dans le journal, et les variables shell ne sont pas partagées entre ces appels.`,
        ...[true, false, false].map((emit, i) => `  ${i + 1}. ${commande(emit)}`),
        `Puis redonner cette même réponse ${canal}, à l'octet près.`,
      ].join("\n")
    :`Cette réponse n'est pas livrée ; elle reste conservée en trace. Redonner ${canal} la réponse entière corrigée, prose et bloc final compris, sans renvoyer à la version refusée.${releves === null ? "" : ` Avant de la redonner, suivre l'${etape6}.`}`;
  // Même candidat redonné : signalé depuis l'empreinte tracée, sauf quand la reprise demande justement
  // de redonner la même réponse après ses passages.
  const meme = passagesSeuls ? null : earlier.find((e) => e.sha256 === entree.sha256 && e.decision === "reprise");
  const reason = [
    `${head} ; reprise ${k} sur ${MAX_REPRISES}.`,
    // Un fichier de provenance peut avoir changé depuis : les écarts sont ceux du contrôle présent.
    ...(meme ? [`Réponse identique octet pour octet (même sha256) à la livraison ${meme.livraison} de cette session, déjà refusée : elle n'a pas été corrigée ; les écarts ci-dessous sont ceux du contrôle de cette livraison.`] : []),
    ...(serialise ? [serialise] : []),
    ...(report.erreurs.length ? ["Erreurs du contrôle :", ...report.erreurs.map((e) => `  - ${e}`)] : []),
    ...(erreursPassages.length ? ["Passages de livraison, relevés dans le journal natif de la session :", ...erreursPassages.map((e) => `  - ${e}`)] : []),
    ...(lecturesOmises.length
      ? [
          "Fichiers rendus par l'outil Read dans cette session, avant cet appel, sans entrée dans lectures[] (§10, `lectures` : une entrée par fichier lu ; relevé du flux natif, appels réussis seulement) :",
          ...lecturesOmises.map((e) => `  - ${e}`),
          "Ajouter pour chacun une entrée aux cinq clés : chemin absolu physique lu s'il est indiqué, sinon chemin tel que l'outil l'a ouvert, plages des seules lignes rendues, sections selon §10. Cette exigence porte sur l'existence de l'entrée : elle n'impose pas de lecture intégrale, et une entrée ne vaut pas preuve d'usage.",
        ]
      : []),
    ...(erreursOriginaux.length ? ["Original déjà soumis, confronté aux livraisons précédentes de cette session :", ...erreursOriginaux.map((e) => `  - ${e}`)] : []),
    ...(originaux.retenus.length
      ? [
          `Original fixé pour les reprises de cette livraison (§1 « L'original reste intact » ; §10, \`original\` : « Il n'est jamais modifié ») : ${originaux.retenus.map((r) => `relecture ${r.id} (${r.octets} o, soumis en livraison ${r.livraison})`).join(" ; ")}. La reprise redonne ce texte d'original tel quel, sous le même identifiant, et corrige la proposition, les changements[] ou leur affichage ; une correction typographique de l'original est un changement RE-Tx vers la proposition (§10). Les champs sha256, fins_de_ligne, saut_final et provenance se corrigent s'ils sont inexacts. Un original réécrit, une relecture renommée ou retirée font refuser la reprise : une sortie rejetée se corrige sur le fond, jamais en ajustant un champ pour le satisfaire (§1).`,
        ]
      : []),
    ...(exige !== null && (report.resultat !== exige || erreursLecture.length) ? exigenceMotif(report, erreursLecture, exige) : []),
    suite,
  ].join("\n");
  // Reprise : blocage du Stop, ou refus natif de l'appel à StructuredOutput (le motif revient au
  // modèle en tool_result is_error, dans la même session).
  // Le motif est tracé (voie Claude Wiki) : --verifier le confronte au tool_result natif de l'appel.
  writeTrace(traces, k, bytes, outil ? { ...record, motif: reason } : record);
  const refus = outil ? { hookSpecificOutput: { hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: reason } } : { decision: "block", reason };
  return { code: 0, stdout: `${JSON.stringify(refus)}\n`, stderr: "" };
}

// Voie Claude Wiki : la réponse finale et les traces confrontées au flux natif complet (`structure`,
// texte du flux stream-json). Le terminal natif réussi est relu par structuredFromStream, jamais
// choisi parmi les traces : réponse finale égale à son champ markdown, à l'octet ; une trace par
// appel à StructuredOutput du flux, dans le même ordre, sous le même tool_use_id, aux octets du
// document rejoué de l'entrée brute de cet appel (wikiRender), de même forme ; dernière trace =
// terminal, de la même session.
function structureErrors(finalBytes, records, structure, traces, roots) {
  let natif;
  try {
    natif = structuredFromStream(structure);
  } catch (e) {
    return { natif: null, erreurs: [`flux natif de la voie Claude Wiki : ${e.message}`] };
  }
  const erreurs = [];
  const terminal = Buffer.from(natif.markdown, "utf8");
  if (!terminal.equals(finalBytes)) erreurs.push(`réponse finale (${finalBytes.length} o, sha256 ${sha256(finalBytes)}) ≠ champ ${WIKI_FIELD} du terminal natif ${natif.tool_use_id} (${terminal.length} o, sha256 ${sha256(terminal)}) : octets différents, comparés sans normalisation`);
  // Même relevé que la garde, recompté sur le flux complet jusqu'à l'appel terminal : la réponse
  // finale a une entrée lectures[] par fichier rendu par Read avant lui.
  try {
    for (const e of omittedReads(finalBytes.toString("utf8"), claudeReads(structure, { session: natif.session_id, jusqua: natif.tool_use_id }), roots)) {
      erreurs.push(`fichier lu sans entrée dans lectures[] (§10) — ${e}`);
    }
  } catch (e) {
    erreurs.push(`lectures natives non établies : ${e.message}`);
  }
  const autres = records.filter((r) => r.transport !== "structured_output" || r.tool_name !== WIKI_TOOL).map((r) => r.livraison);
  if (autres.length) erreurs.push(`livraison(s) ${autres.join(", ")} hors de la voie StructuredOutput dans le même dossier`);
  // Séquence définitive : zéro à MAX_REPRISES refus (reprise), puis une seule acceptation (livree),
  // livraisons numérotées de 1 sans lacune ; tout autre historique échoue.
  const suite = records.map((r) => r.decision);
  const numeros = records.map((r) => r.livraison);
  const reprises = suite.slice(0, -1);
  if (records.length > MAX_REPRISES + 1 || suite.at(-1) !== "livree" || reprises.some((d) => d !== "reprise") || numeros.some((n, i) => n !== i + 1)) {
    erreurs.push(`historique de la garde (${records.map((r) => `${r.livraison} ${r.decision}`).join(", ") || "vide"}) : zéro à ${MAX_REPRISES} refus suivis d'une seule acceptation attendus`);
  }
  const hors = records.filter((r) => r.session_id !== natif.session_id).map((r) => `${r.livraison} (${JSON.stringify(r.session_id)})`);
  if (hors.length) erreurs.push(`trace(s) ${hors.join(", ")} d'une autre session que celle du flux natif ${natif.session_id}`);
  const tracees = records.map((r) => r.tool_use_id ?? null);
  const appels = natif.appels.map((a) => a.id);
  if (JSON.stringify(tracees) !== JSON.stringify(appels)) erreurs.push(`traces de la garde (${tracees.join(", ") || "aucune"}) ≠ appels à ${WIKI_TOOL} du flux natif (${appels.join(", ")}) : chaque appel doit être contrôlé, dans le même ordre`);
  else {
    for (const [i, r] of records.entries()) {
      const a = natif.appels[i];
      const f = join(traces, `livraison-${r.livraison}.txt`);
      if (a.markdown === null) erreurs.push(`appel ${a.id} : entrée non rejouable dans le flux natif (${a.erreur})`);
      else if (!existsSync(f) || !readFileSync(f).equals(Buffer.from(a.markdown, "utf8"))) erreurs.push(`livraison ${r.livraison} : trace ≠ entrée de l'appel ${a.id} dans le flux natif (octets différents ou trace absente)`);
      // Forme tracée par la garde = forme de l'entrée brute de l'appel (la nouvelle forme seule est
      // tracée ; sans elle, forme historique).
      const tracee = r.forme ?? WIKI_FIELD;
      if (a.markdown !== null && tracee !== a.forme) erreurs.push(`livraison ${r.livraison} : forme tracée par la garde (${tracee}) ≠ forme de l'entrée de l'appel ${a.id} dans le flux natif (${a.forme})`);
      // Cohérence de chaque décision avec le retour natif de son appel : un refus de la garde est un
      // tool_result en erreur portant son motif, à l'octet ; une acceptation, l'appel réussi.
      if (r.decision === "livree" && a.refuse) erreurs.push(`livraison ${r.livraison} acceptée par la garde, mais l'appel ${a.id} est en erreur dans le flux natif`);
      if (r.decision !== "livree") {
        const attendu = typeof r.motif === "string" ? `${WIKI_DENY_PREFIX}${r.motif}` : null;
        if (!a.refuse) erreurs.push(`livraison ${r.livraison} refusée par la garde (${r.decision}), mais l'appel ${a.id} a abouti dans le flux natif`);
        else if (attendu === null || a.retour !== attendu) erreurs.push(`livraison ${r.livraison} : refus natif de l'appel ${a.id} ≠ motif tracé par la garde (texte comparé sans normalisation, ou motif absent)`);
      }
    }
  }
  return { natif, erreurs };
}

export function verify(finalBytes, { traces, roots, journal = null, structure = null, exige = null }) {
  const erreurs = [];
  const records = deliveries(traces).map((k) => JSON.parse(readFileSync(join(traces, `livraison-${k}.json`), "utf8")));
  const reponse = { octets: finalBytes.length, sha256: sha256(finalBytes) };
  const livraisons = records.map((r) => ({ livraison: r.livraison, decision: r.decision, resultat: r.resultat ?? null, entree: r.entree ?? null }));
  const structurees = records.some((r) => r.transport === "structured_output");
  if (records.length === 0) erreurs.push(`aucune trace de la garde : hook ${structure !== null ? `PreToolUse:${WIKI_TOOL}` : "Stop"} non exécuté, réponse finale non contrôlée à la livraison`);
  else {
    const sessions = new Set(records.map((r) => r.session_id));
    if (sessions.size > 1) erreurs.push(`traces de ${sessions.size} sessions dans le même dossier : une exécution par dossier`);
    const last = records.at(-1);
    if (last.decision !== "livree") erreurs.push(`dernière décision de la garde « ${last.decision} » (livraison ${last.livraison}) : réponse finale non livrée`);
    const txt = join(traces, `livraison-${last.livraison}.txt`);
    if (!existsSync(txt) || !readFileSync(txt).equals(finalBytes)) {
      const seen = last.entree ? `${last.entree.octets} o, sha256 ${last.entree.sha256}` : "aucun octet tracé";
      erreurs.push(`réponse finale native (${reponse.octets} o, sha256 ${reponse.sha256}) ≠ dernière livraison contrôlée (${seen}) : octets différents, comparés sans normalisation`);
    }
  }
  // La trace ne suffit pas : la réponse native est recontrôlée elle-même, hors de l'agent.
  const check = checkOutput(finalBytes.toString("utf8"), { roots, strict: true });
  if (!LIVRABLE.has(check.resultat)) erreurs.push(`recontrôle de la réponse finale native en mode strict : ${check.resultat}`);
  // Même confrontation que la garde : la réponse finale garde les originaux déjà soumis.
  if (records.length > 1) {
    const ks = records.slice(0, -1).map((r) => r.livraison);
    for (const e of originalErrors(earlierDeliveries(traces, ks, records.at(-1).session_id), finalBytes.toString("utf8"), roots).erreurs) {
      erreurs.push(`original déjà soumis modifié — ${e}`);
    }
  }
  // Passages recomptés sur le flux natif complet, hors de l'agent ; une livraison décidée sans
  // journal n'a pas exigé ces passages pendant la session.
  let releves = null;
  let flux = null;
  if (journal !== null) {
    const last = records.at(-1);
    if (last && last.decision === "livree" && !Array.isArray(last.commandes)) {
      erreurs.push(`livraison ${last.livraison} décidée sans journal natif : passages de livraison non exigés pendant la session`);
    }
    try {
      flux = readFileSync(journal, "utf8");
      releves = controlCommands(flux, reponse, check.version);
      erreurs.push(...deliveryErrors(releves, reponse));
    } catch (e) {
      erreurs.push(`journal natif illisible (${journal}) : ${e.code || e.message}`);
    }
  }
  // Niveau exigé par l'appelant (--exiger) ou relevé dans une trace : il tient jusqu'à la
  // vérification ; une réponse en deçà n'est pas livrée à cet appelant, quel que soit l'historique.
  const niveau = exige ?? records.map((r) => r.exige).find((x) => typeof x === "string") ?? null;
  if (niveau !== null) {
    if (check.resultat !== niveau) erreurs.push(`niveau « ${niveau} » exigé par l'appelant${exige === null ? " (relevé dans les traces de la garde)" : ""} : recontrôle de la réponse finale native ${check.resultat}, réponse non livrée à cet appelant`);
    const last = records.at(-1);
    if (exige !== null && last && last.decision === "livree" && last.exige !== exige) erreurs.push(`livraison ${last.livraison} décidée sans l'exigence « ${exige} » : niveau non exigé pendant la session`);
    if (journal === null) erreurs.push(`niveau « ${niveau} » exigé, vérifié sans journal natif (--journal) : lignes déclarées lues non confrontées aux sorties numérotées`);
    else if (flux !== null) {
      try {
        erreurs.push(...readingErrors(finalBytes.toString("utf8"), flux, roots));
      } catch (e) {
        erreurs.push(`preuve de lecture non établie : ${e.code || e.message}`);
      }
    }
  }
  // Voie Claude Wiki : sans le flux natif, des traces StructuredOutput ne prouvent pas la livraison.
  let natif = null;
  if (structure !== null) {
    const s = structureErrors(finalBytes, records, structure, traces, roots);
    natif = s.natif;
    erreurs.push(...s.erreurs);
  } else if (structurees) {
    erreurs.push(`traces de la voie ${WIKI_TOOL} vérifiées sans le flux natif (--structure) : terminal natif non confronté`);
  }
  const verdict = erreurs.length ? "non_livree" : check.resultat;
  const terminalNatif = natif && { session_id: natif.session_id, tool_use_id: natif.tool_use_id, appels: natif.appels.map((a) => a.id) };
  const report = { verdict, reponse_finale: reponse, livraisons, recontrole: { resultat: check.resultat, erreurs: check.erreurs }, ...(journal !== null ? { journal, commandes: releves && releves.commandes } : {}), ...(structure !== null ? { terminal_natif: terminalNatif } : {}), ...(niveau !== null ? { exige: niveau } : {}), erreurs };
  return { code: erreurs.length ? 1 : check.resultat === "appliquee" ? 0 : 3, report };
}

const USAGE = "usage : editorial-review-stop-gate.mjs (--traces <dossier> --root <dossier>... [--journal <flux natif> [--exiger appliquee] | --transport structured_output [--structure <flux natif>]] | --traces <dossier> --root <dossier>... [--journal <flux natif> [--exiger appliquee] | --structure <flux natif>] --verifier <réponse finale> | --env | --extraire <claude|codex|claude-wiki> <flux> | --schema)\n";

function main(argv) {
  if (argv.length === 1 && (argv[0] === "--help" || argv[0] === "-h")) {
    process.stdout.write(USAGE);
    return 0;
  }
  if (argv[0] === "--schema") {
    if (argv.length !== 1) {
      process.stderr.write(USAGE);
      return 1;
    }
    process.stdout.write(JSON.stringify(WIKI_SCHEMA));
    return 0;
  }
  if (argv[0] === "--extraire") {
    if (argv.length !== 3 || !["claude", "codex", "claude-wiki"].includes(argv[1])) {
      process.stderr.write(USAGE);
      return 1;
    }
    try {
      const text = readFileSync(argv[2], "utf8");
      const final = argv[1] === "claude-wiki" ? structuredFromStream(text).markdown : finalFromStream(argv[1], text);
      process.stdout.write(Buffer.from(final, "utf8"));
      return 0;
    } catch (e) {
      process.stderr.write(`editorial-review-stop-gate : réponse finale non extraite de ${argv[2]} : ${e.code || e.message}\n`);
      return 1;
    }
  }
  let roots = [];
  let traces = null;
  let journal = null;
  let structure = null;
  let transport = null;
  let final = null;
  let exige = null;
  let env = false;
  let usage = false;
  for (let i = 0; i < argv.length; i += 1) {
    const a = argv[i];
    if (a === "--root" && argv[i + 1]) roots.push(resolve(argv[(i += 1)]));
    else if (a === "--exiger" && NIVEAUX.has(argv[i + 1]) && exige === null) exige = argv[(i += 1)];
    else if (a === "--traces" && argv[i + 1] && traces === null) traces = resolve(argv[(i += 1)]);
    else if (a === "--journal" && argv[i + 1] && journal === null) journal = resolve(argv[(i += 1)]);
    else if (a === "--structure" && argv[i + 1] && structure === null) structure = resolve(argv[(i += 1)]);
    else if (a === "--transport" && argv[i + 1] === "structured_output" && transport === null) transport = argv[(i += 1)];
    else if (a === "--verifier" && argv[i + 1] && final === null) final = resolve(argv[(i += 1)]);
    else if (a === "--env" && !env) env = true;
    else usage = true;
  }
  if (env && (usage || traces || roots.length || journal || structure || transport || final || exige)) usage = true;
  else if (env) {
    // Paramètres exportés par editorial-review-native.sh ; sans eux, aucune trace possible : la
    // vérification après la fin constate l'absence de garde.
    const { EDITORIAL_REVIEW_TRACES: t, EDITORIAL_REVIEW_ROOTS: r, EDITORIAL_REVIEW_JOURNAL: j, EDITORIAL_REVIEW_TRANSPORT: tr, EDITORIAL_REVIEW_EXIGE: x, EDITORIAL_REVIEW_STRUCTURE: st } = process.env;
    roots = (r || "").split(":").filter(Boolean).map((p) => resolve(p));
    if (!t || roots.length === 0 || (tr && tr !== "structured_output") || (st && !tr)) {
      process.stderr.write("editorial-review-stop-gate : --env sans EDITORIAL_REVIEW_TRACES ou EDITORIAL_REVIEW_ROOTS, EDITORIAL_REVIEW_TRANSPORT inconnu, ou EDITORIAL_REVIEW_STRUCTURE hors de la voie structured_output (lanceur editorial-review-native.sh) ; aucune trace, arrêt laissé\n");
      return 1;
    }
    structure = st ? resolve(st) : null;
    // Un niveau exigé inconnu, ou sans journal pour en prouver les lectures, n'est jamais abaissé.
    if (x && (!NIVEAUX.has(x) || !j || tr)) {
      process.stderr.write(`editorial-review-stop-gate : --env avec EDITORIAL_REVIEW_EXIGE ${JSON.stringify(x)} : « appliquee » avec EDITORIAL_REVIEW_JOURNAL attendu (voie codex du lanceur) ; aucune trace, arrêt laissé\n`);
      return 1;
    }
    traces = resolve(t);
    journal = j ? resolve(j) : null;
    transport = tr || null;
    exige = x || null;
  }
  // Voie Claude Wiki : pas de journal Codex ; le flux structuré sert à --verifier et, au hook, au
  // relevé des lectures Read antérieures à l'appel.
  if (journal !== null && (structure !== null || transport !== null)) usage = true;
  // Niveau exigé : preuve de lecture relevée dans le journal Codex, donc exigé avec lui.
  if (exige !== null && journal === null) usage = true;
  // Hook : --structure (flux de la session, lectures Read) avec --transport structured_output seulement.
  if (final === null ? structure !== null && transport === null : transport !== null) usage = true;
  if (usage || !traces || roots.length === 0) {
    process.stderr.write(USAGE);
    return 1;
  }
  if (final !== null) {
    let flux = null;
    try {
      flux = structure === null ? null : readFileSync(structure, "utf8");
    } catch (e) {
      flux = "";
      process.stderr.write(`editorial-review-stop-gate : flux natif illisible (${structure}) : ${e.code || e.message}\n`);
    }
    const { code, report } = verify(readFileSync(final), { traces, roots, journal, structure: flux, exige });
    process.stdout.write(`${JSON.stringify(report, null, 2)}\n`);
    return code;
  }
  const { code, stdout, stderr } = gate(readFileSync(0, "utf8"), { traces, roots, journal, transport: transport ?? "stop", exige, structure });
  if (stdout) process.stdout.write(stdout);
  if (stderr) process.stderr.write(stderr);
  return code;
}

if (process.argv[1] && fileURLToPath(import.meta.url) === realpathSync(process.argv[1])) {
  process.exitCode = main(process.argv.slice(2));
}
