-- =============================================================================
-- Migration : contacteur de feux de recul (gamme 807), texte servi de la page gamme R1 corrigé (mandat OT)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 807, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 807, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : guide qui promet « au meilleur prix », critères de choix d'une ampoule, marques absentes de la
--    vente (Osram, Philips), réponses coupées, noms de code affichés, liens vers des pages sans contenu utile.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat OT.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_contacteur_de_feu_de_recul_texte_corrige_mandat_ot.down.sql, à la main.
-- =============================================================================

DO $ot_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['e6d7ede9582b3dcf986cd81ab2f5f896'];
  c_apres   constant text := '7179be86b773338c91a5241c28c58b3d';
  c_guide_avant constant text := '7518e90c5337167a82877c01b0e3c89b';
  c_guide_apres constant text := 'e79e597f7479cd771575a9ae6d989f31';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '85' AND g.sg_pg_id = '807' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '807' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OT contacteur_de_feux_stop R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OT contacteur_de_feux_stop R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $ot_txt$<h2>Rôle</h2>
<p>Le contacteur de feux de recul, ou contacteur de marche arrière, relie la boîte de vitesses aux feux de recul : il les commande dès que la marche arrière est engagée. Selon la voiture, il renseigne aussi la caméra de recul ou l'aide au stationnement.</p>
<p>Une référence prévue pour une autre boîte peut ne pas se visser ou ne pas se brancher. Partez donc de votre voiture, puis de sa boîte de vitesses.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Le contacteur de feux de recul change selon la voiture et selon la boîte de vitesses. La seule apparence de la pièce ne suffit pas.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les contacteurs prévus pour ce véhicule s'affichent.</li>
<li><strong>La boîte de vitesses</strong> : si plusieurs contacteurs restent proposés, relevez le type exact de votre boîte, manuelle ou automatique.</li>
<li><strong>Le filetage</strong> : comparez le diamètre et le pas avec ceux de l'ancien contacteur.</li>
<li><strong>Le connecteur</strong> : la prise et le nombre de broches doivent être les mêmes que sur votre voiture.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de contacteurs de feux de recul</h2>
<ul>
<li><strong>Vissé sur la boîte</strong> : c'est le montage courant avec une boîte manuelle. Une pièce de la boîte pousse sa tige.</li>
<li><strong>Intégré à un capteur de position</strong> : avec une boîte automatique, la fonction fait souvent partie du capteur qui repère la position du levier. La pièce à commander n'est alors pas la même.</li>
<li><strong>À deux bornes ou plus</strong> : beaucoup de modèles ont deux bornes, d'autres en ont davantage.</li>
<li><strong>Avec joint métallique ou joint torique</strong> : le joint retient l'huile de la boîte. Regardez dans la fiche du produit s'il est fourni.</li>
</ul>
<p>Reprenez le même type que sur votre voiture. Pour en savoir plus, lisez la <a href="/reference-auto/contacteur-de-feu-de-recul">définition du contacteur de feu de recul</a>.</p>

<h2>Quel est le prix d'un contacteur de feux de recul ?</h2>
<p>Le prix dépend du véhicule, du type de contacteur et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Pour un changement en garage, la main-d'œuvre s'ajoute au prix de la pièce. Elle varie selon le garage et l'accès au contacteur. Demandez un devis qui sépare la pièce et la main-d'œuvre.</p>

<h2>Les marques de contacteurs de feux de recul en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des contacteurs de feux de recul Blue Print, Calorstat by Vernet, Facet, Febi ou Seim. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Ampoules et fusible</strong> : faites-les contrôler avant d'acheter un contacteur. Une <a href="/pieces/ampoule-feu-de-recul-114.html">ampoule de feu de recul</a> grillée se change sans toucher à la boîte.</li>
<li><strong>Contacteur de feux stop</strong> : ne le confondez pas avec le contacteur de feux de recul, il est commandé par la pédale de frein. Vérifiez le nom de la pièce avant de valider.</li>
<li><strong>Huile de boîte</strong> : un peu d'huile peut couler quand on dévisse le contacteur. Prévoyez un bac, un joint neuf et des gants.</li>
<li><strong>Montage</strong> : il se fait contact coupé, frein de stationnement serré, roues calées, moteur et échappement froids. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
<li><strong>Après le montage</strong> : contrôlez les feux de recul à l'arrêt, avec une deuxième personne placée sur le côté de la voiture.</li>
<li><strong>Au moindre doute</strong> : confiez le montage à un professionnel, surtout avec une boîte automatique.</li>
</ul>
<p>Pour savoir où se trouve la pièce, reconnaître une panne et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/contacteur-de-feu-de-recul">conseils sur le contacteur de feux de recul</a>.</p>

