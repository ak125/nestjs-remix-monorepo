# Existant — R8 Peugeot 207 (modèle 128018)

Ouvert le 2026-12-23. Un dossier par modèle, une partie par motorisation. Règles :
[index des pages](../../../README.md).

## Pages servies

Lues en PROD le 2026-12-23 entre 22:57 et 23:03 UTC.

- Page modèle, deux adresses :
  - `/constructeurs/peugeot-128/207-128018.html` répond 410, « noindex » ;
  - `/blog-pieces-auto/auto/peugeot/207` est servie : 200, « index, follow », canonique vers
    elle-même, deux H1 (« Choisissez votre PEUGEOT 207 » et « PEUGEOT 207 »), liens vers les 19
    motorisations du tableau ci-dessous. Sort de ces pages : décision de Marwane, non prise.
- Les 19 pages de motorisation répondent 200. 17 sont « index, follow » ; la 1.4 72 ch (19348) et la
  1.4 HDi 70 ch (76369) sont « noindex, nofollow ».
- Page rédigée ici : `/constructeurs/peugeot-128/207-128018/1-6-hdi-33261.html`, 200, « index, follow ».
- Titre servi : « Pièces PEUGEOT 207 1.6 HDi pas cher ». C'est mot pour mot celui de la page 19353 : il
  ne dit pas la puissance.
- H1 servi : « PEUGEOT 207 1.6 HDI 112 ch de 2009 à 2012 ». Puissance et années lues dans la réponse.
- Texte : aucune question-réponse. Deux conseils parlent d'un choix entre deux motorisations
  (« Puissance proche ≠ moteur identique », « En cas de doute entre deux motorisations »), ce que la
  règle ci-dessous écarte.

## Règle de contenu

Décision de Marwane du 21 déc. 2026 (rectificatif DS-21) : une page R8 correspond à une seule
motorisation, déjà choisie. Le client n'y hésite pas entre deux versions. Aucune comparaison de
motorisations dans le texte, les questions, les conseils ou les balises. Le choix entre versions se
traite en [R7](../../../r7-constructeurs/peugeot/04-contenu.md).

## Motorisations affichées par le catalogue

Lues dans l'API publique du site le 2026-12-23. À confirmer chez le constructeur avant tout usage
comme fait technique (décision 159). Les corrections de données ne se font pas ici.

| Type | Moteur | Carburant | Puissance | Période |
|---|---|---|---|---|
| 19354 | 1.4 HDI | diesel | 68 ch, 50 kW | 2006-2015 |
| 57720 | 1.9 D | diesel | 69 ch, 51 kW | 2008-2012 |
| 76369 | 1.4 HDi | diesel | 70 ch, 52 kW | 2011-2015 |
| 19352 | 1.6 HDI 16V | diesel | 90 ch, 66 kW | 2006-2013 |
| 57721 | 2.0 HDI | diesel | 90 ch, 66 kW | 2008-2012 |
| 33260 | 1.6 HDI | diesel | 92 ch, 68 kW | 2009-2012 |
| 19353 | 1.6 HDI 16V | diesel | 109 ch, 80 kW | 2006-2013 |
| **33261** | 1.6 HDI | diesel | 112 ch, 82 kW | 2009-2012 |
| 19348 | 1.4 | essence | 72 ch, 53 kW | 2006-2013 |
| 19349 | 1.4 16V | essence | 88 ch, 65 kW | 2006-2013 |
| 26630 | 1.4 16V | essence | 95 ch, 70 kW | 2007-2013 |
| 58571 | 1.4 16V | essence | 98 ch, 72 kW | 2009-2012 |
| 13007 | 1.6 16V | essence | 106 ch, 79 kW | 2008-2013 |
| 19350 | 1.6 16V (Phase 1) | essence | 109 ch, 80 kW | 2006-2013 |
| 13004 | 1.6 16V (Phase 2) | essence | 110 ch, 81 kW | 2008-2013 |
| 22681 | 1.6 16V VTI | essence | 120 ch, 88 kW | 2007-2012 |
| 19351 | 1.6 16V TURBO | essence | 150 ch, 110 kW | 2006-2013 |
| 33259 | 1.6 16V TURBO | essence | 156 ch, 115 kW | 2009-2012 |
| 22685 | 1.6 16V RC | essence | 174 ch, 128 kW | 2007-2012 |

La 207 SW, la 207 CC et la 207 Passion sont d'autres modèles du catalogue
([liste](../../../r7-constructeurs/peugeot/00-existant.md)).

À confirmer :

- la notice Peugeot de mars 2010 à février 2011 nomme « 110 ch » le moteur 1,6 litre HDi de 82 kW
  (1 560 cm³, boîte manuelle à 6 rapports, filtre à particules). Le catalogue affiche 112 ch pour
  82 kW. Le rapprochement avec le type 33261 repose sur la cylindrée, les kilowatts et la période ;
- les moteurs 1.9 D 69 ch (57720) et 2.0 HDi 90 ch (57721) ne figurent dans aucune des deux notices
  lues, qui ne donnent en diesel que des 1.4 et des 1.6 HDi.

## Recherche et preuves déjà disponibles

- Contrat du rôle : `packages/seo-role-contracts/src/contracts/r8.ts`. Il n'autorise pas le balisage
  FAQ. Termes écartés : `backend/src/config/r8-keyword-plan.constants.ts`.
- Fiche WIKI : aucune. Dossier d'octobre 2026 dans l'archive de pilotage : ouvert, sans contenu.
- Notices Peugeot : lues, absentes de RAW ([04-contenu.md](04-contenu.md), sources).

## Reprise

Prêt : texte proposé pour la 1.6 HDi 112 ch. Manque : sources archivées, avis du 06 et du 11, accord
sur le titre et la description, textes des 18 autres motorisations.
