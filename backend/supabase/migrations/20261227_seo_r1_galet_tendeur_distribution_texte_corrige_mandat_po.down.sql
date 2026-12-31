-- =============================================================================
-- Retour arrière : 20261227_seo_r1_galet_tendeur_distribution_texte_corrige_mandat_po.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet ce qui était servi avant ce mandat.
-- GARDE : seulement si les champs sont ceux du mandat PO ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $po_r1_retour$
DECLARE
  c_avant   constant text := '42bf781231293658ac4549504d3c5c81';
  c_apres   constant text := 'c4b084ac18d61afc2bb50bd4bc0e9f67';
  c_guide_avant constant text := 'a53075aec46967226918181994a20177';
  c_guide_apres constant text := '80fbf7d45490f18102c4c96fdb927b50';
  v_texte   text;
  v_reste   jsonb;
  v_guide   text;
  v_rows    integer;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '42' AND g.sg_pg_id = '308' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line),
           'r1s_family_cross_sell_intro', public.restore_french_accents(s.r1s_family_cross_sell_intro)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '308' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PO galet_tendeur_distribution R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS DISTINCT FROM c_avant OR v_guide IS DISTINCT FROM c_guide_avant THEN
    RAISE EXCEPTION 'mandat PO galet_tendeur_distribution R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $po_txt$<h2>Galet tendeur de courroie de distribution : la tension critique</h2>
<p>Le galet tendeur de distribution maintient la <strong>tension optimale</strong> de la courroie de distribution. C'est la pièce la plus critique du kit : un galet défaillant provoque un relâchement de la courroie → saut de dent → décalage de calage → <strong>casse moteur</strong> sur moteur à interférence. Le galet intègre un roulement étanche et un mécanisme de tension (ressort ou excentrique).</p>

<h2>Galet tendeur distribution prix : de 15 € à 80 €</h2>
<p>Ne <strong>jamais remplacer seul</strong> — toujours dans le cadre du <a href="/pieces/kit-de-distribution">kit de distribution complet</a> (courroie + galets + pompe à eau). Remplacement isolé = fausse économie.</p>
<p><a href="/pieces/courroie-de-distribution">Courroie de distribution</a> · <a href="/reference-auto/galet-tendeur-de-courroie-de-distribution">Fiche technique</a></p>$po_txt$,
    sg_title = 'Galet tendeur de courroie de distribution : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Galet tendeur de courroie de distribution : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Galet tendeur courroie distribution : prix | AutoMecanik',
    sg_descrip_draft = 'Galet tendeur distribution. Gates. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '42' AND g.sg_pg_id = '308';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PO galet_tendeur_distribution R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Galet tendeur de courroie de distribution au meilleur prix',
    r1s_safe_table_rows = $po_txt$[{"element": "Compatibilité Galet tendeur de courroie de distribution avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Gates et Continental/Contitech en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : courroie-de-distribution et kit-de-distribution (usure souvent simultanée)"}]$po_txt$::jsonb,
    r1s_faq = $po_txt$[{"a": "Techniquement oui, mais déconseillé. Si vous accédez au galet, changez tout le kit. La courroie a probablement", "q": "Peut-on changer le galet seul ?"}, {"a": "Bruit de roulement, jeu quand on le secoue, traces de rouille ou de surchauffe. En cas de doute, remplacez-le", "q": "Comment savoir si le galet est HS ?"}, {"a": "Le tendeur maintient la tension, l'enrouleur guide la courroie. Les deux sont critiques et se changent ensemble.", "q": "Galet tendeur vs galet enrouleur ?"}, {"a": "Réutiliser le galet \"parce qu'il tourne encore\". Mal régler la tension au remontage. Acheter un galet premier", "q": "Quelles sont les erreurs fréquentes à éviter ?"}, {"a": "Bruit de roulement côté distribution → galet suspect. Sifflement au ralenti → tension ou galet. Jeu dans le galet", "q": "Comment faire un diagnostic rapide ?"}]$po_txt$::jsonb,
    r1s_micro_seo_block = $po_txt$<p>Le Galet tendeur de courroie de distribution maintenir la tension de la courroie de distribution. Pièce essentielle du système, son fonctionnement implique : tendre, maintenir, ajuster.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Gates, Continental/Contitech.</p>
<p>Cas d'usage typiques justifiant un remplacement : Sifflement ou couinement cote distribution ; Bruit de roulement au ralenti ; Jeu excessif dans le galet contrôle main. Identifiez le Galet tendeur de courroie de distribution adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$po_txt$,
    r1s_arg1_title = 'Compatibilité garantie',
    r1s_arg1_content = 'Sur notre site, vous sélectionnez votre véhicule (marque, modèle, motorisation). La pièce est 100 % compatible, sans erreur possible.',
    r1s_arg2_title = 'Qualité équivalente à l''origine',
    r1s_arg2_content = 'Nous proposons des marques reconnues, des pièces conformes aux normes constructeur, la même qualité que chez un concessionnaire.',
    r1s_arg3_title = 'Prix plus juste',
    r1s_arg3_content = 'Jusqu''à 40 % moins cher qu''en garage ou concession, sans compromis sur la fiabilité.',
    r1s_arg4_title = 'À changer avec la courroie',
    r1s_arg4_content = 'Le galet tendeur maintient la tension de la courroie. S''il gripe ou se bloque, la courroie déraille ou casse. Il se remplace toujours avec le kit complet.'
   WHERE s.r1s_pg_id = '308';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PO galet_tendeur_distribution R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '42' AND g.sg_pg_id = '308' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '308' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PO galet_tendeur_distribution R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '42' AND g.sg_pg_id = '308')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '308') THEN
    RAISE EXCEPTION 'mandat PO galet_tendeur_distribution R1 (retour) : une autre colonne a changé';
  END IF;
END
$po_r1_retour$;
