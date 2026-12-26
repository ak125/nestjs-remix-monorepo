# Questions et schémas — filtre-a-huile (pg_id 7)

Tri du 2026-12-20 (mandat JT, complément 2), d'après la qualification des questions faite le même
jour par le mandat HE (rapport sur DEV, SHA-256
`bf0df053c15691167ea63fe7224910b8d30966a08d15b943d7aa50d33e9508bd`), puis rapproché le même jour
(complément 3) du fichier d'observations du même mandat (sur DEV, SHA-256
`1b5505f10c608aa0a45d044f6351d486786cc2e833cb22cdc4c7455959e35378` ; son rapport, SHA-256
`3118d31bd8d7c210911f4800d0ca25b0b1cbb1057259ea040e4e13f4ae59dcaf`), cité et non copié. Il
remplace le relevé du 2026-12-11, qui disait « pas de relevé navigateur » : c'était exact pour
cette session-là, mais RAW portait déjà, depuis le 2026-11-23, une collecte de la rubrique « Autres
questions ».

Mise à jour du 2026-12-23 : la PR WIKI #150, dite « brouillon » dans les tableaux, est fusionnée depuis
le 2026-12-22. Le texte à jour est la PR WIKI #190 (`04-contenu-relu.md`), et la page suit la maquette
R3-13 (`10-maquettes.md`). Les tableaux gardent leur constat du 20 déc.

Une expression est un signal d'intention : ni une preuve technique, ni un volume. Les relevés sont
dans RAW (dépôt privé). Les suggestions Google sont listées au §1, regroupées et sans volume. Les exports
Ads et Search Console sont des mesures (P53) : ils sont cités, jamais recopiés.

## 1. D'où viennent les questions

RAW lu à `b792e221e29068da90a7eaa29335db157f6dde0d`. Liste des fichiers : `07-mots-cles.md`.

| Type | Relevé | État |
|---|---|---|
| Saisie semi-automatique | `sources/seo-keywords/expressions/7/`, collectes du 2026-11-23 entre 07:16 et 12:49 UTC | relevée |
| « Autres questions » (PAA) | même dossier, `collecte-20261123T174519Z.json` (2026-11-23, 17:45:19 UTC), SHA-256 `a46b98aefdb766e28bc5d4433b8555535e614eeea26d8c8571c6fbd79ec11c27` ; questions retenues : `expressions-7-20261123T174519Z.csv`, SHA-256 `7c3aab6ea5acc40c03df477a88c960957726b15622667ce20c95b87ce40891cf` | observée sur une requête ; la collecte retient une partie des questions et en écarte une, jugée trop générique ; deux autres requêtes n'ont rien donné : à reprendre |
| Recherches associées | même collecte | rubrique non repérée : à reprendre |
| Export Ads | voir `07-mots-cles.md` | cité ; ne se lit pas comme une mesure |
| Requêtes Search Console | carte des requêtes du mandat DG, PR #2201 (brouillon, tête `2d8ed028c736dc3aee4fdeb754a5baaf1af15345`) | citées, non recopiées |
| Titres de résultats | WebSearch du 2026-12-11 (vroomly.com, carter-cash.com, ad.fr ; titres de fils de forum-auto.matmut.fr) | ni PAA ni suggestion : ce sont des titres de pages |
| Lecture interne | audit du 2026-10-30 (§4) et proposition R3 v5 | sans observation Google |

### Expressions Google et état dans la fiche

Relevé RAW (`main` à `b792e221e2`), collectes du 2026-11-23, 07:16 à 12:49 UTC (saisie) et 17:45 UTC (« Autres questions », marquées AQ). État lu le 2026-12-23 dans la PR WIKI #190.
Les variantes sont regroupées ; leur nombre compte des formulations, pas des recherches. Aucun volume,
aucune mesure Search Console. Une question absente n'a pas de réponse ici : elle reste « source à trouver ».
Recherches associées : aucune dans RAW, rubrique non repérée ; à reprendre.

