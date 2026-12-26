# Qualification demandée au département 11 — filtre-a-huile (pg_id 7)

Préparé le 2026-12-11 par la session du mandat HE (skill `automecanik-digital-intelligence`), pour le 06. Révisé le 2026-12-11 au soir après la relecture Codex (complément HE-4). **Non transmis** : le pilotage la remet au 11.

Les deux textes proposés portent en tête : « Explication, pas une procédure complète ; suivre la notice du véhicule ou confier l'intervention à un professionnel. »

## Ajout du 23 décembre 2026 : une phrase servie, absente de la fiche

La R1 affiche aujourd'hui, sans source : ne pas confondre le filtre à huile moteur avec le filtre à air, le
filtre à carburant ou le filtre à huile de boîte automatique. La fiche #190 ne la reprend pas.

À dire par écrit : est-ce une précaution à garder, avec une source, ou une phrase qui peut disparaître ? Sans
avis écrit, #2432 refuse le remplacement de l'ancien texte.

Le reste de ce fichier porte sur le texte du 11 décembre 2026, antérieur à #190.

## Ce qui est demandé

Le 11 fait passer chaque élément ci-dessous de « proposée » à « qualifiée » (décision 31 ; décision de Marwane du 2026-11-14), ou le refuse avec un motif. Il ne s'agit pas de relire le style.

- **Sécurité et diagnostic retenus** (4) : appuyés par deux groupes d'éditeurs indépendants, présents dans le texte proposé et la fiche WIKI (PR WIKI #145). Le 11 confirme ou retire.
- **Consignes opératoires** (7) : gestes de montage, de remise en route et de rodage. Elles étaient classées « general » ou « procédure » et n'étaient pas remises au 11 ; elles le sont désormais (relecture Codex HE-07 et HE-12). Le 11 dit si leur portée et leur formulation sont sûres.
- **À confirmer, dans le texte avec leur portée** (9) : précautions de sécurité ou consignes à une seule source. Elles restent dans le texte, attribuées à leur source (« selon la notice Mazda », « HELLA demande »), sans être présentées comme générales (règle du complément HE-4). Le 11 dit s'il connaît une seconde source d'autorité, ou s'il faut les reformuler ou les retirer.
- **À confirmer, hors du texte** (2) : faits généraux, observations ou valeurs chiffrées à une seule source, ou en contradiction (décisions 33 et 34). Aucun chiffre n'entre dans le texte sans deux groupes.
- **Écartés** (4) : affirmations servies aujourd'hui sur les pages sans source, remontées au 07 (`remontee-07.md`). Le 11 peut signaler celles qui seraient dangereuses si elles restaient en ligne.

