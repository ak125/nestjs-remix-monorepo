# Affirmations — filtre à carburant (pg_id 9)

La table des faits, affirmation par affirmation, est la carte de couverture de la fiche :
`proposals/_coverage/filtre-a-carburant.coverage.yaml`, PR WIKI #194, tête `5df9cc5958`. Elle n'est pas recopiée.
Relevé du 2026-12-23 : 143 affirmations, 19 sources, aucune active. #194 remplacera #158.

La table du 2026-12-22 (mandat KT, SHA-256 `867fc9ef7fadf2a6a2032a8464fcf24e11d91e5760687398be9fdad3463b32c9`)
portait sur une version antérieure de la fiche, réécrite depuis. Elle reste hors dépôt.

## Par rubrique de la fiche

| Rubrique | Affirmations | Sources |
|---|---|---|
| Rôle technique | 5 | S6, S2, S3, S8 |
| Formes et types | 5 | S7, N6, S3 |
| Critères de choix selon le véhicule | 6 | S6, S7, N6, S1, S5, S9 |
| Symptômes & diagnostic | 11 | S6, S7, S2, S8 |
| Marques & qualité | 6 | S6, S7, S5, S2, N6 |
| Entretien & bonnes pratiques | 8 | S6, S2, S7, N6, S3 |
| Avant de remplacer la pièce | 11 | S2, N3, N6, N1, S12 |
| Précautions de sécurité | 14 | S12, N1, S10 |
| Vérifier la pièce avant la pose | 6 | S7, S12, N8, N7 |
| Quand confier l'intervention à un professionnel | 6 | S2, N7, S8, S11, S10, S1 |
| Dépose de la pièce | 16 | N1, S12, N6, N7, N2, N8, N5, N4 |
| Pose de la pièce | 13 | S12, N8, N2, S2, N7, N3 |
| Erreurs à éviter | 11 | N8, S12, N2, N6 |
| Contrôles après la pose | 6 | N2, N3, N7, N1, S12, S10 |
| FAQ (huit questions) | 19 | S6, S2, N6, S3, S7, N1, S8, S10, N5, N4 |

## Sources

« S » renvoie à `02-sources.json`. « N » : source ajoutée après ce relevé, décrite dans le catalogue de
la PR WIKI. Active : lue dans la carte de couverture.

| Id | Source au catalogue | Active |
|---|---|---|
| S6 | `hella_techworld_filtres_carburant_gamme_20261222` | non |
| S2 | `delphi_remplacer_filtre_carburant_20261115` | non |
| S3 | `filtron_filtre_carburant_hiver_20261115` | non |
| S8 | `kia_ceed2021_vidange_eau_filtre_carburant_20261222` | non |
| S7 | `mann_filter_filtre_carburant_gamme_20261222` | non |
| S1 | `delphi_filtre_carburant_common_rail_20261115` | non |
| S12 | `mahle_changer_filtre_carburant_proprete_20261115` | non |
| S10 | `renault_kangoo2p2_reservoir_carburant_20261115` | non |
| S5 | `filtron_filtre_carburant_biocomposants_20261222` | non |
| S4 | `filtron_separation_eau_filtre_carburant_20261222` | non |
| S11 | `renault_kangoo2024_messages_anomalie_20261115` | non |
| S9 | `kia_ceed2021_remplacement_filtre_carburant_20261222` | non |
| N1 | `delphi_pompe_carburant_securite_20261223` | non |
| N2 | `ryco_cartouche_carburant_r2619p_20261223` | non |
| N3 | `ryco_entretien_4x4_filtre_carburant_20261223` | non |
| N4 | `ademe_dechet_carburants_20261223` | non |
| N5 | `ademe_dechet_filtre_automobile_20261223` | non |
| N6 | `ryco_faq_filtres` | non |
| N7 | `ryco_entretien_voiture_quatre_filtres` | non |
| N8 | `ryco_joints_toriques_couvercle_filtre` | non |

S4 n'est plus citée par la fiche #194. N1 à N5 : captures de la PR RAW #105. N6 à N8 : captures de RAW #101, réunies
dans RAW #103.
