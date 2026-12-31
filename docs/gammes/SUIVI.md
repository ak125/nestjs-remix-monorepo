# Suivi des gammes

Relevé du 2026-12-19 (mandat JT). Complément du 2026-12-22 (mandat KW) : colonne « famille », ordre
des lignes, slugs manquants, deux gammes dont le CSV Ads est reçu sans être versé dans RAW. Les autres
cases gardent leur source et leur date. Complément du 2026-12-23 (mandat MB) : questions et
pages servies relevées le 2026-12-20, couverture au-delà des 33 gammes, lignes des trois filtres.
Règles : [README.md](README.md).

Lecture des cases :

- Chaque case remplie porte sa source et sa date. « inconnu » veut dire non relevé à cette date :
  ni oui, ni non. Rien n'est déduit.
- RAW : dépôt privé `ak125/automecanik-raw`, lu à `b792e22`, 2026-12-14. WIKI : dépôt `ak125/automecanik-wiki`,
  lu à `8a06e09`, 2026-12-09. Un numéro de PR sans autre mention désigne ce dépôt. Les commits cités pour RAW et
  le WIKI sont ceux du dernier changement du fichier ou du dossier. Relecture du 2026-12-22 : RAW
  `origin/main` est toujours à `b792e22` ; le WIKI est à `70df34d` et `wiki/gamme/` n'a pas changé
  depuis `8a06e09`.
- Les exports de RAW ne se lisent pas comme des mesures (P53) : aucun chiffre n'en est recopié ici.
- V-Level : « inconnu » partout. La valeur servie n'a pas été lue (lecture de la base soumise à
  l'accord de Marwane, décision 224) et l'import gouverné des mots-clés n'est pas câblé (#2363, en
  brouillon).
- pg_id : relevé dans RAW (`sources/seo-keywords/expressions/<pg_id>/`, champ `entrees` de la
  dernière collecte, ou manifeste du CSV sous `sources/seo-keywords/gammes/<pg_id>/`). Slug : celui
  de l'URL `/pieces/<slug>-<pg_id>.html` quand le dépôt le porte (à `584f61a54`) ; sinon le libellé
  de RAW. Les sept slugs absents du dépôt (pg_id 73, 407, 685, 806, 1067, 1123, 3859) et ceux des
  pg_id 273 et 285 sont ceux de la page servie en DEV le 2026-12-22 (HTTP 200, commit servi
  `24c5d8ada`).
- Famille : nom de la famille du catalogue, relevé le 2026-12-22 sur l'API du catalogue servie en
  DEV (`24c5d8ada`). Le relevé du catalogue du 22 déc. 2026 cité par le mandat KW n'était pas lisible
  depuis la session : la colonne et l'ordre sont à confronter à ce relevé.
- Questions : états repris le 2026-12-20 du fichier de couverture du mandat HE (sur DEV, SHA-256
  `d50725d025127468d63ea90ee70a2c3b21c615775e69ce8f84602ad2146368b6`), sans ses compteurs. Une collecte
  vide ne prouve pas l'absence de questions. Le bloc « à vérifier » est posé par règle lexicale :
  seules les gammes dont la case renvoie à un fichier `01` ont un tri relu par intention.
- Pages servies : pg_id 7, 8 et 9 lus en DEV et en PROD le 2026-12-23. Les autres : DEV seulement
  (`ccc3551aec`), le 2026-12-20 entre 13:00 et 13:02 UTC. « non depuis la fiche WIKI » : la page
  répond, avec l'ancien texte.

## R0 — accueil (hors file des gammes)

