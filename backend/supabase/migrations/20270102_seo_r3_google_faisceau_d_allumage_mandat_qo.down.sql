-- =============================================================================
-- Retour de 20270102_seo_r3_google_faisceau_d_allumage_mandat_qo.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $qo_r3_google_faisceau_allumage_retour$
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
  CREATE TEMP TABLE qo_r3_google_faisceau_allumage_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qo_r3_google_faisceau_allumage_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-685-META-1771601000001', '685', 'META', 'c9f5b99a0c5181a01fc13d25d3f98af9', 'bb0689d19405d15998fc10c34c4c518a',
     'Meta SEO',
     $qo_txt${"meta_title":"Faisceau d'allumage : quand changer ? | AutoMecanik","meta_description":"Rates moteur, démarrage difficile par temps humide, arc électrique visible ? Votre faisceau d'allumage est suspect. Ce guide vous aide à diagnostiquer et choisir la pièce compatible.","og_title":"Faisceau d'allumage : guide diagnostic et remplacement","og_description":"Rates moteur, démarrage difficile par temps humide, arc électrique visible ? Votre faisceau d'allumage est suspect. Ce guide vous aide à diagnostiquer et choisir la pièce compatible.","schema_type":"Article","primary_intent":"diagnostic","gate_report":"PASS","char_count_title":51,"char_count_desc":188}$qo_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qo_r3_google_faisceau_allumage_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 169 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qo_r3_google_faisceau_allumage_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 169 AND p.skp_pg_id = 685;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '1d193e82310e5a792ed017977639fe44' THEN
    RAISE NOTICE 'mandat QO r3_google_faisceau_allumage_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '673168a488115db6365d53bdbf95d8c2' THEN
    RAISE EXCEPTION 'mandat QO r3_google_faisceau_allumage_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '673168a488115db6365d53bdbf95d8c2' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qo_r3_google_faisceau_allumage_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qo_r3_google_faisceau_allumage_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QO r3_google_faisceau_allumage_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qo_r3_google_faisceau_allumage_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QO r3_google_faisceau_allumage_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qo_r3_google_faisceau_allumage_retour)) THEN
    RAISE EXCEPTION 'mandat QO r3_google_faisceau_allumage_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 169 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat QO r3_google_faisceau_allumage_retour : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Faisceau d''allumage ou de bougies : symptômes et changement'::text,
           'meta_description', 'Ratés moteur ou arc électrique sur les câbles ? Contrôler le faisceau d''allumage (câbles de bougies), quand le changer et les erreurs à éviter.'::text)
   WHERE p.skp_id = 169 AND p.skp_pg_id = 685
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '673168a488115db6365d53bdbf95d8c2';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 169)
     OR '1d193e82310e5a792ed017977639fe44' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 169) THEN
    RAISE EXCEPTION 'mandat QO r3_google_faisceau_allumage_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$qo_r3_google_faisceau_allumage_retour$;
