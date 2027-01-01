# Régression visuelle (`tests/visual`) — GATE-0 (chantier Tailwind 4)

Gate de **régression visuelle CSS** : fige la structure / l'ordre de cascade CSS du build courant
pour le comparer après une mutation à fort blast-radius (migration **Tailwind 3 → 4**, refonte
**design-tokens**). Ces changements peuvent altérer l'émission/l'ordre des CSS (FOUC, cascade,
défauts ring/border/shadow) **sans** casser `typecheck` / `build` / `size-limit` (qui ne comptent
que les octets). Ce gate capture ce que les autres ne voient pas.

## Topologie à deux niveaux

```
frontend/tests/visual/
├── snapshots/<projet>/<spec>/<capture>.png   # ORACLE COURANT — le SEUL comparé par le gate
├── reference-v3/{desktop,mobile}/<page>.png  # ARCHIVE IMMUABLE pré-migration (9 pages × 2 vues,
│                                             #   PNG libres hors testMatch — preuve historique v3)
└── test-results/                             # artefacts (diffs, rapport HTML) — gitignoré
```

- **`snapshots/`** est routé par `snapshotPathTemplate` (config) ; `{projectName}` évite la collision
  desktop/mobile. Mis à jour **uniquement** dans une PR déclarée **`visual-change`** : artefact
  before/after + manifest des diffs attendus + **approbation owner**. `--update-snapshots` est
  **interdit** hors de ce flux (sinon une régression passe en re-snapshotant la référence).
- **`reference-v3/`** = état avant toute modif, **immuable**, hors `testMatch` → jamais l'oracle CI.

## Déterminisme (obligatoire)

Les snapshots Playwright sont **sensibles à l'environnement** (rendu de police, anti-aliasing) :
poste DEV = jammy, runner CI = noble → générer/comparer hors d'une même image produit de faux
positifs. On génère **et** compare **toujours** dans l'image Docker pinnée
`mcr.microsoft.com/playwright:v1.61.0-noble` via `scripts/visual/run-visual-docker.sh`.
Playwright est **épinglé `1.61.0` exact** (`@playwright/test`, `playwright`, image) — les trois
DOIVENT matcher.

## Couverture (projets × specs)

| Projet    | Viewport                    | Statut baseline                                                     |
| --------- | --------------------------- | ------------------------------------------------------------------- |
| `desktop` | 1920×1080                   | 9 pages capturées sous v3, image 1.61.0, **contre PREPROD:3200** ✅ |
| `mobile`  | 390×844 (UA mobile + touch) | 9 pages capturées sous v3, image 1.61.0, **contre PREPROD:3200** ✅ |

> **L'env de capture DOIT == l'env de gate.** Constat empirique (1er dispatch, run 28257536920) :
> des baselines capturées sur **DEV:3000** (build Vite **dev**) rougissaient le gate contre
> **PREPROD:3200** (build Docker **prod**) — non par diff CSS mais par **mismatch de HAUTEUR** sur les
> pages dynamiques (`home` −164px, `r1` −726px…, largeur identique au pixel) : le contenu rendu diffère
> entre les deux builds. Les pages **statiques** (`cart-empty`, `forgot-password`, `404`, `login`
> desktop) matchaient au pixel → le mécanisme du gate est sain ; seul l'env de capture était faux.
> **Résolution** : les baselines sont (re)capturées **dans l'env du gate** via le mode
> `capture_baselines` du workflow (`workflow_dispatch` → `--update-snapshots` contre PREPROD:3200,
> même image noble). Toute (re)capture future passe par ce mode (jamais `--update-snapshots` en local
> contre DEV:3000). Vert sous tolérance 0.02 ⇒ baselines valides ⇒ activer `workflow_run`.

Pages publiques (`pages.visual.spec.ts`, data-driven masqué) — choisies pour **filtrer le périmètre
visuel de DT-1** (recolor CTA `bg-cta` blanc→noir, 23 fichiers) : `home`, `r1-gamme`, `r2-vehicule`
(⇒ chrome global Navbar/Footer/BottomNav/Section/root + Hero/Catalogue/Diagnostic/GammeHero/
PiecesHeroPriceCard/VehicleSelector), `cart-empty` (cart.tsx **état vide** — voir gap CartSummaryBlock),
`login`/`register`/`forgot-password` (CTA auth), `diagnostic-auto`, `not-found-404`.
⇒ **18/23** fichiers CTA nettoyés de façon **déterministe** (capture stateless `goto`).

