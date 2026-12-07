# Mandat « AutoMecanik Autonomous Merge Governance » — rapport de preuves (2026-12-07)

Exécutant technique temporaire sur le DEV : Claude Code CLI, sous mandat de l'owner.
Ce dossier est la livraison durable du mandat ; `/tmp/mg-20261207` (recette de travail et
arbre de simulation) est laissé en place.

## 1. Résultat en cinq états

| Élément | État | Preuve |
|---|---|---|
| Admission GO/HOLD (`scripts/ci/merge-circuit.mjs`) : classement sans étiquette ; étiquette double, falsifiée ou contradictoire = HOLD ; aucun job d'App dans `selfChecks` | **implémenté** (commits locaux) | banc 35/35 sur 02daca6a8 (`preuves/test-merge-circuit-banc-v4.txt`) |
| Workflows de la chaîne de fusion, candidat **simulation seule** (patches 02-05) | **implémenté en patch, vérifié en simulation** ; non appliqué au dépôt | 33/33 en arbre de simulation ; contre-épreuves 11 et 12 échecs sur 33 (§6) |
| Chemin de confiance des gardes Claude (patch 01) et journal P20/P22 (patch 06) | **implémenté en patch** ; non appliqué | `git apply --check` rc=0 (§4) |
| Activation réelle (armement par l'App) | **bloquée** | motifs au §9 |
| Intégré à `main`, servi en CI, PREPROD ou PROD | **non** | aucun push, PR, fusion ni exécution de workflow |

Aucun appel GitHub en écriture, aucun jeton demandé, aucun armement ni désarmement, aucune
modification de `main`, des protections, des variables de dépôt, de PREPROD ou de PROD.

## 2. Référence

- Base : `main` = `e74cf8f2495a4642ae9cd36601e65b03c00c8402`.
- Branche locale `worktree-merge-governance-20261207`, sans remote poussée. Commits du mandat
  (après les commits FT `593495c33`, `dbde3e0dc`, `a83916818`, `fa1460724`) :
  - `a322fd138` admission GO/HOLD sur preuves relues, deux revues distinctes en élevé ;
  - `1987098ab` liaison job = contrôle, gardes requises = mécanisme, veto owner sur tous commits ;
  - `02daca6a8db135215df3296c281ec0f8772da96f` classement sans étiquette, App hors chaîne ;
  - le commit qui ajoute ce dossier (voir `git log`).
- Politique d'admission : version `2026-12-07.3`, `policyDigest()` =
  `475f568b34355c4dff7caf9e16355649c0b22a82c76e094a03de10ec26c335ac` (sur 02daca6a8).

## 3. Invariant tenu par le candidat

Quelle que soit la variable de dépôt `MERGE_ADMISSION_MODE` — absente, vide, `observation`,
`simulation`, `dry-run`, invalide, `ENFORCE`, `enforce ` (espace) ou même `enforce` —, quel que
soit l'événement (`pull_request_target`, `pull_request_review`, `workflow_run`, run rejoué) et
que la PR soit déjà armée ou non : aucun armement, désarmement, approbation, étiquette,
commentaire, jeton d'App ni repli d'écriture. Seule sortie : `GITHUB_STEP_SUMMARY` et les
sorties de l'étape.

Conception (aucun mode n'active quoi que ce soit) :

- `merge-circuits.yml` (patch 02) : jobs `classify` (« Calcul du circuit », lecture seule,
  **sans étiquette**), `claude-review` (moyen et élevé, `github.token` en lecture, aucun
  `id-token`, verdict JSON structuré), `circuit` (« 🚦 Circuit de fusion », `permissions: {}`,
  `if: !cancelled()`, aucune sortie). Le job d'App « 🔐 Armement de la fusion automatique » est
  **retiré**. Porte : faible vert ; moyen = GO Claude de ce run ; **élevé toujours rouge** (Claude GO
  ne suffit pas, la deuxième revue d'un autre fournisseur n'a pas de producteur authentifié) ;
  circuit non calculé ou inconnu rouge. L'approbation de l'owner n'est jamais lue par la porte.
- `merge-circuits-relais.yml` (patch 03) : un seul job `decide` en lecture (`contents`,
  `pull-requests`), code de `main`, `--collect` puis `--admit`, puis l'étape `simulation` qui
  écrit l'action **simulée** (`armer`, `desarmer` ou `rien`) au résumé. Le job `act` (App) est
  retiré. La variable n'est lue que pour être affichée (`MODE`), jamais comparée.
- `dependabot-auto-merge.yml` (patch 04a) : lecture seule ; calcule et affiche la classe
  (patch, minor-dev, github-actions, minor-groupe, hors-classe), **n'arme rien**.
- `registry-deps-self-heal.yml` (patch 04b) : l'étape « Enable auto-merge on the self-heal PR »
  est **supprimée** pour tous les modes ; l'ouverture de sa PR par l'App reste (§10).
- `dependabot-claude-review.yml` (patch 04c) : `pull-requests: read`, `github.token`,
  outils d'écriture interdits (`gh pr merge/review/comment/edit`, `gh api`), verdict au résumé,
  plus de `CLAUDE_REVIEW_DRY_RUN`, plus d'approbation ni de fusion.

Les patches 02 à 05 vont ensemble : appliquer 05 sans 02-04 fait échouer 12 tests (§6, B).

## 4. Patches (sha256) et contrôle d'application

| n° | Cible | sha256 | `git apply --cached --check` |
|---|---|---|---|
| 01 | `.claude/settings.json` + 3 workspaces : chemin de confiance des gardes | `154e90a0…48aac3ec3` | rc=0 sur 1987098ab (fichiers inchangés jusqu'à 02daca6a8) |
| 02 | `.github/workflows/merge-circuits.yml` (395 → 244 lignes) | `ce31c48b…5975bf1d` | rc=0 sur 02daca6a8, cumulatif |
| 03 | `.github/workflows/merge-circuits-relais.yml` (187 → 149) | `d8fa77b0…8405cee6f2` | rc=0 |
| 04 | `dependabot-auto-merge.yml`, `registry-deps-self-heal.yml`, `dependabot-claude-review.yml` | `65dd8b57…7b215275f6` | rc=0 |
| 05 | `scripts/ci/merge-circuit.test.mjs` (banc des workflows) | `2ed965aa…5394ed1d` | rc=0 |
| 06 | `.claude/governance/journal-des-principes.md` (P20, P22) | `7a52e9da…8aac4cb0f` | rc=0 sur 02daca6a8 |

Empreintes complètes : `SHA256SUMS`. Sorties : `patches/0*-apply-check.txt`. Les patches v1
(rejetés, conservés pour la contre-épreuve) sont dans `patches/v1/`.

## 5. Recette (rejouable, sans réseau ni jeton)

Méthode officielle des chemins gardés : candidats hors chemin gardé, patch, `git apply --check`
sur index temporaire, application dans un dépôt jetable sans remote ni hook.

1. `recette/sim-wf-init.sh <worktree> 02daca6a8` : extrait `.github`, `scripts/ci`,
   `scripts/registry`, `ownership.yaml`, `package.json` dans `/tmp/mg-20261207/simulation/wf`.
2. `recette/gen-all.sh` : patches 02-05 (candidats complets `recette/candidats/` via
   `gen-full.py` ; remplacements exacts `recette/reps/04b`, `04c`, `05` via `gen-patch.py`).
3. `recette/apply-sim-02-05.sh` : apply-check cumulatif sur 02daca6a8, puis application en
   simulation.
4. `recette/run-tests.sh` : `node --test scripts/ci/merge-circuit.test.mjs` (point d'entrée
   existant, `NODE_PATH` du dépôt principal, aucun `npm ci`).
5. `recette/contre-preuve.sh` : A (v1 02-04 + tests v2), B (base sans 02-04 + tests v2), puis
   remise en état.
6. `recette/gen-journal.sh` : patch 06 et son apply-check.

## 6. Preuves numériques (simulation)

| Banc | Tests | Résultat | Fichier |
|---|---|---|---|
| Admission sur 02daca6a8 (worktree) | 35 | 35 ✔, rc=0 | `preuves/test-merge-circuit-banc-v4.txt` |
| Candidat 02-05 en simulation | 33 | 33 ✔, rc=0 | `preuves/test-merge-circuit-sim-workflows.txt` |
| Contre-épreuve A : workflows v1 + tests v2 | 33 | **11 ✖**, rc=1 | `preuves/contre-preuve-v1-02-04.txt` |
| Contre-épreuve B : base sans 02-04 + tests v2 | 33 | **12 ✖**, rc=1 | `preuves/contre-preuve-tests05-sans-02-04.txt` |
| Gardes Claude, avant → après FT | — | 400 PASS / 5 FAIL → 409 PASS / 5 FAIL | `preuves/test-claude-hooks-*.txt` |

33 = 21 tests d'admission et de classement + 12 tests de workflows (le bloc des anciens tests
de workflows, qui portait les 14 autres des 35, est remplacé). Les 5 échecs des gardes
(`sql-guard`) sont présents avant comme après, hors périmètre.

Couverture exécutée (étapes shell réelles des workflows, `gh` factice qui journalise tout appel
et refuse toute écriture par le statut 65) :

- porte `🚦 Circuit de fusion` : 14 cas (faible ; moyen GO/HOLD/vide/`go` ; élevé GO/HOLD/vide ;
  circuit vide/inconnu ; `classify` failure/cancelled/skipped/absent) × 8 valeurs de mode ×
  2 événements × PR armée ou non × 2 essais = **896 exécutions**, 0 appel `gh`, état
  d'armement inchangé, essai 2 identique à l'essai 1 ;
- relais : 8 modes × décision GO/HOLD/absente × 4 circuits × armée ou non × brouillon ou non ×
  2 essais = **768 exécutions** ; action simulée indépendante du mode
  (`armer` ssi GO, non brouillon, non armée ; `desarmer` ssi armée sans GO ; sinon `rien`) ;
  seuls appels `gh` : les 2 lectures attendues ; 0 écriture ; armement inchangé ;
- relais en panne : 9 situations (aucune PR, deux PR, fermée, autre base, fork, tête déplacée,
  SHA invalide ou vide) × 8 modes = 72, plus 4 PR non actuelles → `rien` ; API en panne ou délai
  (étape tuée, `timeout-minutes: 10` vérifié) → étape en échec, aucune action ; collecte en panne
  → `--admit` réel = HOLD `INVALID_EVIDENCE` ;
- Dependabot : 5 classes × 8 modes = 40 exécutions de l'étape de classe, 0 appel `gh` ;
- scans statiques de **tous** les workflows : aucune condition `MERGE_ADMISSION_MODE` (== ou !=),
  aucun `gh pr merge --auto`/`--disable-auto` ; seul le relais lit la variable (affichage) ;
  aucun `create-github-app-token` ni environnement `app-actions` dans un workflow déclenché par
  `pull_request*`, `workflow_run` ou `issue_comment` ; permissions en lecture seule dans les
  4 workflows de la chaîne.

Contre-épreuve de l'ancienne condition : sur v1, le test « contre-épreuve » échoue en listant
exactement `dependabot-auto-merge.yml:31: vars.MERGE_ADMISSION_MODE != 'enforce' && (` et
`registry-deps-self-heal.yml:235: if: vars.MERGE_ADMISSION_MODE != 'enforce' && …`.

## 7. Preuve réelle et preuve simulée

- **Réel (lecture seule, GET, 2026-12-07 19:56Z, `preuves/observation-reelle-runs.txt`)** : sur
  `main` actuel, le run `47788169243` de la PR #2233 a exécuté le job
  `🔐 Armement de la fusion automatique (App)` (conclusion `success`), alors que `🚦 Circuit de
  fusion` était en `failure`. Que la PR #2233 soit armée ou non n'a pas été lu : **inconnu**.
  C'est l'état du `main` servi, antérieur au candidat ; le candidat retire ce job.
- **Simulé** : tout le §6. Aucun workflow candidat n'a tourné sur GitHub Actions ; les
  expressions `${{ }}` (conditions de jobs, contextes) sont vérifiées au texte, pas évaluées par
  un runner.

## 8. Lacunes de runtime (non fabriquées, décrites)

1. Protection de branche de `main` illisible (403 avec le jeton DEV) : les checks requis réels
   et l'éventuel contournement administrateur ne sont pas prouvés.
2. Aucun transport authentifié pour une deuxième revue d'un autre fournisseur (le contrôleur
   Codex n'en a pas) : la porte élevée est donc toujours rouge.
3. Aucune attestation de provenance de développement : moyen et élevé restent HOLD en
   admission réelle.
4. Aucune protection indépendante du mécanisme n'est prouvée au runtime au-delà de CODEOWNERS
   et des contrôles du dépôt.
5. `claude-code-action` est passé avec `github.token` en lecture, sans `id-token` : le
   comportement réel de l'action avec ce seul jeton n'a pas été exécuté sur un runner.

## 9. Activation future : bloquée

Le mode réel reste NON ACTIVÉ. Aucune valeur de variable ne l'active dans ce candidat. Une
activation exigerait, avant toute PR qui l'introduit (PR de mécanisme, réservée à l'owner) :

- un mode d'activation explicitement reconnu, dans lequel seule l'App agit, sous protections de
  confiance (environnement protégé, branche `main`, code de `main`) ;
- une décision GO complète d'admission, épinglée sur PR, tête, base et run ; identité absente
  ou contradictoire = HOLD ;
- jamais l'approbation de l'owner seule, jamais d'exception qui laisse une PR armée sur HOLD ;
- les lacunes 1 à 3 du §8 levées par des preuves réelles.

## 10. Producteurs normaux et recette

- self-heal (`registry-deps-self-heal.yml`) : déclencheurs push `main`, planification, lancement
  manuel, jamais un événement de PR. Il ouvre ou met à jour sa PR par l'App (emploi normal), ne
  l'arme plus, et suit le circuit commun. La recette ne l'exerce pas.
- Autres porteurs d'un jeton d'écriture, inspectés, hors chaîne de PR et sans armement :
  `canon-publish.yml` (push `main`, environnement `canon-publish`, jeton d'App),
  `dependency-family-bump.yml` (manuel, `gh pr comment`/`close`), `deploy-docs.yml` et
  `sitemap-daily-regen.yml` (`id-token: write`). Aucun n'est exercé par la recette.

## 11. Régression de capacité assumée

Appliquer 02-04 met fin à l'armement automatique du circuit faible (job d'App) et des
Dependabot patch, minor-dev et GitHub Actions, aujourd'hui en service. Ces PR suivent ensuite
le circuit commun et la fusion par l'owner. C'est voulu (simulation seule) et relève d'une
décision de l'owner au moment d'appliquer.

## 12. Rollback

- Avant application : rien à faire (rien n'est appliqué).
- Après application par PR : revert du commit de fusion. Les PR déjà armées avant ou pendant
  restent armées : le candidat ne désarme jamais, le relais le signale (`desarmer` simulé) ; le
  désarmement est un acte de l'owner (désactiver l'auto-fusion de la PR).
- Commits locaux du mandat : branche jetable, non poussée.

## 13. Actions réservées à l'owner

Appliquer les patches 01-06 par PR et les fusionner ; décider de la régression du §11 ; lire la
protection de `main` et décider des checks requis ; désarmer toute PR armée par l'ancien
mécanisme (dont, le cas échéant, #2233) ; toute activation du §9.

## 14. Refus consignés (non contournés)

Six refus, détaillés dans `preuves/refus.log` : 1 dossier hors répertoires de travail ;
2 édition des `settings.json` (→ patch 01) ; 3 exécution de `claude` (preuve en session non
faite) ; 4 édition d'un workflow en simulation (→ méthode patch) ; 5 édition du journal
(→ patch 06) ; 6 commande shell citant la commande de désarmement (→ message reformulé, outil
Edit).

## 15. Inconnues

État d'armement réel des PR ouvertes ; checks requis réels de `main` ; comportement réel des
workflows candidats sur un runner (non exécutés, par mandat).
