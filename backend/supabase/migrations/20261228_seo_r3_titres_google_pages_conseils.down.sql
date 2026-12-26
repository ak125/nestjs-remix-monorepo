-- =============================================================================
-- Migration : RETOUR des titres et descriptions Google de 58 pages conseils (R3)
-- Date      : 2026-12-28
-- Scope     : public.__seo_r3_keyword_plan, colonne skp_seo_brief, clés meta_title et meta_description,
--               58 lignes. Aucun DDL, aucun DELETE, aucune autre clé ni colonne.
-- =============================================================================
-- POURQUOI : remet les textes d'avant, mot pour mot.
-- GARDE : chaque ligne est tenue par sa clé, sa gamme et le md5 de son titre et de sa description.
--    Tout à l'état attendu : corrigé. Tout déjà corrigé : rien à faire. Tout autre cas : erreur, rien n'est écrit.
-- ORDRE : indépendante des autres migrations.
-- RETOUR : rejouer 20261228_seo_r3_titres_google_pages_conseils.sql.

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
    (105, 2, 'demarreur', '1c832bbe01d9a06918fc3fa4eec9a34a', '3aeedc34bb3652adfc15bd4726a3edab',
     'Démarreur HS : symptomes, diagnostic et remplacement',
     'Claquement sans demarrage ou moteur qui ne repond plus ? Diagnostiquez votre demarreur : symptomes critiques, erreurs et remplacement.'),
    (83, 4, 'alternateur', 'afd932b574979b989e8914d812d425c7', '355bc6d1a049fb3e83a5db78e8d33d2b',
     'Alternateur : Guide Symptomes Choix et Remplacement',
     'Voyant batterie allume ou phares qui faiblissent ? Decouvrez les 6 symptomes d un alternateur HS, OE vs reconditionne, et les erreurs critiques a eviter.'),
    (233, 10, 'courroie-d-accessoire', '34fa7ba60ba744652fb7056f2b1a33ee', '11ee1264c83f2310996b1a4d83a3ab99',
     'Courroie accessoire : quand changer, symptomes',
     'Sifflement, courroie fissuree, voyant batterie ? Diagnostiquez votre courroie accessoire et commandez la bonne reference compatible vehicule.'),
    (13, 12, 'pompe-de-direction-assistee', '7b333b2c5a495535fbdc9346f2ea4c13', 'd7f89b35fcb5909bb939b1f9eede19a0',
     'Pompe de direction assistée : symptômes',
     'Guide pompe de direction assistée : diagnostic des symptômes, étapes de remplacement et erreurs à éviter. Purge du circuit expliquée.'),
    (17, 13, 'cardan', 'c331ac5e0d98b2042077c1fb43998058', 'b6cd096d46b33208c91f578a6e34a7bd',
     'Cardan : symptômes d usure, changement et erreurs à éviter',
     'Guide cardan : identifier les claquements et vibrations, étapes de dépose et remontage. Erreurs coûteuses à éviter dont l écrou de moyeu à usage unique.'),
    (30, 40, 'joint-de-collecteur', 'e10a9d2ed95f617207566f4147ab859c', '4617890037b01490437a9ded29a19715',
     'Joint de collecteur : symptomes, remplacement et prix',
     'Sifflement, claquement a froid, suie noire ? Quand et comment remplacer votre joint de collecteur. Erreurs a eviter et pieces associees.'),
    (15, 48, 'butee-d-embrayage', '1256b1343450b7e6780331cdcdded434', 'f13c7b3d65958e216c519f8d46915a38',
     'Butée d embrayage : symptômes',
     'Guide butée d embrayage : reconnaître les bruits caractéristiques, étapes de remplacement avec la boîte et erreurs coûteuses à éviter.'),
    (161, 62, 'feu-clignotant', 'f6377c8d665853f2a63f42b6da972ba9', '4e462f4f046d6d29f0eba2dd9e9bff74',
     'Feu clignotant : symptomes, diagnostic et remplacement',
     'Clignotant lateral HS ou clignotement rapide ? Symptomes, diagnostic, remplacement repetiteur clignotant et erreurs a eviter.'),
    (187, 74, 'servo-frein', '7d971c62eafc0371570e76fb7fbaf5ab', '83c5119291bd705c3e9d97640339f0a7',
     'Servo frein : pedale dure, sifflement et remplacement',
     'Pedale de frein tres dure ou sifflement au freinage ? Diagnostiquez votre servo frein, le test simple a faire et les erreurs a eviter.'),
    (292, 158, 'corps-papillon', 'fb84757eb52752d066854ab02d514a0a', '55a54008ad1ba589aa210d2629c1df41',
     NULL,
     NULL),
    (91, 183, 'detendeur-de-climatisation', 'b643469aa75e64aa6c84da68b7f6eb42', 'e034e10697ccecb96c3eed757acee76b',
     'Détendeur climatisation : symptomes',
     'Clim qui givre ou souffle irrégulier ? Diagnostiquez votre détendeur de climatisation : symptomes, erreurs a eviter et guide remplacement.'),
    (120, 243, 'bougie-de-prechauffage', '1096dba32b0c64984f7754f46ef2c1f7', 'c9fe49c25b8b05c568139c594ce343e3',
     'Bougie de prechauffage : symptomes',
     'Demarrage difficile a froid ou fumee blanche persistante ? Identifiez les symptomes et remplacez vos bougies de prechauffage diesel au bon moment.'),
    (25, 247, 'support-moteur', 'e1012a75fd95e2741f3dbcd7a38609df', 'bbc28cc2b75c3af2f5775270493a1dbc',
     'Support moteur HS : bruits, vibrations et remplacement [Guide complet]',
     'Support moteur usé ? Vibrations au ralenti, bruits sourds, à-coups : identifiez les symptômes d''un support HS. Procédure de remplacement et prix moyen.'),
    (275, 259, 'feu-avant', '3c7428f6df5c825b9bead7f33d411b1f', '56cbc88ec47da1d68a2da19814204185',
     'Feu avant : phare opaque, buée, remplacement et réglage',
     'Phare qui ne s''allume plus, condensation à l''intérieur, éclairage insuffisant ? Diagnostic du feu avant, symptômes, quand remplacer et OE vs adaptable guidé ...'),
    (10, 286, 'cremailliere-de-direction', 'e9eaae00fed5c4f79c351c1625283bda', '1d7dfabcba9cfe3a99223f890d7bf919',
     'Cremaillere de direction : role, choix et remplacement',
     'Comment choisir et remplacer votre cremaillere de direction ? 6 criteres de selection, procedure de depose en 8 etapes, erreurs a eviter (dont flexibles serv...'),
    (2, 298, 'balais-d-essuie-glace', '63b93cd3e50dbac74a5e97ff727cfc92', '62793303f597ae133fa9bc57a758ea9e',
     'Choisir ses balais d''essuie-glace : guide complet',
     'Comment choisir les bons balais d''essuie-glace selon la longueur et l''adaptateur, quand les changer et comment les entretenir pour une visibilite optimale.'),
    (204, 306, 'courroie-de-distribution', '5fe6b394626457bad0337c7f26cac635', '663ede592bca012d00693c57aadbec7d',
     'Courroie de distribution : quand changer, symptomes et kit',
     'Echeance depassee, craquelures ou bruit de claquement cote distribution ? Diagnostiquez et remplacez votre courroie de distribution avant la casse moteur.'),
    (235, 307, 'kit-de-distribution', '9d93c6e83abfc8dec8fc1f94a1fc1e9d', '00ecf36900cc61b7dd2096d4a07fcd40',
     'Kit distribution : symptomes, remplacement et erreurs',
     'Grincement au demarrage, bruit de galets, fuite liquide ? Diagnostiquez votre kit de distribution et commandez la bonne reference vehicule.'),
    (70, 310, 'galet-tendeur-de-courroie-d-accessoire', '12f5a958641b3e9ea58272166a02c4e1', '385caf31ec49e4c88965acc17a80aca2',
     'Galet Tendeur Courroie : Guide Symptomes et Choix',
     'Sifflement ou courroie qui patine ? Decouvrez les 7 symptomes d un galet tendeur HS, comment choisir le bon et les erreurs a eviter pour un montage fiable.'),
    (238, 312, 'galet-enrouleur-de-courroie-d-accessoire', '25ebeea056509f040a1debdd1b6354df', 'aabe095f18f47d9369f927701cc76e29',
     'Galet enrouleur courroie : symptomes',
     'Sifflement, grondement ou courroie qui deraille ? Diagnostiquez votre galet enrouleur de courroie accessoire et commandez la bonne reference.'),
    (276, 316, 'thermostat', '9ccc51cde8bc0fc40dc7c2ccf232fb7d', 'e784c8c9007432fc32204b660f7b0ff7',
     'Thermostat moteur : symptomes, remplacement et diagnostic',
     'Surchauffe rapide, chauffage froid, surconsommation ? Diagnostic thermostat : quand changer, OE vs adaptable Wahler Behr, purge circuit. Guide complet.'),
    (270, 318, 'joint-de-culasse', '71acede58d89ae9437b05ea669962461', 'e841a8a93d3b9dd88a04524be6a9d7a2',
     'Joint de culasse : symptomes, remplacement et erreurs',
     'Mayonnaise bouchon huile, fumee blanche echappement ? Diagnostic joint culasse : quand changer, vis obligatoires, OE vs adaptable. Guide complet.'),
    (39, 321, 'joint-de-cache-culbuteurs', '232dbfe496c59a42164b0e98b2425c4d', '133cf8d4e21170a77b03e44c3fa1ab9a',
     'Joint cache culbuteur : symptomes, remplacement et prix',
     'Fuite d huile, odeur brulee ? Decouvrez quand et comment remplacer le joint de cache culbuteurs. Symptomes, etapes depose-repose et pieces associees.'),
    (137, 447, 'compresseur-de-climatisation', 'd1c9e9f5f447b121f812ea99e6cc2800', 'ad450d38b2c50ea0c7437f14bef97133',
     'Compresseur clim : symptomes, remplacement, OE ou adaptable',
     'Clim qui ne refroidit plus, bruit de claquement ou traces d huile ? Diagnostiquez votre compresseur de climatisation, evitez les erreurs et choisissez OE ou ...'),
    (75, 448, 'condenseur-de-climatisation', '87b1096750428fd13bf95de426103fa1', '292ccb14ed54f675b5cfbe0e314f512e',
     'Condenseur Clim : Guide Fuite Symptomes et Choix',
     'Clim qui refroidit mal ou recharges frequentes ? Decouvrez les 9 symptomes d un condenseur HS, comment bien choisir et les pieges a eviter au montage.'),
    (148, 458, 'pompe-a-carburant', '5ddb99ebeda15dc7c14df7fb1590e057', '17e3cf7dbe508041dc50a7fed7936c79',
     'Pompe a carburant : symptomes, remplacement et conseils',
     'Moteur qui cale ou bruit de gemissement dans le reservoir ? Identifiez une pompe a carburant defaillante, evitez les erreurs et choisissez OE ou adaptable.'),
    (155, 467, 'radiateur-de-chauffage', 'd28f5ee9011c08320c16ea11b2c2bcef', 'be0e089dfca16192892de38463befa19',
     'Radiateur de chauffage : fuite, symptomes et remplacement',
     'Buee grasse sur le pare-brise ou odeur sucree dans l habitacle ? Diagnostiquez votre radiateur de chauffage, evitez les erreurs et choisissez le bon remplace...'),
    (64, 470, 'radiateur-de-refroidissement', 'd71d4335a967ebce7bd1ff517ab93469', 'be4cf23d8996c4339601af17be4a57a0',
     'Radiateur : Guide Fuite Surchauffe et Remplacement',
     'Fuite ou surchauffe moteur ? Decouvrez les 6 symptomes d un radiateur defaillant, comment choisir le bon modele et les erreurs a eviter au remplacement.'),
    (176, 471, 'evaporateur-de-climatisation', 'f3124abe09609133a9769c5f340d4d4f', 'eb9396ce377963ece91f09000c0fd34a',
     'Evaporateur clim : mauvaises odeurs',
     'Odeur de moisi ou clim inefficace malgre recharge ? Diagnostiquez votre evaporateur de climatisation, nettoyez ou remplacez et evitez les erreurs de montage.'),
    (181, 475, 'durite-de-refroidissement', 'ce146c2e0b2cea6a4a79c95702323c70', '4a1b2af20ad2851ae5cc75d83266a9bf',
     'Durite de refroidissement : fuite, remplacement et conseils',
     'Durite gonflee, craquelee ou niveau de liquide qui baisse ? Identifiez une durite defaillante, changez-la vous-meme et evitez les erreurs avec les colliers.'),
    (40, 508, 'ventilateur-de-refroidissement', '41cf85221d93384dcfb527bc5f250af4', 'd143ae7740e0137c292a86b5bfc41035',
     'Ventilateur refroidissement : surchauffe, symptomes',
     'Votre moteur surchauffe au ralenti ? Decouvrez les symptomes d un ventilateur HS, les etapes de remplacement et les erreurs a eviter. Guide complet.'),
    (34, 566, 'arbre-a-came', 'f3e137b18bedfbbe69cbcfbc0730860a', 'fd66c6282d774714c845ce47852e26cc',
     'Arbre a came : symptomes, remplacement et prix | Guide',
     'Bruit moteur, claquement ou perte de puissance ? Decouvrez quand et comment remplacer votre arbre a came. Conseils, erreurs a eviter et pieces associees.'),
    (22, 592, 'carter-d-huile', '9326e6cca2cd0f963fed85742bce40b6', '4a295fd98feb6463f17321ab0c5d9206',
     'Carter d''huile : rôle, signes de fuite et remplacement [Guide 2026]',
     'Le carter d''huile stocke l''huile moteur sous le bloc. Fuite, carter bosselé, niveau qui baisse ? Diagnostic, remplacement étape par étape et erreurs à éviter.'),
    (146, 655, 'roulement-de-roue', 'a16d8ad820e31719adc95f5c7fcf1ecc', 'be88b28cda9f2c401b81ac8bd2244222',
     'Roulement de roue : symptomes, diagnostic et remplacement',
     'Ronronnement, vibrations au volant ou roue chaude ? Identifiez les symptomes du roulement de roue use, quand le changer et les erreurs a eviter.'),
    (169, 685, 'faisceau-d-allumage', '0a09f98bc8b9138752daeffac41779de', '4d4adeb693744a89d9fefc1238d10f1f',
     'Faisceau allumage : symptomes, nettoyage et remplacement',
     'Rates moteur ou arc electrique sur les cables ? Diagnostiquez votre faisceau allumage, quand le changer et les erreurs a eviter.'),
    (175, 686, 'bougie-d-allumage', '41087ad6a71961fa156d2fe1892b4c56', 'ff5f13f345ede4a248bb2cc58ef7250c',
     'Bougie allumage : symptomes',
     'Rates moteur, demarrage difficile ou surconsommation ? Diagnostiquez vos bougies allumage, quand les changer et les erreurs a eviter.'),
    (21, 689, 'bobine-d-allumage', '8d673427d8c438541d64f35b18539760', 'e6ccbdc451b89628a1a2e3c8fced4b61',
     'Bobine d allumage : rate moteur, diagnostic et remplacement',
     'Guide bobine d allumage : reconnaître un raté par code OBD P030x, tester à l ohmmètre et remplacer sans endommager le catalyseur.'),
    (29, 807, 'contacteur-de-feu-de-recul', 'f99b7a59cb57a7b22afb1fa3600041ca', '55a54008ad1ba589aa210d2629c1df41',
     NULL,
     NULL),
    (242, 809, 'commande-d-eclairage', '0af6c7b097ef1426d626cfb8774be7a4', '9eb33311b0f00cf3d8f48213ee536a50',
     'Commande eclairage : feux en panne',
     'Commodo bloque, clignotants en panne ou feux intermittents ? Diagnostiquez votre commande d eclairage et commandez la bonne reference vehicule.'),
    (274, 830, 'sonde-de-refroidissement', '87e8c185893f75e1c8cd3f4825b10070', '25572c3a67ebf1ad519bde2508ecfd3f',
     'Sonde de refroidissement : symptomes',
     'Indicateur temperature bloque, ventilateur en permanence ? Diagnostic sonde temperature : quand changer, OE vs adaptable Febi FAE NTK, purge circuit. Guide.'),
    (44, 1067, 'poulie-d-arbre-a-came', '39b6bb44007548eb847ee718a6ef04e6', '1724ac765b7939f77e1409872cd1d7e6',
     'Poulie d''arbre a came : symptomes, calage et remplacement',
     'Detectez les symptomes d''usure de votre poulie d''arbre a came. Guide calage, erreurs a eviter et pieces associees pour un remplacement sans casse moteur.'),
    (82, 1145, 'vanne-egr', '48418f46ae2f1c00d0ac0362fd8f383e', 'c2d784acd1413494102e078871e919d5',
     'Vanne EGR : symptomes, nettoyage et remplacement',
     'Perte de puissance, fumee noire, voyant moteur ? Guide vanne EGR : symptomes d encrassement, nettoyage, remplacement et erreurs a eviter.'),
    (35, 1211, 'colonne-de-direction', '38828a8628a49ef3409d93a0314da1bd', 'e7cfab7edfe4e855e2da6bce92ffc65b',
     'Colonne de direction : symptômes d''usure, changement et prix',
     'Jeu au volant, craquements, voyant direction ? Les 6 symptômes d''usure de la colonne de direction, étapes de changement et prix. Guide complet.'),
    (271, 1256, 'fap', '606f115c8abebbb7d74ead6f08a19fcd', '3cd4f9a5d7e754557ce53d043382d712',
     'FAP : voyant allumé, nettoyage',
     'Voyant FAP allumé, perte de puissance, fumée noire ? Diagnostic du filtre à particules diesel : quand nettoyer, quand changer, FAP OE vs OES, guidé par véhic...'),
    (248, 1260, 'pompe-a-eau', 'b47e9b84cab6b695ce6ecf7d901cbe6b', '59655b8a505969ad3fca838e1c4bfe5b',
     'Pompe a eau : symptomes fuite, remplacement et diagnostic',
     'Fuite sous le moteur, surchauffe ou bruit de roulement ? Diagnostiquez votre pompe a eau et commandez la bonne reference vehicule.'),
    (114, 1385, 'commande-de-ventilation', '24569848f9526901ccf332b7eea142f2', '881f63a29d617c151201596f5a5c68f0',
     'Commande de ventilation : symptomes',
     'Boutons qui ne repondent plus, vitesses manquantes ou claquements ? Diagnostiquez la commande de ventilation : symptomes, erreurs et quand la remplacer.'),
    (118, 1389, 'kit-de-chaine-de-distribution', '3107329800df1005d9a1694b858bec5c', '98a06b0b5f9d99fd9cc48102705803f5',
     'Kit de chaine distribution : symptomes',
     'Cliquetis au demarrage ou voyant moteur code p0016 ? Le kit de chaine distribution est peut-etre use : symptomes, risques, quand changer selon votre moteur.'),
    (100, 1561, 'leve-vitre', '67dac381a7b2bb6ab0abc26f7583de24', '0150bbf1f2351dfd2afa52b64bdd3894',
     'Leve-vitre : vitre bloquee, diagnostic et remplacement',
     'Vitre qui ne monte plus ou descend toute seule ? Cable casse ou mecanisme use. Guide complet leve-vitre : symptomes, erreurs et remplacement soi-meme.'),
    (36, 1750, 'boitier-de-prechauffage', '6a1ef0bb2dd812576b2b6a36d65e75af', 'a3e750ee3d6166b3a1a04a143f6abef1',
     'Boîtier préchauffage diesel : symptômes',
     'Voyant préchauffage allumé, démarrage difficile à froid ? Identifiez les symptômes d''un boîtier HS et suivez nos conseils pour le remplacer sans erreur.'),
    (113, 2066, 'rotule-de-direction', 'e192f274fc4ea8b26c49be1d799543d8', 'a470340f8e6d61349f04c71343e0febf',
     'Rotule de direction : symptomes, diagnostic et remplacement',
     'Jeu au volant ou claquements en tournant ? Diagnostiquez votre rotule de direction : symptomes, risques et remplacement.'),
    (60, 2234, 'turbo', 'db50ca6117e7d5f03a9c64c86672fe66', '14d148267f54d7b089b16013a42048f2',
     'Turbo : Guide Complet Symptomes et Remplacement',
     'Turbo qui siffle ou fume ? Decouvrez les 6 symptomes d un turbo HS, quand le remplacer, neuf ou reconditionne, et nos conseils pour eviter la casse moteur.'),
    (126, 2462, 'rotule-de-suspension', '48716a13cac89bc15d470884d8dd0970', '0fca286a5cac847ef5cdab12a60f9e49',
     'Rotule de suspension : claquements',
     'Claquements sur dos d ane, vehicule qui tire ou soufflet dechire ? Diagnostiquez votre rotule de suspension et remplacez-la au bon moment.'),
    (37, 2669, 'pulseur-d-air-d-habitacle', '0a06941be2552324a768a7ea00ad4167', '6c2b9c5a5640b13f7b6ce0b1d99fb6fe',
     'Pulseur d''air HS : symptomes, remplacement et ventilation',
     'Ventilation en panne ? Identifiez les symptomes d''un pulseur d''air defaillant, suivez les etapes de remplacement et evitez les erreurs courantes.'),
    (251, 3213, 'poulie-vilebrequin', '4950eeb83867f05367781f73647c6da6', '461b00e14806868c41a1e240c36f497d',
     'Poulie vilebrequin : vibrations, diagnostic et remplacement',
     'Vibrations au ralenti, caoutchouc decolle ou courroie qui deraille ? Diagnostiquez votre poulie vilebrequin et commandez la bonne reference OE.'),
    (73, 3859, 'kit-de-freins-arriere', '2a824d1030cef81e6656d6653ad8d839', '9dbd1a0de30f463502abd0354f80b898',
     'Kit freins arriere : symptomes, remplacement et prix',
     'Frein a main qui lache, freinage bruyant, fuite arriere ? Guide complet pour remplacer votre kit de freins arriere : etapes, pieces et erreurs a eviter.'),
    (254, 3874, 'bagues-d-etancheite-moteur', '2877280c871335d9af5106acb136fee9', '746d123972f1788f71138c45618a5e56',
     'Bagues etancheite moteur : fuites huile',
     'Fuite huile avant ou arriere moteur, traces sur courroie de distribution ? Diagnostiquez vos bagues d etancheite moteur avant de commander.'),
    (62, 3902, 'injecteur', '1d57f125e77a5580676a2b3bd2a6c849', 'a1eb271a5f4f77595ea118278ebabb71',
     'Injecteur : Guide Symptomes Choix et Remplacement',
     'Injecteur bouche ou defaillant ? Decouvrez les 6 symptomes, comment choisir entre OE et reconditionne, et les erreurs a eviter pour un remplacement reussi.'),
    (81, 3922, 'sonde-lambda', '8988c5c721f6e1620c18aa7dc31c2b3c', 'a23edb7649a91216cfeb398248d50aee',
     'Sonde Lambda : Guide Symptomes Codes et Remplacement',
     'Voyant moteur ou controle technique refuse ? Decouvrez les 8 symptomes d une sonde lambda HS, codes P0130-P0167, et comment choisir la bonne reference.');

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
