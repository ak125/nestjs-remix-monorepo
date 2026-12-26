-- R3 577 et 479. Après OC et OI puis 20261227_seo_r3_kit_embrayage_butee_479.
-- Aller atomique. L’article 103 rend les sections 577 accessibles par la route existante.
-- L’accentuation native change « endommage » dans deux anciens textes au retour.
-- Les deux empreintes de départ sont explicites. Aucune désactivation de déclencheur.
SET LOCAL lock_timeout = '3s';
SET LOCAL statement_timeout = '25s';
SET LOCAL TIME ZONE 'UTC';
SET LOCAL DateStyle = 'ISO, YMD';

DO $volant$
DECLARE
  v_retour constant boolean := false;
  v_article constant jsonb := $txt${"ba_id":"103","ba_pg_id":"577","ba_alias":"volant-moteur-hs-ou-embrayage-use","ba_h1":"Volant moteur HS ou embrayage usé ? Les contrôles à demander","ba_title":"Volant moteur HS ou embrayage usé ? Symptômes et contrôle","ba_descrip":"Claquement au démarrage, vibrations ou embrayage qui patine ? Découvrez comment faire contrôler le volant bimasse et comparer deux devis de remplacement.","ba_preview":"Vous entendez un claquement quand le moteur s’arrête. Ou bien le moteur monte dans les tours, mais la voiture accélère à peine. Ces deux observations orientent le contrôle vers des pistes différentes. Avant d’accepter un devis pour un kit d’embrayage et un volant moteur, demandez ce qui justifie le remplacement de chaque pièce.","ba_content":"<p>Pour comparer deux devis, repérez la ligne du volant moteur. Demandez au garage quel défaut il a constaté et combien coûterait la pose du kit seul si le volant pouvait être conservé.</p>","ba_primary_gamme_slug":"volant-moteur","ba_content_type":"DIAGNOSTIC","ba_cta_link":"https://www.automecanik.com/pieces/volant-moteur-577.html","ba_cta_anchor":"Trouver un volant moteur compatible","ba_visit":"0","ba_tools_count":0}$txt$::jsonb;
  v_kit_initial constant jsonb := $txt${"ba_title":"Changer un kit d'embrayage et volant moteur : guide complet [2026]","ba_h1":"Changer un kit d'embrayage et volant moteur","ba_descrip":"Comment remplacer un kit d'embrayage et volant moteur ? Dépose boîte, outils, couple de serrage, erreurs à éviter. Guide étape par étape [2026].","ba_h2":"Comment changer un kit d'embrayage","ba_preview":"Un kit d’embrayage usé ne transfèrent pas correctement la puissance du moteur a la boîte de vitesses, le passage des vitesses sera difficile voir impossible et le véhicule n’avancera plus","ba_content":"Un <strong>kit d'embrayage</strong> usé ne transfèrent pas correctement la puissance du moteur a la boîte de vitesses, le passage des vitesses sera difficile voir impossible et le véhicule n'avancera plus<br>\n<h3>Pour aller plus loin</h3>\n<ul>\n<li><a href=\"/reference-auto/kit-d-embrayage\">En savoir plus : kit d'embrayage — définition et rôle mécanique</a></li>\n<li><a href=\"/blog-pieces-auto/guide-achat/kit-d-embrayage\">Guide d’achat kit d'embrayage : choisir la bonne référence</a></li>\n<li><a href=\"/pieces/kit-d-embrayage-479.html\">Trouver votre kit d'embrayage compatible avec votre véhicule</a></li>\n</ul>","ba_cta_anchor":"Acheter un kit d'embrayage à prix pas cher"}$txt$::jsonb;
  v_kit_final constant jsonb := $txt${"ba_title":"Kit d’embrayage : symptômes et remplacement","ba_h1":"Kit d’embrayage : quand le changer et que vérifier sur le devis ?","ba_descrip":"Votre embrayage patine ou les vitesses passent mal ? Identifiez les contrôles à demander au garage et comparez les pièces incluses dans chaque devis.","ba_h2":"Comment choisir le kit adapté à votre véhicule ?","ba_preview":"Votre embrayage patine ou les vitesses passent mal ? Identifiez les contrôles à demander au garage et comparez les pièces incluses dans chaque devis.","ba_content":"<p>Votre embrayage patine ou les vitesses passent mal ? Identifiez les contrôles à demander au garage et comparez les pièces incluses dans chaque devis.</p>\n<h3>Pour aller plus loin</h3>\n<ul>\n<li><a href=\"/reference-auto/kit-d-embrayage\">En savoir plus : kit d'embrayage — définition et rôle mécanique</a></li>\n<li><a href=\"/blog-pieces-auto/guide-achat/kit-d-embrayage\">Guide d’achat kit d'embrayage : choisir la bonne référence</a></li>\n<li><a href=\"/pieces/kit-d-embrayage-479.html\">Trouver votre kit d'embrayage compatible avec votre véhicule</a></li>\n</ul>","ba_cta_anchor":"Trouver un kit d’embrayage compatible"}$txt$::jsonb;
  v_kit jsonb;
  v_avant constant jsonb := $txt${"meta_title":"Volant Moteur : Guide Symptomes Bimasse ou Rigide","meta_description":"Bruit au ralenti ou vibrations ? Decouvrez les 6 symptomes d un volant moteur use, bimasse vs rigide, et les erreurs critiques a eviter au remplacement."}$txt$::jsonb;
  v_apres constant jsonb := $txt${"meta_title":"Volant moteur HS ou embrayage usé ? Symptômes et contrôle","meta_description":"Claquement au démarrage, vibrations ou embrayage qui patine ? Découvrez comment faire contrôler le volant bimasse et comparer deux devis de remplacement."}$txt$::jsonb;
  v_date text := to_char(transaction_timestamp(), 'YYYY-MM-DD"T"HH24:MI:SS"Z"');
  v_present boolean;
  v_ligne record;
  v_signature text;
  v_meta jsonb;
  v_billet jsonb;
  v_pass integer;
  r record;
