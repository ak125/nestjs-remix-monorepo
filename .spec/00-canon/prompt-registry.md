# Canonical Prompt Registry — R0 à R8

> **Date** : 2026-03-14
> **Version** : 1.0.0
> **Statut** : ACTIVE
> **Mise à jour** : 2026-12-11 (mandat HH)
>
> **Registre unique des prompts (mandat HH, 2026-12-11)** : ce fichier est le seul registre des prompts ; `.claude/prompts/_registry/canon-registry.md` renvoie ici. Les agents ont quitté `.claude/agents/` pour `workspaces/seo-batch/.claude/agents/` ; les chemins ci-dessous sont ceux du dépôt, vérifiés fichier par fichier le 2026-12-11. Les agents neutralisés (`r1-content-batch`, `conseil-batch`, `r4-content-batch`, `r6-content-batch`, `r7-brand-rag-generator`) et le skill `seo-content-architect` (avec ses fiches de rôle `references/*.md`) sont retirés par le même mandat ; la référence des rôles est `.spec/00-canon/role-matrix.md`, les contrats exécutables sont dans `packages/seo-role-contracts/`.
>
> **Carte du circuit (2026-11-15, mandat AD)** : les pièces qui exécutent le circuit du contenu sont nommées dans `.claude/skills/automecanik-digital-intelligence/references/circuit.md` (déplacée le 2026-12-13 depuis le skill `seo-content-loop`, retiré : mandat HE, complément 16). Les prompts marqués « retiré » n’avaient aucun lecteur (preuves : `audit/seo-content-circuit-2026-11-15.md`). R3_CONSEILS, R5_DIAGNOSTIC et leurs fichiers `_shared` restent listés jusqu’à la livraison du mandat AB.

Ce registre est la table de vérité reliant chaque rôle canonique à son triplet (planner/generator/validator), ses agents, services, tables et routes réels.

---

## Matrice par rôle

### R0_HOME

| Couche | Artefact |
|--------|----------|
| Planner | — (pas de planner dédié) |
| Generator | — (pas de generator dédié) |
| Validator prompt | — |
| Execution agent | `workspaces/seo-batch/.claude/agents/r0-home-execution.md` |
| Validator agent | `workspaces/seo-batch/.claude/agents/r0-home-validator.md` |
| Skill reference | — |
| Page contract | `packages/seo-role-contracts/src/contracts/r0.ts` (`R0_HOME_CONTRACT`) — successeur de `r0-page-contract.constants.ts`, retiré le 2026-05-13 par #454 (commit `2c619e78c3`, « superseded by @repo/seo-role-contracts ») |
| Services | routes frontend home |
| Tables DB | — |
| Routes frontend | `/` (home) |
| Fichier de route | `frontend/app/routes/_index.tsx` |

---

### R1_ROUTER

| Couche | Artefact |
|--------|----------|
| Planner | — retiré 2026-11-15 (mandat AD, sans lecteur) |
| Generator | — retiré 2026-11-15 (mandat AD, sans lecteur) |
| Validator prompt | — retiré 2026-11-15 (mandat AD, sans lecteur) |
| Execution agent | — (inline via R1ContentPipelineService) |
| Validator agent | `workspaces/seo-batch/.claude/agents/r1-router-validator.md` (maximum, 231 lignes) |
| Content batch | — retiré 2026-12-11 (mandat HH ; `r1-content-batch` neutralisé depuis le 2026-07-19) |
| Skill reference | — retirée 2026-12-11 avec le skill `seo-content-architect` (mandat HH) ; rôle canon : `.spec/00-canon/role-matrix.md` §R1 |
| Page contract | `backend/src/config/page-contract-r1.schema.ts` |
| Keyword plan | `backend/src/config/r1-keyword-plan.constants.ts` |
| Services | `r1-content-pipeline.service.ts`, `r1-keyword-plan-gates.service.ts`, `content-refresh.processor.ts` |
| LLM templates | `r1_intent_lock`, `r1_serp_pack`, `r1_section_copy`, `r1_gatekeeper` |
| Tables DB | `__seo_gamme_purchase_guide` (colonnes r1_*), `__seo_r1_keyword_plan` |
| Routes frontend | `/pieces/{slug}-{pgId}.html` |
| Fichier de route | `frontend/app/routes/pieces.$slug.tsx` |

---

### R2_PRODUCT

