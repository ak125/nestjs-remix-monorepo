# Existant — filtre-a-huile (pg_id 7)

Dossier permanent de la gamme (règles : `docs/gammes/README.md`). Relevé refait le 2026-12-23
(mandat MB) ; le §3 reprend le relevé du 2026-12-11 (mandat HE). Ce fichier dit où se trouve chaque
pièce et dans quel état ; il ne recopie ni la fiche WIKI, ni les preuves, ni les maquettes.

## 1. Identité et état en ligne

- Slug `filtre-a-huile`, pg_id 7, famille Filtres.
- R1 : `/pieces/filtre-a-huile-7.html`, H1 « Filtre à huile compatible avec votre véhicule ».
- R3 : `/blog-pieces-auto/conseils/filtre-a-huile`, H1 « Comment changer un filtre à huile ».

Pages lues le 2026-12-23 entre 21:21:37 et 21:21:41 UTC, en DEV (checkout à `12fcac982`) et en PROD
(version annoncée `0e6d0de94`) :

| Page | Code | Maquette affichée | Origine du texte | Affirmations sans preuve encore servies |
|---|---|---|---|---|
| R1 | 200 en DEV et en PROD, « index, follow » | l'actuelle, pas la version C | ancien texte, pas la fiche WIKI | intervalle en kilomètres, type « centrifuge », exemple de modèle |
| R3 | 200 en DEV et en PROD, « index, follow » | l'actuelle, pas R3-13 | ancien texte : aucun marqueur de projection dans l'API du guide (DEV, 21:22:15 UTC) | « à chaque vidange », intervalles en kilomètres, extrait commercial WIX en anglais |

