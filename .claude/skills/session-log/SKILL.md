---
name: session-log
description: 'Deprecated: log.md is frozen since 2026-10-26; this skill writes nothing. Use when someone asks to log or record a session ("log session", "/log-session", "record this work"): answer that log.md is frozen and point to the existing traces (git log of the branch, the PR, the mandate report). The Stop hook no longer suggests it.'
type: technique
status: deprecated
owners: ['@ak125']
domain: D15
runtime_class: read-only
llm_safe: true
last_verified: '2026-12-09'
license: Internal - Automecanik
compatibility: Designed for Claude Code in the AutoMecanik monorepo. Writes nothing (log.md frozen, no entry, no rotation).
tags: [logging, session, audit-trail, stop-hook]
metadata:
  version: "1.2"
  spec: agentskills.io/specification v1
---

Déprécié : log.md est figé depuis le 2026-10-26 (CLAUDE.md, Reprise) ; ne plus y ajouter d'entrée.

# session-log

## Statut

- `log.md` est un historique figé : aucune entrée nouvelle, aucune correction d'entrée passée,
  aucune rotation (`scripts/claude-hooks/rotate-log.sh` n'est plus à lancer).
- Le hook Stop `scripts/claude-hooks/stop-log-session-suggest.sh` ne suggère plus `/log-session`
  (#2279) ; il n'appelle que le compagnon `stop-claude-md-suggest.sh`.

## Si l'on demande d'enregistrer la session

Répondre que `log.md` est figé et renvoyer aux traces existantes (CLAUDE.md, Reprise) :
`git log` de la branche, la PR (par son numéro) et le rapport du mandat concerné.
N'écrire aucune entrée, ni dans `log.md` ni dans un fichier de remplacement.

Règle maintenue pour ces traces : aucun secret, jeton, IP interne ni identifiant.

## Historique

Jusqu'au 2026-10-26, ce skill ajoutait en fin de `log.md` une entrée `## YYYY-MM-DD — sujet`
de 3 à 4 lignes (Branche, Décision, Sortie), en ajout seul, puis bornait le fichier par
`rotate-log.sh` (archives `log-archive-<année>.md`). Ces entrées restent l'historique ;
ne pas les éditer.
