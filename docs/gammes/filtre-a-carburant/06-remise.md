# Remise — filtre-a-carburant (pg_id 9)

Mise à jour du 2026-12-23. Rien n'a été modifié dans les pages.

| Destinataire | Pièce | État |
|---|---|---|
| 09 (WIKI) | PR WIKI #194, qui remplacera #158 : révision de la fiche | proposée ; relecture de sens à faire |
| 09 (RAW) | PR RAW #103 (réunit #99) : captures des sources | brouillon ; à fusionner avant d'activer les sources |
| 09 (RAW) | PR RAW #105 : captures nouvelles de #194 | brouillon ; à part de #103, non couverte par la question 105 |
| 11 | `qualification-11.md`, refaite pour #194 : 17 lignes et quatre avis | préparée, non transmise |
| 07 | affirmations servies sans preuve, ci-dessous | à corriger avec le passage à la fiche |
| Marwane | activation des sources de la fiche | à décider |

## Affirmations servies sans preuve archivée (relevé du 2026-12-22)

R1 `/pieces/filtre-a-carburant-9.html` : « Remplacement recommandé tous les 20 000 à 40 000 km sur diesel, 60 000 km sur essence » ; « les injecteurs fonctionnent à 2000 bars avec des tolérances de l'ordre du micron » ; les filtres diesel « intègrent souvent un séparateur d'eau et un réchauffeur » ; position « sous le véhicule (ancien) ou dans le compartiment moteur (récent) » ; un reste « Livraison 24-48h » dans le bloc « Trouver la bonne référence » (la formule a été corrigée ailleurs par la PR monorepo n° 2423).

R3 `/blog-pieces-auto/conseils/filtre-a-carburant` :

- intervalles qui se contredisent d'un bloc à l'autre (« tous les 30 000 km », « 20 000 à 30 000 km » et « 40 000 à 60 000 km », « 30 000 à 60 000 km », « 60 000 km ou 4 ans ») ;
- pressions (« supérieures à 2 000 bars », « entre 3 et 5 bars », « entre 3 et 6 bars »), couples (« 18-25 Nm », « 20-30 Nm », « 3-5 Nm ») et durées sans source ;
- classement de marques (« Standard : Bosch, Purflux, WIX », « Budget : Ridex, Valeo ») ;
- **bloc « Procédure de remplacement » pollué par du texte tiers collé tel quel** : titres « ## Avantages des filtres à carburant -FILTER » et « # Filtres à carburant pour automobiles – Automobile – WIX Filters », markdown brut, phrase tronquée « Test fonctionnel** - Vérifier le » ; le même texte apparaît au point 4 de « L'essentiel en 7 points » ;
- « cliquetis ou ratés moteur » et « odeur de carburant » donnés comme signes du filtre, sans source ;
- la mention « Sources : Équipe technique AutoMecanik » sous chaque bloc, et « Source vérifiée » sous le bloc pollué ;
- titres au pluriel fautif (« Quand changer les filtre à carburant », « Comment choisir vos filtre à carburant »).

Les chiffres et les classements de marques ci-dessus ne sont pas repris dans la fiche. Depuis ce relevé, la mention « Équipe technique
AutoMecanik » a disparu en DEV (#2443) ; elle reste en PROD le 2026-12-23.
