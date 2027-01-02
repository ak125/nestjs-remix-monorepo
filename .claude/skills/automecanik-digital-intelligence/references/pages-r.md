# Pages R, gammes et véhicules : quel dossier, quelle méthode, quel département

À lire en premier pour toute mission sur une page R, une gamme, un constructeur, un modèle ou une
motorisation. Ce fichier oriente ; il ne recopie ni les rôles (`.spec/00-canon/role-matrix.md`,
`packages/seo-role-contracts/`), ni la structure des dossiers ([gabarit](gabarit-dossier.md)),
ni les règles de tenue (`docs/gammes/README.md`).

## Carte des pages

| Page | Adresse | Dossier | Méthode | Porteur | Associés |
|---|---|---|---|---|---|
| R0 accueil | `/` | `docs/pages/r0-accueil/` | contrat R0, P55 | 07 | 05, 06, 20 |
| R1 gamme | `/pieces/<gamme>-<id>.html` | `docs/gammes/<slug>/`, parties R1 | [gamme.md](gamme.md), [medias.md](medias.md) §6 et §7 | 06 | 05, 07, 08, 09, 11 |
| R3 conseil | `/blog-pieces-auto/conseils/<gamme>` | `docs/gammes/<slug>/`, parties R3 | [gamme.md](gamme.md), [medias.md](medias.md) §6 et §7 | 06 | 05, 07, 08, 09, 11 |
| R2 gamme × véhicule | `/pieces/<gamme>-<id>/<marque>-<id>/<modele>-<id>/<type>-<id>.html` | aucun dossier éditorial | catalogue et contrat R2 | 07 | 10 |
| R7 constructeur | `/constructeurs/<marque>-<id>.html` | `docs/pages/r7-constructeurs/<marque>/` | « R7 » ci-dessous | 06 | 05, 07, 08, 09, 10, 11 |
| R8 motorisation | `/constructeurs/<marque>-<id>/<modele>-<id>/<type>-<id>.html` | `docs/pages/r8-vehicules/<marque>/<modele>/` | « R8 » ci-dessous | 06 | 05, 07, 08, 09, 10, 11 |
| Modèle (blog) | `/blog-pieces-auto/auto/<marque>/<modele>` | le dossier R8 du modèle | « Modèle » ci-dessous | 07 | 06, 10 |
| Outil de diagnostic | `/diagnostic-auto` | aucun : capacité de navigation, sans rôle SEO (P55) | skill `diagnostic-orientation` | 20 | 11 |

Aucun dossier R6 et aucun contenu R6 nouveau (Marwane, 2026-12-23). R4 et R5 : voir « Pages R0 à
R8 » et « Intention → route » dans [seo-pages.md](seo-pages.md). Une adresse déjà servie n'est ni
ajoutée, ni masquée, ni supprimée, ni redirigée depuis cette méthode.

## Tenir un dossier

Même gabarit et mêmes noms de fichiers pour une gamme, un constructeur ou un véhicule. Un dossier
par sujet, jamais un dossier par mandat, un seul rédacteur à la fois.

| Moment | Geste |
|---|---|
| Avant de commencer | Lire tout le dossier et les PR qu'il cite. S'il manque, vérifier les PR ouvertes avant de le créer. |
| À l'ouverture | `00-existant.md`, `01-questions.md`, `04-contenu.md`, `10-maquettes.md` ; pour R1 et R3, `00-existant.md` porte dès le début une décision par emplacement d'image (bloc `json medias`). Les autres fichiers du gabarit s'ouvrent quand leur matière existe, jamais vides. |
| Pendant | Chaque recherche, vidéo, image ou texte va dans son fichier du gabarit, pas dans un rapport à part. |
| À la fin | Mettre à jour `00-existant.md` : date, ce qui sert, ce qui manque, prochaine étape. Pour une gamme, mettre aussi à jour sa ligne de `docs/gammes/SUIVI.md`. |
| Après une mise en ligne | Relire la page servie et noter la date et l'écart. Une PR fusionnée ne prouve pas une page servie. |

