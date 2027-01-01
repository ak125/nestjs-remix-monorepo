---
type: rules-document
status: canon
scope: engineering
updated: 2027-01-01
related_adrs:
  - ADR-123
  - ADR-121
  - ADR-120
  - ADR-053
  - ADR-058
  - ADR-020
  - ADR-016
  - ADR-021
related_incidents:
  - INC-2026-005
related_rules:
  - rules-engineering-quality
  - rules-deployment-workflow
  - rules-governance-process
  - rules-technical
  - rules-vault
---

# Rules — Engineering Definition of Done (DoD1-DoD9)

> **Source de vérité** — règles canon de "fini" au 2026-05-19
> **Version** : 1.6.0 (DoD2 amendée par [[ADR-120-dod2-preuve-de-revue-liee-au-sha|ADR-120]], 2026-10-31, par [[ADR-121-mandat-revue-decision-fusion-actes-distincts|ADR-121]], 2026-11-01, puis complétée par [[ADR-123-fusion-automatique-conditionnelle-perimetre-adopte|ADR-123]], 2026-11-07, puis DoD5 corrigée à son déplacement dans le monorepo, décision 139, 2026-11-17, puis précisée par P58 le 2026-12-30, puis DoD2 alignée sur P20 le 2027-01-01 : fusion exécutée par le seul pilote général désigné, sur l'accord du propriétaire) | **Status** : CANON
> **Taxonomie** : DoD = Definition of Done — invariants qui définissent ce que "MERGED" exige. S'applique APRÈS Q1-Q4 (qualité initiale) et AVANT acceptance opérationnelle (état `MERGED` puis `OBSERVED` puis `CLOSED` per state-machine ADR-053).
>
> Le bricolage Q1 est interdit *avant* le code. La dette DoD est interdite *au moment du merge*. Une PR qui passe Q sans respecter DoD pousse de la dette en prod.

---

## DoD1 — Tests verts (par construction, pas par chance)

**OBLIGATOIRE** : CI verte sur la dernière révision avant merge. Aucun test flaky toléré. Coverage non-régressé sur les fichiers modifiés.

### Test de discrimination

1. **Tous les jobs CI requis** sont verts sur le HEAD final (pas un job précédent rebasé loin).
2. **Aucun `.only()`, `.skip()`, `it.skip`, `xdescribe`** dans les fichiers modifiés (sauf si commenté avec lien issue + TODO daté).
3. **Aucun `@ts-ignore`, `@ts-expect-error`, `eslint-disable`** ajouté sans commentaire indiquant l'invariant et un TODO daté.
4. **Coverage** : si la PR ajoute du code testable, le coverage du fichier n'a pas régressé (mesure : diff coverage report).

### Anti-patterns bloquants

- Re-run d'un job CI jusqu'à ce qu'il passe (= flaky non investigué).
- `npm test -- --testPathIgnorePatterns="<file>"` ajouté pour faire passer le merge.
- Test commenté avec `// FIXME` sans lien issue.
- Snapshot mis à jour sans audit du diff (`--updateSnapshot` aveugle).

### Evidence requise

Dans la description PR :

```text
- [x] CI green: <lien dernier run>
- [x] Aucun .only/.skip ajouté
- [x] Aucun @ts-ignore non motivé
- [x] Coverage diff: +0.X% / -0.X% sur fichiers touchés
```

**Raison** : un test flaky merge est un incident futur certain. Un `@ts-ignore` non motivé est un type-safety hole permanent. Chaque skip silencieux érode la confiance en CI.

---

## DoD2 — Ownership explicite et revue prouvée sur la tête

> Amendée par [[ADR-120-dod2-preuve-de-revue-liee-au-sha|ADR-120]] (v1.1.0) : une preuve de revue liée au SHA de tête remplace l'approbation humaine GitHub.
> Amendée par [[ADR-121-mandat-revue-decision-fusion-actes-distincts|ADR-121]] (v1.2.0) : point 6, la fusion appartient à l'owner et l'exception AP-self-merge est retirée.
> Complétée par [[ADR-123-fusion-automatique-conditionnelle-perimetre-adopte|ADR-123]] (v1.3.0) : énoncé, point 6 et anti-pattern associé, exécution automatique de la fusion dans un périmètre explicitement adopté puis activé ; hors de ce périmètre, rien ne change.
> Alignée sur P20 du journal des principes (v1.6.0) : énoncé, point 6 et anti-pattern associé, parmi les agents, seul le pilote général désigné par le propriétaire peut exécuter la fusion que celui-ci a décidée, aux conditions de P20. Cette révision n'adopte et n'active aucun périmètre ADR-123.

**OBLIGATOIRE** : la PR a un `assignee` humain, l'owner responsable, ET un enregistrement de revue sur son SHA de tête. Le domaine de chaque chemin modifié a un owner identifié dans l'overlay L2 `ownership.yaml`. La décision de fusion reste humaine ; son exécution est humaine, ou confiée au seul pilote général désigné par le propriétaire, sur son accord explicite et aux conditions de P20 du journal des principes, sauf exécution automatique dans un périmètre explicitement adopté puis activé selon ADR-123. Cette révision n'adopte et n'active aucun périmètre ADR-123 ; pour le circuit P20, aucune fusion automatique ni mise en file n'est autorisée. DoD2 satisfaite ne vaut ni fusion, ni publication, ni autorisation de mutation PROD.

### Test de discrimination

1. **Assignee non vide** sur la PR GitHub.
2. **Enregistrement de revue** dans le corps de la PR, ou dans un commentaire qu'il cite, qui nomme le SHA de tête (40 caractères) et la base, la procédure et qui l'a exécutée, le périmètre lu, chaque constat avec son sort (corrigé : commit et test de non-régression ; réfuté : preuve citée ; reporté : motif et suivi), les preuves exécutées ou reprises (avec la raison) et les limites. Une approbation GitHub n'est ni exigée ni suffisante.
3. **Niveau selon le risque** (le fichier le plus risqué du diff décide) :
   - **A** — documentation, prose, données d'audit, projections générées ; aucun code exécuté : auto-review par l'auteur ;
   - **B** — code, tests, scripts, configuration, CI ou gardes, hors zones STOP : A, plus une revue indépendante automatisée sur un SHA figé (session ou agent distinct de l'auteur, sans son contexte, qui n'écrit pas sur la branche pendant la revue) ;
   - **C** — zones STOP (paiement, prix et stock servis, panier et commande, RLS, opération destructive en base ou migration irréversible, SEO indexé, déploiement PROD) : B, plus l'accord nominatif de l'owner du domaine, consigné sur la PR et nommant le SHA revu, avant la fusion.
4. **Preuve à jour** : un push qui change la tête rend l'enregistrement périmé. Il n'est reporté que par un nouvel enregistrement qui nomme la nouvelle tête et montre un diff attribuable identique (diff contre la merge-base, hors projections régénérées par leur script officiel) ; sinon la partie modifiée est revue au niveau qu'elle exige.
5. **Domain ownership** : le ou les chemins modifiés correspondent à un domaine D1..D15 avec owner non `__unassigned__` dans Layer 2 overlay `ownership.yaml`.
6. **Fusion décidée par l'owner** (ADR-121 D4-D5, P20). Parmi les agents, seul le pilote général désigné par l'owner lance une commande de fusion, sur l'accord explicite de l'owner pour cette PR et sa tête exacte, aux conditions de P20 du journal des principes et sans délégation. Aucun agent n'active d'auto-fusion, quel que soit le compte sous lequel il agit. Tout autre agent, ou le pilote sans cet accord, remet à l'owner le numéro de PR, le SHA de tête et la commande épinglée sur ce SHA. La trace de fusion distingue le décideur humain, le SHA fusionné et le compte technique qui exécute. Aucune exception de self-merge n'existe : une fusion d'urgence sans la revue exigée demanderait un ADR qui en définit le déclencheur, l'acteur, la trace et la revue a posteriori. DoD2 satisfaite est une condition de la fusion, pas son autorisation (ADR-121 D3). Dans un périmètre explicitement adopté puis activé selon ADR-123, l'exécution de la fusion peut être automatique, aux conditions d'ADR-123 D2 à D6 : DoD2 reste une condition de cette fusion, son enregistrement nomme la tête fusionnée, et le niveau C garde l'accord nominatif de l'owner avant la fusion. L'absence d'exception de self-merge vaut aussi dans ce périmètre. Le mécanisme, le compte qui exécute et l'acte qui l'arme sont ceux que fixe le périmètre activé. Tant qu'aucun périmètre n'est adopté puis activé, le présent point s'applique sans exception.

### Anti-patterns bloquants

- PR sans assignee fusionnée.
- DoD2 cochée sans enregistrement de revue, ou avec un enregistrement qui nomme un autre SHA que la tête fusionnée.
- Constat confirmé du diff (correction, sécurité, contrat) ni corrigé ni réfuté.
- PASS déclaré, score de confiance ou case cochée à la place des constats et des preuves.
- Revue dite indépendante faite dans la session de l'auteur, ou par un relecteur qui écrit sur la branche pendant la revue.
- Identité GitHub, bot, label ou approbation créés pour satisfaire DoD2.
- Zone STOP fusionnée sans accord nominatif nommant le SHA revu.
- Fusion lancée par un agent autre que le pilote général désigné, ou par lui sans l'accord exigé par P20, sous quelque compte que ce soit (ADR-121 D4).
- Auto-fusion activée ou mise en file par un agent, sous quelque compte que ce soit ; fusion automatique exécutée hors d'un périmètre adopté puis activé selon ADR-123.
- Modification d'un fichier `D{N}` avec `owners: [__unassigned__]` sans en profiter pour assigner.

### Evidence requise

```text
- [x] Assignee: @<github-user>
- [x] Domain ownership confirmed in ownership.yaml: <domain> → <owner>
- [x] Revue niveau <A|B|C> — tête <sha40>, base <sha40>
      procédure : <auto-review | revue indépendante | revue humaine>, par <session, agent ou compte>
      constats : <n> corrigés (commit, test), <n> réfutés (preuve), <n> reportés (motif, suivi)
      preuves : <commandes et résultats> ; reprises : <preuve, entrées inchangées>
      limites : <non couvert>
- [x] Accord nominatif (niveau C) : @<owner>, sur <sha40>, <lien>
```

**Raison** : sans owner explicite, la dette devient orpheline. 538 ownership gaps détectés Layer 2 (PR-7a observatory) sont la conséquence directe de DoD2 négligence. L'approbation humaine GitHub exigée par la v1.0.0 ne pouvait venir ni d'un agent (bot, non compté) ni de l'auteur d'une PR ouverte sous le compte de l'owner ; l'obtenir de l'owner sur chaque PR d'agent recréait la revue technique humaine qu'il a remplacée (ADR-120). Une revue n'est une preuve que si elle nomme le code qu'elle a lu et ce qu'elle a trouvé.

---

## DoD3 — Rollback défini (avant d'appuyer sur merge)

**OBLIGATOIRE** : la PR documente comment annuler le changement si quelque chose tourne mal en prod. Pas "on verra".

### Test de discrimination

1. **Plan de rollback écrit** dans la description PR (revert PR, hotfix, feature flag flip, migration down).
2. **Reversibility classée** : `instant` (revert PR + redeploy), `staged` (revert + data backfill), `forward-only` (rollback impossible, hotfix uniquement).
3. **Pour migrations Supabase** : DOWN migration présente OU justification écrite si forward-only.
4. **Pour deploys** : tag promote précédent identifié (cf. `rules-deployment-workflow` D4) pour rollback PROD.

### Anti-patterns bloquants

- "Si ça pète on revert" sans avoir vérifié que le revert compile (incompatible avec migration forward-only).
- Migration DDL sans DOWN ni justification.
- Feature shippée derrière un flag absent du runtime (DoD3 ↔ DoD4 couplé).

### Evidence requise

```text
- [x] Rollback plan: <revert PR / hotfix / flag flip>
- [x] Reversibility: instant / staged / forward-only
- [x] Si forward-only: justification écrite et acceptée par reviewer DoD2
```

**Raison** : incident `INC-2026-005` (palliatif timeout vehicle page → 30 500 URLs en 5xx pendant 6 semaines) a duré 6 semaines parce que personne n'avait écrit le rollback au moment du merge. Le coût d'écrire le plan AVANT merge < 1 minute. Le coût d'improviser pendant l'incident = 6 semaines.

---

## DoD4 — Observabilité présente (signal sortant sur changement runtime)

**OBLIGATOIRE** : tout code runtime nouveau ou modifié émet un signal observable (log structuré, metric, event log). Pas de boîte noire.

### Test de discrimination

1. **Logs structurés** : Nest `Logger` ou équivalent, level approprié (error/warn/info), context nommé.
2. **Metrics** : si endpoint nouveau ou modifié, latency p50/p95/p99 trackée (cf. perf-gates.yml).
3. **Event log applicatif** : pour les flows business (auth, payment, order, indexation), row dans `__seo_event_log` ou `__governance_event_log` ou table équivalente domaine.
4. **Pas de canary externe** quand observabilité interne existe (per `feedback_no_external_canary_when_internal_observability_exists` (MEMORY)).

### Anti-patterns bloquants

- `console.log` en production code.
- `try { ... } catch { /* silent */ }` sans logger.error.
- Nouveau service NestJS sans Logger constructor inject.
- Métrique inventée hors stack (Datadog ad hoc) alors que `__seo_event_log` ou Sentry existent.

### Evidence requise

```text
- [x] Logger ajouté dans <service.ts>
- [x] Event log row écrite dans <table> sur <action>
- [x] Sentry breadcrumb / metric trackée (si applicable)
- [x] Pas de console.log laissé
```

**Raison** : sans observabilité, l'incident T+1 est invisible jusqu'à ce que GSC affiche -40% impressions. Cf. incident 2026-04-22 sitemap stale (3 semaines de cécité avant détection). La cécité est un choix DoD4.

---

## DoD5 — Drift zéro (schema DB stable au moment du merge)

**OBLIGATOIRE** : aucune migration en attente hors attentes héritées prouvées (test 3), aucun drift entre schema canon (`audit/registry/db.json`) et état Supabase live, aucun contrat de type cassé.

Seule une partie de cette exigence est mesurée. Les tests 1 à 4 nomment les contrôles qui tournent ; « Non mesuré » nomme ce qu'aucun contrôle ne vérifie. La case DoD5 se coche sur les tests 1 à 4, et la preuve porte les mentions de « Non mesuré ».

### Test de discrimination

1. **Job « Registry freshness (warn-only, Phase 1) » vert** sur la PR (`registry-fresh.yml`). Il vérifie, sans lire la base, que les six projections committées du registre (`files.json`, `runtime.json`, `deps.json`, `db.json`, `rpc.json`, `canonical.json`) sont identiques à leur reconstruction depuis le dépôt, que l'overlay L2 est valide et que les invariants I1 à I6 tiennent. Le job est `continue-on-error: true` : le run du workflow conclut `success` même quand le job échoue ; lire la conclusion du job. Si le filtre `paths` ne déclenche pas le workflow, le test est N/A et la preuve le dit.
2. **Migrations atomiques** : si DDL, fichier unique sous `backend/supabase/migrations/YYYYMMDD_*.sql`, pas de migration manuelle hors pipeline. Sur la PR, le job « 🗄️ Migration Safety » de `ci.yml` passe squawk puis `apply-supabase-migration.py --lint-markers` sur les fichiers SQL ajoutés ou modifiés. L'application passe par `apply-supabase-migrations.yml`, lancé à la main avec la confirmation `APPLY`.
3. **Registre des migrations et périmètre de la PR**. Citer le dernier relevé de `migration-ledger-freshness.yml` sur la base `main` de la PR (quotidien à 04:30 UTC ou manuel). Il compare `infra.schema_migrations` aux fichiers de `main`. Lire la ligne `Summary` et les détails du run. Exiger zéro `drift`, `orphan`, `applying` et `failed` dans tous les cas. Un relevé manquant, incomplet ou périmé ne vaut pas preuve. Vérifier le diff dans tous les cas. Une migration appliquée que la PR modifie, renomme ou retire créerait une dérive ou une entrée orpheline et bloque DoD5.

   - **Zéro `pending`**. Appliquer le test 2 et déclarer les nouvelles migrations de la PR. Le relevé de `main` ne les mesure pas encore. À la fusion, elles seront en attente jusqu'à leur application.
   - **Au moins un `pending`**. Les attentes restent bloquantes sauf si la revue établit les trois points suivants.
     1. Toutes les attentes sont identifiées sur la base exacte. Joindre la liste ou un lien vers le détail et rapprocher son effectif du compteur.
     2. Le répertoire des migrations est identique sur les deux SHA. Comparer les identifiants d'arbre avec `git rev-parse "${BASE}:backend/supabase/migrations" "${HEAD_PR}:backend/supabase/migrations"`. Exiger deux arbres existants et identiques. Ajout, modification, renommage ou retrait interdisent cette qualification, même à nombre constant.
     3. La PR ne change ni le schéma ni le contrôle du registre et ne dépend d'aucune migration en attente. Justifier ce point par le diff. Au moindre doute, laisser DoD5 ouvert.

   Le contrôle quotidien garde son seuil de 30 jours (`--status --no-bootstrap --max-pending-age-days 30`). Signaler toute alerte d'âge. Seul un échec dû exclusivement à l'âge des attentes héritées peut être dissocié de la PR. Le test 4 doit réussir. Refaire la vérification si la base, la tête ou le relevé change. La case atteste la revue de ces preuves. Le contrôle de checklist ne fait pas cette comparaison.
4. **Objets déclarés présents en base** : le même workflow exécute `check-ledger-catalog-ratchet.py --verify`. Un objet (relation, fonction, type, valeur d'enum) déclaré par une migration `applied` existe dans le catalogue, par nom, dans n'importe quel schéma, aux absences près de `audit/baselines/ledger-catalog-baseline.json` ; citer le run et sa ligne de résultat.

### Non mesuré

Aucun contrôle ne vérifie les points suivants. Ils restent exigés ; la preuve les déclare comme tels, sans les présenter comme mesurés.

- **`audit/registry/db.json` contre la base live** : `db.json` est produit par un scan hors ligne des migrations et de `audit/db-usage-map.json` (`scripts/registry/build-db-registry.js`). Ni `registry-fresh.yml` ni `--verify` ne le comparent à la base.
- **Objets créés en base hors migration, colonnes** : `--verify` part des objets déclarés par les migrations appliquées. Il ne voit ni un objet créé à la console, ni une colonne ajoutée, modifiée ou supprimée.
- **Types regénérés** : si le schéma change, `@repo/database-types` est regénéré et commité. Aucun contrôle ne le vérifie : le script `generate:types` du paquet affiche la commande à lancer à la main.
- **Liste des migrations de Supabase** (`mcp__supabase__list_migrations`) : aucun contrôle ne la compare à git. Le registre mesuré est `infra.schema_migrations` (test 3).
- **Nom et unicité d'un fichier de migration** : le moteur ignore, avec un avertissement et sans échec, un fichier dont le nom ne suit pas `YYYYMMDD_nom.sql` ou `YYYYMMDDHHMMSS_nom.sql`. Il identifie une migration par son nom complet : deux fichiers de même préfixe de date sont acceptés.
- **Audit d'usage avant un `DROP COLUMN`** : squawk lit le SQL de la migration, pas le code applicatif.

### Anti-patterns bloquants

- Migration appliquée en prod via console Supabase sans fichier git.
- `DROP COLUMN` sans audit usage applicatif préalable (Q3 violation rétro).
- Type `any` dans `@repo/database-types` au lieu de regénérer.
- 2 migrations même timestamp (collision).

### Evidence requise

```text
- [x] Registry freshness (job) : green, ou N/A (workflow non déclenché)
- [x] Migrations: <list of files added> ou "none" ; Migration Safety : green
- [x] Migration ledger --status : <run et SHA de base>, <nombre> pending, 0 drift, 0 orphan, 0 applying, 0 failed
- Si pending : <liste et alertes>, <SHA de tête>, <deux arbres>, <justification de l’indépendance de la PR>
- [x] Ledger ↔ catalogue --verify : <run>, <ligne de résultat>
- [x] Types regenerated: yes / no / N/A (déclaratif, non mesuré)
- [x] comparaison db.json / base live : non mesurée
```

**Raison** : chaque drift L1 ↔ live = un crash futur sur deploy frais ou rebuild canonical. Le drift se compose silencieusement. Cf. ADR-058 V4 invariant : `live = canonical = git`. De cet invariant, la CI mesure `canonical = git` (test 1) et, côté base, le registre des migrations et l'existence des objets déclarés (tests 3 et 4).

---

## DoD6 — Docs à jour (pas de comportement non documenté)

**OBLIGATOIRE** : si le comportement runtime, l'API, ou un contrat change, la doc associée change dans le même PR.

### Test de discrimination

1. **README backend/frontend** modifié si surface publique change.
2. **ADR ouvert** si décision archi (cf. AP-decision-without-adr).
3. **CLAUDE.md ou .claude/rules/** modifié si convention de travail change.
4. **PR body** explique le "pourquoi" du changement (pas seulement le "quoi" — diff suffit pour le quoi).
5. **JSDoc/TSDoc** sur API publique nouvelle.

### Anti-patterns bloquants

- Refactor majeur sans note pour le prochain reader.
- ENV var nouvelle absente de `.env.example`.
- Endpoint API nouveau sans annotation Swagger/OpenAPI si stack le supporte.
- "Voir code" comme seule documentation d'un comportement non-trivial.

### Evidence requise

```text
- [x] Docs updated: <list of files> ou "no doc change needed because <reason>"
- [x] .env.example: updated if ENV var added
- [x] PR body explains the "why"
```

**Raison** : le code dit "quoi", la doc dit "pourquoi". Sans le pourquoi, le prochain reader (humain ou agent) bricole par méconnaissance. Cf. INC-2026-005 cascadée à 6 semaines parce que le palliatif timeout n'avait pas d'ADR.

---

## DoD7 — Monitoring post-merge armé (qui-watch-quoi-quand)

**OBLIGATOIRE** : avant merge, identifier qui surveille quel signal pendant combien de temps après deploy.

### Test de discrimination

1. **Owner watch nommé** : `@<github-user>` qui regarde les dashboards/alertes pour T+0 à T+48h.
2. **Signaux watchés listés** : URLs Grafana, Sentry queries, GSC impressions, conversions, etc.
3. **Window définie** : durée d'observation explicite (T+1h, T+24h, T+48h, T+7j selon risque).
4. **Critère d'abort** : sous quel signal le rollback (DoD3) est déclenché.

### Anti-patterns bloquants

- "On verra si ça pète" (= pas de monitoring).
- Owner = "l'équipe" (= personne).
- Window indéfinie ("on watch un peu") = abandon en 2h.
- Critère d'abort flou ("si c'est moche on revert").

### Evidence requise

```text
- [x] Watcher: @<user>
- [x] Dashboards/alerts: <links>
- [x] Window: T+<duration>
- [x] Abort criteria: <specific threshold>
```

**Raison** : un merge sans monitoring est un fire-and-forget. La détection devient réactive (utilisateur ou GSC nous prévient) au lieu de proactive. Pour les `work_type: runtime-critical` ou `seo-runtime`, DoD7 est non-négociable.

---

## DoD8 — No TODO unresolved (TODO légitime = lien issue)

**OBLIGATOIRE** : tout `// TODO`, `// FIXME`, `// HACK`, `// XXX` ajouté dans la PR est lié à une issue/ticket GitHub OU est explicitement temporaire avec date d'expiration < 30 jours.

### Test de discrimination

1. **Pattern accepté** : `// TODO(<owner>, YYYY-MM-DD): description + issue link` OR `// TODO: tracked in #<issue-number>`.
2. **Pattern rejeté** : `// TODO: faire ça plus tard` (= dette anonyme).
3. **TODOs anciens** (>30j) non liés à une issue sont migrés ou supprimés dans la même PR si le fichier est touché (boy-scout rule).

### Anti-patterns bloquants

- `// TODO` orphelin ajouté.
- `// FIXME: c'est cassé mais ça compile` sans suite.
- TODO listant 5 idées à creuser sans owner.

### Evidence requise

```text
- [x] TODOs added: <count> · all linked to issues #<...> or dated < 30j
- [x] TODOs touched in modified files: <kept / migrated / removed>
```

**Raison** : un TODO non tracké est de la dette parfaite — invisible aux dashboards, illisible aux nouveaux contributeurs. Cf. CLAUDE.md backend `rules-engineering-quality` Q1.

---

## DoD9 — No silent skip (test/feature/migration explicitement gated)

**OBLIGATOIRE** : aucun mécanisme caché qui désactive du comportement attendu sans audit trail.

### Test de discrimination

1. **Tests skip** : `.skip()` accompagné de commentaire + issue.
2. **Feature flag** : si `if (process.env.SKIP_X)` ou équivalent, documenté dans `.env.example` et lié à un rollout plan.
3. **Migration skip** : aucun fichier migration ignoré silencieusement par script wrapper.
4. **Validation bypass** : `try { schema.parse() } catch { return defaultValue }` = silent failure interdit (cf. AP-silent-validation-bypass).

### Anti-patterns bloquants

- `if (NODE_ENV === 'test') return;` dans code prod sans justification.
- `catch (e) { /* probably fine */ }`.
- Migration `--dry-run` mergée en prod sans avoir été appliquée.
- Toggle hardcodé `const ENABLE_X = false;` sans plan de retrait.

### Evidence requise

```text
- [x] No silent test skips added
- [x] No catch-swallow added
- [x] All env-gated branches documented in .env.example
```

**Raison** : un skip silencieux est pire qu'une erreur — il fait croire que tout va bien. Cf. AP catalog `silent-failure-hunter` et incidents répétés où une exception swallow a masqué une régression pendant des semaines.

---

## Application aux agents IA

Les agents (Claude Code, Cowork, Codex, Agent SDK, Cursor) DOIVENT :

1. **Avant d'écrire `Merged` / `Done` / `Shipped` en MEMORY ou log.md** : vérifier mentalement les 9 DoD. Si une case n'est pas cochable → l'état canonique reste `REVIEW` ou `VERIFIED`, pas `MERGED`.
2. **Avant de proposer `gh pr merge`** : confirmer DoD1 (CI verte) ET DoD2 (assignee, owner du domaine, enregistrement de revue sur la tête ; accord nominatif en zone STOP) ET DoD3 (rollback documenté). Les 6 autres sont gate de revue.
3. **En cas de PR factice / test / spike** : marquer `draft: true` ET label `experiment` (work_type) qui relâche DoD1, DoD4, DoD6, DoD7 mais pas DoD2, DoD3, DoD5, DoD8, DoD9.
4. **Auto-évaluation DoD obligatoire** dans le body PR (template ci-dessous).

---

## Escape hatch (rare, audité)

Si un blocage opérationnel exige skip d'un DoD spécifique :

**Label PR** : `dod-skip-justified`

**Exigences cumulatives** :
1. Commentaire PR explicitant **lequel** DoD est skippé + **pourquoi** (lien incident/issue).
2. **≥2 approvers** humains distincts confirment le skip.
3. Row écrite dans `__governance_event_log` (table existante per `feedback_no_external_canary_when_internal_observability_exists`) avec : `event_type='dod_skip'`, `pr_number`, `dod_skipped`, `reason`, `approvers[]`.
4. Issue/ADR ouverte pour remédiation post-merge dans les 7 jours.

**Audit** : `weekly-vault-lint` (ADR-020) émet alert si :
- `dod-skip-justified` count hebdomadaire > 2 (signal abus).
- Issue de remédiation > 7 jours sans update.

Le skip n'est pas une exception silencieuse — c'est une dette documentée avec horloge.

---

## Évaluation et contrôle

### Auto-évaluation par agent / dev (à coller dans le body PR)

```text
## Definition of Done — auto-évaluation

- [ ] DoD1 — Tests verts: CI green, no flaky, no .only/.skip added
- [ ] DoD2 — Ownership: assignee + revue niveau <A|B|C> sur la tête <sha40> (enregistrement : <lien>)
- [ ] DoD3 — Rollback: <plan link>, reversibility=<instant/staged/forward-only>
- [ ] DoD4 — Observabilité: <log/metric/event log added or N/A>
- [ ] DoD5 — Drift zéro: registry-fresh green, migrations atomic
- [ ] DoD6 — Docs: <files updated or "no doc needed">
- [ ] DoD7 — Monitoring: watcher=@<user>, window=T+<duration>, abort=<criteria>
- [ ] DoD8 — No TODO unresolved: <count, all linked>
- [ ] DoD9 — No silent skip: confirmed

Work type (per planning-worktype.yml): <runtime-critical | governance | seo-runtime | observability | cleanup | migration | debt | experiment | emergency>
```

### Contrôle au niveau revue

Le reviewer doit refuser une PR qui :
- Manque la section DoD auto-évaluation.
- Coche DoD1-DoD9 sans evidence concrète (case cochée sans link).
- Coche DoD2 sans enregistrement de revue, ou avec un enregistrement qui nomme un autre SHA que la tête.
- Tagge `runtime-critical` ou `seo-runtime` sans DoD7 explicite.
- Tagge `migration` sans DoD3 reversibility + DoD5 evidence.
- Utilise `dod-skip-justified` sans 2 approvers + audit trail.

### Enforcement automatique

1. **`vault-governance.yml`** (existing) : vérifie que `rules-engineering-definition-of-done.md` est référencée par les rules dérivées + canon-backlinks.
2. **`pr-dod-gate.yml`** (nouveau, monorepo `ak125/nestjs-remix-monorepo`) : lit cette rule + bloque merge si template DoD absent ou cases vides sans `dod-skip-justified` valide. Constat au 2026-10-31 (ADR-120) : la gate, exécutée dans le job requis « DoD self-evaluation present », évalue encore DoD2 sur l'état GitHub (assignee et approbations), en consultatif ; son adaptation à l'enregistrement de revue relève d'une PR du monorepo.
3. **`weekly-vault-lint.yml`** (extension) : audit hebdo des skips + remédiation < 7j.

---

## Liens

- Précondition : [[rules-engineering-quality]] (Q1-Q4 s'appliquent AVANT DoD)
- Process : [[rules-governance-process]] (G5-G10 qui décide, DoD décrit fini)
- Process : [[rules-deployment-workflow]] (D1-D6 décrit comment shipper, DoD7 nomme le watcher)
- Anti-patterns : [[rules-ai-antipatterns]] (chaque AP est une violation DoD potentielle)
- Vault discipline : [[rules-vault]] (G1-G4 signed commits, DoD3 rollback documenté)
- Planning : [[ADR-053-planning-live-system]] (state machine PLANNED→…→CLOSED, DoD gate vers MERGED)
- Control Plane : [[ADR-058-repository-control-plane]] (registry L1+L2 référencés par DoD2 ownership, DoD5 drift)
- Quality observability : [[ADR-020-weekly-vault-lint]] (audit DoD skip)
- Exemple Q1 appliqué : [[ADR-016-vehicle-page-matview-persistence]] (DoD3 forward-only justifié)
- Exemple Q3 appliqué : [[ADR-021-database-rls-hardening-zero-trust]] (DoD5 drift contrat RLS)

---

*Proposé le : 2026-05-19*
*Status : CANON dès merge*
*Dernière revue le 2026-12-30 — DoD5, preuve des attentes héritées selon P58.*
