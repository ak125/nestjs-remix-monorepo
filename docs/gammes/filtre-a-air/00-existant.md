# Existant — filtre-a-air (pg_id 8)

Dossier permanent de la gamme (règles : `docs/gammes/README.md`), ouvert le 2026-12-23 (mandat MB) à
partir du travail du mandat KT (2026-12-22) et du mandat LZ (2026-12-23). Ce fichier dit où se trouve chaque pièce et
dans quel état ; il ne recopie ni la fiche WIKI, ni les preuves.

## 1. Identité et état en ligne

- Slug `filtre-a-air`, pg_id 8, famille Filtres.
- R1 : `/pieces/filtre-a-air-8.html`, H1 « Filtre à air — trouvez la référence compatible avec votre véhicule ».
- R3 : `/blog-pieces-auto/conseils/filtre-a-air`, H1 « Comment changer un filtre à air ».

Pages lues le 2026-12-23 à partir de 21:21:41 UTC (R1) et de 21:21:42 UTC (R3), en DEV (checkout à
`12fcac982`) et en PROD (version annoncée `0e6d0de94`) :

| Page | Code | Maquette affichée | Origine du texte | Affirmations sans preuve encore servies |
|---|---|---|---|---|
| R1 | 200 en DEV et en PROD, « index, follow » | l'actuelle, pas la version C | ancien texte, pas la fiche WIKI | intervalle en kilomètres, « 99,5 % » et norme ISO 16890, interdiction du filtre diesel sur un moteur essence |
| R3 | 200 en DEV et en PROD, « index, follow » | l'actuelle, pas R3-13 | ancien texte : aucun marqueur de projection dans l'API du guide (DEV, 21:22:15 UTC) | intervalles en kilomètres, « 500 km », code P0101 |

## 2. Où se trouve l'existant (relevé du 2026-12-23)

| Pièce | Emplacement | Version | État |
|---|---|---|---|
| Fiche admise | `ak125/automecanik-wiki`, `wiki/gamme/filtre-a-air.md` | `a478334`, inchangée sur `main` à `e512d57` | promue le 2026-06-13 ; elle porte `pg_id: 510` au lieu de 8, à trancher par Marwane |
| **Fiche à jour, texte de R1 et de R3** | PR WIKI #192 | tête `8248f492f06b689179cf4e1aae098592f8aaac65` | brouillon ; champs de la page conseil remplis ; relecture de sens pas faite |
| Version précédente de la fiche | PR WIKI #156 | tête `3cfb5bf813932b85205faf8aeacb0ace7dd84cd5` | brouillon ; à fermer par Marwane après la fusion de #192 |
| Champs de la page conseil, pour toutes les gammes | PR WIKI #189 | tête `2a796f22b9673adef986fb3cda0c5c23a9679b69` | brouillon |
| Captures Filtres et Freinage | PR RAW #99 | tête `44918558bd29ecb5f9caa2ffd0ccbe78b5f29ca7` | brouillon ; remplace #95 et #98 |
| Captures des blocs R3 | PR RAW #102 | tête `2aa9c041fe048687ce81757ec84bf04b33b5cfe9` | brouillon |
| Captures déjà dans RAW | `sources/auto-captures/filtre-a-air/` (8 fichiers) | RAW `main` à `b792e22` (2026-12-14) | dans RAW |

Maquettes et code des pages : modèle commun, `10-maquettes.md`.

## 3. Reprise

| Page | Prêt | Manque |
|---|---|---|
| R1 | maquette C validée ; rôle, types, critères, qualité et FAQ dans #192 | sources à activer ; avis du 11 sur le filtre diesel et le moteur essence ; photos |
| R3 | maquette R3-13 validée ; 11 blocs écrits, dont 4 partiels | 18 sources sur 19 à activer ; avis du 11 sur 14 précautions ; relecture de sens ; photos |

Suivi : ligne `filtre-a-air` de `docs/gammes/SUIVI.md`.
