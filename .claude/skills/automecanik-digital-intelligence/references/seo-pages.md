# SEO, V-Level, concurrence et pages R

## Résolution du périmètre

Rechercher d’abord la demande et ses variantes dans le dossier, les PR, les projections et le rendu.
Résoudre les identifiants par le catalogue avec le 10. Vérifier le rôle dans la matrice et le contrat.

- Gamme, singulier ou pluriel → même `pg_id` vérifié. Séparer choix R1 et entretien R3.
  Pour une requête de prix, comparer les URL GSC par requête, pays, appareil, type et périodes
  comparables. Distinguer orientation et offre du couple. Ne pas déduire une perte de deux URL.
- Constructeur → reprendre le hub R7 une fois. « Clio 3 » et « Clio III » sont des pistes de
  rapprochement. Confirmer marque, modèle, génération, phase, marché, carrosserie, période,
  puissance et code moteur. Garder chaque `type_id` distinct. Signaler les champs incertains.
  Sans variante résolue (dont Type Mine ambigu), proposer le choix et suspendre sa seule attribution R8.
- Couple → vérifier séparément chaque `(pg_id, type_id)` et comparer les identifiants produits
  depuis R1 et R8 vers R2, les restrictions et la différence réelle entre sœurs. Distinguer liste
  vide et indisponibilité. Ne déduire aucune offre et ne pas juxtaposer deux articles.
  Vérifier le retour après validation, le changement et la remise à zéro dans le navigateur.
- Comparer SSR et rendu hydraté. Identifier producteur et règle de chaque lien (injection, CTA,
  navigation, produit, fil ou sélecteur) avant d’appliquer les limites. Rapporter les conflits au
  07 et au 02 sans modifier la politique. Une simulation privée ne prouve aucune admission.

Au rejeu, rapprocher identifiants, rôle, URL, usage et empreinte. Réutiliser les preuves inchangées,
ne reprendre que les dépendances modifiées. Relire les absences de mesure comme inconnues.
Essais de transfert en lecture seule sur les dossiers existants, sans lancer le catalogue.

## Priorité des gammes

L'ordre des gammes vient du 03 (décision 42, « ordre du 03 » ; contrat `strategy` : score des
gammes, règle provisoire ventes sur 12 mois puis clics perdus de juillet à octobre). Au 2026-12-12
ce score n'a pas de producteur (`producer_pending` du contrat, fonction `strategy.gamme-score` en
L1) : **à établir** par le 03. Le skill ne calcule aucun score ; il traite la gamme que donne la
mission et le dit.

## Signaux de recherche : ne pas les confondre

Mots-clés Google Ads (volumes), expressions complètes, suggestions, PAA, recherches associées,
Search Console, tendances, intentions, observations de forums, signaux sociaux : chacun est noté
avec sa nature, sa source et sa date. Aucun volume inventé ; une question affichée n'est pas une
fréquence ; « les plus posées » exige un comptage comparable.

- Le top des mots-clés bruts (`__seo_keywords`) mesure la demande ; il ne définit ni un terme
  produit (CLAUDE.md, invariant 5) ni un fait. Les exports de RAW `sources/seo-keywords/` ne se
  lisent pas directement : ils entrent dans `__seo_keywords` par l'import gouverné de P53, non
  câblé au 2026-12-12. La base ne se lit que si le mandat l'autorise nommément (décision 224) ;
  sinon « mesure non lue », sans tenter de requête.
- Périmètre de la boucle éditoriale : gammes qui ont un fichier de mots-clés (décision 46).
- Croiser avec les requêtes réelles avant de valider tout choix SEO (décision 157) ; Google.fr
  (décision 158), voir [collecte](collecte.md).

## Opportunités Search Console (lampe torche)

Outil propriétaire : `scripts/analytics/opportunity-lens.md` (commande, paramètres, seuils, limites).
Il lit hors ligne un export agrégé déjà autorisé ; sans export, écrire « mesure indisponible » et ne
rien estimer. Un nouvel export passe par la décision 224.

1. Lancer la lentille sur la gamme, sortie dans le dossier de mission, hors du dépôt.
2. Une fiche par opportunité : vérifier la page responsable avec la section « Intention → route ».
   Un besoin sans page observée se consigne ; il ne crée ni URL ni mot-clé.
3. Offre, marge ou montage inconnu : le dire et passer au 10. Aucune note de priorité fabriquée ;
   l'ordre des gammes reste celui de la section précédente.
