# Existant — R8 Renault Master II (modèle 140038)

Ouvert le 2026-12-23. Un dossier par modèle, une partie par motorisation. Règles :
[index des pages](../../../README.md).

## Pages servies

Lues en PROD le 2026-12-23 entre 23:30 et 23:40 UTC.

- Page modèle : `/constructeurs/renault-140/master-ii-140038.html` répond 410, « noindex ».
- `/blog-pieces-auto/auto/renault/master-ii` est servie, 200, « index, follow », avec deux H1 et 15
  motorisations. Sort de cette page : décision de Marwane, non prise.
- Les 15 pages de motorisation répondent 200. 4 sont « noindex, nofollow » : 2.8 dTi L1H1 4x4 (77280), 2.8 dTi MB L2H2 4x4 (77281), 2.5 dCi 4x4 (77278), 2.5 dCi CC MB L1H1-2 L2H1-2 L3H2 (77279).
- Page rédigée ici : `/constructeurs/renault-140/master-ii-140038/2-5-d-10081.html`, 200, « index, follow ».
- Titre servi : « Pièces RENAULT MASTER II 2.5 D pas cher ». Il ne dit pas la puissance.
- H1 servi : « RENAULT MASTER II 2.5 D 80 ch de 1998 à 2001 ».
- Carrosserie servie : « Camionnette ».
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
| 15710 | 1.9 dTI | diesel | 80 ch, 59 kW | 2000, fin non indiquée |
| **10081** | 2.5 D | diesel | 80 ch, 59 kW | 1998-2001 |
| 16492 | 1.9 dCi | diesel | 82 ch, 60 kW | 2001, fin non indiquée |
| 77280 | 2.8 dTi L1H1 4x4 | diesel | 86 ch, 63 kW | 2002-2004 |
| 15604 | 2.2 dCi | diesel | 90 ch, 66 kW | 2000, fin non indiquée |
| 17999 | 2.5 dCi (Phase 1) | diesel | 99 ch, 73 kW | 2003, fin non indiquée |
| 23076 | 2.5 dCi (Phase 2) | diesel | 101 ch, 74 kW | 2006-2010 |
| 10082 | 2.8 dTi | diesel | 114 ch, 84 kW | 1998-2001 |
| 77281 | 2.8 dTi MB L2H2 4x4 | diesel | 114 ch, 84 kW | 2002-2004 |
| 16489 | 2.5 dCi (Phase 1) | diesel | 115 ch, 84 kW | 2001, fin non indiquée |
| 77278 | 2.5 dCi 4x4 | diesel | 115 ch, 85 kW | 2006-2013 |
| 77279 | 2.5 dCi CC MB L1H1-2 L2H1-2 L3H2 | diesel | 115 ch, 85 kW | 2004-2012 |
| 23077 | 2.5 dCi (Phase 2) | diesel | 120 ch, 88 kW | 2006, fin non indiquée |
| 18000 | 3.0 dCi | diesel | 136 ch, 100 kW | 2003-2006 |
| 23078 | 2.5 dCi | diesel | 146 ch, 107 kW | 2006, fin non indiquée |

L'API générale des motorisations renvoie les mêmes 15.

Codes moteur du catalogue pour le type 10081 : S8U 770 et S8U 772. Ils ne sont pas affichés sur la page
servie.

## Noms voisins

Matière pour la [R7](../../../r7-constructeurs/renault/00-existant.md), relevée seulement. Rien n'en est dit sur la page R8.

- Master II (140038, à partir de 1998) et « Master II Platforme-Châssis » (140189, à partir de 2010) sont deux modèles du catalogue.
- Master I n'est pas dans la liste des modèles Renault du catalogue. Un propriétaire de Master I ne trouve donc pas sa voiture : matière pour la R7.

## Recherche et preuves déjà disponibles

- Contrat du rôle : `packages/seo-role-contracts/src/contracts/r8.ts`. Il n'autorise pas le balisage
  FAQ.
- Fiche WIKI : aucune pour ce modèle au commit `ce56687`.
- Aucune notice en ligne pour cette génération sur le site de Renault, qui commence au Master 3 phase 1. Rien n'en est repris : ce n'est pas la bonne génération.

## Reprise

Prêt : texte court proposé pour la 2.5 D (10081). Manque : source constructeur pour cette génération, avis du
06 et du 11, accord sur le titre et la description, textes des 14 autres motorisations.
