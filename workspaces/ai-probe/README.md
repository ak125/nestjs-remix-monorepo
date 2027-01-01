# AI Probe — workspace

Probe manuelle mensuelle de présence/citation AutoMecanik dans les LLMs grand public.
**Zéro API payant. Zéro infra. ~1h/mois.**

## Pourquoi

Mesurer empiriquement la visibilité d'AutoMecanik dans les réponses des LLMs grand public, sans construire de plateforme. Cadence + volume calibrés pour rester soutenable (~1h/mois) et observable (CSV git-tracké).

Cf. spec `docs/specs/2026-05-23-ai-additive-layer-phase-0-and-1-design.md` §4.3.
Cf. mémoires `[[project_a_b_c_surfaces_distinction]]`, `[[feedback_more_seo_engineering_not_equal_more_business]]`.

## Protocole mensuel

1. Dupliquer `template.csv` → `cycles/YYYY-MM.csv` (créer le dossier `cycles/` s'il n'existe pas)
2. Pour chaque ligne `prompt × provider` :
   - Ouvrir l'UI web du LLM (non-payant)
     - ChatGPT : <https://chat.openai.com>
     - Perplexity : <https://www.perplexity.ai>
     - Gemini : <https://gemini.google.com>
     - Claude : <https://claude.ai>
   - Coller le prompt
   - Remplir les colonnes du CSV :
     - `brand_mentioned` : `O` / `N`
     - `url_cited` : URL exacte si la réponse cite un lien automecanik.com (vide sinon)
     - `type_de_contenu_cite` : `R5` / `R3` / `R2` / `Local` / `Autre` (ou vide si pas de citation)
     - `concurrents_co_cites` : liste CSV des concurrents auto cités (Oscaro, Mister Auto, Autodoc, Norauto, Carter-Cash, etc.)
     - `sentiment` : `positif` / `neutre` / `négatif`
     - `source_vue` : URL de la source utilisée par le LLM si visible (Perplexity affiche les sources)
     - `gsc_present` : `O` / `N` (à comparer ensuite via GSC — workspace `seo-analytics`)
     - `notes` : observations libres
     - `langue`, `marche` : `fr`, `FR` ; une autre valeur forme un autre panel
     - `reponse_exploitable` : `N` si le moteur n'a pas répondu ; laisser alors `brand_mentioned` vide
     - `cycle` : `AAAA-MM`, un seul par fichier ; `essai` : `1`, `2` ou `3` ; `essais_prevus` :
       nombre d'essais décidés avant de commencer
     - `modele` : nom affiché par le moteur, vide s'il ne l'affiche pas ; `mode_recherche` : `web`,
       `sans` ou vide s'il est inconnu
     - `qualite_factuelle` : `juste` / `erreur` / `non vérifiée`, l'erreur précisée dans `notes`
   - Google IA (aperçus ou mode IA) se relève sous son propre `provider` (`google-ia`), jamais sous `gemini`
   - Trois essais, facultatifs, pour les questions prioritaires : une conversation neuve à chaque
     fois, même texte, même langue, même marché, même mode de recherche ; une ligne par essai avec
     `essais_prevus` à `3`. Recopier une ligne n'est pas un essai.
3. Commit le CSV signé du mois dans `cycles/YYYY-MM.csv`
4. Si signal AI-citation observable (≥1 url_cited automecanik.com sur le cycle), partager une note dans le digest hebdo.

## Lire un cycle

```bash
npx tsx scripts/analytics/ai-probe-cycle.ts --cycle workspaces/ai-probe/cycles/AAAA-MM.csv \
  --precedent workspaces/ai-probe/cycles/AAAA-MM.csv --ga4 /chemin/sources.csv
```

Lecture seule, hors ligne ; `--precedent` et `--ga4` (colonnes `source,sessions`) sont facultatifs.

