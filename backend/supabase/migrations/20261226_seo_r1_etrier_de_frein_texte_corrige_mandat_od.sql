-- =============================================================================
-- Migration : étrier de frein, texte servi de la page gamme R1 corrigé (mandat OD)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme, gamme 78, 1 ligne : sg_content, sg_descrip, sg_title_draft, sg_descrip_draft ;
--               public.__seo_r1_gamme_slots, gamme 78, 1 ligne : r1s_hero_subtitle, r1s_safe_table_rows.
--               Aucun DDL, aucun DELETE. sg_title, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : prix, nombres de références et kilométrages écrits à la main, « 100 % compatibles »,
--    Brembo cité alors que la marque n'est pas en vente pour cette gamme, promesses de retour,
--    noms de code dans le tableau du guide, lien vers une page que le serveur retire.
-- TEXTE : un fait technique tient par deux éditeurs indépendants ; une précaution à une seule
--    source est attribuée (« Selon Brembo »). Sources : rapport du mandat OD.
-- ORDRE : après 20261226_seo_gamme_promesses_livraison_vocabulaire_mandat_nu.sql, qui a laissé
--    le texte de départ. Passe aussi quand 20261226_seo_gamme_retours_14_jours_mandat_nd7.sql y a déjà
--    changé la phrase des retours. Dans l'autre ordre, celle de ND7 s'arrêterait : la passer d'abord.
-- GARDE : md5 des cinq textes, dans l'un de ces deux états, et des trois champs du guide.
--    Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261226_seo_r1_etrier_de_frein_texte_corrige_mandat_od.down.sql, à la main.
-- =============================================================================

DO $od_r1_aller$
DECLARE
  -- Deux départs admis : le texte laissé par le lot transversal NU, ou ce texte après les retours à 14 jours (ND7).
  c_avant   constant text[] := ARRAY['649c2ac350deb8808f695126941cdcba', '1e5846b8d69eb4f7d88c3153510b9482'];
  c_apres   constant text := '8d40beafe87bba89c5ece1ee3784f761';
  c_guide_avant constant text := '49008e21725a0282c9961c562486b8cd';
  c_guide_apres constant text := '53ad740a6022cd780cb5d57109ecbe27';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '18' AND g.sg_pg_id = '78' FOR UPDATE;
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '78' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OD etrier_de_frein R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $od_txt$<h2>Rôle</h2>
<p>Quand vous appuyez sur la pédale, le liquide de frein pousse les pistons de l'étrier. Ils serrent les plaquettes contre le disque, et la roue ralentit.</p>
<p>Un étrier grippé, c'est-à-dire bloqué, ou qui laisse couler du liquide est dangereux. Ne roulez pas dans cet état et faites contrôler les freins.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>L'étrier change selon la voiture, l'essieu et le côté. Partez donc toujours du véhicule.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les étriers prévus pour ce véhicule s'affichent.</li>
<li><strong>L'essieu</strong> : avant ou arrière.</li>
<li><strong>Le côté</strong> : gauche ou droite.</li>
<li><strong>Les pistons</strong> : comparez leur nombre avec celui de l'ancien étrier.</li>
<li><strong>Le frein de stationnement</strong> : certains étriers arrière le contiennent, parfois avec un moteur électrique.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de montage : étrier flottant, fixe ou avec frein de stationnement</h2>
<ul>
<li><strong>Étrier flottant</strong> : ses pistons sont d'un seul côté et son corps glisse sur des guides, appelés aussi colonnettes. C'est le plus répandu.</li>
<li><strong>Étrier fixe</strong> : il ne bouge pas et a des pistons des deux côtés du disque. Il équipe surtout des voitures sportives ou haut de gamme.</li>
<li><strong>Étrier arrière avec frein de stationnement</strong> : il freine la roue et tient aussi la voiture à l'arrêt.</li>
</ul>
<p>Le type est imposé par votre voiture : remplacez l'étrier par le même montage. Pour en savoir plus, lisez la <a href="/reference-auto/etrier-de-frein">définition de l'étrier de frein</a>.</p>
<p>Ne confondez pas l'étrier avec le <a href="/pieces/maitre-cylindre-de-frein-258.html">maître-cylindre</a>, commandé par la pédale, ni avec le <a href="/pieces/cylindre-de-roue-277.html">cylindre de roue</a>, qui travaille dans un frein à tambour.</p>

<h2>Quel est le prix d'un étrier de frein ?</h2>
<p>Le prix dépend du véhicule, de l'essieu, du type d'étrier et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Beaucoup d'étriers ont une consigne : une somme rendue quand vous renvoyez l'ancienne pièce. Si l'étrier choisi en a une, elle s'affiche dans votre panier.</p>
<p>Pour un remplacement en garage, la main-d'œuvre, le liquide de frein et la purge du circuit s'ajoutent au prix de l'étrier. Demandez un devis qui sépare ces montants.</p>

