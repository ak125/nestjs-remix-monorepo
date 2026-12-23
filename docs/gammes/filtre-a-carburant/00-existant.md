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
| Captures Filtres et Freinage | PR RAW #99 | tête `44918558bd29ecb5f9caa2ffd0ccbe78b5f29ca7` | brouillon ; remplacée par RAW #103 |
| Déjà dans RAW | `sources/auto-captures/filtre-a-carburant/` (5 fichiers), `sources/web-research/filtre-a-carburant/` (3 fichiers, reformulations non retenues comme preuve) | RAW `main` à `b792e22` (2026-12-14) | dans RAW |

### Sources réunies

| Pièce | Emplacement | Version | État |
|---|---|---|---|
| Captures des gammes Ads | PR RAW #103 | tête `2020885f79079e802e16f7baab812de63254412a` | brouillon ; réunit #99, #100, #101 et #102, qu'elle remplace |
| Catalogue de ces sources | PR WIKI #193 | tête `657fec1b99` | brouillon ; réunit #187, #188, #191 et la part catalogue de #192 |

Les deux fusions sont acceptées par Marwane (question 105, remis par le fil du contenu, non revérifié). Aucune de ces sources n'est encore
active. Les PR remplacées ne sont citées plus haut que pour l'historique ; elles restent ouvertes, à fermer par Marwane.

### Relectures de sens indépendantes

| PR WIKI | Fiche relue | Verdict |
|---|---|---|
| #173 | #158 à `e41d130b24` | échec (FAIL) |

#158 a changé depuis ; sa tête actuelle n'a pas été relue. La fiche est en cours de réécriture dans une nouvelle PR.

### Travail plus ancien, déjà sur `main`

| Pièce | Version | Ce qui sert |
|---|---|---|
| [`audit/content/raw-evidence/filtre-a-carburant.raw-evidence.json`](../../../audit/content/raw-evidence/filtre-a-carburant.raw-evidence.json) | `cba1510ac3` (2026-06-13) | relevé des preuves RAW par bloc |

### En base

Lecture du 2026-12-23, 22:23 UTC, remis par le fil du contenu, non revérifié : plans de mots-clés R1 et R3 au statut « validated »
(mars et avril 2026), guide d'achat R1 et douze sections conseil R3, qui sont l'ancien texte ; aucune vidéo
produite pour cette gamme. Ces éléments existent ; leurs valeurs ne sont pas recopiées ici.

### Têtes des PR, relevées le 2026-12-23 à 22:30 UTC

| PR | Tête | État |
|---|---|---|
| #2407, règle des images | `29538e480b5a2cbbba8031f4c1e51b7ca1a1eb06` | brouillon, en conflit avec `main` |
| #2432, la R1 lit la fiche | `d253314cbdc75903d1972362283a7f3bce8d159a` | brouillon, réglage éteint |
| #2210, page R1 | `aad36f2d5cf738354f46c014bf4f8cb5fc0ca59d` | brouillon, en conflit avec `main` |
| #2417, page R3 | `dd3bfff4e044e5e846018a1a9ac9a9b2fddee375` | brouillon, en conflit avec `main` |
| WIKI #158, fiche filtre à carburant | `eb21c4b15a02d75698d42566ae4b7418dfbc664c` | brouillon |

Maquettes et code des pages : modèle commun, `10-maquettes.md`.

## 3. Reprise

| Page | Prêt | Manque |
|---|---|---|
| R1 | maquette C validée ; rôle, types, critères, qualité et FAQ dans #158 | sources à activer (aucune active sur 12) ; relecture de sens ; photos à poser (`08-medias.md`) |
| R3 | maquette R3-13 validée ; quand remplacer, diagnostic, pièces liées et FAQ écrits | dépose, pose et précautions à répartir dans les champs de #189 ; sources à activer ; relecture de sens ; photos à poser |

Suivi : ligne `filtre-a-carburant` de `docs/gammes/SUIVI.md`.
