-- =============================================================================
-- Migration : mâchoires de frein, texte servi de la page gamme R1 corrigé (mandat OF)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme, gamme 70, 1 ligne : sg_content, sg_descrip, sg_title_draft, sg_descrip_draft ;
--               public.__seo_r1_gamme_slots, gamme 70, 1 ligne : r1s_hero_subtitle, r1s_safe_table_rows.
--               Aucun DDL, aucun DELETE. Titre Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : prix en euros, « 48 000 références », « 100 % compatibles », « en stock », kilométrages sans
--    deux sources, classement de marques ; guide qui promet « au meilleur prix » et cite des disques.
-- TEXTE : un fait technique tient par deux éditeurs indépendants ; la fiche WIKI machoires-de-frein
--    et ses captures les portent. Une précaution à une seule source est attribuée. Rapport du mandat OF.
-- ORDRE : après 20261226_seo_gamme_promesses_livraison_vocabulaire_mandat_nu.sql, qui a laissé
--    le texte de départ.
-- GARDE : md5 des cinq textes et des trois champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261226_seo_r1_machoires_de_frein_texte_corrige_mandat_of.down.sql, à la main.
-- =============================================================================

DO $of_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 25 décembre 2026.
  c_avant   constant text[] := ARRAY['a1d3c9246fa1d736a64fb21789ffca80'];
  c_apres   constant text := 'e5d45968921a38affc2fd1729abe02a4';
  c_guide_avant constant text := '0b15cd5aac89664e7f40a66f6d888ac8';
  c_guide_apres constant text := '4101b9756000114ead874a39f5678d05';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '15' AND g.sg_pg_id = '70' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_micro_seo_block', public.restore_french_accents(s.r1s_micro_seo_block),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line),
           'r1s_arg1_content', public.restore_french_accents(s.r1s_arg1_content),
           'r1s_arg2_content', public.restore_french_accents(s.r1s_arg2_content),
           'r1s_arg3_content', public.restore_french_accents(s.r1s_arg3_content),
           'r1s_arg4_content', public.restore_french_accents(s.r1s_arg4_content)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '70' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OF machoires_de_frein R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OF machoires_de_frein R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $of_txt$<h2>Rôle</h2>
<p>Les mâchoires de frein freinent les roues équipées d'un frein à tambour, le plus souvent à l'arrière. Quand vous appuyez sur la pédale, le cylindre de roue les écarte. Leur garniture, la matière qui frotte, appuie contre l'intérieur du tambour, et la roue ralentit.</p>
<p>Elles servent aussi au frein à main. Selon ATE, des mâchoires usées allongent la distance d'arrêt. En cas de bruit au freinage, de pédale plus basse ou de frein à main qui tient mal, faites contrôler les freins sans attendre.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Les mâchoires changent selon la voiture et son système de frein. Partez donc toujours du véhicule.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seules les mâchoires prévues pour ce véhicule s'affichent.</li>
<li><strong>La date de fabrication</strong> : un même modèle peut avoir reçu plusieurs systèmes de frein. Comparez la date de votre voiture avec la période indiquée sur le produit.</li>
<li><strong>Les dimensions</strong> : comparez le diamètre du tambour et la largeur de la garniture avec ceux de votre voiture.</li>
<li><strong>Le contenu</strong> : mâchoires seules ou kit. Lisez la liste des pièces fournies.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de mâchoires : seules, en kit ou prémontées</h2>
<ul>
<li><strong>Mâchoires seules</strong> : les mâchoires avec leur garniture, sans les autres pièces du frein.</li>
<li><strong>Kit de mâchoires</strong> : les mâchoires, les cylindres de roue et des accessoires, comme les ressorts. Regardez aussi les <a href="/pieces/kit-de-freins-arriere-3859.html">kits de freins arrière</a>.</li>
<li><strong>Kit prémonté</strong> : les pièces sont déjà assemblées, le montage est plus rapide.</li>
</ul>
<p>Le contenu d'un kit change selon la référence : vérifiez-le avant l'achat. Choisissez des mâchoires homologuées ECE R90, le règlement européen des garnitures de frein de rechange. Pour en savoir plus, lisez la <a href="/reference-auto/machoires-de-frein">définition des mâchoires de frein</a>.</p>
<p>Certaines voitures ont des freins à disque à l'arrière et de petites mâchoires réservées au frein de stationnement. C'est un autre montage : vérifiez bien lequel équipe la vôtre.</p>