BEGIN
  -- Les alias et les paires gamme/section ne sont pas uniques en base.
  LOCK TABLE public.__blog_advice, public.__seo_gamme_conseil, public.__seo_r3_keyword_plan
    IN SHARE ROW EXCLUSIVE MODE;
  IF (SELECT count(*) FROM public.pieces_gamme WHERE pg_display = '1'
        AND (pg_id, pg_alias) IN ((577,'volant-moteur'), (479,'kit-d-embrayage'))) <> 2
     OR (SELECT count(*) FROM public.__blog_advice WHERE ba_pg_id = '479') <> 1
     OR NOT EXISTS (SELECT FROM public.__blog_advice WHERE ba_pg_id='479' AND ba_id='33')
     OR EXISTS (SELECT FROM public.__blog_guide WHERE bg_alias = v_article->>'ba_alias')
     OR EXISTS (SELECT FROM public.__blog_advice_h2 WHERE ba2_ba_id = '103')
     OR EXISTS (SELECT FROM public.__blog_advice_cross WHERE bac_ba_id='103' OR bac_ba_id_cross='103')
     OR (SELECT count(*) FROM public.__seo_gamme_conseil WHERE sgc_pg_id = '479') <> 12
     OR (SELECT count(*) FROM public.__seo_gamme_conseil WHERE sgc_pg_id = '577') <> 11
     OR NOT EXISTS (SELECT FROM public.__seo_gamme_conseil WHERE sgc_pg_id = '577'
          AND sgc_id = '415' AND sgc_section_type = 'META' AND md5(sgc_content) = 'e422a40ddf764b56dc1c6e59ecf9c349') THEN
    RAISE EXCEPTION 'R3 577/479 : gamme, article ou rattachement inattendu';
  END IF;

  -- 1 : valider tout le lot, 2 : écrire, 3 : relire les valeurs après déclencheurs.
  FOR v_pass IN 1..3 LOOP
    IF v_pass <> 2 THEN
      SELECT count(*) > 0 INTO v_present FROM public.__blog_advice
        WHERE ba_id='103' OR ba_pg_id='577' OR ba_alias=v_article->>'ba_alias'
           OR ba_primary_gamme_slug='volant-moteur';
      IF v_present THEN
        SELECT jsonb_strip_nulls(to_jsonb(b)) INTO STRICT v_billet FROM public.__blog_advice b
          WHERE ba_id='103' OR ba_pg_id='577' OR ba_alias=v_article->>'ba_alias'
             OR ba_primary_gamme_slug='volant-moteur';
        IF (v_billet - 'ba_create' - 'ba_update') IS DISTINCT FROM v_article
            OR v_billet->>'ba_create' IS NULL OR v_billet->>'ba_create' IS DISTINCT FROM v_billet->>'ba_update' THEN
          RAISE EXCEPTION 'R3 577 : article tiers, modifié ou collision';
        END IF;
      END IF;
      IF NOT EXISTS (SELECT FROM public.__blog_advice AS b
            WHERE ba_id='33' AND ba_pg_id='479'
              AND ba_alias='changement-kit-embrayage-et-volant-moteur-use' AND ba_primary_gamme_slug='kit-d-embrayage'
              AND to_jsonb(b) @> (CASE WHEN v_present THEN v_kit_final ELSE v_kit_initial END)) THEN
        RAISE EXCEPTION 'R3 479 : article ou titre modifié';
      END IF;
      SELECT jsonb_build_object('meta_title', skp_seo_brief->'meta_title',
               'meta_description', skp_seo_brief->'meta_description')
        INTO STRICT v_meta FROM public.__seo_r3_keyword_plan
       WHERE skp_pg_id = 577 AND skp_seo_brief IS NOT NULL;
      IF v_meta IS DISTINCT FROM (CASE WHEN v_present THEN v_apres ELSE v_avant END)
         OR NOT EXISTS (SELECT FROM public.__seo_r3_keyword_plan WHERE skp_pg_id=577
              AND skp_id=66 AND skp_status='validated' AND skp_seo_brief IS NOT NULL)
         OR (v_pass = 3 AND v_present = v_retour) THEN
        RAISE EXCEPTION 'R3 577 : métadonnées ou état incohérents';
      END IF;
    END IF;

    FOR r IN SELECT * FROM (VALUES
    ('804', '479', 'S6',
     '0f710967bdb2ac82c55d4f95974525f6', '0f710967bdb2ac82c55d4f95974525f6', '20f86fa96107f5fa3f41b47d552f4f9a',
     $txt$Comment limiter l’usure de l’embrayage ?$txt$, $txt$<p>En côte, utilisez le frein pour immobiliser la voiture. Si vous la retenez en laissant l’embrayage patiner, les garnitures chauffent. Une fois le rapport engagé, retirez le pied de la pédale.</p>
<p>Les démarrages fréquents en ville sollicitent davantage l’embrayage que les longs trajets à allure régulière. À kilométrage égal, deux voitures peuvent donc présenter une usure différente.</p>$txt$, 70, NULL, $txt$[{"type":"web","ref":"https://www.vroomly.com/blog/quand-changer-mon-embrayage/"},{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/notre-portefeuille/voitures-de-tourisme-et-vehicules-industriels-legers/produits/embrayages/"}]$txt$, $txt$editorial-r3-479$txt$, NULL, NULL),
    ('390', '479', 'S1',
     '37bebc252130306656f7fe4e4a4bcdba', '37bebc252130306656f7fe4e4a4bcdba', '28a9abd88f38f41459fd730d6827c47e',
     $txt$À quoi sert le kit d’embrayage ?$txt$, $txt$<p>Votre devis mentionne un « kit complet ». Le prix inclut-il la butée qui équipe votre voiture ? Pour le savoir, demandez au garage la référence du kit et le détail des pièces fournies.</p>
<p>Sur une voiture à boîte manuelle, le mécanisme serre le disque contre le volant moteur pour transmettre le mouvement du moteur à la boîte. Quand vous débrayez, la butée agit sur le mécanisme pour libérer le disque et vous permettre de changer de rapport.</p>$txt$, 10, NULL, $txt$[{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/notre-portefeuille/voitures-de-tourisme-et-vehicules-industriels-legers/produits/embrayages/"},{"type":"web","ref":"https://www.vroomly.com/blog/quand-changer-mon-embrayage/"},{"type":"web","ref":"https://www.vroomly.com/blog/butee-hydraulique-definition-fonctionnement-et-prix/"}]$txt$, $txt$editorial-r3-479$txt$, NULL, NULL),
    ('391', '479', 'S2',
     '39b30b7031a06d2d3f0eba052de8a2d3', '39b30b7031a06d2d3f0eba052de8a2d3', '984a45b05c77e2f78d7a88f54322cca4',
     $txt$Quand faire contrôler l’embrayage ?$txt$, $txt$<p>Si le régime moteur augmente sans que la voiture accélère autant que d’habitude, l’embrayage peut patiner. Une odeur de brûlé peut accompagner ce phénomène. Inutile de provoquer le défaut pour le confirmer. Indiquez au garage quand vous l’avez remarqué et à quelle fréquence.</p>
<p>Si les vitesses passent difficilement ou si la pédale reste enfoncée, signalez-le aussi. Le garage vérifiera si la commande libère correctement le disque. Changer le kit ne résoudra pas une panne de commande extérieure au kit.</p>
<p>Si vous ne pouvez plus changer de vitesse ou avancer normalement, arrêtez-vous dès que vous pouvez le faire en sécurité et appelez l’assistance.</p>$txt$, 20, NULL, $txt$[{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/centre-de-connaissances/bruits-dembrayage/"},{"type":"web","ref":"https://aftermarket.zf.com/en/aftermarket-portal/knowledge-hub/installing-clutches/"},{"type":"web","ref":"https://www.vroomly.com/blog/quand-changer-mon-embrayage/"},{"type":"web","ref":"https://www.idgarages.com/fr-fr/prestations/embrayage/volant-bi-masse-symptomes-de-pannes-et-prix-de-changement"}]$txt$, $txt$editorial-r3-479$txt$, NULL, NULL),
    ('conseil-479-S2_DIAG-1774724235817', '479', 'S2_DIAG',
     'a16a27ab8542405d9478495b2a7cd974', 'a16a27ab8542405d9478495b2a7cd974', 'e50fdb5374d982b44d0d1a4209a8cdb4',
     $txt$Quels indices donner au garage ?$txt$, $txt$<table><thead><tr><th>Signe observé</th><th>Question à poser au garage</th></tr></thead><tbody><tr><td>Le moteur prend des tours mais la voiture accélère à peine.</td><td>Le disque patine-t-il ? Y a-t-il des traces d’huile sur les garnitures ?</td></tr>
<tr><td>Les rapports accrochent malgré la pédale enfoncée.</td><td>La commande permet-elle de débrayer complètement ?</td></tr>
<tr><td>Un bruit apparaît ou disparaît quand la pédale bouge.</td><td>Le bruit vient-il de la butée ou d’un autre élément de la transmission ?</td></tr></tbody></table>$txt$, 25, NULL, $txt$[{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/centre-de-connaissances/bruits-dembrayage/"},{"type":"web","ref":"https://aftermarket.zf.com/en/aftermarket-portal/knowledge-hub/installing-clutches/"},{"type":"web","ref":"https://www.vroomly.com/blog/quand-changer-mon-embrayage/"},{"type":"web","ref":"https://www.idgarages.com/fr-fr/prestations/embrayage/volant-bi-masse-symptomes-de-pannes-et-prix-de-changement"}]$txt$, $txt$editorial-r3-479$txt$, NULL, NULL),
    ('392', '479', 'S3',
     '81d8203ad297077b7a17dfcb9b63472b', '81d8203ad297077b7a17dfcb9b63472b', '2f18d5e298767e62d4d20ed0812957fa',
     $txt$Comment choisir un kit compatible ?$txt$, $txt$<p>Deux voitures du même modèle peuvent recevoir des boîtes différentes. Faites vérifier la référence dans le catalogue du fabricant avec la motorisation, la boîte et, si nécessaire, le numéro de série du véhicule.</p>
<ul><li><strong>Disque et mécanisme.</strong> Comparez la référence prévue avec celle du kit proposé. Le diamètre du disque seul ne suffit pas à identifier le montage.</li>
<li><strong>Contenu de la boîte.</strong> Repérez les pièces incluses et celles que le garage facture à part. Demandez pourquoi une butée figure sur une ligne séparée si le kit en contient déjà une.</li></ul>
<h3>Le kit contient-il la bonne butée d’embrayage ?</h3>
<p>Sur un montage classique, une fourchette actionne la butée. La <strong>butée hydraulique concentrique</strong> intègre le récepteur et fonctionne sans fourchette.</p>
<p>Avant de commander, comparez le montage prévu pour votre véhicule avec la liste des pièces fournies. Si la fiche indique seulement « kit complet », faites confirmer que la butée adaptée est bien incluse.</p>$txt$, 30, NULL, $txt$[{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/notre-portefeuille/voitures-de-tourisme-et-vehicules-industriels-legers/produits/embrayages/"},{"type":"web","ref":"https://www.vroomly.com/blog/butee-hydraulique-definition-fonctionnement-et-prix/"},{"type":"web","ref":"https://aftermarket.zf.com/en/aftermarket-portal/knowledge-hub/installing-clutches/"},{"type":"web","ref":"https://www.vroomly.com/amp/blog/kit-dembrayage-volant-moteur-changement-et-prix/"}]$txt$, $txt$editorial-r3-479$txt$, NULL, NULL),
    ('393', '479', 'S4_DEPOSE',
     '1d24cbf898ccfa790eab40eca59c776d', '1d24cbf898ccfa790eab40eca59c776d', '0222ef55a739330cca8619a05354ac2d',
     $txt$Que vérifie le garage au démontage ?$txt$, $txt$<p>Avant de déposer la boîte, le professionnel contrôle la commande d’embrayage et cherche à localiser les bruits que vous décrivez. Demandez ce que le devis prévoit si la panne vient de la commande.</p>
<p>Une fois la boîte déposée, le mécanicien examine le disque, le mécanisme et la butée. S’il trouve de l’huile sur les garnitures, il recherche l’origine de la fuite pour éviter de contaminer le disque neuf.</p>$txt$, 40, NULL, $txt$[{"type":"web","ref":"https://aftermarket.zf.com/en/aftermarket-portal/knowledge-hub/installing-clutches/"},{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/centre-de-connaissances/bruits-dembrayage/"},{"type":"web","ref":"https://www.idgarages.com/fr-fr/prestations/embrayage/volant-bi-masse-symptomes-de-pannes-et-prix-de-changement"},{"type":"web","ref":"https://www.vroomly.com/amp/blog/kit-dembrayage-volant-moteur-changement-et-prix/"}]$txt$, $txt$editorial-r3-479$txt$, NULL, NULL),
    ('394', '479', 'S4_REPOSE',
     '43ae0136d54591455e6c510855b0008b', '43ae0136d54591455e6c510855b0008b', '0e9a686a1f531c5bd431825af21b51c7',
     $txt$Quels contrôles demander au remontage ?$txt$, $txt$<p>Avant de remonter l’embrayage, le garage vérifie la surface du volant moteur et la compatibilité des pièces neuves. Il centre le disque pour que l’arbre de boîte s’engage sans forcer. Les garnitures doivent rester propres.</p>
<p>La notice de chaque référence précise les points à lubrifier. Sur certaines butées hydrauliques, LuK interdit tout lubrifiant. Si le circuit hydraulique a été ouvert, le professionnel suit la procédure de purge propre au véhicule et à la butée.</p>
<p>À la restitution, demandez si le garage a vérifié la course de la pédale, le passage des rapports et la disparition du symptôme signalé.</p>$txt$, 50, NULL, $txt$[{"type":"web","ref":"https://aftermarket.zf.com/en/aftermarket-portal/knowledge-hub/installing-clutches/"},{"type":"web","ref":"https://vehiclelifetimesolutions.schaeffler.com/medias/LuK-0018-en.PDF?context=bWFzdGVyfGRvY3VtZW50c3wxMjU2MDU5fGFwcGxpY2F0aW9uL3BkZnxkb2N1bWVudHMvaDgzL2gwZS85MzA1MTI1NzE1OTk4LnBkZnwzMzc4Y2MyNTU5OWM4Njk3MmMxN2NlYTA0NTBlYWExZDNkZGNiMDQyYzVmMDhjYTAxNTQyYjk3YTU3ZDcwOTU1#page=2"},{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/centre-de-connaissances/verification-du-volant-bimasse/"},{"type":"web","ref":"https://www.idgarages.com/fr-fr/prestations/embrayage/volant-bi-masse-symptomes-de-pannes-et-prix-de-changement"}]$txt$, $txt$editorial-r3-479$txt$, NULL, NULL),
    ('803', '479', 'S5',
     '463f572f7e871aedb02580df7953ffce', '463f572f7e871aedb02580df7953ffce', '6d7af24f1968d2bed7da5ddd14153079',
     $txt$Quelles erreurs éviter lors du remplacement ?$txt$, $txt$<ul><li><strong>Commander sur le seul nom du modèle.</strong> Faites confirmer la référence du kit et le type de commande avant le démontage.</li>
<li><strong>Poser le disque neuf sans traiter une fuite.</strong> Si l’ancien disque est gras, demandez quelle réparation empêchera l’huile d’atteindre le nouveau.</li>
<li><strong>Forcer la boîte au remontage.</strong> Un disque mal centré peut gêner la repose. Le professionnel doit contrôler son alignement avant de poursuivre.</li></ul>$txt$, 60, NULL, $txt$[{"type":"web","ref":"https://aftermarket.zf.com/en/aftermarket-portal/knowledge-hub/installing-clutches/"},{"type":"web","ref":"https://vehiclelifetimesolutions.schaeffler.com/medias/LuK-0018-en.PDF?context=bWFzdGVyfGRvY3VtZW50c3wxMjU2MDU5fGFwcGxpY2F0aW9uL3BkZnxkb2N1bWVudHMvaDgzL2gwZS85MzA1MTI1NzE1OTk4LnBkZnwzMzc4Y2MyNTU5OWM4Njk3MmMxN2NlYTA0NTBlYWExZDNkZGNiMDQyYzVmMDhjYTAxNTQyYjk3YTU3ZDcwOTU1#page=2"},{"type":"web","ref":"https://www.vroomly.com/blog/quand-changer-mon-embrayage/"},{"type":"web","ref":"https://www.vroomly.com/blog/butee-hydraulique-definition-fonctionnement-et-prix/"},{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/notre-portefeuille/voitures-de-tourisme-et-vehicules-industriels-legers/produits/embrayages/"}]$txt$, $txt$editorial-r3-479$txt$, NULL, NULL),
    ('conseil-479-S_GARAGE-1774724235817', '479', 'S_GARAGE',
     '3252f890f6f85be29b65d5ccd1e6a4fb', '3252f890f6f85be29b65d5ccd1e6a4fb', '04c842c21b383e3a04af46902a75a3ba',
     $txt$Que faire préciser sur le devis ?$txt$, $txt$<p>Demandez le détail des pièces, le temps de main-d’œuvre et le montant total avec les taxes. Convenez avec le garage qu’il vous appellera avant de remplacer une pièce supplémentaire découverte au démontage.</p>$txt$, 67, NULL, $txt$[{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/notre-portefeuille/voitures-de-tourisme-et-vehicules-industriels-legers/produits/embrayages/"},{"type":"web","ref":"https://www.vroomly.com/blog/butee-hydraulique-definition-fonctionnement-et-prix/"},{"type":"web","ref":"https://www.vroomly.com/amp/blog/kit-dembrayage-volant-moteur-changement-et-prix/"}]$txt$, $txt$editorial-r3-479$txt$, NULL, NULL),
    ('805', '479', 'S7',
     'ff96d1c4b0d4565286794098f4f7b21e', 'ff96d1c4b0d4565286794098f4f7b21e', 'ac20b20b10794b25b5811c7bfb81b403',
     $txt$Quelles autres pièces vérifier avec le kit d’embrayage ?$txt$, $txt$<ul><li><a href="/pieces/butee-d-embrayage-48.html">Butée d’embrayage</a> — Vérifiez si le kit comprend le modèle prévu.</li>
<li>Selon le montage, faites contrôler le <a href="/pieces/cable-d-embrayage-478.html">câble</a> ou le circuit hydraulique avec son <a href="/pieces/emetteur-d-embrayage-234.html">émetteur</a> et son <a href="/pieces/recepteur-d-embrayage-620.html">récepteur</a>.</li></ul>
<h4>Faut-il changer le volant moteur en même temps que l’embrayage ?</h4>
<p>Pas systématiquement. Avant de poser le kit neuf, faites vérifier la surface du <a href="/pieces/volant-moteur-577.html">volant moteur</a> en contact avec le disque. Sur un bimasse, demandez aussi si le jeu entre les deux masses respecte les tolérances du fabricant.</p>
<p>Si le garage propose de changer le volant, demandez quel défaut il a relevé ou quelle consigne du constructeur s’applique à votre véhicule. Faites préciser le supplément sur le devis avant de donner votre accord.</p>
<p><a href="/blog-pieces-auto/conseils/volant-moteur">Volant moteur HS ou embrayage usé ? Les contrôles à demander</a></p>$txt$, 80, NULL, $txt$[{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/centre-de-connaissances/verification-du-volant-bimasse/"},{"type":"web","ref":"https://www.idgarages.com/fr-fr/prestations/embrayage/volant-bi-masse-symptomes-de-pannes-et-prix-de-changement"},{"type":"web","ref":"https://www.vroomly.com/amp/blog/kit-dembrayage-volant-moteur-changement-et-prix/"},{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/notre-portefeuille/voitures-de-tourisme-et-vehicules-industriels-legers/produits/embrayages/"},{"type":"web","ref":"https://www.vroomly.com/blog/butee-hydraulique-definition-fonctionnement-et-prix/"}]$txt$, $txt$editorial-r3-479$txt$, NULL, NULL),
    ('806', '479', 'S8',
     '201a082d12995e0dd7198689b3e2e41d', '201a082d12995e0dd7198689b3e2e41d', '087d99e707f51b1a7a8ba4deaad173d5',
     $txt$Questions fréquentes sur le kit d’embrayage$txt$, $txt$<details><summary><b>Que contient un kit d’embrayage ?</b></summary><p>Vérifiez la liste des pièces fournies avec le disque et le mécanisme. Selon la référence, la butée peut être incluse ou vendue séparément.</p></details>
<details><summary><b>Comment reconnaître un embrayage qui patine ?</b></summary><p>Le moteur prend des tours, mais la voiture accélère peu. Faites contrôler l’embrayage et rechercher la cause du patinage avant de commander un kit.</p></details>
<details><summary><b>À quel kilométrage changer l’embrayage ?</b></summary><p>Le kilométrage seul ne permet pas de décider. Décrivez les symptômes au garage et demandez quel contrôle justifie le remplacement.</p></details>
<details><summary><b>Pourquoi deux devis pour le même véhicule diffèrent-ils ?</b></summary><p>Comparez les références des kits, la présence de la butée et les heures de main-d’œuvre. Vérifiez si les deux garages ont inclus les mêmes travaux.</p></details>
<details><summary><b>La butée hydraulique et le récepteur sont-ils deux pièces distinctes ?</b></summary><p>La mention « butée hydraulique concentrique » désigne un ensemble qui intègre le récepteur. Si les deux apparaissent sur le devis, demandez au garage de préciser le montage.</p></details>$txt$, 85, NULL, $txt$[{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/notre-portefeuille/voitures-de-tourisme-et-vehicules-industriels-legers/produits/embrayages/"},{"type":"web","ref":"https://www.vroomly.com/blog/butee-hydraulique-definition-fonctionnement-et-prix/"},{"type":"web","ref":"https://www.vroomly.com/blog/quand-changer-mon-embrayage/"},{"type":"web","ref":"https://www.vroomly.com/amp/blog/kit-dembrayage-volant-moteur-changement-et-prix/"},{"type":"web","ref":"https://aftermarket.zf.com/en/aftermarket-portal/knowledge-hub/installing-clutches/"}]$txt$, $txt$editorial-r3-479$txt$, NULL, NULL),
    ('conseil-577-S5-1771509197644', '577', 'S5',
     '790f20ad364f62369ae623e7e98b7d19', '1b3a549acccf8fbf712b43c64e57131e', '8f9765455d0a5cbc686089a409f6568f',
     $txt$Quelles erreurs éviter avant de donner votre accord ?$txt$, $txt$<ul><li><strong>Condamner le bimasse au premier bruit.</strong> Un démarrage difficile peut aussi venir de la batterie ou du démarreur. Demandez ce qui a permis d’écarter ces pistes.</li><li><strong>Accepter une rectification sans identifier la pièce.</strong> LuK précise qu’il ne faut jamais rectifier la surface de friction d’un volant bimasse. Si un atelier propose cette opération, faites préciser le type de volant et la consigne du fabricant.</li><li><strong>Comparer deux totaux sans lire le détail.</strong> Un devis peut porter sur le kit seul et l’autre inclure le volant moteur. Faites distinguer les pièces et la main-d’œuvre.</li></ul>$txt$, 60, NULL, $txt$[{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/centre-de-connaissances/verification-du-volant-bimasse/"},{"type":"web","ref":"https://www.idgarages.com/fr-fr/prestations/embrayage/volant-bi-masse-symptomes-de-pannes-et-prix-de-changement"},{"type":"web","ref":"https://ru-vehiclelifetimesolutions.schaeffler.com/medias/BR-0231-fr.PDF?context=bWFzdGVyfGRvY3VtZW50c3wxMTUzMjIwfGFwcGxpY2F0aW9uL3BkZnxkb2N1bWVudHMvaDkzL2g4ZC85MzA1NTExOTE5NjQ2LnBkZnw1YWIyM2M0OTEzM2E5MWM2OTcyM2MzNTA2ZDhhM2NmY2ZiNzQ3Y2VhNmZiOWExMThjNDliNDNjMzRlNjhkZTJj#page=4"}]$txt$, $txt$editorial-r3-577$txt$, NULL, NULL),
    ('410', '577', 'S1',
     'a9fe1e83ae34eb9998d503e7bf0cd958', 'a9fe1e83ae34eb9998d503e7bf0cd958', '074a5d07092b2e40afebc816d164e07d',
     $txt$À quoi sert le volant moteur ?$txt$, $txt$<p>Avant d’accepter un devis pour un kit d’embrayage et un volant moteur, demandez ce qui justifie le remplacement de chaque pièce. Un claquement au démarrage et un moteur qui prend des tours sans que la voiture accélère orientent le contrôle vers des pistes différentes.</p><p>Le volant moteur régularise la rotation du moteur et la transmet à l’embrayage. Quand vous relâchez la pédale, le disque d’embrayage vient en appui sur la surface du volant. Cette face du volant fait partie des points à examiner quand on change le disque.</p>
$txt$, 10, NULL, $txt$[{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/notre-portefeuille/voitures-de-tourisme-et-vehicules-industriels-legers/produits/embrayages/"},{"type":"web","ref":"https://www.vroomly.com/blog/comment-reparer-un-volant-moteur-bimasse/"}]$txt$, $txt$editorial-r3-577$txt$, NULL, NULL),
    ('412', '577', 'S2',
     '6e93dd50c1973cc758f22176ce1dce47', '6e93dd50c1973cc758f22176ce1dce47', 'e88474599335996648c0a9619bd06726',
     $txt$Volant moteur ou embrayage, comment faire la différence ?$txt$, $txt$<p>Un embrayage qui patine peut laisser le moteur prendre des tours sans transmettre toute sa puissance aux roues. Un claquement à la coupure du moteur mérite aussi un contrôle du volant bimasse si votre véhicule en est équipé. Notez ce que vous avez constaté, sans chercher à reproduire la panne. Précisez si le moteur était froid ou chaud et si vous touchiez à la pédale d’embrayage.</p>
<p><strong>Si les bruits sont importants ou si la transmission réagit anormalement,</strong> faites contrôler le véhicule sans attendre. En cas de doute sur la sécurité du trajet, arrêtez-vous en lieu sûr et contactez l’assistance.</p>$txt$, 20, NULL, $txt$[{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/centre-de-connaissances/verification-du-volant-bimasse/"},{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/centre-de-connaissances/bruits-dembrayage/"},{"type":"web","ref":"https://www.vroomly.com/blog/quand-changer-mon-embrayage/"}]$txt$, $txt$editorial-r3-577$txt$, NULL, NULL),
    ('conseil-577-S2_DIAG-1774143138', '577', 'S2_DIAG',
     'e4b0b6bf28caafd020f71d7bdba1414b', 'e4b0b6bf28caafd020f71d7bdba1414b', '06a6d6cab07644aefcae2e8b55dcc537',
     $txt$Quels signes signaler au garage ?$txt$, $txt$<table><thead><tr><th>Ce que vous observez</th><th>Les contrôles à demander</th></tr></thead><tbody><tr><td>Un claquement au démarrage ou à l’arrêt du moteur</td>
<td>Le volant bimasse fait partie des pièces à contrôler. Décrivez le moment exact du bruit au garage. Si le moteur démarre difficilement, ZF conseille de vérifier aussi la batterie et le circuit du démarreur.</td></tr>
<tr><td>Des vibrations au ralenti ou au démarrage</td>
<td>Indiquez où vous les ressentez et si elles changent quand vous appuyez sur la pédale. Le moteur, ses supports ou l’embrayage peuvent aussi transmettre des vibrations.</td></tr>
<tr><td>Le moteur prend des tours sans accélération correspondante</td>
<td>Ce décalage peut signaler un embrayage qui patine. Demandez un contrôle de l’embrayage avant de conclure que le volant moteur est usé.</td></tr></tbody></table>$txt$, 25, NULL, $txt$[{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/centre-de-connaissances/verification-du-volant-bimasse/"},{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/centre-de-connaissances/bruits-dembrayage/"},{"type":"web","ref":"https://www.vroomly.com/blog/quand-changer-mon-embrayage/"},{"type":"web","ref":"https://www.idgarages.com/fr-fr/prestations/embrayage/volant-bi-masse-symptomes-de-pannes-et-prix-de-changement"}]$txt$, $txt$editorial-r3-577$txt$, NULL, NULL),
    ('conseil-577-S3-1771509197605', '577', 'S3',
     'fdfbbbc2683e0effc0eab47d82e110aa', 'fdfbbbc2683e0effc0eab47d82e110aa', '01951ee4ef924a3664dc677e3689a71d',
     $txt$Volant moteur bimasse ou monomasse ?$txt$, $txt$<p>Le volant rigide, aussi appelé monomasse, possède une seule masse tournante. Le bimasse comporte deux masses reliées par un système de ressorts qui atténue les vibrations transmises à la boîte de vitesses.</p>
<p>Si votre devis mentionne un « bimasse », ce mot décrit la construction de la pièce. Demandez au garage quel défaut il a constaté sur la vôtre.</p><p>Pour identifier le montage prévu sur votre voiture, comparez la référence d’origine avec celle du devis. <a href="/pieces/volant-moteur-577.html">Rechercher un volant moteur pour mon véhicule</a>.</p>$txt$, 30, NULL, $txt$[{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/notre-portefeuille/voitures-de-tourisme-et-vehicules-industriels-legers/produits/embrayages/"},{"type":"web","ref":"https://www.vroomly.com/blog/comment-reparer-un-volant-moteur-bimasse/"},{"type":"web","ref":"https://www.idgarages.com/fr-fr/prestations/embrayage/volant-bi-masse-symptomes-de-pannes-et-prix-de-changement"}]$txt$, $txt$editorial-r3-577$txt$, NULL, NULL),
    ('413', '577', 'S4_DEPOSE',
     'd64c94dd44ff465cdeea5a17018e1f1f', 'd64c94dd44ff465cdeea5a17018e1f1f', '3b6f1ccd465c8561ec8cf8c7780d85fb',
     $txt$Comment le garage contrôle-t-il le volant bimasse ?$txt$, $txt$<p><strong>Localiser le bruit.</strong> Le professionnel rapproche vos observations du fonctionnement du moteur et de l’embrayage. Il vérifie aussi les autres causes possibles avant de décider d’un démontage.</p>
<p><strong>Examiner la surface de contact.</strong> Si la boîte est déposée, le garage peut inspecter la face du volant sur laquelle s’appuie le disque. Demandez-lui de vous montrer les éventuelles traces de chauffe ou fissures et de vous expliquer leur portée.</p>
<p><strong>Vérifier le jeu entre les masses.</strong> Le garage utilise la méthode et l’outillage prévus pour la référence montée. Si le devis indique « jeu excessif », demandez quelle mesure dépasse la tolérance du fabricant.</p>
$txt$, 40, NULL, $txt$[{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/centre-de-connaissances/verification-du-volant-bimasse/"},{"type":"web","ref":"https://www.idgarages.com/fr-fr/prestations/embrayage/volant-bi-masse-symptomes-de-pannes-et-prix-de-changement"}]$txt$, $txt$editorial-r3-577$txt$, NULL, NULL),
    ('414', '577', 'S4_REPOSE',
     '905ce38a6fbfae6168e71f9b2b9749f0', 'a2d39f2e91863e39c90f1153fc63ca97', 'c4b76c93c088768c7d068f298db51b2a',
     $txt$Faut-il remplacer le volant moteur avec l’embrayage ?$txt$, $txt$<p>Avant de remonter l’embrayage, faites vérifier si l’état du volant permet de le conserver selon les consignes du fabricant.</p><p>Si un défaut impose de le changer, demandez au garage de l’indiquer sur le devis et de préciser le surcoût pendant que la boîte est déposée.</p><p>Si le contrôle est conforme, demandez quelle préconisation propre à votre véhicule justifierait de remplacer les deux pièces.</p>$txt$, 45, NULL, $txt$[{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/centre-de-connaissances/verification-du-volant-bimasse/"},{"type":"web","ref":"https://www.idgarages.com/fr-fr/prestations/embrayage/volant-bi-masse-symptomes-de-pannes-et-prix-de-changement"},{"type":"web","ref":"https://www.vroomly.com/amp/blog/kit-dembrayage-volant-moteur-changement-et-prix/"}]$txt$, $txt$editorial-r3-577$txt$, NULL, NULL),
    ('conseil-577-S6', '577', 'S6',
     '6c5222028cbfaa52bacc04457713e766', '6c5222028cbfaa52bacc04457713e766', 'cfc1d4d09154401bbd908a25d950f05d',
     $txt$Que vérifier à la restitution du véhicule ?$txt$, $txt$<ul><li>Comparez les références facturées avec celles du devis accepté.</li><li>Demandez au garage quels contrôles il a réalisés après le remontage et si le bruit ou les vibrations signalés ont disparu.</li><li>Si le problème persiste, précisez à quel moment il se manifeste et reprenez contact avec l’atelier.</li></ul>$txt$, 65, NULL, $txt$[{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/centre-de-connaissances/verification-du-volant-bimasse/"},{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/centre-de-connaissances/bruits-dembrayage/"}]$txt$, $txt$editorial-r3-577$txt$, NULL, NULL),
    ('conseil-577-S7-1771509197693', '577', 'S7',
     'b41c59a826b90ec2b00127c5fd4e1414', 'b41c59a826b90ec2b00127c5fd4e1414', 'ea4d28f744f8c983f7ef05071bb3e624',
     $txt$Quelles pièces de l’embrayage vérifier ?$txt$, $txt$<ul><li><strong><a href="/pieces/kit-d-embrayage-479.html">Kit d’embrayage</a></strong> — Faites préciser si le disque, le mécanisme et la butée sont fournis.</li></ul><p>Pour préparer cette partie de l’intervention, consultez le <a href="/blog-pieces-auto/conseils/kit-d-embrayage">guide du changement de kit d’embrayage</a>.</p>$txt$, 80, NULL, $txt$[{"type":"web","ref":"https://www.vroomly.com/blog/quand-changer-mon-embrayage/"},{"type":"web","ref":"https://www.vroomly.com/amp/blog/kit-dembrayage-volant-moteur-changement-et-prix/"}]$txt$, $txt$editorial-r3-577$txt$, NULL, NULL),
    ('conseil-577-S8-1771509197732', '577', 'S8',
     '0089d50cad586673c8ca3b38463325d4', '0089d50cad586673c8ca3b38463325d4', 'dfa45aee0932f67d827d119d352c3523',
     $txt$Questions fréquentes sur le volant moteur$txt$, $txt$<details><summary><b>Quelle est la durée de vie d’un volant moteur ?</b></summary><p>Le kilométrage seul ne permet pas de fixer une date de remplacement. Le contrôle renseigne sur l’état actuel de la pièce, sans prédire combien de kilomètres elle durera encore.</p></details>
<details><summary><b>Quel est le prix du remplacement du volant moteur ?</b></summary><p>Le prix dépend de la référence, du temps de dépose et de repose de la boîte et des pièces remplacées avec le volant. Si le garage attend le démontage pour se prononcer, demandez deux montants écrits, avec et sans volant moteur. Convenez qu’il vous appellera avant de l’ajouter au devis.</p></details>
<details><summary><b>Un peu de jeu entre les deux masses suffit-il à conclure que le volant est HS ?</b></summary><p>Le jeu doit être comparé à la tolérance prévue pour la référence montée. Demandez au garage quelle mesure il a relevée et quelle limite le fabricant indique pour ce volant.</p></details>$txt$, 85, NULL, $txt$[{"type":"web","ref":"https://aftermarket.zf.com/fr/portail-aftermarket/centre-de-connaissances/verification-du-volant-bimasse/"},{"type":"web","ref":"https://www.idgarages.com/fr-fr/prestations/embrayage/volant-bi-masse-symptomes-de-pannes-et-prix-de-changement"},{"type":"web","ref":"https://www.vroomly.com/amp/blog/kit-dembrayage-volant-moteur-changement-et-prix/"}]$txt$, $txt$editorial-r3-577$txt$, NULL, NULL)
    ) AS c(id, pg, section, initiale, normalisee, finale, v_title, v_content, v_order, v_quality_score, v_sources, v_enriched_by, v_enriched_at, v_pack_level)
    LOOP
      SELECT * INTO STRICT v_ligne FROM public.__seo_gamme_conseil
       WHERE sgc_pg_id = r.pg AND sgc_section_type = r.section;
      v_signature := md5(concat_ws(chr(31),
        coalesce(v_ligne.sgc_title::text, '<NULL>'),
        coalesce(v_ligne.sgc_content::text, '<NULL>'),
        coalesce(v_ligne.sgc_order::text, '<NULL>'),
        coalesce(v_ligne.sgc_quality_score::text, '<NULL>'),
        coalesce(v_ligne.sgc_sources::text, '<NULL>'),
        coalesce(v_ligne.sgc_enriched_by::text, '<NULL>'),
        coalesce(v_ligne.sgc_enriched_at::text, '<NULL>'),
        coalesce(v_ligne.sgc_pack_level::text, '<NULL>')));
      IF v_ligne.sgc_id IS DISTINCT FROM r.id OR
         (v_present AND v_signature <> r.finale) OR
         (NOT v_present AND v_signature NOT IN (r.initiale, r.normalisee)) THEN
        RAISE EXCEPTION 'R3 % % : version inattendue, vérifier les prérequis', r.pg, r.section;
      END IF;
      IF v_pass = 2 THEN
        UPDATE public.__seo_gamme_conseil
           SET sgc_title = r.v_title::text,
           sgc_content = r.v_content::text,
           sgc_order = r.v_order::integer,
           sgc_quality_score = r.v_quality_score::smallint,
           sgc_sources = r.v_sources::text,
           sgc_enriched_by = r.v_enriched_by::text,
           sgc_enriched_at = r.v_enriched_at::timestamptz,
           sgc_pack_level = r.v_pack_level::text
         WHERE sgc_id = r.id AND sgc_pg_id = r.pg AND sgc_section_type = r.section;
        IF NOT FOUND THEN RAISE EXCEPTION 'Section absente %', r.id; END IF;
      END IF;
    END LOOP;
    IF v_pass = 1 AND v_present <> v_retour THEN RETURN; END IF;
    IF v_pass = 2 THEN
      v_kit := CASE WHEN v_retour THEN v_kit_initial ELSE v_kit_final END;
      UPDATE public.__blog_advice
         SET ba_title = v_kit->>'ba_title',
             ba_h1 = v_kit->>'ba_h1',
             ba_descrip = v_kit->>'ba_descrip',
             ba_h2 = v_kit->>'ba_h2',
             ba_preview = v_kit->>'ba_preview',
             ba_content = v_kit->>'ba_content',
             ba_cta_anchor = v_kit->>'ba_cta_anchor'
       WHERE ba_id = '33' AND ba_pg_id = '479';
      IF NOT FOUND THEN RAISE EXCEPTION 'R3 479 : article absent'; END IF;
      UPDATE public.__seo_r3_keyword_plan
         SET skp_seo_brief = skp_seo_brief || (CASE WHEN v_retour THEN v_avant ELSE v_apres END)
       WHERE skp_id = 66 AND skp_pg_id = 577;
      INSERT INTO public.__blog_advice (ba_id, ba_pg_id, ba_alias, ba_h1, ba_title, ba_descrip, ba_preview, ba_content, ba_primary_gamme_slug, ba_content_type, ba_cta_link, ba_cta_anchor, ba_visit, ba_tools_count, ba_create, ba_update)
    VALUES ($txt$103$txt$, $txt$577$txt$, $txt$volant-moteur-hs-ou-embrayage-use$txt$, $txt$Volant moteur HS ou embrayage usé ? Les contrôles à demander$txt$, $txt$Volant moteur HS ou embrayage usé ? Symptômes et contrôle$txt$, $txt$Claquement au démarrage, vibrations ou embrayage qui patine ? Découvrez comment faire contrôler le volant bimasse et comparer deux devis de remplacement.$txt$, $txt$Vous entendez un claquement quand le moteur s’arrête. Ou bien le moteur monte dans les tours, mais la voiture accélère à peine. Ces deux observations orientent le contrôle vers des pistes différentes. Avant d’accepter un devis pour un kit d’embrayage et un volant moteur, demandez ce qui justifie le remplacement de chaque pièce.$txt$, $txt$<p>Pour comparer deux devis, repérez la ligne du volant moteur. Demandez au garage quel défaut il a constaté et combien coûterait la pose du kit seul si le volant pouvait être conservé.</p>$txt$, $txt$volant-moteur$txt$, $txt$DIAGNOSTIC$txt$, $txt$https://www.automecanik.com/pieces/volant-moteur-577.html$txt$, $txt$Trouver un volant moteur compatible$txt$, $txt$0$txt$, 0, v_date, v_date);
      IF NOT FOUND THEN RAISE EXCEPTION 'R3 577 : échec sur le billet'; END IF;
    END IF;
  END LOOP;
END;
$volant$;
