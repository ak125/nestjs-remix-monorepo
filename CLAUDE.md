# CLAUDE.md — AutoMecanik / `nestjs-remix-monorepo`

Contrat commun du dépôt ; `AGENTS.md` guide les agents qui ne le chargent pas
nativement. Les règles plus proches précisent leur seul périmètre. La gouvernance
vit dans ce dépôt (décision 72, voir §Gouvernance) ; `ak125/governance-vault`
devient une archive.

## Contrat d'exécution — 9 invariants

1. **Inspecter avant de modifier.** Confirmer checkout, branche, HEAD, état Git et
   périmètre autorisé. Préserver les changements et sessions existants. Pour une
   tâche ciblée, commencer par les fichiers connus et `rg`/`rg --files` bornés.
   Pour une exploration transverse, interroger `audit/registry/canonical.json`
   avec un filtre `jq`, puis `.claude/knowledge/REPO_MAP.md` et l'index
   `.claude/knowledge/README.md`. Ne jamais charger le registre en entier.
   Vérifier le code du checkout concerné ; une référence distante ou une mémoire
   peut être périmée. Voir `scripts/ops/check-repo-freshness.sh` si nécessaire.
   Avant tout travail, relire le jour même les dernières mises à jour utiles
   (`main`, PR ouvertes, base, RAW, WIKI, skill) ; une liste ancienne n'est qu'un
   point de départ. Dire les sources relues et l'heure.
2. **Étendre l'existant avant de créer.** Chercher les équivalents, leur ownership
   et leurs consommateurs. Pas de source de vérité concurrente, registry ad hoc,
   schéma dupliqué ou abstraction spéculative. Une abstraction nouvelle exige un
   besoin établi dans au moins trois fichiers. Recherche ciblée :
   `.claude/knowledge/verify-before-invent.md`.
3. **Corriger la cause.** Pas de cache caché, constante métier inventée, runtime
   guessing ni feature flag non gouverné. Un fallback n'est admissible que s'il
   est explicitement gouverné et observable ; ne pas masquer une indisponibilité
   par un résultat vide ou un succès.
4. **RAW → WIKI → projections/DB → consommateurs.** RAW est brut ; WIKI est sourcée,
   lintée et validée par son décideur sur preuve, auto-review de sens comprise
   (ADR-031 amendé par ADR-119). Aucun consommateur ne lit RAW directement.
   RAG = consommateur chatbot, sans autorité de production de contenu (ADR-031/046).
   Un producteur RAG→contenu doit être retiré et re-sourcé WIKI dans le mandat autorisé.
5. **Ne pas inventer mots-clés ou URL.** Le top-kw brut de `__seo_keywords` mesure
   la demande ; il ne définit pas un terme produit. Pas de filler SEO générique.
6. **Préserver URL historiques et contrats SEO.** Aucune modification d'URL.
   Référence des rôles : `.spec/00-canon/role-matrix.md` ; contrats exécutables :
   `packages/seo-role-contracts/`. Préserver `catalog_signature` (ADR-066),
   génération structural-first, composition vehicle-aware et relations canoniques.
   Pas d'amplification de duplicate-content, de suppression automatique de page,
   ni de modification des meta_title/description/H1 optimisés sans autorisation.
7. **Vérifier selon le risque.** Relire le diff et apporter une preuve adaptée :
   contrôle statique, test ciblé, API ou parcours réel. Ne pas relancer une preuve
   verte si ses sources, dépendances, configuration et données sont inchangées.
   **CONTRAT DE SORTIE** : `.claude/canon-mirrors/agent-exit-contract.md` (AEC).
   Le mandat humain explicite autorise les corrections de son périmètre ; ne pas
   redemander ce même accord pour chaque étape. Couverture, exclusions, preuves,
   corrections autorisées et inconnues doivent être explicites, sans surpromesse.
   Projections générées (`canonical.json`, `REPO_MAP.md`, blocs AUTO-GENERATED,
   canon mirrors hash-lockés) : corriger leurs sources, jamais les éditer à la main.
8. **Distinguer présent, branché, activé et réellement servi.** Code, tests locaux,
   CI, PREPROD et PROD sont des preuves distinctes. Une mutation runtime évalue
   observabilité, cache, queues, rollout, rollback et feature flags existants.
   Lire `.claude/rules/deployment.md` avant toute action infra : merge `main` =
   chaîne PREPROD ; tag `v*` = chaîne PROD. Aucun des deux ne prouve un déploiement réussi.
