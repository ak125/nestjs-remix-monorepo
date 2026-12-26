---
name: supplier-price-load
description: Use when loading a supplier/brand tariff into pieces_price — drives the GOVERNED Pricing Control Plane import (feed + EAN-13 → portal classify → supplier profile → dry-run → commit verified price changes → targeted activation → display → rollback), never a standalone INSERT. Triggers — "charger les tarifs de <marque>", "importer le tarif <fournisseur>", "mettre à jour les prix d'achat de <marque>", or any prepared supplier feed destined for pieces_price.
type: discipline
status: stable
owners: ['@ak125']
domain: D15
runtime_class: privileged
llm_safe: false
last_verified: '2026-06-10'
license: Internal - Automecanik
compatibility: Designed for Claude Code in the AutoMecanik monorepo. Stack — Supabase + PostgreSQL + Playwright supplier connectors + the governed PricingModule (Pricing Control Plane V1). Touches pieces_price (live client cost) via the governed import API only. Privileged — drives prod price writes + does real supplier-portal logins.
tags: [pricing, supplier, pieces_price, tariff, import, pricing-control-plane, dca, governance]
argument-hint: "[brand] [supplier]"
disable-model-invocation: true
metadata:
  version: "2.1"
  spec: agentskills.io/specification v1
---

# Supplier Price-Load Skill

