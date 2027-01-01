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
