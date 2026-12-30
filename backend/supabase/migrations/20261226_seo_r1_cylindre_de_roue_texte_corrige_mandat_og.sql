-- =============================================================================
-- Migration : cylindre de roue, texte servi de la page gamme R1 corrigé (mandat OG)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme, gamme 277, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 277, 1 ligne : r1s_hero_subtitle, r1s_safe_table_rows.
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : page de 871 caractères, prix en euros, « pièce peu coûteuse », liens sans numéro ;
--    guide qui promet « au meilleur prix », cite des disques et une marque absente de la vente.
-- TEXTE : un fait technique tient par deux éditeurs indépendants ; la fiche WIKI cylindre-de-roue
--    et ses captures les portent. Une précaution à une seule source est attribuée. Rapport du mandat OG.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des trois champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261226_seo_r1_cylindre_de_roue_texte_corrige_mandat_og.down.sql, à la main.
-- =============================================================================

DO $og_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 25 décembre 2026.
  c_avant   constant text[] := ARRAY['206b4a392c622df0d8cf510d9615add6'];
  c_apres   constant text := 'a6654c6b7932c59b7f5d39768cb68965';
  c_guide_avant constant text := '5cab642b27c82bc780bb34b44088c35c';
  c_guide_apres constant text := '77698c2102b7e1aea31f3ce1a2bb3842';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '35' AND g.sg_pg_id = '277' FOR UPDATE;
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
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '277' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OG cylindre_de_roue R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OG cylindre_de_roue R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $og_txt$<h2>Rôle</h2>
<p>Le cylindre de roue se trouve dans le frein à tambour, le plus souvent à l'arrière. Quand vous appuyez sur la pédale, le liquide de frein pousse ses pistons. Ils écartent les <a href="/pieces/machoires-de-frein-70.html">mâchoires de frein</a>, qui appuient contre l'intérieur du <a href="/pieces/tambour-de-frein-123.html">tambour</a>, et la roue ralentit.</p>
<p>S'il fuit, le freinage faiblit et le liquide peut salir les garnitures. Ne roulez pas avec une fuite de liquide de frein : faites contrôler la voiture sans attendre.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Le cylindre de roue change selon la voiture et son frein à tambour. Partez donc toujours du véhicule.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les cylindres de roue prévus pour ce véhicule s'affichent.</li>
<li><strong>La date de fabrication</strong> : un même modèle peut avoir reçu plusieurs systèmes de frein. Comparez la date de votre voiture avec la période indiquée sur le produit.</li>
<li><strong>Le diamètre du piston</strong> : il doit être le même que celui du cylindre d'origine. Comparez-le quand le produit l'indique.</li>
<li><strong>Le raccord</strong> : le filetage du cylindre doit correspondre à celui de la conduite de frein de votre voiture.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de cylindres de roue</h2>
<ul>
<li><strong>Avec ou sans régulateur de pression</strong> : certains cylindres ont un régulateur intégré, aussi appelé compensateur. Reprenez le même montage que celui de votre voiture.</li>
<li><strong>En aluminium ou en fonte</strong> : les deux existent. C'est la référence prévue pour votre voiture qui compte, pas la matière.</li>
<li><strong>Seul ou en kit</strong> : le cylindre se vend seul. Certains <a href="/pieces/kit-de-freins-arriere-3859.html">kits de freins arrière</a> réunissent les mâchoires, les cylindres de roue et des accessoires.</li>
</ul>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/cylindre-de-roue">définition du cylindre de roue</a>.</p>

