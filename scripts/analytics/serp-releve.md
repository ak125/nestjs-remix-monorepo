# Concurrence : relever Google France à la main

Outil hors ligne : `scripts/analytics/serp-releve.ts`. Il contrôle un relevé rempli à la main ; il n'interroge pas
Google et n'ouvre aucun lien. Porteur : 07. Un besoin vidéo part au 08, dans le `08-medias.md` de la gamme.

## Relever

Navigation privée, compte déconnecté, France, un appareil. Vérifier le pays de sortie avant et après. Ne pas
cliquer sur un résultat AutoMecanik. Accès bloqué : une ligne avec `acces` à `non` et le `motif`, sans contourner.

Une ligne par élément vu :

```csv
date,requete,marche,pays_sortie,appareil,acces,bloc,rang,url,texte,type_page,intention,lacune,motif
```

- `bloc` : `organique`, `annonce`, `video`, `question`, `associee` ou `ia`. Seul `organique` porte un `rang`, compté
  sans les autres blocs, de 1 à 10.
- `appareil` : `mobile`, `ordinateur` ou `tablette`.
- `type_page` et `intention` sont nécessaires : sans eux la lentille ne compte pas le résultat. `type_page` : guide, fiche produit, liste, forum, vidéo…
  `intention` : ce que la page satisfait.
- `lacune` : ce que nos pages n'ont pas et que cette page montre, avec nos mots. Ne rien recopier.

## Lire

```bash
npx tsx scripts/analytics/serp-releve.ts --releve /prive/releve.csv > /prive/contexte.json
npx tsx scripts/analytics/opportunity-lens.ts --export … --contexte /prive/contexte.json --sortie …
```

- `complet` : les dix rangs vus. `partiel` : le nombre vu et les rangs non vus. `indisponible` : le motif.
- Notre site non vu dans six résultats ne dit pas son rang : il reste inconnu.
- Deux adresses au même rang s'excluent. Une ligne recopiée compte une fois. Chaque date garde son relevé.
- Un relevé est une observation à un instant ; la position de la Search Console est une moyenne. Ne pas les mélanger.
