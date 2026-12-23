# Qualification demandée au département 11 — filtre à carburant (pg_id 9)

**Ne pas transmettre.** L'avis demandé ici, préparé le 2026-12-22, porte sur une ancienne version de la fiche
(PR WIKI #158 à `e41d130`). La fiche est en cours de réécriture : l'avis attend la nouvelle PR, sur laquelle
cette liste sera refaite.

Statut : **préparé, non transmis**. Proposition : `proposals/filtre-a-carburant.md`, PR WIKI n° 158 (brouillon, commit `e41d130`). Sources : `02-sources.json`.

## 1. Sécurité retenue sur deux éditeurs

| Fait | Sources | Passages |
|---|---|---|
| Risque de déversement ou de projection de carburant pendant l'intervention | S2 Delphi (tutoriel) ; S10 notice Renault Kangoo 2 phase 2 | Delphi : l'opération peut être très salissante, avec un risque de déversement de carburant. Renault : protéger les organes périphériques contre les projections de carburant. |
| L'intervention est renvoyée à un professionnel | S2 Delphi ; S8 et S9 notice Kia Ceed 2021 ; S10 notice Renault Kangoo 2 phase 2 | Delphi : mieux vaut laisser la tâche aux professionnels. Kia : atelier professionnel pour la vidange de l'eau et pour la cartouche. Renault : modification du circuit d'alimentation réservée au personnel qualifié du réseau. |
| Présence d'eau signalée dans le filtre d'un diesel : s'adresser à un atelier ou au réseau | S8 notice Kia Ceed 2021 ; S11 notice Renault Kangoo | Kia : conduire la voiture dans un atelier professionnel pour faire vidanger l'eau et vérifier le système. Renault : contacter un représentant de la marque dès que possible. |

À qualifier : chaque notice ne vaut que pour son véhicule ; la fiche garde chaque consigne attribuée à sa notice.

## 2. Précautions et consignes à une seule source (dans le texte, attribuées, « à confirmer »)

| Id | Ancre du texte | Source |
|---|---|---|
| `filtre-carburant-odeur-carburant-conduite-renault` | La notice du Renault Kangoo 2 phase 2 donne la conduite à tenir devant une odeur persistante | S10 |
| `filtre-carburant-eau-non-vidangee-degats` | si l'eau accumulée dans le filtre à carburant n'est pas vidangée, elle peut causer des dégâts à des organes importants | S8 |
| `filtre-carburant-securite-lunettes-gants` | lunettes de protection et gants obligatoires | S12 |
| `filtre-carburant-securite-pression-residuelle` | éliminer la pression résiduelle, souvent présente dans le système | S12 |
| `filtre-carburant-securite-projections-carburant` | protéger les organes périphériques (alternateur, démarreur, supports du moteur, etc.) contre les projections de carburant | S10 |
| `filtre-carburant-securite-moteur-chaud-ventilateur` | le motoventilateur peut se mettre en route à tout instant | S10 |
| `filtre-carburant-securite-aucune-modification-circuit` | aucune modification n'est permise sur un élément du circuit d'alimentation en carburant | S10 |
| `filtre-carburant-securite-odeur-persistante` | arrêter le véhicule dès que les conditions de circulation le permettent et couper le contact | S10 |
| `filtre-carburant-securite-essence-dans-gazole` | ne pas mélanger d'essence au gazole, même en petite quantité | S10 |
| `filtre-carburant-securite-eau-reservoir` | veiller à ce qu'aucune eau n'entre accidentellement dans le réservoir pendant le remplissage | S10 |
| `filtre-carburant-securite-additif-approuve` | n'utiliser qu'un produit approuvé par les services techniques de la marque | S10 |
| `filtre-carburant-pratique-pinces-conduite` | poser des pinces avant de débrancher la conduite | S12 |
| `filtre-carburant-pratique-bouchons-conduites` | ne retirer les bouchons de transport du filtre neuf qu'au moment de le raccorder | S12 |
| `filtre-carburant-pratique-vidanger-boitier` | vidanger le carburant du boîtier | S12 |
| `filtre-carburant-pratique-joints-neufs` | toujours monter des joints neufs, enduits de carburant propre avant le montage | S12 |
| `filtre-carburant-pratique-joints-non-vrilles` | ne pas vriller les joints en caoutchouc et vérifier leur position | S12 |
| `filtre-carburant-pratique-conduites-non-pliees` | ne pas vriller ni plier les conduites de carburant au montage | S12 |
| `filtre-carburant-pratique-purge-demarreur` | ne pas insister au démarreur jusqu'à ce que le moteur démarre | S12 |
| `filtre-carburant-pratique-essai-etancheite` | finir par un essai de fonctionnement et d'étanchéité | S12 |
| `filtre-carburant-pratique-carburant-usage` | éliminer le carburant usagé dans le respect de l'environnement | S12 |
| `filtre-carburant-reamorcage-panne-seche` | le circuit doit être réamorcé avant de redémarrer le moteur | S10 |
| `filtre-carburant-reamorcage-poire` | actionner la poire jusqu'à ce qu'elle durcisse et que le carburant circule dans les tuyaux | S10 |
| `filtre-carburant-reamorcage-sans-poire` | mettre le contact et attendre quelques minutes avant de démarrer, pour que le circuit s'amorce | S10 |
| `filtre-carburant-faq-temoin-eau-kia` | l'eau non vidangée peut causer des dégâts au circuit d'alimentation | S8 |
| `filtre-carburant-faq-panne-seche-renault` | La notice du Renault Kangoo 2 phase 2 décrit deux cas, avec ou sans poire d'amorçage manuelle | S10 |
| `filtre-carburant-faq-purge-demarreur-mahle` | il ne faut pas insister au démarreur | S12 |

## 3. Divergence entre sources : l'eau du filtre d'un diesel

- S8 notice Kia Ceed 2021 : témoin allumé, conduire la voiture dans un atelier professionnel pour faire vidanger l'eau.
- S11 notice Renault Kangoo : message de présence d'eau dans le filtre à gazole, contacter un représentant de la marque dès que possible.
- S3 Filtron : vider le décanteur avant l'hiver, à la main si le véhicule n'a pas de capteur, et remplacer le filtre avant chaque début d'hiver.

Ancres concernées :

| Id | Ancre du texte | Source |
|---|---|---|
| `filtre-carburant-hiver-remplacer-vider-decanteur` | Filtron conseille de remplacer le filtre à carburant avant chaque début d'hiver | S3 |
| `filtre-carburant-eau-vidange-manuelle-filtron` | Vider le décanteur avant l'hiver, à la main si le véhicule n'a pas de capteur | S3 |
| `filtre-carburant-faq-hiver-filtron` | ce fabricant conseille de vider le décanteur et de remplacer le filtre avant l'hiver | S3 |

Les consignes ne s'excluent pas (les notices visent leur véhicule et un témoin allumé, Filtron un entretien préventif), mais elles ne disent pas la même chose sur qui fait la vidange. La fiche présente chaque consigne par source et ne tranche pas. `no_disputed_claims` reste `true` par contrainte du schéma (un export ouvert l'impose, et `exportable` doit rester celui de la fiche promue). Le contrôle P54 (c) n'a pas levé le cas « désaccord » à l'essai à blanc ; la session le signale quand même au 11 et à l'owner.