| page | règles et contrat | maquette validée | servie en DEV | vidéo | réseaux | mesure Google | statut |
|---|---|---|---|---|---|---|---|
| [R0 accueil](../pages/r0-accueil/README.md) | règles R0 fusionnées (#2336, `3e8491b`, 2026-12-12) ; contrat de maquette amendé du 2026-12-12, sur DEV (mandat JE) | inconnu | inconnu | prototype muet de 17 s, « ni validé, ni publiable » (rapport du mandat JE, 2026-12-13) | inconnu | inconnu | commune à toutes les gammes |

## Gammes de la boucle

33 gammes. 31 ont au moins un CSV Ads de gamme dans RAW (décision 46). Les deux autres (pg_id 285
et 273) ont un CSV reçu le 2026-12-20 qui n'est pas encore versé dans RAW : leur ligne le dit.

| famille | gamme | pg_id | mots-clés (Ads, suggestions, V-Level) | questions | preuves RAW | fiche WIKI promue | maquette R3 validée | R3 servie | maquette R1 validée | R1 servie | vidéo | réseaux | mesure Google | statut |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Filtres | [filtre-a-huile](filtre-a-huile/00-existant.md) | 7 | Ads : 1 CSV (`d108093`, 2026-11-23) · suggestions : 5 collectes et 4 CSV d'expressions (`65647eb`, 2026-11-23) · V-Level : inconnu · détail : [07-mots-cles.md](filtre-a-huile/07-mots-cles.md) | triées par intention ([01](filtre-a-huile/01-questions.md)) | web-research : 5 fichiers (`4812e6e`, 2026-12-13) · auto-captures : 14 fichiers (`4812e6e`, 2026-12-13) · captures : RAW #103 (brouillon ; réunit #99 à #102), catalogue PR WIKI #193 (brouillon) | oui, 2026-09-30 (`a478334`) ; mise à jour en brouillon : PR WIKI #190, champs PR WIKI #189 | oui : R3-13 (2026-12-20) ; PR #2417 | non : page en 200 en DEV et en PROD, ancien texte, maquette R3-13 non affichée (2026-12-23, 21:21 UTC) | oui : version C (2026-12-20) ; PR #2210, PR #2432 (lecture de la fiche) | non : page en 200 en DEV et en PROD, ancien texte, maquette C non affichée (2026-12-23, 21:21 UTC) | aucune publiée (corps de #2407, 2026-12-19 ; [08-medias.md](filtre-a-huile/08-medias.md)) | propositions, rien de publié (corps de #1940, 2026-12-19 ; [09-reseaux.md](filtre-a-huile/09-reseaux.md)) | inconnu | **en cours** ; manque : sources activées, relecture indépendante de la PR WIKI #190, puis fusion de #189 et #190 (WIKI), maquettes et photos posées |
| Filtres | [filtre-a-air](filtre-a-air/00-existant.md) | 8 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | rangées par intention ([01](filtre-a-air/01-questions.md)) | web-research : aucun dossier à ce nom · auto-captures : 8 fichiers (`37aac3a`, 2026-11-15) · captures : RAW #103 (brouillon ; réunit #99 à #102), catalogue PR WIKI #193 (brouillon) | oui, 2026-06-13 (`a478334`) ; mise à jour en brouillon : PR WIKI #156, puis PR WIKI #192 qui la remplacera | oui : R3-13 (2026-12-20) ; modèle : filtre à huile | non : page en 200 en DEV et en PROD, ancien texte, maquette R3-13 non affichée (2026-12-23, 21:21 UTC) | oui : version C (2026-12-20) ; modèle : filtre à huile | non : page en 200 en DEV et en PROD, ancien texte, maquette C non affichée (2026-12-23, 21:21 UTC) | photos gardées, non mises en ligne (2026-12-23 ; [08-medias.md](filtre-a-air/08-medias.md) · tri vidéo 30/12, texte conservé) | rien de préparé ([09-reseaux.md](filtre-a-air/09-reseaux.md)) | inconnu | **en cours** ; manque : sources de la PR WIKI #192 activées, avis du 11, relecture de sens |
| Filtres | [filtre-a-carburant](filtre-a-carburant/00-existant.md) | 9 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | rangées par intention ([01](filtre-a-carburant/01-questions.md)) | web-research : 3 fichiers (`94d3a48`, 2026-06-12) · auto-captures : 5 fichiers (`37aac3a`, 2026-11-15) · captures : RAW #103 (brouillon ; réunit #99 à #102), catalogue PR WIKI #193 (brouillon) ; RAW #105 (brouillon, à part) | oui, 2026-06-13 (`a478334`) ; mise à jour en brouillon : PR WIKI #158, puis PR WIKI #194 qui la remplacera | oui : R3-13 (2026-12-20) ; modèle : filtre à huile | non : page en 200 en DEV et en PROD, ancien texte, maquette R3-13 non affichée (2026-12-23, 21:21 UTC) | oui : version C (2026-12-20) ; modèle : filtre à huile | non : page en 200 en DEV et en PROD, ancien texte, maquette C non affichée (2026-12-23, 21:21 UTC) | photos gardées, non mises en ligne (2026-12-23 ; [08-medias.md](filtre-a-carburant/08-medias.md) · tri vidéo 30/12, texte conservé) | rien de préparé ([09-reseaux.md](filtre-a-carburant/09-reseaux.md)) | inconnu | **en cours** ; manque : sources de la PR WIKI #194 activées, avis du 11, relecture de sens |
| Filtres | `filtre-d-habitacle` | 424 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | Suggest · R1 → sélecteur · R3 à vérifier S1, S2, S4_DEPOSE, S4_REPOSE, S6, S8 | web-research : 3 fichiers (`94d3a48`, 2026-06-12) · auto-captures : 5 fichiers (`37aac3a`, 2026-11-15) | oui : promue le 2026-06-13 (`wiki/gamme/filtre-d-habitacle.md`, `a478334`) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Filtres | `filtre-de-boite-auto` | 416 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | Suggest · R3 à vérifier S2, S8 | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Freinage | `plaquette-de-frein` | 402 | Ads : 1 CSV (`9b7e6bc`, 2026-12-12) · suggestions : aucune collecte dans RAW (`b792e22`, 2026-12-14) · V-Level : inconnu | Amorce validée · Suggest en attente de sortie FR · PAA et associées non collectées | web-research : aucun dossier à ce nom · auto-captures : 10 fichiers (`37aac3a`, 2026-11-15) | oui : promue le 2026-10-21 (`wiki/gamme/plaquette-de-frein.md`, `35d057b`) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | rendu local attesté (`workspaces/marketing/fafa-media-factory/manifests/renders/fafa-plaquettes-frein-001.json`, `5c7c3f9`, 2026-10-19) ; publication : inconnu | inconnu | inconnu | en attente |
| Freinage | `disque-de-frein` | 82 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | triées par intention ([01](disque-de-frein/01-questions.md)) ; questions d'origine sur DEV, sha256 `1d847ff729fa…` (2026-12-11) | web-research : 3 fichiers (`4b0be80`, 2026-12-13) · auto-captures : 7 fichiers (`d30be0b`, 2026-12-08) | non : proposition seule (`proposals/disque-de-frein.md`, `92a6930`, 2026-12-08 ; PR WIKI #157 en brouillon, 2026-12-23) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté ; S2 et S8 sans preuve ([01-questions.md](disque-de-frein/01-questions.md), §3) | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Freinage | `etrier-de-frein` | 78 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | Suggest · R3 à vérifier S1, S2, S2_DIAG, S4_DEPOSE, S4_REPOSE, S6, S8 | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Freinage | `temoin-d-usure` | 407 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | Suggest · R3 à vérifier S1 | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Freinage | `machoires-de-frein` | 70 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | Suggest · R3 à vérifier S2, S2_DIAG, S4_DEPOSE, S4_REPOSE, S6, S8 | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Freinage | `cylindre-de-roue` | 277 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | Suggest · R3 à vérifier S1, S2, S2_DIAG, S4_DEPOSE, S4_REPOSE, S6, S8 | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Freinage | `interrupteur-des-feux-de-freins` | 806 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | Suggest · R1 → sélecteur · R3 à vérifier S4_DEPOSE, S4_REPOSE, S6, S8 | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Freinage | `capteur-abs` | 412 | Ads : 1 CSV (`9b7e6bc`, 2026-12-12) · suggestions : aucune collecte dans RAW (`b792e22`, 2026-12-14) · V-Level : inconnu | Amorce validée · Suggest en attente de sortie FR · PAA et associées non collectées | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Freinage | `flexible-de-frein` | 83 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | Suggest · R1 → sélecteur · R3 à vérifier S1, S2, S4_DEPOSE, S4_REPOSE, S6, S8 | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Freinage | `cable-de-frein-a-main` | 124 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | Suggest · R1 → sélecteur · R3 à vérifier S4_DEPOSE, S4_REPOSE, S6 | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Freinage | `tambour-de-frein` | 123 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | Suggest · R3 à vérifier S2, S2_DIAG, S4_DEPOSE, S4_REPOSE, S6, S8 | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Freinage | `maitre-cylindre-de-frein` | 258 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | dossier du mandat HE sur DEV, `01-questions.md`, sha256 `d2f79846249d…` (2026-12-19) | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Freinage | `repartiteur-de-frein` | 73 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | Suggest · R1 → sélecteur | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non : 404 (GET DEV, 2026-12-20) ; aucune page n'est créée depuis ce constat | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Freinage | `pompe-a-vide-de-freinage` | 387 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | Suggest | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non : 404 (GET DEV, 2026-12-20) ; aucune page n'est créée depuis ce constat | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Courroie, galet, poulie et chaîne | `courroie-d-accessoire` | 10 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | Suggest · R1 → sélecteur · R3 à vérifier S1, S2, S2_DIAG, S4_DEPOSE, S4_REPOSE, S6, S8 | web-research : aucun dossier à ce nom · auto-captures : 1 fichier (`e86618f`, 2026-10-21) | non : proposition seule (`proposals/courroie-d-accessoire.md`, `044b2ce`, 2026-10-21) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Courroie, galet, poulie et chaîne | `galet-tendeur-de-courroie-d-accessoire` | 310 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | Suggest · R1 → sélecteur · R3 à vérifier S4_DEPOSE, S4_REPOSE, S6 | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Courroie, galet, poulie et chaîne | `kit-de-distribution` | 307 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | Suggest · R1 → sélecteur · R3 à vérifier S1, S2, S4_DEPOSE, S4_REPOSE, S6, S8 | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Courroie, galet, poulie et chaîne | `courroie-de-distribution` | 306 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | Suggest · R1 → sélecteur · R3 à vérifier S1, S2, S2_DIAG, S4_DEPOSE, S4_REPOSE, S6, S8 | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Courroie, galet, poulie et chaîne | `poulie-d-alternateur` | 1108 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | Suggest | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non : 404 (GET DEV, 2026-12-20) ; aucune page n'est créée depuis ce constat | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Courroie, galet, poulie et chaîne | `poulie-d-arbre-a-came` | 1067 | Ads : 1 CSV (`9b7e6bc`, 2026-12-12) · suggestions : aucune collecte dans RAW (`b792e22`, 2026-12-14) · V-Level : inconnu | Amorce validée · Suggest en attente de sortie FR · PAA et associées non collectées | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Courroie, galet, poulie et chaîne | `chaine-de-distribution` | 1123 | Ads : 2 CSV (`2a18bf3`, 2026-11-23 ; `9b7e6bc`, 2026-12-12) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | Suggest · R1 → sélecteur | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non : 404 (GET DEV, 2026-12-20) ; aucune page n'est créée depuis ce constat | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Préchauffage et allumage | `bougie-de-prechauffage` | 243 | Ads : 1 CSV (`9b7e6bc`, 2026-12-12) · suggestions : aucune collecte dans RAW (`b792e22`, 2026-12-14) · V-Level : inconnu | Amorce validée · Suggest en attente de sortie FR · PAA et associées non collectées | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Préchauffage et allumage | `bougie-d-allumage` | 686 | Ads : 1 CSV (`9b7e6bc`, 2026-12-12) · suggestions : aucune collecte dans RAW (`b792e22`, 2026-12-14) · V-Level : inconnu | Amorce validée · Suggest en attente de sortie FR · PAA et associées non collectées | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Préchauffage et allumage | `faisceau-d-allumage` | 685 | Ads : 1 CSV (`9b7e6bc`, 2026-12-12) · suggestions : aucune collecte dans RAW (`b792e22`, 2026-12-14) · V-Level : inconnu | Amorce validée · Suggest en attente de sortie FR · PAA et associées non collectées | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Préchauffage et allumage | `bobine-d-allumage` | 689 | Ads : 1 CSV (`9b7e6bc`, 2026-12-12) · suggestions : aucune collecte dans RAW (`b792e22`, 2026-12-14) · V-Level : inconnu | Amorce validée · Suggest en attente de sortie FR · PAA et associées non collectées | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |
| Direction et liaison au sol | `barre-de-direction` | 285 | Ads : 1 CSV reçu le 2026-12-20, pas encore versé dans RAW (absent de `b792e22`, relu le 2026-12-22 ; voir « CSV reçus, pas encore versés dans RAW ») · suggestions : aucune collecte dans RAW (`b792e22`, 2026-12-14) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `70df34d`, 2026-12-22) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente du versement dans RAW |
| Direction et liaison au sol | `bras-de-suspension` | 273 | Ads : 1 CSV reçu le 2026-12-20, pas encore versé dans RAW (absent de `b792e22`, relu le 2026-12-22 ; voir « CSV reçus, pas encore versés dans RAW ») · suggestions : aucune collecte dans RAW (`b792e22`, 2026-12-14) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `70df34d`, 2026-12-22) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente du versement dans RAW |
| inconnue : aucune famille servie pour ce pg_id (API du catalogue en DEV, 2026-12-22) | `kit-de-freins-arriere` | 3859 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | Suggest · R1 → sélecteur · R3 à vérifier S4_DEPOSE, S4_REPOSE, S6 | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | DEV : non depuis la fiche WIKI : page en 200 (GET DEV, 2026-12-20), corps du chemin non projeté | inconnu | DEV : page en 200 (GET DEV, 2026-12-20) ; origine du texte non relevée | inconnu | inconnu | inconnu | en attente |