Charge les tarifs d'une marque/fournisseur dans `pieces_price` **via le module
gouverné** `PricingModule` (Pricing Control Plane V1, `backend/src/modules/pricing/`,
PR #707/#709), de façon vérifiée et réversible. Doctrine = runbook
[`.claude/knowledge/ops/supplier-brand-price-load-procedure.md`](../../knowledge/ops/supplier-brand-price-load-procedure.md).

> **Règle cardinale `[CRITICAL]`** : **JAMAIS d'INSERT/UPDATE direct dans
> `pieces_price`.** Le justificatif fournisseur établit le coût. Le `PricingModule`
> dérive l’achat, calcule les ventes en centimes et vérifie les invariants L2
> (vente sous l’achat, plafond de marge, variation de vente HT, TVA admise). Les opérations sont
> historisées dans `pieces_price_history`, avec audit du lot, commit atomique par
> tranche et rollback gouverné (PG functions). Un loader standalone est un **système
> parallèle interdit** (anti-bricolage). Le run réel exige un **GO owner par
> étape**.

> **Disponibilité lors de l’import.** Avec `activate:false`, un INSERT crée une
> ligne en attente (`pri_dispo='0'`, `pending_stock_check`). Un UPDATE conserve la
> disponibilité existante. Une pièce déjà vendable peut afficher le nouveau prix
> dès le commit. Vérifier son coût, sa marge et son offre avant ce commit.
> L’activation des références confirmées et l’affichage restent des étapes
> distinctes, chacune avec GO et retour arrière. En PROD, Marwane exécute les écritures.

> **Définition unique de vendable — décision 51 (owner, 2026-11-15/16), amendée
> par la décision 118 (2026-11-17) `[CRITICAL]`** : une ligne est vendable si et
> seulement si **`pri_dispo` vaut `'1'` (en stock), `'2'` (stock faible) ou `'3'`
> (sur commande)**, `pricing_state <> 'FROZEN'`, pièce non masquée
> (`piece_display = true`) et `pri_vente_ttc_n > 0`. Même définition pour les
> pages et le panier. Code : `backend/src/database/services/vendable.ts`
> (`estVendable`, `DISPOS_VENDABLES`), lu par le panier (`PiecePriceDataService`)
> et le module tarifaire (impact, dénominateur et garde-fou du retrait). `'0'` et
> `null` ne vendent pas. Après activation AG ou GRP, vérifier aussi le prix TTC,
> l’état tarifaire et l’affichage de la pièce avant de la compter comme vendable.
> **Écart dans le SQL versionné** : `get_pieces_for_type_gamme_v3` filtre la
> disponibilité sur `'1'`. L’affichage et la quarantaine ont leurs propres critères
> (§§8–9). Pour une vente sur commande, vérifier séparément le délai confirmé
> par le fournisseur et celui présenté au client. `estVendable` ne reçoit aucun
> délai. Le panier estime la livraison à partir du statut de stock et du mode de
> livraison. Contrôler le résultat sur la fiche et au panier lors du lot autorisé.
>
> **Fraîcheur par fournisseur** (`backend/src/modules/pricing/config/supplier-sale-rules.ts`,
> `FRAICHEUR_PAR_FOURNISSEUR`, clé = `pri_frs`) : tant que la première mise à
> jour complète d'un fournisseur n'est pas datée (`premiereMajCompleteLe: null`,
> tous au 2026-11-16), un retrait `DISCONTINUED_TARIFF` de ses lignes
> **alerte seulement** (`report.freshnessAlerts`, jamais commité). Après, seul
> sort ce qui est **absent** (`DISCONTINUED_TARIFF`) ou **indisponible**
> (`CONFIRMED_OUT`) dans le nouveau tarif. Dater un fournisseur = PR revue
> (zone prix/stock), jamais une variable d'environnement.
>
> **Garde-fou 5 %** (`SEUIL_GARDE_FOU_SORTIE`) : un `deactivate/commit` qui
> ferait sortir de la vente **plus de 5 %** des pièces vendables de la marque
> (`pri_pm_id`) s'arrête : lot `FAILED`, opération
> `DISPO_DEACTIVATION_GUARD_HALT`, aucune écriture de dispo. Reprise uniquement
> avec `guardAcknowledgement: { haltBatchId, approvedBy }` posé par **Marwane**,
> après rapprochement des pièces et motifs avec le lot approuvé. Le module compare
> la marque et le nombre de sorties au lot arrêté. Deux listes différentes peuvent
> donner le même nombre. Une liste modifiée doit être soumise à nouveau à Marwane.

## Quand proposer ce skill

| Contexte détecté | Proposition |
|------------------|-------------|
| User : « charger / importer le tarif de <marque/fournisseur> » | `/supplier-price-load [marque] [fournisseur]` |
| Feed/fichier fournisseur destiné à `pieces_price` | `/supplier-price-load` |
| MAJ prix d'achat d'une marque | `/supplier-price-load [marque]` |

---

## Workflow (OBLIGATOIRE — chaque étape gated)

### 1. Localiser / générer le feed
Feed préparé sous `/opt/automecanik/data/tecdoc/`, nommage générique
`<fournisseur>-<marque>-<AAAAMM>-feed.csv`. ⚠️ **Valider l'unité `px_base`**
(pack vs pièce) — risque d'erreur ×N. ⚠️ **EAN depuis la DB = reconstruire le
check digit** (`pieces_ref_ean` stocke 12 chars ; EAN-lock parser = égalité
stricte EAN-13) ; EAN absent = champ vide **non-quoté** (jamais `""`) — SQL +
règles dans le runbook §1bis. Pour Golda, rattacher au lot la publication et les
empreintes du ZIP (`sha256`) et du CSV extrait (`extract_sha256`) dans `SOURCE.jsonl`.
Sur `ALREADY_PRESENT`, recalculer les deux empreintes avant réutilisation. Le
collecteur reconnaît la publication d’après l’index sans relire le contenu des fichiers.
Un statut `FETCHED` peut inclure des lignes rejetées. Rapprocher le total de la
fiche (`dataLines - byStatus.SUP`) et comptabiliser séparément lignes acceptées et rejets.
Dans le CSV complet Golda, `AP` est le prix public, `NTP` le net déclaré et `DIS`
le prix distributeur à vérifier pour le compte. `Code_remise` identifie une condition
commerciale. Rattacher ce code au barème daté du fournisseur avant d’en tirer un taux.
Sur un net fournisseur déjà remisé, reprendre le net confirmé une seule fois. Si `Qte_cond > 1`, le montant
porte sur le pack ; conserver la consigne séparée. `SUP` signale un arrêt
fabricant, `FIN` une fin de vie à vérifier. Contrôler les autres offres avant retrait.

À chaque réception, rapprocher **tout le tarif** de toutes les offres existantes du
couple fournisseur–marque, y compris les pièces déjà en vente depuis 2023. Compter
chaque ligne et relever aussi les offres absentes du fichier. Le classement par
ventes ordonne la revue. Utiliser les ventes observées : dans cette version du
résolveur d’import, la quantité vendue sur douze mois vaut zéro pour toutes les
lignes, ce qui neutralise l’estimation d’impact sur le chiffre d’affaires. Avant simulation, contrôler l’unicité de la clé d’import
(réf ou EAN selon le profil) et de la pièce cible après sélection de l’offre.
Analyser le CSV Golda d’origine avant tout regroupement. Le parseur écarte toutes
les occurrences d’une clé marque–référence répétée, même identiques. Conserver
leurs numéros de ligne et motifs en revue. Une ligne rejetée ne justifie aucun
retrait pour absence. Dans le feed d’import préparé à partir des lignes acceptées,
regrouper les doublons strictement identiques en gardant les numéros de lignes source. Toute divergence de prix, quantité, conditionnement ou identité reste en
revue. L’import de prix cible uniquement `pri_type='0'`. Recenser les autres types
dans le bilan sans les convertir en type 0. Suivre les sources, versions et dates d’effet selon le §7 du runbook.

### 2. Vérif live portail (login RÉEL, lecture seule — GO owner)
Le registre de ce checkout raccorde DCA (71, Inoshop) et CAL (19). Pour les autres
fournisseurs, documenter la preuve datée obtenue au portail ou auprès du fournisseur.
Le classificateur lit le portail et écrit ses résultats sur disque.

**Contrôle de disponibilité.** Depuis la racine du dépôt, avec `SUPPLIER_SPL`,
`BRAND_TOKENS`, `FEED_PATH` et `OUT_DIR` exportés pour le lot approuvé, lancer le
pilote avec `LIMIT=30`. Inoshop interroge plusieurs références par requête et CAL
une référence par appel.

```bash
LIMIT=30 npx tsx -r dotenv/config backend/src/workers/supplier-availability-classify.ts dotenv_config_path=backend/.env
```

Pour la suite du même lot, utiliser le même dossier et retirer la limite. Choisir
un `OUT_DIR` durable propre au fournisseur, à la marque et à la version du tarif,
sous le même répertoire parent pour toutes les collectes du fournisseur (verrou).
Le checkpoint identifie les résultats par référence. Une nouvelle version, un
périmètre modifié ou un stock à rafraîchir exige une collecte distincte. Contrôler
les doublons avant le pilote. Comparer les références uniques attendues aux verdicts
obtenus ; tout écart, doublon ou arrêt pour panne laisse la couverture ouverte.
`MECE sum_check` compte les verdicts enregistrés. Les limites de reprise et les
cas à revoir sont décrits dans le runbook §2.

**Spot-check prix (échantillon)** — compare achat fichier vs achat portail sur N réfs
risque-pondérées :
```bash
# Depuis la racine, avec SUPPLIER_SPL et FEED_PATH (chemin absolu) exportés.
(cd backend && VERIFY_N=200 node -r dotenv/config dist/workers/supplier-price-verify.js dotenv_config_path=.env)
```
- `CONFIRMED` dans le sondage de prix signifie un écart d’au plus 2 % du net
  portail et peut être émis avec un stock inconnu. Vérifier l’identité, le net
  exact et le stock séparément. Le sondage compare les deux nets. Pour vérifier
  les remises DCA, rapprocher le public HT, les deux remises disponibles et le net
  de la ligne exacte Inoshop. Une ligne `NON_EXACTE` peut afficher ces montants. `BY_EAN=true` utilise la référence si l’EAN manque
  et le connecteur peut retenir la première observation. Pour un `FIX_FEED`,
  contrôler l’article réellement retourné, son EAN si fourni et son conditionnement.
  Rapprocher les références demandées et les lignes `REPORT` effectivement reçues.
- Dans le classificateur de disponibilité, `confirmed-no-ean.csv` reprend les
  `REF_BRAND` de `confirmed.csv`. Contrôler l’identité (§7 du runbook), y compris
  si un EAN a été fourni sans avoir servi à la correspondance. Sans portail, exiger
  le net daté et la preuve de stock du même fournisseur pour ouvrir l’offre.

- Pour chaque marque, partir de `GET /api/suppliers/brands/:pmId/sources`.
  Examiner les sources classées, les liens sans rang (`unrankedLinks`) et les
  anomalies (`issues`). Rapprocher cette liste des tarifs datés et des offres
  existantes. Le rang, le mode stock/commande et le point de livraison décrivent
  le circuit d’achat. Confirmer le stock et le délai pour la référence exacte.
- Comparer en parallèle les offres pour la même pièce, la même quantité et le même
  conditionnement. Consigner le point de livraison et le surcoût fixe éventuel.
  Relever brut, remises successives, achat net HT, disponibilité et délai par offre. Qualifier les écarts et la marge au prix du site
  selon le runbook §7. La proposition automatique en commande classe les offres
  vendables admissibles par achat HT puis par libellé à prix égal. Ce classement
  ignore le délai et le surcoût du circuit. Pour le tarif, retenir et justifier
  l’offre avant l’import, qui traite un seul fournisseur par lot.
- En lecture directe Inoshop, `delaiJours` vaut `null` même sur un stock confirmé.
  Chez CAL, J+1 appelle une confirmation du centre d’appels. Un prix lisible et
  une icône inconnue peuvent produire `disponible: false`. Garder ce cas en revue,
  comme l’icône rouge CAL. Un délai inconnu reste inconnu. Conserver l’heure et
  le signal de la ligne avant de proposer une ouverture ou un retrait. Les statuts
  AG/GRP indiquent un stock agence/groupe. Si la décision dépend d’un nombre de
  pièces, vérifier la quantité disponible auprès du fournisseur.
- Retenir une seule offre par pièce et type de prix, tous lots fournisseurs confondus.
  Le prix, le stock et le délai doivent provenir du même fournisseur. En cas de
  changement de fournisseur, vérifier que la disponibilité conservée par l’UPDATE
  et le délai affiché conviennent à l’offre retenue. En cas d’écart ou de preuve
  manquante, garder la bascule en revue avant toute exposition sur le site.

### 3. Profil fournisseur gouverné (`supplier_price_profiles`)
Le service sélectionne un seul profil actif de type `import` pour le fournisseur,
à la date d’exécution. Il transmet au sélecteur le seul `supplierId`. Les profils
de conditions commerciales, la date d’effet du tarif et les codes famille ou
sous-famille des lignes ne participent pas à ce choix. Consigner le profil, sa
version et les conditions effectivement vérifiées pour la marque. En cas de
remises différentes par famille, vérifier le net de chaque ligne avant simulation.

- `DIRECT_NET` lit l’achat HT. `MARGE_ON_NET` lit aussi le taux de marge.
- `REMISE_ON_BRUT` calcule le net depuis le brut et la remise fournis sur la
  ligne. `REMISE_ON_PUBLIC` utilise le public HT et la remise.
- Le commit transmet **zéro pour le brut ou la remise absents de la dérivation**.
  Comparer les valeurs qui seront écrites à celles à conserver sur la pièce (§1 du
  runbook). Suspendre une ligne si elle écraserait une valeur à conserver.

L’import lit un seul pourcentage par ligne. Pour deux remises successives de 20 % et
10 %, la remise effective est 28 % et l’achat est 72 € sur 100 € HT. Conserver les
deux taux et rapprocher le net au centime pour la même unité. Un taux de 20 % se
transmet sous la valeur `20`. La transformation `percent` retire le signe % et
`decimalComma` convertit la virgule. Le profil applique une seule transformation par champ, parmi
`none`, `trim`, `decimalComma` et `percent`.

### 4. Simulation officielle de l’import
`POST /api/admin/pricing/import/dry-run` `{ supplierId, brandPmId, tariffDate, fileRows, options, activate, operator }`
→ `DryRunReport` : INSERT / UPDATE, rejets et états protégés ignorés (`skippedState`), invariants L2,
`willActivate`. Le service enregistre les données RAW et ouvre un lot, sans écrire
de prix. En lecture seule, se limiter au rapprochement du §7 du runbook.

### 5. Revue du rapport
Examiner les rejets et les volumes INSERT / UPDATE. `outlier` signale une
variation de vente HT. `DELTA_EXCEEDS_MAX` rejette la ligne. Ces seuils sont
distincts, tous deux à 30 % par défaut sur un ancien prix HT positif. L’option
`allowDeltaOverride` lève seulement ce rejet. Le GO de Marwane reste requis
au-delà de 30 %. Une offre existante à ancien prix nul demande une revue en euros.

Pour chaque pièce en vente, rattacher aux ventes HT du rapport le net d’achat et
les remises justifiés pour l’offre retenue. Calculer deux marges unitaires en euros
avec ce même coût HT, l’une sur le prix affiché et l’autre sur le prix proposé. Signaler immédiatement à Marwane
toute marge actuelle négative, même si la correction dépasse 30 % ou attend sa
validation. Bloquer toute vente HT proposée sous le coût confirmé.
`VENTE_BELOW_ACHAT` compare strictement la vente HT à l’achat HT.
À égalité, la marge est nulle et cet invariant passe. Contrôler la marge attendue
sur les montants arrondis, y compris pour les lignes acceptées. Pour une première offre
sans prix précédent, appliquer les contrôles de nouvelle offre. Contrôler `marginSource` dans le
rapport (marge existante, importée ou grille). La grille de l’import reçoit le
coût et le contexte B2C, sans fournisseur ni gamme. Elle plafonne le taux puis
applique le plancher en euros. Si une règle spécifique est attendue, rapprocher
le prix simulé du prix attendu avant validation. Vérifier le TTC avec les frais et
la TVA applicables : la simulation reprend les frais de la ligne existante, sinon
zéro, et ramène aussi une TVA existante de 0 % à 20 %. Si le TTC calculé diffère
du TTC attendu, garder la ligne en revue.
Une règle de grille manquante laisse la ligne en rejet lorsque la grille est requise. **Présenter le rapport à l’owner.**

### 6. Commit des prix vérifiés (GO owner explicite)

`POST /api/admin/pricing/import/commit` reçoit le lot et les mêmes lignes que la
simulation validée. Avant le commit, comparer le `batchId`, l’empreinte SHA-256 des
`fileRows` dans leur ordre, le fournisseur, la marque, la date d’effet, `options` et
`activate` avec la simulation approuvée. Vérifier aussi le profil et sa version à l’échéance. Le commit exige une date
calendaire valide au format `YYYY-MM-DD` ; la simulation ne valide pas cette date.
Une date future n’ajourne pas l’écriture. Attendre la date d’effet et revérifier
l’offre avant le GO. Ce contrôle revient à l’opérateur. Tout
écart impose une nouvelle simulation et sa validation avant application. Contrôler `pieces_price_history`, le statut du lot, le prix
attendu et `pri_ref`. Avec `activate:false`, vérifier séparément les INSERT en
attente et les UPDATE dont la disponibilité doit correspondre à l’état avant import.

Rapprocher les lignes approuvées des compteurs `committed`, `skipped` et `missing`,
puis de l’historique par pièce. Une tranche peut avoir été appliquée avant l’échec
de la suivante. En cas de `FAILED` ou de réponse perdue, suspendre les étapes aval,
identifier les tranches et les pièces effectivement écrites, puis soumettre à
Marwane le retour arrière ou une nouvelle simulation du seul reste à appliquer.
Aucun rejeu intégral tant que l’état du lot est incertain.

### 7. Activation dispo (GO owner — rend les prix lisibles)
`POST /api/admin/pricing/activate/dry-run` puis `commit` `{ supplierId: <pm_id>,
rows: [{ref, dispo}], confirm: true }` — rows de `confirmed.csv` limitées aux offres retenues et approuvées :
AG→`'1'`, GRP→`'2'`. L’endpoint accepte ces deux cibles et ignore les lignes déjà
vendables (`SKIP_ALREADY_SELLABLE`). Une offre sur commande (`'3'`) ou une correction
de stock sur une pièce déjà vendable reste en revue tant que le circuit autorisé
pour cette transition n’est pas identifié. À l’activation, `missing` indique une
cible de prix introuvable par marque et `pri_ref` ou sans identifiant pièce.
Vérifier une cible unique (pièce, type de prix, offre retenue). À l’import,
`unmatched` peut aussi concerner une première offre recherchée par EAN alors
que le catalogue de la marque est indexé par référence normalisée. Renvoyer
les cas non résolus au 10 Catalogue avant activation.
**Contrôle après activation** : pour chaque pièce et type retenus, vérifier le
statut exact approuvé (`'1'` ou `'2'`). Expliquer chaque ligne ignorée, manquante
ou rejetée. Un total par statut peut masquer deux pièces inversées.

### 8. Affichage des pièces (GO owner)

`POST /api/admin/pricing/display/dry-run` puis `display/commit`. La sélection SQL
retient une pièce masquée de la marque si sa gamme a `pg_display='1'` et si au
moins une ligne de prix de la marque a une disponibilité `'1'` ou `'2'`. Elle ne
teste ni le TTC positif ni l’état `FROZEN`. Vérifier la vendabilité commerciale
avant d’approuver la liste. Une pièce dont la seule disponibilité est `'3'`
(sur commande) reste hors de cette sélection.

### 9. Quarantaine des pièces affichées (GO owner)

`POST /api/admin/pricing/display/quarantine/dry-run` puis `display/quarantine/commit`.
Dans le périmètre retenu, la quarantaine exclut toute pièce ayant une ligne de
stock `'1'` ou `'2'` de la marque, même à prix nul, ainsi que toute pièce sur
commande à TTC positif. Elle ne filtre pas `FROZEN`. Une pièce en stock avec
un TTC nul doit revenir au 16 Pricing. `eligible: 0` signifie qu’aucune pièce
ne satisfait le filtre SQL dans ce périmètre. Contrôler séparément les anomalies
de prix et de vendabilité. Le signal SEO #916 relève d’une décision distincte.

Les simulations d’affichage et de quarantaine renvoient un total `eligible`.
Avant un commit, établir en lecture seule les pièces concernées et les comparer
au périmètre approuvé. La quarantaine accepte `gammeIds` pour limiter les gammes ;
reprendre le même filtre au commit et au contrôle. Sans filtre, la portée est
la marque. Si le détail ne peut pas être établi, suspendre l’étape.

### 9 bis. Retrait de dispo (GO owner — décision 51)

La sentinelle enregistre les observations par offre pour une sélection bornée de
références issues des commandes. Une observation manquante ou de confiance
`UNKNOWN` laisse la disponibilité à vérifier. Même `HIGH_CONFIDENCE` peut décrire
une ligne CAL dont seul le prix a été lu. Examiner le signal de stock (§2). Le bouton admin `working-stock`
modifie la disponibilité par identifiant pièce, tous types et fournisseurs confondus.
Pour le lot tarifaire, utiliser le retrait gouverné ci-dessous.
`POST /api/admin/pricing/deactivate/dry-run` puis `commit` `{ supplierId: <pm_id>,
rows: [{ref, reason}], confirm: true }` (`reason` = `DISCONTINUED_TARIFF` absent
du nouveau tarif, ou `CONFIRMED_OUT` indisponible). Dans la simulation, distinguer
les références demandées (`report.requestedRefs`), les lignes de prix éligibles
(`report.eligible`) et les pièces perdant leur dernière offre vendable
(`impact.piecesLosingSale`). Un motif d’état déjà renseigné fait ignorer la ligne
(`report.skippedStateReason`). Si la rupture est confirmée et que l’offre reste
vendable, la signaler à Marwane. Lire `report.freshnessAlerts` et le seuil de 5 %
dans `guard`. En l’absence de sortie projetée, `guard.vendablesAvant` vaut zéro
sans comptage de la marque. Après un retrait approuvé, rapprocher `totals.deactivated`
et les lignes ignorées, manquantes ou rejetées du périmètre approuvé. Arrêt du garde-fou ⇒ **attendre Marwane**, ne jamais rejouer en scindant
le lot pour passer sous le seuil. Rapport :
`scripts/audit/supplier-sale-report.sql` (lecture seule). Avant de proposer un
retrait pour absence, vérifier la couverture complète du couple fournisseur–marque.
Le retrait recherche toutes les lignes par marque et référence. Comparer le détail
des pièces, types de prix et fournisseurs visés au périmètre approuvé avant le
commit. Si une autre offre vendable vérifiée est incluse ou si le périmètre
est incertain, suspendre le retrait de cette référence.
Contrôler les autres offres et chiffrer les sorties par fournisseur et par marque,
avec leurs dénominateurs (runbook §8). Si l’un des taux dépasse 5 %, suspendre les
retraits concernés pour Marwane. Le contrôle logiciel décrit plus haut porte sur la marque.

### 10. Rollback gouverné (si besoin, par étape)
`POST /api/admin/pricing/{import,activate,deactivate,display,display/quarantine}/rollback`
`{ batchId, supplierId }`. Utiliser la route de l’opération à annuler.
Pour l’affichage et la quarantaine, `catalog_display_rollback_batch` rétablit
`old_display` pour les pièces journalisées du lot et de la marque. Avant de
l’utiliser, contrôler l’état actuel et les décisions d’affichage ultérieures sur
ces pièces. Si une décision plus récente serait écrasée, suspendre le retour arrière.
Pour l’import de prix, rapprocher `restored` et `superseded` des lignes attendues.
Avec `ROLLBACK_PARTIAL`, identifier les pièces modifiées par un lot plus récent
et vérifier leur état avant de clôturer.

### 11. Reprise de chaque tarif

**Veille des nouveaux tarifs.** Le contrôle quotidien de Golda et des e-mails
tarifaires revient au 12 Achats. Le dépôt et les planifications consultées sur DEV
ne montrent aucun déclenchement quotidien de ces deux contrôles.

- **Golda.** Une fois lancé, `golda-tariff-fetch.ts` examine les fiches de
  `GOLDA_TARIFF_IDS`, le tarif en vigueur (`tavi`) et le prochain annoncé (`tapr`).
  Il repère les versions à collecter d’après la fiche, la version et la date de
  mise à jour. Dans `OUT_DIR/_fetch/runs/`, rapprocher les `ids` demandés des
  fiches et publications effectivement lues. Garder en suivi chaque refus ou
  fiche sans résultat, même si une collecte ultérieure réussit sur d’autres fiches.
  `FETCHED` peut inclure des lignes rejetées. `ALREADY_PRESENT` reconnaît le
  fichier sans le relire. Reprendre le bilan de cette version et ses rejets
  ouverts. Comparer la date d’effet lue sur la fiche à celle retenue pour le lot,
  même sur `ALREADY_PRESENT`. Si elle change, confirmer la nouvelle échéance
  avant de reprendre le lot. Pour un rectificatif à la même échéance, comparer
  les empreintes des CSV et rattacher la simulation à la version retenue.
  En cas de `STORE_CONFLICT`, garder la publication en revue et conserver les fichiers.
- **E-mail.** La file `email` traite les envois de l’application. Aucune collecte
  de boîte entrante ni de pièces jointes tarifaires n’a été identifiée dans ce
  flux. Le 12 Achats rattache l’annonce, le lien ou le fichier au fournisseur,
  à la marque et à la date d’effet. Un tarif annoncé sans fichier reste à obtenir.
  Si Golda et l’e-mail annoncent le même fournisseur, la même marque et la même
  échéance, comparer des fichiers de même nature. À empreintes identiques,
  conserver un lot et ses deux sources. En cas d’écart, identifier la version
  qui fait foi avant de préparer le lot (§7 du runbook).

**Marques ajoutées ou perdues.** À chaque nouvelle version et lors de la revue
mensuelle, le 12 Achats compare, pour le même fournisseur (`splId`), le dernier
portefeuille confirmé et la liste datée reçue. Une première liste fixe un point
de départ. Relever séparément les écarts avec `GET /api/suppliers/:id/card`
(champ `brands`). Comparer les marques par `pmId` après identification du code
fournisseur. Un lien masqué (`linkDisplayed: false`) ou sans rang (`sourceRank: null`)
décrit l’état interne. Vérifier aussi les liens déjà connus avant de qualifier un ajout.

Golda collecte les fiches demandées. Le rapport `byBrandCode` compte les lignes
acceptées, y compris les `SUP`. Les rejets et une publication partielle peuvent
masquer une marque. La sentinelle interroge un sous-ensemble des marques déjà
liées, même masquées. Ces lectures seules ne datent ni un gain ni une perte.
Le rapprochement entre versions revient au 12 Achats. Consigner l’ajout ou la perte
possible, les dates, le périmètre et la preuve fournisseur. Une absence exige deux périmètres complets comparables pour être
interprétée. Une annonce explicite du fournisseur peut établir directement le
changement et sa date d’effet. Pour les pièces
concernées, vérifier les autres fournisseurs avant tout retrait (§9 bis et runbook §7).

Appliquer le même rapprochement intégral au premier passage et aux suivants.
Préparer les corrections de prix des offres existantes et les premières offres sur
pièces identifiées. Comparer séparément achat net HT, remise, fournisseur, date
d’effet, vente HT et disponibilité. Une vente HT stable avec un coût ou une autre
donnée tarifaire modifiée reste à traiter. Si seule la disponibilité change, suivre
le circuit de disponibilité. Consigner les lignes inchangées, les ruptures, les absences et
les cas à revoir. Soumettre uniquement les changements vérifiés à l’étape concernée.
Une autre offre vendable vérifiée permet de maintenir la pièce en vente. Les retraits
commerciaux relèvent de Marwane. Clôturer selon le runbook §§6–8.

---

## Interdits (BLOCK)
- ❌ INSERT/UPDATE direct dans `pieces_price` (worker/script standalone) — **utiliser le module**.
- ❌ `pri_dispo=null` sur un prix qu'on veut visible (= prix muet partout).
- ❌ commit sans dry-run revu + GO owner.
- ❌ profil avec transform non-whitelistée (DSL caché).
- ❌ committer un FIX_FEED sans preuve d’identité de l’article et du net corrigé (§2).

## Worked example
NK (pm_id 3410) via DCA (spl 71). Profil `DIRECT_NET` (achat lu dans `nk-feed-prepared.csv` ; une éventuelle colonne `marge` est ignorée par cette dérivation) → dry-run → import gouverné historisé → activation séparée des références confirmées. Le 1er run (2026-06-04) avait été fait par un **loader standalone**
(`pri_dispo=null` → 30 621 prix invisibles) : remédié en re-passant par le module.
Voir le runbook.
