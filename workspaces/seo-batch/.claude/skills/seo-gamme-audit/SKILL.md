---
name: seo-gamme-audit
description: "Audit SEO gamme ou véhicule en lecture seule : admission WIKI → export → projection → rendu, catalogue et relations par identifiants réels, liens et blocs réellement servis, anti-duplicate existant. Mesure et recommande, n'écrit rien. Use when user wants gamme audit, vehicle SEO audit. CLI: /seo-gamme-audit <pg_alias|pg_id|type:type_id>"
argument-hint: "<pg_alias | pg_id | type:<type_id>> [--batch gaps|qps-low|liens-r3:<pg_id,...>] [--history]"
---

# SEO Audit — Skill v5.0 (gamme + véhicule, lecture seule)

## Usage
- `/seo-gamme-audit filtre-a-huile` — audit d'une gamme (R1/R2/R3/R4/R5/R6 + R8 liées)
- `/seo-gamme-audit 7` — même audit par `pg_id`
- `/seo-gamme-audit type:19052` — audit d'une motorisation (R8 + gammes liées)
- `/seo-gamme-audit filtre-a-huile --history` — lecture de l'historique legacy (aucune écriture)
- `/seo-gamme-audit --batch gaps` — 20 gammes éligibles aux chaînes les plus incomplètes
- `/seo-gamme-audit --batch qps-low` — 20 gammes aux plus faibles scores QPS existants
- `/seo-gamme-audit --batch liens-r3:<pg_id,...>` — liens R1 vers R3 de 1 à 10 gammes nommées (G8 seul)

## Invariants de la méthode

1. **Lecture seule.** Aucun `INSERT`/`UPDATE`/`DELETE`/DDL, aucun appel API qui écrit, aucun
   flag basculé, aucun trigger sitemap. Le rapport recommande ; la production passe par la
   skill `automecanik-digital-intelligence` et ses validations.
2. **RAG n'est pas une autorité éditoriale** (ADR-031/046/119). Il ne détecte pas le mode, ne
   source aucun rôle, n'entre dans aucun score ni statut. La chaîne évaluée est
   **admission WIKI → export → projection → rendu**.
3. **Identifiants réels, jamais `page_key`/ILIKE.** Gamme = `__pg_gammes.id` (= `pg_id`) ;
   véhicule = `auto_type.type_id_i` ; liens gamme↔véhicule = `__cross_gamme_car_new`.
4. **Servi > stocké.** Les liens, blocs, robots, canonical et JSON-LD se lisent dans le HTML
   rendu ; un champ DB (ex. `sg_content`) ne prouve pas ce qui est servi.
5. **Mots, caractères, liens = mesures descriptives.** Ils ne déclenchent aucun statut
   READY et ne justifient pas de retirer une borne de contrat nécessaire au rendu.
6. **Absent ≠ zéro ≠ indisponible.** Une mesure impossible s'écrit `non mesuré` avec la
   raison ; un 5xx/timeout est `INDISPONIBLE`, pas « vide ».
7. **Champs protégés.** URL, canonical, robots, title, meta description, H1 optimisés : le
   rapport les décrit, ne propose jamais de les réécrire (STOP SEO indexé, owner-gated).

## Exécution DB

- Préférer les exports autorisés. Sans cible DEV identifiée, isolée et autorisée par le mandat,
  rester sur exports et témoins hors ligne. Signaler toute mesure manquante. Cette limite vaut
  pour chaque exemple SQL et pour le rendu qui sollicite une base. Si autorisé, MCP `execute_sql`, chaque
  appel préfixé par `set transaction read only;` puis **un seul SELECT borné** (agrégat ou
  `LIMIT`). Un refus « read-only transaction » arrête l'audit : la requête écrivait.
- MCP indisponible (401…) : les étapes DB passent en `non mesuré (accès DB)`. Ne pas
  improviser d'accès avec les identifiants de `backend/.env`.
- `statement_timeout` : une requête qui dépasse 20 s est abandonnée et notée `non mesuré
  (timeout)`, jamais remplacée par une valeur par défaut.
- Pas de jointure qui multiplie les lignes : une sous-requête scalaire ou un `EXISTS` par
  table enfant, jamais un `LEFT JOIN` de deux tables 1-n dans le même SELECT.

### Validation de l'entrée (avant tout SQL)

| Entrée | Motif accepté | Résolution |
|---|---|---|
| alias gamme | `^[a-z0-9-]{2,80}$` | `select id from __pg_gammes where pg_alias = '<alias>'` |
| pg_id | `^[0-9]{1,6}$` | `select id, pg_alias from __pg_gammes where id = <n>` |
| véhicule | `^type:[0-9]{1,6}$` | `select ... from auto_type where type_id_i = <n>` |
| lot de liens | `^liens-r3:[0-9]{1,6}(,[0-9]{1,6}){0,9}$` | chaque `pg_id` comme ci-dessus, doublons retirés |

Toute autre forme (slug modèle, URL, texte libre) est refusée avec ce tableau. Après
résolution, **seul l'entier** (`pg_id` ou `type_id`) est réutilisé dans le SQL, comme
littéral entier ; une valeur lue en base ou dans un fichier (nom, mot-clé, alias) n'est
jamais réinjectée dans une requête : utiliser une jointure ou une sous-requête.
`__pg_gammes` (232 gammes G1/G2) a 100 % d'alias conformes au motif ; `pieces_gamme`
en a 3 451 hors motif, d'où la résolution par la vue.

