-- =============================================================================
-- Migration : pompe à vide de freinage, texte servi de la page gamme R1 corrigé (mandat OR)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 387, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 387, 1 ligne : r1s_hero_subtitle, r1s_safe_table_rows.
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : page sans prix, sans marques ni précautions, avec un lien vers un guide d'achat retiré ;
--    guide qui promet « au meilleur prix » et cite des marques absentes de la vente.
-- TEXTE : un fait technique tient par deux éditeurs indépendants ; la fiche WIKI pompe-a-vide-de-freinage
--    et ses captures en portent la plupart. Une précaution à une seule source est attribuée. Rapport du mandat OR.
-- ORDRE : seule, avant ou après la migration du grand titre.
-- GARDE : md5 des champs écrits. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_pompe_a_vide_de_freinage_texte_corrige_mandat_or.down.sql, à la main.
-- =============================================================================

DO $or_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text := '7e0702d2dacad30d2328b1e844a38c98';
  c_apres   constant text := 'cd1c09711ea7bf78d886a02c77dec863';
  c_guide_avant constant text := '332e7c7b40c1792c60f78503b54ea8f6';
  c_guide_apres constant text := 'af843c7673e3cb8499b266eea7061a5d';
  v_texte   text;
  v_reste   jsonb;
  v_guide   text;
  v_rows    integer;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '50' AND g.sg_pg_id = '387' FOR UPDATE;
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
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '387' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OR pompe_a_vide_de_freinage R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS DISTINCT FROM c_avant OR v_guide IS DISTINCT FROM c_guide_avant THEN
    RAISE EXCEPTION 'mandat OR pompe_a_vide_de_freinage R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $or_txt$<h2>Rôle</h2>
<p>La pompe à vide de freinage crée la dépression, c'est-à-dire une aspiration d'air, dont le <a href="/pieces/servo-frein-74.html">servofrein</a> a besoin. Grâce à elle, vous appuyez moins fort sur la pédale pour freiner.</p>
<p>Elle équipe surtout les moteurs diesel, et aussi des moteurs à essence récents, quand le moteur ne crée pas assez de dépression. Si elle tombe en panne, la voiture freine encore, mais il faut appuyer plus fort et la distance d'arrêt s'allonge.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>La pompe à vide change selon le moteur, et certaines voitures n'en ont pas. Partez donc toujours du véhicule.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seules les pompes à vide prévues pour ce véhicule s'affichent.</li>
<li><strong>Le moteur</strong> : pour un même modèle, la pompe peut changer d'un moteur à l'autre. Comparez le code moteur quand le produit l'indique.</li>
<li><strong>La date de fabrication</strong> : comparez la date de votre voiture avec la période indiquée sur le produit.</li>
<li><strong>La forme et les branchements</strong> : comparez les fixations, l'entraînement et la sortie vers le tuyau du servofrein avec votre pompe d'origine.</li>
<li><strong>Les joints</strong> : regardez s'ils sont fournis avec la pompe ou à commander à part.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de pompes à vide</h2>
<ul>
<li><strong>Mécanique</strong> : le moteur la fait tourner.</li>
<li><strong>Électrique</strong> : elle a son propre moteur électrique. On la trouve sur des voitures à essence, hybrides ou électriques.</li>
<li><strong>Combinée, dite « tandem »</strong> : une seule pièce réunit la pompe à vide et une pompe à carburant. Reprenez le même montage que celui de votre voiture.</li>
</ul>
<p>Ne confondez pas la pompe à vide et le servofrein : la pompe crée la dépression, le servofrein s'en sert pour vous aider à freiner. Pour en savoir plus, lisez la <a href="/reference-auto/pompe-a-vide-de-freinage">définition de la pompe à vide de freinage</a>.</p>

