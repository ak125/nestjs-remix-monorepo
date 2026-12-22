# Mandat KR — preuves de réception (cycle du 2026-12-22)

Suite de `criteres.md` du même dossier (critères fixés avant exécution, commit `c91ee2f78`,
sous son premier chemin `audit/kr-r1-lit-projection-wiki-criteres-2026-12-22.md`). Aucun critère n'a été modifié. Un écart de vérificateur est
signalé au §L3. Méthode : skill `capability-acceptance`.

## Tableau de réception

| # | Capacité | Cible | Prouvé | Verdict | Limite |
|---|---|---|---|---|---|
| C1 | Réglage éteint ou gamme non ciblée : rien ne change | L2 | L2, et observé en L3 sur DEV | Vérifié | — |
| C2 | Fiche assez riche : le corps R1 vient de la projection | L2 | L2 | Vérifié en L2 ; L3 BLOCKED | aucune fiche ne passe la règle ; en écrire une en base est hors mandat |
| C3 | Fiche absente, incomplète ou plus pauvre : repli sans page vidée | L2 puis L3 | L3 (DEV) | Vérifié | harnais, pas un backend complet (§L3) |
| C4 | Câblage dans le constructeur de réponse et le cache | L2 | L2, et observé en L3 sur DEV | Vérifié | — |

L4 n'est pas visé : l'allumage, la fusion et la PROD sont des actes de Marwane.

## L2 — tests

- Commit observé : `146c0a1d3b4c57baa6db8999cf7e44ae2ad96bdf` (worktree du mandat).
- Environnement : DEV, `backend/` du worktree, Node 24.
- Configuration : aucune variable posée ; `SEO_PROJECTION_READ_V1` et
  `SEO_PROJECTION_READ_CANARY` simulés par les doubles des tests.
- Scénario : `npx jest src/modules/gamme-rest src/modules/seo-projection tests/unit/gamme-rest-r1-projection-cache.test.ts tests/unit/gamme-response-builder.service.test.ts tests/unit/gamme-r3-cache-invalidation.http-guards.test.ts`,
  puis jest sur les 14 fichiers de test qui citent un module touché ; `npx tsc --noEmit -p tsconfig.json` ;
  `npx tsc -p tsconfig.spec.json` ; `npx eslint` sur les 7 fichiers source touchés.
- Attendu : tout vert.
- Observé : 18 suites, 257 tests verts ; 14 suites, 221 tests verts ; `tsc` 0 ; `tsc` des tests 0 ; eslint 0.
- Date : 2026-12-22, 15:30 à 15:31 UTC.

Test du test (avant le commit de code, même jour) : suites du module et du service rouges
tant que les fichiers n'existent pas (15:05), vertes ensuite (15:09) ; trois cas du
constructeur de réponse rouges sans le câblage (15:10) ; test de purge du cache rouge
(16 cas sur 17) avec les anciennes attentes, donc sensible au changement (15:13) ; test de la
clé de cache du contrôleur rouge quand l'appel à `cacheKeySegment` est retiré
(`gamme:resp:v2:r6c0:7` au lieu de `gamme:resp:v2:r6c0.r1p1:7`), vert une fois remis (15:14).

## L3 — essai sur DEV, gammes 7, 8 et 402

- Commit observé : backend et frontend du worktree à `146c0a1d3` ; DEV :3000 sert le checkout
  principal (`main` à `30d9c9562`, processus démarré à 15:10 UTC).
- Environnement : DEV. Harnais `harnais-r1.cjs` : le vrai `GammeRestModule` du worktree,
  compilé par Nest sans cycle de vie, sert la seule route
  `GET /api/gamme-rest/:pgId/page-data-rpc-v2` sur 127.0.0.1:3021 en appelant la vraie méthode
  du contrôleur. Redis privé sur 127.0.0.1:6399, sans persistance. Build frontend du worktree
  sur :3018 derrière un proxy :3017 (route R1 vers le harnais, autres lectures vers DEV :3000,
  aucune écriture transmise). Base : celle de DEV, en lecture.
