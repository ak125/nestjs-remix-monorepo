---
name: contenu-gamme
description: >
  Use when producing or reworking the editorial content of one AutoMecanik product range (gamme)
  directly in a Claude Code session, from research to a sourced draft for the owner — existing
  content read first, readers' questions and best content studied for structure only, every fact
  backed by two independent domains, sources filed in RAW by PR, draft reviewed with
  editorial-review.md, then stop for Marwane's validation. Replaces seo-content-loop as the
  operating method. Triggers — "contenu de la gamme X", "rédiger la gamme", "traiter la gamme X",
  "dossier de gamme", "refaire le guide filtre à huile", "/contenu-gamme <slug> <pg_id>".
type: technique
status: experimental
owners: ['@ak125']
domain: D5
runtime_class: mutating
llm_safe: false
last_verified: '2026-12-11'
license: Internal - Automecanik
compatibility: Designed for Claude Code in the AutoMecanik monorepo, session started from the repository root. Reads the monorepo, automecanik-raw and automecanik-wiki (read only), the public site and the web ; writes only the range folder outside the repositories and a draft PR on automecanik-raw.
allowed-tools: Read Grep Glob Bash WebSearch WebFetch Write Edit
tags: [seo, content, gamme, editorial, sources, raw, two-domains]
argument-hint: "<slug> <pg_id>"
metadata:
  version: "1.0"
  spec: agentskills.io/specification v1
---

# Contenu de gamme — méthode directe

Une session traite **une gamme de bout en bout**, sans moteur ni minuterie : relevé de l'existant,
recherche, preuve des sources, table des affirmations, rédaction, relecture, puis arrêt pour la
validation de Marwane.

Origine : décision de Marwane du 2026-12-11 (« on gère tout le contenu éditorial nous même »,
puis « il faut créé un skill pour la méthode »). Règle au journal :
`.claude/governance/journal-des-principes.md`, principe P52 (voie directe) ; P10 et P11 restent
en vigueur pour le reste. Décisions appliquées : 33 (une affirmation à une seule source n'est pas
publiée), 42 (s'inspirer des meilleurs contenus par leurs schémas, jamais leur texte ;
corroboration à deux domaines). Ce skill ne recopie aucun canon ; en cas d'écart, le journal prime.

## Ce que le skill ne fait pas

- Écrire en base, publier, promouvoir une fiche WIKI, toucher la PREPROD ou la PROD.
- Écrire dans le WIKI ou dans le checkout partagé ; lire le RAG pour produire du texte (P11).
- Modifier une URL, un `meta_title`, une `meta_description` ou un H1 optimisé (invariant 6).
- Inventer un fait, une compatibilité véhicule, une valeur ou une source ; reprendre le texte
  d'un tiers au-delà d'un passage court cité.
- Contourner un `robots.txt`, l'allowlist RAW, une garde ou un refus.
- Fusionner une PR ou la sortir du brouillon.

Où le contenu validé sera servi n'est pas réglé par ce skill : c'est une décision de l'owner.
Tant qu'elle n'est pas prise, le skill s'arrête au dossier validable.

## 0. Préparation

- Entrée : `<slug> <pg_id>` (ex. `filtre-a-huile 7`). Vérifier le couple dans le code ou une page
  servie ; ne jamais le deviner.
- Dossier de travail hors dépôt : `/home/deploy/mandats/<mandat>/<slug>/`, structure du
  [gabarit](gabarit-dossier.md). Noter l'heure de début (UTC) dans `mesures.json`.
- Worktree RAW neuf sur `origin/main` sous `/home/deploy/worktrees/` ; jamais le checkout partagé.

## 1. Relever l'existant (avant toute recherche)

Lire, citer par chemin et date, sans refaire ce qui existe :

| Où | Quoi |
|---|---|
| `docs/audits/editorial-<slug>-*/`, dossiers de mandats précédents (`rg -l <slug>` borné) | dossier de gamme antérieur, questions, faits « à admettre » |
| RAW `sources/web-research/<slug>/`, `sources/auto-captures/<slug>/` | sources déjà archivées (réutiliser, ne pas recapturer) |
| RAW `sources/seo-keywords/<slug>*.csv` | demande mesurée ; jamais un terme produit (invariant 5) |
| WIKI `wiki/gamme/<slug>.md`, `proposals/` (lecture) | fiche ou proposition, faits déjà sourcés |
| page publique `/pieces/<slug>-<pg_id>.html` et guide R3 `/blog-pieces-auto/conseils/<slug>` (GET) | contenu servi aujourd'hui, H1 et balises à ne pas toucher |

