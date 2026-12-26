-- =============================================================================
-- Migration : titres et descriptions Google de 58 pages conseils (R3)
-- Date      : 2026-12-28
-- Scope     : public.__seo_r3_keyword_plan, colonne skp_seo_brief, clés meta_title et meta_description,
--               58 lignes. Aucun DDL, aucun DELETE, aucune autre clé ni colonne.
-- =============================================================================
-- POURQUOI : titres sans accents, sans apostrophes, tronqués ou annonçant un prix que la page ne donne pas.
--    Les mots réellement cherchés passent en tête quand la page en parle. Aucun texte de page ne change.
-- GARDE : chaque ligne est tenue par sa clé, sa gamme et le md5 de son titre et de sa description.
--    Tout à l'état attendu : corrigé. Tout déjà corrigé : rien à faire. Tout autre cas : erreur, rien n'est écrit.
-- ORDRE : indépendante des autres migrations.
-- RETOUR : 20261228_seo_r3_titres_google_pages_conseils.down.sql, à la main.

DO $titres_r3$
DECLARE
  v_total constant integer := 58;
  v_avant integer;
  v_apres integer;
  v_rows  integer;
  v_reste jsonb;
BEGIN
  -- Empreinte : md5 du titre et de la description, séparés par chr(1).
  CREATE TEMP TABLE titres_r3 (id integer PRIMARY KEY, pg_id integer, alias text, md5_avant text, md5_apres text, titre text, descr text) ON COMMIT DROP;
  INSERT INTO titres_r3 (id, pg_id, alias, md5_avant, md5_apres, titre, descr) VALUES
    (105, 2, 'demarreur', '3aeedc34bb3652adfc15bd4726a3edab', '1c832bbe01d9a06918fc3fa4eec9a34a',
     'Démarreur HS : symptômes, diagnostic et remplacement',
     'Claquement sans démarrage ou moteur qui ne répond plus ? Diagnostiquez votre démarreur : symptômes, erreurs à éviter et remplacement.'),
    (83, 4, 'alternateur', '355bc6d1a049fb3e83a5db78e8d33d2b', 'afd932b574979b989e8914d812d425c7',
     'Alternateur HS : symptômes, choix et remplacement',
     'Voyant batterie allumé ou phares qui faiblissent ? Les symptômes d''un alternateur HS, le choix entre neuf et reconditionné, les erreurs à éviter.'),
    (233, 10, 'courroie-d-accessoire', '11ee1264c83f2310996b1a4d83a3ab99', '34fa7ba60ba744652fb7056f2b1a33ee',
     'Courroie d''accessoire : symptômes d''usure et changement',
     'Sifflement, courroie fissurée, voyant batterie ? Contrôlez votre courroie d''accessoire, sachez quand la changer et comment choisir la bonne référence.'),
    (13, 12, 'pompe-de-direction-assistee', 'd7f89b35fcb5909bb939b1f9eede19a0', '7b333b2c5a495535fbdc9346f2ea4c13',
     'Pompe de direction assistée : symptômes et remplacement',
     'Pompe de direction assistée : diagnostic des symptômes, étapes de remplacement et erreurs à éviter. Purge du circuit expliquée.'),
    (17, 13, 'cardan', 'b6cd096d46b33208c91f578a6e34a7bd', 'c331ac5e0d98b2042077c1fb43998058',
     'Cardan : symptômes d''usure, changement et erreurs à éviter',
     'Claquements en virage, vibrations, soufflet déchiré ? Reconnaître un cardan usé, le démonter et le remonter avec un écrou de moyeu neuf.'),
    (30, 40, 'joint-de-collecteur', '4617890037b01490437a9ded29a19715', 'e10a9d2ed95f617207566f4147ab859c',
     'Joint de collecteur : symptômes, remplacement et prix',
     'Sifflement, claquement à froid, suie noire ? Quand et comment remplacer votre joint de collecteur. Erreurs à éviter et pièces associées.'),
    (15, 48, 'butee-d-embrayage', 'f13c7b3d65958e216c519f8d46915a38', '1256b1343450b7e6780331cdcdded434',
     'Butée d''embrayage HS : symptômes, bruit et remplacement',
     'Butée d''embrayage : reconnaître les bruits caractéristiques, étapes de remplacement avec la boîte et erreurs coûteuses à éviter.'),
    (161, 62, 'feu-clignotant', '4e462f4f046d6d29f0eba2dd9e9bff74', 'f6377c8d665853f2a63f42b6da972ba9',
     'Feu clignotant : symptômes, diagnostic et remplacement',
     'Clignotant latéral HS ou clignotement rapide ? Symptômes, diagnostic, remplacement du répétiteur de clignotant et erreurs à éviter.'),
    (187, 74, 'servo-frein', '83c5119291bd705c3e9d97640339f0a7', '7d971c62eafc0371570e76fb7fbaf5ab',
     'Servo-frein : pédale dure, sifflement et remplacement',
     'Pédale de frein très dure ou sifflement au freinage ? Contrôlez votre servo-frein avec un test simple et évitez les erreurs.'),
    (292, 158, 'corps-papillon', '55a54008ad1ba589aa210d2629c1df41', 'fb84757eb52752d066854ab02d514a0a',
     'Boîtier papillon : symptômes, contrôle et remplacement',
     'Ralenti instable, voyant moteur, perte de puissance ? Reconnaître un boîtier papillon (corps papillon) défectueux, le remplacer et éviter les erreurs.'),
    (91, 183, 'detendeur-de-climatisation', 'e034e10697ccecb96c3eed757acee76b', 'b643469aa75e64aa6c84da68b7f6eb42',
     'Détendeur de climatisation : symptômes et remplacement',
     'Clim qui givre ou souffle irrégulier ? Diagnostiquez votre détendeur de climatisation : symptômes, erreurs à éviter et remplacement.'),
    (120, 243, 'bougie-de-prechauffage', 'c9fe49c25b8b05c568139c594ce343e3', '1096dba32b0c64984f7754f46ef2c1f7',
     'Bougie de préchauffage : symptômes, test et remplacement',
     'Démarrage difficile à froid ou fumée blanche persistante ? Identifiez les symptômes et remplacez vos bougies de préchauffage diesel au bon moment.'),
    (25, 247, 'support-moteur', 'bbc28cc2b75c3af2f5775270493a1dbc', 'e1012a75fd95e2741f3dbcd7a38609df',
     'Support moteur HS : symptômes, bruits et remplacement',
     'Vibrations au ralenti, bruit sourd, à-coups au passage des vitesses : reconnaître un support moteur HS, le remplacer et éviter les erreurs de montage.'),
    (275, 259, 'feu-avant', '56cbc88ec47da1d68a2da19814204185', '3c7428f6df5c825b9bead7f33d411b1f',
     'Feu avant : phare opaque, buée, remplacement et réglage',
     'Phare qui ne s''allume plus, buée à l''intérieur, éclairage insuffisant ? Diagnostic du feu avant, symptômes, remplacement et réglage.'),
    (10, 286, 'cremailliere-de-direction', '1d7dfabcba9cfe3a99223f890d7bf919', 'e9eaae00fed5c4f79c351c1625283bda',
     'Crémaillère de direction : rôle, choix et remplacement',
     'Comment choisir et remplacer votre crémaillère de direction ? Critères de choix, étapes du démontage et erreurs à éviter.'),
    (2, 298, 'balais-d-essuie-glace', '62793303f597ae133fa9bc57a758ea9e', '63b93cd3e50dbac74a5e97ff727cfc92',
     'Choisir ses balais d''essuie-glace : guide complet',
     'Comment choisir les bons balais d''essuie-glace selon la longueur et l''adaptateur, quand les changer et comment les entretenir pour une visibilité optimale.'),
    (204, 306, 'courroie-de-distribution', '663ede592bca012d00693c57aadbec7d', '5fe6b394626457bad0337c7f26cac635',
     'Courroie de distribution : quand la changer, symptômes, kit',
     'Échéance dépassée, craquelures ou claquement côté distribution ? Contrôlez et remplacez votre courroie de distribution avant la casse moteur.'),
    (235, 307, 'kit-de-distribution', '00ecf36900cc61b7dd2096d4a07fcd40', '9d93c6e83abfc8dec8fc1f94a1fc1e9d',
     'Kit de distribution : symptômes, remplacement et erreurs',
     'Grincement au démarrage, bruit de galets, fuite de liquide ? Contrôlez votre kit de distribution et choisissez la bonne référence.'),
    (70, 310, 'galet-tendeur-de-courroie-d-accessoire', '385caf31ec49e4c88965acc17a80aca2', '12f5a958641b3e9ea58272166a02c4e1',
     'Galet tendeur de courroie d''accessoire : signes, changement',
     'Sifflement ou courroie qui patine ? Reconnaître un galet tendeur de courroie d''accessoire HS, choisir le bon et réussir son changement.'),
    (238, 312, 'galet-enrouleur-de-courroie-d-accessoire', 'aabe095f18f47d9369f927701cc76e29', '25ebeea056509f040a1debdd1b6354df',
     'Galet enrouleur de courroie d''accessoire : symptômes, pose',
     'Sifflement, grondement ou courroie qui déraille ? Contrôlez votre galet enrouleur de courroie d''accessoire, son rôle et son remplacement.'),
    (276, 316, 'thermostat', 'e784c8c9007432fc32204b660f7b0ff7', '9ccc51cde8bc0fc40dc7c2ccf232fb7d',
     'Thermostat moteur : symptômes, remplacement et diagnostic',
     'Surchauffe rapide, chauffage froid, surconsommation ? Reconnaître un thermostat (calorstat) défectueux, le changer et purger le circuit.'),
    (270, 318, 'joint-de-culasse', 'e841a8a93d3b9dd88a04524be6a9d7a2', '71acede58d89ae9437b05ea669962461',
     'Joint de culasse : symptômes, remplacement et erreurs',
     'Mayonnaise sous le bouchon d''huile, fumée blanche à l''échappement ? Reconnaître un joint de culasse HS, quand le changer et les erreurs à éviter.'),
    (39, 321, 'joint-de-cache-culbuteurs', '133cf8d4e21170a77b03e44c3fa1ab9a', '232dbfe496c59a42164b0e98b2425c4d',
     'Joint de cache culbuteurs : fuite, symptômes, remplacement',
     'Fuite d''huile en haut du moteur, odeur d''huile brûlée ? Quand et comment remplacer le joint de cache culbuteurs, étapes et erreurs à éviter.'),
    (137, 447, 'compresseur-de-climatisation', 'ad450d38b2c50ea0c7437f14bef97133', 'd1c9e9f5f447b121f812ea99e6cc2800',
     'Compresseur de clim : symptômes de panne et remplacement',
     'Clim qui ne refroidit plus, claquement ou traces d''huile ? Diagnostiquez votre compresseur de climatisation, choisissez la bonne pièce, évitez les erreurs.'),
    (75, 448, 'condenseur-de-climatisation', '292ccb14ed54f675b5cfbe0e314f512e', '87b1096750428fd13bf95de426103fa1',
     'Condenseur de clim : fuite, symptômes et remplacement',
     'Clim qui refroidit mal ou recharges fréquentes ? Les symptômes d''un condenseur HS, comment bien le choisir et les pièges à éviter au montage.'),
    (148, 458, 'pompe-a-carburant', '17e3cf7dbe508041dc50a7fed7936c79', '5ddb99ebeda15dc7c14df7fb1590e057',
     'Pompe à carburant : symptômes, remplacement et conseils',
     'Moteur qui cale ou bourdonnement dans le réservoir ? Reconnaître une pompe à essence ou à gazole défaillante, la remplacer et éviter les erreurs.'),
    (155, 467, 'radiateur-de-chauffage', 'be0e089dfca16192892de38463befa19', 'd28f5ee9011c08320c16ea11b2c2bcef',
     'Radiateur de chauffage : fuite, symptômes et remplacement',
     'Buée grasse sur le pare-brise ou odeur sucrée dans l''habitacle ? Reconnaître un radiateur de chauffage qui fuit, le remplacer et éviter les erreurs.'),
    (64, 470, 'radiateur-de-refroidissement', 'be4cf23d8996c4339601af17be4a57a0', 'd71d4335a967ebce7bd1ff517ab93469',
     'Radiateur de refroidissement : fuite, surchauffe, changement',
     'Fuite ou surchauffe moteur ? Les symptômes d''un radiateur défaillant, comment choisir le bon modèle et les erreurs à éviter au remplacement.'),
    (176, 471, 'evaporateur-de-climatisation', 'eb9396ce377963ece91f09000c0fd34a', 'f3124abe09609133a9769c5f340d4d4f',
     'Évaporateur de clim : mauvaises odeurs, panne, remplacement',
     'Odeur de moisi ou clim inefficace malgré une recharge ? Diagnostiquez votre évaporateur de climatisation et évitez les erreurs de montage.'),
    (181, 475, 'durite-de-refroidissement', '4a1b2af20ad2851ae5cc75d83266a9bf', 'ce146c2e0b2cea6a4a79c95702323c70',
     'Durite de refroidissement : fuite, remplacement et conseils',
     'Durite gonflée, craquelée ou niveau de liquide qui baisse ? Identifiez une durite défaillante, changez-la et évitez les erreurs avec les colliers.'),
    (40, 508, 'ventilateur-de-refroidissement', 'd143ae7740e0137c292a86b5bfc41035', '41cf85221d93384dcfb527bc5f250af4',
     'Ventilateur de refroidissement : symptômes et remplacement',
     'Votre moteur surchauffe au ralenti ? Découvrez les symptômes d''un ventilateur HS, les étapes de remplacement et les erreurs à éviter.'),
    (34, 566, 'arbre-a-came', 'fd66c6282d774714c845ce47852e26cc', 'f3e137b18bedfbbe69cbcfbc0730860a',
     'Arbre à cames : rôle, symptômes d''usure et remplacement',
     'À quoi sert l''arbre à cames ? Claquement moteur, perte de puissance, voyant allumé : les signes d''usure, le remplacement et les pièces à contrôler.'),
    (22, 592, 'carter-d-huile', '4a295fd98feb6463f17321ab0c5d9206', '9326e6cca2cd0f963fed85742bce40b6',
     'Carter d''huile : rôle, signes de fuite et remplacement',
     'Le carter d''huile stocke l''huile moteur sous le bloc. Fuite, carter bosselé, niveau qui baisse ? Diagnostic, remplacement étape par étape et erreurs à éviter.'),
    (146, 655, 'roulement-de-roue', 'be88b28cda9f2c401b81ac8bd2244222', 'a16d8ad820e31719adc95f5c7fcf1ecc',
     'Roulement de roue : symptômes, diagnostic et remplacement',
     'Ronronnement, vibrations au volant ou roue chaude ? Identifiez les symptômes d''un roulement de roue usé, quand le changer et les erreurs à éviter.'),
    (169, 685, 'faisceau-d-allumage', '4d4adeb693744a89d9fefc1238d10f1f', '0a09f98bc8b9138752daeffac41779de',
     'Faisceau d''allumage : symptômes d''usure et changement',
     'Ratés moteur ou arc électrique sur les câbles ? Contrôler le faisceau d''allumage (câbles de bougies), quand le changer et les erreurs à éviter.'),
    (175, 686, 'bougie-d-allumage', 'ff5f13f345ede4a248bb2cc58ef7250c', '41087ad6a71961fa156d2fe1892b4c56',
     'Bougie d''allumage : symptômes d''usure et remplacement',
     'Ratés moteur, démarrage difficile ou surconsommation ? Contrôlez vos bougies d''allumage, quand les changer et les erreurs à éviter.'),
    (21, 689, 'bobine-d-allumage', 'e6ccbdc451b89628a1a2e3c8fced4b61', '8d673427d8c438541d64f35b18539760',
     'Bobine d''allumage : raté moteur, diagnostic, remplacement',
     'Bobine d''allumage : reconnaître un raté avec les codes P030x, tester la bobine et la remplacer sans endommager le catalyseur.'),
    (29, 807, 'contacteur-de-feu-de-recul', '55a54008ad1ba589aa210d2629c1df41', 'f99b7a59cb57a7b22afb1fa3600041ca',
     'Contacteur de feu de recul : panne, emplacement, changement',
     'Feux de recul éteints ou toujours allumés ? Où se trouve le contacteur sur la boîte de vitesses, comment le tester et le remplacer sans fuite d''huile.'),
    (242, 809, 'commande-d-eclairage', '9eb33311b0f00cf3d8f48213ee536a50', '0af6c7b097ef1426d626cfb8774be7a4',
     'Commande d''éclairage : feux en panne, symptômes, changement',
     'Commodo bloqué, clignotants en panne ou feux intermittents ? Contrôlez votre commande d''éclairage et choisissez la bonne référence.'),
    (274, 830, 'sonde-de-refroidissement', '25572c3a67ebf1ad519bde2508ecfd3f', '87e8c185893f75e1c8cd3f4825b10070',
     'Sonde de refroidissement : symptômes et remplacement',
     'Indicateur de température bloqué, ventilateur qui tourne en permanence ? Contrôler la sonde de refroidissement et la remplacer sans erreur.'),
    (44, 1067, 'poulie-d-arbre-a-came', '1724ac765b7939f77e1409872cd1d7e6', '39b6bb44007548eb847ee718a6ef04e6',
     'Poulie d''arbre à cames : symptômes, calage et remplacement',
     'Repérez les symptômes d''usure de votre poulie d''arbre à cames. Calage, erreurs à éviter et pièces associées pour un remplacement sans casse moteur.'),
    (82, 1145, 'vanne-egr', 'c2d784acd1413494102e078871e919d5', '48418f46ae2f1c00d0ac0362fd8f383e',
     'Vanne EGR : symptômes, nettoyage et remplacement',
     'Perte de puissance, fumée noire, voyant moteur ? Les symptômes d''une vanne EGR encrassée, son nettoyage, son remplacement et les erreurs à éviter.'),
    (35, 1211, 'colonne-de-direction', 'e7cfab7edfe4e855e2da6bce92ffc65b', '38828a8628a49ef3409d93a0314da1bd',
     'Colonne de direction : symptômes d''usure et changement',
     'Jeu au volant, craquements, voyant de direction ? Les symptômes d''usure de la colonne de direction et les étapes de son changement.'),
    (271, 1256, 'fap', '3cd4f9a5d7e754557ce53d043382d712', '606f115c8abebbb7d74ead6f08a19fcd',
     'FAP : voyant allumé, nettoyage et remplacement',
     'Voyant FAP allumé, perte de puissance, fumée noire ? Diagnostic du filtre à particules diesel : quand le nettoyer et quand le changer.'),
    (248, 1260, 'pompe-a-eau', '59655b8a505969ad3fca838e1c4bfe5b', 'b47e9b84cab6b695ce6ecf7d901cbe6b',
     'Pompe à eau : symptômes de fuite, diagnostic, remplacement',
     'Fuite sous le moteur, surchauffe ou bruit de roulement ? Reconnaître une pompe à eau usée, la remplacer et choisir la bonne référence.'),
    (114, 1385, 'commande-de-ventilation', '881f63a29d617c151201596f5a5c68f0', '24569848f9526901ccf332b7eea142f2',
     'Commande de ventilation : symptômes, panne, remplacement',
     'Boutons qui ne répondent plus, vitesses manquantes ou claquements ? Diagnostiquez la commande de ventilation : symptômes, erreurs et remplacement.'),
    (118, 1389, 'kit-de-chaine-de-distribution', '98a06b0b5f9d99fd9cc48102705803f5', '3107329800df1005d9a1694b858bec5c',
     'Kit de chaîne de distribution : symptômes et remplacement',
     'Cliquetis au démarrage ou voyant moteur, code P0016 ? Le kit de chaîne de distribution est peut-être usé : symptômes, risques, quand le changer.'),
    (100, 1561, 'leve-vitre', '0150bbf1f2351dfd2afa52b64bdd3894', '67dac381a7b2bb6ab0abc26f7583de24',
     'Lève-vitre : vitre bloquée, diagnostic et remplacement',
     'Vitre qui ne monte plus ou descend toute seule ? Câble cassé ou mécanisme usé : symptômes du lève-vitre, erreurs à éviter et remplacement.'),
    (36, 1750, 'boitier-de-prechauffage', 'a3e750ee3d6166b3a1a04a143f6abef1', '6a1ef0bb2dd812576b2b6a36d65e75af',
     'Boîtier de préchauffage : symptômes, test et changement',
     'Voyant de préchauffage allumé, démarrage difficile à froid ? Reconnaître un boîtier de préchauffage (relais) HS et le remplacer sans erreur.'),
    (113, 2066, 'rotule-de-direction', 'a470340f8e6d61349f04c71343e0febf', 'e192f274fc4ea8b26c49be1d799543d8',
     'Rotule de direction : symptômes, diagnostic et remplacement',
     'Jeu au volant ou claquements en tournant ? Diagnostiquez votre rotule de direction : symptômes, risques et remplacement.'),
    (60, 2234, 'turbo', '14d148267f54d7b089b16013a42048f2', 'db50ca6117e7d5f03a9c64c86672fe66',
     'Turbo HS : symptômes, causes et remplacement',
     'Turbo qui siffle ou fume ? Les symptômes d''un turbo HS, quand le remplacer, neuf ou reconditionné, et comment éviter la casse moteur.'),
    (126, 2462, 'rotule-de-suspension', '0fca286a5cac847ef5cdab12a60f9e49', '48716a13cac89bc15d470884d8dd0970',
     'Rotule de suspension : claquements et remplacement',
     'Claquements sur les dos-d''âne, voiture qui tire ou soufflet déchiré ? Contrôlez votre rotule de suspension et remplacez-la au bon moment.'),
    (37, 2669, 'pulseur-d-air-d-habitacle', '6c2b9c5a5640b13f7b6ce0b1d99fb6fe', '0a06941be2552324a768a7ea00ad4167',
     'Pulseur d''air HS : symptômes, remplacement et ventilation',
     'Ventilation en panne ? Identifiez les symptômes d''un pulseur d''air défaillant, suivez les étapes de remplacement et évitez les erreurs courantes.'),
    (251, 3213, 'poulie-vilebrequin', '461b00e14806868c41a1e240c36f497d', '4950eeb83867f05367781f73647c6da6',
     'Poulie vilebrequin : vibrations, diagnostic et remplacement',
     'Vibrations au ralenti, caoutchouc décollé ou courroie qui déraille ? Contrôlez votre poulie de vilebrequin (poulie damper) et remplacez-la.'),
    (73, 3859, 'kit-de-freins-arriere', '9dbd1a0de30f463502abd0354f80b898', '2a824d1030cef81e6656d6653ad8d839',
     'Kit de freins arrière : symptômes et remplacement',
     'Frein à main qui lâche, freinage bruyant, fuite à l''arrière ? Comment remplacer votre kit de freins arrière : étapes, pièces et erreurs à éviter.'),
    (254, 3874, 'bagues-d-etancheite-moteur', '746d123972f1788f71138c45618a5e56', '2877280c871335d9af5106acb136fee9',
     'Bagues d''étanchéité moteur : fuite d''huile, remplacement',
     'Fuite d''huile à l''avant ou à l''arrière du moteur, traces sur la courroie de distribution ? Contrôlez vos bagues d''étanchéité moteur.'),
    (62, 3902, 'injecteur', 'a1eb271a5f4f77595ea118278ebabb71', '1d57f125e77a5580676a2b3bd2a6c849',
     'Injecteur HS : symptômes, choix et remplacement',
     'Injecteur bouché ou défaillant ? Les symptômes, le choix entre neuf et reconditionné, et les erreurs à éviter pour un remplacement réussi.'),
    (81, 3922, 'sonde-lambda', 'a23edb7649a91216cfeb398248d50aee', '8988c5c721f6e1620c18aa7dc31c2b3c',
     'Sonde lambda : symptômes, codes défaut et remplacement',
     'Voyant moteur ou contrôle technique refusé ? Les symptômes d''une sonde lambda HS, les codes P0130 à P0167 et le choix de la bonne référence.');

  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id IN (SELECT id FROM titres_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE e.m = t.md5_avant), count(*) FILTER (WHERE e.m = t.md5_apres)
    INTO v_avant, v_apres
    FROM titres_r3 t
    JOIN public.__seo_r3_keyword_plan p ON p.skp_id = t.id AND p.skp_pg_id = t.pg_id AND jsonb_typeof(p.skp_seo_brief) = 'object'
    CROSS JOIN LATERAL (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) AS m) e;

  IF v_apres = v_total THEN
    RAISE NOTICE 'titres R3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'titres R3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(p.skp_id, jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description'))
    INTO v_reste
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id IN (SELECT id FROM titres_r3);

  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = (p.skp_seo_brief - 'meta_title' - 'meta_description')
                         || jsonb_strip_nulls(jsonb_build_object('meta_title', t.titre, 'meta_description', t.descr))
    FROM titres_r3 t
   WHERE p.skp_id = t.id AND p.skp_pg_id = t.pg_id;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'titres R3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  SELECT count(*) INTO v_apres
    FROM titres_r3 t JOIN public.__seo_r3_keyword_plan p ON p.skp_id = t.id
   WHERE md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'titres R3 : % ligne(s) relue(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (
       SELECT jsonb_object_agg(p.skp_id, jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description'))
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id IN (SELECT id FROM titres_r3)) THEN
    RAISE EXCEPTION 'titres R3 : une autre donnée a changé';
  END IF;
END
$titres_r3$;
