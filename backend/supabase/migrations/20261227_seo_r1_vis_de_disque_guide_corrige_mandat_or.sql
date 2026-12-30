-- =============================================================================
-- Migration : vis de disque, guide servi de la page gamme R1 corrigé (mandat OR)
-- Date      : 2026-12-30
-- Scope     : public.__seo_r1_gamme_slots, gamme 54, 1 ligne : sous-titre, tableau, questions,
--               texte court et quatre arguments. Aucun DDL, aucun DELETE.
--               La gamme 54 n'a pas de ligne __seo_gamme (le sg_id 54 est celui de la gamme 412) : aucune n'est écrite.
--               H1, titre et description Google, adresse de page inchangés.
-- =============================================================================
-- POURQUOI : guide qui promet « au meilleur prix » et cite des marques absentes de la vente ;
--    questions coupées au milieu d'une phrase, dont un conseil de chaleur près des freins.
-- QUESTIONS : écrites avec les clés question et answer, les seules que la page lit.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat OR.
-- ORDRE : seule, avant ou après la migration du grand titre.
-- GARDE : md5 des champs écrits. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_vis_de_disque_guide_corrige_mandat_or.down.sql, à la main.
-- =============================================================================

DO $or_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_guide_avant constant text := '0093dbdf796984b58190470814887d25';
  c_guide_apres constant text := '9a61fd5a58944d5de34945cdc670f714';
  v_guide   text;
  v_rows    integer;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line),
           'r1s_family_cross_sell_intro', public.restore_french_accents(s.r1s_family_cross_sell_intro)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '54' FOR UPDATE;

  IF v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OR vis_de_disque R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_guide IS DISTINCT FROM c_guide_avant THEN
    RAISE EXCEPTION 'mandat OR vis_de_disque R1 (aller) : guide (%) inattendu ; rien n''est écrit', v_guide;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les vis de disque prévues pour lui.',
    r1s_safe_table_rows = $or_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte. En cas de doute, gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence."}, {"element": "Montage d'origine", "howToCheck": "Certains constructeurs prévoient une vis pour placer le disque sur le moyeu, d'autres non. Regardez ce qu'il y a sur votre voiture."}, {"element": "Date de fabrication", "howToCheck": "Comparez la date de votre voiture avec la période indiquée sur le produit."}, {"element": "Type de vis", "howToCheck": "Comparez la longueur, le filetage et l'empreinte de la tête avec votre vis d'origine, quand le produit les indique."}, {"element": "Quantité", "howToCheck": "Comptez les vis de chaque disque, à gauche et à droite. Regardez ensuite combien de vis contient la boîte."}, {"element": "Vis fournies avec le disque", "howToCheck": "Certains disques de frein sont vendus avec leurs vis. Regardez le contenu de la boîte avant d'en ajouter."}, {"element": "Marque", "howToCheck": "Selon votre véhicule, vous trouverez notamment des vis de disque Delphi."}, {"element": "Travail sur les freins", "howToCheck": "Les fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel."}]$or_txt$::jsonb,
    r1s_faq = $or_txt$[{"answer": "Le prix dépend du véhicule, du type de vis et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné. Regardez aussi si le prix est celui d'une seule vis ou d'un lot.", "question": "Quel est le prix d'une vis de disque ?"}, {"answer": "Elle maintient le disque en place sur le moyeu pendant le montage. Elle ne tient pas la roue : ce sont les vis ou les écrous de roue qui la fixent.", "question": "À quoi sert la vis de disque de frein ?"}, {"answer": "Non. Certains constructeurs en prévoient une, d'autres non. Choisissez votre véhicule pour voir les références prévues pour lui.", "question": "Toutes les voitures ont-elles une vis de disque ?"}, {"answer": "Oui, si les anciennes sont abîmées ou s'il en manque. Si vos disques neufs sont vendus avec des vis, prenez celles-là.", "question": "Faut-il prendre des vis de disque neuves ?"}, {"answer": "Suivez la notice du constructeur : elle dit s'il en faut et quelle valeur de serrage respecter. Ne mettez jamais de graisse sur les plaquettes ni sur la surface de freinage du disque.", "question": "Faut-il de la graisse ou du frein-filet sur la vis de disque ?"}, {"answer": "Mieux vaut passer par un garage : les fabricants réservent le travail sur les freins à un atelier ou à une personne qualifiée. Si l'ancienne vis résiste, confiez la voiture à un professionnel. Ne travaillez jamais sous une voiture tenue par un cric seul.", "question": "Peut-on monter une vis de disque sans garage ?"}]$or_txt$::jsonb,
    r1s_micro_seo_block = $or_txt$<p>La vis de disque maintient le disque de frein en place sur le moyeu pendant le montage. Elle ne tient pas la roue.</p>
<p>Choisissez la marque, le modèle, l'année et la motorisation de votre voiture pour voir les vis de disque prévues pour elle. Comparez ensuite la longueur, le filetage et l'empreinte de la tête avec votre vis d'origine, quand le produit les indique.</p>
<p>Selon votre véhicule, vous trouverez notamment des vis de disque Delphi. Le prix dépend du véhicule, du type de vis et de la marque.</p>$or_txt$,
    r1s_arg1_title = 'Selon votre véhicule',
    r1s_arg1_content = 'Choisissez votre voiture pour voir les vis de disque prévues pour elle.',
    r1s_arg2_title = 'La bonne vis',
    r1s_arg2_content = 'Comparez la longueur, le filetage et l''empreinte avec votre vis d''origine.',
    r1s_arg3_title = 'Le prix affiché',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Les pièces voisines',
    r1s_arg4_content = 'Regardez aussi les disques et les plaquettes de frein avant de commander.'
   WHERE s.r1s_pg_id = '54';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OR vis_de_disque R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '54' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OR vis_de_disque R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '54') THEN
    RAISE EXCEPTION 'mandat OR vis_de_disque R1 (aller) : une autre colonne a changé';
  END IF;
END
$or_r1_aller$;
