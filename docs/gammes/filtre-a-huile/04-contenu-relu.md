# Comment changer un filtre à huile

Le texte à jour est dans la fiche WIKI, PR WIKI #190 (tête `dba0325434`, brouillon), aux champs
ouverts par la PR WIKI #189. Il n'est pas recopié ici : ce fichier dit quel champ porte quel bloc de
R1 et de R3. Rien n'est servi. Relevé du 2026-12-23.

## R1

Page `/pieces/filtre-a-huile-7.html`, maquette version C. #2432 lit cinq champs de la fiche ; le reste
est écrit par la page.

| Bloc | Texte | État |
|---|---|---|
| Choix du véhicule, références, livraison, retours, liste des marques | la page | déjà servi |
| Rôle du filtre | `function` | dans #190 |
| Types : vissé ou cartouche | `variants` | dans #190 |
| Critères de choix | `selection_criteria` | dans #190 |
| Qualité | `quality_tiers` | dans #190, sans prix ni classement de marques |
| Questions fréquentes | `faq` | dans #190, six questions ; R1 et R3 lisent la même FAQ |
| Prix | la page, sans montant | conseil absent si la fiche remplace l'ancien texte ; correction faite, pas encore poussée sur #2210 |

Règle de reprise, décidée par Marwane le 2026-12-23 à 21:48:33 UTC (question 95, « Oui, les sujets ») : une
fiche plus courte peut remplacer l'ancien texte si elle traite la compatibilité, le prix, les types, les
marques et les précautions. Un sujet ne manque que pour un motif écrit ; le prix, jamais. Une relecture
indépendante est obligatoire. #2432 porte cette règle, en brouillon et réglage éteint ; la longueur n'y est
plus qu'un avertissement.

Essai à blanc de #2432 sur DEV, avec le texte de #190 (corps de la PR, 2026-12-22) :

