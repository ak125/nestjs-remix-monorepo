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
| Captures Filtres et Freinage | PR RAW #99 | tête `44918558bd29ecb5f9caa2ffd0ccbe78b5f29ca7` | brouillon ; remplacée par RAW #103 |
| Captures des blocs R3 | PR RAW #102 | tête `2aa9c041fe048687ce81757ec84bf04b33b5cfe9` | brouillon ; remplacée par RAW #103 |
| Captures déjà dans RAW | `sources/auto-captures/filtre-a-air/` (8 fichiers) | RAW `main` à `b792e22` (2026-12-14) | dans RAW |

### Sources réunies

| Pièce | Emplacement | Version | État |
|---|---|---|---|
| Captures des gammes Ads | PR RAW #103 | tête `3e56f87ad30ef836f7bf50106e11c134dcc17a99` | brouillon ; réunit #99, #100, #101 et #102, qu'elle remplace |
| Catalogue de ces sources | PR WIKI #193 | tête `657fec1b99f030bb436dee734f11b290d38102b1` | brouillon ; réunit #187, #188, #191 et la part catalogue de #192 |

Les deux fusions sont acceptées par Marwane (question 105, remis par le fil du contenu, non revérifié). Aucune de ces sources n'est encore
active. Les PR remplacées ne sont citées plus haut que pour l'historique ; elles restent ouvertes, à fermer par Marwane.

### Relectures de sens indépendantes

| PR WIKI | Fiche relue | Verdict |
|---|---|---|
| #167 | #156 à `164a71d595` | échec (FAIL) |

Elle porte sur une version antérieure. **La PR WIKI #192 n'a encore aucune relecture.**

### Travail plus ancien, déjà sur `main`

| Pièce | Version | Ce qui sert |
|---|---|---|
| [`audit/pilot-filtre-a-air-2026-05-26.md`](../../../audit/pilot-filtre-a-air-2026-05-26.md) | `d2cc2dbba4` (2026-05-27) | établit déjà que le `pg_id` de la gamme est 8, pas 510 |
| [`audit/seo-r3-eeat-baseline-filtre-a-air-20260606.md`](../../../audit/seo-r3-eeat-baseline-filtre-a-air-20260606.md) | `e140c4f3bf` (2026-06-06) | état de la R3, en lecture seule |
| [`audit/seo-r3-filtre-a-air-targeted-refresh-handoff-20260606.md`](../../../audit/seo-r3-filtre-a-air-targeted-refresh-handoff-20260606.md) | `414971a6da` (2026-06-06) | consigne de correction de trois sections de la R3 ; exécution non vérifiée |
| [`audit/content/raw-evidence/filtre-a-air.raw-evidence.json`](../../../audit/content/raw-evidence/filtre-a-air.raw-evidence.json) | `5559a6ee15` (2026-06-06) | relevé des preuves RAW par bloc |

### En base

Lecture du 2026-12-23, 22:23 UTC, remis par le fil du contenu, non revérifié : plans de mots-clés R1 et R3 au statut « validated »
(mars et avril 2026), guide d'achat R1 et douze sections conseil R3, qui sont l'ancien texte ; aucune vidéo
produite pour cette gamme. Ces éléments existent ; leurs valeurs ne sont pas recopiées ici.

### Têtes des PR, relevées le 2026-12-23 à 22:51 UTC

| PR | Tête | État |
|---|---|---|
| #2407, règle des images | `29538e480b5a2cbbba8031f4c1e51b7ca1a1eb06` | brouillon, en conflit avec `main` |
| #2432, la R1 lit la fiche | `d253314cbdc75903d1972362283a7f3bce8d159a` | brouillon, réglage éteint |
| #2210, page R1 | `aad36f2d5cf738354f46c014bf4f8cb5fc0ca59d` | brouillon, en conflit avec `main` |
| #2417, page R3 | `dd3bfff4e044e5e846018a1a9ac9a9b2fddee375` | brouillon, en conflit avec `main` |
| WIKI #192, fiche filtre à air | `8248f492f06b689179cf4e1aae098592f8aaac65` | brouillon |

Maquettes et code des pages : modèle commun, `10-maquettes.md`.

## 3. Reprise

| Page | Prêt | Manque |
|---|---|---|
| R1 | maquette C validée ; rôle, types, critères, qualité et FAQ dans #192 | sources à activer ; avis du 11 sur le filtre diesel et le moteur essence ; photos à poser (`08-medias.md`) |
| R3 | maquette R3-13 validée ; 11 blocs écrits, dont 4 partiels | 18 sources sur 19 à activer ; avis du 11 sur 14 précautions ; relecture de sens ; photos à poser |

Suivi : ligne `filtre-a-air` de `docs/gammes/SUIVI.md`.
