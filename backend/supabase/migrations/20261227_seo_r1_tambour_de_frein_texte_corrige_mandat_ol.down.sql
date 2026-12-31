-- =============================================================================
-- Retour arrière : 20261227_seo_r1_tambour_de_frein_texte_corrige_mandat_ol.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat OL ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $ol_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['5b5d1e2d1b9b364e0c109bbd79d249b2'];
  c_apres   constant text := 'e9f9d3a4429050649685530f4ad45618';
  c_guide_avant constant text := '2860d1a45a86855c8a19738589ba310d';
  c_guide_apres constant text := 'bf3d2f32748d3566f8fb1c76d83ecee0';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '21' AND g.sg_pg_id = '123' FOR UPDATE;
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
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '123' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OL tambour_de_frein R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OL tambour_de_frein R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $ol_txt$<h2>Tambour de frein : la surface de friction du freinage arrière</h2>
<p>Le tambour de frein est le cylindre métallique qui tourne avec la roue et contre lequel les <strong>mâchoires de frein</strong> viennent frotter pour freiner. Utilisé à l'arrière de nombreux véhicules (citadines, berlines, utilitaires), il dissipe moins bien la chaleur qu'un disque mais est plus simple et moins coûteux. Le diamètre intérieur maximum est gravé sur le tambour — au-delà, remplacement obligatoire.</p>

<h2>Tambour de frein prix : de 30 € à 152 €</h2>
<p>Remplacement par paire. Vérifier les <a href="/pieces/machoires-de-frein">mâchoires</a>, les <a href="/pieces/cylindre-de-roue">cylindres de roue</a> et le <a href="/pieces/cable-de-frein-a-main">câble de frein à main</a>. Réglage du frein à main après montage.</p>
<p><a href="/reference-auto/tambour-de-frein">Fiche technique</a></p>

<h2>Questions fréquentes</h2>
<details><summary>Tambour grippé : comment le démonter ?</summary>
<p>Le tambour peut coller au moyeu par la rouille. Taper uniformément avec un maillet en caoutchouc sur le pourtour. Si ça ne suffit pas : visser 2 boulons M8 dans les trous de démontage prévus (pas tous les modèles). Ne jamais frapper avec un marteau métallique directement sur le tambour — risque de fissure.</p>
</details>$ol_txt$,
    sg_title = 'Tambour de frein : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Tambour de frein : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Tambour de frein : prix, marques | AutoMecanik',
    sg_descrip_draft = 'Tambour de frein. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '21' AND g.sg_pg_id = '123';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OL tambour_de_frein R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Tambour de frein au meilleur prix',
    r1s_safe_table_rows = $ol_txt$[{"element": "Compatibilité Tambour de frein avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Brembo et ATE en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : disque-de-frein et plaquette-de-frein (usure souvent simultanée)"}, {"element": "Distinction avec piece de freinage voisine", "howToCheck": "Verifier la reference exacte : les pieces de freinage se ressemblent mais ne sont pas interchangeables entre essieux ou types de montage."}]$ol_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '123';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OL tambour_de_frein R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '21' AND g.sg_pg_id = '123' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '123' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OL tambour_de_frein R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '21' AND g.sg_pg_id = '123')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '123') THEN
    RAISE EXCEPTION 'mandat OL tambour_de_frein R1 (retour) : une autre colonne a changé';
  END IF;
END
$ol_r1_retour$;
