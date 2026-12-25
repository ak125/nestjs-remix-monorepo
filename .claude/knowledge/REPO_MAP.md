---
title: Repository Map
kind: registry-index
generated_at: "1970-01-01T00:00:00.000Z"
source: audit/registry/canonical.json
source_sha256: 63046eec9149c6a5ea11cc7765d39d088a186eb0705ca41eaf346a02ee9dab6d
schema_version: "1.0.0"
do_not_edit: true   # généré par scripts/registry/build-llm-repo-map.js (ADR-058 PR-F)
---

# Repository Map

> **LLM entrypoint** (ADR-058) : pour répondre à toute question « qui possède X » / « quel domaine » / « où vit Y », **lire ce fichier d'abord** puis fall-back grep si non couvert.

> **Source de vérité** = couple Layer 1 auto + Layer 2 overlay manuel. Ce fichier est une **projection canonique générée** depuis `audit/registry/canonical.json` — JAMAIS l'éditer à la main.

## Statistiques globales

| Layer | Count |
|---|---|
| Files (Layer 1) | 3546 |
| DB tables (Layer 1) | 321 |
| DB RPC (Layer 1) | 278 |
| Dependencies (Layer 1) | 237 |
| Runtime entrypoints (Layer 1) | 1026 |

Source sotFingerprint: `bc6517f35da0`.

## Comment l'utiliser

1. Identifier le **domaine** D1..D16 (voir ci-dessous)
2. Lire `audit/registry/canonical.json` pour la query précise (programmatique)
3. Lire `.claude/knowledge/modules/<module>.md` pour la prose détaillée
4. Fall-back grep si question hors registry

## Domaines (D1..D16 + UNKNOWN)

### D1 — Catalog Core

- **Files**: 92 (service=53, controller=21, test=14, config=4)
- **Runtime entrypoints**: 60
- **Top owners**: @ak125/catalog-team (92)
- **Knowledge prose**: [`catalog`](modules/catalog.md), [`gamme-rest`](modules/gamme-rest.md), [`products`](modules/products.md)
- **Status**: LIVE=75, UNKNOWN=17

### D2 — Legacy/XTR Migration

- **Files**: 285 (test=267, service=13, config=4, controller=1)
- **Runtime entrypoints**: 5
- **Top owners**: @ak125 (269), __unassigned__ (16)
- **Knowledge prose**: [`rm`](modules/rm.md)
- **Status**: LEGACY=8, LIVE=8, UNKNOWN=269

### D3 — SEO & Sitemap

- **Files**: 459 (service=222, test=145, controller=34, config=32, script=26)
- **Runtime entrypoints**: 170
- **Top owners**: @ak125/seo-team (459)
- **Knowledge prose**: [`merchant-center`](modules/merchant-center.md), [`seo`](modules/seo.md), [`seo-control-plane`](modules/seo-control-plane.md), [`seo-logs`](modules/seo-logs.md), [`seo-monitoring`](modules/seo-monitoring.md), [`seo-shadow-observatory`](modules/seo-shadow-observatory.md)
- **Status**: LIVE=229, UNKNOWN=230

### D4 — Vehicle / Compatibility

- **Files**: 120 (service=68, test=34, config=12, controller=6)
- **Runtime entrypoints**: 47
- **Top owners**: @ak125/vehicle-team (79), @ak125 (41)
- **Knowledge prose**: [`diagnostic-engine`](modules/diagnostic-engine.md), [`mcp-validation`](modules/mcp-validation.md), [`vehicle-context`](modules/vehicle-context.md), [`vehicles`](modules/vehicles.md)
- **Status**: LIVE=72, UNKNOWN=48

### D5 — Blog / Content

- **Files**: 51 (service=34, test=11, controller=6)
- **Runtime entrypoints**: 26
- **Top owners**: @ak125/content-team (51)
- **Knowledge prose**: [`blog`](modules/blog.md)
- **Status**: LIVE=33, UNKNOWN=18

### D6 — RAG & AI Engine

- **Files**: 74 (service=57, config=11, controller=5, test=1)
- **Runtime entrypoints**: 39
- **Top owners**: @ak125/rag-team (74)
- **Knowledge prose**: [`agentic-engine`](modules/agentic-engine.md), [`ai-content`](modules/ai-content.md), [`rag-knowledge-bootstrap`](modules/rag-knowledge-bootstrap.md), [`rag-proxy`](modules/rag-proxy.md), [`upload`](modules/upload.md)
- **Status**: LIVE=72, UNKNOWN=2

### D7 — Knowledge Graph & Diagnostic

