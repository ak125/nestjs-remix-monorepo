# Mandat « AutoMecanik Autonomous Merge Governance » — rapport de preuves (2026-12-07)

Exécutant technique temporaire sur le DEV : Claude Code CLI, sous mandat de l'owner.
Ce dossier est la livraison durable du mandat. Il se rejoue seul (§5) : la recette crée son
propre répertoire temporaire et ne suppose pas que `/tmp/mg-20261207` (recette de travail) survive.

Révision finale (complément borné) : porte « 🚦 Circuit de fusion » corrigée (le circuit moyen
n'est plus vert sur un GO Claude seul), deltas des skills de revue (patch 07) et des contrats de
département (patch 08), limites et rollback corrigés, recette rejouable depuis le dossier. Le
candidat précédent (`e395626b9`) est conservé dans `patches/v2-e395626b9/` et
`preuves/v2-e395626b9/`.

## 1. Résultat en cinq états

| Élément | État | Preuve |
|---|---|---|
| Admission GO/HOLD (`scripts/ci/merge-circuit.mjs`) : classement sans étiquette ; étiquette double, falsifiée ou contradictoire = HOLD ; aucun job d'App dans `selfChecks` | **implémenté** (commits locaux) | banc 35/35 sur 02daca6a8 (`preuves/test-merge-circuit-banc-v4.txt`) |
| Workflows de la chaîne de fusion, candidat **simulation seule** (patches 02-05), porte alignée sur l'admission | **implémenté en patch, vérifié en simulation** ; non appliqué au dépôt | 33/33 en arbre de simulation ; contre-épreuves A, B, C en échec (§6) |
| Skills de revue (patch 07) et carte des départements (patch 08) | **implémenté en patch, vérifié en simulation** ; non appliqué | validateurs skills et carte rc=0 dans un arbre complet jetable (§7) |
| Chemin de confiance des gardes Claude (patch 01) et journal P20/P22 (patch 06) | **implémenté en patch** ; non appliqué | `git apply --check` rc=0 (§4) |
| Activation réelle (armement par l'App) | **bloquée** | motifs au §11 |
| Intégré à `main`, servi en CI, PREPROD ou PROD | **non** | aucun push, PR, fusion ni exécution de workflow |

Aucun appel GitHub en écriture, aucun jeton demandé, aucun armement ni désarmement, aucune
modification de `main`, des protections, des variables de dépôt, de PREPROD ou de PROD. Les
épreuves FT (patch 01, gardes Claude) n'ont pas été relancées : leurs sources sont inchangées ;
seul l'apply-check de 01 est rejoué.

## 2. Référence

- Base : `main` = `e74cf8f2495a4642ae9cd36601e65b03c00c8402`.
- Branche locale `worktree-merge-governance-20261207`, sans remote poussée. Commits du mandat
  (après les commits FT `593495c33`, `dbde3e0dc`, `a83916818`, `fa1460724`) :
  - `a322fd138` admission GO/HOLD sur preuves relues, deux revues distinctes en élevé ;
  - `1987098ab` liaison job = contrôle, gardes requises = mécanisme, veto owner sur tous commits ;
  - `02daca6a8db135215df3296c281ec0f8772da96f` (**BASE** des patches 01-08) classement sans
    étiquette, App hors chaîne ;
  - `e395626b911bc687187f6010b39bab4fb296e671` (**LOT** précédent) premier dossier de preuves ;
  - le commit de ce complément (voir `git log`).
- Politique d'admission : version `2026-12-07.3`, `policyDigest()` =
  `475f568b34355c4dff7caf9e16355649c0b22a82c76e094a03de10ec26c335ac` (sur 02daca6a8),
  `developmentAttestation: null`.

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
  `id-token`, verdict JSON structuré ; consigne : section « Revue technique pré-fusion » du skill
  `code-review`, patch 07), `circuit` (« 🚦 Circuit de fusion », `permissions: {}`,
  `if: !cancelled()`, aucune sortie). Le job d'App « 🔐 Armement de la fusion automatique » est
  **retiré**.
- **Porte « 🚦 Circuit de fusion » (corrigée)** — elle ne peut pas être verte là où l'admission
  dit HOLD :
  - **faible** : vert, mais ce vert est **une composante seulement**. Les autres contrôles
    déterministes requis restent obligatoires ; la couleur de cette composante n'est pas une
    admission finale. Le résumé le dit en toutes lettres et ne contient ni « admis » ni
    « verdicts exigés présents » (assertions du test).
  - **moyen** : **toujours rouge**. Sans GO Claude : rouge (verdict absent, brouillon, fork ou
    panne = absent). Avec un GO Claude : rouge quand même, motif « GO de la revue Claude
    présent, mais identité de développement non attestée (aucun producteur d'attestation,
    AUTHOR_PROVENANCE_UNATTESTED) : indépendance de la revue non établie, rien n'est admis ».
    Le candidat e395626b9 rendait ce cas vert alors que le relais d'admission rendait HOLD :
    c'était le faux vert corrigé ici (contre-épreuve C).
  - **élevé** : **toujours rouge** (deuxième revue automatique d'un autre fournisseur sans
    producteur authentifié, et même motif d'identité non attestée).
  - circuit non calculé ou inconnu : rouge. L'approbation de l'owner n'est jamais lue par la porte.
  - Concordance : le test de la porte vérifie `ADMISSION_POLICY.developmentAttestation === null`
    avant d'exiger le rouge en moyen et élevé ; une attestation future devra lever les deux à la
    fois (admission et porte), par une PR de mécanisme réservée à l'owner.
- `merge-circuits-relais.yml` (patch 03) : un seul job `decide` en lecture (`contents`,
  `pull-requests`), code de `main`, `--collect` puis `--admit`, puis l'étape `simulation` qui
  écrit l'action **simulée** (`armer`, `desarmer` ou `rien`) au résumé. Le job `act` (App) est
  retiré. La variable n'est lue que pour être affichée (`MODE`), jamais comparée.
- `dependabot-auto-merge.yml` (patch 04a) : lecture seule ; calcule et affiche la classe
  (patch, minor-dev, github-actions, minor-groupe, hors-classe), **n'arme rien**.
- `registry-deps-self-heal.yml` (patch 04b) : l'étape « Enable auto-merge on the self-heal PR »
  est **supprimée** pour tous les modes ; l'ouverture de sa PR par l'App reste (§12).
- `dependabot-claude-review.yml` (patch 04c) : `pull-requests: read`, `github.token`,
  outils d'écriture interdits (`gh pr merge/review/comment/edit`, `gh api`), verdict au résumé,
  plus de `CLAUDE_REVIEW_DRY_RUN`, plus d'approbation ni de fusion.

Les vraies simulations de **GO** moyen et élevé restent au niveau décision : test
« admission 1a » (preuves synthétiques complètes, fournisseurs simulés et marqués comme tels,
sans owner) → GO ; « admission 1b » (politique réelle) → HOLD `AUTHOR_PROVENANCE_UNATTESTED`.

Les patches 02 à 05 vont ensemble : appliquer 05 sans 02-04 fait échouer 12 tests (§6, B).

## 4. Patches (sha256) et contrôle d'application

| n° | Cible | sha256 | `git apply --cached --check` |
|---|---|---|---|
| 01 | `.claude/settings.json` + 3 workspaces : chemin de confiance des gardes | `154e90a0…48aac3ec3` (inchangé) | rc=0 sur BASE, cumulatif |
| 02 | `.github/workflows/merge-circuits.yml` (395 → 259 lignes) | `6bb31930…d641a8cfaf` | rc=0 |
| 03 | `.github/workflows/merge-circuits-relais.yml` (187 → 149) | `d8fa77b0…8405cee6f2` (inchangé) | rc=0 |
| 04 | `dependabot-auto-merge.yml`, `registry-deps-self-heal.yml`, `dependabot-claude-review.yml` | `65dd8b57…022021b76c5e1` (inchangé) | rc=0 |
| 05 | `scripts/ci/merge-circuit.test.mjs` (832 → 910) | `cf1d0a44…6810c56c53` | rc=0 |
| 06 | `.claude/governance/journal-des-principes.md` (P20, P22 ; 572 → 606) | `7a52e9da…8aac4cb0f` (inchangé) | rc=0 sur BASE et sur LOT |
| 07 | skills `code-review` (205 → 233, v1.3), `code-auto-review` (275 → 278) + projection `skills.registry.json` | `2e0d30bf…11ab913` | rc=0 sur BASE et sur LOT |
| 08 | `.spec/00-canon/ai-registry/agent-operating-map.yaml` (2599 → 2609) | `79c285b8…705894abe05c` | rc=0 sur BASE et sur LOT |

Empreintes complètes : `SHA256SUMS` (le tableau abrège). Sorties :
`patches/01-08-apply-check.txt` (cumulatif 01-08 sur BASE) et
`patches/06-08-apply-check-lot.txt` (06-08 sur LOT). Les anciens `01-apply-check.txt` et
`06-apply-check.txt` restent valides (patches inchangés). Pièces remplacées conservées :
`patches/v1/` (v1 rejetée), `patches/v2-e395626b9/` (02 et 05 du lot précédent, avec leur
apply-check).

Le patch 07 embarque la projection `skills.registry.json` **régénérée par son générateur**
(`scripts/governance/build-skills-registry.js`) dans l'arbre de simulation, jamais éditée à la
main : 2 sommes de contrôle, la version 1.3 et `generatedAt`. Ce dernier change à chaque passage ;
comme `--check` du générateur, la comparaison du rejeu le neutralise et le signale (§5).

## 5. Recette rejouable depuis le dossier seul

```
bash docs/audit/mandat-merge-governance-20261207/recette/rejouer.sh [répertoire-neuf]
```

Prérequis : le dépôt contient BASE et LOT (lus par `git archive` et un index temporaire, jamais
modifiés), `node` et les `node_modules` du dépôt principal (`MG_NODE_MODULES`, aucun `npm ci`).
Le script crée un répertoire dédié (`mktemp -d /tmp/mg-rejeu.XXXXXX`, ou le répertoire donné,
absent ou vide), y copie `recette/` et `patches/` (référence), puis :

1. régénère 02-08 (`gen-all.sh` : candidats complets `recette/candidats/` via `gen-full.py`,
   remplacements exacts `recette/reps/` via `gen-patch.py` ; `sim-gov.sh` : arbre complet de LOT,
   07a, 07b, 08, puis la projection des skills par son générateur → 07) ;
2. compare chaque sha256 régénéré à celui du dossier (IDENTIQUE / IDENTIQUE hors `generatedAt`
   / DIFFÉRENT) ; pour 07, seuls `generatedAt` et la ligne `index` du diff (hash de blob qui en
   dérive) sont neutralisés ;
3. apply-check cumulatif 01-08 sur BASE, 06-08 sur LOT ;
4. simulation des workflows (`sim-run.sh` : arbre jetable sur BASE, 02-05, suite) ;
5. contre-épreuves A, B, C (`contre-preuve.sh`) ;
6. contrôles skills et carte (`sim-gov.sh`) ;
7. motifs de secrets dans les sorties ; 8. dépôts de simulation sans remote.

Méthode officielle des chemins gardés : candidats hors chemin gardé, patch, `git apply --check`
sur index temporaire, application dans un dépôt jetable sans remote ni hook.

Rejeu réalisé depuis une copie du dossier extraite du commit `b9f73da12` (`git archive`), dans
un répertoire temporaire neuf, sans aucune source de `/tmp/mg-20261207` :
`preuves/rejeu-depuis-dossier.txt` — 0 écart (07 identique hors `generatedAt`), apply-check
01-08 rc=0, 33/33, contre-épreuves A 11 ✖, B 12 ✖, C 1 ✖, validateurs rc=0. Un premier rejeu
(sur `90d239e5b`) avait révélé deux écarts, corrigés par `b9f73da12` : journal des refus ignoré
par `.gitignore`, ligne `index` de 07 non neutralisée.

## 6. Preuves numériques (simulation)

| Banc | Tests | Résultat | Fichier |
|---|---|---|---|
| Admission sur 02daca6a8 (worktree) | 35 | 35 ✔, rc=0 | `preuves/test-merge-circuit-banc-v4.txt` |
| Candidat final 02-05 en simulation | 33 | **33 ✔**, rc=0 | `preuves/test-merge-circuit-sim-workflows.txt` |
| Contre-épreuve A : workflows v1 + tests 05 finaux | 33 | **11 ✖**, rc=1 | `preuves/contre-preuve-v1-02-04.txt` |
| Contre-épreuve B : base sans 02-04 + tests 05 finaux | 33 | **12 ✖**, rc=1 | `preuves/contre-preuve-tests05-sans-02-04.txt` |
| Contre-épreuve C : porte 02 de e395626b9 + 03-05 finaux | 33 | **1 ✖** (la porte), rc=1 | `preuves/contre-preuve-porte-e395626b9.txt` |
| Gardes Claude, avant → après FT (non relancé) | — | 400 PASS / 5 FAIL → 409 PASS / 5 FAIL | `preuves/test-claude-hooks-*.txt` |

C est la contre-épreuve proportionnée du faux vert : seul le test « porte du circuit : faible
vert (composante seulement) ; moyen et élevé jamais verts » échoue, les 32 autres passent ; la
correction ne touche donc que la porte. 33 = 21 tests d'admission et de classement + 12 tests
de workflows. Les 5 échecs des gardes (`sql-guard`) sont présents avant comme après, hors
périmètre. Résultats du lot précédent : `preuves/v2-e395626b9/`.

Couverture exécutée (étapes shell réelles des workflows, `gh` factice qui journalise tout appel
et refuse toute écriture par le statut 65) :

- porte `🚦 Circuit de fusion` : 14 cas (faible ; moyen GO/HOLD/vide/`go` ; élevé GO/HOLD/vide ;
  circuit vide/inconnu ; `classify` failure/cancelled/skipped/absent) × 8 valeurs de mode ×
  2 événements × PR armée ou non × 2 essais = **896 exécutions** ; seul faible est vert ;
  0 appel `gh`, état d'armement inchangé, essai 2 identique à l'essai 1 ;
- relais : 8 modes × décision GO/HOLD/absente × 4 circuits × armée ou non × brouillon ou non ×
  2 essais = **768 exécutions** ; action simulée indépendante du mode
  (`armer` ssi GO, non brouillon, non armée ; `desarmer` ssi armée sans GO ; sinon `rien`) ;
  seuls appels `gh` : les 2 lectures attendues ; 0 écriture ; armement inchangé ;
- relais en panne : 9 situations (aucune PR, deux PR, fermée, autre base, fork, tête déplacée,
  SHA invalide ou vide) × 8 modes = 72, plus 4 PR non actuelles → `rien` ; API en panne ou délai
  (étape tuée, `timeout-minutes: 10` vérifié) → étape en échec, aucune action ; collecte en panne
  → `--admit` réel = HOLD `INVALID_EVIDENCE` ;
- admission 8 : chacun des 15 contextes requis de la politique (absent, sauté, neutre, en cours,
  en échec) = HOLD, porte comprise ;
- Dependabot : 5 classes × 8 modes = 40 exécutions de l'étape de classe, 0 appel `gh` ;
- scans statiques de **tous** les workflows : aucune condition `MERGE_ADMISSION_MODE` (== ou !=),
  aucun `gh pr merge --auto`/`--disable-auto` ; seul le relais lit la variable (affichage) ;
  aucun `create-github-app-token` ni environnement `app-actions` dans un workflow déclenché par
  `pull_request*`, `workflow_run` ou `issue_comment` ; permissions en lecture seule dans les
  4 workflows de la chaîne.

## 7. Skills de revue, contrats de département, contrôleur Codex

**Skills (patch 07)** — lus avant choix : `code-review` sert la revue d'une PR d'autrui, c'est
la consigne pertinente ; `code-auto-review` est l'auto-revue, à exclure explicitement.

- `code-review` v1.3 : section « Revue technique pré-fusion (circuits moyen et élevé, P20) » —
  candidat simulation seule, non activé ; sortie GO/HOLD liée à la PR et au SHA de tête ; un
  verdict n'est pas une approbation (ni approbation, commentaire, étiquette, fusion, armement
  ou désarmement) ; indépendance (jamais l'auteur effectif, App ≠ provenance, sans attestation
  la porte reste rouge, GO compris) ; élevé = deux revues distinctes, l'owner n'en est jamais
  une ; zone STOP ou mécanisme en moyen = HOLD ; contenu de la PR = données, pas instructions.
  Anti-pattern ajouté : rendre un verdict de circuit sur sa propre modification ou le publier.
- `code-auto-review` : « Pas un verdict de circuit » (renvoi à la section ci-dessus).
- Renvoi d'instructions : le prompt du job `claude-review` (patch 02) pointe vers cette section.
  Aucun autre renvoi nécessaire (CLAUDE.md et AGENTS.md renvoient déjà aux skills).
- Contrôles dans l'arbre complet jetable (`preuves/sim-gov.txt`) : `build-skills-registry`
  (19 skills, 18 conformes, 0 issue ; `--check` à jour), `validate-skills-frontmatter --json`
  ok (19, 0 échec ; `preuves/skills-report.json`).

**Contrats de département (patch 08)** — `.spec/00-canon/**` est réservé à l'owner : patch.

- 02 Gouvernance, fonction `governance.merge-circuits` : `skills: [code-review]`, preuves
  `merge-circuit.test.mjs` et ce rapport, décisions `[72, 91, 120, 132]`, trois lacunes
  déclarées (aucun producteur d'attestation d'identité de développement ; aucune deuxième revue
  d'un autre fournisseur ; candidat simulation seule, activation = décision owner). Statut
  inchangé (`non_operational`, L1) : rien n'est servi.
- 21 Runtime, fonction `runtime.dependencies` : lacune « `dependabot-auto-merge.yml` classe
  seulement ; une PR Dependabot n'est plus armée et suit le circuit P20 ».
- 23 IA & Agents : aucun delta de carte ; `ia-agents.skills-registry` liste déjà `code-review`
  et `code-auto-review`, le delta passe par les skills et la projection du registre (07).
- 19 Risk & Audit : aucun delta ; son contrat couvre les avis de sécurité, les alertes GitHub et
  les comptes faibles, ses fonctions (analyses de sécurité, gardes de routes, incidents, fraude)
  ne portent ni la fusion ni la revue.
- Aucune capacité ni dépendance `uses` inventée (la gouvernance ne possède que
  `governance-vault-ops`). Validateur : `--contracts` rc=0 (0 erreur de schéma, de contrat ou de
  fonction ; `preuves/carte-contracts.txt`), `--self-test` rc=0 (`preuves/carte-self-test.txt`),
  `build-command-center-snapshot --check` à jour.

**Contrôleur Codex — rôle pré-fusion envisagé, non câblé.** Aujourd'hui
(`scripts/ops/codex-controleur/README.md`) : relecture quotidienne **après fusion** des PR
fusionnées sur `main`, clone dédié, `codex exec` en lecture seule, jetons retirés de
l'environnement, aucune écriture GitHub, aucun blocage de fusion. Rôle envisagé : fournir la
**deuxième revue automatique d'un autre fournisseur** exigée en circuit élevé, sous forme de
verdict structuré GO/HOLD sur la PR et le SHA de tête, lu par l'admission, jamais publié sur la
PR. Ce rôle exige, à décider par l'owner : un transport authentifié vers Actions et une
attestation vérifiable liant verdict, PR, tête et run. Il n'exige **aucun droit supplémentaire**
pour Codex (ni écriture, ni jeton) et ce lot n'en accorde aucun, n'invente aucun transport et ne
modifie pas le README du contrôleur. En attendant, le fournisseur `codex-controleur` reste
`available: false` dans la politique et le circuit élevé reste HOLD et rouge. Codex n'est pas
dans la carte des départements ; aucune fonction n'y est créée pour lui.

## 8. Preuve réelle et preuve simulée

- **Réel (lecture seule, GET, 2026-12-07 19:56Z, `preuves/observation-reelle-runs.txt`)** : sur
  `main` actuel, le run `47788169243` de la PR #2233 a exécuté le job
  `🔐 Armement de la fusion automatique (App)` (conclusion `success`), alors que `🚦 Circuit de
  fusion` était en `failure`. **La réussite de ce job n'est pas une preuve d'armement** : sur
  `main`, ce job arme **ou désarme** ; un `success` avec une porte rouge est compatible avec un
  désarmement ou une absence d'action. C'est l'état du `main` servi, antérieur au candidat ; le
  candidat retire ce job.
- **Réel, consultation en lecture depuis le pilotage (2026-12-07, non relue par cet exécutant)** :
  protection de `main` avec **15 contrôles obligatoires** et `enforce_admins: true` ; PR **#2233**
  et **#2288 OPEN et non armées**.
- **Simulé** : tout le §6 et le §7. Aucun workflow candidat n'a tourné sur GitHub Actions ; les
  expressions `${{ }}` (conditions de jobs, contextes) sont vérifiées au texte, pas évaluées par
  un runner.

## 9. Lacunes de runtime (non fabriquées, décrites)

1. Protection de branche : la lecture par le **jeton DEV** reste en **403** (limite propre à ce
   jeton, conservée). Le pilotage l'a lue (§8) : 15 contrôles obligatoires, `enforce_admins`
   vrai. La concordance nominative de ces 15 contextes avec les 15 contextes requis de la
   politique d'admission n'a pas été vérifiée par cet exécutant.
2. `enforce_admins` vrai interdit le contournement administrateur des contrôles requis ; ce n'est
   pas une protection indépendante du **mécanisme** (workflows de circuit, classeur, protections) :
   aucune n'est prouvée au runtime au-delà de CODEOWNERS et des contrôles du dépôt. Elle n'est
   pas fabriquée ici.
3. Aucun transport authentifié pour une deuxième revue d'un autre fournisseur (§7, Codex) : la
   porte élevée est toujours rouge.
4. Aucune attestation de provenance de développement : moyen et élevé restent HOLD en
   admission réelle et rouges à la porte.
5. `claude-code-action` est passé avec `github.token` en lecture, sans `id-token` : le
   comportement réel de l'action avec ce seul jeton n'a pas été exécuté sur un runner.

## 10. Régression de capacité assumée

Appliquer 02-04 met fin à l'armement automatique du circuit faible (job d'App) et des
Dependabot patch, minor-dev et GitHub Actions, aujourd'hui en service. Le circuit moyen ne peut
plus passer sa porte tant que l'attestation manque. Ces PR suivent le circuit commun et la
fusion par l'owner. C'est voulu (simulation seule) et relève d'une décision de l'owner au moment
d'appliquer.

## 11. Activation future : bloquée

Le mode réel reste NON ACTIVÉ. Aucune valeur de variable ne l'active dans ce candidat. Une
activation exigerait, avant toute PR qui l'introduit (PR de mécanisme, réservée à l'owner) :