| Expression (variantes) | Page | État | Où, ou ce qui manque |
|---|---|---|---|
| quand changer le filtre à huile (5, dont une AQ) | R3, bloc 2 | traitée | `maintenance_interval`, sans kilométrage |
| quand changer le filtre à huile diesel, ou essence (3) | R3, bloc 2 | traitée | `faq` : l'échéance peut différer, lire le document d'entretien |
| comment changer le filtre à huile (3) | R3, blocs 5 et 6 | traitée | `removal_procedure`, `installation_procedure` |
| comment changer le filtre à huile sur un modèle précis (18) | R1, sélecteur | absente | exclue du texte : pas de véhicule sur une page gamme |
| comment savoir si le filtre à huile est hs, est à changer (2) | R3, bloc 3 | partielle | `failure_symptoms` : un symptôme seul ne désigne pas le filtre |
| comment savoir si le filtre à huile a été changé (1) | R3, bloc 3 | absente | source à trouver |
| à quoi sert le filtre à huile (3) | R1, rôle | traitée | `function` |
| à quoi sert le téton sur le filtre à huile (1) | R1, types | absente | source à trouver |
| pourquoi changer le filtre à huile (1) | R3, bloc 2 | traitée | `faq` |
| quel est le prix d'un filtre à huile, combien coûte-t-il (2, dont une AQ) | R1 | absente | à traiter avec le catalogue, jamais dans la fiche |
| combien coûte une vidange avec le filtre (1) | aucune | absente | coût d'atelier, hors du catalogue ; source à trouver |
| quelle est la meilleure marque de filtre à huile (1, AQ) | R1 | partielle | `quality_tiers` cite des critères d'un seul fabricant ; aucun classement |
| pourquoi l'huile moteur remonte dans le filtre à air (1) | R3 du filtre à air | absente | voir le dossier du filtre à air |

### Les 26 questions du dossier de l'automne et la fiche

La table d'origine est dans l'export privé du Space du 10 décembre 2026, page « Recherche et preuves » (050) ;
l'export du 12 novembre porte les mêmes 26 questions, sous un autre titre et un autre numéro. Elle n'est pas
recopiée, les sujets sont redits en quelques mots. Comparée le 2026-12-23 au texte de la PR WIKI #190 (`dba0325434`), lu en entier :
12 traitées, 6 partielles, 8 absentes. La fiche n'est pas modifiée ici.

| N° | Sujet | État | Où, ou ce qui manque |
|---|---|---|---|
| 01 | rôle du filtre | traitée | `function` |
| 02 | vissé ou cartouche | traitée | `variants` |
| 03 | où il se trouve | absente | une position de montage est citée, seulement à propos du clapet |
| 04 | quand le remplacer | traitée | `maintenance_interval`, sans kilométrage |
| 05 | entretien passé inconnu | absente | source à trouver |
| 06 | vidange et filtre ensemble | traitée | `maintenance_interval`, `faq` |
| 07 | filtre oublié pendant la vidange | absente | source à trouver |
| 08 | huile noire, signe d'un filtre bouché ? | absente | la fiche dit seulement que l'huile usagée est noire |
| 09 | pression, niveau ou rappel d'entretien | partielle | `failure_symptoms` : pression et niveau ; pas le rappel d'entretien |
| 10 | un symptôme désigne-t-il la pièce ? | traitée | `failure_symptoms` |
| 11 | fuite après l'intervention | traitée | `common_mistakes`, `post_install_checks` |
| 12 | choisir la bonne référence | traitée | `selection_criteria` ; la référence vient du sélecteur de la page |
| 13 | rôle des clapets | traitée | `function` |
| 14 | préparer et sécuriser | traitée | `before_replacement`, `safety_warnings` |
| 15 | déposer un filtre vissé | traitée | `removal_procedure` |
| 16 | déposer une cartouche | partielle | renvoi à la notice du véhicule |
| 17 | joints : lesquels, où | partielle | filtre vissé oui ; cartouche : renvoi à la notice |
| 18 | serrage | partielle | `installation_procedure` : suivre l'emballage ou la notice, sans valeur |
| 19 | remplir le filtre avant la pose | partielle | cas du moteur turbocompressé seulement |
| 20 | nettoyer ou réutiliser un filtre | absente | source à trouver ; `variants` dit seulement ce qui se change |
| 21 | contrôles après la pose | traitée | `post_install_checks` |
| 22 | où déposer l'huile et le filtre | partielle | `faq` : conteneurs pour déchets dangereux, ni ordures ménagères ni décharge ; aucun lieu de collecte nommé |
| 23 | coût et durée | absente | prix : catalogue, sur la R1 ; durée : source à trouver |
| 24 | quand demander de l'aide | traitée | `professional_help` |
| 25 | changer les autres filtres en même temps | absente | source à trouver ; pièces liées citées sans réponse |
| 26 | cas d'un modèle précis | absente | exclue du texte : pas de véhicule sur une page gamme ; sélecteur de la R1 |

