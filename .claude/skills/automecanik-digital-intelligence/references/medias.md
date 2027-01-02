# Médias : recherche, conception, production

Trois modes distincts ; la mission fixe le mode (SKILL.md §2). Une collecte seule ne déclenche
jamais de production. Contenu accepté, rendu accepté et publication autorisée sont trois étapes
distinctes ; la publication revient à Marwane, toujours.

Les responsabilités des §3 à 5 suivent IX-3 (#2361 en revue). Aucune habilitation supplémentaire.

## 1. Les trois modes

| Mode | Fait | Sortie | Ne fait pas |
|---|---|---|---|
| Recherche et analyse | lit les médias existants (site, concurrents, vidéos, réseaux) | rapport : ce que montre chaque média, sa source, ses droits, sa qualité, le besoin couvert | aucun brief, aucun rendu ; schémas seulement, jamais de texte ou de média repris (décision 42) |
| Conception | brief, script, storyboard | fichiers dans le dossier de mission | aucun rendu, aucune publication |
| Production | rend le média : image, vidéo, carrousel, autre média original | fichiers rendus en DEV, manifeste (outil, commit, entrées, empreintes sha256), revue « marque », non publiés | aucune publication, aucun appel payant, aucune installation |

Production : seulement si le mandat l'autorise. La session va jusqu'au fichier rendu quand un
outil existant le permet ; elle ne s'arrête pas au brief par prudence. Pour une capacité payante,
à installer ou non prouvée, la mission s'arrête au mode conception et écrit le motif.

## 2. Capacités existantes (relevé du 2026-12-12, à revérifier avant usage)

Niveaux selon `capability-acceptance` (L0 documentée … L4 opérationnelle). Renvoi, pas copie.

| Capacité | Où | Niveau prouvé | Usage par le skill |
|---|---|---|---|
| Rendu vidéo Remotion | `services/remotion-renderer/` (compositions sous `src/compositions/`) | L3 pour un rendu local en DEV, attesté par `workspaces/marketing/fafa-media-factory/manifests/renders/fafa-plaquettes-frein-001.json` (MP4 muet 38 s, 9:16, empreinte notée) ; service HTTP non servi en DEV | production vidéo par rendu local, sans installation : dépendances absentes ⇒ conception, motif écrit. Corrections ouvertes à vérifier avant usage : #2345 (commande de rendu), #2353 (texte dit et texte affiché) |
| Fabrique média du backend | `backend/src/modules/media-factory/`, drapeau `MEDIA_FACTORY_ENABLED` (`media-factory.flag.ts`, éteint par défaut) | L1, module non chargé en DEV (drapeau absent) ; tests unitaires présents | lire seulement ; ne jamais activer le drapeau (GO de Marwane) |
| Voix de synthèse | `media-factory/services/tts.service.ts` (Azure Speech, clé requise) | payant, non prouvé | hors production ; rendu muet à la place, comme le précédent ci-dessus |
| Générateurs d'images ou de vidéos externes | `workspaces/marketing/fafa-media-factory/prompts/higgsfield/` | payant (crédits), connecteur en lecture seule | conception seulement (prompts), jamais d'appel |
| Images fabriquées par Codex | abonnement de Marwane, demande écrite par le 08 (§7, « Image fabriquée ») | non prouvé (L0) | une vraie photo de départ permise par le §7, avec sa description, ou une description seule pour une pièce neuve ; jamais la photo d’un concurrent ni d’un article vendu ; aucun service payant en plus |
| Images fixes et carrousels | aucun chemin dédié ; candidats existants : image fixe d'une composition Remotion, capture d'un rendu HTML par Playwright (déjà présent dans le dépôt) | non prouvé (L0) | la mission autorisée essaie le candidat en DEV sans installation : réussi ⇒ preuve et fichiers ; échoué ⇒ conception, motif écrit |
| Skills de la fabrique | `workspaces/marketing/.claude/skills/` : `creative-pattern-extractor` (analyse), `fafa-script-generator` (script), `fafa-remotion-template-planner` (composition et charge de rendu), `fafa-video-prompt-builder` (prompts), `fafa-brand-safety-reviewer` (gates G1–G7) | L0 (instructions) ; chargés depuis `workspaces/marketing/` | lire le SKILL.md concerné et le suivre, ne pas le recopier |
| Gates vidéo | `backend/src/modules/media-factory/services/video-gates.service.ts` | L1 (tests unitaires présents) | revue par `fafa-brand-safety-reviewer`, verdict proposé, jamais un drapeau d'approbation |
| Contrôle « marque » (décision 45) | `backend/src/modules/marketing/services/brand-compliance-gate.service.ts`, règles en table `__marketing_brand_rules` | L1 (module chargé) ; nombre de règles en base non relu | tout média produit le passe avant présentation ; non exécutable ⇒ le dire, revue G1–G7 à la place |
| Design system | `packages/design-tokens/` (`@fafa/design-tokens`, consommé par le frontend), skill `frontend-design` | L1 | couleurs, typographie et gabarits des visuels ; aucun token inventé |
| Pilotage vidéo du 08 | skill `automecanik-video` (greffon, hors dépôt) | L0 | brief et dossier vidéo du 08 |

## 3. Images

Départements : le 06 exprime le besoin ; le 08 produit les images éditoriales et générées et tient
inventaire, sources et fichiers ; le 07 garde emplacements, prompts et écran `admin.r1-images`
(décision 316). Droits : le 10 fournit ceux des images fournisseurs, le 18 les qualifie, le 08 tient
le registre (décision 319).

- Analyser des images existantes, pas seulement écrire des prompts. Pour chaque image : ce
  qu'elle montre, le besoin, la source, la provenance, les droits, l'usage prévu, la qualité.
- Images produit : celles des pièces vendues sur le site (décision 165), voie d'import existante.
- Une image générée ou composée n'est ni une preuve ni une photo de la pièce ; pas de fausse
  référence visible.
- Charte : contrôle « marque » (décision 45), design tokens, skill `brand-design-system` (greffon).

## 4. Vidéos

**Volet vidéo et étude préalable des pages de gamme R1/R3.** Pour une image seule, suivre le §7.
Après identification du rôle et du `pg_id`, reprendre le dossier, les refus et les briefs
existants (§6). Avant le plan de page, le script ou le découpage du film, étudier les meilleures
vidéos selon [gamme §2](gamme.md) avec le skill marketing `creative-pattern-extractor`.
Justifier la sélection par la pertinence pour le lecteur, les vues datées et la lisibilité du geste.
Reprendre les observations encore valides. Une vidéo inaccessible reste signalée et ne compte pas.
Noter dans [08-medias.md](gabarit-dossier.md) le moment vu et l’idée utile, avec nos mots.
Ne jamais extraire une image pour la réutiliser, la publier ou la donner à Codex, même sous licence libre.

Le 08 crée une vidéo originale. Choisir le rythme, le geste et la progression d'après les vidéos
étudiées. Une image observée peut aussi inspirer le cadrage d’une scène. Créer son propre script,
ses plans et ses images clés. Ne pas reproduire le montage source. Les références du film peuvent
être identiques à celles des blocs, différentes ou partiellement communes. Aucune image de page
n’est requise pour le film. Aucun rendu vidéo n’est requis pour une image de page.

Depuis la racine, contrôler l’étude avant le plan, puis les scènes avant le rendu vidéo autorisé.

```sh
node .claude/skills/automecanik-digital-intelligence/scripts/verifier-medias.mjs --etude <dossier>
node .claude/skills/automecanik-digital-intelligence/scripts/verifier-medias.mjs --avant-rendu <dossier>
```

Le 08 montre à Marwane le découpage et les images clés originales avant rendu.
Le contrôle recoupe les plans, les scènes et l’inventaire de `00-existant.md`, même
si le film ne reprend aucune image de page. Une capture, une photo refusée ou
retirée et leurs dérivés sont exclus des blocs, des photos de départ et des images clés.
Si une scène utilise une photo de départ, consigner le fichier ou l’adresse, son empreinte
et ses droits selon le §7 et le [gabarit](gabarit-dossier.md). Le 08 vérifie que la photo
déclarée correspond bien au fichier fourni. Le contrôle ne détecte pas une source omise.
Un échec suspend la conception ou le rendu concerné. La collecte reste possible. Conserver le texte
et les alertes. Respecter les exceptions de [pages-r.md](pages-r.md) pour le titre seul et
la correction urgente d’un passage dangereux. Aucun résultat de ce contrôle ne vaut accord.

- Département 08 ; vidéo courte (30 à 60 s) par gamme promue, script limité aux affirmations à
  deux domaines, forme inspirée des schémas, publication d'abord en YouTube Shorts et sur la page
  de la gamme, validée par Marwane (décision 43).
- Un geste de sécurité montré passe par la qualification du 11.
- Avant de remettre le film, vérifier et noter sa qualité mécanique (gestes, pièce, ordre), visuelle et éditoriale.

**SEO YouTube.** Partir d'une question documentée (Search Console, recherches YouTube Studio, suggestions
déjà collectées, retours anonymisés) avec sa provenance ; une suggestion n'est pas un volume.