Qui apporte quoi : 06 textes et questions ; 07 adresses, liens, mots-clés et écarts avec la page
servie ; 05 maquette ; 08 images, vidéos et droits ; 09 sources RAW et fiche WIKI ; 10 identité du
véhicule et compatibilités ; 11 sécurité et valeurs chiffrées. La session remplit pour le 06 et
remet à chacun ce qui relève de lui.

Différences selon le sujet :

| | Gamme | Constructeur (R7) | Véhicule (R8) |
|---|---|---|---|
| Identité de `00-existant.md` | slug, `pg_id` | marque, identifiant, alias | marque, modèle, identifiant, puis un tableau des motorisations par `type_id` |
| Découpage de 04, 08 et 10 | parties R1 et R3 | une seule partie | une partie commune au modèle, puis une partie par motorisation |
| Maquette de base | R1 C et R3-13 | R7 V4.2, corrigée le 2026-12-24 : sélecteur complet en haut | rendu gardé le 2026-12-23, corrigé le 2026-12-24 : toutes les gammes visibles, recherche sur téléphone |

## Règles communes à toutes les pages et à tous les dossiers

Elles valent pour R0, R1, R2, R3, R7, R8, les pages modèles, et pour chaque dossier de gamme, de
constructeur ou de véhicule (Marwane, 2026-12-25, 12:24 UTC). Chaque règle a un seul texte ; ce
tableau dit où le lire.

| Règle | Son texte |
|---|---|
| Deux éditeurs indépendants par fait ; une précaution de sécurité ne disparaît jamais | [preuves.md](preuves.md), SKILL.md §3 |
| Tout texte affiché est en français | « Langue des textes affichés », ci-dessous |
| Une image montre ce que son bloc explique ; pièce neuve ou non selon le cas ; droits notés | [medias.md](medias.md) §7, et « Images selon la page » ci-dessous |
| Texte juste, page technique et résultats se jugent séparément, avec plusieurs outils | « Contrôler une page sous tous les angles », ci-dessous |
| Un sujet complet à la fois, puis en ligne, puis le suivant | « Ordre et mise en ligne », ci-dessous |

### Ordre et mise en ligne

- Gammes : une gamme complète à la fois, page R1, page R3, photos et textes Google ensemble. Elle
  part en ligne, puis la suivante commence (Marwane, 2026-12-25).
- Ordre du catalogue : famille par `catalog_family.mf_sort`, puis gamme par `catalog_gamme.mc_sort`.
  Aucun ordre général n'est décidé pour les constructeurs et les véhicules : suivre le lot demandé.
- Constructeurs et véhicules : même principe, tout le sujet ensemble. Une présentation commune à
  toutes les pages d'un rôle part une fois, avant les contenus.
- Une fiche WIKI en retard ne retient pas la page : le texte actuel corrigé part, la fiche le
  remplace ensuite.
- Avant l'accord, montrer les images et la vraie page, en 1440 et 390 px, à côté de la page en
  ligne. Aucune fonction visible en ligne ne disparaît ni ne se replie sans être signalée.
- Un lot prêt et vert part tout de suite, avec un seul accord de Marwane pour tout le lot. La
  session prépare le lot ; elle ne fusionne pas et ne met rien en ligne.

### Images selon la page

| Page | Ce que l'image montre | Ce qu'elle ne montre pas |
|---|---|---|
| R0 | l'action ou l'entrée proposée | une pièce vendue sans son article |
| R1, R3 | la pièce ou le geste du bloc ([medias.md](medias.md) §7) | un véhicule |
| R2 | l'article vendu, image du catalogue avec sa marque et sa référence | une autre référence présentée comme la sienne |
| R7 | un modèle de la marque, bonne génération | un modèle d'une autre marque |
| R8, modèle | le modèle, bonne génération et bonne carrosserie | une motorisation que la photo ne prouve pas |

