-- =============================================================================
-- Retour : pages conseils R3, remettre la mention « guide d'achat » (mandat OC)
-- =============================================================================
-- Remet le texte d'avant, à sa place exacte, dans les 60 lignes. Tout autre texte : erreur, rien
--    n'est écrit. Gamme 806 : l'ancienne phrase revient ; le déclencheur d'accents y écrit
--    « effectué » au lieu de « effectue ». Les deux formes sont acceptées.

DO $oc_guide_r3_retour$
DECLARE
  v_total  constant integer := 60;
  v_lignes integer;
  v_avant  integer;
  v_apres  integer;
  v_reste  jsonb;
BEGIN
  -- Empreintes : md5 du texte seul. Deux valeurs quand le déclencheur d'accents réécrit un mot.
  CREATE TEMP TABLE oc_guide_r3_retour (pg_id text PRIMARY KEY, md5_avant text[], md5_apres text[], place integer, ancien text, nouveau text) ON COMMIT DROP;
  INSERT INTO oc_guide_r3_retour (pg_id, md5_avant, md5_apres, place, ancien, nouveau) VALUES
    ('2', ARRAY['47fbd3ba1f397b9774e9a061b910a41d'], ARRAY['59dcf3b2f61599e13475d8b39698cd1f'], 1697,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/démarreur">Consulter le guide d''achat démarreur</a></p>'),
    ('4', ARRAY['7bc88e3fe2867d7ab4c4a8ad722af604'], ARRAY['478213022ce27eb0d0a89ee75a124503'], 1615,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/alternateur">Consulter le guide d''achat alternateur</a></p>'),
    ('8', ARRAY['3a0054b0684772649091803ad5d52d84'], ARRAY['6e8bf27129b4de3dd354b207726981ec'], 312,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/filtre-a-air">guide d''achat filtre à air</a> — comparatif marques, critères de choix et prix.</p>'),
    ('9', ARRAY['89472531f966749fa29fcfca28995c8a'], ARRAY['28092f5f00d2d5e7d5c547e6585497f2'], 946,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/filtre-a-carburant">Consulter le guide d''achat filtre à carburant</a></p>'),
    ('10', ARRAY['348962ae641658e984672acbdfe1a5eb'], ARRAY['d69dc70a845728818cfb1bbe9d552456'], 1668,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/courroie-d-accessoire">Consulter le guide d''achat courroie d''accessoire</a></p>'),
    ('12', ARRAY['a7c6df413075eace2c0d350d95f9b1e5'], ARRAY['fe898192a805f41566eca3ee5e20ceeb'], 571,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/pompe-de-direction-assistee">guide d''achat pompe de direction assistée</a> — comparatif marques, critères de choix et prix.</p>'),
    ('13', ARRAY['a96f9099a2ba1e8e611c203aff7d19d4'], ARRAY['3fe403ae13df3351c32e6e80e83ea12c'], 1598,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/cardan">Consulter le guide d''achat cardan</a></p>'),
    ('40', ARRAY['810575467ee036a3d175f5d1fa552332'], ARRAY['f00d4ee29ba9b17de762167b72d5605d'], 2851,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/joint-de-collecteur">guide d''achat joint de collecteur</a> — comparatif marques, critères de choix et prix.</p>'),
    ('48', ARRAY['cb6f71e2aff44edb382d572c8847f1c1'], ARRAY['25d87b27eef71fdeb3372652e7a9831d'], 3025,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/butee-d-embrayage">guide d''achat butée d''embrayage</a> — comparatif marques, critères de choix et prix.</p>'),
    ('50', ARRAY['51f79e0d0c9edb4a3354cc82498ceea3'], ARRAY['58f38f3f15fe7881292939cb9aef626a'], 2946,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/retroviseur-exterieur">guide d''achat rétroviseur  extérieur</a> — comparatif marques, critères de choix et prix.</p>'),
    ('62', ARRAY['45f71692bd33e95795444517d63ff68c'], ARRAY['a0de21675c0aae409b7eae15c85c1398'], 1560,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/feu-clignotant">Consulter le guide d''achat feu clignotant</a></p>'),
    ('70', ARRAY['7a69eb2b13b63d18dddb1098606f4134'], ARRAY['2c55fff6405e5d6797a7965b4c033efd'], 913,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/machoires-de-frein">guide d''achat mâchoires de frein</a> — comparatif marques, critères de choix et prix.</p>'),
    ('83', ARRAY['8c23988d5e02547d21de37f40ee06e80'], ARRAY['b14305cbbc5c9942850b01b858892ee0'], 494,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/flexible-de-frein">guide d''achat flexible de frein</a> — comparatif marques, critères de choix et prix.</p>'),
    ('124', ARRAY['af9a00c613e62a1fc8eb21656fb03897'], ARRAY['dca7532eb22a4ca986ed765902a9b335'], 945,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/cable-de-frein-a-main">guide d''achat câble de frein à main</a> — comparatif marques, critères de choix et prix.</p>'),
    ('158', ARRAY['e1e729e2ab08db635eb04ae2fe0aa260'], ARRAY['91bfb9ee8113fafff04df11c955e1d84'], 2982,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/corps-papillon">guide d''achat boîtier papillon</a> — comparatif marques, critères de choix et prix.</p>'),
    ('234', ARRAY['08bac52361bfcf82f7cc962a233dd957'], ARRAY['388cdcd75a29c76474dfbfa42810cb0b'], 778,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/emetteur-d-embrayage">guide d''achat émetteur d''embrayage</a> — comparatif marques, critères de choix et prix.</p>'),
    ('243', ARRAY['2ac55b88fd6a81d30bb30092768947fd'], ARRAY['832cf06b24141b304cf9d9d9e067bf45'], 1664,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/bougie-de-prechauffage">Consulter le guide d''achat bougie de préchauffage</a></p>'),
    ('259', ARRAY['a7afaefae02dd49dd4f56aef642a732e'], ARRAY['a5f1c50589dd9e3fafd5f962af58983d'], 1611,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/feu-avant">Consulter le guide d''achat feu avant</a></p>'),
    ('273', ARRAY['898928ef26f2333d98b40a42f052180b'], ARRAY['1756b8ea5c6cb850ab35a741168f2c17'], 1611,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/bras-de-suspension">Consulter le guide d''achat bras de suspension</a></p>'),
    ('277', ARRAY['821ccda89882c37305d424d8f30e3c5f'], ARRAY['d1b8f0820bbefab9cf76f17359ae2318'], 1602,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/cylindre-de-roue">Consulter le guide d''achat cylindre de roue</a></p>'),
    ('290', ARRAY['9bec97cf200e12fd36f8c3deaada8a06'], ARRAY['f0e4717a36aeaf0cbb5f608253b12794'], 1706,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/feu-arrière">Consulter le guide d''achat feu arrière</a></p>'),
    ('306', ARRAY['9ae62c6404e3ff7fab7e65feccf81196'], ARRAY['a30554efd24dbd4182a3b8b0b2396960'], 1723,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/courroie-de-distribution">Consulter le guide d''achat courroie de distribution</a></p>'),
    ('310', ARRAY['4f07dd745449dda88f2401aa2fe55551'], ARRAY['616c0f582ee2c500d13ce1d1a4b8a7db'], 1620,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/galet-tendeur-de-courroie-d-accessoire">Consulter le guide d''achat galet tendeur de courroie d''accessoire</a></p>'),
    ('312', ARRAY['0ec05f920eb8117851cc45d67529f30d'], ARRAY['59936bcb01bf7baf14bd6e723369ae53'], 3467,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/galet-enrouleur-de-courroie-d-accessoire">guide d''achat galet enrouleur de courroie d''accessoire</a> — comparatif marques, critères de choix et prix.</p>'),
    ('316', ARRAY['f047172323884e8a8158619a1ac5565e'], ARRAY['f143fd881cec80a0889e98ef895a5fc3'], 2310,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/thermostat">guide d''achat thermostat</a> — comparatif marques, critères de choix et prix.</p>'),
    ('318', ARRAY['2aa55da17e40532e95ae051fbcc6cd10'], ARRAY['5d67721e438ed449a1a96b695b6441cc'], 3095,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/joint-de-culasse">guide d''achat joint de culasse</a> — comparatif marques, critères de choix et prix.</p>'),
    ('321', ARRAY['fec7680b1873a4f536363da1f270476c'], ARRAY['0950cd850c3b8fbb8826d03af837244a'], 2509,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/joint-de-cache-culbuteurs">guide d''achat joint de cache culbuteurs</a> — comparatif marques, critères de choix et prix.</p>'),
    ('407', ARRAY['2e85688ecb2e88fd2471a99f81f7f4aa'], ARRAY['214c0ba64f2b6dcd10d1537229d257b1'], 811,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/temoin-d-usure">guide d''achat témoin d''usure</a> — comparatif marques, critères de choix et prix.</p>'),
    ('412', ARRAY['da613794ca881dc21775685cdd8e49a8'], ARRAY['a504f1b511ddfaa94e1b8683bd3906f8'], 1435,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/capteur-abs">guide d''achat capteur ABS</a> — comparatif marques, critères de choix et prix.</p>'),
    ('415', ARRAY['246a59e6e5b05db57bc4e7e0e1ac3989'], ARRAY['d3fa0dff204a68b270d792e7be29b764'], 2455,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/agregat-de-freinage">guide d''achat agrégat de freinage</a> — comparatif marques, critères de choix et prix.</p>'),
    ('416', ARRAY['80ec53b2d2f2df7c4b6167ce4254b9dc'], ARRAY['5db04f9cdc90368e4a80c3e5d0d9f479'], 1088,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/filtre-de-boite-auto">guide d''achat filtre de boîte auto</a> — comparatif marques, critères de choix et prix.</p>'),
    ('424', ARRAY['8dc764dc43d35c95d507836f712a660f'], ARRAY['3ba422aa35f535a44516dc98d3f15903'], 1623,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/filtre-d-habitacle">guide d''achat filtre d''habitacle</a> — comparatif marques, critères de choix et prix.</p>'),
    ('429', ARRAY['0259e3b40ceaeedb53a5534c06f48fd0'], ARRAY['bf87250460b5b372338537f4a8760e16'], 1538,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/catalyseur">Consulter le guide d''achat catalyseur</a></p>'),
    ('447', ARRAY['8c6f1fede20a28471f25e58f4306e007'], ARRAY['66addb89b0e58d198e4d93d5e97d681d'], 1735,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/compresseur-de-climatisation">Consulter le guide d''achat compresseur de climatisation</a></p>'),
    ('448', ARRAY['3015758b8922f5efcbefe6ede194c28d'], ARRAY['26fa72f29a42a7d02f4b83bdde78b625'], 676,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/condenseur-de-climatisation">guide d''achat condenseur de climatisation</a> — comparatif marques, critères de choix et prix.</p>'),
    ('458', ARRAY['5894b19a822945138260f795772ad248'], ARRAY['cc83d83d7e06c7c6bbcf1ae3f65928c1'], 2986,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/pompe-a-carburant">guide d''achat pompe à carburant</a> — comparatif marques, critères de choix et prix.</p>'),
    ('467', ARRAY['ecc4cac8c4cccf6292efbe32053b66c9'], ARRAY['ae9bae2e2b31bcb7ab630b99a1dbf97e'], 2857,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/radiateur-de-chauffage">guide d''achat radiateur de chauffage</a> — comparatif marques, critères de choix et prix.</p>'),
    ('470', ARRAY['44ed60868d25096931afbcb315933d4a'], ARRAY['0bf71d64748560dc434b18807f8e9c2e'], 2974,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/radiateur-de-refroidissement">guide d''achat radiateur de refroidissement</a> — comparatif marques, critères de choix et prix.</p>'),
    ('471', ARRAY['c66c84d74bc78491b7bf5aea701c6b1c'], ARRAY['c6d0afd92bcacb9aac1141d93071a4be'], 3037,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/evaporateur-de-climatisation">guide d''achat évaporateur de climatisation</a> — comparatif marques, critères de choix et prix.</p>'),
    ('475', ARRAY['88cadddfc8349aea8ea44c4a51f44058'], ARRAY['6b950da876de72ea3a955561246f7c4c'], 1623,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/durite-de-refroidissement">Consulter le guide d''achat durite de refroidissement</a></p>'),
    ('479', ARRAY['5e9f8363d29ede54db1adff0b77ed8bd'], ARRAY['0ddd11282a1045797d9fee07e44809c4'], 1615,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/kit-d-embrayage">Consulter le guide d''achat kit d''embrayage</a></p>'),
    ('508', ARRAY['1d2d1bff0063bbe5809fa419687c97e5'], ARRAY['a3cf1e53cb2de486c62b428501a65fc1'], 1676,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/ventilateur-de-refroidissement">Consulter le guide d''achat ventilateur de refroidissement</a></p>'),
    ('566', ARRAY['b32db743236f157f8ec639c32891f0c7'], ARRAY['488a51e3dcfa8918af6dfceb34caede6'], 685,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/arbre-a-came">guide d''achat arbre à came</a> — comparatif marques, critères de choix et prix.</p>'),
    ('592', ARRAY['6c628efa62e4cc8d75427443cb50d018'], ARRAY['4d3f98d9edda58811bb8f0519b477c65'], 2682,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/carter-d-huile">guide d''achat carter d''huile</a> — comparatif marques, critères de choix et prix.</p>'),
    ('655', ARRAY['f299bb7d72f04bd94a921333164f32e6'], ARRAY['858239dc1a5deda38e5e821f70baf0d9'], 1986,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/roulement-de-roue">guide d''achat roulement de roue</a> — comparatif marques, critères de choix et prix.</p>'),
    ('685', ARRAY['7ac4aaabeab1c8389426a47f34c7d8ca'], ARRAY['28e9c66aa0a8df70c3546c86b07e9263'], 1690,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/faisceau-d-allumage">Consulter le guide d''achat faisceau d''allumage</a></p>'),
    ('686', ARRAY['c948b5dba8b6d080ba3e981405a560b3'], ARRAY['6beff182f61a3aeb8022a76f796ee4ee'], 3099,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/bougie-d-allumage">guide d''achat bougie d''allumage</a> — comparatif marques, critères de choix et prix.</p>'),
    ('689', ARRAY['1aff4059c7ec30cd7ac87fd24bec947e'], ARRAY['52993908d3bb8d176d2fcd91efcdedb2'], 474,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/bobine-d-allumage">guide d''achat bobine d''allumage</a> — comparatif marques, critères de choix et prix.</p>'),
    ('806', ARRAY['de6c363a01e6688c64d00ee0444efc96'], ARRAY['855667738e7d92fce9f37183d4bddb52', '95bd978297205b80421e5d8312551540'], 2540,
     'L''interrupteur est actionné plusieurs milliers de fois par an. Au-delà de 150 000 km sans contrôle, un remplacement préventif est cohérent même sans symptôme déclaré, notamment lors d''une révision complète du circuit de freinage.</li></ul>',
     'L''interrupteur effectue plusieurs milliers d''actionnements par an. Au-delà de 150 000 km sans contrôle, un remplacement préventif est cohérent même sans symptôme déclaré, notamment lors d''une révision complète du circuit de freinage.</li></ul><p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/interrupteur-des-feux-de-freins">guide d''achat interrupteur des feux de freins</a> — comparatif marques, critères de choix et prix.</p>'),
    ('809', ARRAY['6f8b39647a63d8b8b33aa2f78d33bc15'], ARRAY['46bcacfabcd0e8cc34a3563af8413775'], 1603,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/commande-d-eclairage">Consulter le guide d''achat commande d''éclairage</a></p>'),
    ('830', ARRAY['75abebe3a48ac2caa9097817fb72377c'], ARRAY['58f859412441f4bdf68fc8b71188a92f'], 3107,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/sonde-de-refroidissement">guide d''achat sonde de refroidissement</a> — comparatif marques, critères de choix et prix.</p>'),
    ('854', ARRAY['d69eaf0e538e23fd7143864c8158b7b2'], ARRAY['fa7b411e79a47093636ebb08f12c5bf7'], 1043,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/amortisseur">guide d''achat amortisseur</a> — comparatif marques, critères de choix et prix.</p>'),
    ('1067', ARRAY['f4f1bd5439fd54dd883fd7781b802920'], ARRAY['5dff58b35a87b4601b0a7613e11fc919'], 1724,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/poulie-d-arbre-a-came">Consulter le guide d''achat poulie d''arbre à came</a></p>'),
    ('1256', ARRAY['d7ce88c7ba496ef92861a67b8142f588'], ARRAY['64b4ada8274a0b322d3be450114f09ea'], 3751,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/fap">guide d''achat fap</a> — comparatif marques, critères de choix et prix.</p>'),
    ('1385', ARRAY['b5894449f60c70ddba243f1b8168344a'], ARRAY['8a14fbee4521b962912a26b9ba96d8eb'], 738,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/commande-de-ventilation">guide d''achat commande de ventilation</a> — comparatif marques, critères de choix et prix.</p>'),
    ('1389', ARRAY['c5a8c79cd6ac4840e1a5212279ec4265'], ARRAY['ce38be864ae6cc3665b23cc4b610ab6b'], 2723,
     '',
     '<p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/kit-de-chaine-de-distribution">guide d''achat kit de chaîne de distribution</a> — comparatif marques, critères de choix et prix.</p>'),
    ('1561', ARRAY['ddf5c436e6bdcab0dd3f0b309c3b6555'], ARRAY['06cb4fb3e950c39671075c5fdf7cb7a1'], 1671,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/leve-vitre">Consulter le guide d''achat lève-vitre</a></p>'),
    ('3874', ARRAY['5f89499d3fb969bdc61a79f5a69b1933'], ARRAY['372208a31f988dd36b3b076515a64e35'], 1602,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/bagues-d-étanchéité-moteur">Consulter le guide d''achat bagues d''étanchéité moteur</a></p>'),
    ('3902', ARRAY['111733952fd0cbc2f36a539bc6da1095'], ARRAY['369a947fd128fad30df3d3cbeb0e4e48'], 1796,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/injecteur">Consulter le guide d''achat injecteur</a></p>'),
    ('3927', ARRAY['02184f859d1d73316ba5335b32a213a4'], ARRAY['d860fe58831daddca0b3924562771297'], 1623,
     '',
     '<p><a href="/blog-pieces-auto/guide-achat/debitmetre-d-air">Consulter le guide d''achat débitmètre d''air</a></p>');

  PERFORM 1 FROM public.__seo_gamme_conseil c JOIN oc_guide_r3_retour t ON c.sgc_pg_id = t.pg_id AND c.sgc_section_type = 'S3' FOR UPDATE OF c;

  SELECT count(*),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_content, '')) = ANY (t.md5_avant)),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_content, '')) = ANY (t.md5_apres))
    INTO v_lignes, v_avant, v_apres
    FROM oc_guide_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_pg_id = t.pg_id AND c.sgc_section_type = 'S3';

  IF v_lignes = v_total AND v_apres = v_total THEN
    RAISE NOTICE 'mandat OC oc_guide_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_lignes <> v_total OR v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OC oc_guide_r3_retour : % ligne(s) trouvée(s), % au texte attendu sur % ; rien n''est écrit', v_lignes, v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c JOIN oc_guide_r3_retour t ON c.sgc_pg_id = t.pg_id AND c.sgc_section_type = 'S3';

  UPDATE public.__seo_gamme_conseil c
     SET sgc_content = left(c.sgc_content, t.place - 1) || t.nouveau || substr(c.sgc_content, t.place + length(t.ancien))
    FROM oc_guide_r3_retour t
   WHERE c.sgc_pg_id = t.pg_id AND c.sgc_section_type = 'S3'
     AND md5(coalesce(c.sgc_content, '')) = ANY (t.md5_avant);
  GET DIAGNOSTICS v_lignes = ROW_COUNT;
  IF v_lignes <> v_total THEN
    RAISE EXCEPTION 'mandat OC oc_guide_r3_retour : % ligne(s) écrite(s) au lieu de % ; rien n''est écrit', v_lignes, v_total;
  END IF;

  -- Relecture : texte attendu, autres colonnes identiques.
  SELECT count(*) INTO v_apres
    FROM oc_guide_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_pg_id = t.pg_id AND c.sgc_section_type = 'S3'
   WHERE md5(coalesce(c.sgc_content, '')) = ANY (t.md5_apres);
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OC oc_guide_r3_retour : % texte(s) relu(s) conforme(s) sur % ; rien n''est écrit', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_content')
       FROM public.__seo_gamme_conseil c JOIN oc_guide_r3_retour t ON c.sgc_pg_id = t.pg_id AND c.sgc_section_type = 'S3') THEN
    RAISE EXCEPTION 'mandat OC oc_guide_r3_retour : une autre colonne a changé ; rien n''est écrit';
  END IF;
END
$oc_guide_r3_retour$;
