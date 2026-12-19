#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NEUTRALISÉ — PR-C (2026-07-02). Script inerte, ne rien exécuter.

Ancien rôle : téléchargeait un corpus brut multi-source par marque (Wikipedia,
Wikidata, NHTSA, Rappel Conso) vers `recycled/rag-knowledge/web/brands/`,
alimentant l'ancien pipeline content-RAG.

Motif : alimente l'ancien pipeline content-RAG abandonné par ADR-031 / ADR-046
(RAG = retrieval chatbot uniquement). La capture de sources canon passe par la
boucle RAW → WIKI (scraping gouverné → automecanik-raw/sources/ → WIKI).

Remplacement : skill /automecanik-digital-intelligence (collecte RAW sous P51).

Corps retiré volontairement : aucun téléchargement, aucune écriture RAG/DB, aucun
appel réseau. Sort en erreur pour empêcher toute exécution accidentelle.

Réf : audit/rag-legacy-inventory-2026-07-02.md. Rollback = git revert.
"""
import sys

sys.stderr.write(
    "NEUTRALISÉ (PR-C) — script inerte. Capture de sources = boucle RAW->WIKI "
    "(skill /automecanik-digital-intelligence). Voir audit/rag-legacy-inventory-2026-07-02.md.\n"
)
sys.exit(1)
