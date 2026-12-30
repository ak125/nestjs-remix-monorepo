-- =============================================================================
-- Migration : câble de frein à main, texte servi de la page gamme R1 corrigé (mandat OK)
-- Date      : 2026-12-26
-- Scope     : public.__seo_gamme, gamme 124, 1 ligne : les cinq textes ;
--               public.__seo_r1_gamme_slots, gamme 124, 1 ligne : r1s_hero_subtitle, r1s_safe_table_rows.
--               Aucun DDL, aucun DELETE. Titre Google (sg_title), H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : prix en euros, nombre de références, « en stock », « 100% compatibles », nombre de clics ;
--    guide qui promet « au meilleur prix », cite des disques et une marque absente de la vente.
-- TEXTE : un fait technique tient par deux éditeurs indépendants ; la fiche WIKI cable-de-frein-a-main
--    et ses captures les portent. Une précaution à une seule source est attribuée. Rapport du mandat OK.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des trois champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_cable_de_frein_a_main_texte_corrige_mandat_ok.down.sql, à la main.
-- =============================================================================

DO $ok_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['0c01ad09ff423d0f7576e38ee35a9a8d'];
  c_apres   constant text := '9e098ee0024c7fa021cd17fa461de944';
  c_guide_avant constant text := '889f13c8c10af222ce638e95ef8d0c70';
  c_guide_apres constant text := 'e34df47ea8ee407280573c949e917e7f';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '22' AND g.sg_pg_id = '124' FOR UPDATE;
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
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '124' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OK cable_de_frein_a_main R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OK cable_de_frein_a_main R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $ok_txt$<h2>Rôle</h2>
<p>Le câble de frein à main, ou câble de frein de stationnement, transmet la force du levier aux freins arrière. C'est lui qui retient la voiture une fois garée.</p>
<p>C'est une pièce de sécurité : un câble cassé, rouillé ou bloqué se change. Ne roulez pas avec un frein à main qui ne tient plus ou qui reste serré.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Chaque câble de frein à main est prévu pour un véhicule précis. Partez donc toujours de votre voiture.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les câbles prévus pour ce véhicule s'affichent.</li>
<li><strong>Le frein arrière</strong> : à tambour ou à disque, l'attache du câble n'est pas la même. Vérifiez ce que porte votre voiture.</li>
<li><strong>La place du câble</strong> : gauche, droit ou principal. Lisez cette précision sur le produit quand elle est indiquée.</li>
<li><strong>La longueur et les embouts</strong> : ils doivent être les mêmes que sur le câble d'origine.</li>
<li><strong>La date de fabrication</strong> : un même modèle peut avoir reçu plusieurs systèmes de frein. Comparez la date de votre voiture avec la période indiquée sur le produit.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de câbles de frein à main</h2>
<ul>
<li><strong>Pour freins à tambour</strong> : le câble s'accroche aux <a href="/pieces/machoires-de-frein-70.html">mâchoires de frein</a>, dans la roue.</li>
<li><strong>Pour freins à disque</strong> : le câble s'accroche le plus souvent au levier de l'<a href="/pieces/etrier-de-frein-78.html">étrier de frein</a> arrière. Certaines voitures ont plutôt de petites mâchoires réservées au frein de stationnement.</li>
<li><strong>Principal ou de roue</strong> : selon la voiture, il y a un seul câble, un câble pour chaque roue, ou un câble principal relié aux câbles des roues.</li>
<li><strong>Frein de stationnement électrique</strong> : un moteur serre les freins. Il n'y a en général pas de câble à commander : vérifiez la notice de la voiture.</li>
</ul>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/cable-de-frein-a-main">définition du câble de frein à main</a>.</p>