> **Stratégie de capture par page (déterminisme des dimensions)** : les 4 pages à **structure
> data-driven** (`home`, `r1-gamme`, `r2-vehicule`, `diagnostic-auto`) sont capturées en **viewport seul**
> (`fullPage:false`) → la hauteur du screenshot = celle du viewport, indépendante du nombre de cartes/blocs
> rendus. Sinon un changement de footprint contenu (redeploy PREPROD, drift data) ferait échouer le gate
> par **mismatch de DIMENSIONS** — que Playwright traite comme une erreur FATALE, insensible à la tolérance
> 0.02. L'above-fold porte le hero + CTA (périmètre DT-1) ; le below-fold variable est hors oracle, couvert
> par les tests WCAG/computed-style de DT-1. Les 5 pages à structure **stable** restent en `fullPage`.

**Gaps bornés DÉCLARÉS (pas de cap silencieux) — 5/23 non nettoyés** :

- **`/checkout`** (`CheckoutLivraisonSection`/`CheckoutPaiementSection`/`checkout.tsx`, 7 CTA) :
  redirige (302) tant que le panier est vide — son loader fait `getOptionalUser` (pas d'auth gate)
  puis `redirect("/cart")` si `items.length === 0`. Une capture exigerait un **cart-drive interactif**
  (ajout panier session/Redis → `/checkout`). DÉLIBÉRÉMENT **hors de l'oracle comparé** : un drive
  interactif (clic carte→modal→ajout, dépendant du stock) rendrait le gate **flaky** — un gate qui
  crie au loup est pire que pas de couverture (« safe », « pas de bricolage »). Couvert en DT-1 par :
  (1) test de contraste **WCAG** bloquant (prouve que le nouveau foreground passe), (2) argument
  d'**uniformité du token** (même mécanisme CSS `bg-cta`/`text-*` que les 18 surfaces nettoyées →
  propre sur 18 ⇒ propre sur les autres), (3) **before/after manuel** capturé au moment de DT-1 depuis
  `main` (qui reste v3 jusqu'au merge DT-1).
- **`CartSummaryBlock.tsx`** : son CTA `bg-cta text-white` ne s'affiche **qu'avec un panier non vide** ;
  `/cart` vide retourne tôt `<EmptyCart>` (cart.tsx:380), donc `cart-empty` ne le nettoie PAS (les
  `bg-cta` du HTML `/cart` vide = chrome global déjà nettoyé par `home`). Même couverture DT-1 que
  `/checkout` (WCAG + uniformité + before/after cart-drive).
- **`DashboardDesignTab.tsx`** : route **admin** (`/admin/...`), aperçu design-tokens — **hors périmètre**
  du gate visuel public (pas une surface SEO/conversion). Couvert par les tests unitaires design-tokens.
- **États interactifs** (focus clavier, accordéon/dialog ouverts, erreur form) et **specs composant
  seuil strict** : DIFFÉRÉS. Le CTA est un gros bouton plein-largeur, déjà visible en capture
  full-page → un spec composant n'est pas requis pour filtrer ce diff. À ajouter si une phase
  ultérieure exige un seuil composant plus serré.

## Commandes

```bash
# Itération locale uniquement (NON déterministe, pas une preuve, pas une baseline de gate).
npm run -w @fafa/frontend test:visual:docker   # comparer aux baselines (Docker) — le GATE, en local
```

> **Baselines de gate = capturées par le workflow, jamais en local.** L'env de capture doit ==
> l'env de gate (PREPROD:3200). On NE génère PAS les baselines de gate avec `test:visual:update`
> contre DEV:3000 (build dev ⇒ contenu de hauteur différente, cf. encadré « env de capture »).
> Capture canonique : `gh workflow run visual-gate.yml -f capture_baselines=true` → télécharger
> l'artefact `visual-baselines-preprod` → committer les PNG dans une PR `visual-change`.

`test:visual` (sans `:docker`) = raccourci local **non déterministe** (itération), pas une preuve.

## Gate CI

`.github/workflows/visual-gate.yml` exécute la comparaison sur le runner self-hosted contre
**PREPROD :3200** dans l'image Docker noble pinnée (modèle `e2e-smoke` : validation post-merge ;
PROD reste protégé par le tag `v*`). Déclencheur actuel : **`workflow_dispatch` (manuel)** — choix
**merge-safe** : merger #1160 ajoute l'infra + les baselines **sans** auto-rougir `main`. L'auto
post-Deploy (`workflow_run`) est activé **séparément**, après un run `workflow_dispatch` vert contre
PREPROD (vérifier que le gate tourne en CI avant de le rendre auto-bloquant — activation par étapes).

