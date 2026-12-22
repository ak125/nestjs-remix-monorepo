# Suivi des gammes

Relevé du 2026-12-19 (mandat JT). Complément du 2026-12-22 (mandat KW) : colonne « famille », ordre
des lignes, slugs manquants, deux gammes dont le CSV Ads est reçu sans être versé dans RAW. Les autres
cases gardent leur source et leur date. Règle d'avancement : [README.md](README.md).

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

## R0 — accueil (hors file des gammes)

| page | règles et contrat | maquette validée | servie en DEV | vidéo | réseaux | mesure Google | statut |
|---|---|---|---|---|---|---|---|
| [R0 accueil](../pages/r0-accueil/README.md) | règles R0 fusionnées (#2336, `3e8491b`, 2026-12-12) ; contrat de maquette amendé du 2026-12-12, sur DEV (mandat JE) | inconnu | inconnu | prototype muet de 17 s, « ni validé, ni publiable » (rapport du mandat JE, 2026-12-13) | inconnu | inconnu | commune à toutes les gammes |

## Gammes de la boucle

33 gammes. 31 ont au moins un CSV Ads de gamme dans RAW (décision 46). Les deux autres (pg_id 285
et 273) ont un CSV reçu le 2026-12-20 qui n'est pas encore versé dans RAW : leur ligne le dit.

| famille | gamme | pg_id | mots-clés (Ads, suggestions, V-Level) | questions | preuves RAW | fiche WIKI promue | maquette R3 validée | R3 servie en DEV | maquette R1 validée | R1 servie en DEV | vidéo | réseaux | mesure Google | statut |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Filtres | [filtre-a-huile](filtre-a-huile/00-existant.md) | 7 | Ads : 1 CSV (`d108093`, 2026-11-23) · suggestions : 5 collectes et 4 CSV d'expressions (`65647eb`, 2026-11-23) · V-Level : inconnu · détail : [07-mots-cles.md](filtre-a-huile/07-mots-cles.md) | [01-questions.md](filtre-a-huile/01-questions.md) (2026-12-11) | web-research : 5 fichiers (`4812e6e`, 2026-12-13) · auto-captures : 14 fichiers (`4812e6e`, 2026-12-13) | oui : promue le 2026-09-30 (`wiki/gamme/filtre-a-huile.md`, `a478334`) ; révision proposée : PR WIKI #145 en brouillon (2026-12-19) | non : aucune PR de maquette R3 (recherche du 2026-12-19) | inconnu (DEV ne répondait pas au relevé du 2026-12-11) | partielle : ordre des blocs validé le 2026-11-19, apparence non validée (#2210 à `2b81b9b` ; [10-maquettes.md](filtre-a-huile/10-maquettes.md)) | non : rendu isolé, ni intégré ni servi (corps de #2210, 2026-12-19) | aucune publiée (corps de #2407, 2026-12-19 ; [08-medias.md](filtre-a-huile/08-medias.md)) | propositions, rien de publié (corps de #1940, 2026-12-19 ; [09-reseaux.md](filtre-a-huile/09-reseaux.md)) | inconnu | **en cours** |
| Filtres | `filtre-a-air` | 8 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | web-research : aucun dossier à ce nom · auto-captures : 8 fichiers (`37aac3a`, 2026-11-15) | oui : promue le 2026-06-13 (`wiki/gamme/filtre-a-air.md`, `a478334`) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Filtres | `filtre-a-carburant` | 9 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | web-research : 3 fichiers (`94d3a48`, 2026-06-12) · auto-captures : 5 fichiers (`37aac3a`, 2026-11-15) | oui : promue le 2026-06-13 (`wiki/gamme/filtre-a-carburant.md`, `a478334`) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Filtres | `filtre-d-habitacle` | 424 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | web-research : 3 fichiers (`94d3a48`, 2026-06-12) · auto-captures : 5 fichiers (`37aac3a`, 2026-11-15) | oui : promue le 2026-06-13 (`wiki/gamme/filtre-d-habitacle.md`, `a478334`) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Filtres | `filtre-de-boite-auto` | 416 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Freinage | `plaquette-de-frein` | 402 | Ads : 1 CSV (`9b7e6bc`, 2026-12-12) · suggestions : aucune collecte dans RAW (`b792e22`, 2026-12-14) · V-Level : inconnu | inconnu | web-research : aucun dossier à ce nom · auto-captures : 10 fichiers (`37aac3a`, 2026-11-15) | oui : promue le 2026-10-21 (`wiki/gamme/plaquette-de-frein.md`, `35d057b`) | inconnu | inconnu | inconnu | inconnu | rendu local attesté (`workspaces/marketing/fafa-media-factory/manifests/renders/fafa-plaquettes-frein-001.json`, `5c7c3f9`, 2026-10-19) ; publication : inconnu | inconnu | inconnu | en attente |
| Freinage | `disque-de-frein` | 82 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | dossier du mandat HE sur DEV, `01-questions.md`, sha256 `1d847ff729fa…` (2026-12-11) | web-research : 3 fichiers (`4b0be80`, 2026-12-13) · auto-captures : 7 fichiers (`d30be0b`, 2026-12-08) | non : proposition seule (`proposals/disque-de-frein.md`, `92a6930`, 2026-12-08 ; PR WIKI #145 en brouillon, 2026-12-19) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | suivante (proposée) |
| Freinage | `etrier-de-frein` | 78 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Freinage | `temoin-d-usure` | 407 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Freinage | `machoires-de-frein` | 70 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Freinage | `cylindre-de-roue` | 277 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Freinage | `interrupteur-des-feux-de-freins` | 806 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Freinage | `capteur-abs` | 412 | Ads : 1 CSV (`9b7e6bc`, 2026-12-12) · suggestions : aucune collecte dans RAW (`b792e22`, 2026-12-14) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Freinage | `flexible-de-frein` | 83 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Freinage | `cable-de-frein-a-main` | 124 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Freinage | `tambour-de-frein` | 123 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Freinage | `maitre-cylindre-de-frein` | 258 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | dossier du mandat HE sur DEV, `01-questions.md`, sha256 `d2f79846249d…` (2026-12-19) | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Freinage | `repartiteur-de-frein` | 73 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Freinage | `pompe-a-vide-de-freinage` | 387 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Courroie, galet, poulie et chaîne | `courroie-d-accessoire` | 10 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | web-research : aucun dossier à ce nom · auto-captures : 1 fichier (`e86618f`, 2026-10-21) | non : proposition seule (`proposals/courroie-d-accessoire.md`, `044b2ce`, 2026-10-21) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Courroie, galet, poulie et chaîne | `galet-tendeur-de-courroie-d-accessoire` | 310 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Courroie, galet, poulie et chaîne | `kit-de-distribution` | 307 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Courroie, galet, poulie et chaîne | `courroie-de-distribution` | 306 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Courroie, galet, poulie et chaîne | `poulie-d-alternateur` | 1108 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Courroie, galet, poulie et chaîne | `poulie-d-arbre-a-came` | 1067 | Ads : 1 CSV (`9b7e6bc`, 2026-12-12) · suggestions : aucune collecte dans RAW (`b792e22`, 2026-12-14) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Courroie, galet, poulie et chaîne | `chaine-de-distribution` | 1123 | Ads : 2 CSV (`2a18bf3`, 2026-11-23 ; `9b7e6bc`, 2026-12-12) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Préchauffage et allumage | `bougie-de-prechauffage` | 243 | Ads : 1 CSV (`9b7e6bc`, 2026-12-12) · suggestions : aucune collecte dans RAW (`b792e22`, 2026-12-14) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Préchauffage et allumage | `bougie-d-allumage` | 686 | Ads : 1 CSV (`9b7e6bc`, 2026-12-12) · suggestions : aucune collecte dans RAW (`b792e22`, 2026-12-14) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Préchauffage et allumage | `faisceau-d-allumage` | 685 | Ads : 1 CSV (`9b7e6bc`, 2026-12-12) · suggestions : aucune collecte dans RAW (`b792e22`, 2026-12-14) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Préchauffage et allumage | `bobine-d-allumage` | 689 | Ads : 1 CSV (`9b7e6bc`, 2026-12-12) · suggestions : aucune collecte dans RAW (`b792e22`, 2026-12-14) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |
| Direction et liaison au sol | `barre-de-direction` | 285 | Ads : 1 CSV reçu le 2026-12-20, pas encore versé dans RAW (absent de `b792e22`, relu le 2026-12-22 ; voir « CSV reçus, pas encore versés dans RAW ») · suggestions : aucune collecte dans RAW (`b792e22`, 2026-12-14) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `70df34d`, 2026-12-22) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente du versement dans RAW |
| Direction et liaison au sol | `bras-de-suspension` | 273 | Ads : 1 CSV reçu le 2026-12-20, pas encore versé dans RAW (absent de `b792e22`, relu le 2026-12-22 ; voir « CSV reçus, pas encore versés dans RAW ») · suggestions : aucune collecte dans RAW (`b792e22`, 2026-12-14) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `70df34d`, 2026-12-22) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente du versement dans RAW |
| inconnue : aucune famille servie pour ce pg_id (API du catalogue en DEV, 2026-12-22) | `kit-de-freins-arriere` | 3859 | Ads : 1 CSV (`2a18bf3`, 2026-11-23) · suggestions : 3 collectes (`427a6b9`, 2026-11-23) · V-Level : inconnu | inconnu | aucun dossier à ce nom dans `web-research/` ni `auto-captures/` (RAW `b792e22`, 2026-12-14) | non : absente de `wiki/gamme/` (WIKI `8a06e09`, 2026-12-09) | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | inconnu | en attente |