- Configuration : variables posées dans le seul environnement du harnais, aucun fichier `.env`
  modifié. Passage « avant » : `SEO_PROJECTION_READ_V1=false`. Passage « après » :
  `SEO_PROJECTION_READ_V1=true` et `SEO_PROJECTION_READ_CANARY` =
  `R1_ROUTER@gamme:filtre-a-huile`, `R1_ROUTER@gamme:filtre-a-air`, `R1_ROUTER@gamme:plaquette-de-frein`.
- Scénario : `essai-kr.sh eteint|allume <worktree> <dossier> releve-kr.sh avant|apres …`
  (outils sous `/home/deploy/mandats/KR/outils/`). Pour chaque gamme : deux appels à la route
  du harnais, un appel à DEV :3000, puis captures pleine page à 1440 et 390 px par navigateur
  sans tête. Comparaison par `analyse-essai.cjs` (empreinte SHA-256 de `hero.content`, clés
  de premier niveau différentes, mesures par `measureR1ServedBody` du module).
- Attendu (écrit avant, fichier de critères) : repli pour les trois gammes, `hero.content`
  identique à celui de DEV, cause lisible dans la réponse et le journal, aucune écriture.
- Observé, 2026-12-22, 15:26 à 15:28 UTC :

| gamme | `hero.content` (octets, début d'empreinte) éteint = allumé = DEV | corps servi (texte, questions) | fiche projetée (texte, questions) | décision | clé de cache du passage allumé |
|---|---|---|---|---|---|
| filtre-a-huile (7) | 9 389, `acdb31683d5e655d`, identique | 7 571, 6 | 1 729, 0 (5 sections reprises) | repli `POORER_THAN_SERVED` | `gamme:resp:v2:r6c0.r1p1:7` |
| filtre-a-air (8) | 7 475, `f0aa1c37f9501b6e`, identique | 6 216, 4 | 0, 0 (2 sections obligatoires absentes) | repli `MAPPER_INCOMPLETE` | `gamme:resp:v2:r6c0.r1p1:8` |
| plaquette-de-frein (402) | 8 985, `0837df811ae6adc7`, identique | 7 652, 5 | aucune projection en base | repli `PROJECTION_ABSENT` | `gamme:resp:v2:r6c0.r1p1:402` |

  - Réglage éteint : réponse du harnais égale à celle de DEV sur toutes les clés de premier
    niveau, `performance` mise à part ; 0 appel à `get_active_seo_projection` ; 0 ligne de
    journal de décision ; clés `gamme:resp:v2:r6c0:<id>` ; pas de champ `r1Projection`.
  - Réglage allumé : seule la clé `r1Projection` s'ajoute à la réponse
    (`status: FALLBACK`, `servedBodySource: legacy`, cause et mesures) ; 9 appels à
    `get_active_seo_projection` (3 gammes × 3 rôles) ; 3 lignes de journal
    `R1ProjectionDecisionService` ; le second appel, servi par le cache, rend la même décision.
  - Pages rendues (6 par passage) : statut 200 ; texte de `<main>` identique avant/après
    (même empreinte) ; `<title>`, description, H1, `robots` (`index, follow`) et lien canonique
    identiques ; 7 intertitres ; pas de débordement horizontal ; 0 erreur de page.
  - Écritures : garde du harnais, 0 refus sur 32 puis 41 requêtes journalisées (lectures REST
    et appels RPC seulement) ; 0 connexion vers le Redis de DEV (:6379) ; côté navigateur,
    24 à 29 envois de mesure (`/api/seo/cwv/beacon`, `/api/attribution/landing`) arrêtés par le
    proxy ; ports 6399, 3021, 3017 et 3018 libérés en fin de passage.
- Captures : `/home/deploy/mandats/KR/captures/<gamme>-<1440|390>-<avant|apres>.png` (12 fichiers).
  Relevés et journaux : `/home/deploy/mandats/KR/essai/{eteint,allume}/`.

### Écart de vérificateur et limites de l'essai

- Les critères annonçaient un « backend local du worktree ». Un second backend complet
  enregistrerait les files BullMQ, les planificateurs et les préchauffages de cache
  (`SeoModule` importe `WorkerModule`) sur la base et le Redis partagés : il n'a pas été
  lancé. Le harnais compile le même graphe d'injection sans cycle de vie et n'initialise que
  `CacheService` et `RpcGateService`. Conséquences : la couche HTTP de Nest (intercepteurs,
  en-têtes) n'est pas rejouée ; le code est transpilé à la volée, pas le `dist` construit.
  Contrôle de fidélité : réglage éteint, la réponse du harnais est celle de DEV.
- `get_gamme_page_data_cached` est `VOLATILE` : elle reconstruit le cache en base quand la
  ligne d'une gamme manque ou est périmée (migration `20261105_gamme_page_cached_volatile.sql`).
  L'essai l'a appelée comme DEV le fait à chaque page hors cache Redis ; l'état de ces trois
  lignes n'a pas été relu (pas de lecture SQL dans ce mandat).
- Le cas « fiche servie » (C2) n'est pas observé en L3 : aucune des trois gammes ne passe la règle.

## Tableau gamme par gamme

Colonne « export » : calcul hors ligne par `tableau-gammes.cjs`, fonctions du module appliquées
à `exports/seo/gamme/<alias>.json` du WIKI (`origin/main` à `e512d57`, exports identiques à
ceux de `70df34d`), contre le corps servi par DEV. Cinq gammes ont un export ; les autres
gammes n'ont pas de fiche exportée et tombent en `PROJECTION_ABSENT`.

| gamme | export WIKI : blocs, sections reprises, texte | corps servi : texte, questions | décision hors ligne | décision observée en base (L3) |
|---|---|---|---|---|
| filtre-a-huile (7) | 12 blocs, 5 reprises, 1 729 ; FAQ sans question structurée | 7 571, 6 | repli, plus pauvre | repli `POORER_THAN_SERVED` (1 729) |
| filtre-a-air (8) | 2 blocs (`maintenance`, `related`), 0 reprise | 6 216, 4 | repli, incomplète | repli `MAPPER_INCOMPLETE` |
| plaquette-de-frein (402) | 11 blocs, 5 reprises, 1 654 ; FAQ sans question structurée | 7 652, 5 | repli, plus pauvre | repli `PROJECTION_ABSENT` : l'export existe, la projection n'est pas en base |
| filtre-a-carburant (9) | 0 bloc | 2 261, 2 | repli, incomplète | non essayée |
| filtre-d-habitacle (424) | 0 bloc | 1 610, 1 | repli, incomplète | non essayée |

Même en reprenant tous les blocs des trois rôles, les fiches restent sous le corps servi
(3 318 et 3 074 caractères de Markdown brut contre 7 571 et 7 652) : la table de reprise du
module ne change pas l'issue.

Constats remontés, sans correction dans ce mandat :

- 09 : l'export de `filtre-a-air` porte le fait `pg_id` = 510 alors que la page servie de
  cette gamme est la 8 ; l'export de `plaquette-de-frein` (généré le 2026-10-21) n'a pas de
  projection active en base.
- 06 et 09 : pour qu'une gamme passe, les sections reprises de sa fiche doivent atteindre le
  volume du corps servi, et la FAQ doit être écrite en questions structurées (`## question`)
  en nombre au moins égal à celui de la page.

## Retour arrière

`SEO_PROJECTION_READ_V1=false`, ou retrait du jeton `R1_ROUTER@gamme:<alias>` de
`SEO_PROJECTION_READ_CANARY`, puis redémarrage : la page relit son corps actuel sous ses clés
de cache d'origine. Aucune migration, aucune donnée écrite.
