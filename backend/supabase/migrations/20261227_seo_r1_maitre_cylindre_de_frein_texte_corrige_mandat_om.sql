-- =============================================================================
-- Migration : maître-cylindre de frein, texte servi de la page gamme R1 corrigé (mandat OM)
-- Date      : 2026-12-26
-- Scope     : public.__seo_gamme, gamme 258, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 258, 1 ligne : r1s_hero_subtitle, r1s_safe_table_rows.
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : page courte, prix en euros, « 27 000 références », liens sans numéro ;
--    guide qui promet « au meilleur prix », cite des disques et une marque absente de la vente.
-- TEXTE : un fait technique tient par deux éditeurs indépendants ; la fiche WIKI maitre-cylindre-de-frein
--    et ses captures les portent. Une précaution à une seule source est attribuée. Rapport du mandat OM.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des trois champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_maitre_cylindre_de_frein_texte_corrige_mandat_om.down.sql, à la main.
-- =============================================================================

DO $om_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['5f0f63fe38d1b0cca2c8a00e5f6a18e6'];
  c_apres   constant text := '030d6c974bc3f62adf267faa5c88004e';
  c_guide_avant constant text := '405e339bd4c4dbf165ea51ec7df3bc68';
  c_guide_apres constant text := 'd47990b0fd9bc3994121a7ae317a587a';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '31' AND g.sg_pg_id = '258' FOR UPDATE;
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
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '258' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OM maitre_cylindre_de_frein R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_de_frein R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $om_txt$<h2>Rôle</h2>
<p>Le maître-cylindre de frein envoie la pression du freinage jusqu'aux <a href="/pieces/etrier-de-frein-78.html">étriers</a> et, sur certaines voitures, jusqu'aux <a href="/pieces/cylindre-de-roue-277.html">cylindres de roue</a> des freins à tambour. Une voiture n'en a qu'un : il sert pour l'avant et pour l'arrière.</p>
<p>Il se monte sur le <a href="/pieces/servo-frein-74.html">servofrein</a>, sous le capot. Ce sont deux pièces différentes : vérifiez bien laquelle vous devez commander.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Le maître-cylindre de frein d'une voiture change selon le modèle et son système de freinage. Partez donc toujours du véhicule.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les maîtres-cylindres prévus pour ce véhicule s'affichent.</li>
<li><strong>La date de fabrication</strong> : un même modèle peut avoir reçu plusieurs systèmes de frein. Comparez la date de votre voiture avec la période indiquée sur le produit.</li>
<li><strong>Le diamètre du piston</strong> : il doit être le même que celui de la pièce d'origine. Comparez-le quand le produit l'indique.</li>
<li><strong>Les raccords</strong> : leur nombre, leur place et leur filetage doivent correspondre aux conduites de frein de votre voiture.</li>
<li><strong>L'ABS</strong> : regardez si le produit précise un montage avec ou sans ABS, et comparez avec votre voiture.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de maîtres-cylindres de frein</h2>
<ul>
<li><strong>Avec ou sans bocal</strong> : certains sont vendus avec le bocal de liquide de frein, d'autres sans. Regardez la photo et la description avant de commander.</li>
<li><strong>En aluminium ou en fonte</strong> : les deux existent. C'est la référence prévue pour votre voiture qui compte, pas la matière.</li>
<li><strong>Frein ou embrayage</strong> : l'<a href="/pieces/emetteur-d-embrayage-234.html">émetteur d'embrayage</a> lui ressemble, mais il sert à la pédale d'embrayage. Ne le commandez pas à sa place.</li>
</ul>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/maitre-cylindre-de-frein">définition du maître-cylindre de frein</a>.</p>

