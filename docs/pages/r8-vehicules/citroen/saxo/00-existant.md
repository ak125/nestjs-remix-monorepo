# Existant — R8 Citroën Saxo (modèle 46070)

Ouvert le 2026-12-24. Un dossier par modèle, une partie par motorisation. Règles :
[index des pages](../../../README.md).

## Pages servies

Lues en PROD le 2026-12-24 entre 01:02 et 01:10 UTC.

- Page modèle : `/constructeurs/citroen-46/saxo-46070.html` répond 410, « noindex ».
- `/blog-pieces-auto/auto/citroen/saxo` est servie, 200, « index, follow », avec deux H1 et 14 motorisations. Sort de cette page : décision de Marwane, non prise.
- Les 14 pages de motorisation répondent 200. Toutes sont « index, follow ».
- Page rédigée ici : `/constructeurs/citroen-46/saxo-46070/1-6-vts-5552.html`, 200, « index, follow ».
- Titre servi : « Pièces CITROËN SAXO 1.6 VTS à prix discount ». Il ne dit pas la puissance.
- H1 servi : « CITROËN SAXO 1.6 VTS 118 ch de 1996 à 2003 ».
- Carrosserie servie : « 3/5 portes ».
- Texte : aucune question-réponse. Deux conseils parlent d'un choix entre deux motorisations
  (« Puissance proche ≠ moteur identique », « En cas de doute entre deux motorisations »), ce que la
  règle ci-dessous écarte.

## Règle de contenu

Décision de Marwane du 21 déc. 2026 (rectificatif DS-21) : une page R8 correspond à une seule
motorisation, déjà choisie. Aucune comparaison de motorisations dans le texte, les questions, les
conseils ou les balises. Le choix entre versions se traite en [R7](../../../r7-constructeurs/citroen/04-contenu.md).

## Motorisations affichées par le catalogue

Lues dans l'API publique du site, celle de la page du blog, le 2026-12-24. À confirmer chez le
constructeur avant tout usage comme fait technique (décision 159). Les corrections de données ne se
font pas ici.

| Type | Moteur | Carburant | Puissance | Période |
|---|---|---|---|---|
| 5551 | 1.5 D | diesel | 54 ch, 40 kW | 1996-2003 |
| 5616 | 1.5 D | diesel | 57 ch, 42 kW | 1996-2001 |
| 5547 | 1.0 X | essence | 45 ch, 33 kW | 1996-1998 |
| 15101 | 1.0 X | essence | 50 ch, 37 kW | 1998-2003 |
| 5548 | 1.1 XSX | essence | 54 ch, 40 kW | 1996-2003 |
| 11172 | 1.1 XSX | essence | 60 ch, 44 kW | 1996-2003 |
| 5549 | 1.4 VTS | essence | 75 ch, 55 kW | 1996-2003 |
| 5550 | 1.6 VTL VTR | essence | 88 ch, 65 kW | 1996-2003 |
| 28184 | 1.6 | essence | 90 ch, 66 kW | 1996-2003 |
| 18496 | 1.6 VTS | essence | 98 ch, 72 kW | 2000-2003 |
| 28185 | 1.6 | essence | 101 ch, 74 kW | 2001-2004 |
| 21407 | 1.6 VTR | essence | 109 ch, 80 kW | 1996-1999 |
| **5552** | 1.6 VTS | essence | 118 ch, 87 kW | 1996-2003 |
| 28186 | 1.6 | essence | 120 ch, 88 kW | 1996-2004 |

L'API générale des motorisations n'en renvoie que 12 : 5547 et 21407 y manquent. Les deux s'arrêtent avant 2000. La page du blog les affiche toutes.

Code moteur du catalogue pour le type 5552 : NFX (TU5JP4). La page servie n'affiche pas ce code seul ; elle montre cinq « Références d'identification », dont S6NFXF. L'une d'elles, 3001293, est classée « D » dans l'API et non « F » : à vérifier par le 10.

## Noms voisins

Matière pour la [R7](../../../r7-constructeurs/citroen/00-existant.md), relevée seulement. Rien n'en est dit sur la page R8.

- Le nom « 1.6 VTS » désigne deux versions du catalogue (5552 et 18496), et « VTS » apparaît aussi sur une 1.4. Le choix se fait par la puissance, au champ P.2.
- Le catalogue n'a qu'un seul modèle Saxo.

## Recherche et preuves déjà disponibles

- Contrat du rôle : `packages/seo-role-contracts/src/contracts/r8.ts`. Il n'autorise pas le balisage
  FAQ.
- Fiche WIKI : aucune pour ce modèle au commit `ce56687`.
- Aucune notice de la Saxo sur le [site des notices de Citroën](https://service.citroen.com/ACddb/), consulté le 2026-12-24. La liste commence, pour les petites voitures, avec les C1, C2 et C3.
- Aucun dossier antérieur.

## Reprise

Prêt : texte court proposé pour la 1.6 VTS (5552). Manque : source constructeur pour ce véhicule, avis du 06 et du 11, accord sur le titre et la description, textes des 13 autres motorisations.
