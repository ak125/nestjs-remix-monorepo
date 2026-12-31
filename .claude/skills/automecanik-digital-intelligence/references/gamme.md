# Dossier de gamme — méthode directe

Mode « dossier de gamme » du skill. Ordre fixe ; chaque étape écrit son fichier du [gabarit](gabarit-dossier.md).
Lire puis tenir le dossier de la gamme : règle 3 de `docs/gammes/README.md`.
Les règles de preuve sont dans [preuves.md](preuves.md), la collecte dans [collecte.md](collecte.md).

## Arbre de décision

1. Collecte seule demandée → [collecte](collecte.md), arrêt avant la table et la rédaction.
2. Couple `<slug> <pg_id>` non vérifié → arrêt, question.
3. Existant (contenu servi, fiche ou proposition WIKI, dossier antérieur) → l'améliorer d'abord (§1) ;
   jamais de nouvelle page ni d'URL (CLAUDE.md, invariant 6 ; P55).
4. Chaque question → le rôle qui la porte ([seo-pages](seo-pages.md), « Intention → route ») ; une
   question d'une autre page part au 07.
5. Chaque fait → règle des deux domaines ([preuves](preuves.md)) ; médias → mode autorisé par le
   mandat ([medias](medias.md)) ; action hors mandat ou zone STOP → arrêt ([comportement](comportement.md)).

## 0. Préparation

- Mission demandée par le 06 (le dossier de gamme lui appartient).
- Entrée : `<slug> <pg_id>` (ex. `filtre-a-huile 7`). Vérifier le couple dans le code ou une page
  servie ; ne jamais le deviner.
- Dossier de la gamme : `docs/gammes/<slug>/` dans le monorepo, emplacement unique et permanent
  quel que soit le mandat, structure du [gabarit](gabarit-dossier.md) ; il s'écrit par PR en
  brouillon. Le dossier du mandat sur DEV ne garde que journaux, captures brutes et preuves
  internes. Noter l'heure de début (UTC) dans `mesures.json`.
- Écriture dans RAW : worktree neuf sur `origin/main` sous `/home/deploy/worktrees/` ; jamais le checkout partagé.
  « Déjà collecté » se prouve par une version RAW identifiée : un worktree à jour, ou une lecture
  GitHub à un SHA nommé (le noter). Sans l'une ou l'autre, « déjà collecté ou non » reste inconnu :
  ne pas conclure à l'absence d'une capture d'après un checkout qui peut être en retard.

## 1. Relever l'existant (avant toute recherche)

Lire, citer par chemin et date, sans refaire ce qui existe :

| Où | Quoi |
|---|---|
| `docs/audits/editorial-<slug>-*/`, dossiers de mandats précédents (`rg -l <slug>` borné) | dossier de gamme antérieur, questions, faits « à admettre » |
| RAW `sources/web-research/<slug>/`, `sources/auto-captures/<slug>/` | sources déjà archivées (réutiliser, ne pas recapturer) |
| `__seo_keywords`, lu seulement si le mandat l'autorise nommément (lecture de la base sur un « oui » de Marwane, décision 224) ; sinon « mesure non lue », sans tenter de requête | demande mesurée ; ni un fait ni un terme produit (P53, invariant 5). Les exports déposés dans RAW `sources/seo-keywords/` ne se lisent pas directement : ils entrent par l'import gouverné de P53, non câblé au 2026-12-12 ; d'ici là, la provenance d'une ligne n'est pas tracée et se dit telle |
| WIKI `wiki/gamme/<slug>.md`, `proposals/` (lecture) | fiche ou proposition, faits déjà sourcés |
| page publique `/pieces/<slug>-<pg_id>.html` et guide R3 `/blog-pieces-auto/conseils/<slug>` (GET) | contenu servi aujourd'hui, H1 et balises à ne pas toucher |

Résultat : `00-existant.md` — ce qui est réutilisable, ce qui manque, ce qui est faux ou non sourcé.

Optimiser l'existant avant toute création : une section servie juste mais non sourcée se source ;
fausse, elle se corrige par la fiche WIKI ; une section nouvelle ne se propose que pour un besoin
qu'aucune page existante ne porte ([seo-pages](seo-pages.md), « Cannibalisation »).

## 2. Rechercher

- **Meilleurs résultats de google.fr et de Google Images** : obligatoire, selon
  [collecte](collecte.md), « Relevé des meilleurs résultats ». Une recherche WebSearch ne le remplace pas.
- **Questions des internautes** : relevé PAA existant (skill `seo-paa-scraper`), WebSearch,
  forums et vidéos les plus vues. Ces derniers servent à trouver des **questions et des
  schémas** (structure, formats, angles, manques), jamais du texte repris (décision 42).
- **Étude des vidéos** (demande de Marwane, 2026-12-23) : plusieurs vidéos par gamme, en français et
  en anglais, dans un seul relevé, `08-medias.md`, partie « Vidéos étudiées », utilisé pour le texte,
  les images et nos vidéos.
  Le relevé s'arrête quand une vidéo de plus n'apporte ni question, ni geste, ni erreur nouvelle ;
  écrire cette raison. Une vidéo non vue se note `inaccessible`, jamais décrite d'après son titre ou
  sa miniature.