Notes :

- Ordre : famille par famille, gamme par gamme (décision de Marwane du 22 déc. 2026). Les familles
  et les gammes de chaque famille sont rangées comme l'API du catalogue les sert en DEV
  (2026-12-22, `24c5d8ada`). Aucun classement par V-Level ou par volume n'est calculé (P53).
- pg_id 3859 (`kit-de-freins-arriere`) : l'API du catalogue en DEV ne sert aucune famille pour ce
  pg_id. La ligne est placée en fin de tableau ; sa famille est à lire dans le relevé du catalogue.
- Empreintes complètes des questions tenues sur DEV : disque-de-frein
  `1d847ff729fa5da695216d087fbb372ceeda5a89e4099031241db15cc587cbc6` ; maitre-cylindre-de-frein
  `d2f79846249da97e4cad31bd5d3007064669c7e0898fe157fbf67631af5b3d06`.
- « preuves RAW » : constat par nom de dossier sous `sources/web-research/` et
  `sources/auto-captures/` ; une capture rangée sous un autre nom n'y apparaît pas.
- Noms qui diffèrent entre le CSV de RAW et le site : pg_id 416 (`filtre-de-boite-automatique`
  dans RAW, `filtre-de-boite-auto` sur le site), 424 (`filtre-habitacle`, `filtre-d-habitacle`),
  407 (`temoin-usure-plaquette-de-frein`, `temoin-d-usure`) et 806 (`contacteur-de-feux-stop`,
  `interrupteur-des-feux-de-freins`).

