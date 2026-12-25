# AGENTS.md — AutoMecanik

Lire une fois [CLAUDE.md](CLAUDE.md) et le CLAUDE.md du workspace actif
s’ils ne sont pas chargés. Codex combine les AGENTS de la racine au dossier
courant (priorité locale à `AGENTS.override.md`), sans importer les liens ni
les règles Claude. Appliquer « Exécution, autonomie et fin » du contrat commun.
Vérifier mandat et attribution du worktree avant écriture.

Lire la règle du domaine, dont `.claude/rules/deployment.md` avant toute
action infra et `.claude/rules/guardrails.md` avant de modifier une garde.
Signaler toute protection ou capacité manquante avant l’action concernée.

## Skills

**Revue des médias R1/R3.** Pour toute création, amélioration ou relecture
éditoriale R1 ou R3, même « améliore cet article » ou « prépare un visuel »,
charger `automecanik-digital-intelligence` et lire
[la méthode §6](.claude/skills/automecanik-digital-intelligence/references/medias.md)
avant le plan. Identifier la gamme et le rôle, exécuter [le contrôle](.claude/skills/automecanik-digital-intelligence/scripts/verifier-medias.mjs)
avant remise et joindre sa décision privée. Sans preuve, conserver le texte.
Hors demande éditoriale, ne pas lancer ce contrôle. Aucun rendu automatique.

Filtrer le registre racine selon le sujet. Exemple pour le contenu R3

```bash
jq -r '.skills[] | select(.name | contains("digital")) | .path' .spec/00-canon/ai-registry/skills.registry.json
```

Vérifier la cible de `.agents/skills` vers `.claude/skills` avant édition.
Si le client omet un skill local pertinent, lire son `SKILL.md` et ses références
dans `workspaces/<workspace>/.claude/skills/`. Respecter `agents/openai.yaml`,
les permissions et les zones STOP. Voir `.claude/knowledge/workspaces.md`.

P40 du [journal](.claude/governance/journal-des-principes.md) impose le wrapper
local `amk-<nom>` et les tiers intacts (dépôt, commit et empreinte dans
`skills-lock.json`). Entrée et retrait par PR, décision du propriétaire après
30 jours de pilote. Même si le client propose `no-prose`, aucun appel implicite
de cet amont ni de `amk-no-prose`.

**CONTRAT DE SORTIE** — `.claude/canon-mirrors/agent-exit-contract.md`.
