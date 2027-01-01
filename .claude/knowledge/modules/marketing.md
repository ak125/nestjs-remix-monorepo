---
module: marketing
sources:
- backend/src/modules/marketing
last_scan: '2026-10-02'
primary_files:
- backend/src/modules/marketing/controllers/marketing-backlinks.controller.ts
- backend/src/modules/marketing/controllers/marketing-briefs.controller.ts
- backend/src/modules/marketing/controllers/marketing-content-roadmap.controller.ts
- backend/src/modules/marketing/controllers/marketing-dashboard.controller.ts
- backend/src/modules/marketing/controllers/marketing-pipeline.controller.ts
- backend/src/modules/marketing/controllers/marketing-social-posts.controller.ts
- backend/src/modules/marketing/dto/marketing-brief.dto.ts
- backend/src/modules/marketing/dto/marketing-workbench.dto.ts
depends_on:
- DatabaseModule
- AiContentModule
---

# Module Marketing

## Rôle
<!-- À compléter à la main : 1–3 phrases sur ce que fait ce module, pourquoi il existe. -->
_Section à rédiger._

<!-- AUTO-GENERATED (refresh-knowledge.py — ne pas éditer sous cette ligne) -->

### Exports publics du module
- `MarketingDataService`
- `MarketingHubDataService`
- `UTMBuilderService`

### Providers (top 15)
- `MarketingDataService`
- `MarketingDashboardService`
- `MarketingBacklinksService`
- `MarketingContentRoadmapService`
- `MarketingHubDataService`
- `UTMBuilderService`
- `WeeklyPlanGeneratorService`
- `MultiChannelCopywriterService`
- `BrandComplianceGateService`
- `PublishQueueService`
- `MarketingBriefsService`

### Fichiers primaires
- [backend/src/modules/marketing/controllers/marketing-backlinks.controller.ts](../../../backend/src/modules/marketing/controllers/marketing-backlinks.controller.ts)
- [backend/src/modules/marketing/controllers/marketing-briefs.controller.ts](../../../backend/src/modules/marketing/controllers/marketing-briefs.controller.ts)
- [backend/src/modules/marketing/controllers/marketing-content-roadmap.controller.ts](../../../backend/src/modules/marketing/controllers/marketing-content-roadmap.controller.ts)
- [backend/src/modules/marketing/controllers/marketing-dashboard.controller.ts](../../../backend/src/modules/marketing/controllers/marketing-dashboard.controller.ts)
- [backend/src/modules/marketing/controllers/marketing-pipeline.controller.ts](../../../backend/src/modules/marketing/controllers/marketing-pipeline.controller.ts)
- [backend/src/modules/marketing/controllers/marketing-social-posts.controller.ts](../../../backend/src/modules/marketing/controllers/marketing-social-posts.controller.ts)
- [backend/src/modules/marketing/dto/marketing-brief.dto.ts](../../../backend/src/modules/marketing/dto/marketing-brief.dto.ts)
- [backend/src/modules/marketing/dto/marketing-workbench.dto.ts](../../../backend/src/modules/marketing/dto/marketing-workbench.dto.ts)

<!-- END AUTO-GENERATED -->

## Pourquoi
<!-- À compléter à la main : contraintes architecturales, décisions historiques, trade-offs. -->
_Section à rédiger._

## Gotchas

### Backlinks — deux tables distinctes, ne pas confondre

Le repo a **deux tables backlinks** qui répondent à deux questions différentes :

| Table | Module | Source | Statut runtime | Quoi |
|---|---|---|---|---|
| `__marketing_backlinks` | `marketing/` (ce module) | CRUD manuel | **Peuplée (~122 rows constatées 2026-05-24)** | Pilotage outreach : campaign_id, anchor_type, da_score, status (`pending`, `live`, `lost`…) |
| `__seo_gsc_links_weekly` | `seo-monitoring/` (autre module) | Pipeline auto via `GscLinksFetcherService` | **0 rows par design** | Snapshot hebdo GSC top backlinks — VIDE par limitation Google API publique |

- L'UI admin `/admin/marketing/backlinks` lit `__marketing_backlinks` via `MarketingDataService.getBacklinks()` ([marketing-data.service.ts:43](../../../backend/src/modules/marketing/services/marketing-data.service.ts)), **pas** `__seo_gsc_links_weekly`.
- Si un dump GSC manuel (export web) doit être ingéré, c'est dans `__marketing_backlinks` via `POST /api/admin/marketing/backlinks` (CRUD) ou bulk via `MarketingBacklinksService.bulkImport()`.

