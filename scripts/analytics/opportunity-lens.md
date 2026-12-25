# Opportunity Lens — usage

Outil propriétaire des **opportunités Search Console** (« lampe torche »). Deux entrées :

- `opportunity-lens.ts` : analyse **hors ligne** d'un export, une fiche de décision par page responsable ;
- `opportunity-lens.sql` : requête d'origine, limitée aux cibles de la sonde IA (seconde partie).

## Analyse hors ligne

```bash
npx tsx scripts/analytics/opportunity-lens.ts \
  --export /chemin/export.json --contexte /chemin/contexte.json \
  --gamme filtre-a-huile --verifier "filtre à huile prix" \
  --sortie /chemin/hors-depot/
```

| Paramètre | Rôle |
|---|---|
| `--export` | un ou plusieurs exports au type `LensExport` ; deux exports identiques comptent une fois, leur ordre est sans effet |
| `--contexte` | facultatif, type `LensContext` : courbe CTR, offre, analyses de résultats datées |
| `--briefs` | dossier des briefs vidéo ; par défaut ceux de `fafa-media-factory` |
| `--gamme` | limite les fiches à une gamme ; sans lui, toutes les entités de l'export |
| `--verifier` | requête à montrer même sans signal ; son absence des mesures est écrite |
| `--sortie` | dossier où écrire `decisions.json` et `decisions.md` |
| `--fenetres` | seul, avec le dernier jour complet de chaque source : dates à demander à l'export |

**Droits.** Lecture de fichiers locaux et écriture du dossier de sortie, rien d'autre. Une URL, un hôte,
une base ou une option inconnue est refusé (code 2) avant toute lecture. Des mesures réelles ne
s'écrivent pas dans le dépôt, qui est public.

**Obtenir un export.** `opportunity-lens-export.sql` rend le format attendu, en lecture seule. La base est
partagée avec la PROD : lancement sur accord nommé de Marwane pour le mandat, jamais par défaut.

### Fenêtres et règles

28 jours complets, les 28 précédents, 90 jours, et la même fenêtre 364 jours plus tôt, toutes ancrées
sur la dernière journée complète commune. Une fenêtre à laquelle il manque un jour, ou dont la
couverture est inconnue, ne déclenche aucune perte.

| Signal | Règle | Origine du seuil |
|---|---|---|
| `RANG_4_15` | position 4 à 15 sur un appareil, intention commerciale | mandat du 24 décembre 2026 |
| `RANG_16_30` | au-delà de 15, jusqu'à 30 ; concurrence à étudier avant toute conclusion | même mandat |
| `CTR_FAIBLE` | borne haute de Wilson sous le CTR de référence, au moins 100 impressions | `rpc_seo_low_ctr_v4` pour le plancher |
| `PERTE_CLICS` | baisse strictement supérieure à 30 %, 30 clics au départ ou plus ; en dessous, « petite base » écrite, sans signal ni action | même mandat ; `experimentReport` pour la base |
| `MULTI_URL` | rôles distincts : complémentaires ; véhicules distincts : variantes ; même entité ou alternance : concurrence probable | `role-matrix.md` |
| `OFFRE_INSUFFISANTE` | offre déclarée non vendable dans le contexte | contexte fourni |

Ce sont des hypothèses de pilotage : elles ne remplacent aucun seuil métier.

- Potentiel = max(0, impressions × CTR de référence − clics), seulement avec une courbe du même
  appareil et un effectif suffisant. C'est un écart de clics, jamais une vente. Il ne s'additionne pas
  entre deux fenêtres.
- Une fiche, donc une action, par gamme, rôle d'intention et page responsable. Elle liste chaque requête
  avec ses mesures et ses signaux ; sans page établie, chaque besoin garde sa fiche. L'identifiant ne
  dépend pas des requêtes présentes. Les potentiels d'une fiche s'ajoutent sur la fenêtre la plus récente seulement.
- Jeu le plus récent, dans l'ordre : date de fin, fenêtre la plus courte, identifiant de la source.
- La page responsable est une URL **observée** dans l'export. La page R1 ou R3 de la gamme absente du besoin est
  cherchée dans tout l'export et proposée avec la mention « pas vue sur cette requête » ; la page visible reste
  écrite. Rien d'observé : le besoin est consigné, sans URL.
- Une question ou un geste (« comment », « changer ») vu sur un conseil R3 reste en R3 (`role-matrix.md`).
- Une baisse de page est dite une fois : sur la première fiche de cette page, sinon dans « Pages en perte ».
- Sans rapport établi : la requête ne partage aucun mot avec la gamme ni avec un véhicule vu dans l'export (une
  lettre d'écart admise dès six lettres) et ne porte aucune référence de pièce (sept chiffres, code mêlant lettres
  et trois chiffres, ou code de cinq ou six chiffres seul ou avec une marque de pièces). Elle est listée, sans
  signal ni potentiel. Un synonyme (« calorstat ») y tombe aussi : la liste se relit.
- `queries` donne le sort de chaque requête lue, par gamme : aucune n'est écartée en silence.
- Carburant : sigles de `FUEL_IMPLYING_TYPE_TOKENS` (`packages/seo-types`), plus « essence », « diesel »,
  « gasoil », « gazole » et le « d » de « 1.9 d ». Essence contre diesel écarte la page ; un carburant que l'URL
  ne dit pas est « non vérifié » ; un mot de motorisation absent de la requête laisse « motorisation incomplète ».
- Génération : « clio 3 » vaut « clio-iii » (`modelMatchKey`). Une génération contraire écarte la page ; une
  génération que la requête ne donne pas (« corsa » pour « corsa-d ») est « à confirmer ». La carrosserie
  (« 206 » et « 206-sw ») n'est pas comparée.