<h2>Les marques de freinage en vente pour l'étrier</h2>
<p>Selon votre véhicule, vous trouverez notamment des étriers ATE, Bosch, Budweg Caliper, NK, NPS, Sasic, SNRA ou TRW. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Purge obligatoire</strong> : changer un étrier ouvre le circuit de freinage et laisse entrer de l'air. Ce circuit doit être purgé avant de reprendre la route. Sinon, la pédale devient molle et la voiture met plus de temps à s'arrêter.</li>
<li><strong>Liquide de frein</strong> : prévoyez du liquide neuf, du type demandé par le constructeur. Ne mélangez pas deux types. Évitez tout contact avec la peau et les yeux ; il abîme aussi la peinture.</li>
<li><strong>L'autre étrier</strong> : faites contrôler aussi celui de l'autre roue du même essieu.</li>
<li><strong>Flexible</strong> : faites contrôler le <a href="/pieces/flexible-de-frein-83.html">flexible de frein</a>. S'il est craquelé, gonflé ou abîmé, il se remplace aussi.</li>
<li><strong>Plaquettes et disques</strong> : un étrier grippé use trop vite les <a href="/pieces/plaquette-de-frein-402.html">plaquettes</a> et peut faire surchauffer le <a href="/pieces/disque-de-frein-82.html">disque</a>. Faites-les contrôler avant de commander.</li>
<li><strong>Frein de stationnement électrique</strong> : pour changer l'étrier arrière, il faut un outil de diagnostic.</li>
<li><strong>Travail sur les freins</strong> : selon Brembo, un étrier mal monté peut provoquer un accident. Au moindre doute, confiez le travail à un professionnel. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
</ul>
<p>Pour reconnaître un étrier grippé et suivre les étapes du remplacement, lisez nos <a href="/blog-pieces-auto/conseils/etrier-de-frein">conseils sur l'étrier de frein</a>.</p>

<h2>Commander votre étrier de frein</h2>
<p>Sélectionnez votre véhicule, choisissez l'essieu et le côté, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur l'étrier de frein</h2>
<h3>L'étrier avant et l'étrier arrière sont-ils les mêmes ?</h3>
<p>Non. Chacun est prévu pour sa place. À l'arrière, l'étrier peut aussi contenir le frein de stationnement. Choisissez l'essieu et le côté avant de commander.</p>
<h3>Que faut-il prévoir avec un étrier de frein ?</h3>
<p>Du liquide de frein neuf, du type demandé par le constructeur, car la purge du circuit est obligatoire. Un professionnel vous dira si les plaquettes, les disques ou le flexible sont aussi à changer.</p>
<h3>Qu'est-ce qui fait varier le prix d'un étrier de frein ?</h3>
<p>Le véhicule, l'essieu, le type d'étrier, la marque et la consigne éventuelle. Comparez toujours pour le même essieu et le même côté.</p>
$od_txt$,
    sg_title = 'Étrier de frein : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Étriers de frein avant ou arrière, côté gauche ou droit : sélectionnez votre véhicule pour voir les références prévues pour lui. Expédié sous 24-48h.',
    sg_title_draft = 'Étrier de frein | ATE, Bosch, TRW | AutoMecanik',
    sg_descrip_draft = 'Étriers de frein avant ou arrière, côté gauche ou droit : sélectionnez votre véhicule pour voir les références prévues pour lui. Expédié sous 24-48h.'
   WHERE g.sg_id = '18' AND g.sg_pg_id = '78';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les étriers de frein avant et arrière prévus pour lui.',
    r1s_safe_table_rows = $od_txt$[{"element": "Essieu", "howToCheck": "Avant ou arrière : celui où vous changez l'étrier."}, {"element": "Côté", "howToCheck": "Gauche ou droite : comparez avec l'ancien étrier et la fiche du produit."}, {"element": "Pistons", "howToCheck": "Comparez leur nombre avec celui de l'ancien étrier."}, {"element": "Frein de stationnement", "howToCheck": "À l'arrière, regardez si l'étrier de votre voiture le contient, et s'il est électrique."}, {"element": "Pièces voisines", "howToCheck": "Regardez aussi les plaquettes, le disque et le flexible avant de commander."}, {"element": "Liquide de frein", "howToCheck": "Prévoyez du liquide neuf, du type demandé par le constructeur, pour la purge obligatoire."}]$od_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '78';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '18' AND g.sg_pg_id = '78' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '78' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '18' AND g.sg_pg_id = '78')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '78') THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein R1 (aller) : une autre colonne a changé';
  END IF;
END
$od_r1_aller$;
