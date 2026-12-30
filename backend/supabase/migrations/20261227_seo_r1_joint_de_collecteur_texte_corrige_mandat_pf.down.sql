-- =============================================================================
-- Retour arrière : 20261227_seo_r1_joint_de_collecteur_texte_corrige_mandat_pf.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat PF ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $pf_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['a7b0c30bacd09a17982eacdfdb1cbbfb'];
  c_apres   constant text := '8480be3b438742ca3f2c165a2c541fbb';
  c_guide_avant constant text := '9c706fec4bd54762c8c391f9b7298d43';
  c_guide_apres constant text := '15289c8518e69982c15fc0553d6fa94b';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '11' AND g.sg_pg_id = '40' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '40' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PF joint_collecteur R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PF joint_collecteur R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pf_txt$<h2>Joint de collecteur : l'étanchéité de la ligne d'échappement</h2>
<p>Le joint de collecteur assure l'étanchéité entre le <strong>collecteur d'échappement et la culasse</strong>, ou entre le collecteur et le reste de la ligne (catalyseur, turbo). Fabriqué en acier multicouches ou graphite armé, il résiste aux températures extrêmes (600-900°C) et aux vibrations. Un joint qui fuit provoque un sifflement à l'échappement, une fumée visible au niveau du moteur et une perte de puissance (gaz qui s'échappent avant le turbo/catalyseur).</p>

<h2>Joint de collecteur prix : de 2 € à 22 €</h2>
<p>Pièce très peu coûteuse mais fixations souvent <strong>grippées par la chaleur</strong> (goujons cassés = extraction longue). Marques : <strong>Elring, Victor Reinz, Ajusa</strong>. Remplacement 1-3h selon l'accessibilité.</p>
<p><a href="/pieces/collecteur-d-echappement">Collecteur d'échappement</a> · <a href="/reference-auto/joint-de-collecteur">Fiche technique</a></p>$pf_txt$,
    sg_title = 'Joint de collecteur : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Joint de collecteur : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Joint de collecteur : prix, marques | AutoMecanik',
    sg_descrip_draft = 'Joint de collecteur. Elring. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '11' AND g.sg_pg_id = '40';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PF joint_collecteur R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Joint de collecteur au meilleur prix',
    r1s_safe_table_rows = $pf_txt$[{"element": "Compatibilité Joint de collecteur avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Elring et Victor Reinz en premium"}]$pf_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pf_txt$[{"a": "Les joints OES (Elring, Victor Reinz) sont recommandés, surtout pour l'échappement. Un joint de mauvaise qualité", "q": "Joint de collecteur OE ou adaptable ?"}, {"a": "Échappement : sifflement ou bruit de souffle. Admission : ralenti instable, prise d''air, voyant moteur. Suie", "q": "Comment savoir si le joint de collecteur fuit ?"}, {"a": "Pas de périodicité fixe. À remplacer si bruit anormal ou fuite détectée. Le joint d'échappement s'use plus vite", "q": "Tous les combien changer le joint de collecteur ?"}, {"a": "Possible mais accès souvent difficile. Les goujons peuvent être grippés. Utiliser un dégrippant et travailler", "q": "Peut-on changer le joint de collecteur soi-même ?"}, {"a": "Ne pas forcer sur les goujons grippés (risque de casse). Nettoyer parfaitement les surfaces. Respecter le couple", "q": "Quelle erreur éviter avec le joint de collecteur ?"}]$pf_txt$::jsonb,
    r1s_micro_seo_block = $pf_txt$<p>Le Joint de collecteur assurer l'étanchéité entre le collecteur et la culasse. Pièce essentielle du système, son fonctionnement implique : assurer l'étanchéité, empecher les fuites, separer les fluides.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Elring, Victor Reinz.</p>
<p>Cas d'usage typiques justifiant un remplacement : Sifflement ou souffle a l'échappement ; Bruit de claquement a froid qui disparait a chaud ; Ralenti instable prise d air admission. Identifiez le Joint de collecteur adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$pf_txt$,
    r1s_arg1_title = 'Compatibilité garantie',
    r1s_arg1_content = 'Sur notre site, vous sélectionnez votre véhicule (marque, modèle, motorisation). La pièce est 100 % compatible, sans erreur possible.',
    r1s_arg2_title = 'Qualité équivalente à l''origine',
    r1s_arg2_content = 'Nous proposons des marques reconnues, des pièces conformes aux normes constructeur, la même qualité que chez un concessionnaire.',
    r1s_arg3_title = 'Prix plus juste',
    r1s_arg3_content = 'Jusqu''à 40 % moins cher qu''en garage ou concession, sans compromis sur la fiabilité.',
    r1s_arg4_title = 'Admission vs échappement',
    r1s_arg4_content = 'Le joint d''échappement supporte des températures extrêmes (800°C+) et s''use plus vite. Le joint d''admission peut provoquer des prises d''air perturbant le mélange.'
   WHERE s.r1s_pg_id = '40';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PF joint_collecteur R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '11' AND g.sg_pg_id = '40' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '40' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PF joint_collecteur R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '11' AND g.sg_pg_id = '40')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '40') THEN
    RAISE EXCEPTION 'mandat PF joint_collecteur R1 (retour) : une autre colonne a changé';
  END IF;
END
$pf_r1_retour$;
