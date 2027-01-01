-- =============================================================================
-- Retour arrière : 20261227_seo_r1_maitre_cylindre_de_frein_texte_corrige_mandat_om.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat OM ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $om_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['030d6c974bc3f62adf267faa5c88004e'];
  c_apres   constant text := '5f0f63fe38d1b0cca2c8a00e5f6a18e6';
  c_guide_avant constant text := 'd47990b0fd9bc3994121a7ae317a587a';
  c_guide_apres constant text := '405e339bd4c4dbf165ea51ec7df3bc68';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '31' AND g.sg_pg_id = '258' FOR UPDATE;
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
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '258' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OM maitre_cylindre_de_frein R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_de_frein R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $om_txt$<h2>Maître-cylindre de frein : la pression au service du freinage</h2>
<p>Le maître-cylindre de frein (ou cylindre émetteur) convertit la force de votre pied sur la pédale en <strong>pression hydraulique</strong> distribuée aux 4 étriers/cylindres de roue. C'est le cœur du circuit hydraulique de freinage. Un maître-cylindre à double circuit assure la sécurité : si un circuit fuit, l'autre maintient le freinage sur 2 roues.</p>
<p>Un maître-cylindre usé provoque une <strong>pédale de frein molle</strong> qui s'enfonce progressivement, une pédale spongieuse malgré la purge, ou une perte de freinage intermittente.</p>

<h2>Maître-cylindre : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : filtrez parmi <strong>27 000 références</strong></li>
<li><strong>Diamètre du piston</strong> : 20.64, 22.22, 23.81, 25.40 mm — respecter exactement l'origine</li>
<li><strong>Avec ou sans réservoir</strong> : certains sont vendus avec le bocal, d'autres séparément</li>
</ul>

<h2>Maître-cylindre prix : de 40 € à 424 €</h2>
<ul>
<li><strong>Standard</strong> : 40 à 150 € — la majorité des véhicules</li>
<li><strong>Avec servo-frein intégré</strong> : 200 à 424 € — certaines conceptions récentes</li>
</ul>
<p><strong>Purge complète du circuit</strong> obligatoire après remplacement. Vérifier le <a href="/pieces/servo-frein">servo-frein</a> et les <a href="/pieces/flexible-de-frein">flexibles</a>.</p>
<p><a href="/reference-auto/maitre-cylindre-de-frein">Fiche technique</a></p>

<h2>Questions fréquentes</h2>
<details><summary>Pédale de frein qui s'enfonce : maître-cylindre ?</summary>
<p>Si la pédale s'enfonce lentement au feu rouge (pied maintenu) sans fuite visible → joint interne du maître-cylindre qui ne tient plus la pression. Si fuite visible sous le maître-cylindre → remplacement urgent. Toujours vérifier les flexibles et étriers avant de condamner le maître-cylindre.</p>
</details>$om_txt$,
    sg_title = 'Maître cylindre de frein : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Maître cylindre de frein : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Maître-cylindre de frein : prix, marques | AutoMecanik',
    sg_descrip_draft = 'Maître-cylindre de frein. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '31' AND g.sg_pg_id = '258';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_de_frein R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Maître cylindre de frein au meilleur prix',
    r1s_safe_table_rows = $om_txt$[{"element": "Compatibilité Maître cylindre de frein avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Brembo et ATE en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : disque-de-frein et plaquette-de-frein (usure souvent simultanée)"}, {"element": "Distinction avec piece de freinage voisine", "howToCheck": "Verifier la reference exacte : les pieces de freinage se ressemblent mais ne sont pas interchangeables entre essieux ou types de montage."}]$om_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '258';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_de_frein R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '31' AND g.sg_pg_id = '258' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '258' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_de_frein R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '31' AND g.sg_pg_id = '258')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '258') THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_de_frein R1 (retour) : une autre colonne a changé';
  END IF;
END
$om_r1_retour$;