<h2>Commander votre contacteur de feux de recul</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le contacteur de feux de recul</h2>
<h3>Contacteur ou capteur de feux de recul : est-ce la même pièce ?</h3>
<p>Oui, les deux noms désignent la même pièce. Vous pouvez aussi la trouver sous les noms de contacteur de marche arrière ou de capteur de marche arrière.</p>
<h3>Contacteur de feux de recul ou radar de recul : que faut-il commander ?</h3>
<p>Commandez le contacteur pour les feux blancs qui s'allument en marche arrière. Le radar de recul est une autre pièce : ses capteurs, dans le pare-chocs, repèrent les obstacles.</p>
<h3>Qu'est-ce qui fait varier le prix d'un contacteur de feux de recul ?</h3>
<p>Le véhicule, le type de contacteur et la marque font varier le prix. En garage, le temps passé et l'accès à la pièce comptent aussi.</p>$ot_txt$,
    sg_title = 'Contacteur feu de recul : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Contacteur feu de recul : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = NULL,
    sg_descrip_draft = NULL
   WHERE g.sg_id = '85' AND g.sg_pg_id = '807';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OT contacteur_de_feux_stop R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les contacteurs de feux de recul prévus pour lui.',
    r1s_safe_table_rows = $ot_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Boîte de vitesses", "howToCheck": "Relevez son type exact : le contacteur peut changer d'une boîte à l'autre."}, {"element": "Filetage", "howToCheck": "Le diamètre et le pas doivent être les mêmes que sur l'ancien contacteur."}, {"element": "Connecteur", "howToCheck": "La prise et le nombre de broches doivent être les mêmes que sur votre voiture."}, {"element": "Joint", "howToCheck": "Regardez s'il est fourni avec le contacteur, sinon commandez celui de la notice."}, {"element": "Ampoules et fusible", "howToCheck": "Contrôlez-les avant de commander : la panne peut venir de là."}]$ot_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $ot_txt$[{"a": "Oui, les deux noms désignent la même pièce. Vous pouvez aussi la trouver sous les noms de contacteur de marche arrière ou de capteur de marche arrière.", "q": "Contacteur ou capteur de feux de recul : est-ce la même pièce ?"}, {"a": "Commandez le contacteur pour les feux blancs qui s'allument en marche arrière. Le radar de recul est une autre pièce : ses capteurs, dans le pare-chocs, repèrent les obstacles.", "q": "Contacteur de feux de recul ou radar de recul : que faut-il commander ?"}, {"a": "Le véhicule, le type de contacteur et la marque font varier le prix. En garage, le temps passé et l'accès à la pièce comptent aussi.", "q": "Qu'est-ce qui fait varier le prix d'un contacteur de feux de recul ?"}]$ot_txt$::jsonb,
    r1s_micro_seo_block = $ot_txt$<p>Le contacteur de feux de recul se choisit d'après le véhicule et sa boîte de vitesses. Comparez ensuite le filetage et le connecteur avec ceux de l'ancienne pièce.</p>
<p>Ne le confondez pas avec le radar de recul ni avec le contacteur de feux stop.</p>$ot_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seuls les contacteurs de feux de recul prévus pour lui s''affichent.',
    r1s_arg2_title = 'Marques en vente',
    r1s_arg2_content = 'Blue Print, Calorstat by Vernet, Facet, Febi ou Seim, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Comparez le filetage',
    r1s_arg4_content = 'Le contacteur se visse souvent sur la boîte de vitesses : le diamètre et le pas du filetage doivent être les mêmes.'
   WHERE s.r1s_pg_id = '807';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OT contacteur_de_feux_stop R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '85' AND g.sg_pg_id = '807' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '807' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OT contacteur_de_feux_stop R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '85' AND g.sg_pg_id = '807')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '807') THEN
    RAISE EXCEPTION 'mandat OT contacteur_de_feux_stop R1 (aller) : une autre colonne a changé';
  END IF;
END
$ot_r1_aller$;
