# Qualification demandée au département 11 — filtre à air (pg_id 8)

Préparée le 2026-12-22 sur une version antérieure de la fiche, réécrite depuis : certains passages
ne correspondent plus à son texte. À refaire sur la PR WIKI #192 avant transmission.

Statut : **préparé, non transmis**. Proposition : `proposals/filtre-a-air.md`, PR WIKI n° 156 (brouillon). Sources : `02-sources.json`.

## 1. Sécurité retenue sur deux constructeurs

| Fait | Sources | Passages |
|---|---|---|
| Ne pas rouler sans filtre à air | S8 notice Nissan X-Trail 2024 ; S10 notice Kia Sorento 2022 | Nissan : ne jamais rouler lorsque le filtre à air a été retiré du véhicule. Kia : « Ne pas conduire sans filtre à air. Cela pourrait entraîner une usure excessive du moteur. » |

À qualifier : les deux notices ne donnent pas le même motif (retour de flamme et brûlures pour Nissan, usure du moteur pour Kia). La fiche garde chaque motif attribué à sa notice.

## 2. Précautions et consignes à une seule source (dans le texte, attribuées, « à confirmer »)

| Id | Ancre du texte | Source |
|---|---|---|
| `filtre-air-nettoyage-filtron` | Nettoyer le filtre mécaniquement, par exemple à l'air comprimé, n'améliore pas sa capacité de filtration : il la diminue | S5 |
| `filtre-air-nettoyage-nissan-xtrail` | l'élément de type papier sec peut être nettoyé et réutilisé, et le filtre se remplace selon le programme d'entretien | S8 |
| `filtre-air-nettoyage-nissan-qashqai` | si la cartouche est sale, la secouer pour en retirer la poussière | S9 |
| `filtre-air-precaution-contact-clio5` | avant toute intervention dans le compartiment moteur, couper impérativement le contact | S7 |
| `filtre-air-precaution-motoventilateur-clio5` | le motoventilateur peut se mettre en route à tout instant | S7 |
| `filtre-air-precaution-sans-filtre-xtrail` | ne jamais rouler lorsque le filtre à air a été retiré du véhicule | S8 |
| `filtre-air-precaution-carburant-papillon-xtrail` | ne jamais verser de carburant sur le corps de papillon et ne pas essayer de démarrer le moteur lorsque le filtre à air est déposé | S8 |
| `filtre-air-nettoyage-kia` | La version française de la notice écrit « Il ne faut pas le nettoyer », puis « Nettoyer le filtre à l'air comprimé » | S10 |
| `filtre-air-precaution-poussiere-admission-kia` | veiller à ce qu'aucune poussière ou impureté ne pénètre dans l'admission d'air | S10 |
| `filtre-air-precaution-piece-origine-kia` | selon la notice, une pièce non d'origine peut endommager le capteur de débit d'air | S10 |

## 3. Désaccord entre sources : nettoyer ou remplacer

- S5 Filtron : le nettoyage, par exemple à l'air comprimé, diminue la capacité de filtration et endommage le média.
- S8 Nissan X-Trail 2024 : l'élément en papier sec peut être nettoyé et réutilisé.
- S9 Nissan Qashqai e-POWER 2024 : secouer la cartouche, puis la nettoyer ou la remplacer selon le programme d'entretien.
- S6 Renault Master 3 : une cartouche encrassée se remplace.
- S10 Kia Sorento 2022 : « Il ne faut pas le nettoyer », puis « Nettoyer le filtre à l'air comprimé » (deux phrases contraires dans la même page).

La fiche ne tranche pas et renvoie à la notice du véhicule. `no_disputed_claims` reste `true` par contrainte du schéma (un export ouvert l'impose, et `exportable` doit rester celui de la fiche promue). Décision attendue du 11 ou de l'owner (P54 c, cas « désaccord »).

## 4. Autres affirmations à un seul éditeur (non chiffrées, attribuées)

| Id | Ancre du texte | Source |
|---|---|---|
| `filtre-air-cartouche-papier-wikipedia` | Les filtres à air peuvent être en papier filtrant mis en forme de cartouches | S12 |
| `filtre-air-signes-delphi-seul` | un voyant moteur allumé, des ratés du moteur, des bruits inhabituels du moteur et une fumée noire excessive à l'échappement | S1 |
| `filtre-air-qualite-debitmetre` | un filtre de mauvaise qualité peut laisser passer des impuretés jusqu'au débitmètre | S1 |
| `filtre-air-filtres-huiles` | Delphi conseille d'éviter les filtres à air de rechange dits « haute performance » recouverts d'une couche d'huile | S1 |
| `filtre-air-argument-mann` | une grande capacité de rétention de la poussière, une très faible résistance au passage de l'air | S11 |
| `filtre-air-media-multicouche` | c'est le média filtrant, à structure multicouche, qui assure la filtration, et un nettoyage l'endommage | S5 |

## 5. Valeurs chiffrées

Aucune valeur chiffrée dans la fiche. Les valeurs écartées (fiche promue et pages servies) sont listées dans `03-affirmations.md`. Les nombres présents dans le texte sont des années-modèles de notices (2022, 2024).

## 6. Identité

La fiche promue porte `pg_id: 510` ; la révision écrit `pg_id: 8`, celui de la page servie `/pieces/filtre-a-air-8.html`. Renvoi owner (P54 c, « changement d'identité »).
