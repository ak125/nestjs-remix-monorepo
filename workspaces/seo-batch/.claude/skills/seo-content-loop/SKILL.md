---
name: seo-content-loop
disable-model-invocation: true
description: "[REMPLACÉ 2026-12-11 → /automecanik-digital-intelligence] Méthode opératoire retirée : le contenu éditorial d'une gamme se produit désormais par une session sous le skill racine automecanik-digital-intelligence (décision de Marwane du 2026-12-11, principe P52 du journal). Ce fichier ne garde que la carte du circuit RAW → WIKI → projection, qui reste en place et décrite ici pour les registres qui y renvoient."
license: Internal - Automecanik
version: "2.0"
allowed-tools: Read
---

# seo-content-loop — REMPLACÉ (2026-12-11)

La méthode opératoire de ce skill (boucle scraping → RAW → WIKI → projection → score, itérée) est
**retirée comme méthode**. Constat qui a motivé la décision : la boucle ne sortait aucune fiche
(run `knowledge-jobs` du 2026-12-10 : 13 propositions WIKI bloquées, 0 promue ; même état le
2026-11-29).

## Remplacement

- **Méthode** : skill racine `/automecanik-digital-intelligence` (`.claude/skills/automecanik-digital-intelligence/`),
  chargé depuis la racine du dépôt et depuis ce workspace (les skills des dossiers parents sont
  découverts).
- **Règle** : principe P52 de `.claude/governance/journal-des-principes.md` ; P10 et P11
  restent en vigueur.
- Rien n'est arrêté ni retiré par ce remplacement : `knowledge-jobs`, le collecteur RAW, le
  WIKI et ses exports tournent comme avant. La carte ci-dessous les décrit.

Rollback : `git revert` du commit de remplacement.

## Carte du circuit — une pièce canon par étape

> **Carte unique** des pièces du circuit (mandat AD, 2026-11-15). Les règles en vigueur sont au journal des principes (origine : ADR-031/046/059/083/114/119, archive du vault) ;
> cette carte nomme seulement la pièce qui exécute chaque étape. Les autres registres pointent ici :
> `.claude/prompts/_registry/canon-registry.md`, `.spec/00-canon/prompt-registry.md`,
> `.spec/00-canon/artefact-registry.md` et le handoff `raw-to-wiki` de `.spec/00-canon/ai-registry/agent-operating-map.yaml`
> (correctifs propriétaire préparés). `audit/registry/canonical.json` reste une projection générée.
> Preuves d'usage et pièces retirées : `audit/seo-content-circuit-2026-11-15.md`.

| # | Étape | Pièce canon | Déclencheur réel | Preuve d'usage (2026-11-15) |
|---|-------|-------------|------------------|-----------------------------|
| 1 | Besoin et brief | file d'issues GitHub (ADR-128 D1), routine `pilote-file.yml` | cron horaire | run planifié vert 14:06Z |
| 2 | Capture | `automecanik-raw/_scripts/auto-capture-runner.py` (allowlist `manifests/ingestion-allowlist.yaml`) + run `RUN_TARGETED_RAW_TO_WIKI` → `sources/web-research/<gamme>/` | session sous mandat | 5 exécutions tracées, dernière 14:42Z |
| 3 | RAW | `automecanik-raw/_scripts/gates.py` (gates I/J), `regen-manifests.py` | pre-commit RAW + CI `raw-checksum-verify` | 18 exécutions tracées |
| 4 | WIKI (proposition) | skill `workspaces/wiki/.claude/skills/wiki-proposal-writer` → `proposals/` | session sous mandat | lu 10 fois en sessions, dernière 14:04Z |
| 5 | Contrôle WIKI | `_scripts/validate-frontmatter.py`, `_scripts/quality-gates.py`, `_scripts/gates/` | CI `lint` + `wiki-quality-gates` + `knowledge-jobs` | main : `lint` vert 11-14, `wiki-quality-gates` vert 11-04 ; run quotidien 07:00Z |
| 6 | Étape 11 (qualification technique + contestation) | **aucune pièce câblée** : ADR-131 `proposed` (vault PR #413), condition `technical_qualification_pass` à lire par le décideur | — | mandat S en cours |
| 7 | Promotion | `_scripts/promotion_decision.py` (décideur unique), via `_scripts/promote.py --apply` | `knowledge-jobs.timer` 08:00 Paris (hors dépôt) | run 07:00Z : 0 éligible, 13 bloquées |
| 8 | Export | `_scripts/build_exports_seo.py` → `exports/seo` ; `exports/rag` pour le chatbot | `.github/workflows/wiki-exports-seo-generate.yml` 02:15 UTC | run planifié vert 02:20Z |
| 9 | Projection DB | `backend/src/modules/seo-projection/` (feeder BullMQ → writer) → `__seo_content_blocks`, `__seo_entity_facts`, `__seo_projection_runs` | feeder planifié | 42 runs `succeeded`, dernier 02:00Z |
| 10 | Consommation | `seo-projection-reader.service.ts` sous `SEO_PROJECTION_READ_V1` + `SEO_PROJECTION_READ_CANARY` | rendu SSR | flags OFF par défaut : projeté ≠ servi |
| 11 | Chatbot (hors chaîne contenu) | `scripts/cron/sync-rag-from-wiki.sh` : `exports/rag` → `automecanik-rag/knowledge` | cron horaire | no-op 15:00Z ; dernier commit RAG 2026-07-19 |
| 12 | Mesure | skills `v5-guardian` (lignes existantes), `seo-gamme-audit` (rendu), `content-audit` ; GSC/GA4 | session sous mandat | aucune invocation `Skill` tracée depuis 2026-10-03 |

Point d'entrée unique de la boucle : non décidé. Le projet **ADR-136** (PR vault #418, jamais fusionnée) ne sera pas
ratifié dans le vault, devenu archive : la décision revient à l'owner. Tant qu'elle n'est pas prise, aucune pièce de
cette carte n'est créée ni activée au nom de la carte.
