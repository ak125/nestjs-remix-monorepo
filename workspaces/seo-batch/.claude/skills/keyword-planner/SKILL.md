---
name: kp
description: "[NEUTRALISÉ] Ancien planificateur de mots-clés par gamme ou véhicule. Utiliser le skill automecanik-digital-intelligence."
argument-hint: "<pg_alias ou vehicle_slug>"
disable-model-invocation: true
---

# Keyword Planner — Skill /kp — NEUTRALISÉ (2026-12-25)

🚫 **NEUTRALISÉ** — la procédure a été retirée. Elle lisait le RAG comme source de mots-clés, puis
créait un run agentique traité par `agentic-planner`, `agentic-solver`, `agentic-critic` et les agents
`r1` à `r8-keyword-planner`. Tous sont neutralisés (P11 du journal des principes, décision 135) et
refusés par `permissions.deny` (`.claude/settings.json` du workspace).

## Sur `/kp`

Ne pas lire le RAG, ne pas créer de run agentique, ne lancer aucun de ces agents. Répondre que ce
skill est neutralisé et proposer la méthode ci-dessous pour la gamme ou le véhicule demandé.

## Remplacement

- **Méthode** : `references/seo-pages.md` et `references/collecte.md` du skill racine
  `automecanik-digital-intelligence` (`.claude/skills/automecanik-digital-intelligence/`).
- **Sources** : WIKI, RAW, CSV, Search Console, Keyword Planner ; **jamais** le RAG. Aucun mot-clé
  inventé (CLAUDE.md, invariant 5).
- **Sortie** : un fichier de proposition ; **aucune** écriture en base.

Le fichier est **conservé** pour ne pas casser les références existantes. Le corps retiré reste
lisible dans l'historique Git. Son retrait complet ou sa refonte (#2243) relève de l'owner.

## Contrat de sortie obligatoire

Voir `.claude/canon-mirrors/agent-exit-contract.md`. Verdict par défaut : `INSUFFICIENT_EVIDENCE`.
