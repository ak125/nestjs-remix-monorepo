-- =============================================================================
-- Retour arrière : 20261227_seo_r1_agregat_de_freinage_texte_corrige_mandat_oq.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat OQ ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $oq_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['768a5d978aef8f9e44cb0609473d068a'];
  c_apres   constant text := '32c011b12747647ef3f72250f52cd74d';
  c_guide_avant constant text := '51bc6b5993509739774fe77e56634a37';
  c_guide_apres constant text := 'f185382979d6e3b90424d4e3c3f958dd';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '55' AND g.sg_pg_id = '415' FOR UPDATE;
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
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '415' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OQ agregat_de_freinage R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $oq_txt$<h2>Agrégat de freinage : variantes et montages</h2>
<p>Selon votre véhicule, le montage se décline en plusieurs versions : dimensions, position et spécifications varient d'un véhicule à l'autre — <a href="/reference-auto/agregat-de-freinage">en savoir plus sur agrégat de freinage</a>.</p>

<h2>Pourquoi sélectionner votre véhicule ?</h2>
<ul>
<li>Un même modèle peut avoir plusieurs montages selon la motorisation et la finition</li>
<li>Une pièce incompatible ne pourra pas être montée ou ne fonctionnera pas correctement</li>
<li>Le sélecteur affiche uniquement les références compatibles</li>
</ul>

<h2>Trouvez votre véhicule rapidement</h2>
<p>Sélectionnez marque → modèle → motorisation. En cas de doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d'identifier la motorisation.</p>
<p class="mt-3 text-sm"><a href="/blog-pieces-auto/guide-achat/agregat-de-freinage">Guide d'achat agrégat de freinage : comment choisir la bonne référence</a></p>
<p>🚨 <a href="/diagnostic-auto/bruit-agregat-de-freinage">Bruit Agrégat de freinage : causes et diagnostic</a></p>$oq_txt$,
    sg_title = 'Agrégat de freinage : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Agrégat de freinage : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = NULL,
    sg_descrip_draft = NULL
   WHERE g.sg_id = '55' AND g.sg_pg_id = '415';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Agregat de freinage au meilleur prix',
    r1s_safe_table_rows = $oq_txt$[{"element": "Compatibilité Agregat de freinage avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Brembo et ATE en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : disque-de-frein et plaquette-de-frein (usure souvent simultanée)"}, {"element": "Distinction avec piece de freinage voisine", "howToCheck": "Verifier la reference exacte : les pieces de freinage se ressemblent mais ne sont pas interchangeables entre essieux ou types de montage."}]$oq_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '415';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '55' AND g.sg_pg_id = '415' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '415' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '55' AND g.sg_pg_id = '415')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '415') THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage R1 (retour) : une autre colonne a changé';
  END IF;
END
$oq_r1_retour$;
