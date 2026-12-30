# Workspaces et chargement des instructions

Les racines spécialisent le travail ; elles ne sont pas des frontières de permissions.
Les chemins ci-dessous sont relatifs à la racine Git du checkout utilisé.

| Répertoire de départ | Usage et sources locales |
|---|---|
| `.` | Développement ; `CLAUDE.md`, `AGENTS.md`, `.claude/rules/`, `.claude/skills/` |
| `workspaces/seo-batch/` | SEO ; instructions locales, règles SEO, agents R*, skills SEO |
| `workspaces/marketing/` | Marketing ; instructions locales, règles marketing, agents G1 et skills locaux |
| `workspaces/wiki/` | Proposals WIKI ; instructions locales, règles wiki, skill `wiki-proposal-writer` |

## Mémoire et reprise

Ne pas supposer une mémoire distincte par workspace : vérifier le chemin indiqué
par le runtime. La présence d'un agent ou d'une route ne prouve pas son activation.

Un lot interrompu laisse cette fiche dans son rapport, relue, sans copie de la
conversation ni fichier de mémoire supplémentaire :

- Lot, date, branche, SHA, détenteur, périmètre.
- Décision confirmée, raison, référence. Une hypothèse de l'agent reste une hypothèse.
- État du diff et fichiers non suivis utiles.
- Preuve : commande, résultat, SHA, seuls chemins dont elle dépend, écrits depuis
  la racine Git.
- Risque restant, hypothèse à confirmer, prochaine action.

À la reprise, vérifier le détenteur, puis chaque preuve. Git lit les chemins depuis
le dossier courant : passer par la racine, quel que soit le dossier de départ.

```bash
racine=$(git rev-parse --show-toplevel) &&
git -C "$racine" ls-files --error-unmatch -- <chemins> >/dev/null &&
git -C "$racine" diff --quiet <SHA> -- <chemins> &&
git -C "$racine" status --short -- <chemins>
```

- Code 0 sans aucune ligne : la preuve tient si données, outils et configuration
  n'ont pas changé. Git ne le montre pas hors de ces chemins.
- Code 1 avec un message (chemin mal écrit, non suivi ou supprimé) ou code supérieur
  à 1 (racine ou SHA introuvable) : rien n'est prouvé. Vérifier chemins et SHA.
- Code 1 sans message, ou lignes affichées : écart. Ne pas réutiliser la preuve ;
  rejouer seulement le contrôle affecté, si le mandat l'autorise, sinon le signaler.

## Claude Code

Vérifié pour l'installation 2.1.301 le 2026-10-20 : les `CLAUDE.md` parents
s'ajoutent à celui du cwd ; les fichiers imbriqués et règles `paths:` se chargent
à la demande. Les règles sans `paths:` se chargent systématiquement dans leur périmètre.
Par défaut, la présence d'un `CLAUDE.md` parent/courant empêche le chargement
alternatif des `AGENTS.md`. Ce dépôt conserve donc son contrat dans `CLAUDE.md`,
sans import circulaire ni duplication dans `AGENTS.md`.

Les skills du cwd et de ses parents jusqu'à la racine Git sont découverts ensemble ;
leur corps est chargé à l'invocation. Une surface spécialisée n'exclut donc pas les
skills racine. Une liste de fichiers ne prouve pas leur invocation ni leurs droits.
Les agents `.claude/agents/` et les miroirs restent à distinguer de leur chargement.

Chaque workspace porte son propre `.claude/settings.json` (hooks, permissions) ;
le réglage racine seul ne s'y applique pas dans cette installation :
la découverte des settings ne doit pas être déduite de celle des `CLAUDE.md`.
Les hooks SessionStart/UserPromptSubmit ajoutent leurs propres extraits bornés ;
ils ne rendent pas toute la documentation canonique automatiquement chargée.

## Codex et Hermes

