# Existant — R8 Peugeot Partner I (modèle 128093)

Ouvert le 2026-12-23. Un dossier par modèle, une partie par motorisation. Règles :
[index des pages](../../../README.md).

## Pages servies

Lues en PROD le 2026-12-23 entre 23:30 et 23:40 UTC.

- Page modèle : `/constructeurs/peugeot-128/partner-i-128093.html` répond 410, « noindex ».
- `/blog-pieces-auto/auto/peugeot/partner-i` est servie, 200, « index, follow », avec deux H1 et 15
  motorisations. Sort de cette page : décision de Marwane, non prise.
- Les 15 pages de motorisation répondent 200. 2 sont « noindex, nofollow » : 1.6 HDI 8V (76559), 1.6 (76558).
- Page rédigée ici : `/constructeurs/peugeot-128/partner-i-128093/1-9-d-7979.html`, 200, « index, follow ».
- Titre servi : « Pièces PEUGEOT PARTNER I 1.9 D en promotion ». Il ne dit pas la puissance. Le titre servi ne dit ni la phase ni la puissance.
- H1 servi : « PEUGEOT PARTNER I 1.9 D (Phase 1) 69 ch de 1996 à 2002 ».
- Carrosserie servie : « Camionnette/Monospace ».
- Texte : aucune question-réponse. Deux conseils parlent d'un choix entre deux motorisations
  (« Puissance proche ≠ moteur identique », « En cas de doute entre deux motorisations »), ce que la
  règle ci-dessous écarte.

## Règle de contenu

Décision de Marwane du 21 déc. 2026 (rectificatif DS-21) : une page R8 correspond à une seule
motorisation, déjà choisie. Aucune comparaison de motorisations dans le texte, les questions, les
conseils ou les balises. Le choix entre versions se traite en [R7](../../../r7-constructeurs/peugeot/04-contenu.md).

## Motorisations affichées par le catalogue

Lues dans l'API publique du site, celle de la page du blog, le 2026-12-23. À confirmer chez le
constructeur avant tout usage comme fait technique (décision 159). Les corrections de données ne se
font pas ici.

| Type | Moteur | Carburant | Puissance | Période |
|---|---|---|---|---|
| 7978 | 1.8 D | diesel | 58 ch, 43 kW | 1996-2002 |
| **7979** | 1.9 D (Phase 1) | diesel | 69 ch, 51 kW | 1996-2002 |
| 18835 | 1.9 D (Phase 2) | diesel | 69 ch, 51 kW | 1996-2015 |
| 18497 | 1.9 D 4x4 | diesel | 69 ch, 51 kW | 2004-2011 |
| 19523 | 1.6 HDI 16V | diesel | 75 ch, 55 kW | 2005-2008 |
| 76559 | 1.6 HDI 8V | diesel | 75 ch, 55 kW | 2005-2008 |
| 19524 | 1.6 HDI | diesel | 90 ch, 66 kW | 2005-2015 |
| 16269 | 2.0 HDI | diesel | 90 ch, 66 kW | 2000-2008 |
| 18498 | 2.0 HDI 4x4 | diesel | 90 ch, 66 kW | 2004-2005 |
| 7976 | 1.1 | essence | 60 ch, 44 kW | 1996-2005 |
| 27170 | 1.4 (Phase 2) | essence | 73 ch, 54 kW | 2002-2006 |
| 7977 | 1.4 (Phase 1) | essence | 75 ch, 55 kW | 1996-2015 |
| 27171 | 1.8 | essence | 90 ch, 66 kW | 1997-2000 |
| 25064 | 1.6 16V | essence | 109 ch, 80 kW | 2000-2002 |
| 76558 | 1.6 | essence | 114 ch, 84 kW | 2019, fin non indiquée |

L'API générale des motorisations renvoie les mêmes 15.

Codes moteur du catalogue pour le type 7979 : XUD9A (DJY). Ils ne sont pas affichés sur la page
servie.

## Noms voisins

Matière pour la [R7](../../../r7-constructeurs/peugeot/00-existant.md), relevée seulement. Rien n'en est dit sur la page R8.

- Partner I (128093, « Fourgon », à partir de 1996) et Partner I Combispace (128094, « Monospace Break », 1996-2015) sont deux modèles du catalogue.
- Peugeot publie aussi deux notices séparées pour 2001-2002 ; l'une d'elles nomme le Combispace dans son tableau de caractéristiques.

## Recherche et preuves déjà disponibles

- Contrat du rôle : `packages/seo-role-contracts/src/contracts/r8.ts`. Il n'autorise pas le balisage
  FAQ.
- Fiche WIKI : aucune pour ce modèle au commit `ce56687`.
- Peugeot publie une notice du Partner éditée pour juin 2001 à octobre 2002. Elle couvre la fin de la période de cette version. Aucune édition plus ancienne n'est proposée sur le site. Son moteur 1.9 D porte le code DW8B, alors que notre catalogue donne XUD9A pour le type 7979 : ce qu'elle dit du moteur n'est donc pas repris.

## Reprise

Prêt : texte court proposé pour la 1.9 D (7979). Manque : notice archivée dans RAW, moteur du type 7979 à trancher, avis du
06 et du 11, accord sur le titre et la description, textes des 14 autres motorisations.