<h2>Quel est le prix d'un câble de frein à main ?</h2>
<p>Le prix dépend du véhicule, du type de câble et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Avant de comparer, regardez si le prix est celui d'un seul câble, et pour quel côté. Comptez aussi les pièces du frein arrière à changer, s'il y en a.</p>
<p>Pour un changement en garage, la main-d'œuvre et le réglage du frein à main s'ajoutent au prix des pièces. Demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de freinage en vente pour le câble de frein à main</h2>
<p>Selon votre véhicule, vous trouverez notamment des câbles de frein à main ATE, Blue Print, Bosch, Febi, Ferodo, MGA, NK, NPS, Seim ou TRW. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Freins arrière</strong> : faites-les contrôler avant d'acheter. Des <a href="/pieces/machoires-de-frein-70.html">mâchoires</a> usées ou un <a href="/pieces/etrier-de-frein-78.html">étrier</a> arrière bloqué peuvent aussi empêcher le frein à main de tenir.</li>
<li><strong>Tambour</strong> : faites contrôler le <a href="/pieces/tambour-de-frein-123.html">tambour de frein</a>. S'il est abîmé, ou s'il dépasse le diamètre maximal marqué dessus, il se remplace aussi.</li>
<li><strong>L'autre câble</strong> : s'il y en a un de chaque côté, faites contrôler les deux et changez tout câble abîmé.</li>
<li><strong>Réglage</strong> : il est nécessaire après le montage, dans l'ordre demandé par le constructeur : les freins arrière, puis le câble.</li>
<li><strong>Travail sur les freins</strong> : les fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
</ul>
<p>Pour reconnaître un câble abîmé et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/cable-de-frein-a-main">conseils sur le câble de frein à main</a>.</p>

<h2>Commander votre câble de frein à main</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Retours sous 14 jours : les conditions sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le câble de frein à main</h2>
<h3>Combien de câbles de frein à main faut-il acheter ?</h3>
<p>Cela dépend de la voiture et du câble abîmé. Elle peut avoir un seul câble, un câble par roue arrière, ou un câble principal en plus. Regardez sur le produit quel câble est vendu et de quel côté il se monte.</p>
<h3>De quel côté se monte le câble de frein à main ?</h3>
<p>Repérez d'abord le côté du câble abîmé sur la voiture, puis lisez la place indiquée sur le produit. En cas de doute, comparez la référence avec celle du câble d'origine.</p>
<h3>Qu'est-ce qui fait varier le prix d'un câble de frein à main ?</h3>
<p>Le véhicule, le type de câble et la marque. Comparez toujours des câbles prévus pour la même place sur la voiture.</p>$ok_txt$,
    sg_title = 'Câble de frein à main : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Câble de frein à main : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Câble de frein à main : prix, compatibilité | AutoMecanik',
    sg_descrip_draft = 'Câble de frein à main. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '22' AND g.sg_pg_id = '124';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OK cable_de_frein_a_main R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les câbles de frein à main prévus pour lui.',
    r1s_safe_table_rows = $ok_txt$[{"element": "Frein arrière", "howToCheck": "Vérifiez si votre voiture a des freins à tambour ou à disque à l'arrière."}, {"element": "Place du câble", "howToCheck": "Regardez si le câble est prévu pour la gauche, la droite ou le levier."}, {"element": "Longueur et embouts", "howToCheck": "Ils doivent être les mêmes que sur le câble de frein à main d'origine."}, {"element": "Date de fabrication", "howToCheck": "Comparez la date de votre voiture avec la période indiquée sur le produit."}, {"element": "Frein électrique", "howToCheck": "Avec un frein de stationnement électrique, vérifiez dans la notice s'il y a un câble."}, {"element": "Pièces voisines", "howToCheck": "Regardez aussi les mâchoires, le tambour ou les étriers arrière avant de commander."}]$ok_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '124';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OK cable_de_frein_a_main R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '22' AND g.sg_pg_id = '124' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '124' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OK cable_de_frein_a_main R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '22' AND g.sg_pg_id = '124')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '124') THEN
    RAISE EXCEPTION 'mandat OK cable_de_frein_a_main R1 (aller) : une autre colonne a changé';
  END IF;
END
$ok_r1_aller$;
