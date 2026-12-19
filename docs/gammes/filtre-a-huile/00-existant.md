# Existant — filtre-a-huile (pg_id 7)

Dossier permanent de la gamme (règle : `docs/gammes/README.md`). Relevé du 2026-12-19 (mandat JT),
qui reprend au §3 le relevé du 2026-12-11 (mandat HE). Ce fichier dit où se trouve chaque pièce
et dans quel état ; il ne recopie ni la fiche WIKI, ni les preuves, ni les maquettes.

## 1. Identité

- Slug `filtre-a-huile`, pg_id 7.
- R1 : `/pieces/filtre-a-huile-7.html`, H1 « Filtre à huile compatible avec votre véhicule »
  (relevé du 2026-12-11).
- R3 : guide « Comment changer un filtre à huile » (relevé du 2026-12-11).

## 2. Où se trouve l'existant (relevé du 2026-12-19)

### WIKI et RAW

| Pièce | Emplacement | Version | État |
|---|---|---|---|
| Fiche WIKI | `ak125/automecanik-wiki`, `wiki/gamme/filtre-a-huile.md` (`gamme:filtre-a-huile`) | `a47833486352626442939dd04b5a6fd3674cb0a7` (2026-10-01) | promue le 2026-09-30, `truth_level: L2`, `review_status: approved` |
| Révision proposée de la fiche | `ak125/automecanik-wiki`, PR #145 | tête `9995c6620fe582d1c09e136a02c1931fee317caf` (2026-12-12) | ouverte, brouillon |
| Catalogue des sources | `ak125/automecanik-wiki`, PR #147 | tête `1793dbfd7edcceffeb505f797485d5982b929928` (2026-12-19) | ouverte, hors brouillon |
| Preuves de la méthode directe | RAW (dépôt privé), `sources/web-research/filtre-a-huile/` (5 fichiers) | `4812e6e` (2026-12-13) ; PR RAW #90 fusionnée, `4b0be809ca70c28daced97e2f1ea96410f28e8b8` (2026-12-12) | dans RAW |
| Captures | RAW, `sources/auto-captures/filtre-a-huile/` (14 fichiers) | `4812e6e` (2026-12-13) | dans RAW |
| Mots-clés | voir `07-mots-cles.md` | | |

RAW lu à `b792e221e29068da90a7eaa29335db157f6dde0d` (2026-12-14) ; WIKI lu à
`8a06e09a330e2e47d6e418427d563acd9229ea06` (2026-12-09).

### Ce dépôt

