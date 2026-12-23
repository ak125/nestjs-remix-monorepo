# Existant — R8 Peugeot 206 (modèle 128014)

Ouvert le 2026-12-23. Un dossier par modèle, une partie par motorisation. Règles :
[index des pages](../../../README.md).

## Pages servies

Lues en PROD le 2026-12-23 entre 22:57 et 23:03 UTC.

- Page modèle : `/constructeurs/peugeot-128/206-128014.html` répond 410, « noindex ».
- `/blog-pieces-auto/auto/peugeot/206` est servie, 200, « index, follow », canonique vers elle-même,
  deux H1 (« Choisissez votre PEUGEOT 206+ (2L_, 2M_) » et « PEUGEOT 206+ (2L_, 2M_) »). Elle ne
  présente pas la 206 : elle annonce 2009-2013 et « 0 motorisation disponible ». Voir « Seconde 206 »
  ci-dessous. Sort de ces pages : décision de Marwane, non prise.
- Les 15 pages de motorisation répondent 200. 14 sont « index, follow » ; la 1.6 8V (76363) est
  « noindex, nofollow ».
- Page rédigée ici : `/constructeurs/peugeot-128/206-128014/1-1-i-9465.html`, 200, « index, follow ».
- Titre servi : « Pièces PEUGEOT 206 1.1 i pas cher ». Il ne dit pas la puissance.
- H1 servi : « PEUGEOT 206 1.1 60 ch de 1998 à 2007 ». Le titre dit « 1.1 i », le H1 « 1.1 ».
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
| 16270 | 1.4 HDI Eco | diesel | 68 ch, 50 kW | 2001-2009 |
| 30091 | 1.4 HDI | diesel | 69 ch, 51 kW | 2002-2007 |
| 9468 | 1.9 D | diesel | 69 ch, 51 kW | 1998-2001 |
| 14160 | 2.0 HDI | diesel | 90 ch, 66 kW | 1999-2009 |
| 18106 | 1.6 HDI | diesel | 109 ch, 80 kW | 2004-2007 |
| 21501 | 1.1 | essence | 54 ch, 40 kW | 1998-2000 |
| **9465** | 1.1 | essence | 60 ch, 44 kW | 1998-2007 |
| 9466 | 1.4 | essence | 75 ch, 55 kW | 1998-2012 |
| 17834 | 1.4 16V | essence | 88 ch, 65 kW | 2003-2008 |
| 9467 | 1.6 | essence | 89 ch, 65 kW | 1998-2000 |
| 76363 | 1.6 8V | essence | 90 ch, 66 kW | 1999-2003 |
| 24944 | 1.6 16V Quicksilver | essence | 107 ch, 79 kW | 2001-2009 |
| 15705 | 1.6 16V | essence | 109 ch, 80 kW | 2000-2009 |
| 12102 | 2.0 S16 | essence | 135 ch, 99 kW | 1999-2000 |
| 17295 | 2.0 RC | essence | 177 ch, 130 kW | 2003-2007 |

La 206 SW, la 206 CC, la 206 Berline et la 206+ sont d'autres modèles du catalogue
([liste](../../../r7-constructeurs/peugeot/00-existant.md)).

Pour la 1.1 i (9465), la notice Peugeot d'octobre 2006 à juin 2007 donne, pour le moteur 1,1 litre :
1 124 cm³, 44,1 kW, essence sans plomb, boîte manuelle à 5 rapports, types commençant par 2AHFX ou
2CHFX. Les références d'identification servies commencent par les mêmes lettres. Une partie d'entre
elles (2AHFZ, 2CHFZ) n'est pas dans cette notice : à confirmer.

## Seconde 206 (identifiant 128017)

Relevé seulement. Ce sujet relève du chantier Massdoc V5.

- Le catalogue la nomme « 206+ », 3/5 portes, 2009-2013. Son alias d'adresse est « 206 », le même que
  celui du modèle 128014.
- Quatre motorisations : 1.4 HDi Eco 68 ch (33839), 1.1 60 ch (33837), 1.4 i 73 ch (9285) et 1.4
  75 ch (33838).
- Servi : page modèle `/constructeurs/peugeot-128/206-128017.html`, 410 ; les quatre pages de
  motorisation, 200, avec « 206+ » dans le titre et le H1. Trois sont « index, follow », la 9285 est
  « noindex, nofollow ».
- L'adresse du blog « 206 » n'affiche ni 128014 ni 128017 : l'API y répond par un troisième
  identifiant, 8784, « 206+ (2L_, 2M_) », sans motorisation. Il est absent de la liste des modèles de
  la marque.

## Recherche et preuves déjà disponibles

- Contrat du rôle : `packages/seo-role-contracts/src/contracts/r8.ts`. Il n'autorise pas le balisage
  FAQ. Termes écartés : `backend/src/config/r8-keyword-plan.constants.ts`.
- Fiche WIKI : `proposals/peugeot-206.md`, commit `e512d57`, statut « proposed ». Son corps vient de
  l'ancien RAG et n'est pas validé : ne rien en reprendre sans source.
- Notices Peugeot : lues, absentes de RAW ([04-contenu.md](04-contenu.md), sources).

## Reprise

Prêt : texte proposé pour la 1.1 i. Manque : sources archivées, avis du 06 et du 11, accord sur le
titre et la description, textes des 14 autres motorisations.