## Langue des textes affichés

Tout texte affiché est en français : page, titre et description Google, fiche, légende, questions
(Marwane, 2026-12-25). Une phrase étrangère se réécrit depuis ses sources ; une source étrangère
sert de preuve, jamais de texte collé. Les mots acceptés et les mots à remplacer sont dans
`scripts/seo/langue-francaise.json`, liste unique. Avant de remettre une migration ou une fiche :
`python3 scripts/seo/rag-lint.py --francais <fichiers>`.

## R7, page constructeur

Question du lecteur : « Où trouver les pièces pour ma voiture ? »

1. Résoudre l'identité avec le 10 ([résolution du périmètre](seo-pages.md#résolution-du-périmètre)) :
   comparer identifiant et alias au catalogue, distinguer les générations proches et les noms
   communs à deux marques.
2. Garder l'ordre de la maquette : sélecteur de véhicule complet, visible en haut sans clic, sur
   ordinateur et sur téléphone ; puis recherche et pièces ; puis modèles. Le sélecteur ne bloque
   pas l'accès aux gammes.
3. Refaire pour chaque marque les textes, les photos, les modèles et les questions. Rien de propre
   à Renault ne passe à une autre marque.
4. Relever les questions propres à la marque dans `01-questions.md`, avec leur origine et leur date.
5. Écrire l'introduction, le guide « reconnaître sa version », les repères d'entretien et la FAQ.
   Un doute sur la version mène au choix de la version, jamais à une confirmation.
6. Vérifier les sorties : R1 pour une gamme, R8 pour une version, R2 seulement quand gamme et
   véhicule sont connus et l'offre valide. La maquette gardée par Marwane contient aussi des liens
   vers R3 et le diagnostic, que la matrice n'admet pas encore : la compléter dans #2449, sans
   retirer ces liens de la maquette.
7. FAQ : le texte visible et le `FAQPage` sont identiques, et le contrat R7 fixe quand l'émettre.

Une marque sans véhicule relevé : demander le relevé au 10 avant de proposer des modèles. L'absence
de donnée ne prouve pas l'absence de pièces.

## R8, page d'une motorisation

Question du lecteur : « Quelles pièces et quels repères pour cette version précise ? »

1. Un `type_id`, une page. Deux motorisations proches ne se fusionnent pas.
2. Puissance, dates, code moteur et carrosserie du catalogue restent « à confirmer » comme faits
   techniques jusqu'à une source constructeur (décision 159). Une erreur de donnée part au 10 ;
   elle ne se corrige pas dans le texte.
3. Écrire d'abord ce qui change d'une motorisation à l'autre. Ce qui vaut pour tout le modèle
   s'écrit une fois, dans la partie commune du dossier. Contrôler les pages sœurs avec
   `r8-diversity-check`. Ces différences servent à écrire chaque page : la page affichée ne compare
   pas les motorisations entre elles, questions comprises. Un tableau de versions va sur R7.
4. En bas de page, trois questions fréquentes dont la réponse change selon le véhicule (Marwane,
   2026-12-23). Le contrat R8 n'autorise pas `FAQPage` : les afficher sans ce balisage tant que le
   07 n'a pas fait évoluer le contrat.
5. Orienter vers R1, R3 et R7 selon la matrice. R8 ne vend pas : ni prix, ni stock, ni promesse
   de compatibilité d'une pièce.
6. Mise en ligne : la page est servie depuis `__vehicle_page_cache`. Après un changement de texte ou
   de photo, faire refaire les pages touchées, attendre la fin du cache du serveur (une heure au
   plus), puis seulement faire vider Cloudflare, et relire la page servie.

## Modèle

Deux adresses différentes, à ne pas confondre :