| Couche | Artefact |
|--------|----------|
| Planner | — (pas de planner dédié) |
| Generator | — (pas de generator prompt dédié) |
| Validator prompt | — |
| Execution agent | — |
| Validator agent | `workspaces/seo-batch/.claude/agents/r2-product-validator.md` |
| Keyword planner | `workspaces/seo-batch/.claude/agents/r2-keyword-planner.md` |
| Skill reference | — retirée 2026-12-11 avec le skill `seo-content-architect` (mandat HH) ; rôle canon : `.spec/00-canon/role-matrix.md` §R2 |
| Page contract | `backend/src/config/page-contract-r2.schema.ts` — absent sur main au 11 déc. 2026 (jamais présent dans l'historique git ; l'ancien canon-registry le notait « ❌ gap ») |
| Keyword plan | `backend/src/config/r2-keyword-plan.constants.ts` |
| Services | services produit / catalogue |
| Tables DB | `__seo_r2_keyword_plan` |
| Routes frontend | `/pieces/{gamme}/{marque}/{modele}/{type}.html` |

---

### R3_CONSEILS

| Couche | Artefact |
|--------|----------|
| Planner | `.claude/prompts/R3_CONSEILS/planner.md` (maximum, 195 lignes) |
| Generator | `.claude/prompts/R3_CONSEILS/generator.md` (hardened, S4 gate procédurale) |
| Validator prompt | `.claude/prompts/R3_CONSEILS/validator.md` |
| Execution agent | — (inline via conseil-enricher) |
| Validator agent | `workspaces/seo-batch/.claude/agents/r3-conseils-validator.md` (maximum, 235 lignes) |
| Image prompt | `workspaces/seo-batch/.claude/agents/r3-image-prompt.md` |
| Skill reference | — retirée 2026-12-11 avec le skill `seo-content-architect` (mandat HH) ; rôle canon : `.spec/00-canon/role-matrix.md` §R3 |
| Page contract | `backend/src/config/page-contract-r3.schema.ts` |
| Keyword plan | `backend/src/config/keyword-plan.constants.ts` |
| Services | `conseil-enricher.service.ts`, `content-refresh.processor.ts` |
| LLM templates | `seo_content_R3` |
| Tables DB | `__seo_gamme_conseil`, `__seo_r3_keyword_plan` |
| Routes frontend | `/blog-pieces-auto/{alias}` |

---

### R4_REFERENCE

| Couche | Artefact |
|--------|----------|
| Planner | — retiré 2026-11-15 (mandat AD, sans lecteur) |
| Generator | — retiré 2026-11-15 (mandat AD, sans lecteur) |
| Validator prompt | — retiré 2026-11-15 (mandat AD, sans lecteur) |
| Execution agent | `workspaces/seo-batch/.claude/agents/r4-reference-execution.md` |
| Validator agent | `workspaces/seo-batch/.claude/agents/r4-reference-validator.md` |
| Content batch | — retiré 2026-12-11 (mandat HH ; `r4-content-batch` neutralisé depuis le 2026-10-05) |
| Keyword planner | `workspaces/seo-batch/.claude/agents/r4-keyword-planner.md` |
| Skill reference | — retirée 2026-12-11 avec le skill `seo-content-architect` (mandat HH) ; rôle canon : `.spec/00-canon/role-matrix.md` §R4 |
| Page contract | `backend/src/config/page-contract-r4.schema.ts`, `page-contract-r4-media.schema.ts` |
| Keyword plan | `backend/src/config/r4-keyword-plan.constants.ts` |
| Services | `ReferenceService`, `page-role-validator.service.ts`, `content-refresh.processor.ts` |
| LLM templates | `seo_content_R4` |
| Tables DB | `__seo_reference`, `__seo_r4_keyword_plan` |
| Routes frontend | `/reference-auto/{slug}`, `/reference-auto/intent/{intent}`, `/reference-auto/systeme/{system}` |
| Fichier de route | `frontend/app/routes/reference-auto.$slug.tsx`, `frontend/app/routes/reference-auto._index.tsx` |

---

### R5_DIAGNOSTIC