| Pièce | Titre ou emplacement | Version | État | Rôle |
|---|---|---|---|---|
| Dossier éditorial du 30 oct. 2026 | `docs/audits/editorial-filtre-huile-20261030/` : `AUDIT.md`, `MEDIA.md`, `PROMPTS.md`, `HANDOFF.md`, `CHECKPOINT.md`, `assets/`, `integration/`, `preview/` | `9d1d82207887b80ae8ef56291399ee6ed04b7681` (2026-10-31, PR #1935) | sur `main` ; laissé en place et cité, car les PR #1938, #1940 et #1944 le visent | textes, choix, références analysées, faits encore à admettre, visuels R1 et R3 |
| PR #1938 | « docs(editorial): brief commun du programme, dossier pilote filtre à huile » | tête `1b235251b29a6ad25e9df84a909d17e30f14bc90` | ouverte, brouillon | brief commun du programme |
| PR #1940 | « docs(editorial): filtre à huile, révision 5 — déclinaisons sociales et médias (brouillon) » | tête `9460d0531d18065aa62e5aa88e388e553888840e` | ouverte, brouillon | déclinaisons sociales et médias : voir `08-medias.md` et `09-reseaux.md` |
| PR #1944 | « feat(seo): lot de publication filtre à huile pg 7 — migrations a et c, h2 et grille r1 » | tête `60b8a86b09fdc12d71d797603b7ee69675368412` | ouverte, brouillon | lot de publication R1 et R3, préparé sans exécution |
| PR #2078 | « feat(seo-projection): la FAQ R3 projetée porte ses paires qa jusqu'au FAQPage (ADR-107) » | tête `c542d9f6a87dcf6a18c10e1274c93be8abaea20a` | ouverte, brouillon | FAQ de la page R3 |
| PR #2210 | « feat(r1): maquette de l'ordre des blocs de la page filtre à huile (mandat DS) » | tête `2b81b9bc4b74869bf4a35eaad4526b9c322f2491` | ouverte, brouillon | maquette R1 : voir `10-maquettes.md` |
| PR #2211 | « docs(audit): revue experte de la maquette R1 du filtre à huile, PR #2210 (mandat DU) » | tête `544bc3ae354480a5eca8f16d1d2c2c408af41947` | ouverte, brouillon | revue experte citée par la maquette R1 |
| PR #2403 | « fix(seo): contrôler les audits gamme et véhicule hors ligne (JN) » | tête `d4e3c2fa7417f724858dbe6d176e5d3011dc5944` | ouverte, brouillon | lot JN |
| PR #2407 | « feat(media): contrôler la provenance WIKI et retirer la génération R1 depuis RAG » | tête `d6a1d2f7f563585e9b0c8e6e268bc1cb53207a6d` | ouverte, brouillon | lot MEDIAS-R1-R3 |

Têtes et états lus le 2026-12-19. Aucune de ces PR n'est modifiée par ce dossier.

### Sur DEV (cité, non copié)

Empreinte d'arbre du 2026-12-19 vers 14:05 UTC, depuis la racine de chaque dossier :
`find . -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum | sha256sum`. Ces dossiers vivent :
l'empreinte vaut pour cette date.

| Dossier | Fichiers | Empreinte d'arbre | Contenu utile à la gamme |
|---|---|---|---|
| mandat HE, dossier `filtre-a-huile` (avant l'ajout du renvoi `DEPLACE.md`) | 211 | `c5dadde6f240899cc2ae0a191d227da477a24c75172cec77d8c7b84911ae38c4` | source du versement du §4 ; captures `web/` (60 fichiers) et `medias/` (130 fichiers) |
| mandat DS | 6889 | `26d795d2da1b79673fa2a8142959320dfdaf891faa07b44a132d32a20c3f7083` | travail de la maquette R1 (PR #2210) |
| mandat JN | 60 | `06af3adf201daf5187484c86458666ea35c3287bad04e770d3f04064cf7f0c4a` | travail de la PR #2403 |
| lot MEDIAS-R1-R3 (hors copie du dépôt) | 491 | `61326d2891b8f9ec33173eb7dc6f0e3783020db20aaf41d0dc3d309024579179` | travail de la PR #2407 ; bilan du lot : « PARTIAL_COVERAGE · REVIEW_REQUIRED » |

### Archive privée du Space (citée, non copiée)

Commit `b08af99f19fd4676f174e5fff1a2419df5f72a5e` (2026-11-13). Pages : « 024 - Filtre à huile »,
« 056 - Filtre à huile R1 proposition v2 », « 058 - Carte des pages R du filtre à huile »,
« 059 - Filtre à huile R3 proposition v5 », « 077 - Modèle — Gamme », « 087 - Analyse V-Level et
plan de fiabilisation du 4 novembre 2026 ».

## 3. Relevé du 2026-12-11 (mandat HE), repris

| Élément | Chemin / état | Ce qui sert |
|---|---|---|
| Dossier du 06 demandé (dossier de reprise FH-004, sur DEV) | dossier de reprise de code ; **table Q1–Q26 non trouvée sur DEV** (seul `q12-decision-06.json` y fait référence) | rien de rédactionnel |
| Audit éditorial | `docs/audits/editorial-filtre-huile-20261030/AUDIT.md` (monorepo, 582 lignes) | références analysées (§4), faits « à admettre » F-C1…F-C11 (§6) ; repris comme liste de pistes, chaque fait reprouvé ici |
| Proposition R3 v5 du paquet FH | paquet FH-004 sur DEV, `editorial/R3-proposition-v5.md` (17 220 car.) | plan de guide et questions de FAQ ; texte non repris tel quel |
| Fiche WIKI | `gamme:filtre-a-huile`, truth_level L2, approuvée 2026-09-30 (lecture seule) | 3 sources RAW ; a déjà écarté « à chaque vidange », serrage, ISO 4548 faute de preuve |
| Captures RAW | `sources/auto-captures/filtre-a-huile/` : filtron.eu, mahle-aftermarket.com, user-manual.renault.com | S1, S2, S3 |
| Mots-clés | `sources/seo-keywords/filtre-a-huile - Keyword Stats 2026-11-23 at 13_13_54.csv` | demande (01-questions) |
| Web-research RAW | aucun dossier `filtre-a-huile` | créé par ce mandat (PR RAW) |
| Page R1 servie (PROD, GET 200) | `/pieces/filtre-a-huile-7.html`, H1 « Filtre à huile compatible avec votre véhicule » | écarts : A11, A33–A37 sans preuve ; « ¾ de tour » (A17 à confirmer) |
| Page R3 servie (PROD, GET 200) | guide « Comment changer un filtre à huile », daté du 18/06/2024 | texte anglais scrapé (WIX), intervalles contradictoires, « Sources : Équipe technique AutoMecanik », tableau symptômes/causes sans source |
| DEV (application locale) | ne répond pas (HTTP 000) | non vérifié sur DEV |

Depuis ce relevé : le dossier `sources/web-research/filtre-a-huile/` existe dans RAW (PR RAW #90
fusionnée le 2026-12-12).

## 4. Versement du 2026-12-19

Source : dossier `filtre-a-huile` du mandat HE, sur DEV. Les fichiers « identique » ont la même
empreinte SHA-256 que leur source.

| Fichier | SHA-256 de la source | Versement |
|---|---|---|
| `00-existant.md` | `b487a5976ba1bade6e7d1475f64d276a2c5e302d24e0f4da720ade60851dc2a5` | repris au §3 ; trois chemins du serveur remplacés par une désignation |
| `01-questions.md` | `25ce569196fe494aceca3dbf5a19f8fbea82effe958977dc214e361a497a47e6` | retouché : chiffres de l'export Ads retirés (lignes 3 et 4), expressions conservées |
| `02-sources.json` | `047af90eca5512d0bb3b454995f8277a95d1bbd06c226abc054bf6716bf0bebf` | identique |
| `03-affirmations.json` | `c63239b4c95aecf07780ecbd7f91ff09823570edec76f05041488d4dc7c12e40` | identique |
| `03-affirmations.md` | `33bf33f53ce6c7f97d299b425748cc6ce4d7cef38ad15c5e9a0f854d3534bcd8` | identique |
| `04-contenu.md` | `232013401ac837a31f5b38ecfd4a73649a4421d5296e3d3c498fc681ef37a6b3` | identique |
| `04-contenu-relu.md` | `2d1b9c0b7d4727741a74c6889462cd234df27b97d8d9fb01b5bcff79e6ecd875` | identique |
| `05-relecture.md` | `c97c9c6a6062292f277fd645312718303351d7b65506ff3bbfddd7b510cc65be` | retouché : un chemin du serveur remplacé par le nom du fichier (ligne 3) |
| `06-a-presenter.md` | `4545e66c90948a7995e4bab4232f1ac65fe913d3fba85f32609042b2b9516acf` | identique |
| `06-remise.md` | `cd4dfaf14d51609fdde1bd70585470a4035fff470342bc9e22eacd04857b8689` | extrait : lignes 1 à 16 sur 131 ; deux liens vers le dossier parent remplacés par le nom du fichier |
| `qualification-11.md` | `d5f5b011fd3d56c01953e239a45cc4911f29ed6b5248b50d235a9f6d7ced1706` | retouché : deux liens vers des fichiers restés sur DEV remplacés par leur nom (ligne 267) |
| `mesures.json` | `687fbe3dd4a7b8b9177b468e8e7c03d8ff48507f1ca9db7f0941beab51acab04` | identique |

Restés sur DEV, cités par empreinte :

| Fichier | SHA-256 | Motif |
|---|---|---|
| `04-r3-final.md` (43 lignes, 2026-12-18) | `8669430278f2f87caacd260baf23b097060c04aec0cf5b4b753a483a5b2e5c0d` | se déclare « proposition privée » ; versement à décider par Marwane |
| `05-relecture-r3.md` (31 lignes, 2026-12-18) | `ed894d4ae554062253d115d4f58b99efd0088c718212e29aa813841d8c9f489e` | se déclare « relecture privée » ; même décision |
| `faq-r3.json` (2026-12-18) | `2aa811cf8a357756682be53cc0c22644f1ca87efbd10283e08a9af138a4bba65` | accompagne `04-r3-final.md` |
| `06-remise.md`, lignes 18 à 131 | (fichier entier) `cd4dfaf14d51609fdde1bd70585470a4035fff470342bc9e22eacd04857b8689` | journal de relais du 2026-12-15 : identifiants et relevés internes |
| `collecte-seule-20261211.md` | `4a39a02d85e11b3f0464454fd73bdb9b36363797c405e591a093e2c08310c1b2` | hors liste du gabarit |
| `demande-codex.md`, `remontee-07.md` (dossier parent du mandat HE) | `a04dbb80739bd571759351fc76738fb089b01f97f921a44b3d9f3bcd4198a395`, `9393b1acef9c930003896eaa718f047478bdd6acce6a4a21d3092cb69cdbc9a6` | pièces du mandat, non de la gamme |
| `web/` (60 fichiers), `medias/` (130 fichiers), `_avant-he4/` (5 fichiers) | couverts par l'empreinte d'arbre du §2 | captures brutes et rendus |

## 5. État et reprise

- Texte : proposé, ni validé ni publié (`06-a-presenter.md`).
- Qualification du 11 : `qualification-11.md`, verdicts du 2026-12-18 ; aucun visa humain n'y est
  accordé.
- Fiche WIKI : révision en PR #145 du WIKI, en brouillon.
- Maquette R1 : en PR #2210, non intégrée, non servie. Maquette R3 : aucune PR, à faire.
- V-Level : inconnu (`07-mots-cles.md`).
- Suivi : ligne `filtre-a-huile` de `docs/gammes/SUIVI.md`.
