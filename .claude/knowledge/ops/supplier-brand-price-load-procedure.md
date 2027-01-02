---
scope: Ops / Pricing — supplier tariff load into pieces_price (via the governed PricingModule)
audience: human + Claude
sources:
  - backend/src/modules/pricing/                      # Pricing Control Plane V1 (SoT cost import)
  - backend/src/modules/pricing/controllers/pricing-import.controller.ts
  - backend/supabase/migrations/20260522_pricing_control_plane_v1_functions.sql
  - .claude/skills/supplier-price-load/SKILL.md        # canonical operator flow (PR #849)
  - backend/src/workers/supplier-price-verify.ts            # read-only portal price spot-check (N-sample)
  - backend/src/workers/supplier-availability-classify.ts   # read-only full-feed availability classifier (inoshop bulk /search + CAL per-ref)
  - backend/src/modules/supplier-truth/connectors/inoshop-search-parse.ts  # bulk-search parser + activation classifier (brand-generic) + tariff overlay
  - backend/src/modules/supplier-truth/connectors/cal-parse.ts            # CAL exact brand-locked match + CAL activation verdict
  - backend/src/modules/supplier-truth/connectors/supplier-registry.ts
  - /opt/automecanik/data/tecdoc/
last_scan: 2026-10-10
---

# Supplier Brand Price-Load Procedure

> **Runbook opératoire du chargement d'un tarif marque/fournisseur dans
> `pieces_price`.** Le flux canonique passe par le **module gouverné**
> `PricingModule` (Pricing Control Plane V1) piloté par le skill
> [`supplier-price-load`](../../skills/supplier-price-load/SKILL.md) (PR #849).
> Ce runbook = la prose opératoire ; le skill = l'exécution.

## Règles cardinales `[CRITICAL]`

1. **`pieces_price` reste le SoT du coût** (achat/vente). Aucune autre table ne le remplace.
2. **JAMAIS lire `supplier_offer_snapshot` comme prix.** C'est la couche
   d'observation fournisseur (sentinelle `supplier-truth`), pas une source de prix.
3. **JAMAIS d'INSERT/UPDATE direct dans `pieces_price`** (worker/script/SQL
   standalone). Toute écriture passe par `PricingModule`
   (`/api/admin/pricing/import/{dry-run,commit,rollback}`) — invariants L2,
   historique `pieces_price_history`, commit atomique par tranche, rollback gouverné.
4. **Aucune écriture de prix sans dry-run validé.** Aucun commit sans owner GO.
5. **Aucune activation bulk d'une marque sans owner GO**, et **précédée d'une
   vérif dispo ciblée** sur les références **réellement affichables/vendables**
   (voir §Garde-fou storefront).

## ⚠️ Flux SUPERSEDED (ne plus utiliser)

Le 1er run NK (worker `feed-commit-nk.ts` / `supplier-price-commit.ts`) faisait un
**INSERT direct** dans `pieces_price` avec `pri_dispo=null`, **hors module
gouverné** : pas d'invariants L2, pas d'historique, pas de rollback gouverné, et
— `pri_dispo=null` étant filtré par **tous** les chemins de lecture de prix
(`='1'` côté search/products, `IN ('1','2','3')` côté RPC R2) — les **30 621 prix
sont restés invisibles** (load inerte).
C'était un **système parallèle** (anti-pattern). **Superseded** par le flux
gouverné ci-dessous. Remédiation NK = import gouverné **sans activation**, puis
activation des seules réfs à dispo **confirmée** (voir §Garde-fou storefront).
Le worker `feed-commit-nk.ts` (+ les scratch DCA-spécifiques `feed-verify-dca.ts` /
`verify-dca-prices.ts`) ont été **supprimés** (consolidation 2026-06-08) : le commit
passe **uniquement** par `POST /api/admin/pricing/import/commit`.

## Garde-fou storefront `[CRITICAL]` — 3 couches : coût ≠ dispo ≠ vendable

> **Remplacé sur la définition de « vendable » par la décision 51 (owner,
> 2026-11-15/16), amendée par la décision 118 (2026-11-17).** Vendable =
> **`pri_dispo` IN (`'1'`, `'2'`, `'3'`)** (en stock, stock faible, sur commande), ligne non `FROZEN`, pièce non masquée
> (`piece_display = true`), `pri_vente_ttc_n > 0` — rien d'autre, et la même
> définition pour les pages et le panier. Source unique côté serveur :
> `backend/src/database/services/vendable.ts` (`estVendable`), utilisée par le
> panier et par le retrait de dispo du module tarifaire. Le texte ci-dessous
> garde l'historique de la règle `IN ('1','2','3')`, qui reste la bonne liste de
> valeurs. Dans le SQL versionné, `get_pieces_for_type_gamme_v3` filtre sur `'1'`.
> La quarantaine exige `piece_display=true` et ne teste pas `FROZEN` (étape 8).
> Alignement par une fonction SQL `est_vendable` à mandater séparément (SEO).
>
> Ajouts de la décision 51 :
> - **Fraîcheur par fournisseur** (`backend/src/modules/pricing/config/supplier-sale-rules.ts`,
>   clé `pri_frs`) : avant la première mise à jour complète datée d'un
>   fournisseur, un retrait `DISCONTINUED_TARIFF` **alerte seulement** ; après,
>   ne sort que l'absent (`DISCONTINUED_TARIFF`) ou l'indisponible
>   (`CONFIRMED_OUT`) du nouveau tarif.
> - **Garde-fou 5 %** : un lot de retrait qui ferait sortir plus de 5 % des
>   pièces vendables de la marque s'arrête (lot `FAILED`, opération
>   `DISPO_DEACTIVATION_GUARD_HALT`) et attend l'acquittement de Marwane
>   (`guardAcknowledgement`).
> - **Rapport** : `scripts/audit/supplier-sale-report.sql` (lecture seule) —
>   en attente de mise à jour par fournisseur, entrées et sorties de vente par
>   lot, arrêts du garde-fou.

Séparer **trois** états, jamais les confondre :

1. **Coût fournisseur vérifié** = achat net HT positif rapproché de l’offre datée du fournisseur. L’existence d’une ligne `pieces_price` permet de lire le coût enregistré.
2. **Disponibilité vérifiée** = signal de stock daté, interprétable et rapproché de la référence et du fournisseur (§2). Pour une observation de la sentinelle, contrôler aussi sa fraîcheur et le signal à l’origine du statut.
3. **Vendable selon le code** = disponibilité commerciale `'1'`, `'2'` ou `'3'`, état tarifaire autorisé, pièce affichée et TTC positif. Le coût vérifié et la preuve fournisseur sont des contrôles opérateur distincts.

La règle robuste — qui remplace le dangereux « prix présent ⇒ vendable » :

> Pour le contrôle de disponibilité, utiliser les états commerciaux suivants avec
> les autres conditions de vente de la décision 118 ci-dessus.
> - **`'1'`** = en stock confirmé · **`'2'`** = stock faible confirmé ·
>   **`'3'`** = sur commande / PREORDER confirmé → **vendable**.
> - **`'0'`, `null`, absence de prix** = **non vendable**. La nuance (raison) va
>   dans **`pricing_state_reason`** (`pending_stock_check` / `portal_unavailable` /
>   `review`). **Pas de champ `supplier_stock_status` parallèle** — `pri_dispo`
>   (+ `pricing_state_reason`) le porte déjà.

**Import ≠ activation commerciale.** Un import met le **coût** en base ; il ne
doit PAS rendre la pièce vendable tant que la dispo n'est pas vérifiée. Donc :