## Couverture au-delà de la boucle

Sources du 2026-12-20, sur DEV, citées et non copiées : fichier de couverture et rapport du mandat
HE (SHA-256 `d50725d025127468d63ea90ee70a2c3b21c615775e69ce8f84602ad2146368b6` et
`446953db32f9e89a07a35e511b39a9843b7d3a7dd44566fbf9487422b2c0a90b`) ; fichier d'observations et
rapport du même mandat (SHA-256 `1b5505f10c608aa0a45d044f6351d486786cc2e833cb22cdc4c7455959e35378` et
`3118d31bd8d7c210911f4800d0ca25b0b1cbb1057259ea040e4e13f4ae59dcaf`) ; relevés du pilotage, pages et
blocs (SHA-256 `e9c17346ec599753c029c726d3cfb3a8e491664053ceaf28c74092bc4ef4c467` et
`def7ec19c982b19cf38ee73f0d1986b32c384bfd57e5dfbd4bfe9630d88d9d78`).

Trois précautions de lecture :

- **Plafond de la liste.** La liste des gammes de l'API rend ses mille premières lignes et ignore
  la pagination. Tout compte tiré de cette liste porte sur ces lignes seulement : les gammes
  au-delà ne sont pas vues, et le nombre total de gammes publiées n'est pas établi (il demande une
  lecture de la base, soumise à l'accord de Marwane).
