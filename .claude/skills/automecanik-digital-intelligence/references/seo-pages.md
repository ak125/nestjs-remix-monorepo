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
4. Remettre au 07 une proposition. Aucune page, aucun titre ni lien ne change ici.

## V-Level

Définition décidée : décision 192 de la feuille (barème V1 à V6 du classeur V5), **décidée, non
implémentée** ; le code actuel en diffère. Ne rien recalculer ni écrire : citer le V-Level tel
qu'il est servi, avec sa source. Le V-Level vaut pour son rôle ; il ne prouve ni une compatibilité
ni un fait mécanique. Maintenance des données véhicules : skill `vehicle-ops`.

## Concurrence

Étudier les vraies pages : questions traitées, structure, formats, angles, manques (décision 42).
Ne copier ni texte, ni média, ni interface, ni donnée. Le texte publié ne cite ni concurrent ni
source de schéma.

## Grille de parcours pour l'audit gamme et véhicule

- Relier les intentions attestées à R1, R2, R3, R7 et R8 par les contrats ci-dessous. Sur le graphe
  observé, mesurer profondeur depuis une entrée citée et retours autorisés, canonical, robots et
  contradictions avec les extraits sitemap disponibles. Un échantillon ne prouve pas l'orphelinat.
- Rapprocher items visibles et JSON-LD à référence identique (prix, devise, stock, disponibilité,
  compatibilité catalogue). Une liste multi-références n'exige pas une fiche produit unique.
- Pour les requêtes françaises prouvées, comparer si disponibles deux ou trois pages de même
  intention observées sur Google France. Noter URL, date, source et différences de sélection
  véhicule, réassurance, choix, questions, images, vidéos et freins. Prix comparables seulement
  à référence, conditionnement et frais équivalents. Backlinks sur données existantes uniquement.
- GEO — distinguer clarté, justesse automobile sourcée et accessibilité des réponses des citations IA
  effectivement observées. Pas de score prédictif. Réutiliser les signatures et contrôles ci-dessous.
  Pour la cannibalisation, vérifier intention commune et requête × page à périodes comparables.
  Texte similaire ou simple coapparition ne suffisent pas.
- Relier chaque obstacle à son étape et à un indicateur. Exports agrégés autorisés uniquement,
  avec pays, appareil, période, source, numérateur et dénominateur. Séparer clics GSC, sessions
  organiques GA4, sélection, panier et achat. Ne déduire ni événement ni causalité. Historique
  distinct du résultat DEV. Pour INP, LCP et CLS suivre `web-vitals-audit` (terrain, qualité RUM
  et laboratoire séparés). Toute source manquante donne « non mesuré », avec le motif.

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
position se cite avec sa date et sa source, jamais estimée. Sortie : couverture des questions des
meilleurs contenus par gamme (rapport de la décision 42).

## Réponses des IA (GEO)

Mesure : protocole manuel et calcul des taux dans `workspaces/ai-probe/README.md`. Une mention, une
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