4. Rattacher chaque fiche à l'unique dossier de sa gamme avec `scripts/analytics/dossiers-seo.ts`
   (section « File de travail par gamme » du même guide). La file se range dans l'ordre du
   catalogue ([pages-r.md](pages-r.md), « Ordre et mise en ligne »), lu dans `docs/gammes/SUIVI.md` ou, s'il
   manque, dans le catalogue donné à la lentille. Ce rangement ne fixe aucune priorité. Une fiche par
   clé, département responsable et contrôle à faire. Relancer reprend à la première fiche incomplète.
5. Remettre au 07 une proposition. Aucune page, aucun titre ni lien ne change ici.

Liens entrants : exports manuels du rapport Liens, lus par `scripts/analytics/backlinks-gsc.md`. Total par
domaine et lien individuel ne se confondent pas ; un lien absent d'un relevé n'est pas un lien perdu.
Sources gratuites seulement ; DataForSEO et tout fournisseur facturable sont exclus, même en essai.

## V-Level

Définition décidée : décision 192 de la feuille (barème V1 à V6 du classeur V5), **décidée, non
implémentée** ; le code actuel en diffère. Ne rien recalculer ni écrire : citer le V-Level tel
qu'il est servi, avec sa source. Le V-Level vaut pour son rôle ; il ne prouve ni une compatibilité
ni un fait mécanique. Maintenance des données véhicules : skill `vehicle-ops`.

## Concurrence

Étudier les vraies pages : questions traitées, structure, formats, angles, manques (décision 42).
Ne copier ni texte, ni média, ni interface, ni donnée. Le texte publié ne cite ni concurrent ni
source de schéma. Un besoin vidéo constaté chez un concurrent part au `08-medias.md` de la gamme.

## Pages R0 à R8

Rôles, contrats et pureté : `.spec/00-canon/role-matrix.md` et `packages/seo-role-contracts/`,
source unique ; ne pas les recopier. Aucune modification d'URL, de `meta_title`, de
`meta_description` ou de H1 optimisé ; aucune suppression de page ; préserver
`catalog_signature` (CLAUDE.md, invariant 6). La redirection R4 → R3 décidée ne vaut que pour
les 43 fiches de la décision 177. Le catalogue fait foi pour la compatibilité.

## Intention → route

Chaque question relevée reçoit le rôle qui la porte, d'après `.spec/00-canon/role-matrix.md` et
`packages/seo-role-contracts/`, sans les recopier. Une question d'une autre page que celle du
dossier se note avec ce rôle et part au 07 ; elle n'élargit pas la page.

- Diagnostic : questionnaire, analyse et résultat restent dans `/diagnostic-auto`, capacité de
  navigation sans rôle SEO ni URL indexable (P55). Relayer un résultat existant du moteur : skill
  `diagnostic-orientation`.
- R5 = orientation générique ; dès que véhicule, kilométrage, historique et contexte se croisent, la
  question sort du rôle éditorial vers l'outil (matrice, distinction R5 / outil). Le sort de R5
  n'est pas réglé (P49 proposé par #2309, non ratifié) : ni contenu R5 nouveau, ni destination R4,
  R5 ou R6 depuis l'accueil (P55).

## Cannibalisation

Avant de proposer une section, vérifier que son intention n'est pas déjà le rôle principal d'une
autre page (un rôle principal par artefact, contrôle G3 de la matrice). Outils existants, état à
vérifier avant usage : `scripts/seo/audit-cross-gamme-overlap.ts`,
`backend/src/modules/seo/validation/page-role-validator.service.ts`, skill `seo-gamme-audit`
(anti-duplicate servi). Un doublon se remonte au 07 ; jamais de suppression ni de redirection
(invariant 6).

## Analyse SERP

Premiers résultats Google.fr, PAA et recherches associées : [collecte](collecte.md) (Google
France, `seo-paa-scraper`). On en tire questions, formats, angles et manques (décision 42) ; une
position se cite avec sa date et sa source, jamais estimée. Pour passer un relevé à la
lentille, le contrôler avec `scripts/analytics/serp-releve.md` ; six résultats vus s'annoncent six. Cet
outil ne remplace pas le relevé obligatoire de R1 et R3 ([collecte](collecte.md)). Sortie : couverture des questions des
meilleurs contenus par gamme (rapport de la décision 42).

## Réponses des IA (GEO)

