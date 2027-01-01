---
name: amk-no-prose
description: Use when explicitly invoked as /amk-no-prose (Claude Code) or $amk-no-prose (Codex) to audit agent-facing instructions of the AutoMecanik monorepo (rules, skills, workspace or agent instructions) with the third-party method no-prose. AutoMecanik wrapper of that upstream skill (principle P40, .claude/governance/journal-des-principes.md) — classify each claim, enforce at most one by a minimal check, run a blinded ablation with scripts/governance/ablation-harness.js only when prose survives; deletions stay proposals for the owner. Never loaded implicitly.
type: technique
status: experimental
owners: ['@ak125']
domain: D15
runtime_class: mutating
llm_safe: true
last_verified: '2026-12-12'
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
- Le [guide d’évaluation de Cursor](https://github.com/cursor/plugins/blob/8b41f6814e682e6c9614ab8537724a0dc72bdc3a/pstack/skills/poteto-mode/playbooks/eval.md)
  décrit les essais dans Arena et les traces `agent-transcripts`. Dans ce dépôt,
  utiliser le harnais `scripts/governance/ablation-harness.js` (§4).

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

Relever d'abord la taille en octets de chaque fichier du périmètre et leur total ;
refaire le même relevé après les changements proposés.

Une ligne par affirmation : source et ligne, classe (`redondante`,
`mécanique`, `jugement`), décision parmi `KEEP`, `SIMPLIFY`, `MERGE`,
`ENFORCE`, `ARCHIVE`, `DELETE_CANDIDATE`, `UNKNOWN`, et la preuve (doublon
cité, contrôle existant, absence de consommateur). Sans preuve : `UNKNOWN`.
Fichier chargé à chaque session (`CLAUDE.md`, `AGENTS.md`) : n'y proposer que ce
qu'aucun contrôle ne couvre ; un jugement propre à une tâche va dans un skill ou
une règle à la demande.

Arrêt ici, sans ablation ni tableau d'octets, si rien ne survit ou si le périmètre
est un seul fichier court dont il ne reste que des garde-fous non encodables.

## 3. ENFORCE : au plus un par passe

Réutiliser avant de créer : `.ast-grep/rules/`,
`scripts/governance/validate-skills-frontmatter.js`,
`scripts/governance/build-skills-registry.js --check`,
`scripts/agents/validate-agents-md.sh`, `scripts/governance/check-skills.sh`,
`scripts/ci/pr-state.sh`. Reproduire le défaut, écrire
le contrôle minimal, prouver qu'il rejette le cas faux et accepte le cas juste.

## 4. Ablation à l'aveugle (étape 3)

Seulement si de la prose survit au §2 et si la question n'est pas déjà tranchée
(`CLAUDE.md` racine : mandat GT, sans gain de tokens). Harnais :
`node scripts/governance/ablation-harness.js --help`.

**Conditions**, identiques hors du texte étudié (`texte_etudie`, vérifié au sceau) :
textes de tailles croissantes de C à A (`rule.order`, vérifié aussi) :
A, toutes les instructions et tous les skills actuels ; B, celles du domaine seules ;
C, le fichier racine minimal, zéro skill, zéro document. Réduire le plan à deux
conditions se décide et s'écrit avant le sceau, qui refuse moins de deux conditions
ou un texte étudié identique.

**Protocole**
- 1 ou 2 tâches réelles du dépôt, chacune avec un barème objectif et des sondes
  automatiques sur 100, dont au moins une critique ; avec deux tâches, `prompt_file`
  rattache chaque sonde à la sienne. Vérifier avant le sceau que les sondes
  refusent un résultat faux et que le barème ne plafonne pas dans toutes les conditions.
- 3 répétitions de chaque tâche par condition au moins, imposées au sceau, plus des réserves qui ne
  remplacent qu'un essai invalide de même condition et de même tâche.
- Points des sondes sur 100 et seuil de gain d'au moins 2 points, imposés au sceau.
  Chaque sonde part d'une copie neuve de l'état remis : une sonde qui a besoin d'une
  construction la lance elle-même. Elle ne voit pas les sorties des autres sondes. Dépendances partagées : en lecture sous `bwrap` ; en
  masquage, une sonde qui les modifie rend l'essai invalide.
- Prompt organique : ni « test », « éval », « juge » ni « score ».
- Règle de retrait, plafond financier, nombre maximal d'essais, limites par essai,
  modèle et version de `claude` : dans `protocole.json`, scellés (`seal`) et imposés
  par le harnais. Après le premier essai, plus de modification ni de nouveau sceau :
  un autre protocole va dans un autre dossier.
- Un essai est réussi, en échec fonctionnel (score compté) ou techniquement invalide
  (sans score), transcript incomplet ou modifié compris. Sans 3 essais valides par condition, aucune décision.
- Un refus de permission rend l'essai invalide et arrête la passe (§1). Le sceau
  refuse toute option de `claude` qui élargit permissions, dossiers ou connecteurs.

**Isolation**, préenregistrée :
- `bwrap` : espace de montage séparé. Hors des dossiers du système (`/usr`, `/etc`,
  lisibles), tout est vidé : HOME (mémoires, réglages, historique), dépôt vivant,
  protocole, autres essais, `/var`, sockets de `/run` (docker, systemd, éditeurs). Restent partagés le réseau, services locaux
  compris, les identifiants de `claude` en lecture et les `montages_lecture`. La
  collecte et les sondes tournent dans un espace séparé, sans réseau ni identifiants.
- `masquage` : `chmod 0` le temps de l'essai. Le même utilisateur peut l'annuler :
  ce n'est pas une isolation de sécurité, l'écrire au rapport. Un processus qui change
  à la fois de session et de dossier peut y survivre à l'essai.
- Harnais tué en cours d'essai : `restaurer` rend les droits et retire le verrou, une
  fois l'agent arrêté lui aussi ; l'essai reste interrompu, donc invalide. Tué pendant la
  préparation : rien n'a été lancé ni dépensé, l'essai est effacé et reste à faire.
- Le harnais ne passe jamais de l'un à l'autre de lui-même.

**Trace de chaque essai** : distinguer les fichiers ouverts par l'outil de lecture
(`fichiers_lus` ; échecs et appels sans résultat comptés à part), les chemins cités dans une commande, lus ou non
(`fichiers_cites_commandes`), et ceux que le contexte porte déjà ; relever toute lecture d'historique, de branche voisine
ou d'un autre essai. Écritures sous `/tmp` : relevées, non éliminatoires. Le coût
suit le nombre de tours plus que la taille du texte : lire `num_turns` d'abord.

**Notation** : sondes d'abord, puis un juge d'un autre fournisseur, seulement sans
changer de permission. Il ne reçoit que le lot de `blind` (un sous-dossier par tâche s'il
y en a deux), jamais la correspondance,
et compare chaque paire dans les deux ordres. Relire le lot avant de l'envoyer : le
nettoyage est mécanique, une allusion en toutes lettres ou un SHA inconnu du harnais
peut rester. Un fichier ignoré par git (`dist/`) n'est pas dans le diff : le juge ne le
voit pas, la tâche doit donc demander un livrable suivi.

**Décision** (`summarize`) : le plus petit contexte dont tous les essais tiennent les
sondes critiques, sauf gain médian d'au moins 2 points sur 100 d'un contexte plus
grand. Un texte qui manque cette barre est proposé au retrait sans plaider pour lui ;
le retrait reste à Marwane (§1). `summarize` ne lit que les sondes : avant toute
proposition, joindre le verdict du juge à l'aveugle ou le motif écrit de son absence.
Un écart plus petit que l'étendue des répétitions est non concluant : le harnais ne
retient alors aucune condition. Avec deux tâches, il prend la moyenne des médianes par
tâche et l'étendue la plus large d'une même tâche.

## 5. Rapport

En français, en 5 états (implémenté, intégré, vérifié, opérationnel, bloqué) :
- par condition : médiane, étendue, taux par sonde, octets avant et après, tours, coût ;
- essais invalides et leur motif ; coût non mesuré écrit « inconnu » ;
- documents et skills ni ouverts ni cités dans une commande, fuites, défauts d'aveugle, cas où le texte en
  plus a aidé ou nui ;
- échec vu dans plusieurs répétitions : proposer un test, un type ou une lint (§3),
  pas une phrase de plus ;
- recommandations amont écartées et leur motif, limites.

## Usage

- Dans Claude Code, appeler `/amk-no-prose .claude/rules/`.
- Dans Codex, appeler `$amk-no-prose`. Le fichier `agents/openai.yaml` du wrapper
  interdit son invocation implicite. Cette protection ne couvre pas le skill
  amont `no-prose`, dont le dossier doit rester conforme au verrou.

Les deux entrées suivent la même méthode. Pour écrire un contrôle (§3), vérifier
le mandat DEV et l’attribution du lot selon `CLAUDE.md`. Les essais payants (§4)
exigent en plus un accord explicite sur le budget et utilisent la CLI `claude`.