- **Le niveau ne prouve pas la publication.** Le niveau du catalogue est un attribut de la ligne,
  pas un constat de page. Deux gammes de niveau 5 (pg_id 261, 262) ont une R1 qui répond 410 ; une
  gamme de niveau 4 (1621) a une R1 en 200 marquée « noindex » ; une gamme de niveau 2 (1718)
  figure au sitemap des R1, que son code réserve au niveau 1 ; repartiteur-de-frein (73, niveau 2)
  et filtre-de-boite-auto (416, niveau 1) n'y figurent pas alors que leurs R1 répondent 200. Seul le relevé de la page (code, balise robots, sitemap) dit ce qui est servi.
- **Trois gammes hors liste.** tube-d-echappement (17), silencieux (26) et servo-frein (74) sont
  absentes de la liste de l'API, mais listées par les familles et le catalogue de l'accueil : selon
  le rapport du mandat HE, la liste applique le filtre d'affichage et ces deux lectures ne
  l'appliquent pas. Leurs R1 répondent 200 et sont indexables (« index, follow », adresse canonique
  posée) ; la R3 de servo-frein répond 200, celles des deux autres 404. À trancher par le 07 et le
  10 : ces pages ne devraient pas être servies, ou la liste devrait les porter. Ce suivi ne tranche
  pas et ne crée aucune ligne pour elles.

