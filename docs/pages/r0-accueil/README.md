# R0 — page d'accueil

L'accueil est commun à toutes les gammes : il n'entre dans aucun dossier de gamme
([règle](../../gammes/README.md), [suivi](../../gammes/SUIVI.md)). Cette page indexe l'existant ;
elle ne recopie ni contrat, ni maquette, ni rendu. Relevé du 2026-12-19 (mandat JT), complété le 2026-12-20
(orientation).

## Règles et contrat

| Pièce | Emplacement | Version | État |
|---|---|---|---|
| Règles du rôle R0 | `packages/seo-role-contracts/src/contracts/r0.ts`, `.spec/00-canon/role-matrix.md` | PR #2336, fusion `3e8491b31483e658ba416440d2c33ffc43a7b295` (2026-12-12) | sur `main` |
| L'accueil ne mène plus aux pages R4, R5 et R6 ; orientation vers R1 et R3 (P55) | PR #2351 (mandat IS) | tête `9525831d31c06e9d6afe946c92df2adcb19854d0` | ouverte, brouillon, en conflit avec `main` (2026-12-20) |
| « Contrat amendé de la maquette R0 et mandat Claude Code CLI » (12 déc. 2026) | dossier du mandat JE sur DEV | SHA-256 `d00455533ca8a619c4791dd9805c314118bcef3c046efd2284f9e4b8294b1147` | sur DEV, cité et non copié |

## Orientation (P55)

L'accueil oriente : une gamme mène à sa page R1, une question à une page R3 qui existe. Il ne porte
ni réponse technique ni promesse. Constat sur la page servie en DEV le 2026-12-20 à 13:08 UTC
(200, application à `ccc3551aec`), pour 31 des 33 gammes du [suivi](../../gammes/SUIVI.md) :

| Point | Constat |
|---|---|
| Liens vers les R1 des gammes du suivi | 11 sur 31 : pg_id 7, 8, 9, 10, 78, 82, 243, 310, 402, 685, 686 |
| Liens vers les R3 des gammes du suivi | 1 sur 31 : filtre-de-boite-auto (pg_id 416) ; aucun vers la R3 du filtre à huile ni du disque de frein |
| Liens vers des gammes absentes de la liste de l'API | R1 de tube-d-echappement (pg_id 17) et de silencieux (pg_id 26) : liens présents ; servo-frein (pg_id 74) : aucun lien ; voir le [suivi](../../gammes/SUIVI.md), « Couverture au-delà de la boucle » |
| Lien vers l'outil de diagnostic | présent |
| Lien vers une page R4 (`/reference-auto`) | encore servi : #2351 n'est pas fusionnée |

Ce constat ne demande aucun ajout de lien : le choix des gammes et des questions mises en avant sur
l'accueil relève de sa maquette et de #2351. Une page R3 absente (404) ne reçoit pas de lien et ne
se crée pas depuis ce constat.

## Maquette

| Pièce | Emplacement | Version | État |
|---|---|---|---|
| Contrat de maquette | voir ci-dessus | | validation par Marwane : inconnu |
| Captures de l'accueil servi, revue du design system | `docs/audit/design-system-revue-20261119/captures/` (fichiers `r0-accueil-*`) | `9fc7245f01` (2026-11-25) | sur `main` ; état constaté, pas une maquette |
| PR de maquette R0 | aucune relevée (2026-12-19) | | à faire |

## Vidéo

Source : rapport du mandat JE, « vidéo d'accueil R0 », du 13 déc. 2026, sur DEV (SHA-256
`885a1b945b3ba63bf4b1caba26a158a328984fece5a171793f0fa4bd18cc4090`). Le rapport recommande de garder
l'accueil sans film comme référence. Il décrit un prototype muet de 17 s, en paysage et en mobile,
« ni validé, ni publiable » ; deux de ses contrôles échouent et un n'est pas mesuré. Aucun fichier
du dépôt n'a été modifié par ce mandat.

| Rendu (sur DEV) | SHA-256 |
|---|---|
| `r0-etiquette-mobile.mp4` | `b858eab743090da664a928882c9b0d9709e1ef161baff3842b7e937870c1b40e` |
| `r0-etiquette-paysage.mp4` | `8eb3365f81cc32b7a8bc3edaca13bcfb3cd402d751799127cf62a49852c05439` |
| affiche mobile | `7b62c050ba80e06a3eafa5f514c011e88c2cb41bd5c0ec489c89bc82c0e09504` |
| affiche paysage | `dc5abe64ea578192e162129f2052c61ab668ba70166592b76c0aabb44bd873dd` |

## Réseaux

Aucune déclinaison sociale de l'accueil n'est relevée : inconnu.

## Mesure Google

Inconnu.

### Orientation commune

Conserver un accueil général sans exemple de véhicule dans la rédaction. Distinguer
la recherche d'une référence (R1) du besoin de conseil (R3). Vérifier la destination
de chaque lien. Une suggestion par modèle reste du ressort du sélecteur.
