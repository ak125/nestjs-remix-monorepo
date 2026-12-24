# Existant — R8 Peugeot 307 (modèle 128035)

Ouvert le 2026-12-24. Un dossier par modèle, une partie par motorisation. Règles :
[index des pages](../../../README.md).

## Pages servies

Lues en PROD le 2026-12-24 entre 01:02 et 01:10 UTC.

- Page modèle : `/constructeurs/peugeot-128/307-128035.html` répond 410, « noindex ».
- `/blog-pieces-auto/auto/peugeot/307` est servie, 200, « index, follow », avec deux H1 et 14 motorisations. Sort de cette page : décision de Marwane, non prise.
- Les 14 pages de motorisation répondent 200. Toutes sont « index, follow ».
- Page rédigée ici : `/constructeurs/peugeot-128/307-128035/1-6-hdi-19341.html`, 200, « index, follow ».
- Titre servi : « Pièces PEUGEOT 307 1.6 HDi pas cher ». Il ne dit pas la puissance.
- H1 servi : « PEUGEOT 307 1.6 HDI 90 ch de 2005 à 2009 ».
- Carrosserie servie : « 3/5 portes ».
- Texte : aucune question-réponse. Deux conseils parlent d'un choix entre deux motorisations
  (« Puissance proche ≠ moteur identique », « En cas de doute entre deux motorisations »), ce que la
  règle ci-dessous écarte.

## Règle de contenu

Décision de Marwane du 21 déc. 2026 (rectificatif DS-21) : une page R8 correspond à une seule
motorisation, déjà choisie. Aucune comparaison de motorisations dans le texte, les questions, les
conseils ou les balises. Le choix entre versions se traite en [R7](../../../r7-constructeurs/peugeot/04-contenu.md).

## Motorisations affichées par le catalogue

Lues dans l'API publique du site, celle de la page du blog, le 2026-12-24. À confirmer chez le
constructeur avant tout usage comme fait technique (décision 159). Les corrections de données ne se
font pas ici.

| Type | Moteur | Carburant | Puissance | Période |
|---|---|---|---|---|
| 16545 | 1.4 HDI | diesel | 68 ch, 50 kW | 2001-2005 |
| **19341** | 1.6 HDI | diesel | 90 ch, 66 kW | 2005-2009 |
| 15903 | 2.0 HDI | diesel | 90 ch, 66 kW | 2000-2007 |
| 15904 | 2.0 HDI | diesel | 107 ch, 79 kW | 2000-2007 |
| 17989 | 1.6 HDI | diesel | 109 ch, 80 kW | 2004-2009 |
| 17843 | 2.0 HDI | diesel | 136 ch, 100 kW | 2003-2007 |
| 16182 | 1.4 | essence | 75 ch, 55 kW | 2000-2003 |
| 17988 | 1.4 16V | essence | 88 ch, 65 kW | 2003-2007 |
| 15901 | 1.6 16V (Phase 1) | essence | 109 ch, 80 kW | 2000-2007 |
| 13002 | 1.6 16V (Phase 2) | essence | 110 ch, 81 kW | 2006-2012 |
| 15902 | 2.0 16V | essence | 136 ch, 100 kW | 2000-2005 |
| 18638 | 2.0 16V | essence | 140 ch, 103 kW | 2005-2007 |
| 57739 | 2.0 Feline | essence | 143 ch, 105 kW | 2008-2011 |
| 18776 | 2.0 16V | essence | 177 ch, 130 kW | 2005-2007 |

L'API générale des motorisations renvoie les 14.

Codes moteur du catalogue pour le type 19341 : 9HV (DV6TED4B et DV6TED4BU) et 9HX (DV6ATED4). La notice Peugeot donne 9HVC et 9HXC pour le 90 ch : ils concordent. Trois des quinze « Références d'identification » servies sont classées « D » dans l'API et non « F » : à vérifier par le 10.

## Noms voisins

Matière pour la [R7](../../../r7-constructeurs/peugeot/00-existant.md), relevée seulement. Rien n'en est dit sur la page R8.

- Le catalogue distingue la 307 (128035), la 307 Berline à coffre séparé (128100), la 307 Break (128036), la 307 SW (128038) et la 307 CC (128037).

## Recherche et preuves déjà disponibles

- Contrat du rôle : `packages/seo-role-contracts/src/contracts/r8.ts`. Il n'autorise pas le balisage
  FAQ.
- Fiche WIKI : aucune pour ce modèle au commit `ce56687`.
- Notices Peugeot de la 307 : publiques, huit éditions de janvier 2002 à décembre 2008. Les quatre dernières, de juin 2005 à décembre 2008, ont été lues pour ce dossier. Il n'y en a pas pour avril et mai 2005, pour juin 2006 à février 2007, ni pour 2009. Absentes de RAW.
- Aucun dossier antérieur.

## Reprise

Prêt : texte proposé pour la 1.6 HDi (19341). Manque : notices archivées dans RAW, avis du 06 et du 11, accord sur le titre et la description, textes des 13 autres motorisations.
