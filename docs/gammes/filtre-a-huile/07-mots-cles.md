# Mots-clés — filtre-a-huile (pg_id 7)

Relevé du 2026-12-19, complété le 2026-12-20 (état des relevés). Les exports cités sont dans RAW
(dépôt privé), lu à
`b792e221e29068da90a7eaa29335db157f6dde0d` (2026-12-14). Ils ne se lisent pas comme des mesures
(P53) : aucun chiffre n'en est recopié ici. Les mesures se lisent dans la table des mots-clés de
la base, sur accord de Marwane (décision 224).

| Pièce | Chemin dans RAW | Commit | Date | État |
|---|---|---|---|---|
| CSV Ads de la gamme | `sources/seo-keywords/filtre-a-huile - Keyword Stats 2026-11-23 at 13_13_54.csv` | `d108093970a747afb3e7f265f6c9d31549310c4b` | 2026-11-23 | export de l'outil de planification Google Ads |
| Expressions et suggestions Google | `sources/seo-keywords/expressions/7/` : 5 collectes (`collecte-*.json`) et 4 CSV (`expressions-7-*.csv`) | `65647eba43b1940aa4a792263e2b3b8f97c88758` | 2026-11-23 | collectes du 2026-11-23 |
| V-Level de la gamme | — | — | — | **inconnu** : la valeur servie n'a pas été lue ; l'import gouverné des mots-clés n'est pas câblé (PR #2363, brouillon, tête `e97bd53371540ba41f2962c830b1551a074c0cc6`) |

Fichiers de `sources/seo-keywords/expressions/7/` :

- `collecte-20261123T071641307156Z.json`
- `collecte-20261123T073802424411Z.json`
- `collecte-20261123T122021189617Z.json`
- `collecte-20261123T124938Z.json`
- `collecte-20261123T174519Z.json`
- `expressions-7-20261123T071641307156Z.csv`
- `expressions-7-20261123T122021189617Z.csv`
- `expressions-7-20261123T124938Z.csv`
- `expressions-7-20261123T174519Z.csv`

## État des relevés (2026-12-20)

États repris du fichier de couverture du mandat HE (sur DEV, SHA-256
`d50725d025127468d63ea90ee70a2c3b21c615775e69ce8f84602ad2146368b6`), sans ses compteurs.

| Relevé | Fichier | État |
|---|---|---|
| Saisie semi-automatique | collectes du 2026-11-23 entre 07:16 et 12:49 UTC | relevée |
| « Autres questions » (PAA) | `collecte-20261123T174519Z.json`, SHA-256 `a46b98aefdb766e28bc5d4433b8555535e614eeea26d8c8571c6fbd79ec11c27` ; retenues : `expressions-7-20261123T174519Z.csv`, SHA-256 `7c3aab6ea5acc40c03df477a88c960957726b15622667ce20c95b87ce40891cf` | observée sur une requête ; deux collectes à reprendre |
| Recherches associées | même collecte | rubrique non repérée : à reprendre |

## Usage dans ce dossier

- Les relevés sont rangés par intention dans `01-questions.md`, qui liste aussi les suggestions
  Google regroupées et leur état dans la fiche, sans chiffre. Une expression n'est ni une preuve technique ni un volume.
- Analyse antérieure, citée et non copiée : archive privée du Space, page « 087 - Analyse V-Level
  et plan de fiabilisation du 4 novembre 2026 » (commit `b08af99f19fd4676f174e5fff1a2419df5f72a5e`).

## À faire

- Relever le V-Level servi, avec sa source et sa date, quand la lecture est autorisée.
- Reprendre les collectes « Autres questions » et recherches associées restées sans résultat
  (départements 09 et 07) ; le tri de `01-questions.md` se complète ensuite.
