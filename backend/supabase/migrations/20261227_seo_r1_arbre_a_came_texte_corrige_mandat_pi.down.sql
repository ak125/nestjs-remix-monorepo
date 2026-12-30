-- =============================================================================
-- Retour arrière : 20261227_seo_r1_arbre_a_came_texte_corrige_mandat_pi.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat PI ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $pi_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['a6c2d46504f2de64d3d1fd61d83992da'];
  c_apres   constant text := 'ab16a44121e3abfd51d690ffe42afff0';
  c_guide_avant constant text := '3ca3c88d35a5984a68ccd3a58940eb37';
  c_guide_apres constant text := '03765e7e01dcc3bf29b3bbdedb920f8c';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '73' AND g.sg_pg_id = '566' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '566' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PI arbre_a_came R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PI arbre_a_came R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pi_txt$<h2>Arbre à cames : la commande des soupapes</h2>
<p>L'arbre à cames commande l'ouverture et la fermeture des soupapes d'admission et d'échappement. Ses cames (lobes) poussent les poussoirs qui actionnent les soupapes au bon moment du cycle moteur. Les moteurs modernes possèdent 2 arbres (DOHC : un pour l'admission, un pour l'échappement). Un arbre usé (cames érodées) provoque une perte de puissance et un bruit de claquement.</p>
<h2>Arbre à cames prix : de 80 € à 400 €</h2>
<p>Pièce rare en remplacement (usure après 200 000+ km). Intervention lourde (dépose de la culasse). Vérifier les <a href="/pieces/poussoir-de-soupape">poussoirs</a> en même temps.</p>
<p><a href="/reference-auto/arbre-a-came">Fiche technique</a></p>$pi_txt$,
    sg_title = 'Arbre à came : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Arbre à cames : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Arbre à cames : prix, marques | AutoMecanik',
    sg_descrip_draft = 'Arbre à cames. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '73' AND g.sg_pg_id = '566';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PI arbre_a_came R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Arbre à came au meilleur prix',
    r1s_safe_table_rows = $pi_txt$[{"element": "Compatibilité Arbre à came avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Elring et Victor Reinz en premium"}]$pi_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pi_txt$[{"a": "Renseignez marque, modele, type moteur et annee, puis verifiez la reference exacte avant montage.", "q": "Comment choisir Arbre à came compatible avec mon vehicule ?"}, {"a": "En cas de bruit moteur ou de degradation mesurable, il faut controler rapidement avant panne secondaire.", "q": "Quand remplacer Arbre à came ?"}, {"a": "Le montage peut exiger controles de couple, alignement et references. En cas de doute, appliquez la procedure", "q": "Puis-je monter Arbre à came sans verification atelier ?"}]$pi_txt$::jsonb,
    r1s_micro_seo_block = $pi_txt$<p>Pièce essentielle du système, son fonctionnement implique : commander, synchroniser, actionner les soupapes.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>Identifiez le Arbre à came adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$pi_txt$,
    r1s_arg1_title = 'Compatibilité garantie',
    r1s_arg1_content = 'Sur notre site, vous sélectionnez votre véhicule (marque, modèle, motorisation). La pièce est 100 % compatible, sans erreur possible.',
    r1s_arg2_title = 'Qualité équivalente à l''origine',
    r1s_arg2_content = 'Nous proposons des marques reconnues, des pièces conformes aux normes constructeur, la même qualité que chez un concessionnaire.',
    r1s_arg3_title = 'Prix plus juste',
    r1s_arg3_content = 'Jusqu''à 40 % moins cher qu''en garage ou concession, sans compromis sur la fiabilité.',
    r1s_arg4_title = 'Kit complet recommandé',
    r1s_arg4_content = 'Nous conseillons le kit complet quand c''est pertinent : toutes les pièces nécessaires en une fois. C''est plus sûr, plus durable, et évite une nouvelle main-d''œuvre plus tard.'
   WHERE s.r1s_pg_id = '566';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PI arbre_a_came R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '73' AND g.sg_pg_id = '566' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '566' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PI arbre_a_came R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '73' AND g.sg_pg_id = '566')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '566') THEN
    RAISE EXCEPTION 'mandat PI arbre_a_came R1 (retour) : une autre colonne a changé';
  END IF;
END
$pi_r1_retour$;