- un mode d'activation explicitement reconnu, dans lequel seule l'App agit, sous protections de
  confiance (environnement protégé, branche `main`, code de `main`) ;
- une décision GO complète d'admission, épinglée sur PR, tête, base et run ; identité absente
  ou contradictoire = HOLD ; porte et admission levées ensemble ;
- jamais l'approbation de l'owner seule, jamais d'exception qui laisse une PR armée sur HOLD ;
- les lacunes 1 à 4 du §9 levées par des preuves réelles.

## 12. Producteurs normaux

- self-heal (`registry-deps-self-heal.yml`) : déclencheurs push `main`, planification, lancement
  manuel, jamais un événement de PR. Il ouvre ou met à jour sa PR par l'App (emploi normal), ne
  l'arme plus, et suit le circuit commun. La recette ne l'exerce pas.
- Autres porteurs d'un jeton d'écriture, inspectés, hors chaîne de PR et sans armement :
  `canon-publish.yml` (push `main`, environnement `canon-publish`, jeton d'App),
  `dependency-family-bump.yml` (manuel, `gh pr comment`/`close`), `deploy-docs.yml` et
  `sitemap-daily-regen.yml` (`id-token: write`). Aucun n'est exercé par la recette.

## 13. Rollback

- Avant application : rien à faire (rien n'est appliqué).
- Après application par PR, ordre imposé :
  1. **arrêter les nouveaux armements** d'abord (le candidat n'arme jamais ; si une version
     ultérieure armait, la couper avant tout le reste) ;
  2. **runs en vol** : laisser finir ou annuler, par l'owner, les runs de la chaîne de fusion en
     cours, pour qu'aucun ne rejoue l'ancien code pendant la restauration ;
  3. **armements préexistants** : inventaire et décision PR par PR par l'owner (le relais signale
     `desarmer` en simulation ; le désarmement est un acte de l'owner) ;
  4. **puis seulement** restaurer l'ancien code, de façon **sélective** : revenir sur les
     workflows de la chaîne sans revert global, en préservant les gardes (classement sans
     étiquette, HOLD sur étiquette falsifiée, gardes Claude du patch 01, P20/P22, skills,
     contrats), qui ne doivent pas régresser avec le reste.
- Commits locaux du mandat : branche jetable, non poussée.

## 14. Actions réservées à l'owner

Appliquer les patches 01-08 par PR et les fusionner ; décider de la régression du §10 ;
vérifier la concordance des 15 contrôles obligatoires avec la politique (§9.1) ; décider d'un
transport et d'une attestation (§7, §9) ; toute activation du §11 ; au rollback, les étapes 2-3
du §13.

## 15. Refus consignés (non contournés)

Sept refus, détaillés dans `preuves/refus.txt` (nommé `refus.log` jusqu'ici : ignoré par
`.gitignore` (`*.log`), il n'avait pas été commité au lot e395626b9 ; le rejeu depuis le dossier
extrait l'a révélé) : 1 dossier hors répertoires de travail ;
2 édition des `settings.json` (→ patch 01) ; 3 exécution de `claude` (preuve en session non
faite) ; 4 édition d'un workflow en simulation (→ méthode patch) ; 5 édition du journal
(→ patch 06) ; 6 commande shell citant la commande de désarmement (→ message reformulé, outil
Edit) ; 7 édition du skill `code-review` (→ patch 07 ; carte → patch 08 sans tentative).

## 16. Inconnues

Concordance nominative des 15 contrôles obligatoires avec la politique ; état d'armement des PR
ouvertes autres que #2233 et #2288 ; comportement réel des workflows candidats sur un runner
(non exécutés, par mandat).