<h2>Quel est le prix des mâchoires de frein ?</h2>
<p>Le prix dépend du véhicule, du contenu de la boîte et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Avant de comparer, regardez si la boîte contient seulement les mâchoires ou aussi les cylindres de roue et les ressorts. Vérifiez aussi qu'elle suffit pour les deux roues, gauche et droite.</p>
<p>Pour un changement en garage, la main-d'œuvre s'ajoute au prix des pièces. Demandez un devis qui sépare les deux.</p>

<h2>Les marques de freinage en vente pour les mâchoires</h2>
<p>Selon votre véhicule, vous trouverez notamment des mâchoires ATE, Blue Print, Bosch, Brembo, Delphi, Febi, Ferodo, MGA, Mintex, NK, NPS, Textar ou TRW. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Les deux roues</strong> : changez les mâchoires des deux côtés, gauche et droite. Sinon, la voiture peut tirer d'un côté au freinage.</li>
<li><strong>Tambour</strong> : faites contrôler le <a href="/pieces/tambour-de-frein-123.html">tambour de frein</a>. S'il est abîmé, ou s'il dépasse le diamètre maximal marqué dessus, il se remplace aussi.</li>
<li><strong>Cylindre de roue</strong> : si le <a href="/pieces/cylindre-de-roue-277.html">cylindre de roue</a> fuit, réparez la fuite avant de monter les mâchoires neuves. Une garniture salie par du liquide de frein ou de la graisse freine mal.</li>
<li><strong>Ressorts</strong> : ils perdent de leur force avec le temps. Mieux vaut les changer avec les mâchoires.</li>
<li><strong>Frein à main</strong> : s'il tient mal, faites aussi contrôler son <a href="/pieces/cable-de-frein-a-main-124.html">câble</a> et le système qui rattrape l'usure.</li>
<li><strong>Frein de stationnement électrique</strong> : c'est un autre montage. Il peut demander un outil de diagnostic.</li>
<li><strong>Travail sur les freins</strong> : les fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
</ul>
<p>Pour reconnaître des mâchoires usées et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/machoires-de-frein">conseils sur les mâchoires de frein</a>.</p>

<h2>Commander vos mâchoires de frein</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur les mâchoires de frein</h2>
<h3>Mâchoires ou plaquettes : quelle différence ?</h3>
<p>Les mâchoires s'écartent et appuient contre l'intérieur d'un tambour. Les <a href="/pieces/plaquette-de-frein-402.html">plaquettes</a> serrent un disque. Les unes ne remplacent pas les autres : reprenez les pièces prévues pour votre voiture.</p>
<h3>Mon frein à main ne tient plus : mâchoires ou câble ?</h3>
<p>Les deux sont possibles. Des garnitures devenues trop fines peuvent faire monter le levier plus haut. Un câble abîmé peut aussi être en cause. Faites contrôler les mâchoires, le câble et le réglage avant de commander.</p>
<h3>Qu'est-ce qui fait varier le prix des mâchoires de frein ?</h3>
<p>Le véhicule, la marque et le contenu de la boîte. Comparez toujours des boîtes qui contiennent les mêmes pièces.</p>
$of_txt$,
    sg_title = 'Mâchoires de frein : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Mâchoires de frein : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Mâchoires de frein | ATE, Bosch, TRW | AutoMecanik',
    sg_descrip_draft = 'Mâchoires de frein : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '15' AND g.sg_pg_id = '70';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OF machoires_de_frein R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les mâchoires de frein prévues pour lui.',
    r1s_safe_table_rows = $of_txt$[{"element": "Système de frein", "howToCheck": "Vérifiez que votre voiture a bien des freins à tambour à l'arrière."}, {"element": "Date de fabrication", "howToCheck": "Comparez la date de votre voiture avec la période indiquée sur le produit."}, {"element": "Dimensions", "howToCheck": "Comparez le diamètre du tambour et la largeur de la garniture avec ceux de votre voiture."}, {"element": "Contenu de la boîte", "howToCheck": "Mâchoires seules, ou kit avec les cylindres de roue et les ressorts : lisez la liste."}, {"element": "Quantité", "howToCheck": "Il faut des mâchoires pour les deux roues, gauche et droite."}, {"element": "Pièces voisines", "howToCheck": "Regardez aussi le tambour, le cylindre de roue et les ressorts avant de commander."}]$of_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '70';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OF machoires_de_frein R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '15' AND g.sg_pg_id = '70' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '70' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OF machoires_de_frein R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '15' AND g.sg_pg_id = '70')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '70') THEN
    RAISE EXCEPTION 'mandat OF machoires_de_frein R1 (aller) : une autre colonne a changé';
  END IF;
END
$of_r1_aller$;