<h2>Quel est le prix d'un maître-cylindre de frein ?</h2>
<p>Le prix dépend du véhicule, du type de maître-cylindre et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Avant de comparer, regardez si le bocal et le joint sont fournis. Comptez aussi le liquide de frein neuf pour la purge.</p>
<p>Pour un changement en garage, la main-d'œuvre et la purge du circuit s'ajoutent au prix de la pièce. Demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de freinage en vente pour le maître-cylindre de frein</h2>
<p>Selon votre véhicule, vous trouverez notamment des maîtres-cylindres de frein ATE, Blue Print, Bosch, Delphi, Febi, Ferodo, MGA, NK, NPS, Sasic ou TRW. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Bon diagnostic</strong> : ne roulez pas avec une pédale de frein qui s'enfonce. Faites contrôler aussi les <a href="/pieces/flexible-de-frein-83.html">flexibles</a> et les étriers avant de commander, car la panne peut venir d'une autre pièce.</li>
<li><strong>Servofrein</strong> : faites-le contrôler en même temps. S'il est abîmé, il peut faire fuir le maître-cylindre neuf.</li>
<li><strong>Purge du circuit</strong> : elle est obligatoire après le montage, sur toutes les roues. Prévoyez assez de liquide de frein neuf, du type demandé par le constructeur.</li>
<li><strong>Liquide de frein</strong> : évitez tout contact avec la peau et les yeux. Il abîme aussi la peinture : essuyez-le et rincez à l'eau tout de suite.</li>
<li><strong>Travail sur les freins</strong> : les fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
</ul>
<p>Pour vérifier la panne et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/maitre-cylindre-de-frein">conseils sur le maître-cylindre de frein</a>.</p>

<h2>Commander votre maître-cylindre de frein</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours pour un retour : les conditions sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le maître-cylindre de frein</h2>
<h3>Faut-il acheter un ou deux maîtres-cylindres de frein ?</h3>
<p>Un seul. Sur une voiture, la même pièce sert pour les freins avant et pour les freins arrière.</p>
<h3>Maître-cylindre de frein ou servofrein : quelle pièce choisir ?</h3>
<p>Le maître-cylindre envoie la pression aux freins, le servofrein aide votre pied à appuyer. Les deux pièces sont fixées l'une à l'autre : faites contrôler les deux avant de commander.</p>
<h3>Le maître-cylindre de frein est-il vendu avec son bocal ?</h3>
<p>Cela dépend de la référence. Regardez la photo et la description du produit. Si la pièce est vendue sans bocal, celui de votre voiture doit être en bon état pour servir encore.</p>
<h3>Qu'est-ce qui fait varier le prix d'un maître-cylindre de frein ?</h3>
<p>Le véhicule, le type de maître-cylindre et la marque. Comparez toujours des produits qui contiennent les mêmes pièces.</p>
$om_txt$,
    sg_title = 'Maître cylindre de frein : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Maître cylindre de frein : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Maître-cylindre de frein : prix, marques | AutoMecanik',
    sg_descrip_draft = 'Maître-cylindre de frein. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '31' AND g.sg_pg_id = '258';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_de_frein R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les maîtres-cylindres de frein prévus pour lui.',
    r1s_safe_table_rows = $om_txt$[{"element": "Pièce à commander", "howToCheck": "Vérifiez qu'il s'agit bien du maître-cylindre de frein, et non du servofrein ou de l'émetteur d'embrayage."}, {"element": "Date de fabrication", "howToCheck": "Comparez la date de votre voiture avec la période indiquée sur le produit."}, {"element": "Diamètre du piston", "howToCheck": "Il doit être le même que celui du maître-cylindre d'origine."}, {"element": "Raccords", "howToCheck": "Comptez les conduites branchées sur votre pièce, et comparez leur place avec la photo du produit."}, {"element": "Bocal de liquide de frein", "howToCheck": "Regardez s'il est fourni avec la pièce ou s'il faut garder le vôtre."}, {"element": "ABS", "howToCheck": "Regardez si le produit précise un montage avec ou sans ABS."}]$om_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '258';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_de_frein R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '31' AND g.sg_pg_id = '258' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '258' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_de_frein R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '31' AND g.sg_pg_id = '258')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '258') THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_de_frein R1 (aller) : une autre colonne a changé';
  END IF;
END
$om_r1_aller$;
