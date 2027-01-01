-- =============================================================================
-- Retour de 20270102_seo_r3_google_bougie_de_prechauffage_mandat_qm.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $qm_r3_google_bougie_prechauffage_retour$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
  v_google text;
  v_autres jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1) ; NULL vaut chr(2).
  CREATE TEMP TABLE qm_r3_google_bougie_prechauffage_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qm_r3_google_bougie_prechauffage_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-243-META-20260321', '243', 'META', '763a3ceeec4c16d561f2a4bd29b75043', 'fd35720dec843ad357c8ccf9730fb9c8',
     'Meta SEO',
     $qm_txt${"meta_title":"Bougie de préchauffage : quand changer ? | AutoMecanik","meta_description":"Démarrage long à froid, fumée blanche, voyant allumé : identifiez une bougie de préchauffage HS et remplacez-la au bon moment sur votre diesel.","og_title":"Bougie de préchauffage diesel : symptômes et remplacement","og_description":"Démarrage difficile par temps froid ? 6 signes d'une bougie HS : voyant, fumée blanche, ratés à froid. Guide pour choisir la bonne pièce.","sources":[{"type":"rag","ref":"gammes/bougie-de-prechauffage.md","field":"diagnostic.symptoms,domain.role,rendering.faq"}]}$qm_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qm_r3_google_bougie_prechauffage_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 120 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qm_r3_google_bougie_prechauffage_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', chr(2)) || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', chr(2))) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 120 AND p.skp_pg_id = 243;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '1096dba32b0c64984f7754f46ef2c1f7' THEN
    RAISE NOTICE 'mandat QM r3_google_bougie_prechauffage_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '8e87706a2c326ac2af2fac36eba1ecce' THEN
    RAISE EXCEPTION 'mandat QM r3_google_bougie_prechauffage_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '8e87706a2c326ac2af2fac36eba1ecce' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qm_r3_google_bougie_prechauffage_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qm_r3_google_bougie_prechauffage_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QM r3_google_bougie_prechauffage_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qm_r3_google_bougie_prechauffage_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QM r3_google_bougie_prechauffage_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qm_r3_google_bougie_prechauffage_retour)) THEN
    RAISE EXCEPTION 'mandat QM r3_google_bougie_prechauffage_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 120 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat QM r3_google_bougie_prechauffage_retour : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Bougie de préchauffage : symptômes, test et remplacement'::text,
           'meta_description', 'Démarrage difficile à froid ou fumée blanche persistante ? Identifiez les symptômes et remplacez vos bougies de préchauffage diesel au bon moment.'::text)
   WHERE p.skp_id = 120 AND p.skp_pg_id = 243
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', chr(2)) || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', chr(2))) = '8e87706a2c326ac2af2fac36eba1ecce';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 120)
     OR '1096dba32b0c64984f7754f46ef2c1f7' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', chr(2)) || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', chr(2))) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 120) THEN
    RAISE EXCEPTION 'mandat QM r3_google_bougie_prechauffage_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$qm_r3_google_bougie_prechauffage_retour$;