> **GATE-0 — baselines closes** : les **18** baselines `snapshots/` (9 pages × desktop+mobile) sont
> capturées **sous l'état Tailwind v3** dans l'image pinnée **1.61.0**, **contre PREPROD:3200** (= l'env
> du gate ; invariant respecté : aucune mutation DT-_/TW-_ appliquée — DT-0 prouvé byte-identique
> visuellement). Baseline absente = échec, jamais skip ("no silent fallback"). **Reste à l'activation** :
> (1) un `workflow_dispatch` `compare` vert contre PREPROD:3200, (2) flip `workflow_run` pour rendre le
> gate auto-bloquant post-Deploy.

> **Pré-requis AVANT de flip `workflow_run` (sinon faux positifs sur des merges légitimes)** :
>
> - **Sérialiser capture+compare sur le MÊME `:preprod` immuable** : une baseline capturée sur un build,
>   comparée après un redeploy d'un AUTRE build, peut rougir par drift de contenu. Le clipping viewport
>   (pages dynamiques) neutralise l'axe HAUTEUR ; pour l'axe pixel above-fold, capturer juste avant /
>   re-capturer si le footprint contenu PREPROD change. Un merge `main` invalide une baseline en vol.
> - **Concurrence** : le groupe `visual-gate-${{ github.ref }}` + `cancel-in-progress` peut annuler une
>   capture en vol si un second trigger même-ref arrive (re-lancer). Sous `workflow_run`, vérifier la
>   sémantique de `github.ref` avant de rendre auto-bloquant (groupe séparé / `cancel-in-progress:false`
>   pour la capture si besoin).

## Workflow d'usage (mutation à fort blast-radius)

1. **Sous v3** (baseline) : `test:visual:update` → committer les `*.png` de `snapshots/`.
2. **Après mutation** : `test:visual:docker` → tout vert = pas de régression de cascade/rendu.
   Un diff = inspecter le rapport HTML (`test-results/visual-report/`, uploadé en artefact CI sur
   échec) — images attendu/reçu/diff — pour localiser la régression. Si le diff est **intentionnel**
   (ex. CTA blanc→noir en DT-1), c'est une PR `visual-change` : MAJ `snapshots/` + manifest + owner.

## Pages d'un lot, avant et après

Un lot de contenu change la page exprès : le comparer à une image figée ne dirait rien. Le même
workflow relève donc les pages du lot avant l'écriture en base, puis après, et cherche ce qui s'est
abîmé. Une PR qui écrit du contenu affiché ne peut ni fusionner ni être appliquée sans ce relevé.

### Déclarer

Dans la PR, section `## Pages avant et après`, une ligne par élément. Toute autre ligne est une erreur.

| Ligne                                        | Sens                                                                                                        |
| -------------------------------------------- | ----------------------------------------------------------------------------------------------------------- |
| `/adresse`                                   | page publique que le lot doit changer                                                                       |
| `/adresse (gamme 402)`                       | la même, avec sa gamme quand l'adresse ne la porte pas (R3) ; se combine : `(gamme 402, cachée)`            |
| `/adresse (cachée)`                          | page non servie : réponse 404 ou 410, rien d'autre                                                          |
| `/adresse (sans changement visible)`         | page à contrôler, dont le contenu ne doit pas changer                                                       |
| `Retrait prévu sur /adresse, images : motif` | perte voulue, pour cette page et cet élément seulement : `sections`, `texte` ou `images`                    |
| `Retour arrière du lot : #N`                 | la PR ne contient que les fichiers `.down.sql` du lot N, à l'octet près, pour toutes ses migrations écrites |
| `Suite du lot : #N`                          | répare le lot N, sur les mêmes pages                                                                        |
| `Hors affichage : motif`                     | le SQL ne se lit pas seul et n'atteint aucune page                                                          |

Un SQL qui écrit une table de gamme porte la liste complète de ses gammes, seule sur sa ligne :
`-- Gammes écrites : 1, 2`. Chacune doit avoir sa page : R1 pour un `_seo_r1_`, R3 pour un `_seo_r3_`.
Cette liste est une déclaration : la revue de la PR vérifie qu'elle est vraie.