| Sujet | Réponse |
|---|---|
| Compatibilité | la page |
| Prix | sans réponse : il faut un montant, lu dans le catalogue par la page (#2210) |
| Types | la fiche |
| Marques | la page |
| Précautions | la fiche |

Tant que le prix manque, ou que #190 n'a pas de relecture indépendante réussie, l'ancien texte est gardé en
entier.

## R3

Page `/blog-pieces-auto/conseils/filtre-a-huile`, maquette R3-13 (11 blocs). « Lu par le site » : le code
de `main` sait lire ce champ, ce qui ne veut pas dire qu'il l'affiche.

| Bloc | Champ de la fiche | Lu par le site |
|---|---|---|
| 1 Avant de remplacer | `before_replacement`, encadré `safety_warnings` | non pour le premier, oui pour l'encadré |
| 2 Quand remplacer | `maintenance_interval` | oui |
| 3 Diagnostic rapide | `failure_symptoms` | oui, mais affiché dans le bloc 2 |
| 4 Choix avant montage | `pre_install_checks` | non |
| 5 Déposer | `removal_procedure` | oui |
| 6 Monter | `installation_procedure` | oui |
| 7 Erreurs à éviter | `common_mistakes` | non |
| 8 Contrôler | `post_install_checks` | oui |
| 9 En atelier | `professional_help` | non |
| 10 Pièces liées | `related_parts` | non |
| 11 Questions fréquentes | `faq` | oui |

Tous ces champs sont remplis dans #190. Il manque la relecture de sens de cette tête, l'avis du 11
sur les précautions et la fusion de #189 puis de #190. La fiche ne donne ni couple de serrage, ni nombre de
tours. Une page R3 vient entière de la fiche ou entière de l'ancien texte (question 82).

## Historique : version du mandat HE

Cette version est conservée pour la traçabilité des précautions. Les restrictions du 11 dans [qualification-11.md](qualification-11.md) s’appliquent avant toute reprise.

<!-- H1 servi conservé tel quel. title et meta description non touchés. Rôle visé : R3 (guide) ; la place sur R1 relève de la question D. Révision HE-4 : précautions à une seule source gardées avec leur portée (« selon… »), à confirmer au 11. -->

> Explication, pas une procédure complète ; suivre la notice du véhicule ou confier l'intervention à un professionnel.

## À quoi sert le filtre à huile
<!-- A1, A2 -->
Le filtre à huile retient les impuretés de l'huile moteur pour que de l'huile propre circule dans le moteur. Il existe sous deux formes : le filtre vissé (spin-on) et l'élément filtrant, appelé aussi cartouche.

## Ce que contient un filtre vissé
<!-- A6, A7, A39, A5 -->
Selon le moteur, un filtre vissé peut contenir un ou plusieurs clapets :

- **Clapet anti-retour** : il garde l'huile dans le filtre quand le moteur est arrêté. L'huile arrive ainsi plus vite au démarrage.
- **Clapet de dérivation (by-pass)** : il s'ouvre quand le filtre est colmaté ou que l'huile est froide et épaisse. L'huile passe alors sans être filtrée, ce qui vaut mieux pour le moteur qu'une absence d'huile.
- **Clapet anti-siphon** : placé côté huile propre, il empêche l'huile de quitter le filtre quand le moteur est arrêté.

Tous les filtres n'ont pas les mêmes clapets, et deux filtres d'aspect identique peuvent être différents à l'intérieur. Il faut donc la référence prévue pour le moteur du véhicule.

## Quand remplacer le filtre
<!-- A8 -->
Le filtre se remplace selon le programme d'entretien du constructeur du véhicule, indiqué dans le carnet d'entretien ou la notice. Cette page ne donne pas de kilométrage valable pour tous les véhicules.

## Trouver la bonne référence
<!-- A5, A31 -->
Sur la carte grise, la case D.2 indique le type, la variante et la version du véhicule (code TVV), ce qui aide à identifier la version exacte. Les [filtres à huile](/pieces/filtre-a-huile-7.html) se choisissent ensuite pour cette version.

## Faire soi-même ou confier à un professionnel
<!-- A43 ; A44, A23, A24 à confirmer, gardés avec leur portée -->
Le remplacement peut être confié à un professionnel : FRAM le recommande si vous manquez d'expérience ou de confiance, et la notice Kia recommande un atelier professionnel.

Si vous intervenez vous-même :

- **Huile chaude.** Selon la notice Kia, l'huile moteur est très chaude après avoir roulé et peut brûler : elle recommande d'intervenir une fois l'huile refroidie.
- **Protection.** FRAM recommande de porter des gants, des lunettes de protection et un équipement de protection.
- **Peau.** Selon la notice Kia, l'huile moteur usagée peut irriter la peau, voire provoquer un cancer de la peau en cas de contact prolongé ; elle demande de se laver les mains au savon et à l'eau chaude aussitôt après.

## Les étapes ci-dessous valent pour un filtre vissé
<!-- HE-04 : A12 à A18 viennent de sources sur le filtre vissé ; A4 (cartouche) à confirmer, hors du texte -->
Pour une cartouche (élément filtrant dans un boîtier), suivez la notice du véhicule et celle du fabricant du filtre : cette page ne la décrit pas.

## Déposer l'ancien filtre vissé
<!-- A12 ; A19 à confirmer, gardé avec sa portée -->
Une fois le filtre déposé, vérifiez que l'ancien joint n'est pas resté collé sur la portée du moteur. Retirez-le s'il y est, puis nettoyez la surface d'appui. Selon MAHLE, un ancien joint resté en place peut provoquer une fuite, et le témoin de pression d'huile peut alors s'allumer moteur tournant.

## Monter le filtre vissé neuf
<!-- A13, A14, A15 ; A16 (divergence main seule / clé), A38, A40 à confirmer, gardés avec leur portée ; A17 (¾ à 1 tour) chiffre hors du texte -->
1. Enduisez le joint du filtre neuf d'un peu d'huile moteur propre.
2. Vissez le filtre jusqu'au contact du joint, puis serrez-le selon les instructions imprimées sur le filtre et les préconisations du constructeur. Les fabricants ne disent pas tous la même chose sur l'outil : MAHLE indique un serrage à la main seulement, d'autres admettent une clé. Les instructions imprimées sur le filtre font foi.
3. Ne serrez pas le filtre trop fort : selon MAHLE, un serrage excessif peut abîmer la surface et faire fuir le filtre.

Selon MAHLE, un filtre vissé dont le revêtement protecteur est abîmé peut rouiller rapidement : évitez de l'endommager au montage.

## Remettre l'huile et contrôler
<!-- A18a, A18b, A18c -->
1. Remettez la quantité d'huile prescrite pour le moteur, sans dépasser.
2. Contrôlez le niveau à la jauge. Les sources ne placent pas ce contrôle au même moment (FRAM avant de démarrer, MAHLE après le démarrage) : suivez la notice du véhicule.
3. Démarrez le moteur et vérifiez l'absence de fuite autour du filtre.

## Si le témoin de pression d'huile s'allume
<!-- A20, A21, A42 ; A21b et A22 à confirmer, gardés avec leur portée -->
Si le témoin de pression d'huile s'allume en roulant, arrêtez-vous dès que possible en sécurité, coupez le moteur et vérifiez le niveau d'huile. Faire tourner le moteur avec une pression d'huile basse peut l'endommager gravement. Selon la notice Nissan, ce témoin n'indique pas le niveau d'huile : le niveau se contrôle à la jauge.

Si le témoin reste allumé alors que le niveau est normal, ou après un appoint, arrêtez le moteur sans attendre et faites appel à un professionnel (réseau du constructeur ou atelier qualifié). La notice Mazda demande alors de faire remorquer le véhicule jusqu'à un réparateur.

## Huile et filtre usagés
<!-- A25, A26 -->
L'huile de vidange et le filtre usagé nuisent à l'environnement : ils suivent la filière prévue par la réglementation. L'huile se rapporte dans un point de collecte, en déchèterie par exemple.

## Questions fréquentes

### Faut-il changer le filtre à chaque vidange ?
<!-- A8 ; A9 à confirmer -->
Suivez le programme d'entretien du constructeur : il indique quand remplacer le filtre.

### Tous les filtres à huile ont-ils un clapet anti-retour ?
<!-- A5, A41 -->
Non. La présence des clapets dépend du moteur et de la position du filtre.

### Deux filtres qui se ressemblent sont-ils interchangeables ?
<!-- A5 -->
Pas forcément : deux filtres d'aspect identique peuvent avoir un intérieur différent. Seule la référence prévue pour le moteur convient.

### Quelle case de la carte grise aide à identifier la version du véhicule ?
<!-- A31 -->
La case D.2, qui indique le type, la variante et la version (TVV).
