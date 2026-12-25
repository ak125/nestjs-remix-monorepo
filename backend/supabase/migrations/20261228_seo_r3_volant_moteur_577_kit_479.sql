-- R3 577 et 479. Après OC puis 20261227_seo_r3_kit_embrayage_butee_479.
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
  v_article constant jsonb := $txt${"ba_id":"103","ba_pg_id":"577","ba_alias":"volant-moteur-hs-ou-embrayage-use","ba_h1":"Volant moteur HS ou embrayage usé ? Les contrôles à demander","ba_title":"Volant moteur HS ou embrayage usé ? Symptômes et contrôle","ba_descrip":"Claquement au démarrage, vibrations ou embrayage qui patine ? Découvrez comment faire contrôler le volant bimasse et comparer deux devis de remplacement.","ba_preview":"Vous entendez un claquement quand le moteur s’arrête. Ou bien le moteur monte dans les tours, mais la voiture accélère à peine. Ces deux observations orientent le contrôle vers des pistes différentes. Avant d’accepter un devis pour un kit d’embrayage et un volant moteur, demandez ce qui justifie le remplacement de chaque pièce.","ba_content":"<p>Vous entendez un claquement quand le moteur s’arrête. Ou bien le moteur monte dans les tours, mais la voiture accélère à peine. Ces deux observations orientent le contrôle vers des pistes différentes. Avant d’accepter un devis pour un kit d’embrayage et un volant moteur, demandez ce qui justifie le remplacement de chaque pièce.</p>","ba_primary_gamme_slug":"volant-moteur","ba_content_type":"DIAGNOSTIC","ba_cta_link":"https://www.automecanik.com/pieces/volant-moteur-577.html","ba_cta_anchor":"Trouver un volant moteur compatible","ba_visit":"0","ba_tools_count":0}$txt$::jsonb;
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
    ('392', '479', 'S3',
     '81d8203ad297077b7a17dfcb9b63472b', '81d8203ad297077b7a17dfcb9b63472b', '1010fbeb9ce749da0d5458d8a92647f8',
     $txt$Comment choisir vos kit d'embrayage :$txt$, $txt$<p>Le kit d'embrayage transmet le couple moteur à la boîte de vitesses et permet la séparation temporaire pour changer de rapport. Un kit inadapté — diamètre de disque incorrect, mécanisme trop souple ou trop dur — provoque patinage, vibrations ou difficulté de passage des vitesses dès la mise en route.</p>

<h4>Critères de sélection</h4>
<ul>
  <li><strong>Marque et modèle du véhicule</strong> — la référence constructeur garantit le diamètre de disque, le nombre de cannelures et le type de mécanisme</li>
  <li><strong>Motorisation et couple moteur</strong> — un moteur à fort couple (diesel) requiert un embrayage de capacité supérieure</li>
  <li><strong>Kit complet (disque + mécanisme + butée)</strong> — remplacer les trois composants ensemble : la butée usée détruit un mécanisme neuf rapidement</li>
  <li><strong>Vérifier le volant moteur.</strong> Avant la pose, faites examiner sa surface de friction. LuK interdit de rectifier cette surface sur un volant bimasse.</li>
  <li><strong>Vérifier l'émetteur et le récepteur</strong> — si le circuit hydraulique fuit, le remplacer avec l'embrayage</li>
  <li><strong>Ne pas confondre</strong> avec le volant moteur (pièce séparée, plus lourde) ou le guide d'embrayage</li>
</ul>

<h4>Marques recommandées</h4>
<ul>
  <li><strong>Premium :</strong> LuK, Sachs — équipementiers d'origine sur la quasi-totalité des constructeurs européens</li>
  <li><strong>Standard :</strong> Valeo, Exedy — qualité OES fiable pour la grande majorité des véhicules</li>
  <li><strong>Budget :</strong> Ridex — adaptables, vérifier le diamètre de disque et le type de cannelures avant commande</li>
</ul>

<h3>Le kit contient-il la bonne butée d’embrayage ?</h3>
<p>Sur un montage classique, une fourchette actionne la butée. La <strong>butée hydraulique concentrique</strong> intègre le récepteur et fonctionne sans fourchette.</p>
<p>Avant de commander, comparez le montage prévu pour votre véhicule avec la liste des pièces fournies. Si la fiche indique seulement « kit complet », faites confirmer que la butée adaptée est bien incluse.</p>$txt$, 30, 87, $txt$[{"type":"rag","ref":"gammes/kit-d-embrayage.md","field":"selection.criteria"}]$txt$, $txt$content-gen-skill$txt$, $txt$2026-04-11T10:48:08.745986+00:00$txt$, $txt$standard$txt$),
    ('394', '479', 'S4_REPOSE',
     '43ae0136d54591455e6c510855b0008b', '43ae0136d54591455e6c510855b0008b', 'b0ada33eb8c5cf605b741ab851c76701',
     $txt$Remontage du kit d'embrayage$txt$, $txt$- Vérifier que le <b>kit d'embrayage</b> neuf est identique à celui démonté (diamètre de <b>disque d'embrayage</b>, le type de la <b>butée</b> et les fixations du <b>mécanisme</b>).<br>- Contrôlez le joint d'étanchéité de la boîte de vitesses et remplacez-le si nécessaire.<br>- Contrôlez la <b><a href="/pieces/bague-d-etancheite-cardan-624.html">bague d'étanchéité de cardan</a></b> et remplacez-la si nécessaire.<br>- Avant de remonter l’embrayage, vérifiez l’état du volant moteur selon les consignes du fabricant. En cas de doute, suspendez le remontage et faites contrôler la pièce.<br>- Graissez la <b>butée d'embrayage #LinkGamme_48#</b> et l'arbre primaire.<br>- Mettre en place la <b>butée d'embrayage</b>.<br>- Remontez le <b>disque d'embrayage</b> en utilisant un centreur d'embrayage.<br>- Remontez le <b>mécanisme d'embrayage</b>.<br>- Serrez dans l'ordre préconisé les vis de fixation du <b>mécanisme d'embrayage</b>.<br>- Remontez la boîte de vitesses.<br>- Serrez les vis de fixation de la boîte de vitesses sur le moteur.<br>- Remontez les <b>supports de la boîte de vitesse</b>.<br>- Rebranchez les capteurs de la boîte de vitesse.<br>- Remontez les <b>cardans</b>.<br>- Remontez le <b>démarreur #LinkGamme_2#</b>.<br>- Remontez la commande d'embrayage (<b>câble d'embrayage</b> ou&nbsp;<b>récepteur d'embrayage</b>).<br>- Remontez la <b>tringle de vitesses</b>.<br>- Rebranchez la <b>batterie</b>.<br>- Faire l'appoint d'huile de la boîte de vitesses.<br>- Purgez l'embrayage si le système d'embrayage est hydraulique.<br>- Contrôlez le passage des rapports de vitesses en appuyant sur la <b>pédale d'embrayage</b>.<br>- Démarrez le moteur.<br>- Vérifiez le bonfonctionnement de l'<b>embrayage</b>.
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/kit-d-embrayage">fiche technique Kit d'embrayage</a>.</p>$txt$, 50, 85, $txt$[{"type":"rag","ref":"gammes/kit-d-embrayage.md","field":"installation.steps"}]$txt$, $txt$content-gen-skill$txt$, NULL, NULL),
    ('803', '479', 'S5',
     '463f572f7e871aedb02580df7953ffce', '463f572f7e871aedb02580df7953ffce', 'd9e331e502ffa0e2e5eb6d333ee24352',
     $txt$Erreurs à éviter avec les kit d'embrayage :$txt$, $txt$<p>Le kit d'embrayage est une intervention lourde qui ne se refait pas facilement. Des erreurs lors du remplacement peuvent condamner des pièces neuves dès les premiers kilomètres.</p>
<ol>
  <li><strong>Oubli de remplacer la butée d'embrayage en même temps que le kit</strong> — une butée usée sur un kit neuf se détériore rapidement → le kit complet inclut disque + mécanisme + butée, toujours remplacer les trois en même temps</li>
  <li><strong>Mauvais centrage du disque lors du remontage de la boîte</strong> — un disque non centré empêche l'insertion de la boîte ou casse l'embrayage dès les premiers mètres → utiliser un mandrin de centrage adapté au diamètre de l'arbre primaire</li>
  <li><strong>Contamination du disque par de la graisse lors du montage</strong> — la graisse de montage des cannelures sur le disque détruit le matériau de friction → ne jamais mettre de graisse sur la face de friction du disque, uniquement sur les cannelures</li>
  <li><strong>Poser le disque neuf sans contrôler sa surface d’appui.</strong> Faites examiner la face du volant et contrôler le voile selon la procédure prévue pour ce montage. Signalez toute rayure ou trace de chauffe au professionnel avant la repose.</li>
  <li><strong>Oubli de la purge hydraulique sur embrayage à commande hydraulique</strong> — un circuit hydraulique avec de l'air rend la commande d'embrayage inefficace → purger intégralement le circuit émetteur-récepteur après tout remplacement</li>
</ol>$txt$, 60, 87, $txt$[{"type":"rag","ref":"gammes/kit-d-embrayage.md","field":"selection.anti_mistakes"}]$txt$, $txt$content-gen-skill$txt$, $txt$2026-04-04T21:43:49.246+00:00$txt$, $txt$standard$txt$),
    ('805', '479', 'S7',
     'ff96d1c4b0d4565286794098f4f7b21e', 'ff96d1c4b0d4565286794098f4f7b21e', 'bebed3f320aabcba87a71e83c44d2eee',
     $txt$Quelles autres pièces vérifier avec le kit d’embrayage ?$txt$, $txt$<ul><li><b><a href="/pieces/butee-d-embrayage">butée d'embrayage</a></b></li><li><b><a href="/pieces/cable-d-embrayage">câble d'embrayage</a></b></li><li><b><a href="/pieces/emetteur-d-embrayage">émetteur d'embrayage</a></b></li><li><b><a href="/pieces/recepteur-d-embrayage">récepteur d'embrayage</a></b></li><li><b><a href="/pieces/volant-moteur-577.html">volant moteur</a></b></li></ul>
<h4>Faut-il changer le volant moteur en même temps que l’embrayage ?</h4>
<p>Pas systématiquement. Avant de poser le kit neuf, faites vérifier la surface du volant moteur en contact avec le disque. Sur un bimasse, demandez aussi si le jeu entre les deux masses respecte les tolérances du fabricant.</p>
<p>Si le garage propose de changer le volant, demandez quel défaut il a relevé ou quelle consigne du constructeur s’applique à votre véhicule. Faites préciser le supplément sur le devis avant de donner votre accord.</p>
<p><a href="/blog-pieces-auto/conseils/volant-moteur">Volant moteur HS ou embrayage usé ? Les contrôles à demander</a></p>$txt$, 80, 84, $txt$[{"type":"rag","ref":"gammes/kit-d-embrayage.md","field":"domain.related_parts"}]$txt$, $txt$conseil-batch-agent$txt$, $txt$2026-04-04T21:43:49.246+00:00$txt$, $txt$standard$txt$),
    ('806', '479', 'S8',
     '201a082d12995e0dd7198689b3e2e41d', '201a082d12995e0dd7198689b3e2e41d', 'f2b9ea4acb038d07b2bbc3b332201b23',
     $txt$Questions fréquentes sur les kit d'embrayage :$txt$, $txt$<details><summary><b>Kit embrayage OE ou OES : que choisir ?</b></summary><p>Les kits OES (Sachs, LuK, Valeo) sont de qualité équivalente à l'OE et moins chers. Ces équipementiers fournissent les constructeurs. Évitez les kits premiers prix.</p></details>
<details><summary><b>Comment savoir si mon embrayage est usé ?</b></summary><p>Embrayage qui patine (régime monté sans accélération), pédale haute, odeur de brûlé, difficulté à passer les vitesses, vibrations au démarrage.</p></details>
<details><summary><b>Tous les combien changer le kit d'embrayage ?</b></summary><p>Entre 120 000 et 200 000 km selon conduite. Usage urbain ou remorquage l'use plus vite. Pas de périodicité fixe, c'est l'usure qui décide.</p></details>
<details><summary><b>Peut-on changer le kit d'embrayage soi-même ?</b></summary><p>Opération complexe : dépose de la boîte de vitesses obligatoire. Nécessite pont ou fosse, outils spécifiques, centrage du disque. Réservé aux bricoleurs expérimentés.</p></details>
<details><summary><b>Quelle erreur éviter avec le kit d'embrayage ?</b></summary><p>Vérifiez le contenu du kit prévu pour votre montage. Faites contrôler le volant moteur avant la pose du kit. La mention « bimasse » indique le type de volant. Demandez au garage ce qui motive son remplacement. Graisser légèrement les cannelures. Ne pas toucher les garnitures.</p></details>$txt$, 85, 100, $txt$[{"type":"rag","ref":"gammes/kit-d-embrayage.md","field":"rendering.faq"}]$txt$, $txt$content-gen-skill$txt$, $txt$2026-04-04T21:43:49.246+00:00$txt$, NULL),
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
     '23aee4407084e53306b03907730fe986', '23aee4407084e53306b03907730fe986', '06a6d6cab07644aefcae2e8b55dcc537',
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
      UPDATE public.__seo_r3_keyword_plan
         SET skp_seo_brief = skp_seo_brief || (CASE WHEN v_retour THEN v_avant ELSE v_apres END)
       WHERE skp_id = 66 AND skp_pg_id = 577;
      INSERT INTO public.__blog_advice (ba_id, ba_pg_id, ba_alias, ba_h1, ba_title, ba_descrip, ba_preview, ba_content, ba_primary_gamme_slug, ba_content_type, ba_cta_link, ba_cta_anchor, ba_visit, ba_tools_count, ba_create, ba_update)
    VALUES ($txt$103$txt$, $txt$577$txt$, $txt$volant-moteur-hs-ou-embrayage-use$txt$, $txt$Volant moteur HS ou embrayage usé ? Les contrôles à demander$txt$, $txt$Volant moteur HS ou embrayage usé ? Symptômes et contrôle$txt$, $txt$Claquement au démarrage, vibrations ou embrayage qui patine ? Découvrez comment faire contrôler le volant bimasse et comparer deux devis de remplacement.$txt$, $txt$Vous entendez un claquement quand le moteur s’arrête. Ou bien le moteur monte dans les tours, mais la voiture accélère à peine. Ces deux observations orientent le contrôle vers des pistes différentes. Avant d’accepter un devis pour un kit d’embrayage et un volant moteur, demandez ce qui justifie le remplacement de chaque pièce.$txt$, $txt$<p>Vous entendez un claquement quand le moteur s’arrête. Ou bien le moteur monte dans les tours, mais la voiture accélère à peine. Ces deux observations orientent le contrôle vers des pistes différentes. Avant d’accepter un devis pour un kit d’embrayage et un volant moteur, demandez ce qui justifie le remplacement de chaque pièce.</p>$txt$, $txt$volant-moteur$txt$, $txt$DIAGNOSTIC$txt$, $txt$https://www.automecanik.com/pieces/volant-moteur-577.html$txt$, $txt$Trouver un volant moteur compatible$txt$, $txt$0$txt$, 0, v_date, v_date);
      IF NOT FOUND THEN RAISE EXCEPTION 'R3 577 : échec sur le billet'; END IF;
    END IF;
  END LOOP;
END;
$volant$;
