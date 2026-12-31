-- =============================================================================
-- Migration : flexible de frein, texte servi de la page gamme R1 corrigé (mandat OJ)
-- Date      : 2026-12-26
-- Scope     : public.__seo_gamme, gamme 83, 1 ligne : sg_content et deux descriptions Google ;
--               public.__seo_r1_gamme_slots, gamme 83, 1 ligne : r1s_hero_subtitle, r1s_safe_table_rows.
--               Aucun DDL, aucun DELETE. Titres Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : prix en euros, « 100 % compatibles », « en stock », nombre de références, classement de
--    marques, pression et durées sans deux sources ; guide qui promet « au meilleur prix ».
-- TEXTE : un fait technique tient par deux éditeurs indépendants ; la fiche WIKI flexible-de-frein
--    et ses captures les portent. Une précaution à une seule source est attribuée. Rapport du mandat OJ.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des trois champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_flexible_de_frein_texte_corrige_mandat_oj.down.sql, à la main.
-- =============================================================================

DO $oj_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['c722b1d0198ff519cd100e0052982dbb'];
  c_apres   constant text := '6ea30689c93c6d210a32400faf05efe0';
  c_guide_avant constant text := '25a7e06c1052e6f18af2ce55fd40f2b8';
  c_guide_apres constant text := '59d55b139305e134ed870f295b0518d6';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '20' AND g.sg_pg_id = '83' FOR UPDATE;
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
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '83' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OJ flexible_de_frein R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OJ flexible_de_frein R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $oj_txt$<h2>Rôle</h2>
<p>Le flexible de frein relie la conduite rigide de la voiture au frein d'une roue : l'<a href="/pieces/etrier-de-frein-78.html">étrier</a> sur un frein à disque, le <a href="/pieces/cylindre-de-roue-277.html">cylindre de roue</a> sur un frein à tambour. Souple, il se plie avec la direction et la suspension.</p>
<p>S'il fuit ou éclate, le freinage faiblit et peut disparaître. Ne roulez pas avec une fuite de liquide de frein : faites contrôler la voiture sans attendre.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Le flexible de frein change selon la voiture et la roue. Partez donc toujours du véhicule.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les flexibles de frein prévus pour ce véhicule s'affichent.</li>
<li><strong>La date de fabrication</strong> : un même modèle peut avoir reçu plusieurs systèmes de frein. Comparez la date de votre voiture avec la période indiquée sur le produit.</li>
<li><strong>La position</strong> : regardez si le flexible va à l'avant ou à l'arrière, à gauche ou à droite.</li>
<li><strong>La longueur</strong> : elle doit laisser bouger la roue sans tirer sur le flexible. Selon ATE, les dimensions doivent être celles prévues par le constructeur.</li>
<li><strong>Les raccords</strong> : leur type et leur filetage doivent correspondre à ceux de votre voiture, aux deux bouts.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de flexibles de frein</h2>
<ul>
<li><strong>En caoutchouc renforcé</strong> : des tresses placées dans le caoutchouc l'aident à tenir la pression du liquide.</li>
<li><strong>À raccord vissé ou à raccord banjo</strong> : le raccord banjo est un anneau traversé par une vis creuse, avec un joint de chaque côté. Reprenez le même montage que celui de votre voiture.</li>
</ul>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/flexible-de-frein">définition du flexible de frein</a>.</p>

