# Gabarit du dossier de gamme

Dossier hors dépôt : `/home/deploy/mandats/<mandat>/<slug>/`. Repris du dossier éditorial du
filtre à huile (`docs/audits/editorial-filtre-huile-20261030/AUDIT.md` : textes, choix,
références analysées, faits encore à admettre, liens).

| Fichier | Contenu |
|---|---|
| `00-existant.md` | relevé daté de l'existant (§1 du skill) : chemins, SHA, ce qui sert, ce qui manque |
| `01-questions.md` | questions des internautes, origine (PAA, recherche, forum, vidéo), schémas retenus des meilleurs contenus (structure, format, angle, manque), sans texte repris ; relevé google.fr et Google Images ([collecte](collecte.md)) : recherche, heure, pays, pages en tête, ce qu'elles montrent, ce qui nous manque |
| `02-sources.json` | une entrée par source, format `source-index.json` de RAW |
| `03-affirmations.md` | table des faits (voir ci-dessous) |
| `04-contenu.md` | texte proposé, faits cités en commentaire par paragraphe ; une précaution à une seule source y reste, attribuée |
| `05-relecture.md` | sortie de `editorial-review.md` (§10) |
| `06-remise.md` | remise au 06, au 11 et au relecteur (P52) ; écarts avec le contenu servi ; « à confirmer » |
| `08-medias.md` | images et vidéos étudiées, fichiers, auteurs et licences. Le choix par emplacement s'écrit dans le bloc `json medias` de `00-existant.md` |
| `qualification-11.md` | faits de sécurité et valeurs chiffrées pour le 11, sources et passages |
| `mesures.json` | début, fin, nombre de sources, faits retenus, faits à confirmer, faits écartés |

## Images et vidéos étudiées, dans `08-medias.md`

Conserver l’historique. Compléter un unique bloc délimité par trois accents graves, ouvert
par `json videos`, avec un objet JSON. Ne jamais inventer une lecture pour migrer un dossier.
Aucun texte ni visuel repris. Chaque URL reste dans le dossier privé.

Garder la clé historique `json videos` pour les deux volets. Renseigner `pg_id` entier du dossier.
Les sources observées vont dans `images` et `videos`. Les choix finaux vont séparément dans
`plans` (page) et `scenes` (film). Une inspiration ne donne aucun droit de reproduction.

- Pour chaque image étudiée, indiquer dans `images` la `source` (URL HTTPS ou empreinte SHA-256
  d’une photo locale), `date` (AAAA-MM-JJ), `niveau` « vue » et `observation` précise. Conserver
  auteur et licence au dossier. Ne jamais déclarer une capture comme photo.
- Avant le plan de page ou de vidéo, `selection` (comparaison des meilleures vidéos),
  `arret` (raison de fin du relevé) et liste `videos`. Pour chaque vidéo, renseigner `titre`,
  `chaine`, `url` HTTPS, `langue` (`fr` ou `en`), `vues` (entier relevé), `date` (AAAA-MM-JJ),
  `licence`, `niveau`, `moment` (mm:ss ou hh:mm:ss) et `observation` (ce qui est montré).
  Seuls « vue entière » et « extraits » comptent, sur des vidéos distinctes dans les deux langues.
  Conserver aussi les limites (images fixes, sous-titres seuls, inaccessible), sans remplir les
  champs inconnus. Relier question, geste ou erreur au bloc et à la fiche WIKI (couvert avec
  champ, à sourcer ou écarté avec motif). Une observation ne prouve aucun fait technique.
- Pour chaque plan ou scène, `typeInspiration` vaut `image` ou `video` (anciens dossiers sans type,
  vidéo uniquement). `inspiration` reprend la source de l’image vue ou l’URL de la vidéo visionnée.
  Par exemple, une vue de profil observée dans la vidéo A inspire l’image du bloc TYPES.
  Pour le film, la vidéo B inspire le rythme et la photo C le cadrage du plan de détail.
- À la remise de page, liste `plans`. Par visuel, indiquer `role`, `section`, `visuel` (empreinte
  `fichier` ou adresse `enLigne` pour « garder »), `passage` exact, `detail` à voir, `idee` de
  cadrage et `capture` à false après contrôle de provenance.
- Avant rendu vidéo uniquement, `presentation` (preuve datée du découpage et des images clés
  montrés à Marwane), `imagesMontrees` à true et liste `scenes`. Par scène, `imageCle` (SHA-256 du fichier original),
  `inspiration`, `capture` à false et les textes `vue`, `duree`, `texte`, `preuve` avec leurs sources.
  Renseigner `droits` à « verifies » seulement après vérification des droits de la scène.
  Si l’image clé est refaite à partir d’une photo, indiquer aussi `photoDepart` (adresse ou fichier),
  `empreinteDepart` (SHA-256), `droitsDepart` et, pour une licence, `creditDepart` selon
  [la méthode médias §7](medias.md). Sans photo de départ, omettre ces champs ou indiquer
  uniquement `photoDepart` à « aucune ». Une inspiration seule ne se joint jamais au générateur.

## Entrée de `02-sources.json`

```json
{
  "id": "S1",
  "url": "https://…",
  "title": "…",
  "publisher": "…",
  "domain": "exemple.com",
  "group": "éditeur ou groupe, pour l'indépendance",
  "type": "équipementier | constructeur | norme | média technique | forum (questions seules)",
  "retrieved_at": "AAAA-MM-JJThh:mm:ssZ",
  "robots": "état lu, ou non lu",
  "allowlist": "allow | absent (lu sans capture, proposition d'admission, ne compte pas avant admission = inscription allow ; citation seule pour eur-lex, iso.org : décision à part du 09)",
  "raw_archive": "chemin RAW de la capture, ou « non capturé : raison »",
  "passages": [{"claims": ["A1"], "text": "passage court, mot pour mot"}],
  "license_status": "unknown"
}
```

## Table de `03-affirmations.md`

| Id | Affirmation (reformulée) | Type | Sources | Domaines indépendants | Statut |
|---|---|---|---|---|---|
| A1 | … | securite / chiffre / general | S1, S4 | 2 | retenu |
| A2 | … | chiffre | S3 | 1 | a_confirmer (manque : …) |
| A3 | … | general | S2, S5 | 1 (même groupe) | a_confirmer |
| A5 | … | securite (précaution) | S6 | 1 | a_confirmer, dans le texte attribuée à S6, remise au 11 |
| A4 | … | general | — | 0 | ecarte |

## `mesures.json`

```json
{"slug": "…", "pg_id": 0, "debut_utc": "…", "fin_utc": "…",
 "sources": 0, "faits_retenus": 0, "faits_a_confirmer": 0, "faits_ecartes": 0,
 "google_fr": [{"roles": ["R1", "R3"], "recherche": "…", "lu_le": "AAAA-MM-JJThh:mm:ssZ", "pays": "code à deux lettres",
  "en_tete": ["https://…", "https://…", "https://…"], "ouvertes": ["https://…"], "bloquees": [], "images_vues": "ce que montrent les meilleures",
  "manque_chez_nous": "…"}]}
```

## Rubriques de `00-existant.md`

Identité et objectif (slug, pg_id, pages servies et leurs H1) · pages et questions par rôle (R1,
R3, et ce qui manque) · recherche et preuves internes déjà faites · productions existantes
(texte, images, vidéos) · état et reprise (ce qui est validé, proposé, bloqué) · ce qui sera
remis à la clôture. Structure inspirée de l'archive Space, page « Modèle - Gamme ».