- Avec `activate:false`, un **INSERT** crée une première ligne en attente
  (`pri_dispo='0'`, `pending_stock_check`). Un **UPDATE** conserve la disponibilité
  de la ligne existante. Si elle est déjà vendable, son prix peut changer sur le
  site dès l’import. Vérifier l’offre et la marge avant de soumettre ce changement.
- L’endpoint d’activation accepte les cibles en stock (`'1'`) et stock faible
  (`'2'`). Pour une ligne déjà vendable, il renvoie `SKIP_ALREADY_SELLABLE`.
  Pour une vente sur commande (`'3'`), établir le délai fournisseur et vérifier
  la date présentée au client. `estVendable` ne reçoit aucun délai. Dans le panier,
  `calculateDeliveryETA` estime la livraison à partir du statut de stock, du mode
  de livraison et des jours ouvrés. Distinguer l’arrivée au point de livraison
  fournisseur et la livraison au client. Pour attribuer ce
  statut, ou corriger un stock déjà vendable, maintenir la transition en revue
  jusqu’à identification d’un circuit autorisé adapté. Traiter séparément les
  ruptures et les doutes selon le §8.
- Vérifier en priorité les pièces déjà achetables et les meilleures ventes.
  Poursuivre jusqu’à donner un résultat à chaque ligne du tarif (§7).

> ⚠️ **Dette storefront — traitée par #850** : `hasStockAvailable()` était hardcodé
> `true` (« flux tendu ») → une pièce affichée sans prix vendable apparaissait à
> **0,00 €** avec « Ajouter » actif (prix 0). #850 enforce
> **`can_sell = price_exists && pri_dispo IN ('1','2','3')`** (sinon « Indisponible »,
> non-achetable). Toute activation commerciale bulk d'une marque reste **gated**
> derrière ce gate + l'owner GO.

La sentinelle consigne les observations par offre dans `supplier_offer_snapshot`.
Elle part d’un nombre limité de lignes de commande, filtre les marques liées aux
fournisseurs connectés et plafonne les références interrogées par fournisseur.
Une référence sans correspondance pièce unique est écartée de l’enregistrement.
Une observation absente laisse la couverture ouverte. Le processeur traduit
`parseError` en `parse_confidence` (`UNKNOWN` ou `HIGH_CONFIDENCE`). Examiner le
signal de stock lui-même avant de conclure, notamment pour CAL (§2).
Pour une rupture confirmée, suivre le circuit de retrait (§8). Le bouton admin
`working-stock` écrit directement `'1'` ou `'0'` sur les prix de l’identifiant
pièce ; il ne distingue ni le fournisseur ni le type de prix. L’exclure du lot tarifaire.

---

## 0 — Prérequis (par fournisseur)

- Fournisseur **avec portail** → entrée
  [`supplier-registry.ts`](../../../backend/src/modules/supplier-truth/connectors/supplier-registry.ts)
  (`spl_id`, `platform`, `baseUrl`, env creds). *Variante : inoshop (DCA),
  ASP.NET WebForms (CAL)…*
- **Fichier tarif** fournisseur sous `/opt/automecanik/data/tecdoc/` (PAS `.archive/docs`).
- Le service filtre les profils actifs de `supplier_price_profiles` par
  `supplierId` et `profile_kind='import'`. Il choisit un profil pour toutes les
  lignes avec le seul identifiant fournisseur. La validité est évaluée à la date
  d’exécution. Le sélecteur ne reçoit ni `brandPmId`, ni codes famille ou
  sous-famille, ni `tariffDate`. Identifier le profil et sa version. Si plusieurs
  profils peuvent convenir, ou que des familles ont des conditions distinctes,
  vérifier la convention retenue et le net par ligne avant application. Les
  profils de conditions commerciales sont exclus de cette sélection.
- Transformations autorisées : `none`, `trim`, `decimalComma` et `percent`.

## 1 — Préparer le fichier
Feed préparé sous `/opt/automecanik/data/tecdoc/`, **convention de nommage
générique** `<fournisseur>-<marque>-<AAAAMM>-feed.csv` (ex. `dca-nk-202606-feed.csv`),
Le sondage de prix attend les colonnes `ref,ean,achat_ht` ; pour la classification
de disponibilité, `ref` est obligatoire, `ean` et `discontinued` sont facultatives.
Pour l’import, utiliser les colonnes mappées par le profil et sa dérivation.

| Dérivation | Valeurs lues et transmises |
|---|---|
| `DIRECT_NET` | Lit l’achat net HT. Le brut et la remise transmis valent zéro. Une colonne marge dans le fichier ne fournit pas un taux à cette dérivation. |
| `MARGE_ON_NET` | Lit l’achat net HT et le taux de marge. Le brut et la remise transmis valent zéro. |
| `REMISE_ON_BRUT` | Lit le brut HT et le pourcentage de remise de la ligne. Les deux sont transmis avec le net calculé. |
| `REMISE_ON_PUBLIC` | Calcule le net depuis le public HT et la remise ; transmet la remise et un brut à zéro. |

Sur une pièce existante, l’UPDATE écrit aussi ces zéros. Avant de valider la
ligne, comparer le brut et la remise qui seront transmis aux valeurs à conserver.
Si une remise contractuelle serait effacée, garder la ligne en revue. Pour des
remises successives, conserver chaque taux et appliquer les réductions dans l’ordre.
Sur 100 € HT, 20 % puis 10 % donnent 80 € puis 72 €, soit 28 % de remise effective.
Les profils sur remise lisent un seul pourcentage. Transmettre `28` pour 28 %.
Une seule transformation s’applique par champ. `percent` retire le signe % et
`decimalComma` remplace la virgule. Normaliser une valeur comme `12,5 %` en `12.5`
dans le feed préparé et conserver le libellé d’origine.

Le profil fournisseur détermine l’achat HT. Pour les deux dérivations sur remise,
le module convertit la base HT en centimes, applique `1 − remise / 100` et arrondit
le net au centime. Comparer ce net à celui du compte pour la même unité. Si le
fournisseur donne déjà un net remisé confirmé, le reprendre une seule fois. Le taux de marge du module est exprimé
en pourcentage du coût. Pour une marge donnée, `vente HT = achat HT × (1 + marge / 100)`,
arrondi au centime. Le TTC ajoute les frais de port et frais supplémentaires HT,
puis applique la TVA et arrondit au centime. La simulation prend les frais de
la ligne existante ou zéro pour une première offre. Un taux de TVA existant nul,
absent ou égal à 0 % est ramené à 20 % par ce chemin de calcul. Comparer le TTC
simulé au TTC attendu ; toute différence inexpliquée reste en revue. Vérifier
les unités pièce/pack.

Contrôler `marginSource` dans la simulation : en mode par défaut, une marge
fournie par le profil est appliquée ; à défaut, une offre existante conserve son
taux. Pour une première offre sans marge ou en mode `APPLY_GRID`, le module consulte
les règles de grille. Le résolveur d’import reçoit le coût et le contexte B2C.
Il ne reçoit ni identifiant fournisseur, ni gamme, ni date d’effet du tarif.
Les règles spécifiques au fournisseur ou à la gamme sont donc hors sélection.
La grille plafonne d’abord le taux, puis retient le plus élevé entre la vente
ainsi calculée et le coût majoré du plancher de marge en euros. Le taux effectif
peut dépasser le taux plafonné. Si le 16 Pricing attend une règle spécifique,
rapprocher le prix simulé du prix attendu avant validation. Une règle manquante produit un
rejet (`NO_MARGIN_FOR_INSERT` ou `NO_GRID_RULE`). Le classeur historique
`MARGE_NEW_2021.xls` ne prouve pas quelle règle a été appliquée à la ligne.

### 1bis — EAN-13 : reconstruire le check digit depuis la DB `[CRITICAL]`

