-- =============================================================================
-- Migration : titre et description Google de la page conseils R3 de la pompe de direction assistée (mandat QW)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme_conseil, gamme 12, ligne META ; public.__seo_r3_keyword_plan, ligne 13,
--             meta_title et meta_description du brief seulement. Aucun DDL, aucun DELETE.
-- =============================================================================
-- ACCORD : ne passe qu'avec l'accord de Marwane. Un refus retire ce seul commit.
-- POURQUOI : la description ne dit ni les risques, ni le choix, ni les contrôles avant de rouler.
-- ORDRE : seule, avant ou après les autres migrations du mandat.
-- GARDE : md5 des textes de départ. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r3_google_pompe_de_direction_assistee_mandat_qw.down.sql, à la main.

DO $qw_pompe_direction_google$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
  v_google text;
  v_autres jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE qw_pompe_direction_google (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qw_pompe_direction_google (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('a0f973d1-96c4-4b65-a44d-a5cf82d9c329', '12', 'META', '29e1cec701c4dbf54a3b1b747059896f', '80117b699000e9eabfba5dc4ed22d8ff',
     'Meta description',
     'Volant dur, bruit ou fuite : les signes d''usure de la pompe de direction assistée, les risques, le bon choix, la purge et les contrôles avant de rouler.');

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qw_pompe_direction_google) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 13 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qw_pompe_direction_google t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', chr(2)) || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', chr(2))) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 13 AND p.skp_pg_id = 12;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '0ac2530f99c9cddb94333428a033d14e' THEN
    RAISE NOTICE 'mandat QW pompe_direction_google : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '7b333b2c5a495535fbdc9346f2ea4c13' THEN
    RAISE EXCEPTION 'mandat QW pompe_direction_google : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '7b333b2c5a495535fbdc9346f2ea4c13' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qw_pompe_direction_google);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qw_pompe_direction_google t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QW pompe_direction_google : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qw_pompe_direction_google t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QW pompe_direction_google : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qw_pompe_direction_google)) THEN
    RAISE EXCEPTION 'mandat QW pompe_direction_google : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 13 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat QW pompe_direction_google : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Pompe de direction assistée : signes d''usure et changement'::text,
           'meta_description', 'Volant dur, bruit ou fuite : les signes d''usure de la pompe de direction assistée, les risques, le bon choix, la purge et les contrôles avant de rouler.'::text)
   WHERE p.skp_id = 13 AND p.skp_pg_id = 12
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', chr(2)) || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', chr(2))) = '7b333b2c5a495535fbdc9346f2ea4c13';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 13)
     OR '0ac2530f99c9cddb94333428a033d14e' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', chr(2)) || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', chr(2))) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 13) THEN
    RAISE EXCEPTION 'mandat QW pompe_direction_google : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$qw_pompe_direction_google$;
