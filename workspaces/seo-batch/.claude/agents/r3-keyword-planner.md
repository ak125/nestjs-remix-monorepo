---
name: r3-keyword-planner
disable-model-invocation: true
description: "[NEUTRALISÉ, ne pas lancer] Agent inerte. Utiliser le skill automecanik-digital-intelligence."
model: inherit
tools:
  - Read
  - REPL
role: R3_CONSEILS
---

# Agent R3 Keyword Planner — NEUTRALISÉ (2026-12-23)

> 🚫 **NEUTRALISÉ** — cet agent est **inerte**. Son corps opératoire (lecture de `rag/knowledge/gammes/{pg_alias}.md`, ex-lignes 32 et 118, puis
> `INSERT` dans `__seo_r3_keyword_plan`, ex-ligne 178) a été **retiré**.
> C'était la direction **RAG→source de contenu interdite** : le RAG est un consommateur en lecture
> seule, sans autorité de production de contenu (P11 du journal des principes, décision 135).

## Écriture désactivée (défense en profondeur)

L'agent ne déclarait aucune liste `tools` et héritait donc de tous les outils de la session, écriture
en base comprise. La liste est désormais fermée : seuls `Read` et `REPL` demeurent. Sa délégation est refusée par
`permissions.deny` (`.claude/settings.json` du workspace) ; `disable-model-invocation`, champ de skill,
n'est pas documenté pour un sous-agent. Cet agent ne doit plus écrire en base.

## Impact runtime sur les pages servies

Les lignes déjà écrites persistent et `__seo_r3_keyword_plan` reste lue, notamment par
`blog-seo.service.ts` pour les pages de conseils. Aucun service n'est modifié. Le skill `keyword-planner` et l'agent `keyword-planner` le citent
encore comme sous-agent : ils reçoivent désormais un agent inerte.

## Remplacement

- **Méthode** : `references/gamme.md` et `references/seo-pages.md` du skill racine `automecanik-digital-intelligence`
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
