-- =============================================================================
-- Retour de 20270102_seo_r3_google_bougie_d_allumage_mandat_qn.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $qn_r3_google_bougie_allumage_retour$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
  v_google text;
  v_autres jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1) ; chr(2) tient lieu de NULL.
  CREATE TEMP TABLE qn_r3_google_bougie_allumage_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qn_r3_google_bougie_allumage_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-686-META-20260321', '686', 'META', 'c2af4ca4931155461e3e9513e88ad9ec', '77b2584da0249583b763cdbc182f17d4',
     'Meta SEO',
     $qn_txt${"meta_title":"Bougie d'allumage : quand changer ? | AutoMecanik","meta_description":"Démarrage difficile, ratés moteur, surconsommation : reconnaître des bougies d'allumage usées et savoir à quel kilométrage les remplacer sur moteur essence.","og_title":"Bougies d'allumage usées : ratés moteur et surconsommation","og_description":"Ratés au démarrage, voyant moteur allumé ou surconsommation ? Des bougies usées en sont la cause. Standard : 30-45 000 km. Iridium/Platine : 60-100 000 km.","sources":[{"type":"rag","ref":"gammes/bougie-d-allumage.md","field":"diagnostic.symptoms,domain.role,rendering.faq"}]}$qn_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qn_r3_google_bougie_allumage_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 175 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qn_r3_google_bougie_allumage_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', chr(2)) || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', chr(2))) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 175 AND p.skp_pg_id = 686;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '41087ad6a71961fa156d2fe1892b4c56' THEN
    RAISE NOTICE 'mandat QN r3_google_bougie_allumage_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '7c79d0f26d587aaff9685d4a49c55075' THEN
    RAISE EXCEPTION 'mandat QN r3_google_bougie_allumage_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '7c79d0f26d587aaff9685d4a49c55075' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qn_r3_google_bougie_allumage_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qn_r3_google_bougie_allumage_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QN r3_google_bougie_allumage_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qn_r3_google_bougie_allumage_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QN r3_google_bougie_allumage_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qn_r3_google_bougie_allumage_retour)) THEN
    RAISE EXCEPTION 'mandat QN r3_google_bougie_allumage_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 175 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat QN r3_google_bougie_allumage_retour : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Bougie d''allumage : symptômes d''usure et remplacement'::text,
           'meta_description', 'Ratés moteur, démarrage difficile ou surconsommation ? Contrôlez vos bougies d''allumage, quand les changer et les erreurs à éviter.'::text)
   WHERE p.skp_id = 175 AND p.skp_pg_id = 686
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', chr(2)) || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', chr(2))) = '7c79d0f26d587aaff9685d4a49c55075';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 175)
     OR '41087ad6a71961fa156d2fe1892b4c56' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', chr(2)) || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', chr(2))) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 175) THEN
    RAISE EXCEPTION 'mandat QN r3_google_bougie_allumage_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$qn_r3_google_bougie_allumage_retour$;
