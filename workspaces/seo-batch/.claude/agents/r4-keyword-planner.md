---
name: r4-keyword-planner
disable-model-invocation: true
description: "[NEUTRALISÉ, ne pas lancer] Agent inerte. Utiliser le skill automecanik-digital-intelligence."
model: inherit
tools:
  - Read
  - REPL
role: R4_REFERENCE
---

# Agent R4 Reference Keyword Planner — NEUTRALISÉ (2026-12-11)

> 🚫 **NEUTRALISÉ** — cet agent est **inerte**. Son corps opératoire (lecture de `rag/knowledge/L1/{pg_alias}.md` et `L2/{pg_alias}/*.md` (ex-lignes 115-136), plan R4 en deux passes (keyword_universe puis plan compilé, 9 gates), puis `INSERT … ON CONFLICT (r4kp_pg_id)` dans `__seo_r4_keyword_plan` (ex-lignes 316-333)) a été **retiré**.
> C'était la direction **RAG→source de contenu interdite** : le RAG est un consommateur en lecture
> seule, sans autorité de production de contenu (P11 du journal des principes, décision 135 ;
> origine ADR-031 / ADR-046).

## Écriture désactivée (défense en profondeur)

L'outil d'écriture `mcp__supabase__execute_sql` (ainsi que `Glob` / `Grep`) a été **retiré** de
`tools` : seuls `Read` et `REPL` demeurent. Sa délégation est refusée par
`permissions.deny` (`.claude/settings.json` du workspace) ; `disable-model-invocation`, champ de skill,
n'est pas documenté pour un sous-agent. Cet agent ne doit plus écrire en base.

## Impact runtime sur les pages servies

`__seo_r4_keyword_plan` n'est lue par **aucune page servie** (absente de `SERVED_TABLES`). Lecteurs : `r4-content-enricher.service.ts` (audit sans LLM qui n'écrit que `__seo_r4_batch_runs`), `admin-keyword-planner.controller.ts`, `scripts/seo/seo-readiness.ts`. Les lignes déjà écrites persistent.

Aucun runner cron/CI n'invoque cet agent (dispatch à la demande) et aucun appel n'a été observé
dans les traces de session disponibles.

## Remplacement

- **Méthode** : les références `references/seo-pages.md`, `references/collecte.md` du skill racine `automecanik-digital-intelligence` (`.claude/skills/automecanik-digital-intelligence/`).
- **Règles déterministes** : `packages/seo-role-contracts/src/contracts/r4.ts`, avec tests sous `packages/seo-role-contracts/src/__tests__/`.
- **Sources** : WIKI, RAW, CSV, Search Console, Keyword Planner ; **jamais** le RAG.
- **Sortie** : un fichier de proposition validé par Marwane ; **aucune** écriture en base.

> Le transfert de ce savoir fait l'objet d'un mandat séparé.
> Le fichier est **conservé** pour ne pas casser les références existantes (registres,
> `agent-operating-map.yaml`, autres agents) : elles pointent vers un agent inerte qui
> **STOP + redirige**. Le corps retiré reste lisible dans l'historique Git. Rollback = `git revert`.

## Contrat de sortie obligatoire

> REGLE NON-NEGOCIABLE — s'applique à ce run (même inerte).

- Verdict par défaut : `PARTIAL_COVERAGE` / `INSUFFICIENT_EVIDENCE`. Statuts `COMPLETE`/`DONE`/`ALL_FIXED` interdits.
- Voir `.claude/canon-mirrors/agent-exit-contract.md` pour le contrat complet.