`pieces_ref_ean.pre_code_ean` stocke l'EAN-13 **SANS chiffre de contrôle** (12
chars — constaté sur toutes les marques vérifiées : pm 3040, 3080, 4900). Or
l'EAN-lock du parser (`inoshop-search-parse.ts`) est une **égalité stricte** avec
le `data-ean` portail (13 chars) → un feed généré depuis la DB sans reconstruction
**perd le verrou EAN** (tout retombe en REF_BRAND / REVIEW). Reconstruction
(validée **0 mismatch sur 2 982 réfs** MECAFILTER DB↔xlsx, 2026-06-10) :

```sql
-- d13 = (10 − Σ(d_i × poids alterné 1/3) mod 10) mod 10
SELECT pre_code_ean || (((10 - (
  SELECT sum(substr(pre_code_ean,i,1)::int * CASE WHEN i % 2 = 1 THEN 1 ELSE 3 END)
  FROM generate_series(1,12) i) % 10) % 10))::text AS ean13
WHERE pre_code_ean ~ '^[0-9]{12}$';
```

Règles feed CSV (le parser du worker est un `split(',')` naïf) :

- EAN absent → champ **VIDE non-quoté** (psql : laisser NULL — **jamais** `''`,
  que `\copy` sort en `""` quoted, lu comme un EAN littéral de 2 chars).
- `ORDER BY ref` (checkpoint resume stable). Gencode xlsx **prioritaire** quand un
  fichier fournisseur existe ; EAN DB reconstruit en complément des manquants.
- Pour un XLSX fournisseur utilisant ces champs, lire `c_art_fourn` et `gencode`.
  Pour Golda, utiliser le CSV complet et le parseur ci-dessous. Un extrait du
  catalogue (`piece_ref` et EAN reconstruit par `piece_pm_id`) peut préparer la
  vérification d’identité ; il n’établit ni l’exhaustivité du tarif ni le net fournisseur.
- **Réfs arrêtées au tarif `[CRITICAL]`** (`c_arret_gamme='O'`) : les **garder** dans le
  feed du classifier avec la colonne `discontinued=1` (`0` ou vide sinon ; toute autre
  valeur = erreur avec n° de ligne). Les écarter, comme avant, laissait la pièce vendable
  **sans aucun verdict** (cas du câble arrêté resté en vente, 2026-10). Elles sortent en
  `BLOCK_DISCONTINUED`, ou `REVIEW_CONTRADICTION` si le portail montre encore du stock.
  Pour ce format XLSX, le fichier de prix utilise les lignes actives
  (`c_arret_gamme='N'` et `px_base>0`). Pour le format Golda, appliquer ses
  propres champs et statuts.

**Source Golda.** À chaque lancement, `golda-tariff-fetch.ts` ouvre uniquement
les fiches de `GOLDA_TARIFF_IDS`. Il examine le tarif en vigueur (`tavi`) et le
prochain tarif annoncé (`tapr`) lorsqu’il existe. Pour savoir quoi télécharger,
il compare l’identifiant de fiche (`idt`), la version (`idv`) et la date de mise
à jour Golda aux manifestes du magasin. Pour un ancien manifeste sans ce champ,
il reconnaît la version si la fiche n’indique aucune mise à jour ou si celle-ci
précède strictement le jour du téléchargement.

Le calcul de `ALREADY_PRESENT` ne compare ni la date d’effet ni le type
`tapr`/`tavi`. Dans le rapport, `applicationDate` vient de la fiche consultée
et `dir` peut désigner un téléchargement antérieur. Comparer la date du rapport
à celle du lot et, si elle est renseignée, à `golda_application_date` dans
`SOURCE.jsonl`. Si l’échéance a changé, faire confirmer la date applicable
avant de reprendre le lot. Un passage de `tapr` à `tavi` avec la même version,
la même échéance et le même CSV ne justifie pas un second import.

Un rectificatif peut garder la même date d’effet. Si la version ou la date de
mise à jour conduit à une nouvelle collecte, le collecteur cherche un dossier
libre sous cette échéance. En cas de `STORE_CONFLICT`, lire `detail` et garder
la publication en revue en préservant les fichiers. Quand deux CSV concernent
la même échéance, comparer leurs empreintes. Si elles diffèrent, identifier le
fichier qui fait foi et simuler les lignes de cette version avant validation (§5).

Dans le rapport daté de `OUT_DIR/_fetch/runs/`, comparer `ids` aux fiches
et publications de `rows`. Une ligne de type `kind: "-"` porte sur la fiche
entière. Si le rapport manque ou si une fiche demandée reste sans résultat,
garder sa veille ouverte. Un rapport ultérieur portant sur d’autres fiches
ne clôt aucun refus antérieur.

En l’absence d’erreur fatale, le collecteur renvoie `0` si la session finale est confirmée (`sessionCheck`
égal à `held`), qu’aucune redirection refusée n’a été observée et que toutes
les lignes sont `FETCHED` ou `ALREADY_PRESENT`. Un retour `2` peut inclure des
fichiers collectés. Un échec fatal peut laisser des fiches sans ligne de résultat.
Conserver les fichiers collectés et suivre séparément chaque publication en
échec. Pour une reprise, cibler les identifiants de fiche concernés et comparer
la version et la date d’effet avec celles du refus. En cas de `PROTECTED`,
vérifier la session finale avant de conclure à un problème de droits.
Pour le prochain tarif, consigner la date d’effet et conserver le prix en vigueur
jusqu’à cette échéance (§5 et §7). La collecte ne publie aucun prix et n’envoie
aucune alerte par e-mail.

Pour une publication acceptée, le collecteur conserve sous
`OUT_DIR/<slug>/<date d’application>/<variante>/` le ZIP, le CSV extrait et
`SOURCE.jsonl` (`sha256` pour le ZIP, `extract_sha256` pour le CSV). Sur
`ALREADY_PRESENT`, le collecteur reconnaît la version sans relancer le parseur.
Le champ `rejected` est alors absent. Reprendre le nombre de rejets dans le
bilan de cette version et conserver les anomalies ouvertes. Avant réutilisation, recalculer
les deux empreintes des fichiers et les comparer au manifeste. Si une empreinte
manque ou diffère, laisser la source en revue. Pour une archive, une analyse ou
un comptage refusés, le champ `evidence` indique si la preuve a pu être conservée
sous `_fetch/refused/`. Rattacher la publication au lot et distinguer ses empreintes
de celle des `fileRows` préparées (§5).

Le collecteur accepte le comptage si `dataLines - byStatus.SUP` correspond au total
« Tarif complet » de la fiche. `byStatus.SUP` compte les lignes SUP acceptées.
`FETCHED` peut donc coexister avec des rejets. Dans le bilan, rapprocher `dataLines`
de `acceptedLines + rejectedLines` et conserver le motif et le numéro de chaque rejet.
Le parseur écarte toutes les occurrences d’une clé marque–référence normalisée
répétée, même identiques. Analyser le CSV d’origine avant tout regroupement.
Une référence présente sur une ligne rejetée reste en revue (§8).
Le parseur `golda-tariff-parse.ts` lit le CSV complet. `AP` désigne le prix public,
`NTP` le net déclaré et `DIS` le prix distributeur, à vérifier pour le compte
avant de l’utiliser comme achat. Le parseur conserve `Code_remise` comme identifiant
(`remiseCode`). Rapprocher ce code du barème daté du fournisseur avant de préparer
un taux numérique. À défaut, laisser la remise en revue et consigner séparément
tout net confirmé. Si `Qte_cond > 1`, le montant est celui du pack ;
rattacher la consigne séparément et vérifier l’unité de vente. `SUP` signale un
arrêt fabricant. `FIN` demande une vérification au portail. Dans les deux cas,
vérifier les autres offres avant de proposer un retrait. Un fichier présent dans
le magasin atteste sa collecte ; l’application des prix se vérifie séparément (§6).

