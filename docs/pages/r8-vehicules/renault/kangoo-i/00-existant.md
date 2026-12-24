# Existant — R8 Renault Kangoo I (modèle 140021)

Ouvert le 2026-12-23. Un dossier par modèle, une partie par motorisation. Règles :
[index des pages](../../../README.md).

## Pages servies

Lues en PROD le 2026-12-23 entre 23:30 et 23:40 UTC.

- Page modèle : `/constructeurs/renault-140/kangoo-i-140021.html` répond 410, « noindex ».
- `/blog-pieces-auto/auto/renault/kangoo-i` est servie, 200, « index, follow », avec deux H1 et 19
  motorisations. Sort de cette page : décision de Marwane, non prise.
- Les 19 pages de motorisation répondent 200. Toutes sont « index, follow ».
- Page rédigée ici : `/constructeurs/renault-140/kangoo-i-140021/1-9-d-8990.html`, 200, « index, follow ».
- Titre servi : « Pièces RENAULT KANGOO I 1.9 D à mini prix ». Il ne dit pas la puissance. La description servie répète le mot « neuves ».
- H1 servi : « RENAULT KANGOO I 1.9 D 64 ch de 1997 à 2001 ».
- Carrosserie servie : « Monospace ».
- Texte : aucune question-réponse. Deux conseils parlent d'un choix entre deux motorisations
  (« Puissance proche ≠ moteur identique », « En cas de doute entre deux motorisations »), ce que la
  règle ci-dessous écarte.

## Règle de contenu

Décision de Marwane du 21 déc. 2026 (rectificatif DS-21) : une page R8 correspond à une seule
motorisation, déjà choisie. Aucune comparaison de motorisations dans le texte, les questions, les
conseils ou les balises. Le choix entre versions se traite en [R7](../../../r7-constructeurs/renault/04-contenu.md).

## Motorisations affichées par le catalogue

Lues dans l'API publique du site, celle de la page du blog, le 2026-12-23. À confirmer chez le
constructeur avant tout usage comme fait technique (décision 159). Les corrections de données ne se
font pas ici.

| Type | Moteur | Carburant | Puissance | Période |
|---|---|---|---|---|
| 8989 | 1.9 D | diesel | 54 ch, 40 kW | 1997, fin non indiquée |
| 18618 | 1.5 dCi | diesel | 57 ch, 42 kW | 2003, fin non indiquée |
| 58573 | 1.5 dCi | diesel | 61 ch, 45 kW | 2005-2010 |
| **8990** | 1.9 D | diesel | 64 ch, 47 kW | 1997-2001 |
| 16285 | 1.5 dCi | diesel | 65 ch, 48 kW | 2001, fin non indiquée |
| 27220 | 1.9 RXED | diesel | 65 ch, 48 kW | 1999-2001 |
| 19034 | 1.5 dCi | diesel | 68 ch, 50 kW | 2005, fin non indiquée |
| 16500 | 1.9 dCi 4x4 (Phase 1) | diesel | 80 ch, 59 kW | 2001, fin non indiquée |
| 14575 | 1.9 dTi | diesel | 80 ch, 59 kW | 2000, fin non indiquée |
| 16889 | 1.5 dCi | diesel | 82 ch, 60 kW | 2002, fin non indiquée |
| 19035 | 1.5 dCi | diesel | 84 ch, 62 kW | 2005, fin non indiquée |
| 17326 | 1.9 dCi 4x4 (Phase 2) | diesel | 84 ch, 62 kW | 2003, fin non indiquée |
| 8987 | 1.2 | essence | 58 ch, 43 kW | 1997, fin non indiquée |
| 52449 | 1.0 RN 16V | essence | 70 ch, 50 kW | 2002-2007 |
| 16209 | 1.2 16V | essence | 75 ch, 55 kW | 2001, fin non indiquée |
| 8988 | 1.4 | essence | 75 ch, 55 kW | 1997, fin non indiquée |
| 20585 | 1.6 | essence | 90 ch, 66 kW | 1999-2001 |
| 16205 | 1.6 16V | essence | 95 ch, 70 kW | 2001, fin non indiquée |
| 16206 | 1.6 16V 4x4 | essence | 95 ch, 70 kW | 2001, fin non indiquée |

L'API générale des motorisations n'en renvoie que 16 : 8987, 8988 et 8989 y manquent. La page du blog les affiche toutes.

Codes moteur du catalogue pour le type 8990 : F8Q 630 et F8Q 632. Ils ne sont pas affichés sur la page
servie.

## Noms voisins

Matière pour la [R7](../../../r7-constructeurs/renault/00-existant.md), relevée seulement. Rien n'en est dit sur la page R8.

- Kangoo I (140021, « Monospace », à partir de 1997) et Kangoo I Express (140022, « Fourgonnette », à partir de 1997) sont deux modèles du catalogue, avec deux adresses.
- Le nom « Express » désigne aussi un autre modèle ([dossier Express](../express/00-existant.md)).

## Recherche et preuves déjà disponibles

- Contrat du rôle : `packages/seo-role-contracts/src/contracts/r8.ts`. Il n'autorise pas le balisage
  FAQ.
- Fiche WIKI : aucune pour ce modèle au commit `ce56687`.
- Aucune notice en ligne pour cette génération sur le site de Renault. Les Kangoo proposés y sont plus récents : Kangoo 2 phase 2, Be Bop, Kangoo ZE, puis le Kangoo actuel, à partir de septembre 2024, et sa version électrique. Rien n'en est repris : ce n'est pas la bonne génération.

## Reprise

Prêt : texte court proposé pour la 1.9 D (8990). Manque : source constructeur pour cette génération, avis du
06 et du 11, accord sur le titre et la description, textes des 18 autres motorisations.
