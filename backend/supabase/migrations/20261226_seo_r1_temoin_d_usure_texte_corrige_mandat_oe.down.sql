-- =============================================================================
-- Retour arrière : 20261226_seo_r1_temoin_d_usure_texte_corrige_mandat_oe.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat OE ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $oe_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['94836fc2d573020717d88290a3658c86'];
  c_apres   constant text := '27e7d158ad75860e37ab83b7799bb734';
  c_guide_avant constant text := 'b19a68b692cd0c8bb2afec61a73902b6';
  c_guide_apres constant text := '967af4870014f3f4d8163a600a496a33';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '53' AND g.sg_pg_id = '407' FOR UPDATE;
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
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '407' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OE temoin_d_usure R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $oe_txt$<h2>Témoin d'usure : l'alerte automatique des plaquettes</h2>
<p>Le témoin d'usure est un <strong>capteur électrique</strong> intégré à la plaquette de frein qui alerte le conducteur quand la garniture atteint son épaisseur minimale. Quand la plaquette s'use jusqu'au témoin, le fil se coupe et allume le voyant "plaquettes" au tableau de bord. Chaque essieu peut avoir 1 ou 2 témoins (selon le véhicule).</p>

<h2>Témoin d'usure prix : de 6 € à 17 €</h2>
<p>Pièce à usage unique — se remplace <strong>à chaque changement de plaquettes</strong>. Vérifier la compatibilité avec votre étrier. Commander avec les <a href="/pieces/plaquette-de-frein">plaquettes</a>.</p>
<p><a href="/reference-auto/temoin-d-usure">Fiche technique</a></p>$oe_txt$,
    sg_title = 'Témoin d''usure : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Témoin d''usure : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Témoin d''usure plaquette : prix | AutoMecanik',
    sg_descrip_draft = 'Témoin d''usure. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '53' AND g.sg_pg_id = '407';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Témoin d''usure au meilleur prix',
    r1s_safe_table_rows = $oe_txt$[{"element": "Compatibilité Témoin d'usure avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Brembo et ATE (Continental) en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : disque-de-frein et plaquette-de-frein (usure souvent simultanée)"}, {"element": "Distinction avec piece de freinage voisine", "howToCheck": "Verifier la reference exacte : les pieces de freinage se ressemblent mais ne sont pas interchangeables entre essieux ou types de montage."}]$oe_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '407';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '53' AND g.sg_pg_id = '407' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '407' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '53' AND g.sg_pg_id = '407')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '407') THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure R1 (retour) : une autre colonne a changé';
  END IF;
END
$oe_r1_retour$;