## 2 — Vérif live portail (lecture seule, owner-gated)
Le registre raccorde DCA (71, Inoshop) et CAL (19). Pour un autre fournisseur,
suivre les mêmes contrôles avec ses preuves datées. Le classificateur interroge
le portail et écrit les observations et le rapport dans `OUT_DIR`.

- **`supplier-availability-classify.ts`.** Inoshop utilise la recherche groupée
  `POST /search`. CAL effectue une recherche par référence. Avant le pilote,
  rapprocher les lignes brutes et résoudre les doublons : le lecteur garde la
  première occurrence d’une référence non vide. Réserver un dossier par fournisseur,
  marque et version du tarif, avec un parent commun pour les collectes d’un même
  fournisseur afin de partager le verrou. Réutiliser ce dossier uniquement pour
  reprendre le même lot avec les mêmes entrées et des observations encore valides.
  `verdicts.jsonl` est relu par référence sans contrôle de version du tarif. Une
  nouvelle version, un périmètre modifié ou une observation périmée demande un
  nouveau dossier. Le pilote de 30 références et le passage complet du même lot
  peuvent partager leur dossier.
  Pour établir la couverture, comparer la liste des références uniques attendues
  à celle des verdicts : relever manquantes, inattendues et répétées. `MECE sum_check`
  mesure uniquement la répartition des verdicts écrits. Un arrêt pour panne peut
  produire un rapport partiel et un code de sortie nul.

  **Convergence `[CRITICAL]` (owner 2026-06-11)** : un portail lent peut 504 en boucle
  sur certaines réfs (numériques courtes = recherche lourde). Le worker délègue la
  résilience à un **module pur testé** (`portal-classify-resilience.ts`) qui applique le
  pattern canonique : **bisection** d'un batch en échec (isole le ref fautif en ~log₂(n)
  appels au lieu de n), **budget de tentatives par-ref** persistant (`attempts.json`,
  cumulé inter-resume) → au-delà de `MAX_REF_ATTEMPTS` (déf. 3) le ref est **dead-letté**
  bucket terminal **`REVIEW_PORTAL_TIMEOUT`** (le run **CONVERGE** au lieu de boucler), et
  un **circuit-breaker** à fenêtre glissante (`BREAKER_WINDOW`, déf. 8) qui **OPEN** sur
  échec soutenu → STOP **resumable, zéro faux terminal** (un retry d'un ref déjà
  connu-mauvais n'alimente PAS le breaker, sinon la queue de réfs fautives ouvrirait
  faussement le circuit). Réduire `BATCH` (ex. `BATCH=10`) allège les plages lourdes.
  Reprendre les `REVIEW_PORTAL_TIMEOUT` à partir de la liste en attente dans
  un dossier distinct et rattacher les nouveaux résultats aux observations initiales.
  **CAL** (`SUPPLIER_SPL=19`, 2026-10) : pas de route bulk → **1 réf par appel** (autocomplete
  + ligne article, ~5 s/réf avec le rythme anti-ban). La réf retenue est l'article dont la
  réf normalisée est **exacte** ET la marque (`marq` ou `codemarq`) dans `BRAND_TOKENS` —
  **jamais** le 1er résultat (même réf sous une autre marque = `REVIEW_FALSE_MATCH`, 2 articles
  = `REVIEW_NO_EAN`). Prix et icône lus **sur la ligne de cet article seulement**, contrôlée
  (marque + réf) ; icône encore en chargement après l'attente = `REVIEW_NO_SIGNAL`. Verdicts :
  vert → `CONFIRMED_AG` ; J+1 → `REVIEW_MANUAL_ORDER` ; rouge (« sur commande/indisponible »)
  → `REVIEW_ON_ORDER_OR_OUT`, **jamais** une preuve de rupture. `BRAND_TOKENS` CAL = le
  libellé **et** le code court de la marque tels que l'autocomplete CAL les renvoie.
  Chaque ligne lue (base, remise, net, icône) va dans `lookups.jsonl` (local, jamais commité).
  La lecture directe CAL peut renvoyer `disponible: false` et `delaiJours: 1`
  pour J+1. Confirmer la possibilité de commander et le délai auprès du centre
  d’appels. Si le prix est lisible mais l’icône indéterminée, l’observation peut
  avoir `parseError: false` et `available: false`. Conserver la ligne en revue.
  En lecture directe Inoshop, `delaiJours` reste `null` même pour AG et GRP.
  Un délai absent reste inconnu. Noter l’heure de lecture et conserver, si
  disponible, la date de vérification communiquée par le fournisseur. AG/GRP
  indiquent un stock agence/groupe. Le champ `qte` de l’autocomplétion CAL ne
  mesure pas le stock disponible. Confirmer la quantité si elle détermine le choix.
  **Arrêtées au tarif** : surcouche appliquée **au rapport** (le checkpoint garde le verdict
  portail brut). Recalculer un drapeau ne rafraîchit pas le stock observé.
  **Verrou** : un run à la fois par fournisseur (session portail unique) =
  `<parent de OUT_DIR>/.classify-spl<id>.lock` (pid + date), libéré en sortie (y c. Ctrl-C) ;
  verrou présent = message clair, le supprimer **seulement** si le run indiqué est mort.
- **`supplier-price-verify.ts`.** Le sondage compare le net fichier au net portail.
  `CONFIRMED` tolère jusqu’à 2 % d’écart relatif au prix portail et peut être
  renvoyé pour un stock inconnu. Le rapport compare les deux nets. Pour justifier
  les remises DCA, la lecture Inoshop (`supplier-live-quote.service.ts`) distingue
  `prixPublicHt`, `remisePct`, `remise2Pct` et `prixNetHt`. Même une correspondance
  `NON_EXACTE` peut renvoyer les valeurs d’un autre article. Retenir la ligne exacte
  et conserver toute remise non renseignée comme inconnue. La lecture CAL renvoie
  `remise2Pct: null`. Retenir le net exact confirmé et obtenir une preuve
  de stock distincte pour la même offre. Avec `BY_EAN=true`, le worker recherche
  la référence en l’absence d’EAN et peut utiliser la première observation retournée.
  Contrôler l’identité réelle avant toute correction. Comparer les références
  demandées aux lignes `REPORT` émises : le worker écarte les achats absents ou non
  positifs et peut interrompre le sondage si le taux d’erreurs dépasse son seuil.
- **Identité dans les sorties de disponibilité.** `confirmed-no-ean.csv` est le
  sous-ensemble `REF_BRAND` de `confirmed.csv`. Même si le fichier d’entrée
  comporte un EAN, ce verdict indique une correspondance sur référence et marque.
  Vérifier l’EAN s’il est fourni ou, en son absence, l’unicité de la marque,
  de la référence exacte et du conditionnement (§7). Garder tout conflit en revue.

## 3 — Simulation officielle de l’import

Le service persiste les données brutes (RAW) et ouvre un lot. Il ne modifie aucun
prix à cette étape. Pour une revue en lecture seule, effectuer le rapprochement
du §7 sans appeler cet endpoint.

`POST /api/admin/pricing/import/dry-run` `{ supplierId, brandPmId, tariffDate, fileRows, options, activate, operator }`
→ `DryRunReport` : INSERT / UPDATE, rejets et états protégés ignorés (`skippedState`), invariants L2
(`VENTE_BELOW_ACHAT`, marge cap, `DELTA_EXCEEDS_MAX` 30 %, TVA whitelist),
`willActivate`. **Match scopé marque** (`piece_pm_id`), réf NON-unique cross-marque.

