---
name: amk-no-prose
description: Use when explicitly invoked as /amk-no-prose (Claude Code) or $amk-no-prose (Codex) to audit agent-facing instructions of the AutoMecanik monorepo (rules, skills, workspace or agent instructions) with the third-party method no-prose. AutoMecanik wrapper of that upstream skill (principle P40, .claude/governance/journal-des-principes.md) — classify each claim, enforce at most one by a minimal check, run a blinded ablation with scripts/governance/ablation-harness.js only when prose survives; deletions stay proposals for the owner. Never loaded implicitly.
type: technique
status: experimental
owners: ['@ak125']
domain: D15
runtime_class: mutating
llm_safe: true
last_verified: '2026-12-11'
license: Internal - Automecanik
compatibility: Designed for Claude Code and Codex in the AutoMecanik monorepo. Wraps the upstream skill .claude/skills/no-prose pinned in skills-lock.json. Ablation trials need the claude CLI and a disk with at least 8 GB free.
allowed-tools: Read Grep Glob Bash Edit Write
argument-hint: '<périmètre : fichier ou dossier d''instructions>'
disable-model-invocation: true
tags: [agent-instructions, ablation, third-party-wrapper, p40, on-demand]
---

# Wrapper AutoMecanik — no-prose

Skill tiers (amont) : `.claude/skills/no-prose/`, MIT (`pstack/LICENSE` de
cursor/plugins, Lauren Tan). Commit amont épinglé (champ `ref` de
`skills-lock.json`) : `8b41f6814e682e6c9614ab8537724a0dc72bdc3a`. Le dossier amont ne se modifie jamais.
Ce wrapper prime sur l'amont.

Renvois amont non copiés, remplacés ici :
- `principle-encode-lessons-in-structure` : une leçon qui se vérifie par une
  lint, un test, un script ou un type s'y encode ; si la correction est
  structurelle, on garde la seule correction structurelle ; un jugement
  irréductible reste en prose, en évidence, avec un exemple d'échec.
- `../poteto-mode/playbooks/eval.md` (propre à Cursor : arena, `agent-transcripts`) :
  remplacé par le harnais `scripts/governance/ablation-harness.js` (§4). Le lien
  relatif de l'amont est donc mort dans ce dépôt, sans effet.

## 1. Protections non négociables

1. **Aucune suppression ni déplacement de prose** par ce skill. `DELETE_CANDIDATE`
   et `ARCHIVE` sont des propositions au rapport ; la suppression revient à Marwane.
2. **Garde-fous gardés.** Invariants et zones STOP de `CLAUDE.md`, sécurité,
   paiement, déploiement, données : `KEEP` tant qu'un code ne les applique pas.
   Un contrôle existant ne vaut retrait que s'il rejette le cas faux.
3. Un changement de règle passe par une PR sur le journal des principes,
   approuvée par Marwane. Projections générées (registres, `REPO_MAP.md`, blocs
   AUTO-GENERATED, canon mirrors) : corriger la source, jamais la projection.
4. Aucun changement de permission, de `settings.json` ni de hook pour obtenir une
   preuve. Un refus de permission arrête la passe et s'écrit au rapport.

## 2. Inventaire et classement (étapes 1 et 2 de l'amont)

Une ligne par affirmation : source et ligne, classe (`redondante`,
`mécanique`, `jugement`), décision parmi `KEEP`, `SIMPLIFY`, `MERGE`,
`ENFORCE`, `ARCHIVE`, `DELETE_CANDIDATE`, `UNKNOWN`, et la preuve (doublon
cité, contrôle existant, absence de consommateur). Sans preuve : `UNKNOWN`.

## 3. ENFORCE : au plus un par passe

Réutiliser avant de créer : `.ast-grep/rules/`,
`scripts/governance/validate-skills-frontmatter.js`,
`scripts/governance/build-skills-registry.js --check`,
`scripts/agents/validate-agents-md.sh`, et `scripts/ci/check-skills.sh`,
`scripts/ci/pr-state.sh` quand ils sont présents. Reproduire le défaut, écrire
le contrôle minimal, prouver qu'il rejette le cas faux et accepte le cas juste.

## 4. Ablation à l'aveugle (étape 3)

Seulement si de la prose survit au §2 et si la question n'est pas déjà tranchée
(`CLAUDE.md` racine : mandat GT, sans gain de tokens). Harnais :
`node scripts/governance/ablation-harness.js --help`.
- Base sans historique (`base`) : sinon `git log` rend la version longue.
- Protocole, oracle et sondes scellés avant le premier essai (`seal`, `verify`).
- 3 répétitions par condition, lancées une par une ; budget fixé par le mandat.
- Prompt organique : ni « test », « éval », « juge » ni « score » ; dossier du
  protocole et essais voisins masqués pendant l'essai (`hide`).
- Écritures sous `/tmp` : relevées, non éliminatoires.
- Le coût suit le nombre de tours plus que la taille du texte : lire `num_turns` d'abord.
- Juge : sondes automatiques d'abord ; un juge d'un autre fournisseur seulement
  sans changer de permission. Notation à l'aveugle (`blind`), puis `summarize`.
- Règle : le plus petit contexte, sauf gain médian d'au moins 2 points sur 100
  sans régression d'une sonde critique.

## 5. Rapport

En français, en 5 états (implémenté, intégré, vérifié, opérationnel, bloqué),
avec les mesures, les limites, et chaque recommandation amont écartée et son motif.

## Usage

- Claude Code : `/amk-no-prose .claude/rules/` (jamais chargé de lui-même).
- Codex : `$amk-no-prose` ; `agents/openai.yaml` coupe l'invocation implicite.
