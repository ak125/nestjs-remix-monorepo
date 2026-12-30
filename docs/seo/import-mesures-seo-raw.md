# Import des mesures SEO depuis RAW (principe P53)

## Périmètre des mesures et du banc

Le [journal des principes, P10 et P53](../../.claude/governance/journal-des-principes.md#L119-L153)
distingue deux circuits depuis les décisions du 11 décembre 2026
([#2333](https://github.com/ak125/nestjs-remix-monorepo/pull/2333), complément
[#2371](https://github.com/ak125/nestjs-remix-monorepo/pull/2371)).

- Les faits et les fiches de connaissance passent par WIKI avant toute projection
  ou consommation. Aucun agent, skill ou site ne lit directement un CSV RAW.
- Pour les mesures Keyword Planner, P53 prévoit l’import gouverné depuis RAW
  après contrôle, normalisation et enregistrement de la provenance de chaque ligne.
  La fiche jointe au CSV décrit sa provenance. Le volume ne devient ni un fait
  éditorial ni un terme de contenu. Ce banc ne couvre pas Search Console.

Le [banc déjà présent dans la base de la PR](https://github.com/ak125/nestjs-remix-monorepo/blob/701ba6a3a91162844934e4dbb158ed73dbb70a5d/scripts/db/test-seo-keywords-import.sh#L346-L357)
exerce l’option `--avec-mots-cles` sur les huit exports historiques. Le contrôle
du lot complet et cet essai utilisent des bases distinctes du conteneur jetable.

| Base jetable | Entrée et écriture | Vérification |
| --- | --- | --- |
| `lot` | Le seul importeur `scripts/seo/import_seo_keywords_raw.py` traite les gammes du commit RAW. L’option `--avec-mots-cles` est absente. | Seules les deux tables de provenance et leurs séquences peuvent changer. Comparaison des lignes SQL aux CSV et JSONL, puis rejeu sans changement. |
| `mots` | Copie de régression des huit exports. Le même importeur exerce l’option dans cette base isolée. | Contrôle des mots-clés ajoutés, des niveaux et du plan. Retour arrière et réimport dans le conteneur. |

La relecture Git par le banc vérifie les résultats de l’importeur. Elle ne publie
aucune projection et n’alimente aucun service. Aucun CSV n’est transmis à la CI.

## État

L’importeur de cette branche exige une base locale jetable portant le marqueur
`automecanik:seo-keywords-import:jetable`. La base partagée reste fermée à cette
commande. La présence du schéma ne vaut pas autorisation de mise en service.

## Circuit

1. RAW : l'export et sa fiche passent la gate K ; `_scripts/normalize-seo-keywords.py --fix` écrit
   le dérivé `normalized/seo-keywords/…jsonl` et le relie dans `manifests/lineage-map.json`.
2. Essai à blanc (défaut) : l'importeur extrait le commit RAW demandé, rejoue la gate K et le
   normaliseur de ce commit, recalcule les empreintes, rattache gamme et véhicule, affiche le bilan
   et l'empreinte du plan. Il n'écrit rien.
3. Exécution : la même commande avec `--executer --plan-empreinte <empreinte>`. Un plan différent
   est refusé. Une transaction par export : un export est écrit en entier ou pas du tout.

```bash
export SEO_IMPORT_DATABASE_URL=postgresql://postgres@127.0.0.1:<port>/<base jetable>
python3 scripts/seo/import_seo_keywords_raw.py --raw-repo <dépôt RAW> --raw-commit <40 caractères>
```

`--autoriser-raw-non-fusionne` sert à essayer une proposition RAW. L'importeur exécute alors les
contrôles Python de ce commit non fusionné, sans accès à la base ni au dossier personnel, mais sans
bac à sable : relire `_scripts/` du commit avant, et ne désigner qu'un commit de confiance.

Sorties : 0 conforme, 1 conflit ou export en attente, 2 refus (rien d'écrit), 3 erreur de base
(export en cours annulé, les précédents restent ; relancer la même commande reprend).

## Où vont les données

La [migration de provenance](../../backend/supabase/migrations/20261213_seo_keyword_measure_provenance.sql)
et son [retour arrière](../../backend/supabase/migrations/20261213_seo_keyword_measure_provenance.down.sql)
sont versionnés avec leur déclaration dans `ownership.yaml`. Avant toute opération sur une base
partagée, vérifier le registre et l’empreinte de la migration. Ne pas la rejouer
si elle est déjà appliquée. Le banc applique et retire ce schéma uniquement dans
son conteneur. La migration crée les objets suivants.

| Objet | Contenu |
|---|---|
| `__seo_keyword_measure_exports` | un export : fichier, commit et empreinte RAW, `manifest_id`, outil, période, fiche entière, champs inconnus avec leur motif |
| `__seo_keyword_observations` | une ligne acceptée : numéro de ligne source, mesures, pertinence, véhicule et candidats |
| `v_seo_keyword_measures_latest` | la mesure retenue par gamme, mot-clé et outil : période la plus récente, puis export le plus récent |

Deux exports ne s'additionnent jamais et une observation ne se réécrit pas (trigger de garde).
`__seo_keywords` n'est pas modifiée par défaut. `--avec-mots-cles` y ajoute les mots-clés
pertinents absents, sans niveau V, et ne modifie jamais une ligne existante. Cette option change
`gamme_aggregates.keyword_total` et le compte lu par `rpc_seo_ready_gammes`, et peut changer la description servie des pages pièce-véhicule
(`loadGammeKeywordModifier`) : elle touche au SEO indexé et demande l'accord de Marwane.

## Rattachements

`scripts/seo/seo_keywords_matching.py` rend un statut, jamais une supposition.

- Pertinence : `pertinent`, `a_qualifier` (gardé, hors exploitation automatique) ou
  `hors_perimetre` (autre gamme, moto, tondeuse…), avec motif.
- Véhicule : `unique` seulement s'il reste une motorisation affichée, compatible avec la gamme et
  non contredite par la RPC `match_keyword_text_to_vehicle_batch`. Sinon `candidats`,
  `modele_seul`, `marque_seule`, `motorisation_seule`, `generique`, `incompatible` ou
  `non_resolu`. Aucune URL ni page ne se crée à partir d'un candidat.

## Anciennes voies

`import-keyword-volume.ts`, `import-keyword-json.ts`, `insert-missing-keywords.ts` et
`import-gads-kp.py` refusent d'écrire (sortie 2). Leur mode `--dry-run` reste utilisable.

## Vérifier

```bash
SEO_RAW_REPO=<dépôt RAW> SEO_RAW_COMMIT=<commit> bash scripts/db/test-seo-keywords-import.sh
python3 -m pytest scripts/seo/__tests__/test_seo_keywords_import.py -q
npx tsx --test scripts/seo/__tests__/refus-import-hors-raw.test.ts
```

Le banc importe toutes les gammes du commit indiqué dans une base jetable. Il compare
l'inventaire Git, les lignes acceptées des dérivés et les mesures écrites, puis exige
un rejeu sans modification. Il isole les huit exports historiques dans une copie pour
les scénarios de régression. Les gammes de la fixture viennent du référentiel du
26 décembre 2026. Toute nouvelle gamme absente de la fixture doit être vérifiée
dans le catalogue avant ajout. Les modèles et motorisations ne couvrent qu'un échantillon.

Pour figer la taille du lot du 26 décembre, ajouter les deux variables facultatives
`SEO_EXPECTED_EXPORTS=43` et `SEO_EXPECTED_OBSERVATIONS=30312` à la commande du banc.
Utiliser le SHA complet dans un dépôt avec historique complet et référence
`origin/main` à jour. Le banc refuse un clone superficiel ou une ascendance
modifiée par `info/grafts`, y compris pour un lot non fusionné. Il vérifie
l’historique avant de démarrer PostgreSQL puis avant chaque passage du lot.
Un fichier peut avoir les mêmes octets dans un clone tronqué sans que son
commit d’origine puisse y être établi.
Le banc refuse par défaut les commits hors de cette référence. Pour une proposition de
confiance déjà relue, `SEO_ALLOW_UNMERGED=1` permet l'essai sur la base jetable.
Avant la première écriture, le banc relit les lignes des CSV du commit et vérifie
la provenance, les compteurs de lignes et le statut de chaque export annoncé.
Il reconstruit le plan depuis Git et le référentiel jetable en lecture seule.
Il partage le moteur d’interprétation métier avec l’importeur, puis compose et
calcule lui-même l’empreinte sans reprendre le plan de la simulation.
Avec `--avec-mots-cles`, le banc recalcule aussi le plan de simulation des
huit exports. Les deux exécutions utilisent cette même empreinte et la
vérifient dans la sortie, le bilan et les huit lignes de provenance SQL.

Le banc refuse les clés JSON répétées à tout niveau et les nombres non finis.
La simulation doit annoncer une seule empreinte de plan identique à celle du bilan.
Pour le refus d’un plan étranger au lot, le banc recalcule les deux empreintes
depuis Git et le référentiel jetable avant écriture. Le message doit identifier
exactement le plan fourni pour trois exports et celui demandé pour le seul 1067.

Avant écriture, après écriture et au rejeu, le banc confronte au CSV les
huit compteurs du dérivé, les deux lignes du préambule, l’encodage,
les noms de colonnes et la liste des colonnes toujours vides. Il distingue
les volumes mesurés, les zéros et les volumes absents et recompte les variantes.

Après écriture et au rejeu, il compare le chemin canonique du dérivé, son empreinte
et la fiche aux colonnes SQL. Il recalcule aussi le plan avec les interprétations
stockées. Chaque empreinte doit correspondre à celle des sorties et des bilans JSON.
Ces contrôles portent sur les mesures et leur provenance. Ils ne valident pas la
qualité métier des interprétations ni la couverture du catalogue réel.
Le contrôle a été testé sur six copies altérées du bilan de simulation. Une omission,
un doublon, un compteur faux, une empreinte erronée, un total incorrect et un conflit
ont chacun arrêté la validation avant écriture.

Le banc vérifie l'appartenance du commit à la référence locale avant l'importeur
puis à chaque passage. Il confronte la simulation à Git avant l'écriture, puis les
trois bilans et les exports en base. Dans une copie témoin, il a refusé une tête
non fusionnée sans option et un changement de référence entre deux contrôles.
Il ne met pas la référence à jour et ne contacte pas GitHub pour ce contrôle.
Cette option ne lève pas le contrôle des arbres Git des scripts, des schémas et des
attributs. Le banc les compare avant toute extraction à la référence RAW relue
`f51102103e9f9494a28f37ec51497434f709e2de` et refuse les liens et sous-modules.
Un changement d'outillage impose une nouvelle revue des empreintes dans le banc.
Exécuter depuis un clone local de confiance. L'environnement minimal des contrôles
ne constitue pas un bac à sable. Après fusion, refaire le test sur le SHA intégré,
sans cette option.

Le 27 décembre 2026 sur DEV, le banc a réussi 99 contrôles sur PostgreSQL 17 jetable
au commit RAW indiqué ci-dessus, sans autoriser de commit non fusionné. Les 43 exports
ont donné 30 312 observations, dont 195 zéros et 11 volumes absents. Le rejeu n'a
modifié aucune table. Les essais incluent six sources non conformes sans leur dérivé,
puis avec le dérivé précédent, et un CSV lisible modifié dont le dérivé est resté
inchangé. Après interruption du client, le banc a attendu la disparition de la
session PostgreSQL avant de compter les lignes. Un export complet persistait,
aucun export partiel. La reprise a ajouté les deux exports manquants.
Un refus de code 2 doit correspondre au diagnostic attendu, sans ligne
supplémentaire ni fichier de bilan. Le banc vérifie ce contrat aussi pour
les sources invalides sans dérivé, les commits et les cibles refusés.
Pour les sept variantes conservant un ancien dérivé, le banc exige le même
refus de la source ou du normaliseur en simulation sans empreinte et en
exécution avec une empreinte de test. Le diagnostic doit correspondre exactement
à celui du contrôle RAW exécuté séparément, à l'horodatage final du rapport K
près. Le contrôle doit sortir avec le code 1. La gate K doit relever le seul
motif attendu sans erreur standard. Le normaliseur doit rendre les huit
résultats attendus et signaler un seul écart sur sa sortie d’erreur.
Le banc recalcule les empreintes affichées et les huit compteurs depuis les
octets de chaque JSONL conforme, y compris celui de la variante modifiée
avant la restauration du dérivé périmé.
Un plan affiché, un bilan produit, une erreur de plan
ou une modification des tables ou séquences invalide l'essai.
Les variables Git et de connexion injectées
dans le banc n'ont modifié ni la cible jetable ni le dépôt témoin. Ces résultats
ne valident pas les droits ou la charge de la base partagée.

Sur la base jetable, les essais de droits vérifient la session, le rôle effectif
et les privilèges avant chaque requête. Seul le refus PostgreSQL attendu sur
l’objet nommé est admis. Un échec du changement de rôle invalide l’essai.
Chaque transaction de contrôle est annulée.

Les quatre anciens importeurs sont testés sous Linux avec Bubblewrap (`bwrap`).
Chacun doit sortir avec le code 2, laisser la sortie standard vide et écrire
exactement les quatre lignes du refus P53 à son nom sur la sortie d’erreur.
Le banc utilise par défaut `node_modules/.bin/tsx`. La variable `TSX` désigne
le lanceur à exécuter, y compris un lien vers le CLI npm externe ou un
exécutable autonome. Les dépendances applicatives restent indépendantes.
Pour un worktree sans modules locaux, indiquer le répertoire `node_modules`
de confiance dans `SEO_BENCH_NODE_MODULES`. À défaut, le banc cherche les
modules aux côtés du paquet npm tsx. Ils doivent contenir dotenv, le client
Supabase et le paquet compilé `@repo/seo-roles`. Le banc monte le fichier du
lanceur autonome sans ajouter son dossier. Les bibliothèques système, les
modules applicatifs et le runtime requis restent accessibles en lecture.
Le banc vérifie l’absence de `/usr/local` et de `/opt` avant les essais. Les contrôles sont
exécutés sans réseau externe, sans variables de connexion héritées et sans le
répertoire `backend`. Une isolation indisponible bloque le test. Les quatre
refus ont été revérifiés dans cet environnement avec des identifiants fictifs
dans le processus parent. Les autres scénarios utilisent le PostgreSQL jetable.

Le banc utilise par défaut les deux fichiers de `backend/supabase/migrations/`.
La variable `MIGRATION` permet de tester une autre version avec le retour arrière associé
sur une base jetable. Aucun de ces trois contrôles ne tourne en CI.

## Retour arrière

Dans cet ordre, et seulement sur décision de Marwane en base partagée.

1. Retirer les mots-clés ajoutés par `--avec-mots-cles`. Ils portent l'horodatage exact de la
   transaction de leur export ; une ligne modifiée ou classée depuis est laissée en place.

```sql
DELETE FROM public.__seo_keywords AS k
USING public.__seo_keyword_observations AS o, public.__seo_keyword_measure_exports AS e
WHERE o.keyword_id = k.id AND e.id = o.export_id
  AND k.collected_at = e.imported_at AND k.updated_at = e.imported_at AND k.v_level IS NULL;
```

2. Lancer `20261213_seo_keyword_measure_provenance.down.sql` : vue, tables et garde disparaissent.
   Les mesures se réimportent depuis RAW.
3. Annuler la PR. Les exports RAW ne bougent pas.