À chercher en premier : filtre oublié pendant la vidange (07), nettoyer ou réutiliser (20), lieu de dépôt (22).

## 2. Intentions

Lecture du tableau :

- Bloc R3 : `section_id` de `backend/src/config/page-contract-r3.json`. Bloc R1 : ancre de la page
  (`#reference`, `#bien-choisir`, `#qualite-prix`, `#emplacement`, `#faq`), présentes dans la R1
  servie en DEV ; leur ordre est celui que propose la maquette (`10-maquettes.md`).
- Preuve : « admise » = fiche promue `wiki/gamme/filtre-a-huile.md` à `a478334` (dernier changement
  du fichier, relu sur le WIKI à `8d6981f` le 2026-12-20), section citée entre guillemets ;
  « proposée » = PR WIKI #150 (brouillon, tête `db82a0e`), qui ne vaut pas admission ; « manque » = rien dans l'une ni dans l'autre. L'appui d'une phrase admise est la
  source que la fiche cite pour cette phrase : une référence portée seulement par #150 reste
  proposée. Les numéros A renvoient à `03-affirmations.md`, qui compte les domaines du dossier de
  travail, pas ceux de la fiche admise.
- Servi : lecture du 2026-12-20, entre 13:00 et 13:11 UTC, des pages et de l'API du guide sur DEV
  (application à `ccc3551aec`). « non relevé » veut dire non cherché sous cette forme.