| Couche | Artefact |
|--------|----------|
| Planner | `.claude/prompts/R5_DIAGNOSTIC/planner.md` (maximum, 191 lignes) |
| Generator | `.claude/prompts/R5_DIAGNOSTIC/generator.md` (hardened) |
| Validator prompt | `.claude/prompts/R5_DIAGNOSTIC/validator.md` |
| Execution agent | `workspaces/seo-batch/.claude/agents/r5-diagnostic-execution.md` |
| Validator agent | `workspaces/seo-batch/.claude/agents/r5-diagnostic-validator.md` (maximum, 235 lignes) |
| Skill reference | — retirée 2026-12-11 avec le skill `seo-content-architect` (mandat HH) ; rôle canon : `.spec/00-canon/role-matrix.md` §R5 |
| Page contract | `backend/src/config/page-contract-r5.schema.ts` |
| Keyword plan | `backend/src/config/r5-diagnostic.constants.ts` |
| Services | `diagnostic.service.ts`, `diagnostic.controller.ts`, `content-refresh.processor.ts` |
| Schemas | `diagnostic-contract.schema.ts`, `diagnostic-input.schema.ts`, `evidence-pack.schema.ts` |
| Tables DB | `__seo_gamme_diagnostic` (si existe) |
| Routes frontend | `/diagnostic-auto/{slug}`, `/diagnostic-auto/`, `/diagnostic` |
| Fichier de route | `frontend/app/routes/diagnostic-auto.$slug.tsx`, `frontend/app/routes/diagnostic-auto._index.tsx` |

---

### R6_GUIDE_ACHAT

| Couche | Artefact |
|--------|----------|
| Planner | — retiré 2026-11-15 (mandat AD, sans lecteur) |
| Generator | — retiré 2026-11-15 (mandat AD, sans lecteur) |
| Validator prompt | — retiré 2026-11-15 (mandat AD, sans lecteur) |
| Execution agent | — (inline via buying-guide-enricher) |
| Validator agent | `workspaces/seo-batch/.claude/agents/r6-guide-achat-validator.md` (maximum, 254 lignes) |
| Support validator | `workspaces/seo-batch/.claude/agents/r6-support-validator.md` (hors matrice cœur) |
| Content batch | — retiré 2026-12-11 (mandat HH ; `r6-content-batch` neutralisé depuis le 2026-07-19) |
| Keyword planner | `workspaces/seo-batch/.claude/agents/r6-keyword-planner.md` |
| Image prompt | `workspaces/seo-batch/.claude/agents/r6-image-prompt.md` |
| Skill reference | — retirée 2026-12-11 avec le skill `seo-content-architect` (mandat HH) ; rôle canon : `.spec/00-canon/role-matrix.md` §R6 |
| Page contract | `backend/src/config/page-contract-r6.schema.ts` |
| Keyword plan | `backend/src/config/r6-keyword-plan.constants.ts` |
| Services | `buying-guide-enricher.service.ts`, `content-refresh.processor.ts` |
| Tables DB | `__seo_gamme_purchase_guide`, `__seo_r6_keyword_plan` |
| Routes frontend | `/guide-achat/{alias}` |

---

### R7_BRAND