En PROD, la R3 signe encore ses sections « Équipe technique AutoMecanik » ; en DEV cette mention a
disparu (#2443). Une page R3 vient entière de la fiche ou entière de l'ancien texte (question 82) :
rien de la fiche n'est donc affiché aujourd'hui.

## 2. Où se trouve l'existant (relevé du 2026-12-23)

### WIKI et RAW

| Pièce | Emplacement | Version | État |
|---|---|---|---|
| Fiche admise | `ak125/automecanik-wiki`, `wiki/gamme/filtre-a-huile.md` | `a478334` (2026-10-01), inchangée sur `main` à `e512d57` | promue le 2026-09-30 |
| **Fiche à jour, texte de R1 et de R3** | PR WIKI #190 | tête `dba03254344be0da86ece550d2a094daa713f463` | brouillon ; à fusionner après #189 ; relecture de sens pas faite |
| Champs de la page conseil, pour toutes les gammes | PR WIKI #189 | tête `2a796f22b9673adef986fb3cda0c5c23a9679b69` | brouillon |
| Version précédente de la fiche | PR WIKI #154 | tête `522ab04aee9d182f660880cec0ab1a56f8595b5b` | brouillon, remplacée par #190 |
| Première révision (mandat HE) | PR WIKI #145 | tête `9995c6620fe582d1c09e136a02c1931fee317caf` | brouillon, en conflit, dépassée |
| Proposition recalée sur neuf sources actives | PR WIKI #150 | fusion `c2fe640f12` (2026-12-22) | fusionnée ; proposition, la fiche admise n'a pas changé |
| Sources : inscription, activation, lecture du catalogue | PR WIKI #147, #149, #144 | fusions `624f07c293`, `df87e7c8ae`, `746c3f087c` (2026-12-19) | fusionnées |
| Règles de promotion (P54) | PR WIKI #151, #153 | fusions `70df34dfa6`, `e512d57ee3` (2026-12-22) | fusionnées |
| Sources des blocs R3 sans source | PR WIKI #191 | tête `7df5b23d` | brouillon, 27 entrées de catalogue ; remplacée par WIKI #193 |
| Captures de ces 27 pages | PR RAW #101 | tête `5527d95b052e59419c578c20becf933ca3a0c668` | brouillon ; remplacée par RAW #103 |
| Captures Filtres et Freinage | PR RAW #99 | tête `44918558bd29ecb5f9caa2ffd0ccbe78b5f29ca7` | brouillon ; remplacée par RAW #103 |
| Preuves et captures déjà dans RAW | `sources/web-research/filtre-a-huile/` (5 fichiers), `sources/auto-captures/filtre-a-huile/` (14 fichiers) | RAW `main` à `b792e22` (2026-12-14) | dans RAW |
| Mots-clés | `07-mots-cles.md` | | |

### Sources réunies

| Pièce | Emplacement | Version | État |
|---|---|---|---|
| Captures des gammes Ads | PR RAW #103 | tête `3e56f87ad30ef836f7bf50106e11c134dcc17a99` | brouillon ; réunit #99, #100, #101 et #102, qu'elle remplace |
| Catalogue de ces sources | PR WIKI #193 | tête `657fec1b99f030bb436dee734f11b290d38102b1` | brouillon ; réunit #187, #188, #191 et la part catalogue de #192 |

Les deux fusions sont acceptées par Marwane (question 105, remis par le fil du contenu, non revérifié). Aucune de ces sources n'est encore
active. Les PR remplacées ne sont citées plus haut que pour l'historique ; elles restent ouvertes, à fermer par Marwane.

### Relectures de sens indépendantes

| PR WIKI | Fiche relue | Verdict |
|---|---|---|
| #152 | version antérieure à #190 | échec (FAIL) |
| #155 | #154 à `decb81c5e6` | échec (FAIL) |
| #163 | #154 à `5fdb1e453e` | échec (FAIL) |
| #177 | #154 à `1d0075ad51` | exécution en erreur (ERROR) : rien n'a été relu |
| #185 | #154 à `1d0075ad51`, relance de #177 | échec (FAIL) |

Toutes portent sur des versions antérieures. **La PR WIKI #190 n'a encore aucune relecture.**

### Travail plus ancien, déjà sur `main`

| Pièce | Version | Ce qui sert |
|---|---|---|
| [`docs/audits/editorial-filtre-huile-20261030/PROMPTS.md`](../../../docs/audits/editorial-filtre-huile-20261030/PROMPTS.md) | `9d1d822078` (2026-10-31) | prompts d'images de l'audit éditorial |
| [`docs/audits/editorial-filtre-huile-20261030/MEDIA.md`](../../../docs/audits/editorial-filtre-huile-20261030/MEDIA.md) | `9d1d822078` (2026-10-31) | images et vidéo prévues |
| [`audit/content/raw-evidence/filtre-a-huile.raw-evidence.json`](../../../audit/content/raw-evidence/filtre-a-huile.raw-evidence.json) | `cba1510ac3` (2026-06-13) | relevé des preuves RAW par bloc |
| [`audit/content/raw-evidence/diagnostic/filtre-a-huile.raw-evidence.json`](../../../audit/content/raw-evidence/diagnostic/filtre-a-huile.raw-evidence.json) | sur `main` | même relevé, pour le diagnostic |

### En base

Lecture du 2026-12-23, 22:23 UTC, remis par le fil du contenu, non revérifié : plans de mots-clés R1 et R3 au statut « validated »
(mars et avril 2026), guide d'achat R1 et douze sections conseil R3, qui sont l'ancien texte ; aucune vidéo
produite pour cette gamme. Ces éléments existent ; leurs valeurs ne sont pas recopiées ici.

### Têtes des PR, relevées le 2026-12-23 à 22:51 UTC

| PR | Tête | État |
|---|---|---|
| #2407, règle des images | `29538e480b5a2cbbba8031f4c1e51b7ca1a1eb06` | brouillon, en conflit avec `main` |
| #2432, la R1 lit la fiche | `d253314cbdc75903d1972362283a7f3bce8d159a` | brouillon, réglage éteint |
| #2210, page R1 | `aad36f2d5cf738354f46c014bf4f8cb5fc0ca59d` | brouillon, en conflit avec `main` |
| #2417, page R3 | `dd3bfff4e044e5e846018a1a9ac9a9b2fddee375` | brouillon, en conflit avec `main` |
| WIKI #190, fiche filtre à huile | `dba03254344be0da86ece550d2a094daa713f463` | brouillon |

### Ce dépôt

| Pièce | Rôle | Version | État |
|---|---|---|---|
| PR #2210 | page R1, maquette version C | tête `aad36f2d5cf738354f46c014bf4f8cb5fc0ca59d` | brouillon, en conflit avec `main` |
| PR #2432 | la R1 lit la fiche WIKI | tête `d253314cbdc75903d1972362283a7f3bce8d159a` | brouillon, éteinte par défaut |
| PR #2417 | page R3 | tête `dd3bfff4e044e5e846018a1a9ac9a9b2fddee375` | brouillon, en conflit avec `main` ; plus ancienne que R3-13 |
| PR #2078 | FAQ de la R3 en paires, jusqu'au balisage | tête `c542d9f6a87dcf6a18c10e1274c93be8abaea20a` | brouillon |
| PR #2407 | images : règles, contrôle et prompts | tête `29538e480b5a2cbbba8031f4c1e51b7ca1a1eb06` | brouillon, en conflit avec `main` |
| PR #2211 | revue experte de la maquette R1 | tête `544bc3ae354480a5eca8f16d1d2c2c408af41947` | brouillon |
| PR #2201 | carte des requêtes, citée par `01-questions.md` | tête `2d8ed028c736dc3aee4fdeb754a5baaf1af15345` | brouillon |
| PR #2403 | contrôle hors ligne des audits de gamme | tête `d4e3c2fa7417f724858dbe6d176e5d3011dc5944` | brouillon |
| PR #1938, #1940, #1944 | brief commun, déclinaisons sociales et médias, lot de publication | têtes `1b235251b2`, `9460d0531d`, `60b8a86b09` | brouillons |
| Dossier éditorial du 30 oct. 2026 | `docs/audits/editorial-filtre-huile-20261030/` | `9d1d82207887b80ae8ef56291399ee6ed04b7681` | sur `main`, laissé en place et cité |

### Sur DEV (cité, non copié)

| Pièce | Empreinte | Ce qui sert |
|---|---|---|
| Ancien texte R3 du mandat HE, `04-r3-final.md` (2026-12-18) | `8669430278f2f87caacd260baf23b097060c04aec0cf5b4b753a483a5b2e5c0d` | rédaction précédant la fiche #190 ; à relire, pas à publier |
| Maquette R3-13 | `5fdcfcab1d68b83bd387d47996b668ddd3f2f751e3c9030b1b44a20a181c0ca6` | maquette validée (`10-maquettes.md`) |
| Dossiers des mandats HE, DS, JN et lot MEDIAS-R1-R3 | empreintes d'arbre du 2026-12-19, dans l'historique de ce fichier | travaux bruts des PR ci-dessus |

### Archive privée du Space

Export du 10 décembre 2026, pages 022, 028, 035, 050, 060, 062 et 063, citées sans extrait. Le numéro d'une
page change d'un export à l'autre : la chercher par son titre.

## 3. Relevé du 2026-12-11 (mandat HE), repris

| Élément | Chemin / état | Ce qui sert |
|---|---|---|
| Dossier du 06 demandé (dossier de reprise FH-004, sur DEV) | dossier de reprise de code ; table des 26 questions : dans l'export privé du Space du 10 décembre 2026, page « Recherche et preuves » (050) ; comparée à la fiche dans `01-questions.md` | rien de rédactionnel |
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
| `01-questions.md` | `25ce569196fe494aceca3dbf5a19f8fbea82effe958977dc214e361a497a47e6` | versé retouché le 2026-12-19, puis réécrit le 2026-12-20 : tri par intention, sans expression ni chiffre recopiés ; seule la rubrique « Schémas relevés » vient encore de la source |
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

## 5. Reprise

| Page | Prêt | Manque |
|---|---|---|
| R1 | maquette C validée ; texte dans la fiche #190 ; lecture de la fiche (#2432) | relecture indépendante de #190 ; prix à lire dans le catalogue ; mise à jour de #2210 ; images à poser (`08-medias.md`). Règle de reprise décidée : les sujets (question 95, `04-contenu-relu.md`) |
| R3 | maquette R3-13 validée ; texte des 11 blocs dans #190 | sources à activer (RAW #103, WIKI #193) ; relecture de sens de #190 ; avis du 11 sur les précautions ; fusion de #189 puis #190 ; #2417 à remettre au niveau de R3-13 ; images à poser |

Suivi : ligne `filtre-a-huile` de `docs/gammes/SUIVI.md`.
