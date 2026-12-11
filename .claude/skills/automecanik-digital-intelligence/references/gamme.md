# Dossier de gamme — méthode directe

Mode « dossier de gamme » du skill. Ordre fixe ; chaque étape écrit son fichier du [gabarit](gabarit-dossier.md).
Les règles de preuve sont dans [preuves.md](preuves.md), la collecte dans [collecte.md](collecte.md).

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
- **Recherche ouverte** : les questions d'un dossier antérieur (ex. les 26 du filtre à huile) sont un
  historique, pas un quota ni un plafond. Une recherche s'arrête quand le besoin est couvert, qu'une
  passe n'apporte rien de nouveau, qu'une limite d'accès ou de ressource est atteinte, ou que la
  mission se termine ; dire lequel (aucune nouveauté ≠ aucun résultat ≠ source inaccessible ≠
  recherche non lancée).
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
- Une gamme ne reprend ni les faits ni le plan d'une autre : les sections d'un dossier antérieur ne
  s'appliquent pas d'office ; les faits se resourcent. Un symptôme n'est jamais présenté comme une
  cause certaine ; un cas limite (valeur égale au minimum, par exemple) se vérifie dans les sources.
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

## Décision encore ouverte

La décision 46 de la feuille fait partir la rédaction du 06 de la fiche WIKI qualifiée. P52
(proposé) ajoute la voie directe pour le contenu éditorial des gammes. Tant que P52 n'est pas
fusionné, le dossier produit ici est une **proposition** pour Marwane, pas un texte qui remplace
une fiche WIKI. Où le texte validé sera servi n'est pas réglé par ce skill.