Autre nuance à qualifier : MAHLE conseille de pré-remplir de carburant propre un filtre vissé ; Delphi écrit qu'il y a des cas où pré-remplir le filtre neuf et des cas où ne pas le faire. Présenté par source.

## 4. Autres affirmations à un seul éditeur (non chiffrées, attribuées)

| Id | Ancre du texte | Source |
|---|---|---|
| `filtre-carburant-separation-eau-systemes-recents` | les systèmes d'injection récents exigent une séparation efficace de l'eau contenue dans le gazole | S4 |
| `filtre-carburant-tenue-hautes-pressions-hella` | ses filtres récents sont conçus pour supporter les hautes pressions des systèmes d'injection actuels | S6 |
| `filtre-carburant-colmatage-mecanisme-common-rail` | le débit de carburant est étranglé dès que la demande est importante | S1 |
| `filtre-carburant-eau-condensation-reservoir` | cette eau vient de la condensation de la vapeur d'eau dans l'air d'un réservoir non rempli | S3 |
| `filtre-carburant-froid-gel-paraffine` | l'eau restée dans le décanteur peut geler et endommager le filtre | S3 |
| `filtre-carburant-biocomposants-materiaux` | agit de façon beaucoup plus agressive sur certains matériaux et peut réagir avec eux | S5 |
| `filtre-carburant-signes-mann-seul` | Une consommation de carburant nettement en hausse et un témoin d'alerte allumé | S7 |
| `filtre-carburant-signes-delphi-seul` | des défauts au niveau de la régulation ou du capteur de pression, avec leurs codes défaut | S1 |
| `filtre-carburant-controle-atelier-delphi` | mesurer la dépression ou la pression entre le filtre et la pompe haute pression avec un manomètre | S1 |
| `filtre-carburant-choix-comparer-ancien-neuf` | deux filtres semblables à l'extérieur peuvent différer à l'intérieur | S12 |
| `filtre-carburant-choix-biocomposants` | les matériaux du filtre en contact avec le carburant doivent y résister | S5 |
| `filtre-carburant-remplacement-soulage-pompe` | un remplacement fait à temps soulage aussi la pompe à carburant | S6 |
| `filtre-carburant-qualite-haute-mann` | MANN-FILTER juge indispensable un filtre de haute qualité, pour que saletés et eau ne circulent pas avec le carburant | S7 |
| `filtre-carburant-qualite-biocomposants-filtron` | des matériaux résistants aux carburants contenant des biocomposants | S5 |
| `filtre-carburant-qualite-hautes-pressions-hella` | la tenue aux hautes pressions des systèmes d'injection actuels | S6 |

Parmi elles, des signes de diagnostic portés par un seul éditeur : hausse de consommation et témoin d'alerte (MANN-FILTER seul), défauts de régulation ou de capteur de pression avec codes défaut et contrôle au manomètre (Delphi seul). `diagnostic_relations[]` reste à `diagnostic_safe: false`, `reviewed: false`.

## 5. Valeurs chiffrées

Aucune valeur chiffrée dans la fiche : ni intervalle, ni pression, ni couple, ni durée, ni prix. Les valeurs écartées (fiche promue, captures, pages servies) sont listées dans `03-affirmations.md`. Les nombres présents dans le texte sont des années-modèles et des numéros de phase de notices (Kia Ceed 2021, Renault Kangoo 2 phase 2) et des dates ; le contrôle P54 lit « 2021 l » comme un chiffre (« La notice de la Kia Ceed 2021 l'écrit ainsi »).

## 6. Identité

La fiche promue n'a pas de bloc `entity_data`. La révision déclare `pg_id: 9` (page servie `/pieces/filtre-a-carburant-9.html`) et `family: filtration`. Renvoi owner (P54 c, « changement d'identité »).