Le module d’import lit et écrit les prix de type `pri_type='0'`. Conserver les
autres types dans le bilan de couverture avec leur type réel. Avant la simulation,
contrôler la clé d’import résolue (réf ou EAN selon le profil) et l’identité de
la pièce cible. Après sélection de l’offre, une seule ligne peut modifier une pièce
de type de prix 0. Dans le feed préparé à partir des lignes acceptées, conserver
toutes les lignes source strictement identiques dans le bilan et simuler une seule
ligne. Les clés rejetées par le parseur Golda restent en revue (§1bis). Pour des prix, quantités,
conditionnements ou identités divergents, laisser la référence en revue jusqu’à
résolution. L’ordre du fichier ne décide pas quelle offre retenir. L’import applique
cette règle sur le fichier entier : une répétition strictement identique est gardée
au rapport (`duplicate`) et écrite une seule fois ; toute autre ligne visant la même
pièce met la pièce en revue (`DIVERGENT_TARGET`), sans écriture, même si l’écart porte
sur la référence, une autre colonne ou une ligne illisible.

## 4 — Revue + correction
Sur un ancien prix de vente HT positif, `outlierPct` sert au signalement
(`outlier`) et `invariants.deltaMaxPct` au rejet (`DELTA_EXCEEDS_MAX`). Les deux
seuils valent 30 % par défaut et se déclenchent strictement au-delà, à la hausse
comme à la baisse. Le signalement seul n’écarte pas la ligne du commit.
Aucune option de la requête ne peut assouplir un garde-fou (`allowDeltaOverride`,
`deltaMaxPct` au-dessus de 30, `maxMargePct` au-dessus de 600, `tvaWhitelist`) : elle
est refusée. L’accord de Marwane reste requis au-delà de 30 % (§7). La simulation
rend les lignes concernées (`needingApproval`) et son empreinte
(`projectionChecksum`). Après cet accord, et pour les seules lignes qu’il couvre, les
recopier au commit dans `deltaApproval` `{ approvedBy, reference, projectionChecksum,
lines }` ; `reference` dit où l’accord se lit. Le service vérifie le lot, le fichier,
l’empreinte, la pièce et les deux montants, et inscrit l’accord sur le lot. Il ne
peut pas vérifier que Marwane l’a réellement donné : l’opérateur en répond.
Sur une offre existante à ancien prix nul, le pourcentage est indéfini : la ligne est
rejetée (`PREVIOUS_PRICE_ZERO`) jusqu’au même accord. Comparer alors prix et marge en euros. Pour un `FIX_FEED`,
confirmer l’identité selon le §2 et le net exact. Corriger les lignes vérifiées ou
écarter les lignes à reprendre, puis simuler
à nouveau la sélection exacte avant de la faire approuver.

## 5 — Import gouverné (owner GO) — coût d'abord, activation ensuite

Avant le commit, l’opérateur compare la requête à la simulation approuvée.
Conserver le `batchId` et l’empreinte SHA-256 calculée par le module sur
`JSON.stringify(fileRows)`, avec les lignes dans leur ordre. Vérifier séparément le
fournisseur (`supplierId`), la marque (`brandPmId`), la date d’effet (`tariffDate`),
`options` et `activate`. L’empreinte des lignes ne couvre pas ces paramètres.
Le commit recalcule son rapport avec le profil et les règles disponibles. Revérifier
le profil, sa version et les valeurs attendues si les conditions ont changé.
La simulation ne valide pas `tariffDate`. Le commit exige une date calendaire au
format `YYYY-MM-DD` et l’enregistre sur les lignes écrites. Une date future
n’ajourne pas l’écriture : préparer le tarif à réception, puis attendre son
échéance et revérifier l’offre avant application (§7). Tout écart avec le lot
approuvé impose une nouvelle simulation et sa validation.

`POST /api/admin/pricing/import/commit` `{ batchId, ...ImportRequest }` (le corps
reprend les mêmes `fileRows`) → chunks atomiques 5000, écrit `pieces_price_history`,
batch `COMMITTED`. Avec `activate:false`, vérifier `pri_dispo='0'` sur les INSERT,
la disponibilité antérieure sur les UPDATE et la persistance de `pri_ref`.
Une ligne `unmatched` à l’import peut concerner une pièce déjà au catalogue :
les prix existants sont recherchés par référence normalisée ou EAN, tandis que la
recherche d’une première offre dans le catalogue de marque utilise la référence
normalisée. Faire qualifier l’identité avant de classer la pièce hors catalogue.
Une pièce trouvée seulement par sa référence au catalogue mais déjà dotée d’un
prix est traitée en UPDATE, avec tous les contrôles. Après le commit, `conflicts`
compte les lignes refusées sous verrou, sans historique ni écriture : création sur
une pièce déjà tarifée, mise à jour sans prix en place, ou prix changé depuis le
calcul. Sans la migration `20270102_pricing_commit_chunk_refus_creation.sql`, le
commit s’arrête avant toute écriture. S’il est positif, refaire une simulation avant de reprendre ces lignes.
À l’activation, `missing` compte une ligne de prix introuvable par marque et
`pri_ref` ou dont l’identifiant pièce manque. Le résolveur garde une ligne par
référence même si plusieurs types de prix ou pièces correspondent. Vérifier que
la cible est unique et appartient à l’offre retenue, sinon garder la ligne en revue.
L’activation des seules références confirmées passe ensuite par
`activate/{dry-run,commit}` (rows `{ref,dispo}`, `confirm:true`, brand-lock
`supplierId=pm_id`). **Rollback** : `POST .../rollback` `{ batchId, supplierId }`
(LIFO `pricing_rollback_batch`, restaure prix + dispo).

**Lot interrompu.** Chaque tranche d’au plus 5 000 lignes a sa propre transaction.
Un échec sur une tranche ultérieure peut laisser les précédentes appliquées. Si le
lot est `FAILED` ou si la réponse manque, suspendre activation et affichage pour
ce lot. À partir du `batchId`, rapprocher les tranches et `pieces_price_history` des
pièces approuvées et de leur état actuel. Distinguer ce qui a été appliqué, ignoré,
non traité ou reste incertain. Présenter à Marwane soit un retour arrière gouverné,
soit une nouvelle simulation du seul reste à appliquer, avec validation. Attendre
la résolution des cas incertains avant de les rejouer. Après un retour arrière,
rapprocher `restored` et `superseded` du résultat attendu. `ROLLBACK_PARTIAL` indique
que des écritures plus récentes ont été préservées. Vérifier ces pièces avant clôture.

## 6 — Post-commit (étalé 30 j la 1ère fois)
La sentinelle alimente les observations de disponibilité. Comparer la dernière
observation valide au statut commercial de l’offre retenue. Recontrôler remise, achat et quantité par sous-famille.

Même pour un lot `COMMITTED`, rapprocher les compteurs `committed`, `skipped` et
`missing` des références approuvées et de l’historique. Documenter chaque écart
avant son éventuelle reprise. Pour chaque ligne appliquée, comparer fournisseur, date d’effet, prix et disponibilité
à l’état attendu en base. Sur la fiche et au panier, vérifier un cas de hausse, de
baisse et de première offre si présents. Pour un dernier retrait, vérifier l’affichage
et l’impossibilité d’ajout au panier. S’arrêter avant commande. Consigner le résultat,
l’environnement, les écarts et les identifiants nécessaires au retour arrière.

## 7 — Reprendre tout le tarif à chaque version