- **Comparer le relevé à la fiche WIKI** : chaque question, geste ou erreur est `couvert` (champ de
  la fiche), `à sourcer` ou `écarté` (motif). « À sourcer » ouvre une recherche de source d'autorité ;
  sans source, le sujet reste hors du texte. Une vidéo ne prouve jamais un fait technique, même très
  vue, même quand plusieurs disent la même chose. Un geste contraire à une source se signale au 11.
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
  des sources découvertes activée par l'owner, P51). Sinon, et pour un domaine absent de la liste :
  lecture sans capture, citation par URL et passage court, sans copie du texte ; le domaine part en
  proposition d'admission (décision 34) et ne compte pour la règle des deux domaines qu'une fois
  admis. Un domaine `deny` n'est jamais lu (décision 276 : P51 ne règle que la capture).
  « Admis » veut dire inscrit `allow` dans `manifests/ingestion-allowlist.yaml` ; une admission
  « citation seule » d'un domaine qui ne se capture pas (eur-lex, iso.org) se décide à part par
  le 09 (décision de l'owner du 2026-12-12, 00:48 heure de Paris).
- Dépôt RAW **par PR en brouillon**, en ajout seul, sous `sources/web-research/<slug>/` :
  `direct-<AAAAMMJJ>-source-index.json` et `direct-<AAAAMMJJ>-extraction-report.json`
  (table des affirmations). Ne jamais écraser un fichier existant.

## 4. Table des affirmations

Une ligne par fait : identifiant, énoncé reformulé, type (`securite`, `chiffre`, `general`),
sources, **nombre de domaines indépendants**, statut.

- **Indépendance** : deux pages d'un même éditeur ou d'un même groupe comptent pour un domaine ;
  une page qui recopie une autre ne compte pas. Un domaine absent de l'allowlist RAW, lu sans
  capture, ne compte qu'une fois admis (décision 276).
- **Règle dure** : un fait de sécurité ou une valeur chiffrée (cote, couple, intervalle,
  épaisseur, pression) n'entre dans le texte qu'avec **deux domaines indépendants**. Tout autre
  fait suit la même règle (décisions 33 et 42).
- Sinon : statut `a_confirmer`, avec la source unique et ce qui manque. Un fait général ou une
  valeur chiffrée reste hors du texte ; une précaution de sécurité reste dans le texte, attribuée à
  sa source (« selon … »), et part au 11 (décision de Marwane du 2026-12-12, 00:30 heure de Paris).
- Contradiction entre sources : `a_confirmer` des deux côtés jusqu'à une source qui tranche.
- Jamais de fait sans source ; jamais de compatibilité véhicule ni de référence déduite.

Résultat : `03-affirmations.md` et sa copie JSON pour RAW.

## 5. Rédiger, puis relire

Pour R1 et R3, reprendre l’examen [médias §6 et §7](medias.md) du relevé initial avec
les preuves de la table avant la rédaction. Contrôler chaque usage au retour de
la relecture. Reporter le verdict dans la remise du 06, y compris pour le texte seul.
Ne pas incorporer les notes au brouillon, aux données publiques ou à la fiche WIKI.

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

## 6. Autoreview, qualification, relecture, fiche WIKI

Le circuit est celui du [SKILL](../SKILL.md) §4. Dans le dossier :

- Pour R1 et R3, la ligne « Images et Google » en tête de `06-remise.md` ([pages-r](pages-r.md),
  « Images et relevé Google »).
- `06-remise.md` : ce que reçoivent le 06 (dossier, PR RAW et WIKI), le 11 et le relecteur (P52) ;
  les écarts entre texte et contenu servi ; la liste « à confirmer ».
- `qualification-11.md` : faits de sécurité et valeurs chiffrées, retenus et à confirmer, avec
  sources et passages.
- `demande-relecture.md` (un par mission) : fichiers et points à relire ; préparée, non envoyée.
- Fiche WIKI : mise à jour de `proposals/<slug>.md` (ou révision déclarée `revision_of` d'une
  fiche promue) avec les faits retenus, au format du dépôt WIKI ; contrôles natifs lancés,
  blocages écrits ; aucun seuil abaissé, aucune promotion forcée.
- Remontée au 07 : affirmations servies sans preuve (URL, texte servi), et ce qui manque pour que
  la fiche atteigne la page par la projection.

Noter l'heure de fin et les comptes dans `mesures.json`. Statut honnête : *proposé* ; ni
« qualifié », ni « promu », ni « servi ».

## Décisions appliquées

46 tenue : le contenu se rédige pour la fiche WIKI de la gamme, chemin vers les pages (32) ; P52
change la méthode de production (session au lieu de la boucle automatique), pas ce chemin.
33 et 34 : deux domaines, élargissement par paliers. 42 : schémas, jamais le texte.