- **Files**: 6 (service=4, controller=1, config=1)
- **Runtime entrypoints**: 1
- **Top owners**: @ak125 (6)
- **Knowledge prose**: [`knowledge-graph`](modules/knowledge-graph.md)
- **Status**: LIVE=5, UNKNOWN=1

### D8 — Read Model / Serving (RM)

- **Files**: 975 (config=482, route=248, service=180, controller=39, test=26)
- **Runtime entrypoints**: 346
- **Top owners**: @ak125/frontend-team (705), @ak125/admin-team (270)
- **Knowledge prose**: [`admin`](modules/admin.md), [`staff`](modules/staff.md)
- **Status**: LIVE=507, UNKNOWN=468

### D9 — Import / ETL / Normalisation

- **Files**: 21 (service=15, test=5, config=1)
- **Runtime entrypoints**: 8
- **Top owners**: @ak125 (21)
- **Status**: LIVE=9, UNKNOWN=12

### D10 — Quality, Monitoring & Observabilité

- **Files**: 45 (service=26, test=11, controller=7, config=1)
- **Runtime entrypoints**: 24
- **Top owners**: @ak125 (45)
- **Knowledge prose**: [`analytics`](modules/analytics.md), [`dashboard`](modules/dashboard.md), [`errors`](modules/errors.md), [`health`](modules/health.md), [`observability`](modules/observability.md)
- **Status**: LIVE=34, UNKNOWN=11

### D11 — Commerce & Users

- **Files**: 369 (service=224, test=98, controller=42, config=5)
- **Runtime entrypoints**: 139
- **Top owners**: @ak125 (161), @ak125/payments-team (117), @ak125/auth-team (79)
- **Knowledge prose**: [`cart`](modules/cart.md), [`invoices`](modules/invoices.md), [`messages`](modules/messages.md), [`orders`](modules/orders.md), [`payments`](modules/payments.md), [`suppliers`](modules/suppliers.md), [`support`](modules/support.md), [`users`](modules/users.md)
- **Status**: LIVE=215, UNKNOWN=154

### D12 — Marketing & Video

- **Files**: 83 (service=62, controller=12, config=5, test=4)
- **Runtime entrypoints**: 39
- **Top owners**: @ak125/marketing-team (83)
- **Knowledge prose**: [`commercial`](modules/commercial.md), [`marketing`](modules/marketing.md), [`promo`](modules/promo.md)
- **Status**: LIVE=53, UNKNOWN=30

### D13 — Config & System

- **Files**: 278 (script=106, service=77, config=54, test=41)
- **Runtime entrypoints**: 16
- **Top owners**: @ak125 (278)
- **Status**: LIVE=94, UNKNOWN=184

### D14 — Gamme Aggregates & V-Level

- **Files**: 35 (service=19, test=10, controller=4, config=2)
- **Runtime entrypoints**: 19
- **Top owners**: @ak125/seo-team (35)
- **Knowledge prose**: [`admin`](modules/admin.md), [`substitution`](modules/substitution.md)
- **Status**: LIVE=23, UNKNOWN=12

### D15 — Security & Governance

- **Files**: 409 (test=253, service=90, script=63, config=2, controller=1)
- **Runtime entrypoints**: 3
- **Top owners**: @ak125 (409)
- **Knowledge prose**: [`bot-guard`](modules/bot-guard.md)
- **Status**: LIVE=59, UNKNOWN=350

### D16 — Maintenance

- **Files**: 1 (service=1)
- **Runtime entrypoints**: 1
- **Top owners**: @ak125 (1)
- **Knowledge prose**: [`maintenance`](modules/maintenance.md)
- **Status**: LIVE=1

### UNKNOWN — Unknown (overlay non résolu)

- **Files**: 243 (service=149, config=57, controller=20, script=14, test=3)
- **DB tables**: 321
- **DB RPC**: 278
- **Runtime entrypoints**: 83
- **Top owners**: __unassigned__ (243)
- **Knowledge prose**: [`config`](modules/config.md), [`layout`](modules/layout.md), [`mcp-validation`](modules/mcp-validation.md), [`metadata`](modules/metadata.md), [`navigation`](modules/navigation.md), [`search`](modules/search.md), [`shipping`](modules/shipping.md), [`suppliers`](modules/suppliers.md), [`system`](modules/system.md)
- **Status**: LIVE=140, UNKNOWN=103

## Voir aussi

- [README.md](README.md) — index navigation knowledge
- [`audit/registry/canonical.json`](../../audit/registry/canonical.json) — SoT machine-readable
- [`.spec/00-canon/repository-registry/`](../../.spec/00-canon/repository-registry/) — Layer 2 overlay manuel
- ADR-058 (vault) — Repository Control Plane V1
