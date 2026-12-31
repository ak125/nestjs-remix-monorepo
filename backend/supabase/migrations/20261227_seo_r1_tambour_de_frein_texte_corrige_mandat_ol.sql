-- =============================================================================
-- Migration : tambour de frein, texte servi de la page gamme R1 corrigé (mandat OL)
-- Date      : 2026-12-26
-- Scope     : public.__seo_gamme, gamme 123, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 123, 1 ligne : r1s_hero_subtitle, r1s_safe_table_rows.
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : page de 1 304 caractères, prix en euros, liens sans numéro, gestes sans sécurité ;
--    guide qui promet « au meilleur prix », classe des marques et emploie des noms de code.
-- TEXTE : un fait technique tient par deux éditeurs indépendants ; la fiche WIKI tambour-de-frein
--    et ses captures les portent. Une précaution à une seule source est attribuée. Rapport du mandat OL.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des trois champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_tambour_de_frein_texte_corrige_mandat_ol.down.sql, à la main.
-- =============================================================================

DO $ol_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 25 décembre 2026.
  c_avant   constant text[] := ARRAY['e9f9d3a4429050649685530f4ad45618'];
  c_apres   constant text := '5b5d1e2d1b9b364e0c109bbd79d249b2';
  c_guide_avant constant text := 'bf3d2f32748d3566f8fb1c76d83ecee0';
  c_guide_apres constant text := '2860d1a45a86855c8a19738589ba310d';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '21' AND g.sg_pg_id = '123' FOR UPDATE;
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
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '123' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OL tambour_de_frein R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OL tambour_de_frein R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $ol_txt$<h2>Rôle</h2>
<p>Le tambour de frein, aussi appelé tambour de roue, est la pièce tournante d'un frein à tambour. Il équipe surtout les roues arrière. Il travaille avec les <a href="/pieces/machoires-de-frein-70.html">mâchoires de frein</a> et le <a href="/pieces/cylindre-de-roue-277.html">cylindre de roue</a>.</p>
<p>Pour bien le choisir, trois points comptent : le véhicule, le roulement de roue, fourni ou non, et la quantité. Il faut deux tambours, un pour chaque roue du même essieu.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Le tambour de frein change selon la voiture et son système de frein. Partez donc toujours du véhicule.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les tambours de frein prévus pour ce véhicule s'affichent.</li>
<li><strong>La date de fabrication</strong> : un même modèle peut avoir reçu plusieurs systèmes de frein. Comparez la date de votre voiture avec la période indiquée sur le produit.</li>
<li><strong>Le système de frein</strong> : vérifiez que votre voiture a bien des freins à tambour à l'arrière. Un tambour ne remplace pas un <a href="/pieces/disque-de-frein-82.html">disque de frein</a>.</li>
<li><strong>Les dimensions</strong> : comparez le diamètre d'origine, la hauteur et les trous de fixation quand le produit les indique. L'intérieur d'un vieux tambour s'élargit avec le temps : ne vous fiez pas à sa seule mesure.</li>
<li><strong>Le roulement et le capteur ABS</strong> : regardez si votre tambour contient le roulement de roue, ou une bague pour le capteur ABS. Reprenez le même montage.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de tambours de frein</h2>
<ul>
<li><strong>Tambour sans roulement</strong> : le <a href="/pieces/roulement-de-roue-655.html">roulement de roue</a> est une pièce à part.</li>
<li><strong>Tambour avec roulement intégré</strong> : le roulement est déjà monté dans la pièce.</li>
<li><strong>Tambour prévu pour l'ABS</strong> : il porte une bague ou un capteur, selon la voiture.</li>
<li><strong>Tambour huilé ou revêtu</strong> : ce sont deux protections contre la rouille. La notice du tambour dit ce qu'il faut nettoyer avant le montage.</li>
<li><strong>Vendu seul ou par deux</strong> : regardez sur le produit combien de tambours contient la boîte.</li>
</ul>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/tambour-de-frein">définition du tambour de frein</a>.</p>

<h2>Quel est le prix d'un tambour de frein ?</h2>
<p>Le prix dépend du véhicule, du type de tambour et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Avant de comparer, regardez si le prix est celui d'un seul tambour ou de deux, et si le roulement de roue est fourni. Comptez aussi les mâchoires si elles sont à changer.</p>
<p>Pour un changement en garage, la main-d'œuvre s'ajoute au prix des pièces. Demandez un devis qui sépare les deux.</p>

