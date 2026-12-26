# Comment changer un filtre à air

Le texte est dans la fiche WIKI, PR WIKI #192 (tête `8248f492f0`, brouillon). Il n'est pas recopié
ici : ce fichier dit quel champ porte quel bloc de R1 et de R3. Rien n'est servi. Relevé du
2026-12-23.

## R1

Page `/pieces/filtre-a-air-8.html`, maquette version C. La lecture de la fiche par la R1 est dans #2432,
éteinte par défaut.

| Bloc | Champ de la fiche | État dans #192 |
|---|---|---|
| Rôle du filtre | `function` | écrit |
| Types | `variants` | écrit |
| Critères de choix | `selection_criteria` | écrit |
| Qualité | `quality_tiers` | écrit, sans prix ni classement de marques |
| Questions fréquentes | `faq` | écrit, cinq questions |
| Véhicule, références, livraison, retours, prix | la page | hors fiche |

## R3

Page `/blog-pieces-auto/conseils/filtre-a-air`, maquette R3-13 (11 blocs). Les champs sont ceux de la PR
WIKI #189.

| Bloc | Champ de la fiche | État dans #192 |
|---|---|---|
| 1 Avant de remplacer | `before_replacement`, `safety_warnings` | couvert |
| 2 Quand remplacer | `maintenance_interval` | couvert ; un kilométrage à une seule source reste hors du texte |
| 3 Diagnostic rapide | `failure_symptoms` | partiel : la vérification à faire manque pour chaque signe |
| 4 Choix avant montage | `pre_install_checks` | partiel : comparer l'ancien et le neuf, contenu de la boîte |
| 5 Déposer | `removal_procedure` | couvert |
| 6 Monter | `installation_procedure` | couvert, sauf le sens de pose |
| 7 Erreurs à éviter | `common_mistakes` | couvert |
| 8 Contrôler | `post_install_checks` | partiel : moteur démarré après la pose, voyant |
| 9 En atelier | `professional_help` | partiel : quand renoncer, quoi demander |
| 10 Pièces liées | `related_parts` | couvert |
| 11 Questions fréquentes | `faq` | couvert, cinq questions |

Une page R3 vient entière de la fiche ou entière de l'ancien texte (question 82) : la R3 garde l'ancien texte
tant que les sources de la fiche ne sont pas activées (18 sur 19 ne le sont pas).
