# Existant — R8 Renault Clio I (modèle 140002)

Ouvert le 2026-12-24. Un dossier par modèle, une partie par motorisation. Règles :
[index des pages](../../../README.md).

## Pages servies

Lues en PROD le 2026-12-24 entre 01:02 et 01:10 UTC.

- Page modèle : `/constructeurs/renault-140/clio-i-140002.html` répond 410, « noindex ».
- `/blog-pieces-auto/auto/renault/clio-i` est servie, 200, « index, follow », avec deux H1 et 18 motorisations. Sort de cette page : décision de Marwane, non prise.
- Les 18 pages de motorisation répondent 200. Dix-sept sont « index, follow », dont celle-ci. La 77182 est « noindex, nofollow » : aucun texte pour elle.
- Page rédigée ici : `/constructeurs/renault-140/clio-i-140002/1-2-chipie-14908.html`, 200, « index, follow ».
- Titre servi : « Pièces RENAULT CLIO I 1.2 Chipie à prix discount ». Il ne dit pas la puissance.
- H1 servi : « RENAULT CLIO I 1.2 (Phase 2) 54 ch de 1996 à 1996 ».
- Carrosserie servie : « 3/5 portes ».
- Texte : aucune question-réponse. Deux conseils parlent d'un choix entre deux motorisations
  (« Puissance proche ≠ moteur identique », « En cas de doute entre deux motorisations »), ce que la
  règle ci-dessous écarte.

## Règle de contenu

Décision de Marwane du 21 déc. 2026 (rectificatif DS-21) : une page R8 correspond à une seule
motorisation, déjà choisie. Aucune comparaison de motorisations dans le texte, les questions, les
conseils ou les balises. Le choix entre versions se traite en [R7](../../../r7-constructeurs/renault/04-contenu.md).

## Motorisations affichées par le catalogue

Lues dans l'API publique du site, celle de la page du blog, le 2026-12-24. À confirmer chez le
constructeur avant tout usage comme fait technique (décision 159). Les corrections de données ne se
font pas ici.

| Type | Moteur | Carburant | Puissance | Période |
|---|---|---|---|---|
| 8416 | 1.9 D | diesel | 54 ch, 40 kW | 1997-1998 |
| 10318 | 1.9 D | diesel | 65 ch, 48 kW | 1996-1998 |
| 8247 | 1.1 | essence | 46 ch, 34 kW | 1991-1998 |
| 11416 | 1.2 (Phase 1) | essence | 54 ch, 40 kW | 1991-1996 |
| **14908** | 1.2 (Phase 2) | essence | 54 ch, 40 kW | 1996 |
| 2128 | 1.2 (Phase 1) | essence | 58 ch, 43 kW | 1990-1998 |
| 5645 | 1.2 (Phase 2) | essence | 58 ch, 43 kW | 1996-1998 |
| 77182 | 1.6 | essence | 74 ch, 54 kW | 1991-1999 |
| 17854 | 1.4 | essence | 75 ch, 55 kW | 1991-1998 |
| 2129 | 1.4 | essence | 79 ch, 58 kW | 1991-1998 |
| 2131 | 1.8 (Phase 1) | essence | 88 ch, 65 kW | 1991-1998 |
| 3767 | 1.8 (Phase 2) | essence | 90 ch, 66 kW | 1994-1998 |
| 8612 | 1.7 | essence | 92 ch, 68 kW | 1991-1993 |
| 8699 | 1.8 | essence | 95 ch, 70 kW | 1991-1998 |
| 3768 | 1.8 Rsi (Phase 2) | essence | 107 ch, 79 kW | 1995-1998 |
| 4806 | 1.8 Rsi (Phase 1) | essence | 109 ch, 80 kW | 1993-1995 |
| 2130 | 1.8 16V | essence | 135 ch, 99 kW | 1991-1996 |
| 4807 | 2.0 Williams | essence | 147 ch, 108 kW | 1994-1998 |

L'API générale des motorisations n'en renvoie aucune : elle répond « Catalogue à partir de l'année 2000 ». La Clio I manque aussi dans sa liste des modèles Renault. Les pages restent pourtant servies, et la page du blog affiche les 18.

Code moteur du catalogue pour le type 14908 : C3G 720. Il n'est pas affiché sur la page servie. Le titre et la description disent « Chipie », le H1 et la fiche technique disent « Phase 2 » : même version, deux noms.

## Noms voisins

Matière pour la [R7](../../../r7-constructeurs/renault/00-existant.md), relevée seulement. Rien n'en est dit sur la page R8.

- Les Clio II, III, IV et V sont d'autres modèles du catalogue. Le nom « Clio » seul ne suffit pas.

## Recherche et preuves déjà disponibles

- Contrat du rôle : `packages/seo-role-contracts/src/contracts/r8.ts`. Il n'autorise pas le balisage
  FAQ.
- Fiche WIKI : aucune pour ce modèle au commit `ce56687` ; la proposition `renault-clio-3` concerne une autre génération.
- Aucune notice de la Clio I sur le [site des notices de Renault](https://www.user-manual.renault.com/fr/notices), consulté le 2026-12-24. La plus ancienne Clio trouvée par la recherche du site est la Clio 3.
- Aucun dossier antérieur.

## Reprise

Prêt : texte court proposé pour la 1.2 Chipie (14908). Manque : source constructeur pour ce véhicule, avis du 06 et du 11, accord sur le titre et la description, textes des 17 autres motorisations.
