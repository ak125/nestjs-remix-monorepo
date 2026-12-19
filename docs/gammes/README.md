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
- La page d'accueil (R0) : elle est commune à toutes les gammes et n'entre dans aucun dossier de
  gamme. Voir [`docs/pages/r0-accueil/`](../pages/r0-accueil/README.md).

## Règle d'avancement

1. Une seule gamme est « en cours ».
2. La suivante ne s'ouvre que lorsque la R3 et la R1 de la précédente sont servies en DEV.
   « Servie » se constate sur la page servie (commit servi, page lue) ; une PR fusionnée ne le
   prouve pas.
3. Tout mandat qui touche une gamme écrit dans son dossier et met à jour sa ligne de
   [SUIVI.md](SUIVI.md).
4. Le choix de la gamme suivante revient à Marwane.

## Gammes concernées

Celles qui ont un CSV Ads de gamme dans RAW, `sources/seo-keywords/` (décision 46). La liste, sa
commande et l'état de chaque gamme sont dans [SUIVI.md](SUIVI.md).

## Dossiers ouverts

- [filtre-a-huile](filtre-a-huile/00-existant.md) (pg_id 7), en cours.
