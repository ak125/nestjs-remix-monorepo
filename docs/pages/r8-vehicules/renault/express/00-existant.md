# Existant — R8 Renault Express (modèle 140014)

Ouvert le 2026-12-23. Un dossier par modèle, une partie par motorisation. Règles :
[index des pages](../../../README.md).

## Pages servies

Lues en PROD le 2026-12-23 entre 23:30 et 23:40 UTC.

- Page modèle : `/constructeurs/renault-140/express-140014.html` répond 410, « noindex ».
- `/blog-pieces-auto/auto/renault/express` est servie, 200, « index, follow », avec deux H1 et 14
  motorisations. Sort de cette page : décision de Marwane, non prise.
- Les 14 pages de motorisation répondent 200. Une est « noindex, nofollow » : 1.6 (77220).
- Page rédigée ici : `/constructeurs/renault-140/express-140014/1-6-d-2113.html`, 200, « index, follow ».
- Titre servi : « Pièces RENAULT EXPRESS 1.6 D pas cher ». Il ne dit pas la puissance. Le H1 porte le code « (F40-G40) », absent du titre.
- H1 servi : « RENAULT EXPRESS (F40-G40) 1.6 D 55 ch de 1986 à 1998 ».
- Carrosserie servie : « Camionnette/Monospace ».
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
| 3771 | 1.9 D | diesel | 54 ch, 40 kW | 1994-1998 |
| **2113** | 1.6 D | diesel | 55 ch, 40 kW | 1986-1998 |
| 2114 | 1.9 D | diesel | 64 ch, 47 kW | 1991-1998 |
| 10693 | 1.0 | essence | 37 ch, 27 kW | 1986-1992 |
| 2111 | 1.1 | essence | 45 ch, 33 kW | 1985-1995 |
| 23507 | 1.2 (Phase 2) | essence | 54 ch, 40 kW | 1991-1993 |
| 2115 | 1.2 (Phase 1) | essence | 55 ch, 40 kW | 1991-1998 |
| 7845 | 1.4 (Phase 1) | essence | 58 ch, 43 kW | 1985-1991 |
| 23508 | 1.4 (Phase 2) | essence | 58 ch, 43 kW | 1991-1997 |
| 2116 | 1.4 CAT | essence | 58 ch, 43 kW | 1988-1998 |
| 20121 | 1.4 RN | essence | 60 ch, 44 kW | 1991-1993 |
| 2117 | 1.4 | essence | 75 ch, 55 kW | 1991-1998 |
| 27628 | 1.4 | essence | 80 ch, 59 kW | 1995-1997 |
| 77220 | 1.6 | essence | 94 ch, 69 kW | 1996-2001 |

L'API générale des motorisations n'en renvoie qu'une, la 77220. La 2113 y manque, alors que sa page est servie et indexable. La page du blog affiche les 14.

Codes moteur du catalogue pour le type 2113 : F8M 720, F8M 730, F8M 736 et F8M 760. Ils ne sont pas affichés sur la page
servie.

## Noms voisins

Matière pour la [R7](../../../r7-constructeurs/renault/00-existant.md), relevée seulement. Rien n'en est dit sur la page R8.

- Le catalogue porte trois modèles « Express » : 140014 (1985-2001), 140177 (à partir de 2021) et 42367 (à partir de 2021). Les deux premiers ont le même alias d'adresse, « express ».
- Kangoo I Express (140022) est encore un autre modèle ([dossier Kangoo I](../kangoo-i/00-existant.md)).

## Recherche et preuves déjà disponibles

- Contrat du rôle : `packages/seo-role-contracts/src/contracts/r8.ts`. Il n'autorise pas le balisage
  FAQ.
- Fiche WIKI : aucune pour ce modèle au commit `ce56687`.
- Aucune notice en ligne pour cette génération sur le site de Renault. L'Express proposé y est le modèle récent, à partir de juillet 2020. Rien n'en est repris : ce n'est pas la même voiture.

## Reprise

Prêt : texte court proposé pour la 1.6 D (2113). Manque : source constructeur pour cette génération, avis du
06 et du 11, accord sur le titre et la description, textes des 13 autres motorisations.
