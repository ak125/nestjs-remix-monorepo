# Mandat KR — critères d'acceptation fixés avant exécution

Écrit le 2026-12-22 (UTC), avant la première ligne de code et avant toute observation du
nouveau comportement. Méthode : skill `capability-acceptance` (échelle L0–L4, preuve en
sept champs). Un critère modifié après coup ouvre un nouveau cycle, signalé comme tel.

## Capacité et périmètre

La page gamme (R1) lit le corps éditorial de sa gamme dans la projection WIKI
(RAW → WIKI → exports → projection en base → lecteur), derrière `SEO_PROJECTION_READ_V1`
et une paire `R1_ROUTER@gamme:<alias>` de `SEO_PROJECTION_READ_CANARY`, tous deux éteints
par défaut. Classe de risque : moyenne en DEV (réglage éteint, aucune écriture) ; l'allumage
touche du SEO indexé (zone STOP) et reste un acte de Marwane.

Écart de lecture assumé par rapport à la lettre du mandat (« depuis
exports/seo/gamme/<slug>.json ») : la page lit la projection en base, forme écrite de cet
export, par le lecteur existant `SeoProjectionReaderService` — pas le fichier. Motifs relevés
avant conception : invariant 4 de CLAUDE.md, contrat R1 de #2407 (« Le lecteur ne consulte
ni RAW ni WIKI »), un seul propriétaire de la lecture d'enveloppe, aucun montage WIKI sur DEV
ni dans les fichiers compose.

## Mesures relevées avant conception (DEV, API :3000, main 24c5d8ada, 2026-12-22 ~14:48 UTC)

| gamme | corps servi `hero.content`, texte hors balises | export WIKI 70df34d, tous rôles |
|---|---|---|
| filtre-a-huile (7) | 7 571 | ≈ 3 318 (12 blocs) |
| filtre-a-air (8) | 6 216 | 192 (2 blocs) |
| plaquette-de-frein (402) | 7 652 | ≈ 3 074 (11 blocs) |

## Règle chiffrée de repli (proposée)

Modèle : refus d'octobre (ADR-106 D7, 1 381 contre 9 128 caractères). La fiche est servie
seulement si les quatre conditions tiennent, sinon la page garde son corps actuel, intact :

1. projection lue sans erreur et non vide ;
2. composition valide : sections obligatoires présentes, aucun bloc hors contrat, aucune collision ;
3. texte WIKI composé ≥ texte du corps servi (même mesure des deux côtés : balises retirées,
   entités décodées, espaces réduits ; les intertitres ajoutés par le module ne comptent pas) ;
4. FAQ préservée : nombre de questions du corps composé ≥ nombre de questions du corps servi.

Toute cause de repli est typée et journalisée. Aucun mélange « une section fiche, une section
ancienne » : le corps est servi en entier d'une source ou de l'autre.

## Capacités, niveaux cibles, attendus

| # | Capacité | Cible | Attendu | Échec si |
|---|---|---|---|---|
| C1 | Réglage éteint ou gamme hors canary : rien ne change | L2 | 0 appel RPC, 0 ligne de journal de décision, corps servi et clé de cache inchangés | un appel au lecteur, une clé de cache différente, un corps modifié |
| C2 | Fiche assez riche : le corps R1 vient de la projection | L2 | corps = sections de la table du module, contenu des blocs rendu sans réécriture, source `projection` exposée | contenu inventé, section hors table rendue, bloc sans source accepté |
| C3 | Fiche absente, invalide ou plus pauvre : repli sans page vidée | L2 puis L3 | L2 : chaque cause donne `legacy` et le corps d'origine à l'octet près. L3 (DEV, backend local du worktree, réglage allumé dans son seul environnement, gammes 7, 8, 402) : `hero.content` identique à celui servi par DEV :3000 (même empreinte), cause de repli lisible dans la réponse et le journal, captures 1440 et 390 px avant/après sans perte de contenu | un corps vide ou raccourci, une cause muette, une écriture en base ou dans le Redis de DEV |
| C4 | Câblage dans le constructeur de réponse et le cache | L2 | test du builder : cas ciblé-servi, ciblé-repli, non ciblé ; segment de cache distinct seulement quand la lecture R1 est allumée | réponse fiche stockée sous la clé ancienne |

Attendu chiffré de l'essai L3, écrit avant de l'observer : repli pour les trois gammes
(7 571 / 6 216 / 7 652 caractères servis contre au plus 3 318 / 192 / 3 074 dans les exports).
La cause exacte dépend de l'état de la projection en base, inconnu à cette heure (pas de
lecture SQL dans ce mandat) : `PROJECTION_ABSENT`, `MAPPER_INCOMPLETE` ou `POORER_THAN_SERVED`
sont attendus ; `READY_FOR_RENDER` sur l'une des trois serait un échec de la règle.

C2 reste à L2 dans ce mandat : aucune fiche ne passe la règle, et en fabriquer une en base
serait une écriture hors périmètre. L3 de C2 : BLOCKED jusqu'à une fiche assez riche (06, 09).

## Tester le test

Les tests sont écrits avant le code et vus rouges (module absent, puis câblage absent du
builder), puis verts. Vacuité : chaque cas de repli vérifie le corps rendu, pas seulement le statut.

## Vérificateurs

jest (backend, tests ciblés), `tsc` et eslint du backend, ast-grep du dépôt ; `curl` sur l'API
locale et sur DEV :3000 ; captures par navigateur sans tête. Aucune écriture en base, aucune
activation de source, aucune action PREPROD ou PROD.