1. Chercher une vidéo, un script ou un brief de la gamme dans `fafa-media-factory` : s'il répond, le
   mettre à jour au lieu d'en créer un autre.
2. Remplir le bloc `youtube` de `governance/video-brief.schema.json` ; valider avec le schéma. Vidéo
   longue et Short sont deux briefs. Un Short renvoie à la vidéo associée ou au profil.
3. Mesures à J+7 et J+28, UTM et lecture : `manifests/metrics/README.md` de la fabrique. UTM pour les
   liens externes seulement, jamais dans le maillage du site.

## 5. Réseaux sociaux

Départements : le 04 tient comptes, calendrier et publications hors vidéo ; le 08, la vidéo et ses
déclinaisons ; le 05 contrôle ; le 09 lit les signaux ; Marwane valide chaque publication (décision
317). Carrousel : produit par le 08, publié par le 04 (décision 318).

- Comptes existants (décision 65). Les réseaux sont des **signaux** (questions, formats, angles) ;
  la popularité ne valide rien.
- Un carrousel ou une maquette de publication rendus restent des fichiers en DEV ; pas de
  hashtag trompeur.
- Schémas d'inspiration, jamais de texte ou de média repris (décision 42).

## 6. Création, amélioration ou revue d’un article R1 ou R3

1. Dès le relevé, retrouver le dossier unique du 06 par `pg_id` Massdoc. Vérifier le
   statut et l’application, jamais par simple homonymie. Distinguer le texte long
   `sg_content`, les widgets `r1s_*`, les sections conseil, les lecteurs et les actifs.
   Une piste lexicale ne prouve aucune demande. Vérifier aussi les droits, les refus,
   les attentes et les versions approuvées. Garder exclus les clichés PURFLUX refusés
   et les figures écartées de FH-004, même recadrés ou dégriffés.