9. **Zones STOP : accord nominatif requis.** Paiement (`payments/`, Paybox,
   SystemPay/Cyberplus, `PAYBOX_*`/`SYSTEMPAY_*`), prix/stock runtime, panier/commande,
   RLS, DB destructive et migrations irréversibles, SEO indexé, déploiement PROD.
   Aucun bypass de permission, feature flag, guard, gate CI ou observabilité.
   Les interventions applicatives PROD restent manuelles par Marwane, sauf le seul tag
   `v*` neuf que le pilote général désigné pousse sur son accord qui le nomme (P20).

## Exécution, autonomie et fin

- **Tous les assistants, 24 départements.** Hors simple question, avant le plan
  ou le premier geste métier, lire le Brain AutoMecanik et la section 1 du skill
  de pilotage AutoMecanik à la source privée DEV indiquée par le mandat. Identifier le
  porteur et les associés, ouvrir sa fiche, chercher le travail existant et les
  décisions à jour, lire la procédure et les skills requis, y compris locaux.
  Contrôler le départ puis la remise selon cette procédure, à chaque reprise.
  Garder dans le suivi privé les références et heures, les étapes dans l’ordre,
  leurs preuves et les manques. Le pilote vérifie les pièces à la source.
  Si l’accès ou la méthode manque, signaler la limite et suspendre le geste
  concerné. Ne jamais improviser une méthode ni exposer le dossier privé.

- Audit seul en lecture. Pour un prompt, rendre un mandat unique prêt à copier
  pour la cible, sans l’exécuter. Adapter expertise, contexte, objectif,
  contraintes, méthode, livrable et preuve à la demande, sans plan imposé.
  Respecter modèle et effort. Vérifier les sources avant toute question.
- Exécuter les tâches simples et réversibles déjà autorisées jusqu'à vérification.
  Planifier les changements complexes ; demander une décision seulement si un choix
  incertain ou une action sensible dépasse le mandat. Pas de refactor, cleanup,
  upgrade ou reformatage opportuniste hors périmètre.
- Un agent par défaut. Déléguer seulement une tâche autonome nécessaire, avec un
  livrable, une borne et sans écritures concurrentes. Les 24 responsabilités du
  Command Center ne sont pas 24 processus : consulter au besoin
  `audit/automecanik-departments-map.md` et
  `scripts/governance/build-command-center-snapshot.js`.
- **Exécution DEV sous mandat** (journal des principes, P21). Claude Code CLI,
  Codex ou tout autre assistant habilité peut coder, documenter, préparer une PR
  et réaliser les tests et opérations DEV autorisés. Un seul exécutant par lot.
  En cas de relais, reprendre le dossier existant, identifier la session sortante,
  vérifier la fin de ses écritures et consigner le successeur avant de poursuivre.
  Utiliser `scripts/agents/worktree-claim.sh` pour les worktrees gérés par cet outil.
  Vérifier branche, SHA, diff, fichiers non suivis, preuves et prochaine action.
  En cas de doute sur le détenteur, rester en lecture sur ce lot.
- Lire les règles, skills et références utiles dans le checkout du lot. Vérifier
  les protections et permissions effectives de chaque outil. Si une protection
  nécessaire manque, suspendre le geste concerné. Aucun relais ne transfère de
  secret, de droit de fusion ou de publication. Hormis le seul tag neuf prévu par
  P20, les interventions applicatives en PROD restent réservées à Marwane. Aucun
  agent ne se connecte à l'hôte PROD.
  Les limites propres à Hermes et au contrôleur Codex restent applicables
  (`scripts/ops/codex-controleur/README.md`).
- Hermes peut réaliser les opérations couvertes par ses outils, accès et mandat
  actuels. Aucun transfert systématique à Codex pour ces opérations ; une limite
  effective de profil ou de permissions reste opposable. Ce fichier ne lui accorde
  aucun droit et ne raccorde aucun runtime distant.
- Une opération lourde à la fois ; pas de build complet pour une correction de prose.
  Arrêter sur résultat vérifié, blocage documenté ou budget atteint ; ne poursuivre
  une boucle que pour un défaut ou un risque restant identifié.

## Chargement ciblé et commandes

- Architecture et commandes : lire les `package.json` racine/backend/frontend et
  `.nvmrc`. Monorepo npm : backend NestJS, frontend React Router SSR, `packages/*`.
  Scripts racine existants : `npm run lint`, `npm run typecheck`, `npm test`,
  `npm run build` ; préférer le workspace et le test concernés.
- Contrôles des skills : `scripts/governance/check-skills.sh` (résumé et codes de
  retour). État d'une PR et de sa CI : `scripts/ci/pr-state.sh` (lecture seule,
  attente bornée par `--attendre <s>`).
