# Comment changer un filtre à carburant

Le texte est dans la fiche WIKI, PR WIKI #158 (tête `eb21c4b15a`, brouillon). Il n'est pas recopié
ici : ce fichier dit quel champ porte quel bloc de R1 et de R3. Rien n'est servi. Relevé du
2026-12-23.

## R1

Page `/pieces/filtre-a-carburant-9.html`, maquette version C. La lecture de la fiche par la R1 est dans #2432,
éteinte par défaut.

| Bloc | Champ de la fiche | État dans #158 |
|---|---|---|
| Rôle du filtre | `function` | écrit |
| Types | `variants` | écrit |
| Critères de choix | `selection_criteria` | écrit |
| Qualité | `quality_tiers` | écrit, sans prix ni classement de marques |
| Questions fréquentes | `faq` | écrit ; format des questions à vérifier |
| Véhicule, références, livraison, retours, prix | la page | hors fiche |

## R3

Page `/blog-pieces-auto/conseils/filtre-a-carburant`, maquette R3-13 (11 blocs). Les champs sont ceux de la PR
WIKI #189.

| Bloc | Champ de la fiche | État dans #158 |
|---|---|---|
| 1 Avant de remplacer | `before_replacement`, `safety_warnings` | à répartir depuis `replacement_guidance` |
| 2 Quand remplacer | `maintenance_interval` | écrit |
| 3 Diagnostic rapide | `failure_symptoms` | écrit |
| 4 Choix avant montage | `pre_install_checks` | à écrire |
| 5 Déposer | `removal_procedure` | à répartir depuis `replacement_guidance` |
| 6 Monter | `installation_procedure` | à répartir depuis `replacement_guidance` |
| 7 Erreurs à éviter | `common_mistakes` | à répartir ou à écrire |
| 8 Contrôler | `post_install_checks` | à répartir ou à écrire |
| 9 En atelier | `professional_help` | à répartir ou à écrire |
| 10 Pièces liées | `related_parts` | écrit |
| 11 Questions fréquentes | `faq` | écrit ; format des questions à vérifier |

Une page R3 vient entière de la fiche ou entière de l'ancien texte (question 82) : la R3 garde l'ancien texte
tant que les blocs manquants ne sont pas écrits et les sources activées.
