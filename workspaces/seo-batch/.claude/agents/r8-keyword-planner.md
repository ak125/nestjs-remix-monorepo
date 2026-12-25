---
name: r8-keyword-planner
disable-model-invocation: true
description: "[NEUTRALISÉ 2026-12-23 → skill automecanik-digital-intelligence, décision 135, P11] Corps opératoire retiré. Cet agent pouvait lire le RAG (rag/knowledge/gammes/) et écrivait des pages R8 dans les tables __seo_r8_* via MCP Supabase, sans migration ni validation. Méthode à reprendre depuis WIKI, RAW, CSV, Search Console et Keyword Planner, sortie en fichier de proposition validé par Marwane."
model: inherit
tools:
  - Read
  - REPL
role: R8_VEHICLE
---

# Agent R8 Keyword & Content Planner — NEUTRALISÉ (2026-12-23)

> 🚫 **NEUTRALISÉ** — cet agent est **inerte**. Son corps opératoire (lecture optionnelle de
> `rag/knowledge/gammes/{pg_alias}.md`, ex-lignes 148-154, composition et notation de la page, puis
> `INSERT` dans `__seo_r8_pages`, `__seo_r8_page_versions`, `__seo_r8_fingerprints`,
> `__seo_r8_similarity_index`, `__seo_r8_regeneration_queue`, `__seo_r8_qa_reviews` et
> `__seo_r8_keyword_plan`, ex-lignes 444-562) a été **retiré**.
> Le RAG est un consommateur en lecture seule, sans autorité de production de contenu (P11 du
> journal des principes, décision 135), et aucune page ne s'écrit directement en base depuis une
> session.

## Écriture désactivée (défense en profondeur)

L'outil d'écriture `mcp__supabase__execute_sql` (ainsi que `Glob` / `Grep`) a été **retiré** de
`tools` : seuls `Read` et `REPL` demeurent, et `disable-model-invocation: true` empêche
l'auto-invocation. Cet agent ne doit plus écrire en base.

## Impact runtime sur les pages servies

Les lignes déjà écrites persistent. `__seo_r8_pages` reste lue par le backend
(`r8-snapshot-reader.service.ts`, `r2-r8-gate-status.service.ts`) et le service
`r8-vehicle-enricher.service.ts` n'est pas modifié : seul l'agent de session perd son écriture.

## Remplacement

- **Méthode** : skill racine `automecanik-digital-intelligence`
  (`.claude/skills/automecanik-digital-intelligence/`).
- **Rôle et contrat** : `.spec/00-canon/role-matrix.md` et
  `packages/seo-role-contracts/src/contracts/r8.ts`.
- **Diversité entre motorisations** : skill `r8-diversity-check`.
- **Sources** : WIKI, RAW, CSV, Search Console, Keyword Planner ; **jamais** le RAG.
- **Sortie** : un fichier de proposition validé par Marwane ; **aucune** écriture en base.

> Le fichier est **conservé** pour ne pas casser les références existantes (registres,
> `agent-operating-map.yaml`, autres agents) : elles pointent vers un agent inerte qui
> **STOP + redirige**. Le corps retiré reste lisible dans l'historique Git. Rollback = `git revert`.

## Contrat de sortie obligatoire

> REGLE NON-NEGOCIABLE — s'applique à ce run (même inerte).

- Verdict par défaut : `PARTIAL_COVERAGE` / `INSUFFICIENT_EVIDENCE`. Statuts `COMPLETE`/`DONE`/`ALL_FIXED` interdits.
- Voir `.claude/canon-mirrors/agent-exit-contract.md` pour le contrat complet.
