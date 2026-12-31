# Questions triées — disque-de-frein (pg_id 82)

**Le dossier de cette gamme n'est pas ouvert.** Ce fichier consigne seulement le tri des questions,
fait le 2026-12-20 (mandat JT, complément 2) d'après la qualification du mandat HE du même jour
(rapport sur DEV, SHA-256 `bf0df053c15691167ea63fe7224910b8d30966a08d15b943d7aa50d33e9508bd`),
puis rapproché le même jour (complément 3) du fichier d'observations du même mandat (sur DEV,
SHA-256 `1b5505f10c608aa0a45d044f6351d486786cc2e833cb22cdc4c7455959e35378`), cité et non copié.

Ce tri est une proposition : il ne vaut ni ouverture du dossier, ni promotion de la fiche. Le tour
de la gamme suit l'ordre des lignes de [SUIVI.md](../SUIVI.md) ([règles](../README.md)).
Les questions d'origine restent dans le dossier du mandat HE sur DEV
(`01-questions.md`, SHA-256 `1d847ff729fa5da695216d087fbb372ceeda5a89e4099031241db15cc587cbc6`) :
elles sont citées, pas copiées.

Aucune fiche WIKI n'est promue pour cette gamme. Dans ce fichier, « proposée » désigne la
proposition `proposals/disque-de-frein.md` du WIKI (`92a6930`, 2026-12-08) et sa révision en PR WIKI
#145 (brouillon, tête `9995c66`). Au 2026-12-23, la proposition à jour est la PR WIKI #157
(brouillon, tête `0eeba37`) ; le rapprochement ci-dessous n'a pas été refait dessus. Une affirmation proposée n'est pas admise : le brief peut être préparé. La rédaction technique et la diffusion attendent la promotion et la qualification.

Une expression est un signal d'intention : ni une preuve technique, ni un volume. Aucune expression
et aucun chiffre de RAW ne sont recopiés (P53).

## 1. D'où viennent les questions

RAW (dépôt privé) lu à `b792e221e29068da90a7eaa29335db157f6dde0d`.

| Type | Relevé | État |
|---|---|---|
| Saisie semi-automatique | `sources/seo-keywords/expressions/82/`, `collecte-20261123T071438379052Z.json` (2026-11-23, 07:14 à 07:15 UTC), SHA-256 `9744bb09be717e3b91779cdd23fd77fff0c7b5af8f6dca52afc6623db277104f` ; `expressions-82-20261123T071438379052Z.csv`, SHA-256 `1279db03e9b44882e4449d9998a8bb87d6d1b20618822cbdfc85b195ffe52a16` | relevée |
| « Autres questions » (PAA) | même dossier | collecte vide : à reprendre |
| Recherches associées | même dossier | collecte vide : à reprendre |
| Requêtes Search Console | carte des requêtes du mandat DG, PR #2201 (brouillon, tête `2d8ed028c736dc3aee4fdeb754a5baaf1af15345`) | citées, non recopiées |
| Titres de résultats | WebSearch du 2026-12-11 | ni PAA ni suggestion : ce sont des titres de pages |

## 2. Intentions

Bloc R3 : `section_id` de `backend/src/config/page-contract-r3.json`. Servi : lecture du 2026-12-20,
entre 13:00 et 13:11 UTC, des pages et de l'API du guide sur DEV (application à `ccc3551aec`) ;
« non relevé » veut dire non cherché sous cette forme.

| # | Intention (regroupement) | Origine | Page | Bloc | Preuve | Décision | Servi en DEV |
|---|---|---|---|---|---|---|---|
| 82-1 | Quand le remplacer, à l'avant ou à l'arrière | saisie ; titres de résultats | R3 ; R0 : orientation | S2, S8 | proposée : « Entretien et limite d'usure » ; aucune valeur valable pour tous les véhicules | retenue, sous réserve de promotion | S2 et S8 servent un intervalle kilométrique chiffré, sans preuve |
| 82-2 | Quand ou comment le remplacer sur un modèle donné | saisie | R1 | sélecteur de véhicule | manque | **exclue du texte** : procédure propre au véhicule, non sourcée ; pas de réponse générique, aucune page déduite | non relevé |
| 82-3 | Comment le remplacer, sans modèle précisé | saisie ; Search Console | R3 | S4_DEPOSE, S4_REPOSE, S6 | proposée : « Montage & erreurs fréquentes » ; les précautions à une seule source vont au 11 | retenue, sous réserve de promotion | sections servies, texte hors fiche |
| 82-4 | Savoir s'il est usé ou à changer | saisie | R3 | S2, S8 | proposée : FAQ | retenue, sous réserve de promotion | non servi sous cette forme |
| 82-5 | Savoir s'il est voilé | saisie ; titres de résultats | R3 | S2_DIAG, S8 | proposée : FAQ, « Symptômes & diagnostic » | retenue, sous réserve de promotion ; la recherche d'une cause va à l'outil de diagnostic | S2 sert une liste de symptômes sans preuve |
| 82-6 | Pourquoi il se voile | saisie | R3 | S2_DIAG | proposée, dont une part à une seule source | sous réserve de promotion | non relevé |
| 82-7 | Pourquoi il surchauffe | saisie | R3 | S2_DIAG | proposée en partie, à une seule source | à confirmer par le 11 | non relevé |
| 82-8 | Pourquoi il est rayé | saisie | R3 | S2, S8 | proposée | sous réserve de promotion | non relevé |
| 82-9 | Bruit, frottement, sifflement, jeu | saisie | R3 | S2_DIAG | proposée en partie, à une seule source ; sifflement et jeu : manque | la cause va à l'outil de diagnostic ; aucune réponse inventée pour les manques | non relevé |
| 82-10 | Rodage | titres de résultats | R3 | S6 | proposée | sous réserve de promotion | non relevé |
| 82-11 | Contrôle technique | titres de résultats | R3 | S8 | proposée ; l'admission du texte réglementaire comme source reste à décider par le 09 | en attente du 09 | non relevé |
| 82-12 | Rectifier ou remplacer | titres de résultats | R3 | S8 | manque | non traitée | non relevé |
| 82-13 | Prix, homologation, matériaux | aucune observation Google : questions présentes seulement dans la S8 servie | aucune | — | manque | **exclue** : le prix est une donnée d'exécution (zone STOP) ; homologation et matériaux sans preuve | la S8 les sert sans preuve |