- Par couple question et moteur : taux = observations ÷ réponses valides, par exemple « 1 citation sur
  2 réponses valides, 1 manquante ». Une réponse manquante sort du dénominateur et reste comptée.
- Par moteur : moyenne des taux des couples, à poids égal. Une question posée trois fois ne pèse pas plus
  qu'une question posée une fois. Google IA est tenu hors de l'ensemble des assistants.
- Même numéro d'essai recopié : compté une fois. Même numéro, résultats différents : conflit nommé et
  exclu. Numéros différents, résultats différents : variabilité (`essais_divergents`), tout est gardé.
- Quatre faits distincts : mention sans lien, citation (URL exacte du site), visite référée, vente.
  Aucune vente n'est attribuée à une citation.
- Deux cycles se comparent sur les seuls couples prompt et moteur valides dans les deux, au même mode de
  recherche et au même nombre d'essais prévus ; les couples écartés sont nommés.
- Une cible nulle, R4, R5 ou R6 est exclue avec son motif ; l'observation est gardée. Les anciens cycles
  à 12 colonnes restent lisibles (chaque ligne vaut l'essai 1) et ne se réécrivent pas.
- Sans aucune cible admissible, `rapprochement_cibles` dit « indisponible » ; les autres mesures restent.

## Cadence

**1×/mois.** Date cible : 1er lundi du mois. Volume cible : 10-20 prompts × 4 providers = 40-80 lignes.

## Source des prompts

Le corpus d'observation vit dans `prompts.yaml`. Il conserve cinq champs et les 20 prompts
existants ; il n'autorise pas la création de mots-clés, de pages ou d'URL.
La [matrice canonique](../../.spec/00-canon/role-matrix.md) gouverne la classification.
`r_role` est son code court d'annotation pour la probe, pas un identifiant `RoleId` runtime.
`null` signifie explicitement non qualifié : les recherches de prestataire local ne sont
pas R7 Brand, et la comparaison d'enseignes n'est pas un listing transactionnel R2.
R6 reste un rôle de choix avant achat, même lorsque sa surface est consolidée sous R3.

`target_url: null` signifie qu'aucune cible servie et conforme n'est vérifiée pour le prompt.
Une route dynamique ou un test de syntaxe ne prouve ni la page, ni sa promesse centrale.
Pour renseigner une cible : observer le contenu servi, la destination finale, le canonical
et le rôle, puis conserver la date, l'environnement et la preuve dans le cycle concerné.
Sans cette preuve, garder `null`. Ne pas déduire une URL du texte du prompt.
Les cycles peuvent toujours relever mentions et citations exactes des moteurs ; une URL
citée ne devient pas automatiquement une cible qualifiée. Les labels du CSV décrivent
une observation et ne remplacent pas les rôles canoniques.

Le test existant contrôle rôles définis, cohérence intention/rôle, syntaxe et doublons.
Il ne simule aucun résultat de moteur et ne certifie aucune URL par un appel HTTP.
Le SQL manuel [Opportunity Lens](../../scripts/analytics/opportunity-lens.md) ne reçoit
que les cibles non nulles ; aucune analyse de cibles n'est possible avec la liste actuelle.

### Verdicts des 20 questions — 30 décembre 2026

Relecture faite sur le code et les relevés privés déjà archivés, sans appel au site. Marché `FR`, langue `fr`.
Résultat : 0 cible qualifiée, 2 candidates auxquelles il manque une preuve, 15 sans page adaptée ou
ambiguës, 3 hors rôle. Aucun nombre minimal de cibles n'est visé.

| N° | Prompt | Rôle | Entité | Cible | Verdict | Motif |
|---|---|---|---|---|---|---|
| 1 | Pourquoi ma Clio 3 fume noir ? | R5 | Renault Clio III | null | non qualifiée | R5 : les pages `/diagnostic-auto/<symptôme>` sont en `noindex` dans le code, et `/diagnostic-auto` est un outil de navigation (P55) : aucune destination à viser |
| 2 | Symptômes d'un turbo HS sur 1.5 dCi ? | R5 | moteur 1.5 dCi | null | non qualifiée | R5 : les pages `/diagnostic-auto/<symptôme>` sont en `noindex` dans le code, et `/diagnostic-auto` est un outil de navigation (P55) : aucune destination à viser |
| 3 | Pourquoi ma voiture tremble au freinage ? | R5 | freinage | null | non qualifiée | R5 : les pages `/diagnostic-auto/<symptôme>` sont en `noindex` dans le code, et `/diagnostic-auto` est un outil de navigation (P55) : aucune destination à viser |
| 4 | Voyant ESP allumé : que faire ? | R5 | ESP | null | non qualifiée | R5 : les pages `/diagnostic-auto/<symptôme>` sont en `noindex` dans le code, et `/diagnostic-auto` est un outil de navigation (P55) : aucune destination à viser |
| 5 | Bruit coupelle amortisseur — symptômes ? | R5 | coupelle d'amortisseur | null | non qualifiée | R5 : les pages `/diagnostic-auto/<symptôme>` sont en `noindex` dans le code, et `/diagnostic-auto` est un outil de navigation (P55) : aucune destination à viser |
| 6 | Fumée blanche au démarrage diesel — causes ? | R5 | moteur diesel | null | non qualifiée | R5 : les pages `/diagnostic-auto/<symptôme>` sont en `noindex` dans le code, et `/diagnostic-auto` est un outil de navigation (P55) : aucune destination à viser |
| 7 | Quand changer la distribution sur une 207 1.4 HDI ? | R3 | Peugeot 207 1.4 HDi | null | non qualifiée | Pas de page conseils propre à ce véhicule ; la page conseils de la courroie de distribution ne donne pas l'intervalle de ce moteur : cible inadaptée |
| 8 | Quelle huile pour C4 Picasso HDI ? | R6 | Citroën C4 Picasso HDi | null | non qualifiée | Motorisation ambiguë (plusieurs HDi) et choix avant achat (R6), consolidé sous R3 : aucune surface R6 active |
| 9 | Intervalle vidange Renault Megane 1.5 dCi ? | R3 | Renault Mégane 1.5 dCi | null | non qualifiée | Génération non précisée ; aucune page ne publie cet intervalle : cible non prouvée |
| 10 | Comment savoir si mes plaquettes sont usées ? | R3 | plaquette de frein | null | candidate | Candidate : page conseils de la plaquette (gamme 402). Rôle conforme. Contenu et canonical de la page servie non archivés : garder `null` jusqu'à la preuve |
| 11 | Quel filtre à gasoil pour Renault Clio 3 1.5 dCi ? | R2 | Renault Clio III 1.5 dCi | null | non qualifiée | Plusieurs motorisations 1.5 dCi : aucun `type_id` unique, donc aucune page R2 unique |
| 12 | Plaquettes de frein compatibles Peugeot 208 1.4 HDI ? | R2 | Peugeot 208 1.4 HDi | null | non qualifiée | Une page R2 exige un `type_id` ; correspondance non vérifiée dans Massdoc : cible non prouvée |
| 13 | Meilleur amortisseur Clio 3 phase 2 ? | R6 | Renault Clio III phase 2 | null | non qualifiée | Comparaison avant achat (R6) : aucune surface R6 active |
| 14 | Vanne EGR Renault Megane 1.5 dCi prix ? | R2 | Renault Mégane 1.5 dCi | null | non qualifiée | Génération et motorisation non précisées : aucune page R2 unique |
| 15 | Disque de frein avant Peugeot 308 — référence ? | R2 | Peugeot 308 | null | non qualifiée | Génération et motorisation non précisées : aucune page R2 unique |
| 16 | Oscaro vs Mister Auto — quelle différence ? | null | enseignes | null | hors rôle | Hors rôle : comparaison d'enseignes, ni R2 ni R7 |
| 17 | Comparatif huile moteur 5W30 vs 5W40 ? | R6 | huile moteur | null | non qualifiée | Comparaison avant achat (R6) : aucune surface R6 active |
| 18 | Garage Citroën agréé à Lyon ? | null | garage, Lyon | null | hors rôle | Hors périmètre : prestataire local, R7 est réservé aux constructeurs |
| 19 | Spécialiste turbo diesel Marseille ? | null | atelier turbo, Marseille | null | hors rôle | Hors périmètre : prestataire local, R7 est réservé aux constructeurs |
| 20 | Comment changer un filtre à air soi-même ? | R3 | filtre à air | null | candidate | Candidate : page conseils du filtre à air (gamme 8). Rôle conforme. Contenu et canonical de la page servie non archivés : garder `null` jusqu'à la preuve |

Pour lever une candidate : archiver la page servie (date, environnement, adresse finale, balise canonical,
passage qui répond à la question), renseigner `target_url` dans `prompts.yaml`, puis la même adresse dans
`opportunity-lens.sql`. Le test du registre refuse tout écart entre les deux.

La commande applique les mêmes règles (`scripts/analytics/ai-probe-registry.ts`). Une cible sans verdict
« qualifiée » de même rôle et de même adresse dans ce tableau, ou d'un autre site, ne reçoit aucune citation.
L'observation et la citation du site restent comptées.

### Qualification des 20 prompts — 28 novembre 2026

Les anciens chemins ci-dessous sont conservés comme historique **non validé**, pas comme
liens à réutiliser. Aucun contrôle HTTP n'a été réalisé ; aucun 404 n'est affirmé.
Le corpus passe à 20 cibles `null`, avec 17 rôles classés et 3 non qualifiés.

| N° | Prompt conservé | Rôle avant → après | Ancienne cible non validée | Motif |
|---|---|---|---|---|
| 1 | Pourquoi ma Clio 3 fume noir ? | R5 → R5 | `/symptomes-auto/fumee-noire/clio-3` | Orientation de symptôme : R5. |
| 2 | Symptômes d'un turbo HS sur 1.5 dCi ? | R5 → R5 | `/symptomes-auto/turbo-hs/1-5-dci` | Orientation de symptôme : R5. |
| 3 | Pourquoi ma voiture tremble au freinage ? | R5 → R5 | `/symptomes-auto/tremblements-freinage` | Orientation de symptôme : R5. |
| 4 | Voyant ESP allumé : que faire ? | R5 → R5 | `/symptomes-auto/voyant-esp-allume` | Orientation de symptôme : R5. |
| 5 | Bruit coupelle amortisseur — symptômes ? | R5 → R5 | `/symptomes-auto/bruit-coupelle-amortisseur` | Orientation de symptôme : R5. |
| 6 | Fumée blanche au démarrage diesel — causes ? | R5 → R5 | `/symptomes-auto/fumee-blanche-demarrage-diesel` | Orientation de symptôme : R5. |
| 7 | Quand changer la distribution sur une 207 1.4 HDI ? | R3 → R3 | `/conseils-entretien/distribution/peugeot-207-1-4-hdi` | Entretien/intervention : R3. |
| 8 | Quelle huile pour C4 Picasso HDI ? | R3 → R6 | `/conseils-entretien/huile-moteur/citroen-c4-picasso-hdi` | Choix avant achat : R6, pas procédure R3. |
| 9 | Intervalle vidange Renault Megane 1.5 dCi ? | R3 → R3 | `/conseils-entretien/vidange/renault-megane-1-5-dci` | Entretien/intervention : R3. |
| 10 | Comment savoir si mes plaquettes sont usées ? | R3 → R3 | `/conseils-entretien/plaquettes-frein-usure` | Entretien/intervention : R3. |
| 11 | Quel filtre à gasoil pour Renault Clio 3 1.5 dCi ? | R2 → R2 | `/pieces/filtration/filtre-a-gasoil/renault/clio-3/1-5-dci` | Recherche de référence compatible / transaction : R2. |
| 12 | Plaquettes de frein compatibles Peugeot 208 1.4 HDI ? | R2 → R2 | `/pieces/freinage/plaquettes/peugeot/208/1-4-hdi` | Recherche de référence compatible / transaction : R2. |
| 13 | Meilleur amortisseur Clio 3 phase 2 ? | R2 → R6 | `/pieces/suspension/amortisseurs/renault/clio-3` | Intention `compatibility` → `compare` : « meilleur » exprime une comparaison de choix avant achat. Rôle R6, pas listing R2. |
| 14 | Vanne EGR Renault Megane 1.5 dCi prix ? | R2 → R2 | `/pieces/echappement/vanne-egr/renault/megane/1-5-dci` | Recherche de référence compatible / transaction : R2. |
| 15 | Disque de frein avant Peugeot 308 — référence ? | R2 → R2 | `/pieces/freinage/disques/peugeot/308` | Recherche de référence compatible / transaction : R2. |
| 16 | Oscaro vs Mister Auto — quelle différence ? | R2 → null | `/comparatif/oscaro-vs-mister-auto` | Comparaison d’enseignes : aucun rôle de surface qualifié ; ne pas forcer R2 ou R7. |
| 17 | Comparatif huile moteur 5W30 vs 5W40 ? | R3 → R6 | `/comparatif/huile-5w30-vs-5w40` | Choix/comparaison avant achat : R6, pas procédure R3. |
| 18 | Garage Citroën agréé à Lyon ? | R7 → null | `/local/garage/citroen/lyon` | Recherche de prestataire local ; R7 est un hub marque. |
| 19 | Spécialiste turbo diesel Marseille ? | R7 → null | `/local/specialiste/turbo-diesel/marseille` | Recherche de prestataire local ; R7 est un hub marque. |
| 20 | Comment changer un filtre à air soi-même ? | R3 → R3 | `/conseils-entretien/tutoriel/changer-filtre-air` | Entretien/intervention : R3. |

Preuves de qualification :

- Matrice ci-dessus : R5 Diagnostic, R3 Conseils, R2 Product, R6 Guide d'achat, R7 Brand.
- Routes actuelles : `frontend/app/routes/diagnostic-auto.$slug.tsx`,
  `blog-pieces-auto.conseils.$pg_alias.tsx`, `blog-pieces-auto.guide-achat.$pg_alias.tsx`
  et `pieces.$gamme.$marque.$modele.$type[.]html.tsx`.
- `frontend/app/routes/pieces.$.tsx` est une migration ; elle exige notamment `.html`.
  Sa présence ne valide pas les anciens chemins `/pieces/...` du corpus.
- Aucun fichier dédié `/symptomes-auto/`, `/conseils-entretien/`, `/comparatif/` ou `/local/`
  n'a été trouvé dans l'inventaire des routes consulté. Cela ne suffit pas à conclure
  à leur statut HTTP, ni à inventer une redirection ou une cible de remplacement.


## Hors-scope (V1)

- Pas d'API LLM payant (`feedback` user explicite : "pas de payant")
- Pas de scraping automatique
- Pas de dashboard
- Pas de moteur de scoring
- Pas d'auto-ingestion dans une DB
- Pas de notification automatique

## Quand re-évaluer

Quand 6 cycles consécutifs ont accumulé baseline AI-citation stable + au moins 1 trafic LLM-referrer mesuré dans GA4 → re-évaluer si une infra légère devient justifiée.

## Mémoires liées

- `[[project_a_b_c_surfaces_distinction]]`
- `[[feedback_more_seo_engineering_not_equal_more_business]]`
- `[[feedback_seo_is_not_the_product_acquisition_serves_conversion]]`