| # | Intention (regroupement) | Origine | Page | Bloc | Preuve dans la fiche WIKI | Décision | Servi en DEV |
|---|---|---|---|---|---|---|---|
| 7-1 | Quand le remplacer (C214, question seule), y compris selon la motorisation | saisie ; PAA retenue ; titres de résultats | R3 ; R0 : orientation | S2, S8 | admise : « Entretien & bonnes pratiques » et FAQ, échéances fixées par le constructeur ; la fiche ne donne ni durée ni kilométrage. Dans la fiche admise, la phrase d'échéance cite une seule source, MAHLE ; les autres références relèvent de #150 (proposées) ; second domaine admis : manque, à établir par le 09 et le 11 (A8 compte les domaines du dossier) | retenue, placement précis ; aucune valeur par motorisation ni par carburant | S2 et S8 servent des intervalles chiffrés : contraire à la fiche (§3) |
| 7-2 | Le remplacer à chaque vidange | titres de résultats | R3 | S8 | manque : règle retirée de la fiche faute de preuve (« Provenance & qualité ») ; A9 à confirmer | retenue, réponse limitée aux échéances du constructeur | S2 et S8 servent la règle sans preuve (§3) |
| 7-3 | Comment le remplacer, sans modèle précisé | saisie | R3 | S4_DEPOSE, S4_REPOSE, S6, S_GARAGE | admise en partie : « Entretien & bonnes pratiques » (ce que l'on remplace ; montage selon les instructions du constructeur et du fabricant, sans consigne de serrage) ; étapes de dépose et de pose : proposées (#150) | à qualifier : la fiche admise ne porte pas de procédure ; retenue comme explication seulement, les étapes attendent #150 | sections servies, texte hors fiche ; S8 sert une consigne de serrage chiffrée (§3) |
| 7-4 | Comment le remplacer sur un modèle donné | saisie | R1 | sélecteur de véhicule, `#reference` | manque : aucune procédure par véhicule | **exclue du texte** : procédure propre au véhicule, non sourcée ; pas de réponse générique, aucune page déduite | non relevé |
| 7-5 | Savoir s'il a été changé, s'il est colmaté, s'il est à changer | saisie | R3 | S2_DIAG, S8 | admise en partie : « Symptômes & diagnostic » (un symptôme seul ne désigne pas le filtre) ; « a été changé » : manque | à qualifier : appui partiel, « a été changé » sans appui ; retenue pour la part admise ; la recherche d'une cause va à l'outil de diagnostic | S2 et S8 servent des listes de symptômes sans preuve (§3) |
| 7-6 | À quoi il sert | saisie | R3 | S1 | admise : « Définition », « Rôle technique » ; une variante porte sur un détail de construction : manque | retenue, placement précis pour la part admise ; le détail de construction, sans appui, reste à qualifier et n'est pas traité | S1 servi, texte hors fiche |
| 7-7 | Pourquoi le remplacer | saisie | R3 | S1, S2 | admise : « Entretien & bonnes pratiques », « Si l'échéance est dépassée » (phrase qui cite deux sources, MAHLE et Filtron) | retenue, placement précis | non relevé |
| 7-8 | Présence d'huile dans le filtre à air | saisie | aucune | — | hors fiche | **exclue** : autre organe ; réaffectation vers la gamme filtre à air : candidate, non décidée | — |
| 7-9 | Prix du filtre, coût de l'opération | saisie ; PAA retenue ; Search Console | R1 | catalogue, après le choix du véhicule ; `#qualite-prix` n'affiche aucun prix | sans objet | **exclue du texte** : le prix est une donnée d'exécution (zone STOP) | prix servis non relevés |
| 7-10 | Meilleure marque ; origine ou adaptable | PAA retenue | R1 | `#qualite-prix` | admise : « Marques & qualité » (caractéristiques de qualité citées par un fabricant ; d'abord la référence prévue pour le véhicule) ; aucun classement | demande de classement **exclue** : aucun classement de marques ; la part admise est retenue pour le choix en R1 | la S8 de la R3 sert une équivalence entre marques nommées, sans preuve (§3) |
| 7-11 | Efficacité comparée des filtres | PAA observée | aucune | — | — | **écartée** par la collecte : question trop générique | — |
| 7-12 | Filtre d'un modèle, correspondance, référence | titres de résultats ; Search Console | R1 | sélecteur de véhicule, `#reference`, `#faq` | admise : « Critères de choix selon le véhicule » (partir du véhicule, jamais de l'apparence) ; repère de la carte grise : proposé (A31) | retenue ; aucune compatibilité écrite dans le texte | `#faq` sert quatre questions de sélecteur et de compatibilité |
| 7-13 | Devenir de l'huile et du filtre usagés | lecture interne | R3 | S8 (candidat) | proposée (#150 ; A25, A26) ; absente de la fiche promue | en attente de promotion | non servi en S8 |
| 7-14 | Voyant allumé après le remplacement | lecture interne | R3 | S2_DIAG, S8 | admise en partie : « Symptômes & diagnostic » et FAQ (le voyant ne désigne pas à lui seul le filtre ; suivre la notice du véhicule) ; le cas « après remplacement » : proposé (#150 ; A20, A21) | retenue pour la part admise ; la cause va à l'outil de diagnostic | non servi sous cette forme |

Rapprochement du 2026-12-20 : les décisions 7-1 et 7-3 à 7-11 sont celles du fichier
d'observations du mandat HE cité en tête, qui porte une ligne par observation de RAW. « placement
précis » : la fiche admise porte la réponse et le bloc est nommé. « à qualifier » : appui partiel
ou seulement proposé. Dans ce fichier, le groupe et le bloc de chaque observation sont posés par
règle lexicale (« candidat ») ; le tableau ci-dessus reste la lecture par intention. 7-2 et 7-12 à
7-14 ne viennent pas d'une observation de RAW et n'y figurent pas.

## 3. Affirmations servies sans preuve (R3, blocs S2 et S8)

Constat du 2026-12-20 sur DEV : la page `/blog-pieces-auto/conseils/filtre-a-huile` répond, mais son
corps vient du chemin non projeté (aucun marqueur de projection dans la réponse de l'API, sources
de section « Équipe technique AutoMecanik »). Le texte servi ne vient donc pas de la fiche WIKI.

| Bloc | Ce qui est servi | Ce que dit la fiche admise |
|---|---|---|
| S2 | intervalles kilométriques chiffrés, déclinés par motorisation ; règle « à chaque vidange » | ni durée ni kilométrage valables pour tous les véhicules ; règle retirée faute de preuve |
| S2, S8 | listes de symptômes attribués au filtre | un symptôme seul ne désigne pas le filtre |
| S8 | intervalle kilométrique et durée chiffrés | échéances fixées par le constructeur |
| S8 | consigne de serrage chiffrée | « cette fiche ne donne pas de consigne de serrage » |
| S8 | équivalence de qualité entre marques nommées | aucun classement de marques |

Voie de correction : remise au 07, par la fiche WIKI, son export et la projection (décision 267).
La rédaction de travail ci-dessous reste soumise au circuit de la fiche et à la recette du 07. Faire venir le corps de la projection de la
fiche est nécessaire, pas suffisant : l'essai ci-dessous montre ce que la projection perd
aujourd'hui. Les titres des sections servies portent aussi des accords fautifs, qui
viennent d'une valeur stockée (`10-maquettes.md`).

### Projection essayée en test, sans activation

Ce qui suit n'est pas l'affichage de DEV. C'est un essai du pilotage du 2026-12-20 (13:18 UTC), en
test, avec l'application à `ccc3551aec` et le WIKI à `8d6981f` : il n'active rien et ne change pas
ce que DEV sert. Preuves sur DEV, citées et non copiées : journal de l'essai (SHA-256
`4a2ad76f9b78dc25803177b9f07d7c9549aaa4050f34b7fb09b79eb8997cc3f6`), projection obtenue (SHA-256
`8deab4923ab6b1e30819ceaf4547fc257dcc4a21bd23dcb9944350934010aa28`).

| Point | Affiché en DEV (chemin non projeté) | Projection en test |
|---|---|---|
| Corps | affirmations sans preuve du tableau ci-dessus | première phrase de la fiche admise présente ; ces affirmations absentes du corps |
| Sections du corps | dix : S2, S3, S4_DEPOSE, S4_REPOSE, S6, S5, S_GARAGE, S2_DIAG, S7, S8 | deux : S2 et S8 ; huit absentes (S3, S4_DEPOSE, S4_REPOSE, S6, S5, S_GARAGE, S2_DIAG, S7) |
| FAQ structurée (JSON-LD) | présente | absente |
| Description et extrait de la page | la description annonce symptômes, étapes et prix ; l'extrait porte la règle « à chaque vidange » | inchangés : l'extrait reste contraire à la fiche ; la description annonce encore des étapes de remplacement, alors que les sections de dépose et de pose sont absentes |
| Sources de section | « Équipe technique AutoMecanik » | vides |

Conséquence pour le brief (§4) : en l'état, projeter la fiche retire les affirmations sans preuve,
mais laisse sans bloc les intentions placées en S2_DIAG, S4_DEPOSE, S4_REPOSE, S6 et S_GARAGE,
retire la FAQ structurée et ne corrige ni la description ni l'extrait. Ces pertes sont à traiter
par le 07 (projection) et le 09 (export de la fiche) avant toute activation ; la description d'une
page ne se modifie pas sans l'accord de Marwane.

## 4. Brief

Intentions retenues, par page et par bloc, avec les seules affirmations admises. La rédaction part
de la fiche ; ce brief ne la recopie pas. « État de la preuve » reprend le §2 ; « Projection en
test » reprend l'essai du §3 et ne décrit pas l'affichage de DEV.

| Page | Bloc | Intentions | Sections de la fiche à employer | État de la preuve | Projection en test |
|---|---|---|---|---|---|
| R3 | S1 | 7-6, 7-7 | « Définition », « Rôle technique » | admis | bloc présent |
| R3 | S2 | 7-1, 7-7 | « Entretien & bonnes pratiques » : quand le remplacer, si l'échéance est dépassée | admis ; échéance : une seule source admise (MAHLE), second domaine à établir | bloc présent |
| R3 | S2_DIAG | 7-5, 7-14 | « Symptômes & diagnostic » | admis en partie ; « a été changé » : manque ; « après remplacement » : proposé (#150) | bloc absent |
| R3 | S4_DEPOSE, S4_REPOSE, S6, S_GARAGE | 7-3 | « Entretien & bonnes pratiques » : ce que l'on remplace, montage ; les étapes attendent la promotion de #150 | admis en partie ; étapes : proposées (#150) | blocs absents |
| R3 | S8 | 7-1, 7-2, 7-12, 7-14 | FAQ de la fiche | admis ; 7-2 : manque, réponse limitée aux échéances du constructeur | bloc présent, FAQ structurée absente |
| R1 | sélecteur de véhicule, `#reference`, `#faq` | 7-4, 7-12 | « Critères de choix selon le véhicule » : partir du véhicule | admis ; repère de la carte grise : proposé | sans objet |
| R1 | `#bien-choisir` | choix de la forme du filtre | « Définition », « Critères de choix selon le véhicule » | admis ; le texte affiché porte des formulations hors fiche (`10-maquettes.md`) | sans objet |
| R1 | `#qualite-prix` | 7-10 | « Marques & qualité », sans classement ni prix | admis | sans objet |
| R1 | lien vers la R3 | 7-1, 7-3 | aucun contenu : libellé d'orientation | le libellé affiché en DEV, celui de `main`, annonce budget et marques recommandées, que 7-9 et 7-10 excluent ; il est corrigé dans #2210, non fusionnée (`10-maquettes.md`) | sans objet |
| R0 | lien d'orientation | 7-1 | aucun contenu : la gamme mène à sa R1, la question à la R3 (P55) | sans objet | sans objet |

Hors brief : 7-4 pour la procédure par modèle, 7-8, 7-9, 7-11. En attente de promotion : 7-13, les
étapes de 7-3, le cas « après remplacement » de 7-14.

Vérification de l'orientation, le 2026-12-20 sur DEV : la R1 mène à la R3 et la R3 à la R1 ;
l'accueil mène à la R1, pas à la R3 ([R0](../../pages/r0-accueil/README.md)). Ce relevé est
recoupé avec celui du pilotage du même jour, sans écart sur les codes de la R1 et de la R3. Le
libellé du lien de la R1 vers la R3 affiché en DEV est celui de `main` : sa correction, portée par
#2210, n'est pas affichée.

## 5. Schémas relevés (sans texte repris)

- Structure dominante : quand → outils → étapes → erreurs → FAQ.
- Manques constatés : intervalles donnés comme valeurs fixes sans source ; consignes de serrage contradictoires entre fabricants (A16) ; filière des déchets souvent absente.
- Angle retenu : guide sourcé, sans chiffre non confirmé, avec les clapets expliqués (ce qui distingue deux filtres d'aspect identique).
- Vidéos : non consultées le 2026-12-11 (l'audit du 30-10 en cite).

## Reprise du 20 décembre 2026

- R1, 7-4 et 7-12. Garder le sélecteur en tête. Une requête par modèle mène à
  la sélection, sans exemple dans le texte général. Pour les ancres et le diagnostic,
  voir [les deux ordres à comparer](10-maquettes.md).
- R3, 7-1. La PAA rejoint la saisie sur l'échéance. Dans le brief S2 et S8, renvoyer
  au programme du constructeur. La sélection seule ne prouve aucune échéance précise.
  Le second domaine admis manque encore. Conserver le renvoi à la notice et la
  recherche de la cause en cas d'alerte. Réserver les consignes particulières au
  contexte vérifié après avis du 11. Refuser une projection qui perd les précautions,
  des sections ou la FAQ structurée.
- Vidéo. Rapprocher 7-1 du [plan existant](08-medias.md) avant tout scénario.
  L'angle est la recherche de la bonne échéance. Aucune valeur universelle à illustrer.

### Brief C214 · correction commune du 20 décembre

PAA et formulations sur l'échéance, renvoi aux preuves de la question 7-1 et à la
fiche admise `wiki/gamme/filtre-a-huile.md` à `8d6981f`, lignes 316, 329 et 337.
Pour S2, la réponse visible de S8, la réponse balisée et l'extrait, conserver une
seule formulation de travail issue de `maintenance_interval`.

> Suivez l’échéance prévue par le constructeur pour votre véhicule.

Conserver le repère de gamme quand il est étayé. Aucun des seuils divergents de
l'audit ni la règle systématique de vidange ne remplit cette condition. En R1,
orienter vers le véhicule sans exemple de modèle en prose générale. Une réponse
spécifique exige la version et le moteur vérifiés. Préserver les précautions
attribuées et leur portée. Ne pas remplacer le guide par les deux blocs de l'essai.
Le 07 doit vérifier l'intégralité du corps, les réponses, le balisage et l'extrait
sur la même version servie. Proposition éditoriale, aucune activation.

### Recherche du repère de gamme pour C214

Le renvoi au constructeur ci-dessus est provisoire pour le filtre à huile. Le repère générique reste autorisé dès qu’il est étayé. Ordre à suivre :

| Contexte | Réponse à retenir |
|---|---|
| Page de gamme | Afficher le repère de gamme qualifié en le présentant comme indicatif, sans exemple de modèle. |
| Véhicule sélectionné, programme vérifié pour cette version et cette motorisation | Afficher l’échéance applicable au véhicule avec sa source et ses conditions. |
| Véhicule sélectionné, précision absente ou non vérifiée | Reprendre le même repère indicatif que sur la gamme. La sélection seule ne rend pas un chiffre spécifique. |
| Aucun repère qualifié et aucune valeur applicable au véhicule | Conserver temporairement le renvoi à la notice. |

**Recherche à poursuivre par 09 et 11.** Vérifier les passages déjà conservés dans RAW, puis rechercher dans les sources admises un appui indépendant couvrant bien le remplacement du filtre, distinct de la seule vidange. Rattacher à A8–A11 la source, sa date, le périmètre, les unités et les conditions d’usage. Faire qualifier la portée, puis rattacher le repère au WIKI avant réemploi. Réutiliser cette décision dans le texte, la FAQ visible et balisée et l’extrait, sans déduire une plage de la seule question Google.

**Contrôle du 21 décembre 2026.** Parmi les passages enregistrés des 19 sources de [02-sources.json](02-sources.json), seule S2 donne une moyenne kilométrique. Elle est écartée en A10 par [11-A1](qualification-11.md). A11 exclut les deux plages contradictoires de S2 et S8 du guide. A8 admet le programme constructeur. La fiche WIKI à `8d6981f`, champ `maintenance_interval`, ne fournit aucune plage générique. Le témoin IZ-12 reste sans preuve de portée constructeur. Aucune valeur retenue à ce stade. Réexaminer sur nouvelle preuve et contrôler les deux contextes en DEV avec 07 et 20.
