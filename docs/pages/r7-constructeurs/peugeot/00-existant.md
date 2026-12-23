# Existant — R7 Peugeot (marque 128)

Ouvert le 2026-12-23. Règles : [index des pages](../../README.md). Ce fichier dit où est chaque
pièce ; il ne la recopie pas.

## Page servie

Lue en PROD le 2026-12-23 à 22:57 UTC : `/constructeurs/peugeot-128.html`, 200, « index, follow ».

- Titre : « Pièce PEUGEOT pas cher pour tous les modèles de véhicule ».
- Description : « Trouvez sur Automecanik tous les modèles du constructeur PEUGEOT : 108, 208, 308,
  BOXER et profitez des prix pas cher sur toutes les pièces de rechange. »
- H1 : « Catalogue pièces auto PEUGEOT ».
- Blocs, dans l'ordre : pièces populaires, véhicules recherchés, familles de pièces, texte court,
  accès rapide, motorisation, entretien, cinq questions, autres constructeurs, à propos.
- C'est l'ancien texte, pas la maquette ([10-maquettes.md](10-maquettes.md)).
- Une seconde page Peugeot est servie : `/blog-pieces-auto/auto/peugeot`, 200, « index, follow »,
  canonique vers elle-même, même description, H1 « Modèles du constructeur PEUGEOT ». Sort de cette
  page : décision de Marwane, non prise.

## À corriger sur la page servie

| Constat | Preuve | Correction proposée |
|---|---|---|
| Kilométrages d'entretien sans source, identiques sur la page Renault | pages servies | repères sans chiffre ; la PR #2447 (brouillon) porte la correction du texte servi |
| « cylindrée et puissance… champ D.2 » | page servie ; la directive 1999/37/CE donne P.1 et P.2, et réserve D.2 au type, à la variante et à la version | [04-contenu.md](04-contenu.md), étape 2 ; même PR |
| Quatre questions sur cinq portent sur le groupe, l'histoire, les énergies ou le siège de Peugeot | page servie | questions utiles pour trouver une pièce |
| Aucune aide pour distinguer 206, 206+, 206 SW et 206 CC, ni 207, 207 SW et 207 CC | page servie | [04-contenu.md](04-contenu.md), « Quelle 206 ou quelle 207 ? » |

## Modèles 206 et 207 du catalogue

Lus dans l'API publique du site le 2026-12-23. À confirmer chez le constructeur (décision 159).

| Modèle | Identifiant | Carrosserie des versions | Période du modèle | Motorisations |
|---|---|---|---|---|
| 206 | 128014 | 3/5 portes | 1998-2012 | 15 |
| 206+ | 128017 | 3/5 portes | 2009-2013 | 4 |
| 206 Berline | 128131 | trois volumes | depuis 2007, sans fin | 3 |
| 206 SW | 128016 | break | depuis 2002, sans fin | 8 |
| 206 CC | 128015 | décapotable | 2000-2008 | 3 |
| 207 | 128018 | 3/5 portes | 2006-2015 | 19 |
| 207 Passion | 128133 | trois volumes | 2007-2014 | 8 |
| 207 SW | 128020 | break | 2007-2013 | 12 |
| 207 CC | 128019 | décapotable | 2007-2015 | 5 |

Détail des motorisations : dossiers [206](../../r8-vehicules/peugeot/206/00-existant.md) et
[207](../../r8-vehicules/peugeot/207/00-existant.md). La 206 SW et la 206 Berline n'ont pas de fin de
production au catalogue : donnée à compléter, hors de ce dossier.

## Recherche et preuves déjà disponibles

- Contrat du rôle : `packages/seo-role-contracts/src/contracts/r7.ts`. Termes écartés :
  `backend/src/config/r7-keyword-plan.constants.ts`.
- Fiche WIKI constructeur : aucune proposition. Un ancien export `exports/rag/constructeurs/peugeot.md`
  existe ; il ne sert pas de source.
- RAW, commit `b792e22` : aucune page Peugeot captée. `peugeot.fr` est admis par la liste des sources.
- Notices Peugeot : publiques, sur le site « documents de bord » du constructeur, par modèle et par
  date de première circulation. Lues pour ce dossier, absentes de RAW.

## Reprise

Prêt : texte proposé. Manque : avis du 06 et du 11, accord sur le titre, la description et le H1,
photos des modèles, sources archivées dans RAW. Le code de la page est dans la PR #2449.