Mesure : protocole manuel, jusqu'à trois essais par question et moteur, verdict des cibles et calcul des
taux dans `workspaces/ai-probe/README.md`. Une cible non prouvée reste nulle. Une mention, une
citation, une visite et une vente sont quatre faits distincts.

Quand la fiche d'opportunité dit la réponse IA utile (explication ou choix), le dossier de gamme porte
un passage citable : réponse en deux ou trois phrases, conditions et exceptions, preuve datée de la
table des affirmations, tableau de choix si le lecteur doit choisir, page de destination observée.
Refuser classement acheté, faux avis, FAQ de remplissage et promesse de citation. L'accès des robots
se lit dans la configuration locale ; s'il n'est pas établi, l'écrire.

## Maillage

Un lien interne ne vise qu'une URL existante, permise pour le rôle (`ALLOWED_LINKS`,
`backend/src/modules/seo/types/page-role.types.ts` ; écarts de R0 relevés par P55, non
corrigés). Liens réellement servis : `seo-gamme-audit`. Aucune page créée pour porter un lien ;
un lien manquant se remonte au 07.

### Lien d'une R1 vers un guide R3

Méthode commune à toutes les gammes. Entrée : le `pg_id` réel de la R1 source, résolu par le
catalogue. La décision se prend ici ; relevés, états et cas de contrôle sont dans
[G8 de `seo-gamme-audit`](../../../../workspaces/seo-batch/.claude/skills/seo-gamme-audit/SKILL.md#g8--liens-r1-vers-r3).
Aucune association entre deux gammes n'est acquise d'avance : ni par famille, ni par ressemblance
de nom, ni parce qu'une gamme voisine a reçu un lien. Un cas pilote ne vaut que pour sa paire.

**Ce que dit la matrice.** Ne pas confondre :

- **Bascule de R1.** « Bascule » et `handoff_targets` de R1 n'envoient vers R3 que pour le besoin
  « comment remplacer ». C'est le seul motif de bascule vers R3 nommé pour R1.
- **Périmètre de R3.** Le tableau canonique permet à R3 de traiter comment agir, remplacer, contrôler
  ou entretenir. Il qualifie la page cible ; il n'ajoute aucun motif de bascule à R1.
- **Maillage de R1.** Les sorties autorisées de R1 admettent des renvois vers R3 sans en fixer le
  motif. Un lien fondé sur autre chose que le remplacement (contrôle, entretien, confusion entre
  deux pièces) se justifie donc paire par paire, et la proposition nomme ce motif.
- **Bloc codé pour une paire.** Il applique une décision propre à cette paire. Il n'étend pas la
  bascule de R1 et ne sert pas de précédent à une autre gamme.

`ALLOWED_LINKS` ne cite que R1 → R2 : écart à remonter au 07 et au 02, sans modifier la constante
ni en déduire une interdiction ou une dérogation.

Réunir ces preuves avant de décider, chacune avec sa source et sa date :

1. **Intention.** Quelle question le client de cette R1 se pose-t-il ? Dire si elle relève de la
   bascule « comment remplacer » ou d'un autre motif. Acheter ou choisir sa pièce reste sur R1 et
   R2. Les CSV et la Search Console mesurent la demande ; ils ne prouvent ni un fait technique ni
   la pertinence d'un guide.
2. **Catalogue.** Les deux gammes existent, sont distinctes et ont une relation établie (10).
   Pour le guide propre, vérifier seulement qu'il porte le même `pg_id`.
3. **WIKI validé.** La fiche admise soutient ce que le lien affirme (rôle des pièces, contrôle
   commun, confusion fréquente). Fiche absente ou non admise : affirmation non prouvée.
4. **Guide publié.** La page conseils est réellement servie et ses robots sont qualifiés (G8). Une
   ligne en base, un export ou une maquette ne suffit pas.
5. **Passage.** Le guide traite la pièce de la R1 dans une section identifiable, citée dans le
   rapport. Une simple mention du nom ne suffit pas.
6. **Cannibalisation.** Le lien et son texte laissent au guide l'intention R3 et à la R1 la
   sélection (§ Cannibalisation). Pas de procédure recopiée sur la R1.

Examiner le guide propre en premier, puis rendre une seule décision par paire :

- **Guide propre** : la gamme a son guide publié et aucun lien utile n'y mène. Proposer un lien.
- **Autre guide pertinent** : pas de guide propre publié, ou question distincte qu'il ne traite
  pas ; preuves 1 à 6 réunies pour l'autre guide. Proposer un seul lien, avec la phrase qui dit
  pourquoi.
- **Lien déjà suffisant** : un lien visible et valide mène déjà au guide retenu, gabarit compris.
  Ne rien ajouter.
- **Aucun lien** : un fait établi écarte la paire (pas de besoin R3, pas de passage, cible absente
  ou redirigée sans page utile, cannibalisation). Consigner le motif.
- **Incertain** : une preuve nécessaire manque, n'a pas été lue ou se contredit. Nommer la preuve
  à obtenir, ne rien proposer.

« Aucun lien » est un résultat normal. Il n'appelle ni R3 nouvelle, ni lien de remplacement vers R4
ou R6, ni changement de robots.

**Robots.** Une source `noindex, follow` n'est pas une interdiction de lien : ses liens se jugent
comme les autres, et sa directive reste propre à cette R1. Une cible `noindex` se qualifie selon
son rôle et sa justification (G8) ; la directive seule ne rend pas fautif un lien déjà servi.

La proposition remise au 07 comporte : source, cible, motif, titre du bloc, ancre, phrase,
emplacement, preuves 1 à 6, risque et retour arrière. L'ancre nomme le sujet du guide.

**Validation et écriture.** Trois accords distincts, dont aucun n'entraîne le suivant :

1. valider la méthode permet de l'utiliser pour auditer et proposer, en lecture seule ;
2. valider une paire retient cette proposition ; la validation d'un lot nomme chacune de ses paires ;
3. autoriser l'écriture exige un mandat qui nomme la modification, les fichiers ou données et
   l'environnement. Publication, base et PROD gardent leurs propres accords.

Marwane valide avant tout changement. Rien ne s'écrit automatiquement.

## Mesure privée par gamme et reprise hors ligne

Cette procédure sert à la réception d’un export, d’un relevé ou d’une correction datée. L’audit reste consultatif. Le développeur habilité exécute dans une copie isolée, sans réseau, sans accès à un service réel et sans installation. Budget supplémentaire nul.

Entrées minimales : export privé conforme au [contrat Opportunity Lens](../../../../scripts/analytics/opportunity-lens.md), catalogue ordonné du 03 validé par le 10, références Ads vérifiées par empreinte et contexte privé. Pour la sonde, utiliser le [registre et le protocole IA](../../../../workspaces/ai-probe/README.md). Les chemins de la recette ci-dessous sont des montages privés. Garder les sorties hors dépôt.

~~~sh
node --require tsx/cjs scripts/analytics/opportunity-lens.ts --export /in/export.json --contexte /lot/contexte.json --sortie /out/final1
node --require tsx/cjs scripts/analytics/dossiers-seo.ts --decisions /out/final1/decisions.json --file /prive/file-seo.json
node --require tsx/cjs scripts/analytics/ai-probe-cycle.ts --cycle /lot/releve.csv
~~~

- Le 07 rapproche les identifiants de decisions.json et le suivi dans decisions.md du dossier unique du 06. Le potentiel ne change jamais le rang. Un chemin sans référence de dossier reste à confirmer. Reprendre au premier manque documenté et conserver les autres acquis.
- Le 10 départage les variantes R2. Pour les seules réserves ouvertes, suivre la [reprise Massdoc avec le 10](../../../../scripts/analytics/opportunity-lens.md#reprendre-les-réserves-de-motorisation-avec-le-10) sur le dernier rapport vérifié. Garder R1 gamme, R3 guide, R7 constructeur et R8 véhicule. Ne pas dupliquer une fiche constructeur dans les gammes. Aucun retour automatique d’une intention historique R4, R5 ou R6. Aucun choix de compatibilité à partir d’une citation.
- Le 08 reçoit la question et la référence de la fiche dans le relevé 08-medias.md existant. Si ce relevé manque, le 07 note la question, sans aucun chiffre privé, dans `01-questions.md` du dossier de gamme et la signale au 08, qui ouvre le relevé quand sa matière existe ([pages-r.md](pages-r.md)). Ne créer ni brief ni classement supplémentaire. Pour une admission technique, le 09 conserve la source RAW et le 11 qualifie le fait avant WIKI. Le RAG consomme les contenus admis.
- Le 22 et le 07 reprennent le segment et l’indicateur initial sur des périodes comparables. Distinguer impression, clic, session, panier, commande et vente retenue. Une collecte interrompue, une cible sans preuve, un export absent ou une date de changement inconnue suspendent la conclusion concernée.