2. Au plan puis à la relecture, partir de la question sourcée et du passage exact.
   Quel détail le lecteur verra-t-il, quelle erreur évitera-t-il, que saura-t-il faire ?
   Comparer au texte seul, donnée structurée et exercice accessible compris. Sans gain,
   lecteur ou preuve suffisante, conserver le texte et préciser ce qui manque. Sinon
   privilégier le réemploi, puis le brief. Un plafond de médias ne crée aucun quota.
   Ce choix se fait et s’écrit emplacement par emplacement (§7), dans le bloc `json medias`. Un
   emplacement oublié n’est pas un choix. Page sans aucune image : [pages-r.md](pages-r.md),
   « Images et relevé Google ».
3. **R1, sélectionner**. Après le sélecteur, au critère de choix, montrer seulement
   les variantes établies, fixations, côté, dimensions ou contenu livré pertinents.
   Conserver le véhicule sélectionné (jamais une photo de véhicule), rendre le doute explicite et ne poursuivre vers R2 qu’après
   sélection justifiée. Ni présélection, ni compatibilité déduite d’une photo, ni tutoriel.
4. **R3, contrôler**. Placer le repère près du passage. Séparer observation, hypothèses,
   vérification et limites. Garder les alertes et consignes critiques visibles sans média.
   Ne pas répéter le comparatif R1, imposer l’achat ou généraliser couple, intervalle,
   cause, référence, emplacement ou geste. Préserver #diagnostic-rapide et /diagnostic-auto.
5. **Image**. Photo autorisée de la référence pour le produit vendu. Image fabriquée
   par IA : seulement dans les conditions du §7. Une seule variante établie suffit pour
   une vue unique. Décrire les indices, le cadrage et les contours à préserver sur mobile.
   Pour un geste ou emplacement, exiger application identifiée, vue d’ensemble avec repère fixe
   et détail concordant du même montage. L’application et la vue où le véhicule se reconnaît
   restent dans le dossier privé (§7). Sinon garder le texte et rédiger un brief de prise de vue.
   Aucun compartiment moteur par défaut, coupe fictive ou classement qualitatif supposé.
   Flèches, libellés, dimensions, prix et alertes dans l’interface accessible, jamais
   à la fois exigés et interdits dans le visuel. OG reste hors du corps de l’article.
   Le choix de l’image d’un bloc suit le §7.
