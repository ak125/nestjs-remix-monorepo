---
name: research-agent
disable-model-invocation: true
description: "[NEUTRALISÉ 2026-12-23 → skill automecanik-digital-intelligence, décision 135, P11] Corps opératoire retiré. Cet agent lisait le RAG (rag/knowledge/) puis écrivait dans __seo_research_brief via MCP Supabase — direction RAG→source de contenu interdite. Méthode à reprendre depuis WIKI, RAW, CSV, Search Console et Keyword Planner, sortie en fichier de proposition validé par Marwane."
model: inherit
tools:
  - Read
  - REPL
role: FOUNDATION
---

# Agent Research (étape 1 du pipeline SEO v2) — NEUTRALISÉ (2026-12-23)

> 🚫 **NEUTRALISÉ** — cet agent est **inerte**. Son corps opératoire (lecture de `rag/knowledge/gammes/{pg_alias}.md`, ex-ligne 63, puis
> `INSERT … ON CONFLICT` dans `__seo_research_brief`, ex-lignes 164-187) a été **retiré**.
> C'était la direction **RAG→source de contenu interdite** : le RAG est un consommateur en lecture
> seule, sans autorité de production de contenu (P11 du journal des principes, décision 135).

## Écriture désactivée (défense en profondeur)

L'outil d'écriture `mcp__supabase__execute_sql` (ainsi que `Glob` / `Grep`) a été **retiré** de
`tools` : seuls `Read` et `REPL` demeurent, et `disable-model-invocation: true` empêche
l'auto-invocation. Cet agent ne doit plus écrire en base.

## Impact runtime sur les pages servies

Les lignes déjà écrites persistent. Aucune lecture de
`__seo_research_brief` trouvée dans un service du backend ; le script `scripts/seo/paa-inject.py`
l'utilise encore et n'est pas modifié. Les agents `agentic-planner`, `r4-keyword-planner` et
`r6-keyword-planner` l'appelaient ; neutralisés par #2328, ils ne le nomment plus.

## Remplacement

- **Méthode** : `references/collecte.md` et `references/seo-pages.md` du skill racine `automecanik-digital-intelligence`
  (`.claude/skills/automecanik-digital-intelligence/`).
- **Sources** : WIKI, RAW, CSV, Search Console, Keyword Planner ; **jamais** le RAG.
- **Sortie** : un fichier de proposition validé par Marwane ; **aucune** écriture en base.

> Le fichier est **conservé** pour ne pas casser les références existantes (registres,
> `agent-operating-map.yaml`, autres agents) : elles pointent vers un agent inerte qui
> **STOP + redirige**. Le corps retiré reste lisible dans l'historique Git. Rollback = `git revert`.

## Contrat de sortie obligatoire

> REGLE NON-NEGOCIABLE — s'applique à ce run (même inerte).

- Verdict par défaut : `PARTIAL_COVERAGE` / `INSUFFICIENT_EVIDENCE`. Statuts `COMPLETE`/`DONE`/`ALL_FIXED` interdits.
- Voir `.claude/canon-mirrors/agent-exit-contract.md` pour le contrat complet.