### Pipeline `__seo_gsc_links_weekly` — vide intentionnellement

`GscLinksFetcherService` ([gsc-links-fetcher.service.ts](../../../backend/src/modules/seo-monitoring/services/gsc-links-fetcher.service.ts)) :

- Tourne **chaque jour à 02:00 UTC** (worker BullMQ queue `seo-monitor`, processor `seo-daily-fetch.processor.ts`).
- L'API Google Search Console v1 publique **n'expose pas** d'endpoint `listBacklinks` / top linking sites.
- Le service ne collecte rien et ne journalise aucun run : il rend l'avertissement `collector_not_implemented`, et le job quotidien rapporte la source `gsc_links` « ignorée » (`skipped`) avec cette raison.
- Jusqu'au 2026-11-12, il appelait `sc.sites.list({})` puis journalisait `ingestion_run_completed` à 0 ligne, avec le warning `gsc_links_endpoint_not_publicly_available_v1__use_bulk_export_or_v2_dataforseo`. La santé des sources lisait ce run comme un succès récent ; ces lignes historiques restent dans `__seo_event_log`.
- Table vide : **intentionnel et documenté** dans le code. Pas un bug.
- Pas de fournisseur payant : DataForSEO et tout équivalent facturable sont exclus, même en essai (Marwane, 2026-12-30). Voie gratuite : export manuel du rapport Liens, lu par [backlinks-gsc](../../../scripts/analytics/backlinks-gsc.md).

**Anti-pattern à éviter** : ouvrir une PR pour « réparer » l'ingestion `__seo_gsc_links_weekly`. Vérifier d'abord le résultat du job quotidien : source `gsc_links` en `skipped` avec `collector_not_implemented`, c'est attendu. Dans `__seo_event_log WHERE payload->>'source' = 'gsc_links'`, l'absence de run récent est attendue elle aussi ; les runs antérieurs portent le warning `gsc_links_endpoint_not_publicly_available_v1__*`. Verdict empirique 2026-05-24, mis à jour 2026-11-12.

### Schémas distincts

`__marketing_backlinks` (CRUD) : `id (int)`, `campaign_id`, `source_url`, `source_domain`, `target_url`, `anchor_text`, `anchor_type`, `link_type`, `status`, `da_score`, `dr_score`, `first_seen`, `last_checked`, `source_category`, `notes`, `created_at`, `updated_at`.

`__seo_gsc_links_weekly` (snapshot GSC) : `snapshot_date`, `source_domain`, `source_url`, `target_url`, `anchor_text` (cf. ADR-025 + migration `20260425_seo_observability_timeseries.sql`).

## Références

- **ADR-025** SEO Department Architecture (vault) — déclaration `__seo_gsc_links_weekly` + report V2 paid provider
- **ADR-045** SEO Monitoring Cron v0 (vault) — chaîne `payload->>source IN ('gsc', 'ga4', 'cwv', 'gsc_links')` dans `__seo_event_log`
- **Migration** [20260425_seo_observability_timeseries.sql](../../../backend/supabase/migrations/20260425_seo_observability_timeseries.sql) — création `__seo_gsc_links_weekly`
- **Migration** [20260430_marketing_layer_phase1.sql](../../../backend/supabase/migrations/20260430_marketing_layer_phase1.sql) — création `__marketing_backlinks`
- **Service auto** [GscLinksFetcherService](../../../backend/src/modules/seo-monitoring/services/gsc-links-fetcher.service.ts) (seo-monitoring)
- **Service CRUD** [MarketingBacklinksService](../../../backend/src/modules/marketing/services/marketing-backlinks.service.ts) (ce module)
- **Controller CRUD** [MarketingBacklinksController](../../../backend/src/modules/marketing/controllers/marketing-backlinks.controller.ts) `/api/admin/marketing/backlinks`
- **UI admin** [admin.marketing.backlinks.tsx](../../../frontend/app/routes/admin.marketing.backlinks.tsx)
- **Audit trail runtime** `__seo_event_log` (table) — filter `payload->>'source' = 'gsc_links'` pour voir les runs quotidiens et leurs warnings
