# Maquette R3 — page conseil du filtre à huile (mandat KE)

Statut : proposition à valider par Marwane (décision 57). Rien n'est fusionné, rien n'est servi.

Ce dossier est sous `docs/audits/` parce que `docs/gammes/` n'existe pas sur `main` au
19 déc. 2026. Il se déplacera dans le dossier de la gamme quand celui-ci existera. Son nom
commence par `editorial-` : c'est le motif des dossiers éditoriaux déjà inscrit au registre
de propriété du dépôt (`docs/audits/editorial-*/**`), sans lequel la garde des nouveaux
fichiers refuse le dossier.

## 1. Critères de réception, fixés avant le premier rendu

Écrits le 19 déc. 2026, avant toute capture et avant toute modification du code.

**Niveau visé.** L3 : le build de la branche est rendu en entier sur la machine DEV, ses
loaders lisant le backend DEV en lecture seule. L4 (servi en PREPROD ou en PROD) est hors
mandat : la fusion et le tag sont réservés à Marwane.

**Risque.** Élevé : la route sert des pages indexées. La PR reste en brouillon ; elle ne
change rien à ce qui est servi.

**Pages observées.** `/blog-pieces-auto/conseils/filtre-a-huile`, et deux autres gammes R3
choisies pour leur forme différente : `plaquette-de-frein` (une section de liens META,
24 véhicules) et `bougie-d-allumage` (ni section garage, ni diagnostic, aucun véhicule).
Largeurs : 390, 1280 et 1440 px.

**A. Ce qui ne doit pas changer.** Un seul écart entre « avant » et « après », sur une seule
page ou une seule largeur, fait échouer la réception :