<h2>Quel est le prix d'une pompe à vide de freinage ?</h2>
<p>Le prix dépend du véhicule, du type de pompe et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Avant de comparer, regardez si les joints sont dans la boîte et si la pompe est simple ou combinée.</p>
<p>Pour un changement en garage, la main-d'œuvre s'ajoute au prix de la pièce. Demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de pompes à vide en vente</h2>
<p>Selon votre véhicule, vous trouverez une pompe à vide Bosch ou Febi. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Pédale dure</strong> : ne roulez pas et faites contrôler les freins. L'aide au freinage peut manquer.</li>
<li><strong>Tuyau et clapet d'abord</strong> : faites contrôler le tuyau de dépression et son clapet avant de commander. Un tuyau percé ou un clapet en panne donne les mêmes signes qu'une pompe en panne.</li>
<li><strong>Servofrein</strong> : faites-le contrôler aussi. La panne peut venir de lui.</li>
<li><strong>Huile moteur</strong> : sur certains moteurs, elle graisse la pompe. Selon HELLA, une pompe mal graissée peut se bloquer et réduire l'aide au freinage. Faites contrôler le niveau et l'état de l'huile.</li>
<li><strong>Moteur froid</strong> : la pièce se change moteur arrêté et refroidi. Un moteur chaud peut brûler.</li>
<li><strong>Avant de reprendre la route</strong> : si la pédale reste dure après le montage, ne roulez pas.</li>
<li><strong>Travail sur les freins</strong> : les fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
</ul>

<h2>Commander votre pompe à vide de freinage</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur la pompe à vide de freinage</h2>
<h3>Trouve-t-on une pompe à vide Bosch pour toutes les voitures ?</h3>
<p>Non, cela dépend du véhicule. Choisissez votre voiture : si une pompe à vide Bosch est prévue pour elle, elle s'affiche dans la liste.</p>
<h3>Quelle est la différence entre une pompe à vide et un servofrein ?</h3>
<p>La pompe à vide crée la dépression. Le servofrein s'en sert pour ajouter sa force à celle de votre pied. Ce sont deux pièces, qui se commandent séparément.</p>
<h3>Qu'est-ce qui fait varier le prix d'une pompe à vide de freinage ?</h3>
<p>Le véhicule, le type de pompe et la marque. Comparez toujours des boîtes qui contiennent les mêmes pièces.</p>
$or_txt$,
    sg_title = 'Pompe à vide de freinage : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Pompe à vide de freinage : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = NULL,
    sg_descrip_draft = NULL
   WHERE g.sg_id = '50' AND g.sg_pg_id = '387';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OR pompe_a_vide_de_freinage R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les pompes à vide prévues pour lui.',
    r1s_safe_table_rows = $or_txt$[{"element": "Moteur", "howToCheck": "Pour un même modèle, la pompe peut changer d'un moteur à l'autre. Comparez le code moteur quand le produit l'indique."}, {"element": "Date de fabrication", "howToCheck": "Comparez la date de votre voiture avec la période indiquée sur le produit."}, {"element": "Type de pompe", "howToCheck": "Mécanique, électrique ou combinée avec une pompe à carburant : reprenez le même montage."}, {"element": "Forme et branchements", "howToCheck": "Comparez les fixations, l'entraînement et la sortie vers le tuyau du servofrein avec la pompe d'origine."}, {"element": "Joints", "howToCheck": "Regardez s'ils sont fournis avec la pompe ou à commander à part."}, {"element": "Pièces voisines", "howToCheck": "Faites contrôler le tuyau de dépression, son clapet et le servofrein avant de commander."}]$or_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '387';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OR pompe_a_vide_de_freinage R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '50' AND g.sg_pg_id = '387' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '387' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OR pompe_a_vide_de_freinage R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '50' AND g.sg_pg_id = '387')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '387') THEN
    RAISE EXCEPTION 'mandat OR pompe_a_vide_de_freinage R1 (aller) : une autre colonne a changé';
  END IF;
END
$or_r1_aller$;
