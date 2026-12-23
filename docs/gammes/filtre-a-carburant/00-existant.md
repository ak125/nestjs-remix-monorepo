# Existant — filtre-a-carburant (pg_id 9)

Dossier permanent de la gamme (règles : `docs/gammes/README.md`), ouvert le 2026-12-23 (mandat MB) à
partir du travail du mandat KT (2026-12-22). Ce fichier dit où se trouve chaque pièce et
dans quel état ; il ne recopie ni la fiche WIKI, ni les preuves.

## 1. Identité et état en ligne

- Slug `filtre-a-carburant`, pg_id 9, famille Filtres.
- R1 : `/pieces/filtre-a-carburant-9.html`, H1 « Filtre à carburant — trouvez la référence compatible avec votre véhicule ».
- R3 : `/blog-pieces-auto/conseils/filtre-a-carburant`, H1 « Comment changer un filtre à carburant ».

Pages lues le 2026-12-23 à partir de 21:21:44 UTC (R1) et de 21:21:46 UTC (R3), en DEV (checkout à
`12fcac982`) et en PROD (version annoncée `0e6d0de94`) :

| Page | Code | Maquette affichée | Origine du texte | Affirmations sans preuve encore servies |
|---|---|---|---|---|
| R1 | 200 en DEV et en PROD, « index, follow » | l'actuelle, pas la version C | ancien texte, pas la fiche WIKI | intervalle en kilomètres, « 2000 bars », classement de marques |
| R3 | 200 en DEV et en PROD, « index, follow » | l'actuelle, pas R3-13 | ancien texte : aucun marqueur de projection dans l'API du guide (DEV, 21:22:15 UTC) | intervalles en kilomètres, « 2 000 bars », couples de serrage, classement de marques, extrait commercial WIX |

## 2. Où se trouve l'existant (relevé du 2026-12-23)

| Pièce | Emplacement | Version | État |
|---|---|---|---|
| Fiche admise | `ak125/automecanik-wiki`, `wiki/gamme/filtre-a-carburant.md` | `a478334`, inchangée sur `main` à `e512d57` | promue le 2026-06-13 |
| **Fiche à jour** | PR WIKI #158 | tête `eb21c4b15a02d75698d42566ae4b7418dfbc664c` | brouillon ; pas encore répartie dans les champs de la page conseil ; relecture de sens pas faite |
| Champs de la page conseil, pour toutes les gammes | PR WIKI #189 | tête `2a796f22b9673adef986fb3cda0c5c23a9679b69` | brouillon |
| Captures Filtres et Freinage | PR RAW #99 | tête `44918558bd29ecb5f9caa2ffd0ccbe78b5f29ca7` | brouillon ; remplace #95 et #98 |
| Déjà dans RAW | `sources/auto-captures/filtre-a-carburant/` (5 fichiers), `sources/web-research/filtre-a-carburant/` (3 fichiers, reformulations non retenues comme preuve) | RAW `main` à `b792e22` (2026-12-14) | dans RAW |

Maquettes et code des pages : modèle commun, `10-maquettes.md`.

## 3. Reprise

| Page | Prêt | Manque |
|---|---|---|
| R1 | maquette C validée ; rôle, types, critères, qualité et FAQ dans #158 | sources à activer (aucune active sur 12) ; relecture de sens ; photos |
| R3 | maquette R3-13 validée ; quand remplacer, diagnostic, pièces liées et FAQ écrits | dépose, pose et précautions à répartir dans les champs de #189 ; sources à activer ; relecture de sens ; photos |

Suivi : ligne `filtre-a-carburant` de `docs/gammes/SUIVI.md`.
