-- =============================================================================
-- Retour arrière : 20261227_seo_r1_galet_enrouleur_distribution_texte_corrige_mandat_po.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet ce qui était servi avant ce mandat.
-- GARDE : seulement si les champs sont ceux du mandat PO ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $po_r1_retour$
DECLARE
  c_avant   constant text := 'b63434c7448fe1420f710c3bd848509b';
  c_apres   constant text := 'db49cdca638c4fc9eb49e158c7cc7a76';
  c_guide_avant constant text := '7d9f9096a2ed3cdf1b2f0ccb1f8ab42f';
  c_guide_apres constant text := '084f231efe7f49ce747fb981c3142437';
  v_texte   text;
  v_reste   jsonb;
  v_guide   text;
  v_rows    integer;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '45' AND g.sg_pg_id = '313' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line),
           'r1s_family_cross_sell_intro', public.restore_french_accents(s.r1s_family_cross_sell_intro)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '313' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PO galet_enrouleur_distribution R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS DISTINCT FROM c_avant OR v_guide IS DISTINCT FROM c_guide_avant THEN
    RAISE EXCEPTION 'mandat PO galet_enrouleur_distribution R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $po_txt$<h2>Galet enrouleur de courroie de distribution : le guidage de la courroie</h2>
<p>Le galet enrouleur de distribution guide la courroie de distribution sur son circuit autour du vilebrequin et des arbres à cames. Son roulement étanche tourne en permanence à la vitesse du moteur. Un galet grippé ou usé provoque un <strong>bruit de roulement</strong> et peut casser la courroie → casse moteur.</p>
<h2>Galet enrouleur distribution prix : de 10 € à 50 €</h2>
<p>Ne jamais remplacer seul — toujours dans le <a href="/pieces/kit-de-distribution">kit de distribution complet</a>. Marques : <strong>INA, SKF, Gates</strong>.</p>
<p><a href="/reference-auto/galet-enrouleur-de-courroie-de-distribution">Fiche technique</a></p>$po_txt$,
    sg_title = 'Galet enrouleur de courroie de distribution : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Galet enrouleur de courroie de distribution : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Galet enrouleur distribution : prix | AutoMecanik',
    sg_descrip_draft = 'Galet enrouleur distribution. Gates. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '45' AND g.sg_pg_id = '313';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PO galet_enrouleur_distribution R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Galet enrouleur de courroie de distribution au meilleur prix',
    r1s_safe_table_rows = $po_txt$[{"element": "Compatibilité Galet enrouleur de courroie de distribution avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Gates et Continental/Contitech en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : courroie-de-distribution et kit-de-distribution (usure souvent simultanée)"}]$po_txt$::jsonb,
    r1s_faq = $po_txt$[{"a": "L'enrouleur guide la courroie, le tendeur la maintient en tension. Les deux sont nécessaires et se changent ensemble.", "q": "Quelle différence avec le galet tendeur ?"}, {"a": "Faites-le tourner à la main : il doit tourner librement, sans bruit ni à-coups. Vérifiez qu''il n''y a pas de", "q": "Comment vérifier l'état du galet ?"}, {"a": "Déconseillé. Les roulements s'usent avec le temps même s'ils semblent bons. Le coût du galet est faible par rapport", "q": "Peut-on réutiliser un galet en bon état ?"}, {"a": "Juger le galet \"bon\" sur son apparence. Oublier de le changer avec la courroie. Monter un galet générique de mauvaise", "q": "Quelles sont les erreurs fréquentes à éviter ?"}, {"a": "Galet qui gratte/grince à la main → remplacement. Jeu dans le roulement → remplacement. Courroie qui s'use d'un", "q": "Comment faire un diagnostic rapide ?"}]$po_txt$::jsonb,
    r1s_micro_seo_block = $po_txt$<p>Le Galet enrouleur de courroie de distribution guider la courroie de distribution dans son parcours. Pièce essentielle du système, son fonctionnement implique : guider, enrouler, positionner.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Gates, Continental/Contitech.</p>
<p>Cas d'usage typiques justifiant un remplacement : Bruit de roulement au ralenti ; Sifflement cote distribution ; Traces d usure anormale sur la courroie. Identifiez le Galet enrouleur de courroie de distribution adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$po_txt$,
    r1s_arg1_title = 'Compatibilité garantie',
    r1s_arg1_content = 'Sur notre site, vous sélectionnez votre véhicule (marque, modèle, motorisation). La pièce est 100 % compatible, sans erreur possible.',
    r1s_arg2_title = 'Qualité équivalente à l''origine',
    r1s_arg2_content = 'Nous proposons des marques reconnues, des pièces conformes aux normes constructeur, la même qualité que chez un concessionnaire.',
    r1s_arg3_title = 'Prix plus juste',
    r1s_arg3_content = 'Jusqu''à 40 % moins cher qu''en garage ou concession, sans compromis sur la fiabilité.',
    r1s_arg4_title = 'Guide essentiel',
    r1s_arg4_content = 'Le galet enrouleur guide la courroie dans son parcours. S''il gripe, la courroie déraille ou s''use prématurément. Il fait partie du kit de distribution.'
   WHERE s.r1s_pg_id = '313';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PO galet_enrouleur_distribution R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '45' AND g.sg_pg_id = '313' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '313' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PO galet_enrouleur_distribution R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '45' AND g.sg_pg_id = '313')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '313') THEN
    RAISE EXCEPTION 'mandat PO galet_enrouleur_distribution R1 (retour) : une autre colonne a changé';
  END IF;
END
$po_r1_retour$;
