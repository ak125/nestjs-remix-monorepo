# SEO, V-Level, concurrence et pages R

## Signaux de recherche : ne pas les confondre

Mots-clés Google Ads (volumes), expressions complètes, suggestions, PAA, recherches associées,
Search Console, tendances, intentions, observations de forums, signaux sociaux : chacun est noté
avec sa nature, sa source et sa date. Aucun volume inventé ; une question affichée n'est pas une
fréquence ; « les plus posées » exige un comptage comparable.

- Le top des mots-clés bruts (`__seo_keywords`, fichiers RAW `sources/seo-keywords/`) mesure la
  demande ; il ne définit pas un terme produit (CLAUDE.md, invariant 5).
- Périmètre de la boucle éditoriale : gammes qui ont un fichier de mots-clés (décision 46).
- Croiser avec les requêtes réelles avant de valider tout choix SEO (décision 157) ; Google.fr
  (décision 158), voir [collecte](collecte.md).

## V-Level

Définition décidée : décision 192 de la feuille (barème V1 à V6 du classeur V5), **décidée, non
implémentée** ; le code actuel en diffère. Ne rien recalculer ni écrire : citer le V-Level tel
qu'il est servi, avec sa source. Le V-Level vaut pour son rôle ; il ne prouve ni une compatibilité
ni un fait mécanique. Maintenance des données véhicules : skill `vehicle-ops`.

## Concurrence

Étudier les vraies pages : questions traitées, structure, formats, angles, manques (décision 42).
Ne copier ni texte, ni média, ni interface, ni donnée. Le texte publié ne cite ni concurrent ni
source de schéma.

## Pages R0 à R8

Rôles, contrats et pureté : `.spec/00-canon/role-matrix.md` et `packages/seo-role-contracts/`,
source unique ; ne pas les recopier. Aucune modification d'URL, de `meta_title`, de
`meta_description` ou de H1 optimisé ; aucune suppression de page ; préserver
`catalog_signature` (CLAUDE.md, invariant 6). La redirection R4 → R3 décidée ne vaut que pour
les 43 fiches de la décision 177. Le catalogue fait foi pour la compatibilité.
