---
name: brief-enricher
disable-model-invocation: true
description: "[NEUTRALISÉ 2026-12-11 → skill automecanik-digital-intelligence (PR #2323), décision 135, P11] Corps opératoire retiré. Cet agent lisait le RAG (/opt/automecanik/rag/knowledge/) puis écrivait dans __seo_page_brief via MCP Supabase — direction RAG→source de contenu interdite. Méthode à reprendre depuis WIKI, RAW, CSV, Search Console et Keyword Planner, sortie en fichier de proposition validé par Marwane."
model: inherit
tools:
  - Read
  - REPL
role: FOUNDATION
---

# Agent Brief-Enricher v2 (Stage 2 pipeline SEO) — NEUTRALISÉ (2026-12-11)

> 🚫 **NEUTRALISÉ** — cet agent est **inerte**. Son corps opératoire (lecture de `rag/knowledge/gammes/{pg_alias}.md` (ex-lignes 93-96 ; `must_not_contain`, `confusion_with`, FAQ aux ex-lignes 161-201), puis `INSERT` / `UPDATE` dans `__seo_page_brief` (ex-lignes 255-280)) a été **retiré**.
> C'était la direction **RAG→source de contenu interdite** : le RAG est un consommateur en lecture
> seule, sans autorité de production de contenu (P11 du journal des principes, décision 135 ;
> origine ADR-031 / ADR-046).

## Écriture désactivée (défense en profondeur)

L'outil d'écriture `mcp__supabase__execute_sql` (ainsi que `Glob` / `Grep`) a été **retiré** de
`tools` : seuls `Read` et `REPL` demeurent, et `disable-model-invocation: true` empêche
l'auto-invocation. Cet agent ne doit plus écrire en base.

## Impact runtime sur les pages servies

`__seo_page_brief` n'est lue par **aucune page servie** (absente de `SERVED_TABLES`). Lecteurs : `page-brief.service.ts`, `brief-template.service.ts` et `buying-guide-enricher.service.ts` (contrôleurs admin et d'enrichissement interne), `scripts/seo/build-keyword-clusters.ts`. Les lignes déjà écrites persistent ; un enrichissement admin ultérieur peut encore les lire.

Aucun runner cron/CI n'invoque cet agent (dispatch à la demande) et aucun appel n'a été observé
dans les traces de session disponibles.

## Remplacement (prévu, non encore en vigueur)

- **Méthode** : les références `references/seo-pages.md`, `references/collecte.md`, `references/gamme.md` du skill racine `automecanik-digital-intelligence` (`.claude/skills/automecanik-digital-intelligence/`, PR #2323, **pas encore fusionnée** : tant qu'elle ne l'est pas, ce chemin n'existe pas sur `main`).
- **Règles déterministes** : `packages/seo-role-contracts/src/contracts/r3.ts`, `r4.ts`, `r6.ts` (rôles visés par les briefs), avec tests sous `packages/seo-role-contracts/src/__tests__/`.
- **Sources** : WIKI, RAW, CSV, Search Console, Keyword Planner ; **jamais** le RAG.
- **Sortie** : un fichier de proposition validé par Marwane ; **aucune** écriture en base.

> Le transfert de ce savoir fait l'objet d'un mandat séparé, après la fusion de la PR #2323.
> Le fichier est **conservé** pour ne pas casser les références existantes (registres,
> `agent-operating-map.yaml`, autres agents) : elles pointent vers un agent inerte qui
> **STOP + redirige**. Le corps retiré reste lisible dans l'historique Git. Rollback = `git revert`.

## Contrat de sortie obligatoire

> REGLE NON-NEGOCIABLE — s'applique à ce run (même inerte).

- Verdict par défaut : `PARTIAL_COVERAGE` / `INSUFFICIENT_EVIDENCE`. Statuts `COMPLETE`/`DONE`/`ALL_FIXED` interdits.
- Voir `.claude/canon-mirrors/agent-exit-contract.md` pour le contrat complet.
