# R1 Content & Media Contract

> Version 1.0 — 2026-03-24

## Rôle de la page R1

Page gamme/catégorie. Intention : **aider l'utilisateur à trouver la bonne pièce pour son véhicule**.

## Sources de contenu

| Couche | Table / Source | Générateur | Rôle |
|--------|---------------|-----------|------|
| Corpus SEO long | `__seo_gamme.sg_content` | `/content-gen --r1` (editorial.md), neutralise le 2026-07-02 → `seo-content-loop` (retiré le 2026-12-13) → `automecanik-digital-intelligence` ; prompt retiré le 2026-11-15, skill retiré le 2026-12-11 | 1500-2000 mots, 6-8 H2, maillage interne |
| Micro-sections UX | `__seo_r1_gamme_slots.r1s_*` | `r1-content-batch` agent (generator.md, prompt retiré le 2026-11-15 ; agent retiré le 2026-12-11) | Courtes (<150 mots), scannables, rendues directement |
| Keyword plan | `__seo_r1_keyword_plan` | `r1-keyword-planner` agent | Intent, section terms, anti-cannib R3 |

### Relation editorial.md / generator.md

> Historique : ces deux prompts ont été retirés le 2026-11-15 (mandat AD, sans lecteur) ; leur contenu reste dans l'historique Git.

- **editorial.md** : génère `sg_content` — corpus SEO riche, H2 dynamiques
- **generator.md** : génère `r1s_*` — micro-copy (buy_args, equip, motorisations, faq, intro_role)
- Les deux coexistent sur la page. Pas de chevauchement : `sg_content` = contenu long, `r1s_*` = widgets courts.

## Images R1 après B4

À la création ou à la révision, le skill `automecanik-digital-intelligence` examine les besoins visuels. Une demande de média reste une proposition privée. Le texte seul est possible. Les commandes de génération RAG ont été retirées des trois écrans et de l’API. Les données RAG affichées sur d’anciennes lignes sont historiques. La curation manuelle et les images sélectionnées restent en place.

### Provenance WIKI des conseils associés

R1 compose les rôles existants. Pour R3, monter en lecture seule une même révision WIKI approuvée avec `exports/seo` (variable `SEO_PROJECTION_EXPORTS_ROOT`), `wiki/gamme` et `_meta/source-catalog.yaml`. L’écriture vérifie la fiche, son empreinte, les sections et leurs sources actives. L’absence de preuve bloque l’écriture avec un conflit `gate_blocked`. Une relecture nécessite la révision correspondante. Le lecteur ne consulte ni RAW ni WIKI. Les lignes anciennes doivent être contrôlées avant activation. Les options de lecture restent inchangées.

### Corps R1 depuis la fiche WIKI projetée (mandat KR)

Éteint par défaut. La lecture ne s'ouvre que pour une paire `R1_ROUTER@gamme:<alias>` inscrite dans `SEO_PROJECTION_READ_CANARY`, réglage `SEO_PROJECTION_READ_V1` allumé. Hors de ce cas : aucune lecture, aucune décision, réponse et clé de cache inchangées.

La page ne lit ni le fichier d'export, ni RAW, ni le RAG : elle lit la projection en base de la fiche par le lecteur commun (`SeoProjectionReaderService`, RPC `get_active_seo_projection`). Aucune fiche ne déclare de bloc `R1_ROUTER` : le corps est composé des blocs des rôles existants, par une table unique (`backend/src/modules/seo-projection/projection-r1.wiki.ts`).

| Ordre | Rôle / section de la fiche | Titre H2 | Obligatoire |
|---|---|---|---|
| 1 | `R3_CONSEILS` / `function` | Rôle | oui |
| 2 | `R4_REFERENCE` / `variants` | Variantes | non |
| 3 | `R6_GUIDE_ACHAT` / `selection_criteria` | Critères de choix | oui |
| 4 | `R6_GUIDE_ACHAT` / `quality_tiers` | Niveaux de qualité | non |
| 5 | `R3_CONSEILS` / `faq` | Questions fréquentes | non |

Les autres sections de la fiche (symptômes, entretien, remplacement, pièces liées) restent sur leurs pages et ne sont pas reprises en R1. Un bloc sans source, deux blocs pour une même section ou une section obligatoire absente : la fiche n'est pas servie.

Règle de bascule (question 95, 23/12/2026) : la page compare les sujets traités, pas la longueur. Un texte plus court ou une FAQ plus courte ne refuse plus la fiche ; le journal garde un avertissement. La liste des sujets vit à un seul endroit, `R1_ROUTER_CONTRACT.core_topics` (`packages/seo-role-contracts/src/contracts/r1.ts`) ; le contrôle est `checkR1Topics` (`projection-r1.wiki.ts`).