| Point | État au 2026-12-20 |
|---|---|
| Nombre total de gammes publiées | non établi (plafond de la liste) |
| Lignes de niveau 1 ou 2 dans la liste plafonnée | 231 : un compte sur les lignes lues, ni un total ni une preuve de publication |
| R1 relevées par le pilotage | 237 gammes : ces 231, plus les pg_id 261, 262, 1621 (autres niveaux) et 17, 26, 74 (hors liste) |
| R1 : codes | 200 pour les 231, pour 1621 (« noindex ») et pour 17, 26, 74 ; 410 pour 261 et 262 |
| R3 : codes | parmi les 231 : 84 en 200, 147 en 404 ; 404 aussi pour 261, 262, 1621, 17 et 26 ; 200 pour 74 |
| Gammes au sitemap des pages R1 | 123, dont 29 des 31 gammes de la boucle ; 122 de niveau 1 et une de niveau 2 (pg_id 1718) : écart à expliquer par le 07, comme l'absence de filtre-de-boite-auto (416, niveau 1) |
| Gammes avec un CSV Ads de gamme | 31 : la boucle |
| Gammes dont la saisie est relevée | 24, toutes dans la boucle |
| Gammes dont « Autres questions » est observée | 1 : filtre-a-huile ; 23 collectes vides à reprendre |
| Fiches WIKI promues | 5 : pg_id 7, 8, 9, 402, 424 |
| Propositions WIKI sans fiche promue | 5 : pg_id 10, 82, 247, 316, 1145 (les trois dernières hors boucle) |
| Décision de tri par observation | 24 gammes : celles dont la saisie est relevée (colonne « questions ») |
| Questions triées par intention, relues | 2 : filtre-a-huile, disque-de-frein |

Les deux totaux de R3 en 404 qui circulent se rejoignent : 147 parmi les 231 lignes de niveau 1
ou 2, et 150 en y ajoutant les pg_id 261, 262 et 1621.

Où lire l'état d'une gamme, dans la boucle ou hors d'elle (preuves sur DEV, empreintes ci-dessus) :