### Types de clés (cast explicite obligatoire)

| Colonne | Type | Comparaison |
|---|---|---|
| `__seo_gamme.sg_pg_id`, `__seo_gamme_conseil.sgc_pg_id`, `__blog_advice.ba_pg_id` | text | `= <pg_id>::text` |
| `__seo_gamme_purchase_guide.sgpg_pg_id` | varchar | `= <pg_id>::text` |
| `pieces_gamme.pg_id`, `__seo_reference.pg_id`, `__quality_page_scores.pg_id`, `gamme_aggregates.ga_pg_id`, `__seo_r2_pages.pg_id` | int | `= <pg_id>` |
| `__cross_gamme_car_new.cgc_pg_id` / `cgc_type_id` | text | `= <pg_id>::text` / `= <type_id>::text` |
| `__seo_observable.related_gammes` | int4[] | `@> array[<pg_id>]` |
| `__seo_r8_pages.type_id`, `auto_type.type_id` | text | `= <type_id>::text` |
| `auto_type.type_id_i` | int (index unique) | `= <type_id>` |
| `__seo_r2_pages.type_id` | bigint | `= <type_id>` |

## Rendu servi

- Identifier environnement, base sollicitée et SHA réellement servi avant collecte. Ne jamais
  déduire l'isolement de localhost. Distinguer code, configuration effective et observation datée.
- Dans le dossier de gamme, partager une seule observation expurgée par exécution et par
  (environnement, URL exacte avec paramètres, variante, SSR/navigateur, appareil, source, période).
  Garder date, portée, état, preuve et sauts. Ne confondre ni erreur, ni champ absent, ni null, ni zéro.
  Toute vérification de fraîcheur est explicite. Aucun cache persistant.
- Pour les deux modes, appliquer la [grille de parcours](../../../../../.claude/skills/automecanik-digital-intelligence/references/seo-pages.md)
  puis les contrôles ci-dessous, même sans source externe. Outil pur et cas témoins dans
  `frontend/tests/unit/seo-gamme-audit.ts` et `frontend/tests/unit/seo-gamme-audit.test.ts`.
- Rejouer chaque capture expurgée hors ligne avec `auditCapture`. Une observation JSON par entrée.
  `source` indique version, date, environnement et variante. `hops` liste dans l’ordre les réponses
  {url absolue, role, status ou error, location et ids facultatifs}. Sur R2 initiale, joindre
  `listing` avec les seules mesures connues (html = robots, header = X-Robots-Tag, canonical,
  alternatives, visible, total, products, rule). Voir le schéma strict `observed` et le témoin HE
  dans les deux fichiers cités. Ne jamais joindre de cookies, secrets ni données personnelles.
  Depuis frontend, passer en arguments les URL absolues exactes autorisées séparément au préalable,
  sans fragment. Ne jamais les déduire des Location. La commande lit une capture sur stdin.

  ```bash
  node --import tsx -e 'const {auditCapture}=require("./tests/unit/seo-gamme-audit.ts"); console.log(JSON.stringify(auditCapture(JSON.parse(require("node:fs").readFileSync(0,"utf8")),new Set(process.argv.slice(1)))))' -- "${URL_AUTORISEES[@]}" < "$CAPTURE"
  ```

  Reporter `route` pour tous les rôles et `r2` pour la liste initiale. Sur redirection, conserver
  statut et Location et arrêter hors liste ou en cas de changement d’origine. Ne déduire aucun
  stock de la cible. Le rejeu ne fait aucune requête et ne donne aucun droit de collecte.
- Sur le document final servi, fournir tous les `ids` du DOM dans l’ordre, doublons compris.
  Séparer les captures du rendu serveur et du DOM hydraté. Omettre `ids` si non mesuré.
  Relever `duplicateIds` même sur une page sans redirection. Pour un fragment de redirection,
  `fragmentFound` établit sa présence et `fragmentUnique` la présence d’une seule cible.
  Pour une ancre directe, vérifier aussi le nombre de cibles dans le DOM. Signaler les écarts
  à 07 et 20, avec capture datée et version pour 21, mesure pour 22 et portée pour 02.
- URL R1 = `/pieces/{pg_alias}-{pg_id}.html`, **confirmée** par le `<link rel="canonical">`
  rendu. Les autres URL (R2, R3, R4, R5, R6, R8) se **lisent** dans les `href` rendus ou dans
  les colonnes `canonical_url` ; aucune n'est construite à la main.
- Pour chaque page lue : statut HTTP, `meta robots`, canonical, nombre de `<h1>`, types
  JSON-LD, et décompte des `<a href>` par préfixe de rôle (`/pieces/{gamme}/…` = R2,
  `/blog-pieces-auto/conseils/` = R3, `/reference-auto/` = piste R4, diagnostic voir G4,
  `/blog-pieces-auto/guide-achat/` = piste R6, `/constructeurs/` = R7/R8).
- `transport` distingue réponse servie (200), absence (404/410), indisponibilité (5xx),
  expiration, blocage et défaut de collecte. Vérifier les liens cassés au saut concerné.
