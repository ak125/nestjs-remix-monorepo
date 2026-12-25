---
name: r6-keyword-planner
disable-model-invocation: true
description: "[NEUTRALISÉ, ne pas lancer] Agent inerte. Utiliser le skill automecanik-digital-intelligence."
model: inherit
tools:
  - Read
  - REPL
role: R6_GUIDE_ACHAT
---

# Agent R6 Guide d'Achat Keyword & Intent Planner — NEUTRALISÉ (2026-12-11)

> 🚫 **NEUTRALISÉ** — cet agent est **inerte**. Son corps opératoire (pré-vol RAG sur `rag/knowledge/gammes/{slug}.md` (ex-lignes 63-103, 177), intent_map, editorial_brief, evidence_pack, puis `INSERT/ON CONFLICT UPDATE` dans `__seo_r6_keyword_plan` (ex-ligne 129)) a été **retiré**.
> C'était la direction **RAG→source de contenu interdite** : le RAG est un consommateur en lecture
> seule, sans autorité de production de contenu (P11 du journal des principes, décision 135 ;
> origine ADR-031 / ADR-046).

## Écriture désactivée (défense en profondeur)

L'outil d'écriture `mcp__supabase__execute_sql` (ainsi que `Glob` / `Grep`) a été **retiré** de
`tools` : seuls `Read` et `REPL` demeurent. Sa délégation est refusée par
`permissions.deny` (`.claude/settings.json` du workspace) ; `disable-model-invocation`, champ de skill,
n'est pas documenté pour un sous-agent. Cet agent ne doit plus écrire en base.

## Impact runtime sur les pages servies

`__seo_r6_keyword_plan` n'est lue par **aucune page servie** (absente de `SERVED_TABLES`). Lecteurs : `internal-seo-audit.controller.ts`, `admin-keyword-planner.controller.ts`, `scripts/seo/seo-readiness.ts`, `scripts/seo/batch-r6-keyword-plans.py`. Les lignes déjà écrites persistent.

Aucun runner cron/CI n'invoque cet agent (dispatch à la demande) et aucun appel n'a été observé
dans les traces de session disponibles.

## Remplacement

- **Méthode** : les références `references/seo-pages.md`, `references/collecte.md` du skill racine `automecanik-digital-intelligence` (`.claude/skills/automecanik-digital-intelligence/`).
- **Règles déterministes** : `packages/seo-role-contracts/src/contracts/r6.ts`, avec tests sous `packages/seo-role-contracts/src/__tests__/`.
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