Résultat : `00-existant.md` — ce qui est réutilisable, ce qui manque, ce qui est faux ou non sourcé.

## 2. Rechercher

- **Questions des internautes** : relevé PAA existant (skill `seo-paa-scraper`), WebSearch sur
  Google.fr, forums et vidéos les plus vues. Ces derniers servent à trouver des **questions et des
  schémas** (structure, formats, angles, manques), jamais du texte repris (décision 42).
- **Sources d'autorité** : équipementiers de la gamme (ceux du catalogue, pas de mémoire),
  constructeurs (notices), normes et textes réglementaires. Les blogs de distributeurs ne
  comptent pas comme preuve d'un fait.
- **Borne** : une question s'arrête quand une passe n'apporte aucune source citable nouvelle. Une
  question sans source reste « non sourcée » ; elle ne bloque pas les autres. Une source
  manquante se cherche plus loin (décision 33), jamais en relâchant la règle.

Résultat : `01-questions.md` (question, origine, schéma retenu).

## 3. Prouver les sources

Pour chaque source lue : URL, titre, éditeur, **domaine**, date de lecture (UTC), état
`robots.txt`, et le **passage court** (une ou deux phrases, entre guillemets) qui appuie chaque
affirmation. Format : celui des `source-index.json` de RAW (exemple :
`sources/web-research/disque-de-frein/documents-20261207-source-index.json`).

- Domaine `allow` de `manifests/ingestion-allowlist.yaml` : capture par le runner natif
  `_scripts/auto-capture-runner.py` quand le cadre le permet (URL fournie par l'owner, ou capture
  des sources découvertes activée par l'owner, P51). Sinon, et pour tout domaine hors liste :
  citation par URL et passage court, sans copie du texte.
- Dépôt RAW **par PR en brouillon**, en ajout seul, sous `sources/web-research/<slug>/` :
  `direct-<AAAAMMJJ>-source-index.json` et `direct-<AAAAMMJJ>-extraction-report.json`
  (table des affirmations). Ne jamais écraser un fichier existant.

## 4. Table des affirmations

Une ligne par fait : identifiant, énoncé reformulé, type (`securite`, `chiffre`, `general`),
sources, **nombre de domaines indépendants**, statut.

- **Indépendance** : deux pages d'un même éditeur ou d'un même groupe comptent pour un domaine ;
  une page qui recopie une autre ne compte pas.
- **Règle dure** : un fait de sécurité ou une valeur chiffrée (cote, couple, intervalle,
  épaisseur, pression) n'entre dans le texte qu'avec **deux domaines indépendants**. Tout autre
  fait suit la même règle (décisions 33 et 42).
- Sinon : statut `a_confirmer`, hors du texte, avec la source unique et ce qui manque.
- Contradiction entre sources : `a_confirmer` des deux côtés jusqu'à une source qui tranche.
- Jamais de fait sans source ; jamais de compatibilité véhicule ni de référence déduite.

Résultat : `03-affirmations.md` et sa copie JSON pour RAW.

## 5. Rédiger, puis relire

- Rédiger **d'après la table seulement** (`04-contenu.md`). Chaque paragraphe porte en
  commentaire les identifiants des faits qu'il utilise. Une consigne de prudence générale
  (« suivre la notice du véhicule ») n'est pas un fait, mais elle ne doit rien affirmer d'autre.
- Axe de différenciation réel : gammes moteur → code moteur et problèmes connus ; gammes châssis
  → référence compatible et dynamique du véhicule. Pas de différence fabriquée, pas de filler.
- Ne rien changer aux URL, H1 et balises optimisées ; un lien interne ne vise qu'une URL existante.
- Relire avec `.claude/prompts/_shared/editorial-review.md`, sortie au format de son §10
  (`05-relecture.md`). Un signalement de fond renvoie à la table, pas à une retouche de style.

## 6. S'arrêter et présenter à Marwane

`06-a-presenter.md` : le texte proposé, la table (faits retenus et écartés), la liste
« à confirmer », les sources, ce qui diffère du contenu servi, et la décision attendue
(valider, corriger, refuser). Noter l'heure de fin et les comptes dans `mesures.json`.
Statut honnête : *proposé* ; ni « validé », ni « publié ».