- `/constructeurs/<marque>-<id>/<modele>-<id>.html` répond 410 : aucun contenu à préparer pour elle.
- `/blog-pieces-auto/auto/<marque>/<modele>` est servie et indexable (constaté pour Renault
  Clio III le 2026-12-23). La page de marque `/blog-pieces-auto/auto/<marque>`, qui y mène, est
  aussi indexable d'après son code. Aucune des deux n'a de rôle dans la matrice.

Relever la page modèle dans `00-existant.md` du dossier R8 et la page de marque dans celui du
dossier R7 : adresse, titres, liens, texte, recoupement avec R7 et R8. Ne rien rédiger pour elles
avant que Marwane ait décidé de leur rôle.

## Preuves, pour R7 et R8

- Aucun kilométrage, couple, contenance, norme d'huile ou intervalle sans source ; aucun intervalle
  commun à une marque ou à un modèle. Règle des deux domaines : [preuves.md](preuves.md).
- Champs de la carte grise : les citer d'après le texte officiel. La puissance nette est P.2. Une
  ancienne carte grise peut ne pas porter ces lettres : ne jamais renvoyer au seul champ P.2 ou E.
- Identité : citer l'identifiant avec l'alias. Deux modèles peuvent avoir le même alias (206 et 206+).
- Les questions de Google, de Search Console et des forums disent ce que les gens cherchent ; elles
  ne prouvent aucun fait. Les mesures internes ne vont pas dans le dossier, qui est public.
- Photo de modèle : la bonne génération, la plaque illisible, la licence et l'auteur notés dans
  `08-medias.md`. Licences et page de crédits : [medias.md](medias.md) §7. Déposer le fichier sous un
  nouveau nom avant de le citer en base, et ne pas ouvrir son adresse avant le dépôt : la réponse
  d'erreur reste un an en cache.

## Contrôler une page sous tous les angles

Trois contrôles séparés, jamais fondus dans une note (Marwane, 2026-12-25). Une bonne note
technique ne dit rien du texte, et la note de confiance d'une fiche mesure sa complétude, pas son
exactitude. Une page s'arrête sur un seul contrôle par angle. Pour mesurer, croiser au contraire
plusieurs outils, dont des outils extérieurs.

### Ce qui arrête une page

| Contrôle | Angle | Ce qui le vérifie |
|---|---|---|
| 1. Juste | faits et sécurité | deux éditeurs par fait, puis relecture indépendante selon P52 |
| 1. Juste | langue | `rag-lint.py --francais`, puis lecture du texte affiché |
| 1. Juste | question du client | skill `content-audit`, avec `01-questions.md` : la question principale a sa réponse |
| 1. Juste | doublons entre pages | `seo-gamme-audit` pour une gamme ; `r8-diversity-check` pour R8 |
| 2. Technique | adresse, titres, liens, données structurées | la page rendue, comparée au contrat de son rôle (`packages/seo-role-contracts/`) |
| 1. Juste | images et google.fr, pour R1 et R3 | « Images et relevé Google », ci-dessous |
| 2. Technique | images | droits absents ou sujet faux |
| 2. Technique | rendu | captures à 390 et 1440 px : aucune fonction perdue |
| 2. Technique | achat | sonde `purchase-path-probe.yml` |

L'accessibilité et les résultats dans Google n'arrêtent pas une page : l'écart se note, se corrige et se
remesure. La vitesse l'arrête quand la page ralentit de plus de 5 %, deux séries de mesures à l'appui
(Marwane, 2026-12-31, 20:14 UTC).

### Images et relevé Google

Une page R1 ou R3 n'est prête qu'avec ses images de bloc ([medias.md](medias.md) §7) et le relevé des
meilleurs résultats ([collecte.md](collecte.md)) (Marwane, 2026-12-31). Cela vaut quelle que soit
l'origine du travail : gamme nouvelle, texte refait, ou page reprise après une correction. Pour un titre
ou une description Google seuls, le relevé suffit. Le contrôle, depuis la racine :