- Disparue des mesures : requête ou page présente dans la fenêtre précédente, absente de la courante, les deux
  complètes, 30 clics au départ ou plus ; en dessous, seulement comptée. Google masque les requêtes rares :
  à vérifier, jamais « 0 clic ». Fenêtre incomplète : non évaluée.
- « 1.5 dCi » ne désigne pas une motorisation : deux `type_id` de même nom laissent la page à départager,
  ou une alerte demande la puissance en ch.
- La part de clics sans requête nommée reste non attribuée. GA4 est rapproché par page et par
  période ; une dimension absente ou `(not set)` est « inconnu », jamais « organic ».
- Aucune note sur 100 : les barèmes ne sont pas documentés et `strategy.gamme-score` (département
  03) n'est pas opérationnel. L'ordre affiché suit le potentiel, puis les impressions.

### Qui fait quoi

| Besoin | Outil |
|---|---|
| Opportunités par requête et page, fiches de décision | **cette lentille** |
| Alerte CTR faible des pages en ligne | `rpc_seo_low_ctr_v4` (`seo-control`) |
| Courbe CTR interne, méthode des rangs 4 à 15 | dossier d'audit DM (PR #2205, brouillon) : à passer dans `--contexte`, datée |
| Recouvrement de texte entre gammes | `scripts/seo/audit-cross-gamme-overlap.ts` |
| Preuves avant de consolider deux guides R3 | `scripts/seo/seo-r3-consolidation-evidence.*` |
| Citations et mentions dans les réponses IA | `workspaces/ai-probe/README.md` |

`seo-pilotage.service.ts` renvoie aujourd'hui une cannibalisation vide : ce n'est pas un constat d'absence.

# Requête d'origine, cibles de la sonde IA

Query SQL analytique manuelle pour identifier les pages à fort potentiel d'amélioration AI-readiness × SEO × probe.

## Scope V1

Limité aux `target_url` **non nulles et qualifiées** de `workspaces/ai-probe/prompts.yaml`.
Le corpus contient 20 prompts, mais aucune cible servie n'est actuellement vérifiée.
La liste SQL est donc vide : l'analyse est **indisponible**, pas un constat de zéro
opportunité ni d'absence de signal GSC. Ne pas exécuter pour produire un bilan vide.

Avant une analyse, qualifier les cibles selon le README AI Probe, puis reporter uniquement
ces URL dans `probe_targets`. Le test du registre contrôle l'égalité des deux listes.
Les anciennes URL hypothétiques restent dans le tableau historique du README AI Probe.
Pas de scan exhaustif GSC, de génération d'URL ou d'automatisation supplémentaire.

## Exécution

```bash
# Base partagée avec la PROD : seulement sur accord nommé de Marwane.
PGPASSWORD="$DB_PASS" psql "$DATABASE_URL" \
  -f scripts/analytics/opportunity-lens.sql \
  --csv \
  > /tmp/opportunity-lens-$(date +%Y%m%d).csv
```

Ou via Supabase MCP `execute_sql` en lecture seule.

## Colonnes de sortie

| Colonne | Sens |
|---|---|
| `target_url` | URL canon (depuis prompts.yaml) |
| `impressions_30d` | Somme impressions GSC sur 30j, tous appareils |
| `clicks_30d` | Somme clicks GSC sur 30j |
| `avg_position` | Position GSC pondérée par les impressions |
| `has_tldr` | `ai_has_extractable_tldr` le plus récent (NULL si jamais mesuré) |
| `has_faq` | `ai_has_faq_schema` le plus récent |
| `has_sources` | `ai_has_visible_sources` le plus récent |
| `opportunity_class` | Classification heuristique (voir ci-dessous) |

## Classes d'opportunité

| Class | Action recommandée |
|---|---|
| `no-gsc-signal` | URL canon mais pas d'impressions GSC — vérifier indexation. |
| `high-impr-low-ai-readiness` | Impressions OK mais pas de TL;DR ni FAQ schema — **priorité fix AI-readiness** (extension PageQualityScore wired in Task 1.4) |
| `mid-pos-improvable` | Position 10-20, AI-readiness incomplète — fix schema + TL;DR pour rank improvement |
| `impressions-but-no-clicks` | CTR 0 — title/desc à revoir (mais ⚠️ `feedback_no_touch_meta_h1_if_optimized` strict — vérifier que pas déjà optimisée) |
| `baseline` | Pas de signal d'opportunité clair |

## Triage humain

Pour chaque ligne `high-impr-low-ai-readiness` ou `mid-pos-improvable` : ouvrir une PR d'amélioration ciblée (FAQ schema, TL;DR extractible, sources visibles). **Ne JAMAIS auto-publier** — respect `feedback_no_auto_page_suppression_ever` + HITL canon.

## Limite connue

`__seo_quality_history.pg_id` contient un identifiant de gamme, pas une URL : la jointure des colonnes
`has_*` ne trouve rien. Une valeur vide veut dire « non mesuré ». À reprendre quand une cible sera qualifiée.

## Hors-scope

- Pas de scoring composite numérique (cf. spec §4.5 "no scoring, no DB").
- Pas d'ingestion auto dans une DB.
- Pas de notification automatique.
- Pas de jointure avec la probe AI manuelle (cycles CSV restent stand-alone V1).

## Mémoires liées

- `[[project_a_b_c_surfaces_distinction]]`
- `[[feedback_no_touch_meta_h1_if_optimized]]`
- `[[feedback_no_auto_page_suppression_ever]]`
