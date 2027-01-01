# CLAUDE.md — Workspace Wiki (AutoMecanik)

> Workspace dédié au sas wiki documentaire (ADR-031 / ADR-033) : production de proposals frontmatter v2.0.0, validation locale via les quality gates, anti-patterns figés ADR-033 §D3.

## Quand utiliser ce workspace

```bash
cd /opt/automecanik/app/workspaces/wiki && claude
```

Le [contrat commun](../../CLAUDE.md) s'applique avec les rôles de [AGENTS.md](AGENTS.md).
Héritage des instructions, skills et mémoire : [carte des workspaces](../../.claude/knowledge/workspaces.md).

## Règles spécifiques wiki

`.claude/rules/wiki-batch.md` porte les sources de vérité, le schema frontmatter,
les quality gates, les interdits ADR-033 §D3 et les markers de commit.

Voir `.claude/canon-mirrors/agent-exit-contract.md` à la racine du monorepo pour le contrat de sortie obligatoire (AEC : coverage manifest, 5 états séparés, statuts autorisés ; version dans son en-tête). C'est la copie déclarée, générée depuis sa source et contrôlée par hash. La copie locale `.claude/canon-mirrors/agent-exit-contract.md` du workspace (v1.0.0) est périmée et ne fait pas foi ; son retrait attend la décision de l'owner (question D16, `docs/audit/mandat-bc-20261116/etape-2.md`).

## Validation des consommateurs

**Critère go Partie 3 consommateurs** (DB / RAG / SEO / blog / diag / chatbot) : `wiki-readiness-check.py = READY` (PR-F). Tant que ce n'est pas vrai, **aucun branchement consommateur**. Big-bang quand la chaîne est prête (garde-fou utilisateur #12 : pas de bricolage hybride transitoire).

Règles en vigueur : P10, P11 et P19 du journal des principes (`.claude/governance/journal-des-principes.md`, racine du monorepo).
Les ADR citées sont des archives du vault, non normatives.

---

_Workspace créé Phase 2 ADR-033 (PR-B) — voir `README.md` pour usage._