| Couche | Artefact |
|--------|----------|
| Planner | — retiré 2026-11-15 (mandat AD, sans lecteur) |
| Generator | — retiré 2026-11-15 (mandat AD, sans lecteur) |
| Validator prompt | — retiré 2026-11-15 (mandat AD, sans lecteur) |
| Execution agent | `workspaces/seo-batch/.claude/agents/r7-brand-execution.md` |
| Validator agent | `workspaces/seo-batch/.claude/agents/r7-brand-validator.md` |
| RAG generator | — retiré 2026-12-11 (mandat HH ; `r7-brand-rag-generator` neutralisé depuis le 2026-07-19) |
| Keyword planner | `workspaces/seo-batch/.claude/agents/r7-keyword-planner.md` |
| Skill reference | — retirée 2026-12-11 avec le skill `seo-content-architect` (mandat HH) ; rôle canon : `.spec/00-canon/role-matrix.md` §R7 |
| Page contract | `backend/src/config/page-contract-r7.schema.ts` |
| Keyword plan | `backend/src/config/r7-keyword-plan.constants.ts` |
| Schema | `backend/src/config/brand-role-map.schema.ts` — absent sur main au 11 déc. 2026 (retiré le 2026-05-13 par #454, commit `2c619e78c3` ; le message renvoie à `packages/seo-role-contracts/` en général, sans successeur pour la validation des `role_map.json`) |
| RAG | `/opt/automecanik/rag/knowledge/constructeurs/{brand}.md` + `role_map.json` |
| Tables DB | `__seo_r7_keyword_plan` |
| Routes frontend | `/constructeurs/{brand}` |
| Fichier de route | `frontend/app/routes/constructeurs.$.tsx` |

---

### R8_VEHICLE

| Couche | Artefact |
|--------|----------|
| Planner | — retiré 2026-11-15 (mandat AD, sans lecteur) |
| Generator | — retiré 2026-11-15 (mandat AD, sans lecteur) |
| Validator prompt | — retiré 2026-11-15 (mandat AD, sans lecteur) |
| Execution agent | `workspaces/seo-batch/.claude/agents/r8-vehicle-execution.md` |
| Validator agent | `workspaces/seo-batch/.claude/agents/r8-vehicle-validator.md` |
| Keyword planner | `workspaces/seo-batch/.claude/agents/r8-keyword-planner.md` |
| Skill reference | — retirée 2026-12-11 avec le skill `seo-content-architect` (mandat HH) ; rôle canon : `.spec/00-canon/role-matrix.md` §R8 |
| Page contract | `backend/src/config/page-contract-r8.schema.ts` |
| Keyword plan | `backend/src/config/r8-keyword-plan.constants.ts` |
| Services | `vehicle-rag-generator.service.ts`, `R8VehicleEnricherService` |
| Tables DB | `__seo_r8_*` (7 tables) |
| Routes frontend | `/vehicule/{slug}` |

---

## Orchestrateur transverse

| Artefact | Path |
|----------|------|
| Keyword planner orchestrateur | `workspaces/seo-batch/.claude/agents/keyword-planner.md` (canon-aware) |
| Page roles canon | `.spec/00-canon/role-matrix.md` (la fiche `page-roles.md` du skill `seo-content-architect` est retirée le 2026-12-11, mandat HH) |
| Gouvernance G1-G5 | `.spec/00-canon/role-matrix.md` §« Couche de gouvernance transverse (G*) » |
| Stop conditions partagées | `.claude/prompts/_shared/stop-conditions.md` |
| Quality constraints partagées | `.claude/prompts/_shared/quality-constraints.md` |
| Upstream required partagé | `.claude/prompts/_shared/upstream-required.md` |
| Write/publish boundary partagé | — retiré 2026-11-15 (mandat AD, sans lecteur) |
| Relecture éditoriale partagée | `.claude/prompts/_shared/editorial-review.md` |

---

## Compteurs

| Type | Nombre |
|------|--------|
| Prompts (planner+generator+validator) | 2 × 3 = 6 (R3, R5 ; 15 retirés le 2026-11-15) |
| Agents exécution | 5 (R0, R4, R5, R7, R8) |
| Agents validator | 10 (R0-R8 + R6_SUPPORT) |
| Agents keyword planner | 6 (R2, R4, R6, R7, R8 + orchestrateur) |
| Agents content batch | 0 (R1, R4, R6 retirés le 2026-12-11, mandat HH) |
| Agents image prompt | 2 (R3, R6) |
| Skill references | 0 (9 fiches retirées le 2026-12-11 avec `seo-content-architect` ; rôles : `.spec/00-canon/role-matrix.md`) |
| Blocs partagés | 4 (_shared/ : stop-conditions, quality-constraints, upstream-required, editorial-review) |
| **Total artefacts** | **33** (somme des lignes ci-dessus au 2026-12-11 ; l'ancien total, 55, ne correspondait pas à la somme de ses lignes, 45) |

---

## Gaps identifiés

Repris de l'ancien `.claude/prompts/_registry/canon-registry.md` (mandat HH, 2026-12-11).

| Gap | Rôle | Impact | Action recommandée |
|-----|------|--------|--------------------|
| Pas de page-contract R2 | R2 | Faible (transactional) | Créer si R2 editorial enrichment prévu |
| Pas d'enricher R7 | R7 | Moyen | Créer quand pipeline R7 sera opérationnel |
| R0 sans prompts 3-prompt | R0 | Faible (hub non-editorial) | Acceptable |

---

## Règle de maintenance

1. Tout nouvel artefact prompt/agent/skill doit être ajouté à ce registre
2. Tout artefact supprimé doit être retiré du registre
3. Les paths doivent pointer vers des fichiers existants (vérifier avec `ls`)
4. Ce registre est la seule source de vérité pour la cartographie des prompts
