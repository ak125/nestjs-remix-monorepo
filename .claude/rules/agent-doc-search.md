# Recherche documentaire — sources ciblées

- L1 + L2 sont les sources ; le registre canonical est une projection à vérifier.
- Ne pas ajouter un wrapper de recherche ou créer
  un index/RAG parallèle. `.claude/knowledge/` référence l'archive du vault sans la dupliquer.
- Une recherche Markdown ne prouve ni une vérité métier ni un état servi :
  confronter le constat au contrat, au code ou au runtime concerné.
- Agents sans filesystem : utiliser leurs API/MCP de lecture réellement
  disponibles ; l'absence d'accès local n'autorise aucun accès supplémentaire.
