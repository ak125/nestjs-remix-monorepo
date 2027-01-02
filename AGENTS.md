# AGENTS.md — AutoMecanik

Lire une fois [CLAUDE.md](CLAUDE.md) et le CLAUDE.md du workspace actif
s’ils ne sont pas chargés. Codex combine les AGENTS de la racine au dossier
courant (priorité locale à `AGENTS.override.md`), sans importer les liens ni
les règles Claude. Appliquer « Exécution, autonomie et fin » du contrat commun.
Vérifier mandat et attribution du worktree avant écriture. Pour les 24 départements,
suivre le départ et la remise du contrat commun, y compris en reprise. Ouvrir
le Brain privé, la fiche du porteur, la procédure et les skills, vérifier l’existant
et les décisions, puis consigner les preuves dans le lot. Un accès manquant
suspend l’action concernée. Les simples questions restent hors procédure.

Lire la règle du domaine, dont `.claude/rules/deployment.md` avant toute
action infra et `.claude/rules/guardrails.md` avant de modifier une garde.
Signaler toute protection ou capacité manquante avant l’action concernée.

## Codex interactif uniquement — Verify avant remise

Réservé à Codex en développement. Le contrôleur en lecture seule et les autres
clients conservent leurs procédures.

- Définir le résultat observable et le critère d'arrêt. Suivre les missions
  complexes jusqu'au consommateur. Déléguer seulement les lots indépendants
  autorisés. À chaque reprise, même distante, confirmer détenteur, branche,
  SHA et diff avant de poursuivre. Consulter les règles produit, interface et
  sécurité pertinentes via la source autorisée la plus directe, MCP si utile.
- Avant toute remise, choisir le contrôle selon le risque et le diff
  ([matrice §9](.claude/knowledge/agent-method-patterns.md)). Pour un correctif,
  reproduire si possible l'échec initial. Pour la documentation seule, vérifier
  le diff, les liens et le chargement éventuel des instructions.
- Si le comportement change, tester le parcours et un cas limite en DEV
  autorisé. Pour une interface, vérifier mobile, bureau, console et réseau avec
  Playwright. Pour une API, observer la réponse et son effet. En réception,
  utiliser `capability-acceptance`. Un test vide, ignoré ou bloqué laisse le
  comportement non vérifié, même si la CI est verte.
- Dans un mandat de correction, traiter la cause puis rejouer le contrôle et
  les tests de régression ciblés. En audit seul, rapporter. Garder
  `code-auto-review` sur demande explicite. Séparer preuve de l'auteur,
  revue indépendante du SHA courant et décision de fusion.
- Consigner cible, révision, attendu, observé, limites et prochaine action.
  Illustrer un flux complexe si cela facilite la décision. Pour une optimisation,
  comparer à scénario et qualité constants les mesures disponibles (durée,
  reprises, tokens par tâche réussie). Si un défaut revient, examiner la
  dernière exécution de la routine concernée avant de proposer une évolution.

## Skills

**Revue des médias R1/R3.** Pour une vidéo de gamme ou toute création, amélioration ou relecture
éditoriale R1 ou R3, même « améliore cet article » ou « prépare un visuel »,
charger `automecanik-digital-intelligence` et lire
[la méthode §6](.claude/skills/automecanik-digital-intelligence/references/medias.md)
et les §4 et 7. Étudier les meilleures vidéos avant le plan d’une page ou d’un film.
Pour une image seule, voir le §7. Chaque bloc et chaque scène choisit ses propres
références, images ou vidéos. Ne reprendre aucune capture. Identifier la gamme et le rôle, exécuter [le contrôle](.claude/skills/automecanik-digital-intelligence/scripts/verifier-medias.mjs)
avant remise et joindre sa décision privée. Sans preuve, conserver le texte.
Hors demande éditoriale ou vidéo de gamme, ne pas lancer ce contrôle. Aucun rendu automatique.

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
