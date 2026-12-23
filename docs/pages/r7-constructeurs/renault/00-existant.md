# Existant — R7 Renault (marque 140)

Ouvert le 2026-12-23. Règles : [index des pages](../../README.md). Ce fichier dit où est chaque
pièce ; il ne la recopie pas.

## Page servie

Lue en PROD le 2026-12-23 à 21:50 UTC : `/constructeurs/renault-140.html`, 200, « index, follow ».

- Titre : « Pièces Auto Renault | pas cher | Automecanik ».
- H1 : « Catalogue pièces auto RENAULT ».
- Blocs, dans l'ordre : pièces populaires, véhicules recherchés, texte court, accès rapide,
  motorisation, entretien, cinq questions, autres constructeurs, à propos.
- C'est l'ancien texte, pas la maquette ([10-maquettes.md](10-maquettes.md)).
- Une seconde page Renault est servie : `/blog-pieces-auto/auto/renault` (relue à 22:00 UTC), 200,
  « index, follow », canonique vers elle-même, H1 « Pièces Détachées RENAULT - Freinage,
  Distribution, Embrayage ». Sort de cette page : décision de Marwane, non prise.

## À corriger sur la page servie

| Constat | Preuve | Correction proposée |
|---|---|---|
| La description contient « Variables: pas cher » | page servie ; texte non retrouvé dans le code, origine à confirmer | [04-contenu.md](04-contenu.md), « Balises » |
| Kilométrages d'entretien sans source, identiques sur la page Peugeot | pages servies ; `backend/src/modules/admin/services/r7-brand-enricher.service.ts` | repères sans chiffre |
| « cylindrée et puissance… champ D.2 » | même fichier ; la directive 1999/37/CE donne P.1 et P.2, et réserve D.2 au type, à la variante et à la version | [04-contenu.md](04-contenu.md), étape 2 |
| Quatre questions sur cinq portent sur le groupe, l'histoire, l'offre ou le siège de Renault | page servie | questions utiles pour trouver une pièce |

## Recherche et preuves déjà disponibles

- Contrat du rôle : `packages/seo-role-contracts/src/contracts/r7.ts` (page de marque ; ni fiche
  véhicule, ni produit). Termes écartés : `backend/src/config/r7-keyword-plan.constants.ts`.
- Fiche WIKI constructeur : aucune proposition. Un ancien export
  `exports/rag/constructeurs/renault.md` existe ; il ne sert pas de source.
- RAW, commit `b792e22` : page Renault « révision » et notices en ligne Renault, captées pour les
  filtres (`sources/auto-captures/filtre-a-huile/`, `filtre-a-air/`).

## Reprise

Prêt : texte proposé ; maquette V4.2 retenue et rendu réel gardé par Marwane le 2026-12-23, avec le
titre, la description et le H1 servis ; code dans la PR #2449, brouillon. Manque : avis du 06 et du
11, blocs de contenu à écrire en base, sources archivées dans RAW.
