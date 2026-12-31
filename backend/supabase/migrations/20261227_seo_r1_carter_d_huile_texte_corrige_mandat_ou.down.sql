-- =============================================================================
-- Retour arrière : 20261227_seo_r1_carter_d_huile_texte_corrige_mandat_ou.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat OU ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $ou_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['b48e1b9764d7b2b6957cbf96df3e7b84'];
  c_apres   constant text := 'e71f22cb4e66c7685766de285dee3309';
  c_guide_avant constant text := 'ec211f3ac5893ac775f889e5fe5cb3e1';
  c_guide_apres constant text := '8082a16d0f246ef4454808963e038183';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '75' AND g.sg_pg_id = '592' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '592' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OU carter_huile R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OU carter_huile R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $ou_txt$<h2>Carter d'huile : le réservoir d'huile du moteur</h2>
<p>Le carter d'huile est le bac situé sous le bloc moteur qui contient l'<strong>huile de lubrification</strong>. Fabriqué en acier embouti ou en aluminium, il est fixé par des vis avec un joint d'étanchéité. Un carter percé (gravier, passage d'obstacle) provoque une fuite d'huile massive — arrêt immédiat obligatoire pour éviter la casse moteur.</p>
<h2>Carter d'huile prix : de 30 € à 200 €</h2>
<p>Remplacement 1-3h. Vidange obligatoire. Remplacer le <a href="/pieces/joint-de-carter-d-huile">joint de carter</a> + le <a href="/pieces/bouchon-de-vidange">bouchon de vidange</a>.</p>
<p><a href="/reference-auto/carter-d-huile">Fiche technique</a></p>$ou_txt$,
    sg_title = 'Carter d''huile : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Carter d''huile : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Carter d''huile : prix | AutoMecanik',
    sg_descrip_draft = 'Carter d''huile. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '75' AND g.sg_pg_id = '592';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OU carter_huile R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Carter d''huile au meilleur prix',
    r1s_safe_table_rows = $ou_txt$[{"element": "Compatibilité Carter d'huile avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Elring et Victor Reinz en premium"}]$ou_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $ou_txt$[{"a": "Les carters adaptables en aluminium sont acceptables. Vérifiez l'emplacement du bouchon et les points de fixation.", "q": "Carter d'huile OE ou adaptable ?"}, {"a": "Fuite importante au niveau du joint, carter bosselé ou percé (choc), filetage du bouchon de vidange abîmé, fissure", "q": "Comment savoir si mon carter d'huile est endommagé ?"}, {"a": "Pas de périodicité. Le carter ne s'use pas sauf choc. Le joint se remplace si fuite (tous les 100 000 km ou plus).", "q": "Tous les combien changer le carter d'huile ?"}, {"a": "Oui, mais accès parfois difficile. Nécessite de vidanger, déposer les vis, nettoyer les plans de joint. Attention", "q": "Peut-on changer le carter d'huile soi-même ?"}, {"a": "Ne pas trop serrer les vis (risque de fissure). Nettoyer parfaitement les plans de joint. Ne pas réutiliser un", "q": "Quelle erreur éviter avec le carter d'huile ?"}]$ou_txt$::jsonb,
    r1s_micro_seo_block = $ou_txt$<p>Le Carter d'huile contenir l'huile moteur. Pièce essentielle du système, son fonctionnement implique : contenir, stocker, protéger.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Elring, Victor Reinz.</p>
<p>Cas d'usage typiques justifiant un remplacement : Fuite d huile importante sous le moteur ; Carter visiblement bossele ou perce ; Bruit de frottement carter contre le sol. Identifiez le Carter d'huile adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$ou_txt$,
    r1s_arg1_title = 'Compatibilité garantie',
    r1s_arg1_content = 'Sur notre site, vous sélectionnez votre véhicule (marque, modèle, motorisation). La pièce est 100 % compatible, sans erreur possible.',
    r1s_arg2_title = 'Qualité équivalente à l''origine',
    r1s_arg2_content = 'Nous proposons des marques reconnues, des pièces conformes aux normes constructeur, la même qualité que chez un concessionnaire.',
    r1s_arg3_title = 'Prix plus juste',
    r1s_arg3_content = 'Jusqu''à 40 % moins cher qu''en garage ou concession, sans compromis sur la fiabilité.',
    r1s_arg4_title = 'Joint de carter crucial',
    r1s_arg4_content = 'Le joint de carter s''use et provoque des fuites. Lors du remplacement du carter, changez systématiquement le joint et le bouchon de vidange avec sa rondelle.'
   WHERE s.r1s_pg_id = '592';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OU carter_huile R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '75' AND g.sg_pg_id = '592' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '592' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OU carter_huile R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '75' AND g.sg_pg_id = '592')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '592') THEN
    RAISE EXCEPTION 'mandat OU carter_huile R1 (retour) : une autre colonne a changé';
  END IF;
END
$ou_r1_retour$;