`node .claude/skills/automecanik-digital-intelligence/scripts/verifier-medias.mjs --remise R3 <dossier>`
(ajouter `--titre` pour un titre ou une description seuls)

Hors titre ou description seuls, commencer par l’étude des meilleures vidéos de la gamme
([médias §4](medias.md)). Le contrôle de remise relit `json videos` dans `08-medias.md`
et refuse toute image de bloc sans passage, détail et idée reliés au visuel exact.
Une idée peut venir d’une image ou d’une vidéo étudiée. Le choix reste indépendant des scènes du film.
Il lit le bloc `json medias` de `00-existant.md` et `mesures.json`, et rend une ligne à recopier en tête
de `06-remise.md` et du message de remise. Il échoue si un emplacement n'a ni image ni raison écrite, si
la page n'a aucune image, ou si le relevé manque ou date de plus de 90 jours. Il vérifie que le travail
est noté, pas que l'image est bonne ni que la preuve écrite est vraie : la vraie page se regarde toujours.

Si aucune photo convenable n'existe, ou si google.fr est bloqué, le dire à Marwane avec ce qui a été
cherché. Il choisit d'attendre ou de publier sans. Sa réponse se note à côté de la ligne, qui garde le
manque : aucun quota ne justifie une mauvaise image.

Avant de montrer une page à Marwane, quelqu'un qui ne l'a pas faite regarde la page d'aujourd'hui et la
nouvelle côte à côte, à 390 et 1440 px. Pour chaque image et chaque bloc changé : est-ce mieux que ce qui
est en ligne ? Un seul « non », ou un manque sans explication : la page est renvoyée, pas montrée. Un manque
expliqué se montre, nommé dans la question. La remise dit qui a regardé.

Corriger une page ne doit rien abîmer d'autre (Marwane, 2026-12-31, 20:04 UTC) : comparer la page entière
avant et après, images et vitesse comprises, et revenir en arrière si elle s'est dégradée. Sauf un passage
dangereux corrigé : le texte corrigé reste, on répare le reste.

Seule exception, le passage dangereux peut être corrigé sans attendre l’étude vidéo, les images de bloc, le relevé
google.fr, le second regard sur les images ni la mesure de vitesse. Toutes les protections de P52 et du skill restent applicables, dont la qualification du 11
et la relecture de Codex. L’accord de Marwane reste nécessaire pour le passage corrigé.

La remise indique « Correction urgente », précise séparément l’état des images et du relevé google.fr
et garde les manques ouverts, dont l’étude vidéo si elle n’est pas faite. La correction seule ne rend pas la page prête.

### Mesurer avec plusieurs outils

| Angle | Outils à croiser | À savoir |
|---|---|---|
| vitesse | PageSpeed Insights, avec les données de vrais visiteurs ; Lighthouse, trois passages, médiane ; `__seo_cwv_daily_rum` | jamais sur un ordinateur occupé ; suivre `web-vitals-audit/references/lab-probe-protocol.md` |
| réponse au toucher | mesures des visiteurs par élément touché, puis reproduction sur téléphone lent simulé | une bonne note Lighthouse ne la voit pas |
| accessibilité | axe, HTML_CodeSniffer, IBM Accessibility Checker | un défaut vu par deux outils passe d'abord |
| code et données structurées | validateur du W3C, test Google des résultats enrichis | un avertissement n'est pas une erreur |
| langue | `rag-lint.py --francais`, LanguageTool | relire chaque remarque : le correcteur ignore les mots du métier |
| Google | Search Console : indexation, recherches, positions, 28 jours et 3 mois | une absence de ligne n'est pas un zéro : inspecter l'adresse |
| concurrents | mêmes mesures sur les premières pages de google.fr pour la même recherche ; questions qu'elles traitent et pas nous | reprendre l'idée, jamais le texte ni l'image |