1. **Identifier le lot.** Consigner fournisseur, marque, source, version, date
   d’effet et empreinte du fichier disponible. Le **12 Achats** assure la revue
   quotidienne de Golda et des e-mails tarifaires, la revue hebdomadaire des
   portails et le suivi des annonces dès réception. En début de mois, revoir
   aussi les fournisseurs silencieux.

   **Déclenchement sur DEV.** Le collecteur Golda fonctionne à la demande. Aucun
   lancement périodique de ce collecteur n’a été identifié dans le dépôt, les
   crons et les timers DEV consultés. La tâche Bull `supplier-sync`, lorsqu’elle
   est activée, vérifie des offres chez les distributeurs connectés. Son passage
   toutes les quatre heures ne couvre ni les publications Golda ni les e-mails.

   **Réception par e-mail.** Le processeur `email.processor.ts` gère notamment
   les envois et notifications. Aucun lecteur de boîte entrante, téléchargement
   automatique de pièces jointes tarifaires ou rapprochement automatique avec
   Golda n’a été identifié dans ce flux. Lors de la revue, relever le message
   source (identifiant ou lien), le fournisseur, la marque, la version et la date
   d’effet. Une annonce sans fichier reste à obtenir. Pour un tarif introuvable,
   rechercher une demande en cours avant de préparer un brouillon. Marwane décide
   de son envoi.

   Si les deux canaux fournissent le même tarif pour le même couple et la même
   échéance, comparer les empreintes de fichiers de même nature (CSV avec CSV,
   par exemple). À contenu identique, garder un lot et ses deux provenances.
   À contenu différent, conserver les deux versions et vérifier laquelle fait
   foi avant de préparer le lot.

   **Repérer les changements de marques par fournisseur.** À chaque réception et
   lors de la revue mensuelle, le **12 Achats** rapproche trois éléments pour le
   même `splId`. Il compare le dernier portefeuille confirmé et daté, la nouvelle
   liste du fournisseur (catalogue, tarif ou annonce) et les liens connus sur le site.
   Dans le flux tarifaire vérifié, ce rapprochement entre versions revient au 12 Achats.
   La fiche `GET /api/suppliers/:id/card` renvoie dans `brands` l’état actuel
   des liens, y compris les masqués. `linkDisplayed` indique si le lien est
   affiché et `sourceRank` son rang éventuel. Déclasser une source dans la liste
   d’une marque conserve le lien. La fiche seule ne donne pas la date à laquelle
   le fournisseur a commencé ou cessé de distribuer la marque.

   Identifier chaque marque par `pmId` en conservant son code et son libellé
   fournisseur. Confier les codes inconnus ou ambigus au **10 Catalogue**. Comparer
   les ensembles de marques une fois les alias et les doublons rapprochés.

   | Constat pour ce fournisseur | Décision à consigner |
   |---|---|
   | Première liste disponible | Dater le portefeuille initial. Un premier constat de présence ne date pas le début de la distribution. |
   | Marque présente seulement dans la nouvelle liste | Examiner un ajout possible ou une reprise si un ancien lien existe. Vérifier la date d’effet auprès du fournisseur. |
   | Marque présente seulement dans la liste précédente | Examiner une perte possible si les deux listes couvrent le même portefeuille complet. Une livraison partielle, un fichier inaccessible ou des rejets non résolus laissent la comparaison ouverte. |
   | Portefeuille fournisseur identique, lien interne absent, masqué ou sans rang | Consigner l’écart de référencement ou de classement et le vérifier séparément. |

   Pour Golda, `GOLDA_TARIFF_IDS` limite la collecte aux fiches demandées.
   `byBrandCode` compte les lignes acceptées par le parseur, y compris les `SUP`.
   Une marque peut donc figurer dans ce compteur avec seulement des articles
   arrêtés ou en être absente si toutes ses lignes ont été rejetées. `NOU` et
   `SUP` portent sur l’article. Vérifier le périmètre et l’attribution de la
   publication au distributeur avant d’interpréter ces indices. La sentinelle
   filtre ses références sur les `pmId` déjà liés au fournisseur, sans filtrer
   `slpm_display` ni le rang. Elle peut relire un lien masqué et ne découvre pas
   une marque sans lien.

   Pour chaque écart, conserver les deux états disponibles, les sources, leurs
   dates et leur périmètre. Une annonce explicite du fournisseur peut confirmer
   directement un ajout, une reprise ou un arrêt à sa date d’effet. À défaut,
   garder le changement à confirmer. Après confirmation d’une perte, identifier
   les références touchées et vérifier leurs autres fournisseurs avant de soumettre
   un éventuel retrait (§8).
2. **Rapprocher dans les deux sens.** Classer chaque ligne reçue et chercher aussi
   les offres existantes du couple absentes du fichier complet. Inclure les pièces
   déjà en vente depuis 2023, quelle que soit leur date d’entrée au catalogue.
   Pour la reprise historique, traiter DCA marque par marque, meilleures ventes
   d’abord, puis PAP, ACR, NED et CAL. Utiliser les ventes observées pour ce classement.
   Le résolveur d’import renseigne actuellement `qtySold12m` à zéro : un
   `estimatedRevenueDeltaCents` nul ne mesure donc pas l’impact commercial.
   Une livraison partielle laisse la couverture
   ouverte. Conserver les résultats inchangés pour justifier le total traité.
3. **Comparer les fournisseurs de la marque en parallèle.** Partir de
   `GET /api/suppliers/brands/:pmId/sources`. La vue classe les `sources` par rang,
   renvoie les liens sans rang dans `unrankedLinks` et signale les anomalies dans
   `issues`. `activeSuppliers` est l’annuaire des fournisseurs actifs, toutes marques
   confondues. Rapprocher les sources des offres existantes et des tarifs datés.
   Reprendre ici les écarts fournisseur–marque qualifiés à l’étape 1.
   Pour chaque pièce, exiger la concordance de l’EAN fourni et du conditionnement. Sans EAN, exiger
   une correspondance unique sur marque, référence fabricant exacte et conditionnement.
   Transmettre au **10 Catalogue** les références inconnues, contradictoires ou
   ambiguës. Une équivalence ne suffit pas à identifier la pièce.
4. **Établir le coût et la disponibilité par offre.** Le **12 Achats** rapproche
   brut HT, code et remises successives, quantité, conditionnement, consigne et
   frais applicables. Comparer le net obtenu avec le net confirmé pour le compte,
   la date et la quantité. Retenir le net confirmé et documenter tout écart
   contractuel avec les deux preuves. Pour chaque fournisseur, relever le stock
   et le délai, la source, l’heure et sa validité. Comparer à quantité et
   conditionnement identiques, en indiquant le point de livraison, le mode
   stock/commande et le surcoût fixe éventuel. Le rang de la source ne confirme
   aucun stock pour la pièce. La proposition en commande (`proposerFournisseur`)
   trie les offres vendables admissibles par achat HT puis par libellé à prix égal.
   Le délai et le surcoût du circuit ne participent pas à ce tri. Pour le tarif,
   consigner les offres examinées et le motif du choix ou de la mise en revue
   avant l’import, qui traite un seul fournisseur par lot.
   Sans portail, un tarif net
   daté établit le coût. Utiliser la durée de validité annoncée ou définie pour ce fournisseur.
   Si elle manque ou a expiré, demander une observation fraîche. Une preuve de
   stock du même fournisseur est nécessaire pour ouvrir ou réactiver l’offre. Pour un tarif futur, revérifier
   net et disponibilité à la date d’effet. Si ce contrôle échoue, garder le prix
   en vigueur et inscrire la ligne en reprise. Avant de constituer les lots par
   fournisseur, retenir **une seule offre par pièce et type de prix**. L’import
   retrouve la ligne avec `pri_piece_id_i` et `pri_type`. Le prix, le stock et le
   délai doivent provenir du même fournisseur. Lors d’une bascule de DCA vers CAL,
   vérifier que la disponibilité que conserverait l’UPDATE et le délai affiché
   correspondent à l’offre CAL. Si ces valeurs divergent ou si la preuve manque,
   garder la bascule en revue avant toute exposition sur le site.