<h2>Quel est le prix d'un flexible de frein ?</h2>
<p>Le prix dépend du véhicule, du type de flexible et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Avant de comparer, regardez combien de flexibles contient la boîte et si les joints de raccord sont fournis. Comptez aussi le liquide de frein neuf pour la purge.</p>
<p>Pour un changement en garage, la main-d'œuvre et la purge du circuit s'ajoutent au prix des pièces. Demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de freinage en vente pour le flexible de frein</h2>
<p>Selon votre véhicule, vous trouverez notamment des flexibles de frein ATE, Blue Print, Bosch, Corteco, Delphi, Febi, Ferodo, MGA, NK, NPS, Sasic ou TRW. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Flexible de frein endommagé</strong> : il se change tout de suite. Selon ATE, un flexible fissuré peut céder sans prévenir : ne roulez pas avec.</li>
<li><strong>Les deux côtés</strong> : selon ATE, les pièces d'un même essieu se changent en général par paire, pour garder un freinage équilibré. Prévoyez donc le côté gauche et le côté droit.</li>
<li><strong>Joints de raccord</strong> : sur un raccord banjo, les joints se changent à chaque démontage. Vérifiez qu'ils sont dans la boîte.</li>
<li><strong>Montage</strong> : le flexible ne doit être ni tordu, ni tendu, ni toucher une autre pièce. Mal monté, il peut s'abîmer et fuir.</li>
<li><strong>Purge du circuit</strong> : elle est obligatoire après le montage. Prévoyez du liquide de frein neuf, du type demandé par le constructeur.</li>
<li><strong>Liquide de frein</strong> : évitez tout contact avec la peau et les yeux. Il abîme aussi la peinture : essuyez-le et rincez à l'eau tout de suite.</li>
<li><strong>Pièces voisines</strong> : faites contrôler l'<a href="/pieces/etrier-de-frein-78.html">étrier</a> ou le <a href="/pieces/cylindre-de-roue-277.html">cylindre de roue</a> au bout du flexible. Si du liquide a coulé sur les <a href="/pieces/plaquette-de-frein-402.html">plaquettes de frein</a>, elles se changent aussi.</li>
<li><strong>Travail sur les freins</strong> : plusieurs fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
</ul>
<p>Pour savoir quand le changer et suivre les étapes, lisez nos <a href="/blog-pieces-auto/conseils/flexible-de-frein">conseils sur le flexible de frein</a>.</p>

<h2>Commander votre flexible de frein</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Les conditions de retour, sous 14 jours, sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le flexible de frein</h2>
<h3>Faut-il acheter un ou deux flexibles de frein ?</h3>
<p>Mieux vaut en prévoir deux, un pour chaque côté du même essieu : selon ATE, ces pièces se changent en général par paire. Regardez sur le produit combien de flexibles contient la boîte.</p>
<h3>Qu'est-ce qui fait varier le prix d'un flexible de frein ?</h3>
<p>Le véhicule, le type de flexible et la marque. Comparez toujours des boîtes qui contiennent les mêmes pièces.</p>
$oj_txt$,
    sg_title = 'Flexible de frein : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Flexible de frein : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Flexible de frein | ATE, TRW, Bosch | AutoMecanik',
    sg_descrip_draft = 'Flexible de frein. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '20' AND g.sg_pg_id = '83';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OJ flexible_de_frein R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les flexibles de frein prévus pour lui.',
    r1s_safe_table_rows = $oj_txt$[{"element": "Position", "howToCheck": "Regardez si le flexible va à l'avant ou à l'arrière, à gauche ou à droite."}, {"element": "Date de fabrication", "howToCheck": "Comparez la date de votre voiture avec la période indiquée sur le produit."}, {"element": "Longueur", "howToCheck": "Elle doit être celle prévue par le constructeur : le flexible suit la roue sans être tendu."}, {"element": "Raccords", "howToCheck": "Le type et le filetage doivent être les mêmes que sur votre voiture, aux deux bouts."}, {"element": "Les deux côtés", "howToCheck": "Selon ATE, les pièces d'un même essieu se changent en général par paire, gauche et droite."}, {"element": "Pièces voisines", "howToCheck": "Regardez aussi l'étrier, ou le cylindre de roue, et les plaquettes avant de commander."}]$oj_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '83';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OJ flexible_de_frein R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '20' AND g.sg_pg_id = '83' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '83' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OJ flexible_de_frein R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '20' AND g.sg_pg_id = '83')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '83') THEN
    RAISE EXCEPTION 'mandat OJ flexible_de_frein R1 (aller) : une autre colonne a changé';
  END IF;
END
$oj_r1_aller$;
