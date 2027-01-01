---
name: agentic-solver
disable-model-invocation: true
description: "[NEUTRALISÉ 2026-12-23 → skill automecanik-digital-intelligence, décision 135, P11] Corps opératoire retiré. Cet agent lisait le RAG (rag/knowledge/) puis écrivait dans les tables __agentic_* et __seo_r3_keyword_plan via MCP Supabase — direction RAG→source de contenu interdite. Méthode à reprendre depuis WIKI, RAW, CSV, Search Console et Keyword Planner, sortie en fichier de proposition validé par Marwane."
model: inherit
tools:
  - Read
  - REPL
role: AGENTIC_ENGINE
---

# Agent Agentic Solver (moteur agentique, phase SOLVING) — NEUTRALISÉ (2026-12-23)

> 🚫 **NEUTRALISÉ** — cet agent est **inerte**. Son corps opératoire (lecture de `rag/knowledge/gammes/{alias}.md`, ex-ligne 66, puis écritures
> dans `__agentic_branches`, `__agentic_steps`, `__agentic_evidence`, `__agentic_runs` et
> `__seo_r3_keyword_plan`, ex-lignes 46-353) a été **retiré**.
> C'était la direction **RAG→source de contenu interdite** : le RAG est un consommateur en lecture
> seule, sans autorité de production de contenu (P11 du journal des principes, décision 135).

## Écriture désactivée (défense en profondeur)

L'outil d'écriture `mcp__supabase__execute_sql` (ainsi que `Glob` / `Grep`) a été **retiré** de
`tools` : seuls `Read` et `REPL` demeurent, et `disable-model-invocation: true` empêche
l'auto-invocation. Cet agent ne doit plus écrire en base.

## Impact runtime sur les pages servies

Aucune page servie ne dépend de cet agent. Les tables `__agentic_*` appartiennent au module admin
`agentic-engine`, éteint par défaut (`AGENTIC_ENGINE_ENABLED`) ; `__agentic_runs` est absente de la
base au 2026-12-23. Le worker `agentic.processor.ts` cite cet agent dans son journal, sans le lancer
ni appeler de modèle ; le skill `keyword-planner` le nomme encore comme sous-agent. Les phases PLANNING et CRITIQUE sont neutralisées depuis #2328.

## Remplacement

- **Méthode** : `references/comportement.md` et `references/preuves.md` du skill racine `automecanik-digital-intelligence`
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