| Sujet | Réponse acceptée | Peut manquer avec un motif relu |
|---|---|---|
| Compatibilité | sélecteur de véhicule de la page | oui |
| Prix | un montant en euros, dans la fiche (sur la même ligne que le mot prix, tarif, coût ou budget) ou dans un bloc de la page | jamais |
| Types | section `variants` affichée et non vide | oui |
| Marques | bloc des marques de la page, non vide | oui |
| Précautions | une consigne adressée au lecteur dans le texte affiché ; la description d'un dégât ne suffit pas | oui |

- Le contrôle lit le texte affiché après les filtres de R1 : une FAQ sans paires question et réponse ne compte pas. `packages/seo-role-contracts/src/__fixtures__/r1-displayed-text.json` sert aux tests du backend et du frontend ; si les filtres de la page changent, le test du frontend échoue et `displayedR1Sections` doit suivre.
- Un bloc de page compte seulement s'il est affiché pour la gamme et ne dépend pas de l'ancien texte. Aujourd'hui la page n'écrit aucun prix de cette façon : le sujet « Prix » reste sans réponse et la fiche est refusée.
- Causes de refus, dans l'ordre : `TOPIC_UNANSWERED` (sujet sans réponse), `PRECAUTION_LOST` (une précaution déjà servie disparaît sans avis écrit du département 11), `REVIEW_NOT_PROVEN` (relecture indépendante non prouvée). Le journal nomme les sujets et les précautions en clair, et donne toutes les causes relevées.
- Déclarations portées par la fiche, lues dans les `facts` de la projection : `r1_topic_absent:<sujet>` (motif), `r1_precautions_avis_11` (avis), `r1_independent_review` (empreinte `sha256:` du rapport de relecture). Le WIKI n'émet encore aucune des trois : sans elles, la bascule est refusée. Une fiche promue ne prouve pas à elle seule la relecture indépendante.

En cas de refus, la page garde son corps en entier ; les deux sources ne sont jamais mélangées. La décision est journalisée (`R1ProjectionDecisionService`) et la réponse d'une gamme du canary porte `r1Projection` (statut, source du corps, cause du repli, sujets sans réponse, mesures).

Cache : la réponse construite prend le suffixe `.r1p1` dès qu'une paire R1 est au canary, réglage allumé ; éteindre le réglage revient aux clés d'avant. Une modification du canary, réglage allumé, est vue au plus tard à l'expiration du cache (1 h) ou après purge admin de la gamme. `meta_title`, `meta_description`, H1, URL et micro-sections `r1s_*` ne sont pas touchés.

### Inventaire historique des builders isolés

| Slot | Builder | Intention visuelle | RAG champs | Rendu |
|------|---------|-------------------|-----------|-------|
| HERO | `hero.builder.ts` | Photo produit, confiance | domain.role, selection.criteria | Hero section (image principale) |
| TYPES | `types.builder.ts` | Clarification variantes | selection.criteria, confusion_with | Section S4 (après contenu éditorial) |
| PRICE | `price.builder.ts` | Texte seul par défaut (voir la règle sous le tableau) | cost_range, criteria | Section S4 (après buy arguments) |
| LOCATION | `location.builder.ts` | Texte seul par défaut (voir la règle sous le tableau) | installation.* | Après motorisations (section S5) |
| OG | `og.builder.ts` | Diffusion sociale | domain.role, category | Meta tags uniquement (jamais body) |

Règle des images de bloc : §7 de [medias.md](../../.claude/skills/automecanik-digital-intelligence/references/medias.md), qui fait foi.

### Negative prompts

- **HERO, TYPES, PRICE, LOCATION** : `NEG_PHOTO` (bloque schéma, illustration)
- **OG** : `NEG_SOCIAL` (bloque croquis, fond chargé, produits multiples)

## Qui écrit quoi

| Système | Champs | Fréquence | Garde-fou |
|---------|--------|-----------|-----------|
| `/content-gen --r1` (neutralise le 2026-07-02 → `seo-content-loop`, lui-même retiré le 2026-12-13 → `automecanik-digital-intelligence` ; retiré le 2026-12-11) | `sg_content`, meta draft | On-demand | Guard anti-régression (longueur ≥ existant) |
| `r1-content-batch` (retiré le 2026-12-11) | `r1s_*` (5 colonnes) | Batch | Cannib guard score ≥ 65 |
| `r1-image-prompt.service` | `__seo_r1_image_prompts` | Action manuelle | Consultation, dépôt et validation, sans génération |
| Admin UI | Upload/select/approve | Manuel | forceSelect pour remplacement, index DB unique |

## Frontend

Le frontend **consomme** le contrat, il n'arbitre rien :
- `R1SectionPack` merge sections (prompt > api > fallback)
- `R1ImagesBySlot` affiche les images par section
- `getOgImageUrl()` résout OG → HERO → pg_pic → default

## Maillage

Source de vérité : `__seo_gamme_links` (1199 liens, 236 gammes).
Règles : append-only, max 3 entrants, bidirectionnel, ancre naturelle.
