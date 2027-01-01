-- =============================================================================
-- Retour arrière : 20270102_seo_r1_kit_de_freins_arriere_texte_corrige_mandat_ql.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat QL ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $ql_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['060e15c3446459372bcabbbd0aa70072'];
  c_apres   constant text := '24f6cabb0954d65e21b0b6f8d59f5711';
  c_guide_avant constant text := 'be6afaf88b0d79c3c77195e0e98c5a74';
  c_guide_apres constant text := '6d1ebea6399baf08a591294d0c83f82c';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2))), to_jsonb(g) - 'sg_content' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-3859' AND g.sg_pg_id = '3859' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '3859' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat QL kit_freins_arriere R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat QL kit_freins_arriere R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $ql_txt$<h2>Kit de freins arrière : ensemble complet freinage à tambour</h2>
<p>Le kit regroupe mâchoires, cylindres de roue, ressorts de rappel et accessoires pour un remplacement complet du freinage arrière à tambour. Le kit garantit la compatibilité de toutes les pièces entre elles et coûte 15-20% moins cher que les pièces séparées.</p>
<h2>Comment choisir</h2>
<p>Vérifiez le <strong>diamètre du tambour</strong> (180-228 mm selon véhicule). Kit avec ou sans cylindres. Marques : <strong>Brembo, ATE, TRW</strong> (premium), Bosch, Ferodo (standard). Budget : 40 à 150 EUR. Pièce de sécurité — privilégier la qualité.</p>
<h2>Quand le remplacer</h2>
<p>Environ 80 000 km. Signes : frein à main qui lâche, freinage bruyant, fuite liquide arrière, ressorts cassés, freinage déséquilibré, odeur de brûlé.</p>
<h2>Erreurs à éviter</h2>
<p>Photographier les ressorts avant démontage. Purger le circuit après. Remplacer les deux côtés. Régler le frein à main. Vérifier l'état du tambour (ovalisé = à rectifier).</p>$ql_txt$
   WHERE g.sg_id = 'seo-gamme-3859' AND g.sg_pg_id = '3859';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QL kit_freins_arriere R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Kit de freins arrière au meilleur prix',
    r1s_safe_table_rows = $ql_txt$[{"element": "Compatibilité Kit de freins arrière avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Brembo et ATE en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : disque-de-frein et plaquette-de-frein (usure souvent simultanée)"}, {"element": "Distinction avec piece de freinage voisine", "howToCheck": "Verifier la reference exacte : les pieces de freinage se ressemblent mais ne sont pas interchangeables entre essieux ou types de montage."}]$ql_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $ql_txt$[{"a": "Le kit complet est souvent 15-20% moins cher que les pièces séparées. Il garantit la compatibilité entre mâchoires,", "q": "Kit complet ou pièces séparées : que choisir ?"}, {"a": "Frein à main inefficace, freinage arrière bruyant, fuite de cylindre de roue, ressorts cassés ou détendus visibles.", "q": "Comment savoir si je dois changer tout le kit arrière ?"}, {"a": "Entre 80 000 et 120 000 km. Profitez du changement de mâchoires pour inspecter cylindres et ressorts. Changez", "q": "Tous les combien changer le kit de frein arrière ?"}, {"a": "Oui mais technique. Dépose du tambour, des ressorts, des mâchoires et cylindres. Comptez 2h par côté. Photos avant", "q": "Peut-on changer le kit de frein arrière soi-même ?"}, {"a": "Ne pas mélanger pièces de différents kits. Respecter le sens de montage des mâchoires (primaire/secondaire). Purger", "q": "Quelle erreur éviter avec le kit de frein arrière ?"}]$ql_txt$::jsonb,
    r1s_micro_seo_block = $ql_txt$<p>Le Kit de freins arrière ensemble complet de freinage arrière. Pièce essentielle du système, son fonctionnement implique : freiner, ralentir, immobiliser.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-de-freinage-voisine (Verifier la référence exacte : les pieces de freinage se ressemblent mais ne sont pas interchangeables entre essieux ou types de montage.).</p>
<p>Équipementiers reconnus pour cette gamme : Brembo, ATE, TRW.</p>
<p>Cas d'usage typiques justifiant un remplacement : Frein a main qui ne tient plus correctement ; Freinage arrière bruyant ou qui grince ; Fuite de liquide au niveau des roues arrière. Identifiez le Kit de freins arrière adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$ql_txt$,
    r1s_arg1_title = NULL,
    r1s_arg1_content = NULL,
    r1s_arg2_title = NULL,
    r1s_arg2_content = NULL,
    r1s_arg3_title = NULL,
    r1s_arg3_content = NULL,
    r1s_arg4_title = NULL,
    r1s_arg4_content = NULL
   WHERE s.r1s_pg_id = '3859';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QL kit_freins_arriere R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-3859' AND g.sg_pg_id = '3859' AND md5(coalesce(g.sg_content, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '3859' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat QL kit_freins_arriere R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-3859' AND g.sg_pg_id = '3859')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '3859') THEN
    RAISE EXCEPTION 'mandat QL kit_freins_arriere R1 (retour) : une autre colonne a changé';
  END IF;
END
$ql_r1_retour$;