5. **Mesurer la marge actuelle et la marge proposée.** Pour chaque pièce déjà en
   vente, le **16 Pricing** calcule en euros HT par unité, avec le même coût d’achat
   confirmé de l’offre retenue, applicable à la date contrôlée :
   - marge actuelle = prix affiché HT − coût d’achat confirmé HT ;
   - marge proposée = prix proposé HT − ce même coût.

   Les lignes du `DryRunReport` exposent les ventes HT avant/après, le taux
   appliqué, sa source, l’achat dérivé et la remise lorsque la vente a été calculée.
   Les rapprocher des entrées du profil
   et du justificatif fournisseur pour consigner les deux marges en euros. Signaler immédiatement à Marwane toute marge
   actuelle négative, même si la correction attend la validation des 30 %. Indiquer
   la référence, le fournisseur et la perte par unité. Bloquer tout prix proposé
   à perte. `VENTE_BELOW_ACHAT` utilise une comparaison stricte des montants en
   centimes. Une vente au prix d’achat passe ce contrôle avec une marge nulle.
   Vérifier le taux attendu, exprimé sur le coût, et la TVA selon le §1, y
   compris sur les lignes acceptées. Vérifier la grille lorsqu’elle fournit le prix.
   Si la variation absolue du prix de
   vente HT dépasse **30 %** par rapport au prix en vigueur, attendre Marwane.
   Traiter une première offre sans prix précédent selon les règles de nouvelle offre.
6. **Préparer les changements.** Distinguer les lignes reçues, les résultats
   par référence et les absences constatées (§8). Comparer séparément achat net HT,
   remise, fournisseur, date d’effet, vente HT et disponibilité. Préparer les données
   tarifaires nouvelles ou modifiées et vérifiées, y compris à vente HT constante.
   Traiter la disponibilité dans son circuit. Une reprise du même lot cible
   les lignes en attente ou dont la preuve a expiré. Le bilan contient source,
   date, totaux, motifs, décisions, preuves avant/après et possibilité de retour
   arrière. Préparer un e-mail groupé à Marwane si une décision est requise.
   Au terme de la revue en lecture seule, le statut est **prêt à appliquer**.
   Marwane exécute les écritures en PROD.

## 8 — Deltas catalogue (new refs / pièce disparue) — CONSIGNÉ, à part, gated `[CRITICAL]`

> **Phrase canon** : *Une mise à jour fournisseur ne supprime pas le catalogue ;
> elle propose des **activations**, des **désactivations commerciales** et des
> **quarantaines** owner-gated.*

Consigner les résultats du rapprochement avant la simulation officielle du lot
de prix. Les changements de disponibilité suivent leur propre circuit gouverné.

| Résultat | Décision |
|---|---|
| Donnée tarifaire modifiée, offre vérifiée | Préparer l’UPDATE, même à vente HT constante. Contrôler les deux marges et la disponibilité de l’offre retenue. |
| Première offre sur pièce identifiée | Préparer l’INSERT en attente. Activer séparément pour un stock confirmé (`'1'` ou `'2'`). Pour la vente sur commande, appliquer le circuit décrit au §Garde-fou storefront. |
| Données tarifaires inchangées | Compter la ligne sans réécrire le prix. Si seule la disponibilité change, suivre le circuit de disponibilité. |
| Rupture confirmée chez un fournisseur | Consigner `CONFIRMED_OUT` et examiner les autres offres vendables vérifiées pour la même pièce. |
| Absente du tarif complet | Examiner `DISCONTINUED_TARIFF` selon B et la règle de fraîcheur fournisseur. |
| Fichier incomplet, stock incertain ou identité douteuse | Garder le statut en vigueur et reprendre la vérification. Une première offre non confirmée reste en attente. |

**A. New réf → déblocage véhicule/gamme.** Une new réf peut pointer une pièce
rattachée à un **véhicule** (`type_display`) ou une **gamme** (`pg_display`) non
affiché. « Débloquer » = activer ce flag — **décision SEO/catalogue** (R8 fiche
véhicule, R1 routage gamme) :
- **Consigner** ces new refs dans une **liste de deltas** (à part du feed prix).
  **Jamais d'activation auto.**
- Respecter le pipeline d'entrée existant (`integrations/parts-feed.md` : IDs internes
  `*_i`, remap 60000-83456 noindex+301, `type_display` ≠ `type_relfollow`).

**B. Retrait commercial.** Pour une absence, vérifier que le couple
fournisseur–marque a déjà une première couverture complète, datée et documentée.
Un fichier manquant ou partiel laisse le couple ouvert. Respecter aussi le
verrou de fraîcheur du module par fournisseur (§Garde-fou storefront).

Le retrait résout les lignes par marque et référence, tous types de prix confondus.
Le champ `supplierId` de cet endpoint désigne la marque. Avant son commit, vérifier
pour chaque référence les pièces, types et fournisseurs réellement visés, ainsi que
les autres offres vendables vérifiées. Si une offre à conserver serait touchée ou
si le périmètre reste incertain, suspendre le retrait de cette référence. Une
rupture chez DCA ne doit pas rendre indisponible une offre CAL encore vendable.

Dans la simulation, `report.requestedRefs` compte les références soumises, doublons
compris. `report.eligible` compte les lignes de prix éligibles et
`impact.piecesLosingSale` les pièces qui perdraient leur dernière offre vendable.
Examiner les références manquantes ou rejetées et les lignes ignorées. En
particulier, `report.skippedStateReason` compte les lignes écartées parce qu’un
motif d’état est déjà renseigné. Signaler à Marwane toute rupture confirmée dont
l’offre reste vendable. Après un retrait approuvé, rapprocher `totals.deactivated`,
`skipped`, `missing` et `rejected` des références et des lignes visées.

Pour chaque périmètre (fournisseur, puis marque), présenter le nombre de pièces
qui perdraient leur dernière offre vendable vérifiée et le nombre de pièces
vendables avant retrait. Compter les pièces distinctes. Si une autre offre
vérifiée reste vendable, garder la pièce en vente. Si l’un des deux taux dépasse
**5 %**, suspendre les retraits concernés pour décision de Marwane. Le module
contrôle le taux par marque. Si aucune pièce ne perd la vente, le service renvoie
`guard.vendablesAvant = 0` sans compter les pièces vendables. Pour le bilan,
établir le dénominateur séparément dans ce cas. Lors d’un acquittement, il compare notamment la marque
et le nombre de sorties au lot arrêté. Vérifier aussi les identifiants des pièces
et les motifs approuvés. À total identique, une liste modifiée demande une nouvelle
validation de Marwane. Le contrôle par fournisseur figure au dossier.
Les corrections de prix conformes peuvent avancer séparément.

Soumettre tout retrait commercial à Marwane avec son motif et son impact. Une
quarantaine ou un masquage relève du circuit gouverné du plan
`audit/unavailable-quarantine-plan.md`. Conserver la pièce et son historique.

- véhicule/gamme à **0 pièce vendable** → page `NoProductsAlternatives` (existant).
- **La suppression d'un véhicule/gamme ne fait PAS partie de la MAJ fournisseur** —
  décision SEO **séparée, manuelle, owner-gated, dernier recours** (valeur SEO,
  retour possible, alternative compatible) — [[feedback_no_auto_page_suppression_ever]],
  [[feedback_vehicle_page_notfound_is_404_not_503]].