| Question | Preuve | Portée |
|---|---|---|
| Identité, niveau, familles, sitemap, CSV Ads, état des collectes, fiche ou proposition WIKI | fichier de couverture du mandat HE | une ligne par gamme lue dans la liste plafonnée, plus les trois gammes hors liste |
| Décision de tri, motif et appui, par observation | fichier d'observations du mandat HE | les 24 gammes dont la saisie est relevée |
| Codes R1 et R3, balise robots, blocs présents | relevés du pilotage | les 237 gammes ci-dessus |

Une gamme sans export Ads reste à distinguer d'une collecte vide ou d'une exclusion. Les gammes hors
boucle suivent la même règle : famille par famille, gamme par gamme.

## Liste des CSV Ads de gamme et commande

Commande, dans un checkout de RAW à `b792e22`, 2026-12-14 (rejouée le 2026-12-22 après
`git fetch` : même tête, même résultat) :

```bash
git ls-tree -r --name-only origin/main sources/seo-keywords/ \
  | grep -i '\.csv$' \
  | grep -v '^sources/seo-keywords/expressions/' \
  | grep -v '/vehicule-'
```

Résultat : 32 CSV pour 31 gammes (pg_id 1123 a deux CSV). Les CSV
d'expressions (`expressions/`) et les 3 CSV véhicule (`vehicule-*`) sont exclus. Chemins relatifs
à `sources/seo-keywords/`.

