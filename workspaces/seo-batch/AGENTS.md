# AGENTS.md — `workspaces/seo-batch/` ownership canon

> **Phase 1 PR-C** du plan refondation R-stack. Définit **1 LIVE générateur par rôle R0-R8** + liste les 5 déviants à archiver. Implémente [[ADR-046-r-stack-single-generator-and-layers]] + [[ADR-047-seo-role-contracts-as-code]].
>
> Historique (décisions 72 et 73) : les ADR citées dans ce fichier sont des archives du vault ; elles expliquent une décision sans être normatives. Une règle est en vigueur si le journal des principes la reprend (`../../.claude/governance/journal-des-principes.md`) : ADR-046 et ADR-047 → P12 (un seul générateur par rôle, encore une cible) ; ADR-031 → P10 et P11. ADR-027 et ADR-050 n'y ont aucun principe : leurs règles restent écrites ici, écart à trancher par l'owner (issue #2232).

## Règle d'ownership

Chaque rôle R0..R8 a **un seul agent / service / skill canon LIVE**. Tout autre générateur est soit `DEPRECATED` (sunset documenté) soit `ARCHIVED` (déplacé en `archive/`).

Référentiel comportemental : **`packages/seo-role-contracts/`**, présent dans le dépôt. Vérifier le contrat et son consommateur pour le rôle concerné ; sa présence ne prouve pas son branchement runtime.

---

## Tableau ownership R0-R8 (état 2026-05-07)

| Rôle | Générateur LIVE | Type | Fichier | Contract (Phase 2) |
|------|-----------------|------|---------|---------------------|
| **R0_HOME** | _aucun enricher dédié_ (l'accueil renvoie vers R1, R2, R3, R7, R8 et l'outil `/diagnostic-auto`, cf. `.spec/00-canon/role-matrix.md` § R0) | — | — | `packages/seo-role-contracts/src/contracts/r0.ts` |
| **R1_ROUTER** | _aucun_ (retiré 2026-07) | — | — | `r1.ts` |
| **R2_PRODUCT** | _aucun_ (retiré 2026-11) | — | — | `r2.ts` |
| **R3_CONSEILS** | _aucun_ (retiré 2026-07) | — | — | `r3.ts` |
| **R4_REFERENCE** | `R4ContentEnricherService` | NestJS service | `backend/src/modules/admin/services/r4-content-enricher.service.ts` | `r4.ts` |
| **R6_GUIDE_ACHAT** | `BuyingGuideEnricherService` | NestJS service | `backend/src/modules/admin/services/buying-guide-enricher.service.ts` | `r6.ts` |
| **R7_BRAND** | `R7BrandEnricherService` | NestJS service | `backend/src/modules/admin/services/r7-brand-enricher.service.ts` | `r7.ts` |
| **R8_VEHICLE** | `R8VehicleEnricherService` | NestJS service | `backend/src/modules/admin/services/r8-vehicle-enricher.service.ts` | `r8.ts` |

**Note R5** : déprécié par [[ADR-027-r5-consolidation-into-r3-s2-diag]]. Aucun générateur LIVE.

**Note R1** : les deux producteurs RAG→R1 (`R1EnricherService` slots DB, `R1ContentFromRagService` page HTML) ont été **retirés** — le RAG n'a aucune autorité d'écriture contenu (ADR-031/046). Les lignes `__seo_r1_gamme_slots` existantes restent **servies en lecture** ; aucun producteur WIKI→R1 n'existe encore. Méthode canon de production : skill `seo-content-loop` (NO-RAG).

---

## Skills Claude Code complémentaires (pas de génération canon)

Les agents `.claude/agents/` de ce workspace orchestrent le LLM Claude Code pour les cas où le 0-LLM template ne suffit pas (richesse des sources WIKI validées insuffisante, content polish). Ils consomment toujours le contract R\* (Phase 2) en runtime, ne dupliquent pas la logique.

| Agent | Rôle ciblé | Usage |
|-------|------------|-------|
| `r1-content-batch.md` | R1_ROUTER | **NEUTRALISÉ** (2026-07-19) — agent inerte, redirige vers `seo-content-loop` |
| `conseil-batch.md` | R3_CONSEILS | **NEUTRALISÉ** (2026-07-19) — agent inerte, redirige vers `seo-content-loop` |
| `r4-content-batch.md` | R4_REFERENCE | **NEUTRALISÉ** (2026-10-05) — agent inerte, redirige vers `seo-content-loop` |
| `r6-content-batch.md` | R6_GUIDE_ACHAT | **NEUTRALISÉ** (2026-07-19) — agent inerte, redirige vers `seo-content-loop` |
| `r7-brand-rag-generator.md` | R7_BRAND | **NEUTRALISÉ** (2026-07-19) — agent inerte, redirige vers `wiki-proposal-writer` |
| `keyword-planner.md` | tous | Génère `__seo_r{N}_keyword_plan` depuis Google Ads CSV |
| `agentic-planner.md` / `agentic-critic.md` / `agentic-solver.md` | meta | Orchestration multi-rôles, audit cross-cutting |

---

## DEPRECATED (sunset 2026-06-07)

5 générateurs déviants à archiver via Phase 6 PR-V (cf. plan Action 6 lock canonical) :

| Path | Type | Raison sunset | Remplacement |
|------|------|---------------|--------------|
| `scripts/seo/generate-content-r1.py` | Python script | Anthropic API direct (non-canon, hors gouvernance rate-limit) | Skill `seo-content-loop` (NO-RAG) — `R1EnricherService` retiré 2026-07 |
| `scripts/rag/rag-enrich-from-web-corpus.py` | Python script | Écrit `rag/knowledge/` direct (bypass wiki/exports — viole ADR-031) | Phase 3B PR-O `wiki-to-rag-exporter.py` |
| `scripts/seo/materialize-db-to-md.py` | Python script | Écrit `rag/knowledge/diagnostic/` direct | Phase 3B promotion gate |
| `workspaces/seo-batch/.claude/agents/phase5-vague{4,5,6}-*.md` | Claude Code agent | Curation humaine direct rag/ (avant pivot ADR-033) | Phase 3A PR-K `legacy-rag-importer.py` (passage par wiki/proposals/) |
| `scripts/seo/r7-brand-rag-generator-legacy.py` | Python script (legacy) | Override sync brands canon (PR vault #19) | Sync canon `automecanik-wiki/exports/rag/constructeurs/` |

**Action archivage** : `git mv <path> archive/2026-06/<path>` en PR-V (Phase 6).

---

## ARCHIVED (déjà déplacés)

Aucun pour l'instant. Ce tableau sera peuplé par Phase 6 PR-V.

---

## Refs

Les ADR ci-dessous sont des archives du vault (décision 73), non normatives.

- [[ADR-046-r-stack-single-generator-and-layers]] — cadre L0-L5 + 1 générateur par rôle
- [[ADR-047-seo-role-contracts-as-code]] — contract package SoT comportemental
- [[ADR-050-quality-history-and-drift-detection]] — observabilité enrichers
- Plan : `/home/deploy/.claude/plans/je-remarque-une-faiblesse-eventual-flamingo.md` Phase 1 PR-C
- Memory : `feedback_no_bricolage_clean_layer.md`, `feedback_canon_rule_live_iff_adr_accepted.md` (historique : contraire à la règle de vigueur du journal, décision 72)
