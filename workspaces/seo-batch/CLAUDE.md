# CLAUDE.md — Workspace SEO Batch (AutoMecanik)

> Workspace dédié aux campagnes SEO : keyword planning R0-R8, contenu sourcé WIKI (RAG réservé au chatbot), audits gammes et véhicules.

## Quand utiliser ce workspace

```bash
cd /opt/automecanik/app/workspaces/seo-batch && claude
```

Le [contrat commun](../../CLAUDE.md) s'applique avec les rôles de [AGENTS.md](AGENTS.md).
Héritage des instructions, skills et mémoire : [carte des workspaces](../../.claude/knowledge/workspaces.md).

## Règles spécifiques SEO

Voir `.claude/rules/seo-batch.md` pour :
- Sources WIKI validées et projections autorisées ; RAG réservé au chatbot, jamais source de génération SEO
- Pièges DB connus (`gamme_aggregates`, V-Level v5.0, vehicles)
- Anti-patterns (parts-feed re-scrape, naming "tecdoc")