1. réponse HTTP 200 ;
2. `<title>`, meta description, canonical, robots et balises `og:` ;
3. H1 ;
4. ensemble des H2 et des H3 (leur texte ; seul leur ordre peut changer, et seulement
   comme le §3 l'annonce) ;
5. ensemble des ancres `id` des sections, et `#diagnostic-rapide` quand la gamme a un
   diagnostic ;
6. données structurées JSON-LD (comparées après tri des clés) ;
7. texte de chaque section (empreinte du texte, ancre par ancre) ;
8. liens du corps : tout lien retiré ou ajouté est listé au §4 ;
9. aucune erreur de console ni réponse ≥ 400 qui n'existait pas avant ;
10. aucun défilement horizontal à 390 px.

**B. Ce que la maquette doit montrer.** À 390, 1280 et 1440 px, l'ordre observé des blocs
est celui du §3. À 390 px, le premier bloc de contenu arrive avant les blocs annexes
(articles liés, fiche de référence).

**C. Code.** Un test unitaire de l'ordre des sections est vu rouge sans le changement, puis
vert. Lint, typecheck et tests unitaires du frontend sont verts en local. Le diff se limite
à la route conseil, à ses composants, à leurs tests et à ce dossier.

**D. Confidentialité.** Le diff ne contient ni identifiant de session, ni chemin de la
machine, ni lien vers un outil interne, ni mesure interne.

**Vérificateur.** `outils/capture.cjs` (captures et relevé JSON par page et par largeur) et
`outils/comparer.cjs` (comparaison des relevés « avant » et « après », critère par critère).

**Méthode de rendu.** Celle de la maquette R1 (#2210) : le build de la branche est servi par
`react-router-serve` sur un port local, derrière `outils/proxy-lecture.mjs`, qui envoie
`/img/*` et les GET `/api/*` au backend DEV et refuse toute écriture. « Avant » est le build
de `7c31fb060` (`origin/main`), « après » le build de la tête de la branche. Le service DEV
partagé n'est ni modifié ni redémarré.

## 2. La page servie aujourd'hui

Ordre des blocs observé sur `/blog-pieces-auto/conseils/filtre-a-huile` (build de
`7c31fb060`, contenu réel de la base DEV) :

| # | Bloc | Constat |
|---|---|---|
| 1 | Navigation du blog, hero orange (H1, date, durée, badges, lien « Voir les pièces compatibles → ») | écran 1 |
| 2 | Bouton « Retour au blog », grande carte image, tags | un écran entier avant tout contenu |
| 3 | Colonne latérale : sommaire, fiche de référence, « On vous propose » | à 390 px elle passe **avant** l'article |
| 4 | « Fonction du filtre à huile » (avant de commencer) | à 390 px : 2 818 px sous le haut de page |
| 5 | « L'essentiel en 7 points » | |
| 6 | Encart bleu « Besoin de cette pièce ? » | action commerciale avant le corps du guide |
| 7 | Quand changer, Comment choisir, Procédure, Remontage, Vérifications, Erreurs, Quand confier à un professionnel | chaque section a son en-tête en dégradé, d'une couleur différente |
| 8 | « Diagnostic rapide » | après « Quand confier à un professionnel » |
| 9 | Pièces à contrôler, Questions fréquentes | |
| 10 | Bandeau vert « pièce compatible avec votre véhicule », sources, bandeau vert « guide d'achat » | trois bandeaux à la suite |
| 11 | Partager et enregistrer | |
| 12 | Véhicules fréquemment concernés | à 390 px : 12 cartes empilées, 6 746 px de haut |
| 13 | « Continuer la lecture », pied de page | |

Hauteur de la page : 23 756 px à 390 px, 11 015 px à 1440 px.

## 3. Ordre des blocs proposé

| # | Bloc | Raison |
|---|---|---|
| 1 | Navigation du blog, hero (inchangés) | le lecteur sait où il est ; le H1, le title et la description ne bougent pas |
| 2 | Image de la pièce, en tête de l'article | elle illustre le guide au lieu d'occuper un écran seule |
| 3 | Sommaire : replié dans l'article sous 1024 px, colonne collante au-delà | accès direct à une section sans repousser le contenu |
| 4 | « Fonction du filtre à huile » (avant de commencer) | premier contenu utile ; à 390 px il arrive à 1 032 px au lieu de 2 818 px |
| 5 | « L'essentiel en 7 points » | réponse courte pour le lecteur pressé |
| 6 | « Quand changer » | première question du lecteur |
| 7 | « Diagnostic rapide » | le lecteur qui a un symptôme le trouve à côté des signes d'usure, avant le choix de la pièce et le démontage ; même place dans l'aperçu d'octobre (`docs/audits/editorial-filtre-huile-20261030/preview/apercu-r3.html`) |
| 8 | « Comment choisir » | avant de commander ; ses deux liens (compatibilité, guide d'achat) restent |
| 9 | « Procédure de remplacement », puis « Remontage » | l'ordre du geste |
| 10 | « Vérifications après remplacement » | contrôle en fin d'intervention |
| 11 | « Erreurs à éviter » | seul en-tête rouge de la page |
| 12 | « Quand confier le remplacement à un professionnel » | sortie pour le lecteur qui renonce à le faire seul |
| 13 | « Pièces à contrôler et à remplacer » | maillage vers les gammes voisines |
| 14 | « Questions fréquentes » | |
| 15 | Sources et responsabilité | |
| 16 | Bloc d'action unique : « Besoin de cette pièce ? » + guide d'achat | une seule action commerciale, après la lecture (rôle R3 : pas d'action commerciale en haut de page) |
| 17 | Articles associés (quand la gamme en a), tags, partager et enregistrer | annexes de l'article |
| 18 | Véhicules fréquemment concernés | en rangée défilante à 390 px, en grille au-delà |
| 19 | Fiche de référence et « On vous propose » | colonne de droite à partir de 1024 px ; après les véhicules en dessous |
| 20 | « Continuer la lecture », pied de page (inchangés) | |

Les blocs 4 à 14 gardent leur texte, leurs titres et leurs ancres. Une gamme qui n'a pas de
diagnostic ou pas de section « professionnel » garde l'ordre qu'elle a aujourd'hui
(`bougie-d-allumage` : ordre identique avant et après).

## 4. Ce qui change par rapport à la page servie

**Ordre.**
- « Diagnostic rapide » remonte après « Quand changer ». Rien d'autre ne bouge dans le corps.
- À 390 px, l'article passe avant la colonne latérale.
- Le bouton « Retour au blog », la grande carte image et les tags du haut disparaissent du
  haut de page : l'image entre dans l'article, les tags vont en fin d'article, le fil
  d'Ariane du hero mène déjà au blog.

**Apparence.**
- En-têtes de section : un fond navy uni partout, rouge pour « Erreurs à éviter » seulement,
  à la place d'un dégradé par type de section (bleu, ambre, vert, gris, rouge, ciel, violet…).
- Corps des sections sur fond blanc ou gris neutre ; puces vertes, numéros d'étape navy.
- Liens du texte en orange foncé (jeton `cta-700`), soulignés.
- Un seul bloc d'action en fin d'article, fond navy, bouton orange.
- Sur mobile : marges des cartes réduites, tableau du diagnostic resserré (trois colonnes
  lisibles à 390 px).

**Liens.** Relevé de `outils/comparer.cjs`, identique aux trois largeurs :

| Page | Liens retirés | Liens ajoutés |
|---|---|---|
| filtre-a-huile | 1 : bandeau vert « pièce compatible avec votre véhicule » → `/pieces/filtre-a-huile-7.html` | 11 ancres du sommaire replié (présentes dans le HTML à toutes les largeurs, affichées sous 1024 px) |
| plaquette-de-frein | 1 : même bandeau → `/pieces/plaquette-de-frein-402.html` | 11 ancres du sommaire replié |
| bougie-d-allumage | 1 : même bandeau → `/pieces/bougie-d-allumage-686.html` | 9 ancres du sommaire replié |

La page du filtre à huile garde quatre liens vers sa page catalogue au lieu de cinq : hero,
« Comment choisir », « Pièces à contrôler », bloc d'action final. L'encart bleu du haut est
déplacé en fin d'article, pas supprimé. Le bouton « Retour au blog » n'était pas un lien
(bouton sans `href`) : il n'apparaît donc pas dans le relevé.

**Ce qui ne change pas.** `<title>`, meta description, canonical, robots, `og:`, H1, textes,
titres, ancres, JSON-LD, URL : identiques (§7). Aucune écriture en base, aucun texte
nouveau, aucune image nouvelle.

**Autres gammes.** Le changement s'applique à toutes les pages conseil : la maquette R1
(#2210) n'a pas de mécanisme d'activation par gamme, et la décision 57 valide le type de
page une fois. La non-régression est prouvée sur deux autres gammes (§7).

## 5. Choix à valider par Marwane

1. Diagnostic rapide juste après « Quand changer » (aujourd'hui : après « Quand confier à un professionnel »). Proposé : oui.
2. « Vérifications » avant « Erreurs à éviter », comme aujourd'hui. Proposé : oui, garder l'ordre servi.
3. « L'essentiel en 7 points » gardé juste après le premier bloc. Proposé : oui.
4. Une seule action catalogue, en fin d'article ; l'encart bleu du haut et le bandeau vert du bas disparaissent (quatre liens vers la page catalogue au lieu de cinq). Proposé : oui.
5. En-têtes de section navy, rouge réservé aux erreurs, à la place d'un dégradé de couleur différente par section. Proposé : oui.
6. Hero laissé en orange dans cette PR (composant partagé avec les guides d'achat). Le passer en navy ? Proposé : oui, dans un lot séparé qui traite aussi les guides d'achat.
7. Sur mobile, l'article avant la fiche de référence et les articles proposés. Proposé : oui.
8. Sur mobile, sommaire replié par défaut. Proposé : oui.
9. Sur mobile, véhicules en rangée défilante au lieu de douze cartes empilées. Proposé : oui.
10. Retrait du bouton « Retour au blog » et de la grande carte image du haut de page. Proposé : oui.

## 6. Captures

Rendu sur la machine DEV, contenu réel de la base DEV, aucun texte de remplissage.
« page » = page entière ; « écran 1 » = ce que voit le lecteur à l'arrivée.

| Page | Largeur | Avant | Après |
|---|---|---|---|
| filtre-a-huile | 390 px | [page](captures/avant-filtre-a-huile-390-page.webp) · [écran 1](captures/avant-filtre-a-huile-390-ecran1.webp) | [page](captures/apres-filtre-a-huile-390-page.webp) · [écran 1](captures/apres-filtre-a-huile-390-ecran1.webp) |
| filtre-a-huile | 1280 px | [page](captures/avant-filtre-a-huile-1280-page.webp) · [écran 1](captures/avant-filtre-a-huile-1280-ecran1.webp) | [page](captures/apres-filtre-a-huile-1280-page.webp) · [écran 1](captures/apres-filtre-a-huile-1280-ecran1.webp) |
| filtre-a-huile | 1440 px | [page](captures/avant-filtre-a-huile-1440-page.webp) · [écran 1](captures/avant-filtre-a-huile-1440-ecran1.webp) | [page](captures/apres-filtre-a-huile-1440-page.webp) · [écran 1](captures/apres-filtre-a-huile-1440-ecran1.webp) |
| plaquette-de-frein | 390 px | [page](captures/avant-plaquette-de-frein-390-page.webp) | [page](captures/apres-plaquette-de-frein-390-page.webp) |
| plaquette-de-frein | 1280 px | [page](captures/avant-plaquette-de-frein-1280-page.webp) | [page](captures/apres-plaquette-de-frein-1280-page.webp) |
| bougie-d-allumage | 390 px | [page](captures/avant-bougie-d-allumage-390-page.webp) | [page](captures/apres-bougie-d-allumage-390-page.webp) |
| bougie-d-allumage | 1280 px | [page](captures/avant-bougie-d-allumage-1280-page.webp) | [page](captures/apres-bougie-d-allumage-1280-page.webp) |

Les captures de page entière neutralisent deux réglages du site, pour la capture seulement :
les éléments collants (en-tête, sommaire) sont remis dans le flux, et les blocs à rendu
différé sont forcés. Sans cela, une capture de 10 000 px de haut peint l'en-tête au milieu
de la page. Les captures « écran 1 » sont prises avant, avec le rendu réel. À 390 px, la
barre de navigation basse du site (élément fixe) reste peinte une fois vers 1 140 px, à
l'identique avant et après.

## 7. Réception

**Preuve.**

| Champ | Valeur |
|---|---|
| Commit observé | « avant » : `7c31fb060` ; « après » : `a894a74d0` (build fait à 22:59 UTC sur l'arbre de travail, commité ensuite sans autre modification des sources) ; première série, avant les corrections du §7 bis : `36a396033` |
| Environnement | machine DEV ; build servi par `react-router-serve`, loaders lisant le backend DEV ; Chromium de Playwright 1.61.1 |
| Configuration utile | `NODE_ENV=production`, `INTERNAL_API_BASE_URL` pointant sur le backend DEV ; proxy `outils/proxy-lecture.mjs` (GET seulement, toute écriture refusée) |
| Scénario | `outils/capture.cjs` sur 3 pages × 3 largeurs pour chaque build, puis `outils/comparer.cjs` sur les deux séries de relevés |
| Attendu | critères A, B, C et D du §1 |
| Observé | ci-dessous |
| Date UTC | 19 déc. 2026 : captures « avant » 21:56 ; « après » refaites de 23:00 à 23:03, après les corrections P45 et P46 (E), comparaison 23:03 ; première série « après » : 22:01 |

**A. Invariants.** `comparer.cjs` sort en code 0 : sur les trois pages, 9 invariants sur 9
à 390 px, 8 sur 8 à 1280 et à 1440 px (A.10 ne s'applique qu'à 390 px). A.8 : liens du §4.
Chaque rendu répond 200, sans erreur de console. Trois requêtes d'écriture par rendu sont
refusées par le proxy, avant comme après : deux balises de mesure de performance et une
d'attribution (`POST /api/seo/cwv/beacon`, `POST /api/attribution/landing`).
Détail : [captures/comparaison-avant-apres.json](captures/comparaison-avant-apres.json).

**B. Ordre observé (filtre à huile), position du titre en px depuis le haut de page.**

| Bloc | 390 px avant | 390 px après | 1440 px avant | 1440 px après |
|---|---|---|---|---|
| H1 | 562 | 562 | 361 | 361 |
| Sommaire | 1 357 (déplié) | replié dans l'article | 1 118 | 583 |
| Fonction du filtre à huile | 2 818 | 1 032 | 1 178 | 916 |
| L'essentiel en 7 points | 3 533 | 1 616 | 1 557 | 1 294 |
| Quand changer | 5 311 | 2 888 | 2 453 | 2 069 |
| Diagnostic rapide | 12 168 | 3 324 | 6 129 | 2 455 |
| Comment choisir | 5 942 | 4 025 | 2 832 | 2 990 |
| Procédure de remplacement | 6 683 | 4 628 | 3 349 | 3 496 |
| Remontage | 7 736 | 5 428 | 3 806 | 3 951 |
| Vérifications | 9 148 | 6 524 | 4 678 | 4 798 |
| Erreurs à éviter | 10 378 | 7 515 | 5 228 | 5 359 |
| Quand confier à un professionnel | 11 580 | 8 467 | 5 775 | 5 905 |
| Pièces à contrôler | 13 218 | 8 914 | 6 678 | 6 234 |
| Questions fréquentes | 13 888 | 9 537 | 7 094 | 6 667 |
| Véhicules | 15 653 | 11 111 | 8 135 | 7 835 |
| On vous propose | 2 125 | 12 170 | 1 946 | 1 411 |
| Continuer la lecture | 22 400 | 12 844 | 10 188 | 9 888 |

L'ordre « après » est celui du §3 aux trois largeurs. À 390 px, le premier bloc de contenu
arrive à 1 032 px, avant la fiche de référence et les articles proposés (12 170 px).

**Hauteur de page, en px.**

| Page | 390 avant | 390 après | 1280 avant | 1280 après | 1440 avant | 1440 après |
|---|---|---|---|---|---|---|
| filtre-a-huile | 23 756 | 14 176 | 11 024 | 10 716 | 11 015 | 10 707 |
| plaquette-de-frein | 27 538 | 16 337 | 11 486 | 11 112 | 11 476 | 11 102 |
| bougie-d-allumage | 18 851 | 15 051 | 9 223 | 8 885 | 9 213 | 8 875 |

Aucun défilement horizontal à 390 px (largeur du contenu égale à la largeur de l'écran).
Nœuds du DOM : 1 880 → 1 901 (filtre), 1 852 → 1 873 (plaquette), 1 199 → 1 216 (bougie).

**C. Code.**
- `frontend/tests/unit/conseil-section-order.test.ts` : 4 échecs sans la fonction
  d'ordre, 1 échec sur 4 avec l'ordre d'origine, 4 réussites avec l'ordre proposé.
- `npm run lint` : 0 erreur (80 avertissements, tous dans des fichiers que la PR ne touche
  pas) ; ESLint sur les seuls fichiers touchés : aucune sortie.
- `npm run typecheck` : 0 erreur.
- `npm test` : 165 fichiers, 1 879 tests réussis.
- Diff : la route conseil, ses composants (`components/blog/conseil/`,
  `components/guide/`, `components/blog/VehicleCarousel.tsx`), trois classes de texte de
  `global.css` propres à cette page, le test et ce dossier.

**D. Confidentialité.** Recherche sur le diff complet : aucun identifiant de session, aucun
chemin de la machine, aucun lien vers un outil interne. Seule adresse présente : la boucle
locale, dans `outils/proxy-lecture.mjs`.

**E. P45 et P46 du journal des principes.** Contrôle ajouté après la première réception, sur
le relevé du département 05 ; les critères A à D ne changent pas.
- P46 (aucune valeur écrite en dur) : les deux couleurs écrites en dur dans `global.css`
  (fond vert des puces, bordure des éléments de liste) lisent les jetons existants
  `--am-color-semantic-success` et `--am-color-neutral-100`, de mêmes valeurs. Aucun jeton créé.
- P45 (texte de 12 px au minimum) : cinq classes de 10 ou 11 px passent à `text-xs`
  (12 px) : libellés de « L'essentiel », bandeau à trois colonnes des alertes, en-têtes du
  tableau de diagnostic sous 640 px, ligne « Sources » des cartes (`GuideCard` et
  `ConseilSections`). Aucun appelant hors de la page conseil ne passe de sources à
  `GuideCard` : les guides d'achat ne changent pas.
- Recherche sur le diff du frontend, lignes ajoutées et lignes de contexte : aucune couleur
  hexadécimale, aucun `text-[10px]`, aucun `text-[11px]`. Hors du frontend, le diff garde une
  valeur hexadécimale : le fond blanc de la toile d'assemblage des captures, dans
  `outils/capture.cjs`, qui n'est pas une valeur d'interface.
- Effet sur le rendu, mesuré entre les deux séries « après » : à 390 px la page s'allonge
  (filtre à huile 14 126 → 14 176 px, plaquette de frein 16 176 → 16 337, bougie d'allumage
  15 035 → 15 051) ; à 1280 et 1440 px, hauteur de page et position des titres identiques.
  Titres, textes, liens, JSON-LD et nombre de nœuds identiques. À 390 px, dans « Erreurs à
  éviter », le libellé « Erreur courante » du bandeau passe sur deux lignes, sans débordement.
- Les invariants A et l'ordre B ci-dessus sont ceux de la seconde série.

**Niveau.** L3 atteint sur DEV pour les critères du §1. L4 bloqué par construction :
validation, sortie du brouillon, fusion et tag sont réservés à Marwane.

**Limites de la preuve.**
- Deux premières séries de captures ont été écartées : l'outil défilait trop vite pour le
  bloc véhicules à rendu différé (un vide de 400 px), puis peignait les éléments collants au
  milieu de la page. `capture.cjs` a été corrigé deux fois ; les mesures de ce document
  viennent de la dernière série, prise avec le même outil pour « avant » et « après ».
- Les critères A à D sont ceux fixés au §1 avant le premier rendu ; aucun n'a été modifié.
- La vérification est celle de l'auteur du changement. Une relecture indépendante peut
  rejouer les commandes du §9.
- Pas de mesure de performance (LCP, INP, CLS) : hors des critères fixés.
- Trois gammes sur l'ensemble des pages conseil : les formes non observées (gamme sans
  aucune section conseil, rendue par le repli « article ») ne sont couvertes que par le
  typecheck et les tests.

## 8. À signaler

**Dépendances et chevauchements.**
- #2407 (contenu et médias R3) modifie aussi `components/blog/conseil/ConseilSections.tsx`.
  La maquette n'en dépend pas, mais la seconde des deux PR à passer dans le train aura un
  conflit à résoudre dans ce fichier.
- L'ordre des sections existe à deux endroits : le backend (`CANONICAL_ORDER` de
  `backend/src/modules/blog/utils/html-normalize.utils.ts`) sert encore le diagnostic après
  « professionnel », et la route réordonne à l'affichage. Le JSON-LD suit l'ordre du
  backend. Si le choix 1 est validé, le backend est à aligner dans un lot du 07, et le tri
  d'affichage devient alors sans effet.

**Apparence laissée en l'état** (composants partagés avec d'autres types de page, hors
périmètre) : hero orange et son lien texte (`HeroBlog`, partagé avec les guides d'achat),
les deux liens bleus de « Comment choisir » (`SoftCTA`), le titre « 📑 Sommaire » de la
colonne (`TableOfContents`), la barre partager et enregistrer, « On vous propose »,
« Continuer la lecture ». Les cartes du bloc véhicules gardent leurs couleurs bleues ; à
1440 px leurs libellés « Puissance » et « Carburant » se chevauchent et la pastille de
dates est blanche sur blanc. Ces deux défauts existent sur la page servie.

**Tailles de texte sous 12 px laissées en l'état** (hors du diff, à traiter par le 05) :
- la coche des puces vertes (`font-size: 0.65rem` dans `global.css`, règle déjà sur `main`) ;
- l'infobulle du glossaire (`components/guide/GlossaryTooltip.tsx`), que la page conseil
  utilise et que cette PR ne touche pas ;
- trois composants des guides d'achat (`R6CriteriaTable`, `R6SourcesBlock`,
  `R6InternalLinks`), hors de la page conseil.

**Contenu servi, hors périmètre de la maquette** (pour le 06 et le 07 ; il se corrige par la
fiche WIKI et la boucle, décision 57) :
- du texte en anglais et des marqueurs Markdown bruts (`#`, `##`) dans « Fonction du
  filtre à huile », « Procédure de remplacement » et « L'essentiel » ;
- la colonne « Action » du diagnostic répète le symptôme ;
- titres au pluriel fautif (« les filtre à huile »), apostrophes et accents manquants
  (« d huile », « filtre d habitacle », « impuretes ») ;
- « L'essentiel en 7 points » reprend la première phrase de sept sections, d'où des
  répétitions ;
- le lien du guide d'achat est libellé avec le titre de la page (« Consultez le guide
  d'achat Comment changer un filtre à huile ») ;
- le titre du bloc véhicules écrit « Filtre a huile » sans accent.

## 9. Rejouer

Depuis la racine du dépôt, sur une machine qui a un backend DEV en lecture :

1. construire le frontend (`npx react-router build` dans `frontend/`) et le servir avec
   `react-router-serve` ;
2. lancer `node docs/audits/editorial-maquette-r3-filtre-a-huile-20261219/outils/proxy-lecture.mjs`
   (variables `LISTEN`, `APP`, `DEV` : ports du proxy, du build servi et du backend) ;
3. `node docs/audits/editorial-maquette-r3-filtre-a-huile-20261219/outils/capture.cjs <url du proxy> apres <dossier> filtre-a-huile,plaquette-de-frein,bougie-d-allumage` ;
4. refaire 1 à 3 avec le build de `7c31fb060` et le libellé `avant` ;
5. `node docs/audits/editorial-maquette-r3-filtre-a-huile-20261219/outils/comparer.cjs <dossier> filtre-a-huile,plaquette-de-frein,bougie-d-allumage`.
