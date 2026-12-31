# Correctif préparé, non appliqué (mandat NL, 2026-12-25)

Ce correctif n'est **pas appliqué** dans cette PR. Les fichiers `.github/**`, scripts compris, sont
réservés à l'owner : la garde de fichiers de l'agent a refusé la modification directe de
`.github/scripts/morning-health-digest.sh`. **Son application revient à Marwane**, comme pour le
mandat CJ (`docs/plans/2026-11-18-mandat-cj-patches/`).

La PR contient la partie hors `.github/**` : `scripts/ops/morning-health-digest.test.sh`, étendu de
44 à 70 vérifications (faux `gh`, faux `curl`, sans réseau). `ci.yml` lance déjà ce test : il est
rouge tant que le correctif n'est pas appliqué (47/70), vert ensuite (70/70).

## 01 — couleurs lues sur des runs terminés, fusions comptées

`01-rapport-du-matin-couleurs-et-fusions.patch`

SHA-256 : `180b6677af0672fda2519251ccaef4ad137cfc560f8dbc61516fabe80229f85e`

`.github/scripts/morning-health-digest.sh` seulement.

| Signal | Avant | Après |
|---|---|---|
| PR fusionnées hier | `gh pr list --search "merged:… merged:…"` : « 0 » chaque jour au job, 30 résultats au plus | connexion GraphQL des PR, triée par mise à jour, lue jusqu'à la veille ; lecture partielle ou en échec dite « indisponible » |
| Sitemap, CI, registre des migrations | vert sauf si le mot « failure » apparaît ; run en cours affiché vide | une règle unique (`RUN_JQ`, `runs_read`) : rouge si `failure`, `timed_out` ou `startup_failure` ; vert si au moins un run terminé et tous réussis ; orange sinon ; « en cours » nommé |
| Tests de fumée PROD | `timed_out` et `startup_failure` orange | même règle : rouge |
| PR ouvertes en échec | seul `FAILURE` compté | même vocabulaire d'échec ; une PR au bilan non réussi sans échec nommé empêche le vert |
| « Audit et dérive de contrat sur main » | `audit.yml` (jamais lancé sur main) et la conclusion de l'observatoire | « Dérive de contrat sur main », identifiant `audit` conservé ; mesure lue dans le rapport de l'observatoire |

**Pourquoi lire le rapport de l'observatoire.** Le job de `contract-drift-observatory.yml` est en
`continue-on-error` et ses commandes finissent par `|| echo` : sa conclusion est « success » même
s'il échoue ou relève une dérive (100 runs sur 100 sur main). Retirer `audit.yml` sans lire
`contract-health.json` aurait laissé un vert sans contrôle. Contrat hors état « ok » ou registre
canonique incomplet : orange (l'observatoire est en phase d'observation). Rapport illisible :
indisponible. Fichiers sans propriétaire : affichés, sans seuil.

**Pourquoi ne pas garder la recherche.** La même commande rend 13 PR pour le 23 déc. depuis le DEV et
« 0 » au job. Le jeton du job n'a pas `pull-requests: read` ; c'est la cause probable, non prouvée. La
connexion GraphQL des PR, elle, répond déjà à ce jeton (signal « PR ouvertes en échec »).

## Appliquer, vérifier, revenir en arrière

```bash
git apply docs/plans/2026-12-25-mandat-nl-patches/01-rapport-du-matin-couleurs-et-fusions.patch
bash scripts/ops/morning-health-digest.test.sh        # 70/70 attendu
```

Retrait : `git apply -R` du même fichier, et retour du test à sa version précédente.

Vérifié : `git apply --check` sur `2941cefb98`, `bash -n`, test 70/70 (47/70 sans le correctif), blocs
modifiés exécutés en lecture seule sur le vrai dépôt. Non vérifié : `shellcheck` (absent de l'hôte
DEV) et l'exécution dans GitHub Actions avec le jeton du job.