6. **Vidéo**. Justifier ce que révèle la durée, une évolution ou une suite de gestes.
   Montrer le problème, le choix ou geste, le détail décisif, le doute et la suite.
   Écarter les diaporamas décoratifs. Pour chaque scène documenter durée, vue, texte,
   preuve et droits. Affiche, lecture volontaire, commandes, compréhension sans son,
   transcription, sous-titres si paroles, contrôle mobile et texte autonome. Respecter
   le canon Fafa, sans inventer voix ou apparence, et les qualifications du 08 et du 11.
   Examen, conception, production et diffusion conservent leurs accords distincts.

### Contrôle privé avant remise

Dans `00-existant.md`, inventorier les décisions documentées dans un unique bloc
délimité par trois accents graves, ouvert par `json medias` sur la même ligne.
Utiliser une liste JSON. Ne pas réécrire les décisions antérieures. Sans bloc
historique, vérifier manuellement l’existant avant toute proposition.
Passer la liste candidate de même forme sur l’entrée standard, depuis la racine,
à `node .claude/skills/automecanik-digital-intelligence/scripts/verifier-medias.mjs <dossier>`.
Le contrôle lit aussi `mesures.json`. En l’absence de contrôle exécutable, signaler
la limite et conserver le texte. Lire le résultat pour la relecture et le résumer
dans `06-remise.md`, hors texte public, contrat article et rapport QA strict.

- Par usage renseigner `pg_id`, `role` (R1 ou R3), `section`, `intention`, `application`,
  `question`, `sources` (liste de `{id,version}`), `choix` (texte, garder, image ou video),
  `motif`, `vigilance`, `action` et `test` lecteur. Pour le texte préciser le
  `manque` éventuel. Pour une autre forme non publiée, garder le texte et décrire le brief.
- Pour un média, relever `actif` (identifiant), `original` et `fichier` (SHA-256 du parent
  et de la variante), `statut` (approuve, refuse ou attente), `droits` (verifies ou inconnus),
  `stale` si signalé (réexamen sans retrait de l’approbation),
  `disponible`, `lecteur` (booléens vérifiés), `detail`, `erreur`, `alt`, `legende`,
  `annotations` (interface). Si `comparaison`, renseigner `variantes`. Si `localisation`,
  fournir `repere` et confirmer `memeMontage`. Vidéo selon les champs du
  [contrôle](../scripts/verifier-medias.mjs). Une déclaration ne remplace aucune preuve.
- Regrouper les besoins équivalents entre sections et rôles. Recadrage et compression
  gardent leur filiation. Une ressemblance ne justifie ni fusion ni suppression. À décision inchangée réutiliser sa provenance
  sans écriture, tâche ou coût. Sur changement revoir seulement l’usage dépendant.
  Même original à deux emplacements, R1 et R3 réunies : refusé, même recadré (§7).
  Avant la remise, inscrire dans le bloc le choix de chaque emplacement, `section` portant son nom
  (R1 : HERO, TYPES ; R3 : HERO, S1, S2, S3, S4_DEPOSE, S4_REPOSE), en `attente` tant que Marwane n’a pas répondu.
  Le contrôle ne valide aucun nouvel usage. Ne jamais promouvoir une URL, réinitialiser
  un statut, écraser une approbation, forcer une sélection ou lancer une génération.

## 7. L’image d’un bloc R1 ou R3

Règle unique pour les images de bloc. Elle reprend le brief images du filtre à huile (Space, 2 novembre au
10 décembre 2026), les cadrages utiles des prompts R1 et R3 et les demandes de Marwane des 23
et 24 décembre 2026. Demander d’abord si un média sert (§6). **Volet image.** Choisir la référence
qui explique le mieux ce bloc, indépendamment du film. Pour préparer une image seule,
contrôler le relevé de ses inspirations avant le brief avec
`node .claude/skills/automecanik-digital-intelligence/scripts/verifier-medias.mjs --etude-images <dossier>`.
Une seule observation documentée d’image ou de vidéo suffit pour ce brief, sans
les champs `selection` et `arret`. Les références réelles ci-dessous restent exigées.
La remise de page et le film exigent toujours l’étude complète de la gamme.
Chaque image montre ce que le texte du bloc explique ; hors sujet, elle se retire.
Pour chaque image, même gardée, relier le passage exact et le détail visible à une idée de
cadrage issue d’une image ou d’une vidéo observée. Décrire l’idée à Codex avec ses propres mots.
L’inspiration ne devient jamais automatiquement une photo de départ. Seule la procédure
« Image fabriquée » autorise une photo de départ et vérifie ses droits séparément. Le 06 relit le sens, le 08 vérifie la provenance et le fichier.
Le 07 vérifie le placement sur la page du bon rôle à 390 et 1440 px, dans le circuit autorisé.
Si le montage manque, signaler « intégration non vérifiée » et conserver les preuves en privé.