Notes :

- Ordre : famille par famille, gamme par gamme (décision de Marwane du 22 déc. 2026). Les familles
  et les gammes de chaque famille sont rangées comme l'API du catalogue les sert en DEV
  (2026-12-22, `24c5d8ada`). Aucun classement par V-Level ou par volume n'est calculé (P53).
- pg_id 3859 (`kit-de-freins-arriere`) : l'API du catalogue en DEV ne sert aucune famille pour ce
  pg_id. La ligne est placée en fin de tableau ; sa famille est à lire dans le relevé du catalogue.
- La colonne « statut » n'est pas modifiée : l'ordre des lignes ne désigne pas la gamme suivante.
- « suivante (proposée) » : le choix de la gamme suivante revient à Marwane.
- Empreintes complètes des questions tenues sur DEV : disque-de-frein
  `1d847ff729fa5da695216d087fbb372ceeda5a89e4099031241db15cc587cbc6` ; maitre-cylindre-de-frein
  `d2f79846249da97e4cad31bd5d3007064669c7e0898fe157fbf67631af5b3d06`.
- « preuves RAW » : constat par nom de dossier sous `sources/web-research/` et
  `sources/auto-captures/` ; une capture rangée sous un autre nom n'y apparaît pas.
- Noms qui diffèrent entre le CSV de RAW et le site : pg_id 416 (`filtre-de-boite-automatique`
  dans RAW, `filtre-de-boite-auto` sur le site), 424 (`filtre-habitacle`, `filtre-d-habitacle`),
  407 (`temoin-usure-plaquette-de-frein`, `temoin-d-usure`) et 806 (`contacteur-de-feux-stop`,
  `interrupteur-des-feux-de-freins`).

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
