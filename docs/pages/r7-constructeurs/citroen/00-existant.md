# Existant — R7 Citroën (marque 46)

Ouvert le 2026-12-24. Règles : [index des pages](../../README.md). Ce fichier dit où est chaque
pièce ; il ne la recopie pas.

## Page servie

Lue en PROD le 2026-12-24 à 01:02 UTC : `/constructeurs/citroen-46.html`, 200, « index, follow ».

- Titre : « Pièce CITROËN pas cher pour tous les modèles de véhicule ».
- Description : « Trouvez sur Automecanik tous les modèles du constructeur CITROËN : C1, C2,
  BERLINGO, NEMO et profitez des prix pas cher sur toutes les pièces de rechange. »
- H1 : « Catalogue pièces auto CITROËN ».
- Blocs, dans l'ordre : pièces populaires, véhicules recherchés, familles de pièces, texte court,
  accès rapide, motorisation, entretien, cinq questions, autres constructeurs, à propos.
- Le texte servi donne déjà les bons champs de la carte grise (P.1 et P.2) et aucun kilométrage.
- Ce n'est pas encore la maquette ([10-maquettes.md](10-maquettes.md)).
- Une seconde page Citroën est servie : `/blog-pieces-auto/auto/citroen`, 200, « index, follow »,
  canonique vers elle-même, même description, H1 « Modèles du constructeur CITROËN ». Sort de cette
  page : décision de Marwane, non prise.

## À corriger sur la page servie

| Constat | Correction proposée |
|---|---|
| Quatre questions sur cinq portent sur le groupe, l'histoire, les énergies ou le siège de Citroën | questions utiles pour trouver une pièce |
| « Certaines pièces mécaniques sont partagées entre ces marques », sans source | [04-contenu.md](04-contenu.md), question sur les pièces Peugeot |
| Aucune aide pour distinguer les générations de C3, de C4 et de Berlingo | [04-contenu.md](04-contenu.md), « Les noms à ne pas confondre » |

## Noms voisins du catalogue

Lus dans l'API publique du site le 2026-12-24. À confirmer chez le constructeur (décision 159).

- C3 : C3 I (46020, à partir de 2002), C3 II (46021, 2009), C3 III (46099, 2016), C3 IV (45170 et 45172).
  À part : C3 Pluriel (46023), C3 Picasso (46022), C3 Aircross (46098, 45456).
- C4 : C4 I (46030, 2004-2014), C4 II (46031, à partir de 2009), C4 III (46113, 2020). À part : C4 Coupé
  (46027), C4 Picasso (46032, 46033), C4 Grand Picasso (46028, 46029), C4 Cactus (46094), C4 Aircross
  (46026), C4 SpaceTourer (46101), C4 X (43684).
- Berlingo : Berlingo I (46006, 1996-2011), Berlingo II (46007, à partir de 2008), Berlingo III (46096 et
  46109, 2018).
- Xsara : Xsara (46083, 1997-2005), Xsara Break (46084), Xsara Coupé (46085), Xsara Picasso (46086,
  1999-2012).

Données à vérifier par le 10, sans correction ici :

- Neuf entrées pour le Berlingo, dont plusieurs pour une même génération ; même chose pour la C3 III, la
  C3 IV et la C4 III.
- Une C3 IV (45172) commence en 2021 au catalogue ; la première notice Citroën de ce modèle date de mars
  2023.
- La C3 I n'a pas de fin de production au catalogue ; ses notices Citroën s'arrêtent en juin 2010.

## Recherche et preuves déjà disponibles

- Contrat du rôle : `packages/seo-role-contracts/src/contracts/r7.ts`.
- Fiche WIKI constructeur : aucune. Un ancien export `exports/rag/constructeurs/citroen.md` existe et une
  proposition `proposals/citroen-c3.md`, non validée, vient du RAG : ni l'un ni l'autre ne sert de source.
- Notices Citroën : publiques, par modèle et par date de première circulation. Lues pour ce dossier,
  absentes de RAW.
- Dossier véhicule : [Saxo](../../r8-vehicules/citroen/saxo/00-existant.md).

## Reprise

Prêt : texte proposé. Manque : avis du 06 et du 11, photos des modèles, sources archivées dans RAW. Le
code de la page est dans la PR #2449.