### Aucun véhicule

« Sur une page gamme on ne montre pas un véhicule » (Marwane, 23 décembre 2026, 20:01 UTC). Le code le
porte déjà pour R1 : `no_vehicle_photos`, `backend/src/config/r1-media-rules.constants.ts`.

- Ni voiture, ni habitacle, ni compartiment moteur reconnaissable. Aucun modèle dans la légende ou le
  texte alternatif, aucune référence présentée comme celle d’un modèle.
- Les cartes du sélecteur et des véhicules compatibles ne sont pas des images de bloc. Les photos de
  véhicules vont en R8.
- Cadrer un geste serré sur la pièce et les mains. S’il ne se comprend qu’avec le véhicule, garder le texte.
- Même règle pour la vidéo d’une gamme.

### Quel emplacement, quel cadrage

Une photo entre par un emplacement existant, jamais par le code : `__seo_r1_image_prompts` et
`__seo_r3_image_prompts`, écrans et API d’administration du 07. Un bloc sans emplacement (R3 S6 ou S7, par exemple) se signale au 07.
Un bloc peut exister en base sans s’afficher : vérifier chaque image sur la page rendue.
Le dépôt R1 remplace le fichier servi et peut le sélectionner aussitôt : ne pas s’en servir pour un essai.

| Emplacement | L’image montre |
|---|---|
| R1 HERO | la pièce, neuve de préférence, trois quarts, contour entier, fond uni |
| R1 TYPES | chaque type établi, même angle, même échelle, même fond, contours entiers sur mobile |
| R1 PRICE | rien : prix et qualité restent du texte |
| R1 LOCATION | rien : l’emplacement dépend du moteur, garder le texte |
| R1 OG | nom de la gamme et pièce, neuve de préférence, sans prix ni délai ; hors du corps de la page |
| R3 HERO | la pièce ou le geste du guide |
| R3 S1 | le rôle de la pièce : en place, en gros plan |
| R3 S2 | un signe d’usure nommé, en gros plan, pièce reconnaissable, fond neutre |
| R3 S3 | ce qui se compare avant montage : fixation, joint, mesures |
| R3 S4_DEPOSE | la zone à regarder sur la pièce déposée, par exemple le joint |
| R3 S4_REPOSE | un geste de la pose, la main et la pièce |

| Type | Cadrage | Elle ne prouve pas |
|---|---|---|
| pièce | face utile, contour entier | la compatibilité |
| contenu livré | toutes les pièces de la boîte, à plat | le contenu des autres références, ni qu’un joint est fourni |
| démontage | la zone à regarder, l’ancien joint | l’emplacement, le couple ou le nombre de tours sur un autre montage |
| remontage | un seul geste, la main et la pièce | l’emplacement, le couple ou le nombre de tours sur un autre montage |
| panne | le signe visible, en gros plan | la cause |
| usure | la face usée, en gros plan, à côté de la neuve si possible | l’épaisseur restante, la cause |
| voyant | le symbole, dessiné par la page | la cause |
| diagnostic | le constat et le point à contrôler | le résultat du contrôle |
| erreur à éviter | bon et mauvais état côte à côte | que l’erreur explique le symptôme |
| intervalle | sans image : donnée de la page | — |

Une image par question, sans quota. **Une image ne sert qu’une fois** pour la page gamme et la page conseils
réunies, même recadrée (Marwane, 31 décembre 2026, 20:02 UTC). L’image de partage (OG) n’est pas
comptée ; les autres contrôles valent pour elle. En double, le contrôle garde l’usage approuvé, sinon celui de R1.

**Neuf ou non, selon le cas.** « neuf et pour certain cas uniquement soyez intelligent au lieu appliquer a la
lettre » (Marwane, 24 décembre 2026, 12:40 UTC ; précise sa demande du 23 décembre, 20:58 UTC). Là où le client
compare la pièce à acheter (« types », « choisir »), prendre une photo neuve quand elle existe. Sinon, une
photo claire de la pièce déposée ou en place, jamais dite neuve, ni en légende ni en texte alternatif. Ne pas
laisser un emplacement vide pour ce seul motif. Une pièce usée ou abîmée sert à la panne, à l’usure, au
démontage ou à la comparaison. Une photo trop sombre pour lire la pièce ne se pose pas.