- Échantillon borné : la page R1, puis au plus 3 liens par rôle trouvés sur R1.
- Pour chaque `FAQPage`, ouvrir puis refermer chaque réponse du bloc visible, y compris
  les accordéons à boutons. Comparer les paires question/réponse à `mainEntity`
  (`name` et `acceptedAnswer.text`) sur la même version. Comparer le texte rendu après
  normalisation des espaces, conserver les doublons et ignorer l’ordre. Relever les
  paires absentes, supplémentaires ou divergentes. Un même nombre de questions peut
  masquer une réponse différente. Si la collecte ignore les boutons ou les réponses,
  noter « non mesuré » et compléter la capture avant de conclure.
- Pour chaque `ItemList`, vérifier que le bloc visible comporte le même nombre d’éléments.
  Un écart confirmé entre le balisage et le rendu est un défaut technique.

## Mode gamme

### G0 — Résolution et contexte catalogue
```sql
set transaction read only;
select g.id as pg_id, g.pg_alias, g.label,
  pg.pg_level, pg.pg_display, pg.pg_name
from __pg_gammes g join pieces_gamme pg on pg.pg_id = g.id
where g.id = <pg_id>;
```
```sql
set transaction read only;
select products_total, vehicles_total, catalog_status, vehicle_coverage, index_policy,
  computed_at
from gamme_aggregates where ga_pg_id = <pg_id>;
```
`gamme_aggregates` est le contexte catalogue (pas un compte de produits vendables) ; toujours
citer `computed_at`. Les prix et stocks ne se lisent pas ici : leur autorité est
`PiecePriceDataService` (ne jamais re-requêter `pieces_price`), visible dans le rendu R2.

### G1 — Chaîne WIKI → export → projection → rendu
1. **Admission WIKI** : `wiki/gamme/{pg_alias}.md` sur `main` du dépôt wiki (le checkout
   local peut être en retard : noter le commit lu). Relever `review_status`, `reviewed_by`,
   `reviewed_at`, `truth_level`, `exportable.seo`. Admis = `review_status: approved` ET
   `exportable.seo: true` (ADR-119). Autre valeur = non admis ; fiche absente = ABSENT.
2. **Export** : `exports/seo/gamme/{pg_alias}.json` au même commit ; relever `content_hash`,
   `source_wiki_commit`, `roles_allowed`, `schema_version`.
3. **Projection** (ADR-059/090) :
```sql
set transaction read only;
select f.entity_id, f.active_version_id is not null as fact_active, f.updated_at,
  (select count(*) from __seo_content_blocks b
     where b.entity_id = f.entity_id and b.active_version_id is not null) as blocks_active,
  (select string_agg(distinct b.role, ',') from __seo_content_blocks b
     where b.entity_id = f.entity_id) as roles,
  (select count(*) from __seo_projection_conflicts c
     where c.entity_id = f.entity_id and c.resolved_at is null) as conflicts_open
from __seo_entity_facts f
where f.entity_type = 'gamme'
  and f.slug = (select pg_alias from __pg_gammes where id = <pg_id>);
```
```sql
set transaction read only;
select status, trigger_kind, wiki_commit_sha, entities_written, finished_at
from __seo_projection_runs order by started_at desc limit 3;
```
4. **Lecture de la projection par le site** : `SEO_PROJECTION_READ_V1` (défaut OFF) et
   l'allowlist `SEO_PROJECTION_READ_CANARY` (jetons `<ROLE>@gamme:<alias>`, défaut vide).
   Lire leur présence dans la configuration de l'instance auditée (nom de variable seul,
   jamais la valeur d'une autre variable). OFF ou jeton absent écarte cette lecture.
   Identifier la source de repli sur la réponse. Une projection peut manquer entièrement.
   `SEO_PROJECTION_GAMME_ROLES` borne les rôles écrits (défaut R3/R4/R6). R1 n'a pas de
   projection autonome. Pour chaque bloc, suivre la lecture jusqu'au composant R1 sur
   la version examinée (07-A5). Un export WIKI, un drapeau ou un lien vers R3 ne prouve
   pas que ce bloc alimente R1. En l'absence de preuve, indiquer « source non établie ».
5. Le rapport place chaque rôle sur un des états : non admis / admis non exporté / exporté
   non projeté / projeté non servi / servi depuis la projection / servi legacy.

### G2 — R1 (page gamme routeur)
```sql
set transaction read only;
select length(sg_content) as content_chars, length(sg_title) as title_len,
  length(sg_descrip) as descrip_len, length(sg_h1) as h1_len, sg_updated_at
from __seo_gamme where sg_pg_id = <pg_id>::text;
```
Puis le rendu R1 (§Rendu servi) : statut, robots, canonical, `<h1>` unique, JSON-LD, liens
par rôle (vers R3 : G8). Les liens de `sg_content` ne sont pas le maillage servi : signaler l'écart
contenu/rendu, sans conclure lequel corriger.

#### Du pilote à chaque gamme, puis retour de mesure

Appliquer la décision 57 du dossier DS. Vérifier sur le filtre à huile la disposition
et le parcours de sélection. Pour chaque autre gamme, reprendre son dossier et ses
questions propres (§ G6). Conserver l'ordre du 03 et les validations du 06. Dans le
rapport existant, relier la gamme, la version et les preuves du § Rendu servi.