- Règles `.claude/rules/` : `backend.md`, `frontend.md`, `payments.md`,
  `deployment.md` ; `guardrails.md` avant modification d'une garde ;
  `security-hooks.md` pour les avertissements du plugin advisory ;
  `context7.md` pour une API externe incertaine ; `agent-doc-search.md` pour la recherche.
  Les hooks de protection du dépôt restent distincts du plugin advisory.
- **Revue des médias R1/R3.** Pour une vidéo de gamme ou pour créer, améliorer ou relire un article R1 ou R3,
  même « améliore cet article » ou « prépare un visuel », charger
  `automecanik-digital-intelligence` et lire [la méthode §6](.claude/skills/automecanik-digital-intelligence/references/medias.md)
  et les §4 et 7. Après l’inventaire, étudier les meilleures vidéos de la gamme
  avant le plan de page ou de film. Pour une image seule, suivre le §7.
  Séparer les références de chaque scène et de chaque bloc. Une image ou une
  vidéo peut inspirer l’un, l’autre ou les deux. Aucune capture à reprendre. Résoudre la gamme et le rôle, exécuter [le contrôle](.claude/skills/automecanik-digital-intelligence/scripts/verifier-medias.mjs)
  avant remise et joindre sa décision privée. Sans preuve, conserver le texte.
  Aucun rendu automatique. Une correction technique relève du domaine de code
  concerné. Clarifier si le périmètre reste ambigu.
  Charger uniquement le skill pertinent et ses références requises. Appel explicite
  seul pour `amk-no-prose`, `no-prose` et la relecture corrective `code-auto-review`.
  Garder les validations obligatoires, sans revue systématique.
- Écart récurrent. Une proposition par cause dans Improvement Check de la PR,
  avec preuves, qualité, conformité, reprises et coût observé. Aucun changement
  automatique des règles.
- Reprise. Retenir décisions actives, chemins et essais utiles du rapport de lot,
  des PR et de `git log`. Revalider Git avant écriture. Ne plus écrire dans
  `log.md` (figé depuis le 2026-10-26).
- Workspaces et chargement Claude/Codex/Hermes :
  `.claude/knowledge/workspaces.md`. Rôles Paperclip (historiques, décision 69) :
  `agents/*/AGENTS.md`, sans exécution ; ne pas les suivre comme instructions.
- Relecture d'un brouillon français : `.claude/prompts/_shared/editorial-review.md`
  avant intervention ; proposition motivée, sans publication ni écriture RAW/WIKI.

## Gouvernance

- Le monorepo est la seule source (décision 72 ; ADR-138 du vault, PR
  ak125/governance-vault#422). En vigueur = fusionné sur `main` :
  `.claude/governance/journal-des-principes.md` (#2093, #2107) et les contrats de
  département de `.spec/00-canon/ai-registry/agent-operating-map.yaml`, vérifiés
  par schéma en CI. Un principe nouveau s'écrit au journal par PR ; pas de
  nouvelle ADR.
- Fusion : trois circuits (`scripts/ci/merge-circuit.mjs`, workflow
  `🚦 Circuit de fusion`) ; leur état d'application est dans P20 du journal.
  Parmi les agents, seul le pilote général désigné par Marwane fusionne la PR que
  son accord nomme, aux conditions de P20, sans délégation. Aucun agent n'approuve
  ni n'arme l'auto-fusion.
- `ak125/governance-vault` : archive en lecture seule après déplacement (décision
  73, plan `docs/audit/mandat-ar-20261116/inventaire-vault-et-plan.md`). Une ADR
  du vault explique une décision ; elle n'est plus normative par elle-même. Jusqu'à
  l'archivage, ses PR restent signées et fusionnées par l'owner ; ne jamais écrire
  dans `app/.local/governance-vault/`. Un écart entre une règle et le code est à
  signaler ; le code observé n'accorde pas une dérogation de sécurité.
- Repository Control Plane : L1 `audit/registry/*.json` + L2
  `.spec/00-canon/repository-registry/*.yaml` = sources ; L3 canonical = projection.
  Voir `packages/registry/README.md`. Les documents legacy voisins ne deviennent
  pas normatifs par proximité. L'AI Operating Map
  `.spec/00-canon/ai-registry/agent-operating-map.yaml` : ses contrats de
  département sont en vigueur ; elle n'est ni un orchestrateur ni une preuve de
  capacités actives.
- Gardes existantes : `.ast-grep/rules/`, `.husky/pre-commit`,
  `scripts/agents/validate-agents-md.sh`. Ne pas inscrire IP, identifiant sensible
  ou clé dans les instructions d'agents.