### Où chercher, dans cet ordre

**L’image en ligne d’abord.** « garder images originale et ameliorer quand neccessaire » (Marwane, 31 décembre 2026,
21:11 UTC). Dire pour chaque bloc ce qui est servi aujourd’hui, puis : garder, améliorer, ou rien n’existait.
Améliorer seulement si l’image est trop petite, montre la mauvaise pièce, un texte faux, un prix ou un délai, ou si ses droits
sont refusés. La remplaçante se compare à elle côte à côte, à la taille affichée, téléphone et ordinateur, et une personne qui
ne l’a pas choisie la juge meilleure. Sinon l’image en ligne reste. L’ancien fichier n’est jamais supprimé, et le
retour est prêt avant la pose.

Les images d’origine des gammes sont à Marwane (« image a moi stocker sur s3 », 31 décembre 2026, 21:13 UTC) : chercher d’abord
l’original en grand, puis Codex peut l’améliorer (netteté, fond, lumière, forme intacte).
Ce sont des images de gamme, pas la photo d’un article vendu, qui ne se refait jamais. Toute autre image d’origine
inconnue ne se donne à aucun outil d’images sans avis du 18.

Bloc vide ou image à améliorer : « on prend de vraie photo bien expliquer pour les bloc et on reproduit en
amelorant » (Marwane, 31 décembre 2026, 21:36 UTC). Choisir la vraie photo qui explique le mieux le bloc, puis Codex la refait en
mieux. Si la photo est déjà nette et claire, elle sert telle quelle.

1. **L’existant** : image servie, dossier de la gamme, emplacement en base, brief déjà écrit, refus antérieurs.
2. **Nos photos** : originaux des gammes, prises adaptées au bloc. Une séance commune photo et vidéo est possible.
3. **Une photo sous licence libre**, sauf CC BY-SA. Noter auteur (même pour CC0), licence, adresse et date du relevé. Les
   auteurs se citent sur une page « Crédits photos », liée en bas de page, pas sur l’image ni dans la légende.
4. **Une image refaite par Codex** à partir d’une vraie photo (2 ou 3), dans les conditions ci-dessous.
5. **Un schéma ou un symbole**, quand une image ne montre pas le détail.

**Image fabriquée.** Décisions de Marwane du 31 décembre 2026 (20:41, 20:45 et 21:36 UTC), qui permettent
de fabriquer l’image d’une pièce. La ligne
« Visuel généré par IA », sous l’image, suit l’avis de Codex (18) et le oui de Marwane (21:05 UTC).

- **Photo de départ** : une vraie photo, à nous ou sous CC0, domaine public ou CC BY avec sa version. La liste est
  complète : une autre licence demande l’avis du 18 et un changement de cette règle. Jamais une photo de
  `rack-images`. La joindre, avec une description écrite : ce que l’image explique, ce qui ne change pas, ce qui
  s’améliore. Auteur et licence se citent aussi pour l’image refaite. Aucun lien à ouvrir.
- Toute autre photo, celles des meilleurs résultats Google comprises, s’étudie et ne se joint pas : on en retient
  l’idée du plan. Sans photo de départ, seule une pièce neuve, sans défaut ni geste, peut se fabriquer d’après une
  description ; une usure, un diagnostic ou un geste, jamais (avis de Codex, 11). Pour toute pièce fabriquée, le
  relecteur confirme sur le rendu qu’elle est neuve, seule, sans défaut ni geste (`neuveSansGeste`).
- **Deux images refaites d’après la même photo comptent pour une seule**, R1 et R3 réunies. De même pour une photo
  gardée et sa version refaite : noter `photoDepart` aussi pour une photo posée telle quelle.
- Le refus ou le retrait d’une photo exclut ses dérivés. Si seul un rendu est refusé ou retiré,
  garder la vraie photo si elle convient. Un autre rendu issu de cette photo est à examiner séparément.
  Une capture identifiée reste exclue dans les deux sens.