- Rapprocher les requêtes attestées des blocs qui aident à choisir le véhicule,
  vérifier la compatibilité et comparer les offres. Citer la source des différences
  entre gammes. Tester une gamme témoin pour repérer une reprise indue de prix,
  de marque, de conseil ou de FAQ. Les procédures relèvent du conseil R3.
- Pour les marques, vérifier la provenance et la complétude de la liste pour la gamme.
  Distinguer offre vérifiée, résultat vide confirmé et réponse incomplète ou ancienne.
  Une liste d'agrégats ne prouve ni l'offre ni la première monte.
- Même sans FAQPage, relever les questions en entrée (dont `details/summary`),
  retenues, visibles et structurées. Pour chaque perte, vérifier rejet de qualité,
  doublon avec un bloc visible ou format non reconnu. Deux sorties vides ne valident
  pas la couverture. Ne jamais remettre automatiquement en ligne les réponses écartées.
- Après diffusion prouvée, comparer avec le 22 la même URL et des périodes complètes
  comparables. Séparer GSC (requêtes, impressions, clics, CTR, position par appareil
  et pays) et parcours humain mesuré (sélection, accès aux pièces compatibles, panier,
  commande). Citer les dénominateurs et les ruptures de mesure. Un test de rendu
  ne donne aucun classement. Si la preuve manque, consigner « non mesuré ».
- Renvoyer au dossier concerné la question mal couverte ou l'étape qui perd le plus
  de visiteurs, la correction envisagée et sa mesure de contrôle. Réutiliser le circuit
  éditorial en vigueur et les preuves déjà admises. Aucun lancement automatique.

### G3 — R2 (pages gamme × véhicule)
R2 n'est pas « prêt » parce que la gamme a des produits. Mesurer séparément :
```sql
set transaction read only;
select count(*) as r2_pages,
  count(*) filter (where status = 'published') as published,
  count(distinct decision) as decisions,
  count(*) filter (where exists (select 1 from __seo_r2_signatures s where s.page_id = p.id)) as with_signature
from __seo_r2_pages p where p.pg_id = <pg_id>;
```
- `r2_pages = 0` ⇒ pas de composition R2 v2 ni de `catalog_signature` (ADR-066) : le noter,
  ce n'est pas un catalogue vide.
- Liste gamme × véhicule uniquement, jamais fiche référence. Au plus trois R2 distinctes reliées.
  Appliquer `listing` par capture. Séparer HTTP, contenu et alternatives visibles, total confirmé,
  vendables, robots HTML et X-Robots-Tag du même agent, canonical, branche effective et cause.
  Seul zéro confirmé sur liste servie établit une offre vide. Distinguer produits sans vendable,
  présence avec vendabilité inconnue et offre vendable. Un extrait ou ItemList ne suffit pas.
- Entrées du loader `frontend/app/utils/pieces-vehicle.loader.server.ts` et fonctions de
  `frontend/app/utils/seo/r2-indexability.ts` (dont le prédicat de vente via countSellableProducts).
  Utiliser total effectif, liste complète, qualité, activation, appartenance effective au catalogue
  et minimum réellement lus. Distinguer seuil et règle historique, y compris hors catalogue.
  Sans preuve suffisante, « noindex observé, cause non établie ». Signaler directive contradictoire
  ou écart au calcul attendu. Les robots ne démontrent jamais l'indexation Google.
- Compatibilité : nombre de motorisations liées par niveau (contexte, pas un seuil) :
```sql
set transaction read only;
select cgc_level, count(*) from __cross_gamme_car_new
where cgc_pg_id = <pg_id>::text group by cgc_level order by cgc_level;
```
- La composition R2 v2 est distincte de la directive du loader.

### G4 — R3, R4, R5, R6
```sql
set transaction read only;
select count(*) as sections, count(distinct sgc_section_type) as section_types,
  avg(sgc_quality_score)::int as avg_quality, min(sgc_quality_score) as min_quality,
  max(sgc_enriched_at) as last_enriched
from __seo_gamme_conseil where sgc_pg_id = <pg_id>::text;
```
```sql
set transaction read only;
select id, is_published, length(definition) as def_chars,
  coalesce(array_length(confusions_courantes, 1), 0) as confusions, updated_at
from __seo_reference where pg_id = <pg_id>;
```
```sql
set transaction read only;
select count(*) as observables, count(*) filter (where is_published) as published
from __seo_observable where related_gammes @> array[<pg_id>];
```
```sql
set transaction read only;
select sgpg_is_draft, sgpg_gatekeeper_score, sgpg_source_verified,
  length(sgpg_how_to_choose) as choose_chars, sgpg_updated_at
from __seo_gamme_purchase_guide where sgpg_pg_id = <pg_id>::text;
```
Valider les noms de colonnes contre `information_schema.columns` avant le premier appel ;
une colonne absente = `non mesuré (schéma)`, jamais une colonne voisine supposée.

- Contrôler le lien de R0 vers l'outil `/diagnostic-auto` (P55) séparément des anciennes fiches.
  Distinguer retrait visé de R4/R5/R6, consolidation R5 vers R3, décisions ratifiées, code fusionné,
  flags observés et rendu. Comparer matrice, ALLOWED_LINKS et route `diagnostic-auto.$slug.tsx`.
  Une divergence se rapporte, sans créer de destination ni extrapoler à d'autres URL.