<h2>Les marques de freinage en vente pour le tambour</h2>
<p>Selon votre véhicule, vous trouverez notamment des tambours de frein ATE, Blue Print, Bosch, Brembo, Delphi, Febi, MGA, Mintex, NK, NPS, Textar ou TRW. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Les deux roues</strong> : changez les deux tambours du même essieu, gauche et droit. Sinon, la voiture peut tirer d'un côté au freinage.</li>
<li><strong>Diamètre maximal</strong> : il est souvent marqué sur le tambour. Au-delà de cette valeur, la pièce se remplace.</li>
<li><strong>Mâchoires</strong> : des fabricants conseillent de changer les mâchoires avec les tambours. Une garniture salie par du liquide de frein ou de la graisse freine mal.</li>
<li><strong>Cylindre de roue</strong> : s'il fuit, réparez la fuite avant de monter le tambour neuf.</li>
<li><strong>Frein à main</strong> : faites contrôler son <a href="/pieces/cable-de-frein-a-main-124.html">câble</a>, puis réglez ce frein après le montage.</li>
<li><strong>Tambour bloqué</strong> : ne forcez pas et ne frappez jamais en son centre. Un coup de marteau en acier peut l'abîmer.</li>
<li><strong>Travail sur les freins</strong> : les fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
</ul>
<p>Pour savoir si un tambour est à changer et suivre les étapes, lisez nos <a href="/blog-pieces-auto/conseils/tambour-de-frein">conseils sur le tambour de frein</a>.</p>

<h2>Commander votre tambour de frein</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le tambour de frein</h2>
<h3>Faut-il acheter un ou deux tambours de frein ?</h3>
<p>Il en faut deux : les tambours se changent sur les deux roues du même essieu. Si la boîte n'en contient qu'un, commandez-en deux.</p>
<h3>Le roulement est-il fourni avec le tambour arrière ?</h3>
<p>Pas toujours. Certains tambours arrière ont un roulement déjà monté, d'autres non. Lisez la description du produit avant l'achat.</p>
<h3>Tambour ou disque de frein : quelle différence ?</h3>
<p>Dans un frein à tambour, les mâchoires appuient contre l'intérieur du tambour. Dans un frein à disque, les plaquettes serrent un disque. L'un ne remplace pas l'autre : reprenez le système prévu pour votre voiture.</p>
<h3>Qu'est-ce qui fait varier le prix d'un tambour de frein ?</h3>
<p>Le véhicule, le type de tambour et la marque. Comparez toujours des boîtes qui contiennent les mêmes pièces.</p>$ol_txt$,
    sg_title = 'Tambour de frein : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Tambour de frein : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Tambour de frein : prix, marques | AutoMecanik',
    sg_descrip_draft = 'Tambour de frein. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '21' AND g.sg_pg_id = '123';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OL tambour_de_frein R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les tambours de frein prévus pour lui.',
    r1s_safe_table_rows = $ol_txt$[{"element": "Système de frein", "howToCheck": "Vérifiez que votre voiture a bien des freins à tambour à l'arrière."}, {"element": "Date de fabrication", "howToCheck": "Comparez la date de votre voiture avec la période indiquée sur le produit."}, {"element": "Dimensions", "howToCheck": "Le diamètre d'origine et les trous de fixation doivent être ceux prévus pour votre voiture."}, {"element": "Roulement de roue", "howToCheck": "Regardez s'il est intégré au tambour ou vendu à part."}, {"element": "Quantité", "howToCheck": "Il faut deux tambours, un pour chaque roue du même essieu."}, {"element": "Pièces voisines", "howToCheck": "Regardez aussi les mâchoires, le cylindre de roue et le câble de frein à main avant de commander."}]$ol_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '123';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OL tambour_de_frein R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '21' AND g.sg_pg_id = '123' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '123' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OL tambour_de_frein R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '21' AND g.sg_pg_id = '123')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '123') THEN
    RAISE EXCEPTION 'mandat OL tambour_de_frein R1 (aller) : une autre colonne a changé';
  END IF;
END
$ol_r1_aller$;