- **Usure, panne, diagnostic, geste de dépose ou de pose, erreur à éviter** : la pièce, le défaut, le geste, les mains
  et leur position restent ceux de la photo de départ. Seuls la netteté, la lumière, le fond et le cadrage
  s’améliorent. Le 11 relit le rendu face à la photo de départ, note chaque détail changé (`ecartsDepart`), puis signe
  `relecture11` pour ces deux fichiers. Un détail changé sur la pièce, le défaut ou le geste, ou un doute : garder la
  vraie photo ou le texte en ligne. Le pilote vérifie dans le dossier de la gamme que la fabrication et l’avis du 11
  viennent de deux sessions distinctes et portent sur les mêmes fichiers. Deux noms différents ne suffisent pas. Sans
  cette preuve, garder la photo réelle ou le texte. Marwane voit toutes les
  images, une par une, refus compris avec leur raison, à côté de la photo de départ et de cette liste. D’après Codex (11),
  son choix ne remplace pas la relecture : une image refusée pour la sécurité ne part pas en ligne. Une pièce montrée usée ou abîmée suit cette règle, même
  classée « pièce ».
- **Interdit de reproduire la photo d’un article vendu**, la nôtre comme celle d’un autre marchand. Une fiche
  produit ne sert pas non plus de modèle à décrire. Les `referencesReelles` servent alors à contrôler la forme et
  le geste : guides, constructeurs, fabricants.
- Pièce générique, sans marque, référence ni logo. Elle ne sert jamais de photo d’un article sur la fiche produit,
  dans le panier ou dans un flux marchand.
- Un relecteur indépendant compare le rendu final, ses recadrages, sa légende et les précautions avant et après
  aux sources du §6. Pour tout geste ou emplacement, vérifier l’application, le repère et le même montage. Aucune
  compatibilité, mesure ou conclusion de panne déduite de l’image. Le 11 qualifie tout fait de sécurité et toute
  valeur chiffrée. Codex relit toute incidence sur la sécurité, y compris pièce, usure, montage et précaution
  retirée (P52). Consigner la version relue. Si la preuve manque, garder le texte et ses alertes.
- Ne pas employer « image d’illustration ». Avant diffusion, le 18 apprécie le contexte. Si le visuel réaliste peut
  passer pour une prise de vue authentique d’un objet réel ou plausible, afficher « Visuel généré par IA » à
  proximité immédiate, clairement et de façon accessible dès la première exposition. Écarter tout visuel trompeur
  sur la référence, la quantité ou la compatibilité. Conserver et vérifier les marques d’origine IA dans chaque
  fichier, versions légères comprises.

L’image du catalogue reste avec l’article vendu, sa marque et sa référence : conditions générales TecAlliance
(GTC 3.2, 1er avril 2026, §2.1.2.5 à 2.1.2.9). Dans un guide, même détourée, sans marque ou refaite : non, et le
contrôle la refuse. Le contrat propre à AutoMecanik n’a pas été vérifié ; il prime s’il dit autre chose. Chercher le
catalogue en lecture seule par `pieces_media_img` et le bucket `rack-images`, et vérifier que le fichier existe.

Pour les vidéos étudiées, appliquer le §4. Le minutage va dans le relevé privé.
La photo de départ doit être indépendante de la vidéo. Un fichier issu d’une capture
reste exclu après recadrage ou retouche. Le 08 vérifie sa provenance.
L’accord historique du 31 décembre 2026 concerne uniquement le maintien sur place de photos
déjà servies et créditées (R1 et R3 plaquettes, R1 filtre à huile, R3 démarreur).
Conserver la trace privée de ces décisions. Une photo retirée ne revient pas. Le 08 marque aussi les anciennes
captures (`capture` à `true`) quand seule une note le dit : le contrôle ne lit pas les notes.
Pour toute nouvelle remise, le numéro de page, le crédit et `accordCapture` ne prouvent
pas l’identité du fichier. Signaler la capture au 08 et proposer une création originale
ou conserver le texte. Ce contrôle ne modifie aucun média déjà publié. Sur ces pages, le manque
« capture vidéo » se nomme dans la remise ; il ne demande pas de retirer la photo servie.

**Bonne pièce prouvée.** Écrire à côté du fichier ce qui prouve la gamme : titre ou référence qui nomme la
pièce, emplacement visible, forme. Une ressemblance ou un titre vague ne suffit pas. Refusés le 23 décembre
2026 : un filtre d’habitacle classé « filtre à air » par sa source, et une photo « Air Filter Change ».

### Regarder, puis cadrer

Étudier au moins trois images réelles de la même pièce, dont celles des meilleurs résultats de google.fr et
de Google Images ([collecte](collecte.md)). Consulter les vidéos utiles du relevé de gamme
([gabarit](gabarit-dossier.md), [gamme §2](gamme.md)) avec `creative-pattern-extractor`.
Une photo peut suffire comme inspiration d’un bloc. En tirer un plan par bloc (geste, cadrage, moment). Noter ce qui ne change jamais et ce qui varie selon la référence. Reprendre un
principe de cadrage, jamais l’image.