- Pour un lien réellement découvert, GET sans suivi automatique. Consigner chaque URL absolue,
  statut initial, Location et rôle vérifié. Vérifier l'autorisation de chaque cible avant lecture.
  Arrêter sur boucle, destination inconnue ou hors périmètre. Appliquer `trace` et contrôler
  le fragment côté DOM final. Un 301 de R5 suivi d'un 200 de R3 reste un 301 de R5.
  Distinguer absence de lien, cible non vérifiée, cible absente et ancienne fiche encore servie.

**R6 et `SEO_R6_CONSOLIDATION_ENABLED`** (lu, jamais basculé ; défaut false,
`r6-guide-link-policy.service.ts`, ADR-103 D5) : flag OFF ⇒ lien
`/blog-pieces-auto/guide-achat/{alias}` rendu seulement si le guide est publié ; flag ON ⇒
aucun lien guide, l'intention est servie par l'article R3. Un lien guide absent sous flag ON
n'est pas un défaut ; un lien guide présent vers un guide brouillon en est un.

### G5 — R7 et R8
- R7 est un hub marque **transversal** : hors périmètre d'un audit gamme (aucun filtre
  gamme dans `__seo_r7_pages`). Ne pas reporter un total R7 global comme une mesure gamme.
- R8 liées à la gamme, par semi-jointure sur les identifiants :
```sql
set transaction read only;
select r.type_id, r.page_key, r.seo_decision, r.canonical_url, r.diversity_score
from __seo_r8_pages r
where exists (select 1 from __cross_gamme_car_new c
              where c.cgc_pg_id = <pg_id>::text and c.cgc_type_id = r.type_id)
order by r.type_id limit 50;
```
- Deux lignes pour un même `type_id` ou une même `canonical_url` = **incohérence à
  signaler**, jamais à trancher par déduction (choix owner).
- R8 reste une page véhicule : le rapport ne recommande jamais d'y ajouter un listing
  transactionnel.

### G6 — Anti-duplicate (réutiliser l'existant)
| Surface | Outil existant | Si indisponible |
|---|---|---|
| title / H1 / meta entre pages sœurs | `SeoBaliseCollisionGate` + `SeoFingerprintCore` (ADR-095 : HARD = collision exacte title/H1 sur pages indexables ; near-dup = `CALIBRATION_PENDING`) | `non mesuré` |
| R2 | `__seo_r2_signatures.catalog_signature`, `__seo_r2_metrics` | `non mesuré` si `r2_pages = 0` |
| R8 motorisations sœurs | skill `r8-diversity-check`, `__seo_r8_pages.diversity_score` | `non mesuré` |
| R3 vs R6 (consolidation) | `scripts/seo/seo-r3-consolidation-evidence.ts` (lecture, GSC ; Jaccard lexical = signal faible) | `OBSERVE` sans GSC |

Une comparaison « 100 premiers caractères » n'est pas une mesure de duplication.

### G7 — Qualité existante et fraîcheur
```sql
set transaction read only;
select page_type, quality_score, hard_gate_status, status, score_version, computed_at
from __quality_page_scores where pg_id = <pg_id> order by page_type;
```
Reporter les scores QPS **tels quels avec `computed_at`** ; aucun recalcul de repli, aucune
moyenne pondérée. Fraîcheur par rôle = date de mise à jour de la source servie (G2/G4).

### G8 — Liens R1 vers R3

