# Dossiers de gamme

Un dossier par gamme, à un seul endroit : `docs/gammes/<slug>/`. Il rassemble ce que les mandats
successifs produisent ou citent pour cette gamme : existant, questions, sources, faits, texte
proposé, relecture, remise, mots-clés, médias, réseaux, maquettes. Il remplace le dossier tenu
jusqu'ici dans chaque mandat, ce qui dispersait une même gamme entre plusieurs lieux (demande de
Marwane du 19 déc. 2026).

## Structure

Celle du [gabarit du skill `automecanik-digital-intelligence`](../../.claude/skills/automecanik-digital-intelligence/references/gabarit-dossier.md).
Elle n'est pas recopiée ici : le gabarit fait foi.

## Ce que le dossier ne contient pas

- Les faits admis : ils sont dans la fiche WIKI de la gamme, citée par chemin et commit.
- Les preuves : elles sont dans RAW, citées par chemin et commit.
- Le code et les maquettes : la PR fait foi, citée par numéro et commit de tête.
- Les journaux, captures brutes et mesures internes : ils restent dans le dossier du mandat sur
  DEV, cités par empreinte (SHA-256) et date. Ce dépôt est public : aucun identifiant de session,
  aucun chemin du serveur, aucune mesure interne non publiable.
- Une photo dont le droit n'est pas établi : elle est citée « gardée hors dépôt ».
- La page d'accueil (R0) : elle est commune à toutes les gammes et n'entre dans aucun dossier de
  gamme. Voir [`docs/pages/r0-accueil/`](../pages/r0-accueil/README.md).

## Règles

1. Le travail avance famille par famille et, dans une famille, gamme par gamme, à la file
   (décision de Marwane du 22 déc. 2026). L'ordre est celui des lignes de [SUIVI.md](SUIVI.md).
2. Une gamme n'arrête pas la file. Si elle attend une source, une relecture, un accord ou une
   fusion, sa ligne de SUIVI.md dit ce qui manque et la gamme suivante commence.
3. Lire le dossier de la gamme avant de commencer, y écrire à la fin et mettre à jour sa ligne de
   [SUIVI.md](SUIVI.md).
4. Une page R3 vient entière de la fiche WIKI ou entière de l'ancien texte, jamais d'un mélange
   (question 82, 23 déc. 2026).
5. « Servie » se constate sur la page servie (page lue, avec l'heure) ; une PR fusionnée ne le
   prouve pas.

Maquettes de référence pour toutes les gammes : R1 version C et R3-13, validées par Marwane. Leur
détail est dans [filtre-a-huile/10-maquettes.md](filtre-a-huile/10-maquettes.md).

## Gammes concernées

L'objectif est de finir les 237 gammes. Les 33 premières sont celles qui ont un CSV Ads de gamme
(décision 46). La liste et l'état de chaque gamme sont dans [SUIVI.md](SUIVI.md).

## Dossiers ouverts

- [filtre-a-huile](filtre-a-huile/00-existant.md) (pg_id 7)
- [filtre-a-air](filtre-a-air/00-existant.md) (pg_id 8)
- [filtre-a-carburant](filtre-a-carburant/00-existant.md) (pg_id 9)
- [disque-de-frein](disque-de-frein/01-questions.md) (pg_id 82) : tri des questions seulement
