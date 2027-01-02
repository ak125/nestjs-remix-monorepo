# Années des motorisations : lecture sur TecDoc en ligne

Outil de lecture seule, à lancer sur le PC Windows de l'owner (mandat IT, étape 3). Il relève les dates de début et
de fin affichées par TecDoc pour une liste de KTYPNR et écrit un CSV. Il n'écrit ni en base ni sur TecDoc.

État : testé sur un site factice seulement. Il n'a **jamais été lancé sur TecDoc**. Les pages de motorisation n'ayant
pas été observées, la commande `essai` passe toujours en premier.

## Pourquoi un dossier Chrome dédié

Depuis la version 136, Chrome refuse d'être piloté sur son dossier de profils habituel
(<https://developer.chrome.com/blog/remote-debugging-port>). Vérifié avec Chrome 153 sous Linux et playwright-core 1.61.1 :
le contexte persistant n'aboutit pas sur le dossier par défaut et s'ouvre sur un dossier dédié. L'outil refuse donc le
dossier habituel et utilise `%LOCALAPPDATA%\AutoMecanik\tecdoc-chrome`. L'owner s'y connecte à TecDoc **une fois, à la
main** ; la session reste dans ce dossier, sur son PC. L'outil ne lit, n'affiche et n'enregistre ni mot de passe, ni
cookie, ni en-tête de requête. Le profil Chrome habituel n'est ni ouvert ni copié, et peut rester ouvert.

## Prérequis

- Google Chrome et Node.js 20 ou plus.
- Les deux fichiers `.mjs` de ce dossier et `playwright-core@1.61.1` (installé sans navigateur).
- `perimetre-motorisations.csv`, remis hors du dépôt (séparateur `;`). Colonnes utilisées : `marque`, `modele`,
  `modele_id`, `ktypnr`, `nom`, `puissance_ch`, `puissance_kw`, `type_display`.

## Commandes

Dans le dossier qui contient les fichiers :

| Commande | Effet |
|---|---|
| `node lire-annees-motorisations.mjs essai` | Ouvre TecDoc. Se connecter, ouvrir à la main une motorisation du modèle demandé, taper `fin`. Écrit `resultats/essai.json` |
| `node lire-annees-motorisations.mjs lecture --affichees` | Lit les motorisations affichées sur le site, 150 pages au plus par session |
| `node lire-annees-motorisations.mjs lecture` | Lit aussi les motorisations non affichées |
| `node lire-annees-motorisations.mjs bilan` | Récrit le CSV et compte les états, sans ouvrir Chrome |

Si l'essai trouve le KTYPNR dans l'adresse de la page, la lecture est automatique. Sinon elle est guidée : l'outil nomme
le modèle à ouvrir et note ce que TecDoc affiche. `--guide` force ce mode.

- **Rythme** : 6 à 14 secondes entre deux pages (plancher de 5 s), pause de 2 à 5 minutes toutes les 40 pages.
- **Arrêt** : `Ctrl+C`. L'outil s'arrête aussi seul sur une réponse 403 ou 429, une demande de connexion, ou 5 pages de
  suite sans lecture.
- **Reprise** : relancer la même commande. Ce qui est lu n'est pas relu ; `--reprendre-non-lus` retente les échecs.
- **Noms de champs différents** : `--cle-id`, `--cle-debut`, `--cle-fin`, d'après `essai.json`.

## Résultats

`resultats/annees-tecdoc.csv` (les lectures brutes sont dans `lectures.jsonl`) :

| `statut` | Sens |
|---|---|
| `lu` | Date de début lue. Date de fin vide = TecDoc n'en donne pas |
| `lu_sans_date` | Motorisation trouvée, date absente ou illisible. Rien n'est deviné |
| `non_lu` | Non obtenue. **Ne veut pas dire « absente de TecDoc »** : ce classement demande une vérification |

`puissance_concorde = non` signale une fiche à vérifier à la main avant tout usage.

## Test

`node --test scripts/tecdoc-online/lib.test.mjs` (données fictives, lancé à la main : aucun workflow ne l'exécute).
