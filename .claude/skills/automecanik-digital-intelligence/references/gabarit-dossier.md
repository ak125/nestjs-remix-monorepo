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

## Vidéos étudiées, dans `08-medias.md`

Vidéos : titre, chaîne, URL, langue, vues et date du relevé, licence, niveau d'observation réel
(vue entière, extraits, images fixes, sous-titres seuls, inaccessible).

| Vidéo | Moment | Type (question / geste / erreur) | Ce qui est montré, avec nos mots | Bloc R1 ou R3 | Fiche WIKI (couvert : champ / à sourcer / écarté : motif) |
|---|---|---|---|---|---|

Aucun texte repris (décision 42). Aucune image reprise, sauf licence libre selon le §7 de
`medias.md`. La licence se note avant tout usage d'une image.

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