Relevé par paire (`pg_id` de la R1 source, guide R3 cible), pour toute gamme. La décision suit
[la méthode de maillage](../../../../../.claude/skills/automecanik-digital-intelligence/references/seo-pages.md#lien-dune-r1-vers-un-guide-r3) ;
G8 fournit les preuves de rendu et ne modifie rien.

**Paires à examiner.** Le guide propre de la gamme, les guides R3 déjà liés sur la R1 rendue, et
un autre guide seulement s'il est nommé par le mandat ou par une question client attestée. Au plus
3 cibles par R1 ; nommer celles qui sont écartées par cette borne. Ne jamais croiser toutes les
gammes entre elles.

**Collecte.** Sans accès en ligne autorisé par le mandat, rejouer les captures datées du dossier ;
ce qu'elles ne montrent pas reste `non vérifié`. Sans accès à la base, reprendre le `pg_id` d'une
preuve datée, sinon `non vérifié`. Avec accès en ligne : GET sans suivi automatique, chaque saut
consigné. Noter environnement, SHA servi, date UTC, agent et appareil.

**1. Relever les liens de la R1**

- HTML initial : ne compter que les éléments `<a href>`. Une URL dans `<script>`, `<template>`,
  `<noscript>`, un commentaire, du JSON-LD ou les données d'hydratation n'est pas un lien.
- `frontend/app/entry.server.tsx` attend le rendu complet pour un robot et diffuse en flux pour un
  navigateur : citer l'agent. Un lien livré dans un conteneur `hidden` de flux se juge ensuite dans
  le DOM final ; le HTML seul ne le dit ni visible ni absent.
- DOM final à 390 px puis à 1440 px : visible, visible après une action (accordéon, menu) ou caché
  (`display: none`, `visibility: hidden`, taille nulle). Un lien visible sous `aria-hidden` est un
  défaut d'accessibilité. Sans navigateur, écrire `visibilité non vérifiée`, sans la déduire des
  classes CSS.
- Pour chaque occurrence : ancre, titre du bloc, phrase voisine, `rel`, et producteur (gabarit R1,
  bloc lié, texte éditorial, navigation).

**2. Compter sans doublon**

- Identité d'une cible = URL finale. Résoudre l'adresse relative, l'hôte, la barre finale, la
  requête et le fragment, puis les redirections (une ancienne fiche R4 ou un guide d'achat peut
  mener au même conseil). Garder l'adresse brute à côté.
- Deux occurrences dont une seule est visible par largeur = un lien pour le client.
- Le gabarit R1 peut servir deux accès au guide propre (« Conseils entretien » et l'encart
  « Conseils sur la pièce »). Les relever à part : ils suffisent, et leur paire n'est pas un défaut.
- Doublon = deux liens contextuels visibles à la même largeur vers la même URL finale, ou un lien
  contextuel en plus du gabarit.

**3. Contrôler les deux côtés**

- **HTTP, source et cible.** Attendu : 200 sans saut. 404 ou 410 = lien invalide ; 5xx ou délai
  dépassé = `indisponible` ; 3xx = adresse à corriger, juger la page finale.
- **Robots de la source** (meta et `X-Robots-Tag`). Comparer à la règle de cette R1. Un
  `noindex, follow` décidé est conforme et n'interdit aucun lien. Un `nofollow` de page se signale :
  il porte sur tous ses liens.
- **Robots de la cible.** Un `noindex` ne donne aucun verdict seul. Relever le rôle de la page et la
  règle ou la décision qui justifie la directive, puis qualifier, sans proposer de changer les
  robots :
  - justifié : robots conformes. Un lien déjà servi n'est pas un défaut pour ce motif. Un nouveau
    lien exige une utilité client démontrée, et la proposition signale le `noindex` ;
  - contraire à la règle établie pour cette page : défaut de la page cible, pas du lien. Remonter
    au 07 et suspendre toute nouvelle proposition ;
  - justification non trouvée ou non lue : `non vérifié`, paire `incertain`.
- **Canonique de la cible.** Attendu : elle-même, égale à l'URL finale. Sinon, juger la page
  canonique ou signaler l'écart.
- **Suivi du lien.** Attendu : aucun `nofollow`, `ugc` ou `sponsored`. Sinon, défaut.
- **Ancre.** Elle nomme le sujet du guide et se comprend avec sa phrase. « En savoir plus » ou
  « ici » = défaut.
- **Passage après clic.** Une section traite la pièce source ; citer son titre et un court extrait.
  Un fragment éventuel existe une seule fois. Pas de passage = cible non pertinente.

Un lien du guide vers la R1 se note à part : il ne prouve jamais le lien R1 vers R3.

**4. États et résultat.** Chaque contrôle vaut `conforme`, `défaut`, `absent` (page lue, élément
inexistant), `non vérifié` (non lu ou non établi, avec la raison) ou `indisponible` (lecture en
échec). Un état `non vérifié` ou `indisponible` sur un contrôle nécessaire donne `incertain`, sauf
si un autre fait établi suffit à écarter la paire. La GSC reste à part (`mesuré` avec période, ou
`non mesuré`) : zéro impression ne prouve pas l'absence du lien, des clics ne prouvent pas sa
pertinence.

**5. Rapport, une entrée par paire**

- **Paire** : `pg_id`, URL de la R1, URL finale du guide, guide propre ou autre.
- **Contexte** : environnement, SHA servi, date UTC, agent, chemin de la capture.
- **Liens** : nombre par producteur, ancre, titre du bloc, visibilité à 390 et 1440 px, doublons.
- **Contrôles** : état de chaque contrôle ci-dessus, des deux côtés ; pour un `noindex`, rôle de la
  page et justification citée.
- **Pertinence** : motif (bascule « comment remplacer » ou autre), catalogue, WIKI (commit lu),
  passage cité, cannibalisation.
- **GSC** : période et mesure, ou `non mesuré`.
- **Résultat** : guide propre, autre guide pertinent, lien déjà suffisant, aucun lien ou incertain.
- **Action** : aucune, preuve à obtenir, ou proposition à valider par Marwane. Le rapport n'autorise
  aucune écriture.

**Cas de contrôle.** À rejouer hors ligne quand la méthode change. Exemples datés du 2026-12-30, pas
des règles : aucun `pg_id` ci-dessous ne doit entrer dans un critère. Les autres preuves de la paire
sont supposées réunies, sauf mention contraire.

- **Guide propre déjà lié.** Entrée : R1 Amortisseur 854 vers `/blog-pieces-auto/conseils/amortisseur`,
  lien du gabarit présent. Attendu : lien déjà suffisant, rien à doubler. Si le lien est absent du
  rendu : guide propre à proposer.
- **Autre guide, avant ajout.** Entrée : R1 Ressort de suspension 188, sans guide propre ; le guide
  854 a la section « Ressort de suspension ou amortisseur, que faut-il contrôler ? ». Attendu :
  autre guide pertinent, motif « confusion et contrôle », distinct de la bascule « comment
  remplacer ».
- **Autre guide, bloc dédié.** Entrée : même R1 depuis #2501 (`8f074165`), bloc « Ressort de
  suspension ou amortisseur ? », ancre « Consulter le guide de l’amortisseur ». Attendu : un seul
  lien contextuel, lien déjà suffisant. Ce bloc est codé pour cette seule R1 ; le guide 854 ne
  devient pas le guide propre de la 188, et aucune autre gamme n'hérite du bloc.
- **Source `noindex` décidée.** Entrée : R1 Butée élastique d'amortisseur 1182, `noindex, follow`
  (`r1-noindex.config.ts`) ; section « À quoi sert la butée élastique d’amortisseur ? » dans le
  guide 854 ; lien sortant non lu. Attendu : robots conformes, lien ni interdit ni présumé,
  résultat `incertain` jusqu'à sa lecture.
- **Sans pertinence.** Entrée : R1 Filtre à huile 7 vers le guide Amortisseur ; forte demande ; guide
  lu, sans section sur le filtre à huile. Attendu : aucun lien.
- **Cible invalide.** Entrée : guide en 404 ou 410. Attendu : aucun lien ; lien déjà servi = défaut.
- **Cible `noindex` justifiée, déjà liée.** Entrée : décision citée, passage utile présent. Attendu :
  robots conformes, pas de défaut de lien, lien déjà suffisant.
- **Cible `noindex` sans justification trouvée.** Attendu : incertain, à remonter au 07 ; ni retrait
  ni ajout proposé.
- **Cible en panne.** Entrée : guide en 5xx ou délai dépassé. Attendu : incertain, à relire.
- **Faux positif.** Entrée : URL du guide présente seulement dans un script, ou lien caché aux deux
  largeurs. Attendu : lien utile absent.
- **Doublon par redirection.** Entrée : lien contextuel vers le guide et ancienne fiche R4 redirigée
  vers lui, tous deux contextuels et visibles. Attendu : une cible, doublon signalé.

## Mode véhicule (`type:<type_id>`)
```sql
set transaction read only;
select type_id_i, type_name, type_modele_id, type_marque_id, type_display
from auto_type where type_id_i = <type_id>;
```
- Plage `60000-83456` = types remappés noindex : le signaler, ne pas les mélanger aux legacy.
- Page R8 : `select page_key, seo_decision, canonical_url, robots_directive, diversity_score,
  sitemap_included from __seo_r8_pages where type_id = <type_id>::text limit 5;`
  (plusieurs lignes = incohérence à signaler).
- Gammes liées : `select cgc_level, count(*) from __cross_gamme_car_new where cgc_type_id =
  <type_id>::text group by cgc_level order by cgc_level;`
- Rendu : la `canonical_url` R8 en GET (§Rendu servi) ; diversité via `r8-diversity-check`.
- Rejouer G3 pour la gamme liée sur ce véhicule, en réutilisant les mêmes captures et constats.

## Statuts du rapport — axes séparés

Chaque rôle reçoit un état par axe ; aucun axe ne compense un autre, aucun score composite.

| Axe | Source | États |
|---|---|---|
| Factuel | admission WIKI + export + projection (G1) | admis / non admis / absent |
| Éditorial | QPS existant, gatekeeper R6, `sgc_quality_score` (G4, G7) | conforme / à revoir / non mesuré |
| Technique | rendu servi : statut, robots, canonical, H1, JSON-LD, liens (§Rendu servi) | conforme / défaut / absence / indisponibilité / non mesuré |
| Offre et vendabilité | G3 | vide / présente et vendables connus ou inconnus / inconnue |
| Compatibilité | catalogue et relation G3 | confirmée / contradictoire / non mesurée |
| Potentiel commercial | parcours et demande attestée | documenté / non mesuré |
| Performance observée | GSC/GA4 via leurs outils isolés, période citée | mesuré / non mesuré |

Pas de donnée GSC inventée : sans accès, l'axe performance est `non mesuré`. Un classement
(« rank #1 ») n'est ni garanti ni un critère de statut.

## Output — Mode single

1. En-tête : entité, identifiant, date, base interrogée, SHA servi, commit wiki lu.
2. Tableau rôle × axes selon les lignes ci-dessus.
3. Chaîne G1 rôle par rôle (état de la chaîne, flags de lecture lus).
4. Catalogue et compatibilité (G0, G3) avec `computed_at`.
5. Liens rendus par rôle (R1 → R3/R4/R5/R6/R2/R8) et liens invalides ; relevé G8 par paire R1 vers R3.
6. Anti-duplicate (G6) : verdict de l'outil existant ou `non mesuré`.
7. Incohérences à signaler (ex. doublons R8) — sans décision.
8. Recommandations : chacune nomme l'axe, la preuve et le circuit (skill `automecanik-digital-intelligence`
   pour le contenu ; owner pour URL/meta/H1/robots/canonical ou décision catalogue).
9. Couverture, lacunes motivées, requêtes totales, uniques, répétées, fraîcheur, erreurs et durée.
   Tokens seulement si comptés. Gains seulement à couverture constante sur deux runs comparables.
10. Une ligne par cause, occurrences regroupées avec priorité, rôle, URL, certitude, impact,
    responsable contractuel, test à rejouer et indicateur. Rejeu figé identique hors volatilité.

## Mode batch

Population = `__pg_gammes` (232 gammes G1/G2). Une requête agrégée bornée, sans sous-requête
sur `pieces`/`pieces_price` :
```sql
set transaction read only;
select g.id as pg_id, g.pg_alias,
  exists (select 1 from __seo_entity_facts f where f.entity_type = 'gamme' and f.slug = g.pg_alias and f.active_version_id is not null) as projected,
  exists (select 1 from __seo_gamme sg where sg.sg_pg_id = g.id::text and sg.sg_content <> '') as has_r1,
  (select count(*) from __seo_gamme_conseil c where c.sgc_pg_id = g.id::text) as r3_sections,
  exists (select 1 from __seo_reference r where r.pg_id = g.id) as has_r4,
  exists (select 1 from __seo_gamme_purchase_guide p where p.sgpg_pg_id = g.id::text) as has_r6,
  (select ga.catalog_status from gamme_aggregates ga where ga.ga_pg_id = g.id) as catalog_status
from __pg_gammes g
order by projected, has_r1, r3_sections
limit 20;
```
`--batch qps-low` : même population, tri sur `min(quality_score)` de `__quality_page_scores`
avec `computed_at`, `limit 20`. Le batch liste des candidats ; il ne lit pas le rendu de
chaque gamme (lancer le mode single sur la gamme retenue).

`--batch liens-r3:<pg_id,...>` : G8 seul, sur les R1 nommées, 10 au plus ; au-delà, nouveau lot. Il
n'exécute pas la requête ci-dessus et ne choisit aucune gamme. Un guide commun se lit une fois par
lot. Après trois lectures `indisponible` de suite, arrêter et classer le reste `non vérifié`. Rendre
une entrée par paire et le compte de gammes demandées, examinées et non vérifiées : aucune gamme ne
disparaît du rapport. Un résultat ne se déduit jamais de celui d'une autre gamme.

## Mode --history

Lecture seule de `__seo_audit_history` (`where pg_id = <pg_id> order by audit_date desc
limit 10`). Ces lignes viennent de la méthode v3 (score composite avec RAG) : elles ne sont
pas comparables à un audit v5. Cette skill n'écrit pas d'historique ; un besoin de suivi
passe par un owner de données, pas par un `INSERT` depuis l'audit.

## Preuve pilote — filtre à huile (`pg_id 7`), 2026-10-31

Mesures en lecture seule, base partagée, rendu DEV sur `main` `2a49166e2`.

| Constat | Mesure | Ce que la méthode v4 disait |
|---|---|---|
| Résolution | `__pg_gammes.id = 7`, `filtre-a-huile` | idem |
| WIKI | fiche approuvée (`skill:promoter`, 2026-09-30), `exportable.seo: true`, lue sur wiki `main` `6c82c5c4d` ; checkout local en retard | RAG = source |
| Projection | 1 fait actif depuis 2026-10-05, 12 blocs actifs R3/R4/R6, 0 conflit ouvert ; dernier run cron `succeeded` le 2026-10-31 sur `a4783348`, 0 entité écrite | non évaluée |
| Lecture projection | `SEO_PROJECTION_READ_V1` absent en DEV ⇒ OFF, canary vide ⇒ rendu legacy | non évaluée |
| R1 rendu | 200, `index, follow`, canonical `/pieces/filtre-a-huile-7.html`, 1 `<h1>`, JSON-LD CollectionPage/ItemList/FAQPage/Organization ; liens R3 3, R6 3, R4 1, R5 0, R2 12 | ILIKE sur `sg_content` : R5 présent |
| R2 | 0 ligne `__seo_r2_pages` (pas de `catalog_signature`) ; échantillon `…/1-5-dci-19052.html` : 200, `index, follow`, `ItemList` 24 ; contexte `gamme_aggregates` 22 171 produits, 5 379 véhicules, `OK`, calculé 2026-10-31 | « READY » via jointure `pieces_price` > 10 |
| R8 | 3 lignes liées par `cgc_type_id`, pour les types 11056 et 19053 (1 INDEX, 2 REVIEW_REQUIRED) ; `type_id 19053` a 2 lignes pour la même canonical → incohérence signalée, non tranchée | 0 page (ILIKE `page_key`) |
| R3 / R4 / R5 / R6 | 12 sections, qualité moyenne 86 ; R4 publiée, définition 1 550 car., 3 confusions ; 5 observables dont 1 publié, 0 lien R5 servi ; R6 non brouillon, gatekeeper 92 | R5 « table inexistante » |
| QPS | R1 75,0 ; R3 conseils 90,8 ; R3 guide 93,4 ; R4 75,9 — calculés 2026-06-11 | moyenne pondérée avec RAG 20 % |
| R6 flag | `SEO_R6_CONSOLIDATION_ENABLED` absent ⇒ false ; liens guide rendus, guide publié : cohérent | non évalué |

Défauts de la v4 corrigés ici : SQL interpolé depuis l'entrée et depuis un fichier RAG ;
colonnes inexistantes (`sgc_section_key`, `sgc_heading`, `sgc_created_at`) ; table
`__seo_observable` déclarée absente ; R7 compté sans filtre gamme ; R8 par `page_key` ;
maillage lu dans `sg_content` ; duplication sur 100 caractères ; seuils de mots comme
critère READY ; `INSERT`/`CREATE TABLE` dans un audit « report-only » ; mode véhicule
référencé mais absent.