- Lumière douce, matière et marquages lisibles, aucun reflet sur la base ou le joint. Même fond et même
  lumière sur toute la page.
- Face utile vers le lecteur ; un gros plan par explication, relié à sa vue d’ensemble.
- Retouches : exposition, couleurs, détourage, recadrage, texte étranger effacé. Géométrie intacte.
  La marque imprimée sur la pièce réelle peut rester.
- **Nette** : fichier au moins aussi large que son affichage, jamais agrandi.
  Repères, flèches et mesures écrits par la page, avec les couleurs, polices et rayons de `packages/design-tokens/src/tokens.json`.

Pour une prise vidéo du geste choisi au §4, prévoir cinq secondes, un seul geste par plan, la pièce visible dès la première seconde.

Refuser aussi : photo d’ambiance ; prix, délai, couple ou avis dans l’image ; pièce impossible (papier plissé
visible sur un filtre vissé fermé, joint absent) ; compteur en miles ; filigrane ;
origine, auteur ou droits inconnus.

### Légende, contrôle et présentation

La légende apporte un fait du bloc. Elle ne commente pas la photo. Le texte alternatif décrit ce qui est visible et
nomme la pièce, sans mots-clés ajoutés. Relire avec `.claude/prompts/_shared/editorial-review.md`.

Champs ajoutés à la liste `json medias` (§6) : `type`, `vehiculeVisible` (booléen), `vehiculePrise` (privé),
`provenance` (catalogue, prise, libre, schema, generee), `referencesReelles` (trois au moins), `preuvePiece`,
`auteur`, `licence`, `licenceLe`, `retouche`, `nePasConclure`, `reemploiVideo`,
`largeur` et `affichee` (pixels du fichier et de son plus grand affichage). `enLigne` (adresse de l’image servie avant, ou
« aucune ») ; si elle est remplacée, `remplacement` (pourquoi) et `planche` (l’avant et l’après côte à côte, et qui les a regardés). Image
d’origine gardée : `choix` « garder », avec `enLigne`, `motif` et `droits`. Des droits non établis, ou un `auteur` ou une
`licence` « à vérifier », laissent la photo servie en place mais bloquent la remise : le 08 rapproche le crédit, le 18 tranche le doute.
Une photo libre gardée demande `provenance` « libre », `auteur` et `licence`, hors CC BY-SA. Une image de Marwane : `provenance` « prise », sans `licence`. Image fabriquée, toujours : `description` (texte envoyé), `articleVendu` (à `false`),
`auteur`, `relecteur`, `neuveSansGeste` (`true`, pour une pièce ou un contenu livré), `signalementIA` (« Visuel généré par IA », ou « avis du 18 » et sa référence s’il en dispense) et `photoDepart` (adresse ou fichier, ou « aucune »).
Si `photoDepart` vaut « aucune », omettre `empreinteDepart`, `droitsDepart` et `creditDepart`, comme pour une scène.
Une empreinte fournie reste comparée aux captures connues, même si la déclaration est contradictoire.
Avec une photo de départ : `droitsDepart` (« à nous » ou la licence), `creditDepart` (auteur, sauf « à nous » ; « inconnu » admis
pour CC0 et domaine public) et `empreinteDepart` (SHA-256 du fichier de départ). Pour une usure, un diagnostic ou un geste, en plus :
`ecartsDepart` et `relecture11` (« conforme, qui, date, source » et les 8 premiers signes de `empreinteDepart`, « rendu » et ceux de `fichier`).
`verifier-medias.mjs` refuse une proposition nouvelle si `vehiculeVisible` n’est pas `false`, si `type`, `provenance` ou `preuvePiece` manque, si moins de trois
références sont notées, si `provenance` vaut `catalogue`, si `auteur` ou `licence` manque pour une licence libre, si la licence est CC BY-SA,
si le fichier est moins large que son affichage, si l’image d’avant n’est pas notée ou est remplacée sans comparaison, ou si un champ d’une image fabriquée manque ou si son auteur
est aussi son relecteur.

Montrer à Marwane la vraie page ou la maquette validée de ce rôle, en 1440 et 390 px, jamais une mise en
page refaite pour l’occasion. Dire la source, les droits et ce qui reste à photographier. Un accord sur le style
ne vaut ni accord de droits, ni mise en ligne.
