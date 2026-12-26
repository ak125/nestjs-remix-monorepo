# SEO Batch — rôles et sources

Lire [CLAUDE.md](CLAUDE.md) pour le contrat du workspace et [les règles SEO](.claude/rules/seo-batch.md) avant toute opération. Les responsabilités des rôles sont décrites ici.

> Historique (décisions 72 et 73) : les ADR citées dans ce fichier sont des archives du vault ; elles expliquent une décision sans être normatives. Une règle est en vigueur si le journal des principes la reprend (`../../.claude/governance/journal-des-principes.md`) : ADR-046 et ADR-047 → P12 (un seul générateur par rôle, encore une cible) ; ADR-031 → P10 et P11. ADR-027 et ADR-050 n'y ont aucun principe : leurs règles restent écrites ici, écart à trancher par l'owner (issue #2232).

## Règle d'ownership

P12 fixe la cible d’un générateur par rôle. Vérifier le rôle dans `packages/seo-roles/`, son contrat dans `packages/seo-role-contracts/` et le consommateur réel. Ce tableau historique ne suffit pas à établir quel service fonctionne aujourd’hui.

---

## Tableau ownership R0-R8 (état 2026-05-07)

| Rôle | Générateur LIVE | Type | Fichier | Contract (Phase 2) |
|------|-----------------|------|---------|---------------------|
| **R0_HOME** | _aucun enricher dédié_ (l'accueil renvoie vers R1, R2, R3, R7, R8 et l'outil `/diagnostic-auto`, cf. `.spec/00-canon/role-matrix.md` § R0) | — | — | `packages/seo-role-contracts/src/contracts/r0.ts` |
| **R1_ROUTER** | _aucun_ (retiré 2026-07) | — | — | `r1.ts` |
| **R2_PRODUCT** | _aucun_ (retiré 2026-11) | — | — | `r2.ts` |
| **R3_CONSEILS** | _aucun_ (retiré 2026-07) | — | — | `r3.ts` |
| **R4_REFERENCE** | `R4ContentEnricherService` | NestJS service | `backend/src/modules/admin/services/r4-content-enricher.service.ts` | `r4.ts` |
| **R6_GUIDE_ACHAT** | `BuyingGuideEnricherService` | NestJS service | `backend/src/modules/admin/services/buying-guide-enricher.service.ts` | `r6.ts` |
| **R7_BRAND** | `R7BrandEnricherService` | NestJS service | `backend/src/modules/admin/services/r7-brand-enricher.service.ts` | `r7.ts` |
| **R8_VEHICLE** | `R8VehicleEnricherService` | NestJS service | `backend/src/modules/admin/services/r8-vehicle-enricher.service.ts` | `r8.ts` |

**Note R5** : déprécié par [[ADR-027-r5-consolidation-into-r3-s2-diag]]. Aucun générateur LIVE.

**Note R1** : les deux producteurs RAG→R1 (`R1EnricherService` slots DB, `R1ContentFromRagService` page HTML) ont été **retirés** — le RAG n'a aucune autorité d'écriture contenu (ADR-031/046). Les lignes `__seo_r1_gamme_slots` existantes restent **servies en lecture** ; aucun producteur WIKI→R1 n'existe encore. Méthode canon de production : skill `automecanik-digital-intelligence` (NO-RAG).

---

## Préparer une intervention

- Pour les faits, utiliser les fiches WIKI validées et leurs projections autorisées (P10 et P11). Le RAG reste réservé au chatbot. Si les preuves manquent, indiquer ce qui manque et suspendre la génération.
- Pour les mesures, vérifier la provenance dans `__seo_keywords` et la disponibilité de l’import gouverné (P53). Ne pas lire directement les CSV de RAW. Si le raccordement manque, suspendre l’opération.
- Les agents de `.claude/agents/` peuvent aider à préparer ou relire un plan dans leur périmètre. Écarter les étapes qui demandent du contenu RAG, même si elles figurent encore dans une ancienne consigne. Une proposition de plan ne vaut pas autorisation de publication.

## Anciens générateurs

- R1. L’ancien générateur (`generate-content-r1.py`) a été retiré du dépôt. Ne pas le recréer. Voir la note R1 ci-dessus.
- Corpus web. Le déplacement vers `scripts/wiki-generators/gamme-from-web-corpus-generator.py` est documenté dans le commit 3a63f9c6b5. Ce repère historique ne donne aucune autorisation d’exécution.
- Diagnostic, curation et marques. Les anciens chemins de matérialisation directe, d’import et de synchronisation ne sont plus des commandes de ce workspace. Passer par la proposition WIKI, la validation et la projection du rôle concerné. Ne pas alimenter directement le RAG ni remplacer la synchronisation canonique des marques.

## Refs

Les ADR ci-dessous sont des archives du vault (décision 73), non normatives.

- [[ADR-046-r-stack-single-generator-and-layers]] — cadre L0-L5 + 1 générateur par rôle
- [[ADR-047-seo-role-contracts-as-code]] — contract package SoT comportemental
- [[ADR-050-quality-history-and-drift-detection]] — observabilité enrichers
- Plan : `/home/deploy/.claude/plans/je-remarque-une-faiblesse-eventual-flamingo.md` Phase 1 PR-C
- Memory : `feedback_no_bricolage_clean_layer.md`, `feedback_canon_rule_live_iff_adr_accepted.md` (historique : contraire à la règle de vigueur du journal, décision 72)