| pg_id | libellé RAW | CSV | commit | date |
|---|---|---|---|---|
| 7 | Filtre à huile | `filtre-a-huile - Keyword Stats 2026-11-23 at 13_13_54.csv` | `d108093` | 2026-11-23 |
| 82 | Disque de frein | `disque-de-frein - Keyword Stats 2026-02-09 at 22_30_50.csv` | `2a18bf3` | 2026-11-23 |
| 8 | Filtre à air | `filtre-a-air - Keyword Stats 2026-04-21 at 17_33_13.csv` | `2a18bf3` | 2026-11-23 |
| 9 | Filtre à carburant | `filtre-a-carburant - Keyword Stats 2026-04-22 at 15_00_08.csv` | `2a18bf3` | 2026-11-23 |
| 424 | Filtre d'habitacle | `filtre-habitacle - Keyword Stats 2026-04-22 at 15_40_18.csv` | `2a18bf3` | 2026-11-23 |
| 10 | Courroie d'accessoire | `courroie-d-accessoire - Keyword Stats 2026-05-20 at 19_52_00.csv` | `2a18bf3` | 2026-11-23 |
| 70 | Mâchoires de frein | `machoires-de-frein - Keyword Stats 2026-04-22 at 16_47_51.csv` | `2a18bf3` | 2026-11-23 |
| 73 | Répartiteur de frein | `repartiteur-de-frein - Keyword Stats 2026-04-24 at 17_02_03.csv` | `2a18bf3` | 2026-11-23 |
| 78 | Étrier de frein | `etrier-de-frein - Keyword Stats 2026-04-22 at 16_31_56.csv` | `2a18bf3` | 2026-11-23 |
| 83 | Flexible de frein | `flexible-de-frein - Keyword Stats 2026-04-23 at 12_25_07.csv` | `2a18bf3` | 2026-11-23 |
| 123 | Tambour de frein | `tambour-de-frein - Keyword Stats 2026-04-23 at 12_53_01.csv` | `2a18bf3` | 2026-11-23 |
| 124 | Câble de frein à main | `cable-de-frein-a-main - Keyword Stats 2026-04-23 at 13_40_13.csv` | `2a18bf3` | 2026-11-23 |
| 243 | Bougie de préchauffage | `gammes/243/20261205T214258Z-google-ads-keyword-planner.csv` | `9b7e6bc` | 2026-12-12 |
| 258 | Maître cylindre de frein | `maitre-cylindre-de-frein - Keyword Stats 2026-04-23 at 16_53_56.csv` | `2a18bf3` | 2026-11-23 |
| 277 | Cylindre de roue | `cylindre-de-roue - Keyword Stats 2026-04-22 at 16_58_45.csv` | `2a18bf3` | 2026-11-23 |
| 306 | Courroie de distribution | `courroie-de-distribution - Keyword Stats 2026-06-18 at 18_50_49.csv` | `2a18bf3` | 2026-11-23 |
| 307 | Kit de distribution | `kit-de-distribution - Keyword Stats 2026-06-18 at 18_54_10.csv` | `2a18bf3` | 2026-11-23 |
| 310 | Galet tendeur de courroie d'accessoire | `galet-tendeur-de-courroie-d-accessoire - Keyword Stats 2026-06-18 at 19_01_02.csv` | `2a18bf3` | 2026-11-23 |
| 387 | Pompe à vide de freinage | `pompe-a-vide-de-freinage - Keyword Stats 2026-04-23 at 18_20_27.csv` | `2a18bf3` | 2026-11-23 |
| 402 | Plaquette de frein | `gammes/402/20261205T135143Z-google-ads-keyword-planner.csv` | `9b7e6bc` | 2026-12-12 |
| 407 | Témoin d'usure | `temoin-usure-plaquette-de-frein - Keyword Stats 2026-04-22 at 16_43_18.csv` | `2a18bf3` | 2026-11-23 |
| 412 | Capteur ABS | `gammes/412/20261205T184500Z-google-ads-keyword-planner.csv` | `9b7e6bc` | 2026-12-12 |
| 416 | Filtre de boîte auto | `filtre-de-boite-automatique - Keyword Stats 2026-04-22 at 15_16_17.csv` | `2a18bf3` | 2026-11-23 |
| 685 | Faisceau d'allumage | `gammes/685/20261205T215117Z-google-ads-keyword-planner.csv` | `9b7e6bc` | 2026-12-12 |
| 686 | Bougie d'allumage | `gammes/686/20261205T214743Z-google-ads-keyword-planner.csv` | `9b7e6bc` | 2026-12-12 |
| 689 | Bobine d'allumage | `gammes/689/20261205T215752Z-google-ads-keyword-planner.csv` | `9b7e6bc` | 2026-12-12 |
| 806 | Interrupteur des feux de freins | `contacteur-de-feux-stop - Keyword Stats 2026-04-22 at 17_09_45.csv` | `2a18bf3` | 2026-11-23 |
| 1067 | Poulie d'arbre à came | `gammes/1067/20261205T212303Z-google-ads-keyword-planner.csv` | `9b7e6bc` | 2026-12-12 |
| 1108 | Poulie d'alternateur | `poulie-d-alternateur - Keyword Stats 2026-06-18 at 19_06_34.csv` | `2a18bf3` | 2026-11-23 |
| 1123 | Chaîne de distribution | `chaine-de-distribution - Keyword Stats 2026-06-18 at 19_12_45.csv` | `2a18bf3` | 2026-11-23 |
| 1123 | Chaîne de distribution | `gammes/1123/20261205T205900Z-google-ads-keyword-planner.csv` | `9b7e6bc` | 2026-12-12 |
| 3859 | Kit de freins arrière | `kit-de-freins-arriere - Keyword Stats 2026-04-24 at 17_03_44.csv` | `2a18bf3` | 2026-11-23 |

### CSV reçus, pas encore versés dans RAW

Relevé du 2026-12-22. Ces deux exports ont été envoyés par Marwane le 2026-12-20. Ils sont tenus sur
DEV dans le dossier du mandat HW et préparés dans une copie de travail locale de RAW, sans commit,
sans branche distante et sans PR : ils sont absents de `origin/main` (`b792e22`) et de toutes les
branches distantes de RAW. Tant qu'ils n'y sont pas, aucun consommateur ne peut les lire (P10).

| pg_id | libellé | fichier reçu | octets | SHA-256 |
|---|---|---|---|---|
| 285 | Barre de direction | `Keyword Stats 2026-12-20 at 23_13_56.csv` | 12 370 | `2acea84e9f116261146e81c58673a6cdd8561ec8d0582d019f8957bd7b82d396` |
| 273 | Bras de suspension | `Keyword Stats 2026-12-20 at 23_30_19.csv` | 89 634 | `179a927d49b4a3ff2b6974719cb5a102a927a7a187b5cb3aee972542b2b65b8c` |

Un fichier envoyé qui ne serait ni dans RAW ni sur DEV (resté sur un poste ou dans un fil) n'est pas
visible depuis DEV : non vérifié.