### Démarrage

`DEPUIS`, dans `scripts/ci/pages-lot-garde.mjs`, porte l'instant UTC du démarrage. Tant qu'il vaut
`null` ou qu'il est à venir, les relevés fonctionnent et les refus sont affichés sans bloquer. Avant
de le fixer, dans l'ordre :

1. `DATABASE_URL` déplacé dans l'environnement GitHub `base-ecriture`, limité à la branche `main` sans
   aucun tag, puis retiré des secrets du dépôt. Vérifier ensuite que « Migration ledger freshness » et
   un `status_only` lisent toujours la base depuis `main`, et sont refusés depuis une autre branche.
2. Le poste de mesure réservé au code de `main` et aux tags de mise en ligne.
3. `node scripts/ci/pages-lot-garde.mjs bilan` : aucun lot en attente. Les lots écrits, avec leur
   numéro, dans les quatorze jours d'avant restent dus après le démarrage, danger compris. Une PR
   fusionnée mais pas encore écrite doit d'abord prendre son relevé d'avant.

### Dérouler

1. `visual-gate.yml` sur `main`, `lot` = numéro de la PR, `moment` = `avant`. Puis relancer le
   contrôle « DoD self-evaluation present ». Le relevé vaut 72 heures, pour ces pages et ce SQL.
2. Fusion, puis `apply-supabase-migrations.yml` avec `lot` et `only_ids`.
3. Toutes les migrations du lot écrites : `visual-gate.yml`, même `lot`, `moment` = `apres`. Tant
   qu'il n'est pas vert, aucun autre lot de contenu ne fusionne ni ne s'écrit.
4. `refus` : retour en arrière d'abord. Il n'attend rien. Relever ensuite l'après du lot annulé.
   `perime` : l'ancienne page est encore servie, relancer le relevé.
5. Écriture échouée : le passage relit le registre et garde l'état de chaque migration. S'il reste
   inconnu, le lot attend. Relire avec `status_only`, le même `lot` et les mêmes `only_ids` ; une
   migration `failed` ou `applying` se règle d'abord dans le registre.

Le poste de mesure ne se croit pas sur parole : la tâche « Preuve » relit la pièce ailleurs, refait
le jugement et garde le verdict dans son nom, même après l'effacement de la pièce (90 jours). Un
relevé redéployé en cours de route est à refaire. Les pages diagnostic, constructeurs, articles et
guides d'achat gardent une copie qui ne se vide pas d'ici : leur après attend deux heures.

| Relevé                                          | Refus                                                                                                                                |
| ----------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| Texte et référencement, téléphone et ordinateur | réponse, adresse canonique ou ouverture à Google changée ; titre principal, section ou plus de 10 % du texte perdus                  |
| Images                                          | cassée, perdue, agrandie au-delà de sa taille (floue), répétée dans la page ou entre deux pages du lot ; page qui déborde en largeur |
| Vitesse, toutes les pages servies               | affichage du contenu principal ralenti de plus de 5 %, retrouvé dans une seconde série                                               |

### Correction de danger

Elle passe devant les autres lots. Le corps de la PR n'y peut rien : c'est l'approbation du
propriétaire, sur la tête exacte, qui porte les deux lignes `Correction de danger : <laquelle>` et
`Avis de Codex : <référence>`. La PR ne contient que ses migrations et leurs inventaires.

- Le relevé d'avant reste demandé. S'il est impossible (PREPROD arrêtée), l'approbation le dit :
  `Avant impossible : <raison>`. Un relevé d'avant trop vieux n'arrête alors plus rien et ne sert
  plus de référence. Le relevé d'après reste dû dès le retour du service, et tous les autres lots
  l'attendent : il atteste la santé de la page, rien d'autre.
- Elle ne s'annule pas : une page abîmée se répare par une `Suite du lot`.

### Limites

Les captures pleine page sont jointes au relevé et restent à regarder : une photo floue dès
l'origine, un mauvais choix de photo ou une phrase fausse ne se mesurent pas ici. La mesure se fait
sur la PREPROD, pas sur le site public. Un changement de code seul n'est contrôlé que si la PR
déclare ses pages.

Tests : `node --test scripts/ci/pages-lot.test.mjs`.