Codex lit les `AGENTS.override.md` ou `AGENTS.md` de la racine au dossier
courant. Lire une fois le contrat commun `CLAUDE.md` et celui du workspace
si nécessaire. Les liens Markdown ne chargent pas les fichiers.
À la racine et dans chacun des trois workspaces, `.agents/skills` renvoie
vers le dossier local `.claude/skills`. Démarrer dans le workspace pour
découvrir ses skills. Contrôler les noms déclarés dans `SKILL.md` et respecter
les restrictions d’appel, même si le client propose un skill.

Missions Hermes de DEV, constaté le 2026-10-26 sur des missions réelles : avec
l'exécutant Codex (runtime 0.153.2), la session liste les skills du dépôt ; avec
l'exécutant Claude, le contrôleur lance Claude sans sources de réglages, sans
commandes slash ni outils natifs (seul l'outil MCP de la mission) : ni `CLAUDE.md`
ni aucun skill n'entrent dans le contexte ; seule la consigne du contrôleur
demande de lire les `AGENTS.md` applicables. Une mission Claude qui doit suivre un skill le cite par son
chemin dans l'objectif.

Hermes s'exécute sur un autre VPS, sans accès local au checkout
`/opt/automecanik/app`. Ses outils et sections de continuité existants ne prouvent
pas le chargement des instructions de ce dépôt. Le chargement natif de ces règles
reste non raccordé ; aucune copie ni synchronisation n'est ajoutée. Les profils,
configurations globales et droits restent hors du périmètre de cette simplification.

### Mandat Codex sur DEV

Ouvrir le worktree attribué et comparer son chemin réel, sa branche et son
`git rev-parse HEAD` à la reprise du lot. Vérifier le titulaire, le diff et
les non-suivis avant écriture. Le coordinateur garde les décisions, les
modifications et le bilan. Une tâche courte ou dépendante reste dans le fil.

Dans le shell de connexion, contrôler `command -v codex`, `codex --version`
et `codex login status`. Pour un lot autorisant deux enfants, si aucune
limite plus basse ni politique contraire ne s’applique, lancer dans ce dossier
`codex -c agents.max_concurrent_threads_per_session=2` (CLI DEV 0.170.0).
Cette option ne dure que pour cette session CLI. Ne pas la cumuler avec
`agents.max_threads`. Elle ne configure ni Desktop ni les tâches planifiées.

Pour deux lectures indépendantes, vérifier les permissions effectives avant
de déléguer. Si les enfants héritent des droits d’écriture, rester séquentiel.
Dans une session de lecture seule, donner à chacun une question, des chemins,
une preuve attendue et une condition d’arrêt, sans sous-délégation. Fermer
les fils terminés. Après changement de SHA, de consigne ou de diff, signaler
l’écart et reprendre les seules conclusions qui en dépendent.

Dans ChatGPT Desktop, ouvrir **Settings → Connections → SSH**, choisir
l’hôte DEV existant puis le worktree du lot. Pour Android, utiliser
**Control this Mac or PC** sur l’ordinateur de confiance, avec le même compte
et le même espace. Réutiliser tout appairage valide. Garder l’ordinateur
connecté et éveillé. Vérifier depuis le second appareil le même fil, le SHA
et une notification. Une commande détachée qui survit à la déconnexion
ne démontre ni la reprise du fil ni le pilotage direct du serveur.

Pour approfondir un échec sans relancer les contrôles de skills, prévoir
`CHECK_SKILLS_KEEP_FAILURES=1 bash scripts/governance/check-skills.sh`.
Lire les seuls extraits nécessaires du dossier privé indiqué, puis retirer
ce dossier après vérification de son chemin. Sans cette option, les sorties
temporaires sont supprimées. Ne jamais joindre les journaux bruts au bilan.

## Contrôle du chargement

Après changement, vérifier les sources dans une nouvelle session à la racine puis
dans un workspace représentatif (`/memory` et `/context` côté Claude, si disponibles).
Ne pas extrapoler à une session déjà ouverte. Aucun chargement réel nouveau ni gain
de tokens/RAM n'est déduit d'un simple contrôle statique.

Sources officielles : [Claude memory](https://code.claude.com/docs/en/memory),
[Claude skills](https://code.claude.com/docs/en/skills),
[Codex AGENTS.md](https://developers.openai.com/codex/guides/agents-md).