Les preuves complètes (URL, date, empreinte) sont dans automecanik-raw `sources/web-research/filtre-a-huile/direct-20261211-source-index.json` (PR RAW #90, brouillon).

## Sécurité retenue

### A43 — Le remplacement peut être confié à un professionnel ; FRAM le recommande en cas de doute sur ses compétences, Kia recommande un atelier professionnel.

- Nature : securite. Statut dans la table : **retenu**. Groupes d'éditeurs indépendants : 2 (FRAM, Hyundai-Kia).
- Note de la table : ajout HE-4 (HE-02), passages déjà collectés
- Passages :
  - S8, FRAM (www.fram.com) — https://www.fram.com/vehicle-maintenance-center/post/how-to-change-your-oil-filter-step-by-step-instructions ; relevé 2026-12-11T07:58:10Z
    « if you're new to car maintenance or not confident in your abilities, it's recommended that you consult with a professional mechanic »
  - S17, Kia (ownersmanual.kia.com) — https://ownersmanual.kia.com/full_webhelp/CD/2021/fr_FR/topics/chapter8_7_2.html ; relevé 2026-12-11T08:00:51Z
    « Faire remplacer le filtre à huile par un atelier professionnel. Kia recommande de consulter un concessionnaire/réparateur »

### A20 — Témoin de pression d'huile allumé en roulant : s'arrêter dès que possible en sécurité, couper le moteur, vérifier le niveau.

- Nature : securite. Statut dans la table : **retenu**. Groupes d'éditeurs indépendants : 2 (Alliance Renault-Nissan, Mazda).
- Passages :
  - S3, Renault (user-manual.renault.com) — https://www.user-manual.renault.com/fr/chapitre1-faites-connaissance-avec-votre-v%C3%A9hicule/temoins-lumineux ; relevé 2026-09-14
    « arrêtez-vous impérativement et coupez le contact »
  - S3, Renault (user-manual.renault.com) — https://www.user-manual.renault.com/fr/chapitre1-faites-connaissance-avec-votre-v%C3%A9hicule/temoins-lumineux ; relevé 2026-09-14
    « Vérifiez le niveau d'huile »
  - S15, Nissan (www.nissan.ie) — https://www.nissan.ie/ownership/car-owner-manual/manuals/iom/juke/0f16/e1/2024/engine-oil-pressure-warning-light-1.shtml ; relevé 2026-12-11T07:58:12Z
    « Stop the vehicle safely as soon as possible. Stop the engine immediately »
  - S16, Mazda (owners-manual.mazda.com) — https://owners-manual.mazda.com/gen/en/cx-30/cx-30_8hq1ee19i/contents/08070308.html ; relevé 2026-12-11T07:58:11Z
    « Turn off the engine and wait 5 minutes for the oil to drain back into the sump »
  - S16, Mazda (owners-manual.mazda.com) — https://owners-manual.mazda.com/gen/en/cx-30/cx-30_8hq1ee19i/contents/08070308.html ; relevé 2026-12-11T07:58:11Z
    « Inspect the engine oil level »

### A21 — Témoin de pression d'huile toujours allumé alors que le niveau est normal (ou après un appoint) : arrêter le moteur sans attendre et faire appel à un professionnel (réseau du constructeur ou atelier qualifié).

- Nature : securite. Statut dans la table : **retenu**. Groupes d'éditeurs indépendants : 2 (Mazda, Alliance Renault-Nissan).
- Note de la table : HE-01 : arrêt du moteur rétabli ; Renault S3 cité en contexte (« autre cause »)
- Passages :
  - S16, Mazda (owners-manual.mazda.com) — https://owners-manual.mazda.com/gen/en/cx-30/cx-30_8hq1ee19i/contents/08070308.html ; relevé 2026-12-11T07:58:11Z
    « If the light remains illuminated even though the oil level is normal or after adding oil, stop the engine immediately and have your vehicle towed »
  - S15, Nissan (www.nissan.ie) — https://www.nissan.ie/ownership/car-owner-manual/manuals/iom/juke/0f16/e1/2024/engine-oil-pressure-warning-light-1.shtml ; relevé 2026-12-11T07:58:12Z
    « Stop the engine immediately and call a NISSAN dealer or qualified workshop. »
  - S3, Renault (user-manual.renault.com) — https://www.user-manual.renault.com/fr/chapitre1-faites-connaissance-avec-votre-v%C3%A9hicule/temoins-lumineux ; relevé 2026-09-14
    « Si le niveau est normal, cela provient d'une autre cause »

### A42 — Faire tourner le moteur avec une pression d'huile basse (témoin allumé) peut l'endommager gravement.

- Nature : securite. Statut dans la table : **retenu**. Groupes d'éditeurs indépendants : 2 (Mazda, Alliance Renault-Nissan).
- Note de la table : ajout HE-4 (HE-01), passages déjà collectés
- Passages :
  - S16, Mazda (owners-manual.mazda.com) — https://owners-manual.mazda.com/gen/en/cx-30/cx-30_8hq1ee19i/contents/08070308.html ; relevé 2026-12-11T07:58:11Z
    « Do not run the engine if the oil pressure is low. Otherwise, it could result in extensive engine damage. »
  - S15, Nissan (www.nissan.ie) — https://www.nissan.ie/ownership/car-owner-manual/manuals/iom/juke/0f16/e1/2024/engine-oil-pressure-warning-light-1.shtml ; relevé 2026-12-11T07:58:12Z
    « Running the engine with the engine oil pressure warning light illuminated could cause serious damage to the engine. »

## Consignes opératoires retenues

Bornées au filtre vissé (A12 à A15) ; remise en route en trois temps (A18a à A18c, ex-A18).

### A12 — Filtre vissé : avant montage, retirer l'ancien joint s'il est resté sur la portée et nettoyer la surface d'appui.

- Nature : operatoire. Statut dans la table : **retenu**. Groupes d'éditeurs indépendants : 3 (MAHLE, MANN+HUMMEL, FRAM).
- Note de la table : consigne opératoire bornée au filtre vissé (HE-04), soumise au 11 (HE-07)
- Passages :
  - S4, MAHLE Aftermarket (PDF hébergé par techtips.ie) (www.techtips.ie) — https://www.techtips.ie/MAHLE/corrosion-on-oil-spin-on-filters-due-to-installation-errors.pdf ; relevé 2026-12-11T07:58:10Z
    « If necessary, remove the old seal on the oil filter flange and clean the sealing area »
  - S7, WIX Filters (MANN+HUMMEL), document déposé chez NHTSA (static.nhtsa.gov) — https://static.nhtsa.gov/odi/tsbs/2025/MC-11018208-0001.pdf ; relevé 2026-12-11T07:58:10Z
    « always clean the engine oil filter base sealing surface »
  - S8, FRAM (www.fram.com) — https://www.fram.com/vehicle-maintenance-center/post/how-to-change-your-oil-filter-step-by-step-instructions ; relevé 2026-12-11T07:58:10Z
    « Make sure the old gasket is removed along with the filter »

### A13 — Filtre vissé : huiler le joint du filtre neuf avec de l'huile moteur propre.

- Nature : operatoire. Statut dans la table : **retenu**. Groupes d'éditeurs indépendants : 3 (MAHLE, MANN+HUMMEL, FRAM).
- Note de la table : consigne opératoire bornée au filtre vissé (HE-04), soumise au 11 (HE-07)
- Passages :
  - S4, MAHLE Aftermarket (PDF hébergé par techtips.ie) (www.techtips.ie) — https://www.techtips.ie/MAHLE/corrosion-on-oil-spin-on-filters-due-to-installation-errors.pdf ; relevé 2026-12-11T07:58:10Z
    « Coat the seal of the new filter with clean engine oil »
  - S7, WIX Filters (MANN+HUMMEL), document déposé chez NHTSA (static.nhtsa.gov) — https://static.nhtsa.gov/odi/tsbs/2025/MC-11018208-0001.pdf ; relevé 2026-12-11T07:58:10Z
    « Lubricate the gasket with fresh oil »
  - S8, FRAM (www.fram.com) — https://www.fram.com/vehicle-maintenance-center/post/how-to-change-your-oil-filter-step-by-step-instructions ; relevé 2026-12-11T07:58:10Z
    « Apply a small amount of oil to the rubber gasket on the new oil filter »

### A14 — Filtre vissé : visser jusqu'au contact du joint, puis serrer selon les instructions imprimées sur le filtre et les préconisations du constructeur.

- Nature : operatoire. Statut dans la table : **retenu**. Groupes d'éditeurs indépendants : 2 (MANN+HUMMEL, MAHLE).
- Note de la table : consigne opératoire bornée au filtre vissé (HE-04), soumise au 11 (HE-07)
- Passages :
  - S7, WIX Filters (MANN+HUMMEL), document déposé chez NHTSA (static.nhtsa.gov) — https://static.nhtsa.gov/odi/tsbs/2025/MC-11018208-0001.pdf ; relevé 2026-12-11T07:58:10Z
    « Always follow the complete installation instructions printed on the filter »
  - S7, WIX Filters (MANN+HUMMEL), document déposé chez NHTSA (static.nhtsa.gov) — https://static.nhtsa.gov/odi/tsbs/2025/MC-11018208-0001.pdf ; relevé 2026-12-11T07:58:10Z
    « Tighten the filter until the gasket contacts the engine oil filter base sealing surface »
  - S4, MAHLE Aftermarket (PDF hébergé par techtips.ie) (www.techtips.ie) — https://www.techtips.ie/MAHLE/corrosion-on-oil-spin-on-filters-due-to-installation-errors.pdf ; relevé 2026-12-11T07:58:10Z
    « screw it in by turning it the specified minimum number of times until the seal is in contact »
  - S4, MAHLE Aftermarket (PDF hébergé par techtips.ie) (www.techtips.ie) — https://www.techtips.ie/MAHLE/corrosion-on-oil-spin-on-filters-due-to-installation-errors.pdf ; relevé 2026-12-11T07:58:10Z
    « in accordance with the vehicle manufacturer’s specifications »

### A15 — Filtre vissé : ne pas trop serrer le filtre.

- Nature : operatoire. Statut dans la table : **retenu**. Groupes d'éditeurs indépendants : 2 (FRAM, MAHLE).
- Note de la table : consigne opératoire bornée au filtre vissé (HE-04), soumise au 11 (HE-07)
- Passages :
  - S8, FRAM (www.fram.com) — https://www.fram.com/vehicle-maintenance-center/post/how-to-change-your-oil-filter-step-by-step-instructions ; relevé 2026-12-11T07:58:10Z
    « being careful not to overtighten »
  - S5, MAHLE (Workshop Heroes) (workshop-heroes.mahle.com) — https://workshop-heroes.mahle.com/en/article/changing-filters-and-gaskets ; relevé 2026-12-11T07:58:10Z
    « Overtightening can damage the surface and cause the filter to leak »

### A18a — Après montage, remettre la quantité d'huile prescrite, sans dépasser.

- Nature : operatoire. Statut dans la table : **retenu**. Groupes d'éditeurs indépendants : 2 (FRAM, Mazda).
- Note de la table : HE-05 ; Mazda : passage écrit pour un appoint ; aucune quantité universelle
- Passages :
  - S8, FRAM (www.fram.com) — https://www.fram.com/vehicle-maintenance-center/post/how-to-change-your-oil-filter-step-by-step-instructions ; relevé 2026-12-11T07:58:10Z
    « refill the engine with the recommended amount of oil »
  - S16, Mazda (owners-manual.mazda.com) — https://owners-manual.mazda.com/gen/en/cx-30/cx-30_8hq1ee19i/contents/08070308.html ; relevé 2026-12-11T07:58:11Z
    « add the appropriate amount of engine oil while being careful not to overfill »

### A18b — Contrôler le niveau d'huile à la jauge ; le moment varie selon la source (FRAM : avant de démarrer ; MAHLE : après le démarrage) : suivre la notice du véhicule.

- Nature : operatoire. Statut dans la table : **retenu**. Groupes d'éditeurs indépendants : 2 (FRAM, MAHLE).
- Note de la table : HE-05 : contrôle avant démarrage (FRAM) et après (MAHLE) distingués
- Passages :
  - S8, FRAM (www.fram.com) — https://www.fram.com/vehicle-maintenance-center/post/how-to-change-your-oil-filter-step-by-step-instructions ; relevé 2026-12-11T07:58:10Z
    « Check the oil level with the dipstick »
  - S4, MAHLE Aftermarket (PDF hébergé par techtips.ie) (www.techtips.ie) — https://www.techtips.ie/MAHLE/corrosion-on-oil-spin-on-filters-due-to-installation-errors.pdf ; relevé 2026-12-11T07:58:10Z
    « Fill with engine oil, start the engine, and check the oil level »

### A18c — Démarrer le moteur et vérifier l'absence de fuite autour du filtre.

- Nature : operatoire. Statut dans la table : **retenu**. Groupes d'éditeurs indépendants : 2 (FRAM, MANN+HUMMEL).
- Note de la table : HE-05 ; aucune durée de fonctionnement reprise
- Passages :
  - S8, FRAM (www.fram.com) — https://www.fram.com/vehicle-maintenance-center/post/how-to-change-your-oil-filter-step-by-step-instructions ; relevé 2026-12-11T07:58:10Z
    « Start the engine and let it run for a few minutes, checking for any leaks around the oil filter and drain plug »
  - S7, WIX Filters (MANN+HUMMEL), document déposé chez NHTSA (static.nhtsa.gov) — https://static.nhtsa.gov/odi/tsbs/2025/MC-11018208-0001.pdf ; relevé 2026-12-11T07:58:10Z
    « check for leaks at engine start-up »

## À confirmer, dans le texte avec leur portée

### A16 — Le filtre vissé se serre à la main uniquement, jamais avec un outil.

- Nature : operatoire. Statut dans la table : **a_confirmer**. Groupes d'éditeurs indépendants : 3 (MAHLE, MANN+HUMMEL, FRAM).
- Note de la table : contradiction : MAHLE (main seule) contre WIX et FRAM (clé possible) ; le texte expose la divergence et renvoie aux instructions imprimées sur le filtre
- Passages :
  - S4, MAHLE Aftermarket (PDF hébergé par techtips.ie) (www.techtips.ie) — https://www.techtips.ie/MAHLE/corrosion-on-oil-spin-on-filters-due-to-installation-errors.pdf ; relevé 2026-12-11T07:58:10Z
    « tightening may only be done by hand »
  - S7, WIX Filters (MANN+HUMMEL), document déposé chez NHTSA (static.nhtsa.gov) — https://static.nhtsa.gov/odi/tsbs/2025/MC-11018208-0001.pdf ; relevé 2026-12-11T07:58:10Z
    « it may be necessary to use a cap wrench to tighten the filter »
  - S8, FRAM (www.fram.com) — https://www.fram.com/vehicle-maintenance-center/post/how-to-change-your-oil-filter-step-by-step-instructions ; relevé 2026-12-11T07:58:10Z
    « Tighten the filter by hand or with a wrench »

### A19 — Un ancien joint resté collé peut provoquer une fuite et allumer le témoin de pression.

- Nature : securite. Statut dans la table : **a_confirmer**. Groupes d'éditeurs indépendants : 1 (MAHLE).
- Note de la table : un seul groupe (MAHLE) ; précaution de sécurité gardée dans le texte avec sa portée (HE-4)
- Passages :
  - S5, MAHLE (Workshop Heroes) (workshop-heroes.mahle.com) — https://workshop-heroes.mahle.com/en/article/changing-filters-and-gaskets ; relevé 2026-12-11T07:58:10Z
    « the oil pressure indicator can light up when the engine is running »

### A21b — Selon la notice Mazda, faire remorquer le véhicule jusqu'à un réparateur.

- Nature : securite. Statut dans la table : **a_confirmer**. Groupes d'éditeurs indépendants : 1 (Mazda).
- Note de la table : HE-01 : un seul groupe ; dans le texte avec sa portée (« selon la notice Mazda »)
- Passages :
  - S16, Mazda (owners-manual.mazda.com) — https://owners-manual.mazda.com/gen/en/cx-30/cx-30_8hq1ee19i/contents/08070308.html ; relevé 2026-12-11T07:58:11Z
    « stop the engine immediately and have your vehicle towed to an expert repairer »

### A22 — Le témoin de pression n'indique pas le niveau ; le niveau se contrôle à la jauge.

- Nature : securite. Statut dans la table : **a_confirmer**. Groupes d'éditeurs indépendants : 1 (Alliance Renault-Nissan).
- Note de la table : un seul domaine ; précaution de sécurité gardée dans le texte avec sa portée (HE-4)
- Passages :
  - S15, Nissan (www.nissan.ie) — https://www.nissan.ie/ownership/car-owner-manual/manuals/iom/juke/0f16/e1/2024/engine-oil-pressure-warning-light-1.shtml ; relevé 2026-12-11T07:58:12Z
    « The engine oil pressure warning light is not designed to indicate a low oil level »

### A23 — Porter des gants, des lunettes de protection et un équipement de protection pendant l'intervention (FRAM).

- Nature : securite. Statut dans la table : **a_confirmer**. Groupes d'éditeurs indépendants : 1 (FRAM).
- Note de la table : HE-03 : le passage Kia ne prescrit pas de gants, retiré du compte ; dans le texte avec sa portée (« FRAM recommande »)
- Passages :
  - S8, FRAM (www.fram.com) — https://www.fram.com/vehicle-maintenance-center/post/how-to-change-your-oil-filter-step-by-step-instructions ; relevé 2026-12-11T07:58:10Z
    « Always wear gloves, safety glasses, and protective equipment when servicing your vehicle »

### A24 — L'huile moteur usagée peut irriter la peau, voire provoquer un cancer de la peau en cas de contact prolongé ; se laver les mains au savon et à l'eau chaude aussitôt après (notice Kia).

- Nature : securite. Statut dans la table : **a_confirmer**. Groupes d'éditeurs indépendants : 1 (Hyundai-Kia).
- Note de la table : un seul groupe ; dans le texte avec sa portée (« selon la notice Kia »)
- Passages :
  - S17, Kia (ownersmanual.kia.com) — https://ownersmanual.kia.com/full_webhelp/CD/2021/fr_FR/topics/chapter8_7_2.html ; relevé 2026-12-11T08:00:51Z
    « L'huile moteur usagée peut irriter la peau »
  - S17, Kia (ownersmanual.kia.com) — https://ownersmanual.kia.com/full_webhelp/CD/2021/fr_FR/topics/chapter8_7_2.html ; relevé 2026-12-11T08:00:51Z
    « ou provoquer un cancer de la peau si elle reste en contact avec celle-ci pendant »
  - S17, Kia (ownersmanual.kia.com) — https://ownersmanual.kia.com/full_webhelp/CD/2021/fr_FR/topics/chapter8_7_2.html ; relevé 2026-12-11T08:00:51Z
    « lavez-vous systématiquement les mains au savon et à l'eau chaude tout de suite après »

### A38 — Un filtre vissé dont le revêtement protecteur est abîmé peut rouiller rapidement.

- Nature : securite. Statut dans la table : **a_confirmer**. Groupes d'éditeurs indépendants : 1 (MAHLE).
- Note de la table : un seul groupe (MAHLE) ; « jusqu'à fuir » retiré : le passage ne le dit pas ; précaution de sécurité gardée dans le texte avec sa portée (HE-4)
- Passages :
  - S4, MAHLE Aftermarket (PDF hébergé par techtips.ie) (www.techtips.ie) — https://www.techtips.ie/MAHLE/corrosion-on-oil-spin-on-filters-due-to-installation-errors.pdf ; relevé 2026-12-11T07:58:10Z
    « It can corrode rapidly if the protective coating is damaged »

### A40 — Un serrage excessif peut abîmer le filtre et provoquer une fuite.

- Nature : securite. Statut dans la table : **a_confirmer**. Groupes d'éditeurs indépendants : 1 (MAHLE).
- Note de la table : conséquence citée par MAHLE seul ; précaution de sécurité gardée dans le texte avec sa portée (HE-4)
- Passages :
  - S5, MAHLE (Workshop Heroes) (workshop-heroes.mahle.com) — https://workshop-heroes.mahle.com/en/article/changing-filters-and-gaskets ; relevé 2026-12-11T07:58:10Z
    « Overtightening can damage the surface and cause the filter to leak »

### A44 — L'huile moteur est très chaude après avoir roulé et peut brûler : intervenir une fois l'huile refroidie (notice Kia).

- Nature : securite. Statut dans la table : **a_confirmer**. Groupes d'éditeurs indépendants : 1 (Hyundai-Kia).
- Note de la table : ajout HE-4 (HE-02), un seul groupe ; dans le texte avec sa portée
- Passages :
  - S17, Kia (ownersmanual.kia.com) — https://ownersmanual.kia.com/full_webhelp/CD/2021/fr_FR/topics/chapter8_7_2.html ; relevé 2026-12-11T08:00:51Z
    « L'huile moteur est très chaude après que le véhicule a roulé et peut entraîner des brûlures lors du remplacement. Remplacez l'huile moteur après que l'huile moteur a refroidi. »

## À confirmer, hors du texte (sécurité, chiffres, opératoire)

Les faits généraux à une seule source (A3, A4, A9, A27 à A30, A32) sont dans la table et ne relèvent pas du 11.

### A10 — Intervalle moyen d'environ 30 000 km, jusqu'à 50 000 km selon les constructeurs.

- Nature : chiffre. Statut dans la table : **a_confirmer**. Groupes d'éditeurs indépendants : 1 (MAHLE).
- Note de la table : chiffre, un seul groupe ; texte promotionnel
- Passages :
  - S2, MAHLE (mahle-aftermarket.com) — https://www.mahle-aftermarket.com/na/en/products-and-services/filters/oil-filters/ ; relevé 2026-09-13
    « an oil filter needs changing after about 30,000 km on average »

### A17 — Serrage de ¾ à 1 tour après contact du joint.

- Nature : chiffre. Statut dans la table : **a_confirmer**. Groupes d'éditeurs indépendants : 1 (MANN+HUMMEL).
- Note de la table : chiffre, un seul groupe, limité aux références WIX listées
- Passages :
  - S7, WIX Filters (MANN+HUMMEL), document déposé chez NHTSA (static.nhtsa.gov) — https://static.nhtsa.gov/odi/tsbs/2025/MC-11018208-0001.pdf ; relevé 2026-12-11T07:58:10Z
    « ¾ to 1 full turn after gasket contact »

## Écartés (servis sans source)

Valeurs chiffrées relevées sur R1 ou R3 et écartées faute de source ou par contradiction.

- A11 — Remplacement « tous les 15 000 à 30 000 km » (R1) et « 10 000 à 30 000 km » (R3)
- A34 — Un filtre encrassé réduit la durée de vie du moteur « de 30 à 50 % » (R1)
- A36 — « Résistance à la pression jusqu'à 2 bars » (R1)
- A37 — Fourchettes de prix (« dès 5 € »…)

## Qualification 11-A1 · 2026-12-18 21:33 UTC · gamme 7

Remise au 06 par dépôt dans HE. Rédaction technique sous Automecanik Digital Intelligence 2.5. Relecture indépendante du pilote attendue. Aucun visa humain, statut WIKI ou droit de diffusion accordé.

### Périmètre et méthode

Les verdicts ci-dessous actualisent les statuts historiques pour la reprise du 18 décembre, sans réécrire la demande. 26 entrées demandées, exclusions comprises. 47 lignes avec les autres faits du dossier 03. Les commentaires de la version relue (`04-r3-final.md`, restée sur DEV) et ses deux FAQ (`faq-r3.json`, restées sur DEV) sont couverts. Empreintes SHA-256 abrégées du guide et des paires `8669430278f2` et `2aa811cf8a35`. Historique conservé en préfixe, SHA-256 `617ec8182c1b79eaece24a972e5ad2ec2dfb44ae0f5fc476420f5e667f4bb7da`.

Références de travail du 11, action 11-A1 et décisions 31, 33, 34, 134, 267, 276, export de pilotage du 17 décembre à 15 h 10 UTC. Contrôle du manifeste `manifests/ingestion-allowlist.yaml` dans RAW `b792e221e290`, par hôte et sous-domaine, distinct des mentions du 11 décembre. Les éditeurs d’un même groupe comptent ensemble. Les sources hors liste ne comptent jamais, même si le document existe. Aucun domaine interdit dans la sélection.

- Identifiants locaux du [registre](02-sources.json), comparés à `sources/web-research/filtre-a-huile/direct-20261211-source-index.json`. 86 passages rapprochés, dont vérification séparée des 45 extraits de la demande. Contrôle de présence après normalisation des espaces, accents, ponctuation et coupures, puis examen du sens, des conditions et du groupe. S1 à S3 contrôlés dans les captures RAW, empreintes de fichiers rapprochées de #145. S4 à S19 contrôlés dans les extractions HE et empreintes des fichiers page.bin. Filtron et MAHLE ne forment pas à eux seuls deux appuis selon la décision 34.
- Le manifeste admet pour examen les domaines des sources S1 S2 S3 S5 S6 S8 S9 S11 S12 S13 S17.
- Les domaines suivants sont absents du manifeste et exclus du décompte — S4, S7, S10, S14, S15, S16, S18, S19. Une admission par le 09 ou une autre preuve indépendante reste nécessaire pour les manques signalés. Aucune collecte nouvelle. Pour les précautions X dont la source est hors liste, conserver la trace historique à confirmer, sans portée générale.

### Décisions par fait

**Q** qualifié dans la formulation indiquée (3). **L** qualification limitée au noyau indiqué (9). **P** précaution attribuée, à confirmer, conservée en proposition privée et exclue des faits qualifiés (12). **X** refusé en l’état (23). Les identifiants cités incluent aussi les contre-exemples ou sources écartées. Pour Q et L, seuls les appuis admis du noyau sont retenus. Ne pas promouvoir un passage partiellement prouvé dans son intégralité.

| Fait | Verdict | Pièces examinées | Motif et portée |
|---|---|---|---|
| A1 | Q | S2 S6 S8 | Fonction de rétention des impuretés dans l’huile moteur. Aucune efficacité absolue. |
| A2 | L | S2 S6 | Les passages complets sur le filtre vissé et l’élément remplaçable corroborent les deux exemples. Ni classement exhaustif ni procédure commune. S4 non compté. |
| A3 | X | S2 | L’indissociabilité et le remplacement en bloc ne sont documentés explicitement que par MAHLE. |
| A4 | X | S4 | Source non admise. L’outil et la séquence dépendent du boîtier. Renvoyer à la notice. |
| A5 | L | S1 S2 S9 | La conception dépend de l’application. Ne pas compter Filtron et MAHLE comme deux sources. La ressemblance visuelle ne valide aucune référence. |
| A6 | L | S1 S2 S9 | Pour un filtre équipé, maintien de l’huile et alimentation au démarrage. Ryco complète le groupe de preuve Filtron et MAHLE. Aucune durée. |
| A7 | L | S1 S9 | Le passage complet Filtron et Ryco décrivent la dérivation si le filtre est obstrué ou l’huile très visqueuse. Aucune permission de continuer à rouler. |
| A8 | Q | S2 S8 | Échéance définie par le programme constructeur. S17 concerne ici l’huile. Aucun intervalle unique, aucune obligation systématique. |
| A9 | X | S6 | Le conseil MANN ne démontre pas une règle générale à chaque vidange. |
| A10 | X | S2 | Moyenne et maximum d’un seul éditeur. Aucun kilométrage à intégrer. |
| A11 | X | Aucune | Fourchettes historiques incompatibles entre pages, sans justification applicable au véhicule. |
| A12 | L | S8 S5 | FRAM et le contexte complet MAHLE confirment le contrôle du retrait de l’ancien joint pour les filtres vissés décrits. Ne pas étendre à la cartouche ni qualifier ici la méthode de nettoyage. S4 et S7 exclus. |
| A13 | L | S8 S5 | Les deux fabricants décrivent l’huilage du joint neuf sur les montages vissés concernés. S5, conseil 1, limité aux modèles illustrés. Respecter la notice du filtre. S4 et S7 exclus. |
| A14 | X | S4 S7 | Les deux supports sont hors liste. Ne pas déduire la séquence de serrage. Seul le renvoi aux instructions applicables est conservable. |
| A15 | L | S5 S8 | Pas de serrage excessif sur un filtre vissé. Ni outil, ni couple, ni resserrage correctif déduit. La relation avec une fuite relève de A40. |
| A16 | X | S4 S7 S8 | Main seule et clé possible divergent. FRAM seul admis parmi ces trois. S5 vise l’outil de dépose. Pas de règle unique. |
| A17 | X | S7 | Fraction de tour issue d’un document WIX hébergé hors liste, sans confirmation indépendante. |
| A18a | X | S8 S16 | FRAM seul admis pour le remplissage. Mazda décrit un appoint. Ne pas transformer les deux en séquence ni en quantité. |
| A18b | P | S8 | Jauge selon FRAM. Le moment du contrôle diffère chez S4, non admis. Garder le renvoi à la notice sans fixer l’ordre. |
| A18c | P | S8 | Le contrôle de fuite au démarrage relève du scénario FRAM. S7 ne compte pas. Ne pas demander de démarrer en présence d’une fuite ou d’une alerte. |
| A19 | P | S5 | Cas MAHLE OC 593/3 et OC 593/4 uniquement. Joint resté en place comme risque possible. Aucun diagnostic automatique à partir du voyant. |
| A20 | P | S3 | Sur Clio 5 phase 1, l’extrait routier associe le témoin de pression à l’alerte d’arrêt et au signal sonore. Conserver ce contexte et la prudence, sans en faire une condition pour tous les véhicules. S15 et S16 exclus. |
| A21 | X | S3 S15 S16 | S3 indique de contacter le réseau si le niveau est normal. Il ne prouve pas la séquence après appoint. S15 et S16 non admis. Refuser la règle composite et toute suggestion de redémarrage. |
| A21b | X | S16 | Remorquage selon une notice Mazda hors liste. Ne pas transposer à l’exemple Renault ni promouvoir comme consigne générique. |
| A22 | X | S15 | La distinction des témoins dans cette notice Nissan hors liste ne fonde pas une règle tous tableaux de bord. |
| A23 | P | S8 | Gants et lunettes selon FRAM. Précaution attribuée sans prétendre couvrir tout le matériel de sécurité. |
| A24 | P | S17 | Conserver uniquement la précaution Kia de limiter le contact et de se laver les mains. Écarter les affirmations médicales du guide. |
| A25 | L | S8 S11 S12 S13 | FRAM couvre les deux déchets. ADEME distingue huile et filtre, ministère et ADEME comptent ensemble. Retenir les filières adaptées, sans promettre un lieu unique ou la gratuité. |
| A26 | P | S11 | Orientation ADEME pour l’huile. S14 non admis. Ne pas garantir la reprise dans chaque déchèterie. |
| A27 | P | S11 S13 | Non-mélange, précaution française attribuée. Les deux sources publiques comptent pour un seul groupe. |
| A28 | P | S11 | Récipient fermé et étanche selon ADEME, un seul groupe. |
| A29 | X | S13 | Gratuité hors portée sans vérification du bénéficiaire et de la filière. Un seul groupe. |
| A30 | P | S12 | Conseil ADEME limité aux sites acceptant ces déchets. Pas de garantie locale. |
| A31 | X | S18 S19 | Deux domaines hors liste. Ne rien conclure sur la référence compatible à partir de D.2. |
| A32 | X | S19 | Un seul domaine hors liste pour D.2.1. Identification administrative hors guide. |
| A33 | X | Aucune | Aucune preuve que D.2 porte le code moteur. Contradiction signalée par le dossier, ne pas reprendre. |
| A34 | X | Aucune | Pourcentage de perte de durée de vie moteur non étayé. |
| A35 | X | Aucune | Aucune démonstration de la conformité des produits à la norme citée. |
| A36 | X | Aucune | Pression annoncée sans composant, condition d’essai ou preuve applicable. |
| A37 | X | Aucune | Tarifs hors mandat technique et sans offre vérifiée. |
| A38 | X | S4 | Risque de corrosion sur revêtement abîmé issu d’un support non admis. Ne pas étendre à une fuite. |
| A39 | L | S1 S9 | Retenir la fonction anti-vidange côté sortie si équipé. Position interne précise décrite surtout par Filtron. S10 exclu. |
| A40 | P | S5 | MAHLE décrit un dommage et une fuite possibles après serrage excessif. S8 déconseille l’excès sans établir cette causalité. Garder l’attribution hors FAQ. |
| A41 | X | S1 S10 | Description d’orientation équivoque. S10 non admis. Aucune règle de présence de clapet par position. |
| A42 | X | S15 S16 | Les deux notices invoquées sont hors liste. Ne pas chiffrer ni diagnostiquer les dommages. Préserver la prudence de A20. |
| A43 | Q | S8 S17 | Recours à un professionnel en cas de doute, sans obligation de passer par un réseau donné. FRAM et Kia indépendants. |
| A44 | P | S17 | Risque de brûlure et refroidissement selon la notice Kia. Aucune durée universelle. |

### Adaptations pour 06, 07 et 09

- FAQ 1, garder la condition liée à l’échéance A8. Préférer « Consultez le programme d’entretien du véhicule pour savoir si le remplacement du filtre est prévu à cette vidange. » pour éviter de supposer une ligne distincte dans chaque carnet.
- FAQ 2, formulation prudente conservable pour le filtre vissé, A15 et A43. Elle ne prescrit ni resserrage ni diagnostic. Aucun argument pour présenter le véhicule comme apte à rouler. Conserver dans la traçabilité S5, S8 et S17 derrière l’identifiant RAW commun.
- Montage, rattacher A12 et A13 au conseil 1 du texte intégral S5 et à S8 avant reprise, car ces deux passages complémentaires de S5 ne sont pas indexés sous ces faits. Sans ce complément dans la chaîne 09, rester à l’attribution FRAM en proposition. Pour les déchets, distinguer S11 et S12 derrière A25.
- Alerte, ne pas intégrer tel quel l’enchaînement Renault puis Mazda. S3 porte sur une Clio 5 phase 1 avec alerte associée. Séparer les notices, retirer du texte intégrable l’extension à l’appoint et le remorquage Mazda. Garder l’avertissement de sécurité dans le dossier jusqu’à corroboration. Si sa suppression rend une séquence dangereuse, retenir le bloc entier en attente.
- Conserver A23, A44, A40, A18c et A20 comme précautions attribuées à confirmer. La distinction vissé et cartouche borne le guide. Aucune méthode de dépose de cartouche, compatibilité, durée ni valeur de serrage déduite. Répercuter toute modification retenue dans le texte et les paires ensemble.