**Contrôle storefront après retrait (#850)** : vérifier l’affichage et l’ajout au panier pour la pièce
concernée. Le statut `'0'` retire la disponibilité de la ligne concernée ; la
pièce peut rester visible ou vendable via une autre offre. Le masquage de la
pièce agit sur `piece_display`.

## Outillage ops
- **Classif dispo** : `supplier-availability-classify.ts`, Inoshop en recherche groupée ou CAL par référence, avec rapports sur disque (§2).
- **Spot-check prix** : `supplier-price-verify.ts` (existant, read-only, N-échantillon). ✅
- **Import bulk** : un adaptateur CLI **Nest standalone-context** appelant
  `PriceImportService` (mêmes garde-fous : `--brand-pm-id`/`--feed-path`/
  `--source-tag` requis, `--dry-run` par défaut, `--commit` explicite,
  `--refuse-overwrite`, résumé skip/inserted/blocked/loss/existing, rollback
  imprimé ; **pas de scheduler/cron/worker autonome**). **À livrer en PR ops
  séparée** (pas dans le skill PR).

## Variantes
| Cas | Adaptation |
|-----|------------|
| Fournisseur **sans portail** | Net fournisseur daté et preuve de stock valide de ce fournisseur pour toute ouverture ou réactivation (§7). |
| Plateforme connecteur (CAL ≠ DCA) | `platform` du registry |
| Dérivation prix | profil `DIRECT_NET` / `REMISE_ON_BRUT` / … |
| `brand pm_id` cible | scope du profil + du match |

## Séquence figée (routine standard — prouvée de bout en bout VENEPORTE 2026-06-10)

| # | Étape | Endpoint / commande | Gate | Vérif après |
|---|---|---|---|---|
| 1 | Feed (§1/§1bis) | psql `\copy` → `data/tecdoc/<fourn>-<marque>-<AAAAMM>-feed.csv` | — | longueurs EAN ∈ {13, 0}, zéro `"` |
| 2 | Pilote classify | worker §2, `LIMIT=30` | **GO owner** (login portail) | vérifier la marque, le mode de correspondance et les cas en revue |
| 3 | Full classify | worker sans LIMIT (background, resumable) | **GO owner explicite pour le tarif complet**. Si le GO initial se limite aux 30 références du pilote, attendre un nouvel accord. | références attendues rapprochées des verdicts, écarts consignés |
| 4 | Dry-run import | `POST import/dry-run` sur les changements tarifaires vérifiés (§7), y compris à vente HT constante | **GO owner** | rejets et écarts résolus, lignes sans correspondance qualifiées |
| 5 | Commit des prix | `POST import/commit` `{batchId,…}` | **GO owner** | SQL : INSERT en attente, dispo des UPDATE préservée, `pri_ref` renseigné, 0 vente<achat |
| 6 | Activation | `POST activate/{dry-run,commit}` rows approuvées de l’offre retenue, AG→`'1'` / GRP→`'2'`, `confirm:true` | **GO owner** | SQL : disponibilité conforme pour chaque activation approuvée |
| 7 | Display **show** | `POST display/{dry-run,commit}` `{supplierId=pm_id, confirm:true}` | **GO owner** | pièces effectivement affichées comparées aux pièces approuvées ; motifs des écarts |
| 8 | Display **hide** (R2-bruit) | `POST display/quarantine/{dry-run,commit}` `{supplierId=pm_id, confirm:true}` | **GO owner** | `quarantine/dry-run` retombe à `{eligible:0}` pour le même filtre ; traiter les anomalies de prix séparément |

Les simulations d’affichage et de quarantaine renvoient le nombre `eligible`.
Établir en lecture seule la liste des pièces correspondant à la sélection et
la comparer au périmètre approuvé. La quarantaine accepte le filtre `gammeIds` ;
sans filtre, elle porte sur la marque. Employer le même filtre pour la simulation,
le commit et le contrôle final. Si la liste manque ou dépasse le périmètre,
suspendre cette étape.

**Étape 7 — Affichage.** La migration `20260608_pricing_catalog_display_activate_respect_pg_display.sql`
sélectionne les pièces masquées de la marque, dans une gamme affichée
(`pg_display='1'`), ayant au moins une ligne de la marque en disponibilité `'1'`
ou `'2'`. Elle ne vérifie ni le TTC positif ni l’état `FROZEN`. Avant le GO,
confirmer que chaque pièce pourra être vendue au prix attendu après affichage.
Une pièce uniquement sur commande (`'3'`) reste hors de cette sélection. La
réouverture d’une gamme cachée relève d’une décision distincte ; le cas historique
VENEPORTE ci-dessous concerne notamment les frais de transport.

**Étape 8 — Quarantaine.** La migration `20260607_pricing_catalog_display_quarantine.sql`
examine les pièces visibles de la marque dans le périmètre demandé. Elle exclut
toute pièce ayant une ligne de la marque en stock `'1'` ou `'2'`, même à prix nul,
ou une ligne sur commande `'3'` à TTC positif. Elle ne filtre pas `FROZEN`. Une
pièce visible en stock dont le prix est nul peut donc rester affichée : transmettre
l’anomalie au 16 Pricing. `eligible: 0` atteste l’épuisement des candidats SQL
dans le périmètre contrôlé. Vérifier aussi les écarts de vendabilité côté site
(§6). L’affichage et la quarantaine partagent `catalog_display_rollback_batch`.
Le SQL rétablit `old_display` pour chaque pièce journalisée du lot et de la marque,
sans vérifier si une décision d’affichage est intervenue depuis. Avant un retour
arrière, rapprocher l’état actuel et les décisions ultérieures des pièces visées.
Suspendre l’opération si elle écraserait une décision plus récente.

Complément SEO = flag `R2 noindex si <1 vendable` (#916, **catalogue-wide, owner-gated
séparé** — pas par-marque). À ne pas confondre avec le gate `pg_display` (§7, niveau
gamme) ni le NO-GO accessoires.

## Worked example — VENEPORTE (2026-06-10) — 1er run 100 % gouverné de bout en bout
`VENEPORTE.xlsx` (9 640 lignes, pm 4900, DCA spl 71) → 7 338 actives → feed
`dca-veneporte-202606-feed.csv` (6 865 EAN-13 dont 8 complétés depuis la DB, 473
vides nets) → pilote 30 réfs (0 NOT_FOUND = preuve empirique que DCA porte la
marque) → full classify 47 min, 0 erreur : **1 449 CONFIRMED tous EAN-locked**
(791 AG + 658 GRP), 5 850 ruptures, 39 review → dry-run batch `85c26ac0`
(1 411 INSERT / 38 unmatched / 0 rejet) → commit PENDING 1 411 (`pri_ref` 100 %)
→ activation batch `f3f18443` (778×`'1'` + 633×`'2'`) → display batch `9969fcd9` :
**332 visibles** (Catalyseur 163, Joint d'échappement 105, FAP 57, SCR 7) ;
1 078 vendables retenues hubs pg 26/17 (owner : transport) + 1 accessoire level-4.

## Worked example — 1er run NK (2026-06-04) + remédiation
Marque **NK** (= `SBS.xlsx`, « SBS = NK »), fournisseur **DCA** (spl 71), feed
`nk-feed-prepared.csv`, cible **pm_id 3410**. 1er run = **30 621 prix via le worker
superseded** (`pri_dispo=null` → invisibles, 0 perte, marge moy 58 %).
**Remédiation** = import gouverné `DIRECT_NET` (price-neutral, invariants OK,
historise) **en pending** (coût en base, **non vendable**), PUIS vérif dispo ciblée
sur les ~1 922 pièces affichables → activation des **seules CONFIRMED** selon statut
(`'1'` en stock / `'2'` stock faible / `'3'` sur commande ; rupture → `'0'` ;
doute → pending) — **owner-gated**. Gate storefront `can_sell = price_exists &&
pri_dispo IN ('1','2','3')` traité par #850.