<h2>Quel est le prix d'un cylindre de roue ?</h2>
<p>Le prix dépend du véhicule, du type de cylindre et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Avant de comparer, regardez si le prix est celui d'un seul cylindre ou d'un kit. Comptez aussi les deux roues, gauche et droite, et le liquide de frein neuf pour la purge.</p>
<p>Pour un changement en garage, la main-d'œuvre et la purge du circuit s'ajoutent au prix des pièces. Demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de freinage en vente pour le cylindre de roue</h2>
<p>Selon votre véhicule, vous trouverez notamment des cylindres de roue ATE, Blue Print, Bosch, Delphi, Febi, Ferodo, LPR, MGA, NPS, Sasic ou TRW. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Fuite</strong> : un cylindre de roue qui fuit se change. Ne vous contentez pas de rajouter du liquide de frein : faites chercher la fuite.</li>
<li><strong>Les deux roues</strong> : mieux vaut changer les cylindres des deux côtés, gauche et droit, pour garder un freinage égal.</li>
<li><strong>Mâchoires</strong> : si du liquide a sali les garnitures, changez aussi les <a href="/pieces/machoires-de-frein-70.html">mâchoires de frein</a>. Une garniture salie freine mal.</li>
<li><strong>Tambour</strong> : faites contrôler le <a href="/pieces/tambour-de-frein-123.html">tambour de frein</a>. S'il est abîmé, ou s'il dépasse le diamètre maximal marqué dessus, il se remplace aussi.</li>
<li><strong>Purge du circuit</strong> : elle est obligatoire après le montage. Prévoyez du liquide de frein neuf, du type demandé par le constructeur.</li>
<li><strong>Liquide de frein</strong> : évitez tout contact avec la peau et les yeux. Il abîme aussi la peinture : essuyez-le et rincez à l'eau tout de suite.</li>
<li><strong>Travail sur les freins</strong> : les fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
</ul>
<p>Pour reconnaître une fuite et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/cylindre-de-roue">conseils sur le cylindre de roue</a>.</p>

<h2>Commander votre cylindre de roue</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le cylindre de roue</h2>
<h3>Faut-il acheter un ou deux cylindres de roue ?</h3>
<p>Mieux vaut en prévoir deux, un pour chaque roue du même essieu. Regardez sur le produit combien de cylindres contient la boîte.</p>
<h3>Cylindre de roue seul ou kit de freins arrière : que choisir ?</h3>
<p>Le cylindre seul suffit si les mâchoires et le tambour sont en bon état. Si les mâchoires sont aussi à changer, un <a href="/pieces/kit-de-freins-arriere-3859.html">kit de freins arrière</a> peut réunir les pièces. Vérifiez la liste avant l'achat.</p>
<h3>Qu'est-ce qui fait varier le prix d'un cylindre de roue ?</h3>
<p>Le véhicule, le type de cylindre et la marque. Comparez toujours des boîtes qui contiennent les mêmes pièces.</p>
$og_txt$,
    sg_title = 'Cylindre de roue : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Cylindre de roue : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Cylindre de roue : prix, compatibilité | AutoMecanik',
    sg_descrip_draft = 'Cylindre de roue. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '35' AND g.sg_pg_id = '277';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OG cylindre_de_roue R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les cylindres de roue prévus pour lui.',
    r1s_safe_table_rows = $og_txt$[{"element": "Système de frein", "howToCheck": "Vérifiez que votre voiture a bien des freins à tambour à l'arrière."}, {"element": "Date de fabrication", "howToCheck": "Comparez la date de votre voiture avec la période indiquée sur le produit."}, {"element": "Diamètre du piston", "howToCheck": "Il doit être le même que celui du cylindre de roue d'origine."}, {"element": "Régulateur de pression", "howToCheck": "Regardez si votre cylindre en a un intégré, et reprenez le même montage."}, {"element": "Quantité", "howToCheck": "Mieux vaut changer les cylindres des deux roues, gauche et droite."}, {"element": "Pièces voisines", "howToCheck": "Regardez aussi les mâchoires, le tambour et le flexible de frein avant de commander."}]$og_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '277';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OG cylindre_de_roue R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '35' AND g.sg_pg_id = '277' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '277' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OG cylindre_de_roue R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '35' AND g.sg_pg_id = '277')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '277') THEN
    RAISE EXCEPTION 'mandat OG cylindre_de_roue R1 (aller) : une autre colonne a changé';
  END IF;
END
$og_r1_aller$;
