-- =============================================================================
-- Retour arrière : 20261227_seo_r1_poulie_d_alternateur_texte_corrige_mandat_po.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet ce qui était servi avant ce mandat.
-- GARDE : seulement si les champs sont ceux du mandat PO ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $po_r1_retour$
DECLARE
  c_avant   constant text := '0120f69397bcbe45bee2911743b2f28f';
  c_apres   constant text := '42b735e4a0562ef402a4f4fdd8a11037';
  c_guide_avant constant text := 'ee369e9a96ddfe577727f057a86b3ee8';
  c_guide_apres constant text := '240c2757bed20c3d215e75c32936b36c';
  v_texte   text;
  v_reste   jsonb;
  v_guide   text;
  v_rows    integer;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '92' AND g.sg_pg_id = '1108' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2)) || chr(1) || coalesce(s.r1s_equipementiers_line, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_equipementiers_line' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1108' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PO poulie_d_alternateur R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS DISTINCT FROM c_avant OR v_guide IS DISTINCT FROM c_guide_avant THEN
    RAISE EXCEPTION 'mandat PO poulie_d_alternateur R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $po_txt$<h2>Poulie d'alternateur : le découplage des à-coups moteur</h2>
<p>La poulie d'alternateur découpleuse (OAP/OAD) absorbe les <strong>à-coups de rotation</strong> du moteur pour protéger la courroie d'accessoire et l'alternateur. Contrairement à une poulie fixe, elle intègre un mécanisme de roue libre qui lisse les variations de régime. Quand elle s'use, elle provoque un sifflement de courroie, des vibrations et une usure prématurée de la courroie.</p>

<h2>Poulie d'alternateur prix : de 20 € à 56 €</h2>
<p>Outil spécifique nécessaire (embout étoile ou hexagonal selon la marque). Remplacer en même temps que l'<a href="/pieces/alternateur">alternateur</a> si intervention groupée. Vérifier la <a href="/pieces/courroie-d-accessoire">courroie</a>.</p>
<p><a href="/reference-auto/poulie-d-alternateur">Fiche technique</a></p>$po_txt$,
    sg_title = 'Poulie d''alternateur : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Poulie d''alternateur : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Poulie d''alternateur : prix, marques | AutoMecanik',
    sg_descrip_draft = 'Poulie d''alternateur. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '92' AND g.sg_pg_id = '1108';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PO poulie_d_alternateur R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Poulie d''alternateur au meilleur prix',
    r1s_safe_table_rows = $po_txt$[{"icon": null, "element": "Montage / version véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation"}, {"icon": null, "element": "Référence OE constructeur", "howToCheck": "Comparer avec la fiche produit"}, {"icon": null, "element": "Type / technologie", "howToCheck": "Vérifier la compatibilité"}, {"icon": null, "element": "Pieces associées recommandées", "howToCheck": "Commander groupe si usure simultanée"}]$po_txt$::jsonb,
    r1s_faq = $po_txt$[{"a": "Les poulies OES (INA, SKF, Gates) sont fiables. Vérifiez le type : fixe, débrayable ou roue libre selon votre", "q": "Poulie d'alternateur OE ou adaptable ?"}, {"a": "Sifflement aigu au démarrage, courroie qui saute, vibrations moteur au ralenti, bruit de roulement usé.", "q": "Comment savoir si ma poulie d'alternateur est HS ?"}, {"a": "Entre 100 000 et 150 000 km. Les poulies débrayables s'usent plus vite. À vérifier à chaque changement de courroie.", "q": "Tous les combien changer la poulie d'alternateur ?"}, {"a": "Oui mais nécessite souvent un outil spécial pour bloquer la poulie. Attention au sens de vissage (parfois inversé).", "q": "Peut-on changer la poulie d'alternateur soi-même ?"}, {"a": "Ne pas serrer au couple. Vérifier le type exact (fixe vs débrayable). Remplacer la courroie en même temps si usée.", "q": "Quelle erreur éviter avec la poulie d'alternateur ?"}]$po_txt$::jsonb,
    r1s_micro_seo_block = $po_txt$<p>Le Poulie d'alternateur transmet le mouvement à l'alternateur. Pièce essentielle du système, son fonctionnement implique : entrainer, transmettre.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Gates, Continental/Contitech.</p>
<p>Cas d'usage typiques justifiant un remplacement : Sifflement aigu au demarrage a froid ; Courroie d accessoire qui saute ou patine ; Vibrations moteur au ralenti. Identifiez le Poulie d'alternateur adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$po_txt$,
    r1s_arg1_title = 'Compatibilite verifiee',
    r1s_arg1_content = 'Selection guidee par vehicule et références techniques.',
    r1s_arg2_title = 'Priorite securite',
    r1s_arg2_content = 'Un remplacement à temps limite les risques de panne secondaire.',
    r1s_arg3_title = 'Decision rapide',
    r1s_arg3_content = 'Le guide structure les controles avant commande.',
    r1s_arg4_title = 'Montage maitrise',
    r1s_arg4_content = 'La verification des pieces associees reduit les retours atelier.',
    r1s_equipementiers_line = 'Nous proposons des poulies d''alternateur de qualité d''équipementiers réputés',
    r1s_family_cross_sell_intro = 'Découvrez notre gamme complète de pièces pour votre véhicule'
   WHERE s.r1s_pg_id = '1108';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PO poulie_d_alternateur R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '92' AND g.sg_pg_id = '1108' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1108' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2)) || chr(1) || coalesce(s.r1s_equipementiers_line, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PO poulie_d_alternateur R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '92' AND g.sg_pg_id = '1108')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_equipementiers_line' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1108') THEN
    RAISE EXCEPTION 'mandat PO poulie_d_alternateur R1 (retour) : une autre colonne a changé';
  END IF;
END
$po_r1_retour$;
