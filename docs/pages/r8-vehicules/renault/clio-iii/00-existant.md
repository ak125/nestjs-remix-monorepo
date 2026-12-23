# Existant — R8 Renault Clio III (modèle 140004)

Ouvert le 2026-12-23. Un dossier par modèle, une partie par motorisation. Règles :
[index des pages](../../../README.md).

## Pages servies

Lues en PROD le 2026-12-23 à 21:50 UTC.

- Page modèle, deux adresses :
  - `/constructeurs/renault-140/clio-iii-140004.html` répond 410, « noindex » ;
  - `/blog-pieces-auto/auto/renault/clio-iii` est servie (relue à 22:00 UTC) : 200, « index, follow »,
    canonique vers elle-même, deux H1 (« Choisissez votre RENAULT CLIO III » et « RENAULT CLIO III »),
    liens vers les 18 motorisations du tableau ci-dessous. Route
    `frontend/app/routes/blog-pieces-auto.auto.$marque.$modele.tsx`.
    Sort de cette page : décision de Marwane, non prise.
- Ce dossier sert d'abord aux pages de motorisation.
- Première page : `/constructeurs/renault-140/clio-iii-140004/1-5-dci-19052.html`, 200, « index, follow ».
- Titre servi : « Pièces RENAULT CLIO III 1.5 dCi à prix discount ». Il ne dit pas la puissance ; ceux
  de la 88 ch et de la 106 ch non plus.
- H1 servi : « RENAULT CLIO III 1.5 dCi 86 ch de 2005 à 2012 ».
- Texte : même trame sur les trois pages lues (86, 88 et 106 ch). Aucune question-réponse.

## Règle de contenu

Décision de Marwane du 21 déc. 2026 (rectificatif DS-21) : une page R8 correspond à une seule
motorisation, déjà choisie. Le client n'y hésite pas entre deux versions. Aucune comparaison de
motorisations dans le texte, les questions, les conseils ou les balises.

## Motorisations affichées par le catalogue

Lues le 2026-12-23. À confirmer chez le constructeur avant tout usage comme fait technique
(décision 159). Les corrections de données ne se font pas ici.

| Type | Moteur | Carburant | Puissance | Période |
|---|---|---|---|---|
| 26627 | 1.5 dCi | diesel | 64 ch, 47 kW | 2005-2012 |
| 19051 | 1.5 dCi | diesel | 68 ch, 50 kW | 2005-2012 |
| 34744 | 1.5 dCi | diesel | 75 ch, 55 kW | 2010-2014 |
| **19052** | 1.5 dCi | diesel | 86 ch, 63 kW | 2005-2012 |
| 34746 | 1.5 dCi | diesel | 88 ch, 65 kW | 2010-2014 |
| 19053 | 1.5 dCi | diesel | 106 ch, 78 kW | 2005-2014 |
| 27329 | 1.2 16V | essence | 58 ch, 43 kW | 2006-2010 |
| 19047 | 1.2 16V | essence | 65 ch, 48 kW | 2005-2014 |
| 19045 | 1.2 16V | essence | 75 ch, 55 kW | 2005-2014 |
| 23045 | 1.2 16V (Phase 1) | essence | 101 ch, 74 kW | 2007-2014 |
| 11056 | 1.2 16V (Phase 2) | essence | 103 ch, 76 kW | 2010-2014 |
| 19050 | 1.4 16V | essence | 98 ch, 72 kW | 2005-2012 |
| 19048 | 1.6 16V | essence | 88 ch, 65 kW | 2005-2007 |
| 19049 | 1.6 16V | essence | 112 ch, 82 kW | 2005-2014 |
| 31207 | 1.6 16V GT | essence | 128 ch, 94 kW | 2009-2014 |
| 22674 | 2.0 16V | essence | 139 ch, 102 kW | 2006-2014 |
| 19355 | 2.0 16V Sport (Phase 1) | essence | 197 ch, 145 kW | 2006-2012 |
| 31527 | 2.0 16V Sport (Phase 2) | essence | 200 ch, 148 kW | 2008-2014 |

Le break est un autre modèle du catalogue (140005) ; il aura son propre dossier.

À confirmer (relevé de la PR #2224) :

- trois autres 1.5 dCi (65, 82 et 103 ch) sont en base sans être affichées ;
- des codes d'homologation rattachés au type 19052 portent 84 ch et 62 kW. Le texte ne doit donc
  pas affirmer que « 63 kW » suffit à reconnaître cette voiture.

## Recherche et preuves déjà disponibles

- Maquette et relevé : PR #2224 ([10-maquettes.md](10-maquettes.md)).
- Contrat du rôle : `packages/seo-role-contracts/src/contracts/r8.ts`. Il n'autorise pas le balisage
  FAQ. Termes écartés : `backend/src/config/r8-keyword-plan.constants.ts`.
- Fiche WIKI : `proposals/renault-clio-3.md`, commit `e512d57`, statut « proposed ». Son corps vient
  de l'ancien RAG et n'est pas validé : ne rien en reprendre sans source.

## Reprise

Prêt : rendu réel gardé par Marwane le 2026-12-23 comme base des pages véhicule, texte proposé pour
la 86 ch. Manque : sources archivées, avis du 06 et du 11, sort des liens du catalogue vers des
pages de pièces sans offre (point ouvert de #2224), textes des autres motorisations.
