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
| À l'ouverture | `00-existant.md`, `01-questions.md`, `04-contenu.md`, `10-maquettes.md`. Les autres fichiers du gabarit s'ouvrent quand leur matière existe, jamais vides. |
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
| Maquette de base | R1 C et R3-13 | R7 V4.2 (Marwane, 2026-12-23) | rendu R8 validé le 2026-12-21, cité dans `10-maquettes.md` |

## R7, page constructeur

Question du lecteur : « Où trouver les pièces pour ma voiture ? »

1. Résoudre l'identité avec le 10 ([résolution du périmètre](seo-pages.md#résolution-du-périmètre)) :
   comparer identifiant et alias au catalogue, distinguer les générations proches et les noms
   communs à deux marques.
2. Garder l'ordre de la maquette : recherche et pièces d'abord, modèles ensuite. Le choix du
   véhicule n'est jamais imposé pour parcourir les gammes.
3. Refaire pour chaque marque les textes, les photos, les modèles et les questions. Rien de propre
   à Renault ne passe à une autre marque.
4. Relever les questions propres à la marque dans `01-questions.md`, avec leur origine et leur date.
5. Écrire l'introduction, le guide « reconnaître sa version », les repères d'entretien et la FAQ.
   Un doute sur la version mène au choix de la version, jamais à une confirmation.
6. Vérifier les sorties : R1 pour une gamme, R8 pour une version, R2 seulement quand gamme et
   véhicule sont connus et l'offre valide. La matrice ne prévoit pas de sortie de R7 vers R3.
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
   `r8-diversity-check`.
4. En bas de page, trois questions fréquentes dont la réponse change selon le véhicule (Marwane,
   2026-12-23). Le contrat R8 n'autorise pas `FAQPage` : les afficher sans ce balisage tant que le
   07 n'a pas fait évoluer le contrat.
5. Orienter vers R1, R3 et R7 selon la matrice. R8 ne vend pas : ni prix, ni stock, ni promesse
   de compatibilité d'une pièce.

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
- Champs de la carte grise : les citer d'après le texte officiel. La puissance nette est P.2.
- Les questions de Google, de Search Console et des forums disent ce que les gens cherchent ; elles
  ne prouvent aucun fait. Les mesures internes ne vont pas dans le dossier, qui est public.
- Photo : la bonne génération, la licence et l'auteur notés dans `08-medias.md`.

## Contrôle avant remise

- [ ] Le dossier a été lu avant et `00-existant.md` est à jour.
- [ ] Identité vérifiée au catalogue ; champs incertains signalés.
- [ ] Chaque fait a sa source, ou « à confirmer ».
- [ ] Le texte répond à la question de cette page, pas à celle d'une page voisine.
- [ ] Rien n'est repris d'une autre marque ou d'une motorisation sœur.
- [ ] Relecture et circuit du §4 du skill faits ; le 07, le 10 et le 11 ont reçu leur part.