1. Mesurer avant, avec la date et l'outil.
2. Corriger la cause, pas la note.
3. Remesurer avec le même outil : à l'essai, en ligne, puis à 28 jours pour les visiteurs et Google.
4. Rendre un tableau avant et après, avec ce qui n'a pas pu être testé et pourquoi.

N'envoyer à un service extérieur que l'adresse d'une page publique. Une protection qui refuse
l'accès ne se contourne pas. Repères au 75e centile des visiteurs : LCP 2,5 s, INP 200 ms, CLS 0,1
(P48). Google n'affiche plus les questions-réponses enrichies depuis le 2026-05-07 : la FAQ s'écrit
pour le lecteur.

### Ce qui change selon la page

| Page | Question à laquelle elle répond | Contrôles propres à ce rôle | Résultat à suivre |
|---|---|---|---|
| R0 | par où commencer ? | premier écran selon P55 ; aucun lien vers R4, R5 ou R6 ; aucun chiffre commercial sans preuve | entrées vers R1, R2, R3 et l'outil de diagnostic |
| R1 | où trouver la bonne pièce pour mon véhicule ? | sélecteur utilisable sans défiler ; types et critères de choix justes ; ni tutoriel, ni symptôme | recherches de la gamme, passages vers R2 |
| R2 | quelles références acheter pour ce véhicule ? | compatibilité, prix et disponibilité égaux au catalogue ; tri et filtres ; réponse au toucher d'une pièce ; aucun texte éditorial long | ajouts au panier, ventes |
| R3 | comment intervenir correctement ? | ordre des gestes, consignes de sécurité visibles, outils ; lien vers la R1 de la gamme | questions des clients, passages vers R1 |
| R7 | où trouver les pièces de ma marque ? | sélecteur complet en haut, modèles et logo de la bonne marque ; liens R8 valides ; rien de propre à une autre marque | recherches « pièces » et marque, passages vers R8 et R1 |
| R8 | quelles pièces pour cette version précise ? | une motorisation par page ; identité vérifiée par le 10 ; différences avec les pages sœurs ; toutes les gammes de la page en ligne gardées | recherches avec modèle et moteur, passages vers R2 |
| Modèle | rôle non décidé | relevé seulement, aucune correction de texte | recouvrement avec R7 et R8 |

Les mesures de visiteurs n'ont pas de ligne propre à R1 et à R7
(`.spec/00-canon/seo-runtime/cwv-taxonomy.yaml`) : pour ces deux rôles, prendre PageSpeed et Search
Console, sans leur attribuer la moyenne d'un autre rôle.

Un défaut de présentation se corrige une fois pour toutes les pages du rôle ; un défaut de texte ou
de donnée se corrige dans le dossier du sujet. Contrôler donc deux ou trois pages différentes avant
de conclure sur un rôle.

### Où noter le résultat

Une ligne par angle dans `00-existant.md` du dossier : date, outil, constat, suite. Pour R2, qui n'a
pas de dossier, l'écart part au 07 et au 10. Le dépôt est public : aucune mesure interne n'y entre.

## Contrôle avant remise

- [ ] Le dossier a été lu avant et `00-existant.md` est à jour.
- [ ] Identité vérifiée au catalogue ; champs incertains signalés.
- [ ] Chaque fait a sa source, ou « à confirmer ».
- [ ] Le texte répond à la question de cette page, pas à celle d'une page voisine.
- [ ] Rien n'est repris d'une autre marque ou d'une motorisation sœur.
- [ ] R1 et R3 : ligne « Images et Google » recopiée dans la remise, sans manque ou avec la réponse de Marwane.
- [ ] Texte en français, images vérifiées, contrôles qui arrêtent une page tous passés.
- [ ] Mesures d'avant notées, avec l'outil et la date, pour comparer après la mise en ligne.
- [ ] Relecture et circuit du §4 du skill faits ; le 07, le 10 et le 11 ont reçu leur part.
