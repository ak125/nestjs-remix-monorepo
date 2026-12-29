# Règles SEO Batch

S'applique aux runs depuis `workspaces/seo-batch/`. Complète (sans les remplacer) les règles génériques monorepo (`/opt/automecanik/app/CLAUDE.md`).

## Sources de vérité

- **Contenu SEO** : sources WIKI validées et leurs projections autorisées (ADR-031/046). RAG est consommateur chatbot, jamais source de génération SEO. Ne jamais inventer du contenu métier depuis le LLM.
- **DB Supabase** via MCP (`mcp__supabase__execute_sql` ou `mcp__claude_ai_Supabase__execute_sql`). Tables : `__seo_*`, `__rag_*`, `__pg_*`, `__diag_*`, `__blog_*`. Pas de DROP/TRUNCATE sans validation humaine.
- **Recettes historiques** (V-Level, KW pipeline, gamme audit) : archive `ak125/governance-vault` (`ledger/knowledge/`, `ledger/rules/rules-seo-*.md`), en lecture seule. Elles expliquent ; ce qui fait foi est le code et le journal des principes (`.claude/governance/journal-des-principes.md`, racine du monorepo).

## Pièges DB connus

- `gamme_aggregates` (241 lignes, RLS active) : **jamais caster `sgc_id` en `timestamptz`**. Utiliser `sg_updated_at` pour les filtres temporels.
- **V-Level v5.0** : T = keywords, V = vehicles. V3 = champion, V4 = rest, V5 = sibling, V2 = top10. Le script canon est `scripts/seo/rebuild-type-vlevel.py` (recalculate_vlevel.py est un ancien script archivé).
  - ℹ️ **Réf à jour** : `audit/levels-doctrine-cgc-vs-vlevel-2026-06-04.md` + invariants `@repo/seo-roles` (`vlevel-invariants.ts`). Précisions owner 2026-06-05 : **V5 = union siblings + enfants** (pas seulement frères) ; `v_level` sert le **classement marketing FR**, à ne pas confondre avec `cgc_level` (maillage public). `rebuild-type-vlevel.py` est un **projecteur** (`__seo_keywords → __seo_type_vlevel`), PAS le calculateur des règles V.
- **Vehicles** : 53 959 types, dont 30 502 legacy (`< 60000`, intacte) + 23 457 remappés (`60000-83456`, noindex). Ne pas mélanger les ranges.
- **Gammes G1/G2** : 232 gammes éligibles via vue `__pg_gammes` (exclut pg_level=0 + G3/G4 orphelines), 100 % avec alias.

## V-Level / KW pipeline

- Imports KW : un seul point d'entrée, `scripts/seo/import_seo_keywords_raw.py`, depuis RAW et fermé en base partagée (P53, `docs/seo/import-mesures-seo-raw.md`). Les anciens scripts refusent d'écrire. Rapprochement véhicule : utiliser **les RPC SQL** `match_keyword_text_to_vehicle(p_text)` et `_batch(text[])` (PR monorepo #132, 2026-04-23). **Ne plus** ajouter de regex hardcodées pour les véhicules anciens (2cv, 4l, c15, espace, xantia, saxo, etc.).
- Si les rejets dépassent 5 % du volume, l’option `--suggest-aliases` est obligatoire avec `scripts/seo/import-gads-kp.py --dry-run`. Les [règles historiques R-SEO-KW-01 à 05](https://github.com/ak125/governance-vault/blob/b2e712791bee17c192acc5d04ed2ee1bd88488f1/ledger/rules/rules-seo-kw-import.md) sont archivées dans `ak125/governance-vault/ledger/rules/rules-seo-kw-import.md`.
- Rejets ≥ 50 % d'un volume = check **cross-gamme scope** obligatoire (R-SEO-KW-06).
- `RAG_ONLY_ENRICHED` est un statut **PASS** (pas un BLOCK). Vue `v_kw_pipeline_status` distingue FULLY / RAG_ONLY / NO_CSV (147/232 gammes G1/G2 sont RAG_ONLY, 19 FULLY, 66 NO_CSV — chiffres 2026-04-25).

## Anti-patterns SEO

- **Pas de scrape "parts-feed"** (catalogue fournisseur) sans recipe canon. Termes neutres uniquement dans nouveaux fichiers (jamais "tecdoc" dans contenus créés ici).
- **Pas de commit de contenu seedé** — toute génération R1-R8 doit s'appuyer sur WIKI validée + KW DB, pas sur l'imagination du LLM.
- **Pas de trigger sitemap** (`POST /api/sitemap/v10/generate-all`) sans validation explicite. Incident 2026-04-18.
- **R7 vs R8** : R7 = hub marque transversal. R8 = page véhicule (modele/motorisation/type_id). Ne **jamais** dériver R8 vers une page gamme.

## Contrat de sortie agents

`.claude/canon-mirrors/agent-exit-contract.md` (depuis ce workspace) — règle non-négociable applicable à tous les agents R*.