Rapprochement du 2026-12-20 avec le fichier d'observations du mandat HE : les intentions observées
dans la saisie (82-1, 82-3 à 82-9) y sont « à qualifier », parce que leur appui n'est que proposé ;
82-2 y est exclue (variante par véhicule). « Retenue, sous réserve de promotion » se lit donc
ainsi : aucun placement n'est acquis avant la promotion de la fiche. 82-10 à 82-13 ne viennent pas
d'une observation de RAW et n'y figurent pas. Dans ce fichier, le groupe et le bloc de chaque
observation sont posés par règle lexicale (« candidat »).

## 3. Affirmations servies sans preuve (R3, blocs S2 et S8)

Constat du 2026-12-20 sur DEV : la page `/blog-pieces-auto/conseils/disque-de-frein` répond, mais
son corps vient du chemin non projeté (aucun marqueur de projection dans la réponse de l'API,
sources de section « Équipe technique AutoMecanik » et « Source vérifiée »).

| Bloc | Ce qui est servi | État de la preuve |
|---|---|---|
| S2, S8 | intervalle kilométrique chiffré | aucune valeur valable pour tous les véhicules dans la proposition |
| S2 | liste de symptômes d'usure | un symptôme ne désigne pas la cause : outil de diagnostic |
| S8 | écart de prix chiffré entre deux disques | hors texte : zone STOP |
| S8 | norme d'homologation, matériaux, températures et prix chiffrés | manque |

Voie de correction : remise au 07, par la fiche WIKI une fois promue, son export et la projection
(décision 267). Ce fichier ne propose aucun texte de remplacement.

## 4. Brief

Aucun brief n'est actif : il se rédige à l'ouverture du dossier, depuis la fiche promue. Le
placement ci-dessous est une proposition. Il dit où iraient les intentions du §2 et n'emploie
aucune affirmation, puisqu'aucune n'est admise.

| Page | Bloc | Intentions | État de la preuve |
|---|---|---|---|
| R3 | S2 | 82-1, 82-4, 82-8 | proposé |
| R3 | S2_DIAG | 82-5, 82-6, 82-7, 82-9 | proposé, en partie à une seule source (11) ; sifflement et jeu : manque |
| R3 | S4_DEPOSE, S4_REPOSE, S6 | 82-3, 82-10 | proposé ; précautions à une seule source : 11 |
| R3 | S8 | 82-1, 82-4, 82-5, 82-8, 82-11 | proposé ; 82-11 en attente du 09 |
| R1 | sélecteur de véhicule | 82-2 | sans texte : aucune procédure par véhicule |
| R0 | lien d'orientation | 82-1 | aucun contenu : la gamme mène à sa R1, la question à la R3 (P55) |

Hors placement : 82-12 (non traitée : manque) et 82-13. Les intentions exclues du §2 (82-2 pour la
procédure par modèle, 82-13) le restent quelle que soit la suite.

## Préparation sans ouverture du dossier

- R1, 82-2. Orienter vers le sélecteur pour le choix de la référence. Relier
  la question sur l'usure au conseil quand son contenu est vérifié. Conserver
  le catalogue et écarter les exemples de modèle dans la prose.
- R3, 82-1 et 82-4. Les suggestions distinguent le moment du contrôle et les
  signes d'usure. Prévoir un seul développement en S2 et un renvoi court en S8,
  sans échéance universelle. Le repère technique exige la promotion de la fiche
  et la vérification de sa portée par le 11. La collecte PAA est vide.
- Vidéo, piste pour le 08. Partir du doute sur l'usure, montrer où identifier
  la référence concernée, puis orienter vers le conseil de contrôle. Aucune
  démonstration technique avant validation des sources. Vérifier d'abord les
  médias existants. Scénario suspendu jusqu'à la promotion et au contrôle des deux domaines.
