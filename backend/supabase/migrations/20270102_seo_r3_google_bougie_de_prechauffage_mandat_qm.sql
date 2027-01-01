-- =============================================================================
-- Migration : bougie de préchauffage (gamme 243), titre et description Google de la page conseils R3 (mandat QM)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme_conseil, gamme 243, ligne META : 4 valeurs ;
--               public.__seo_r3_keyword_plan, 1 ligne : meta_title et meta_description.
--               Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée.
-- =============================================================================
-- POURQUOI : le titre servi ne cite ni la panne ni le voyant que les internautes cherchent ; la
--    description doit annoncer ce que contient le nouveau texte.
-- ORDRE : après la migration R3 de texte. Retirable seule.
-- GARDE : md5 des textes de départ. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r3_google_bougie_de_prechauffage_mandat_qm.down.sql, à la main.

DO $qm_r3_google_bougie_prechauffage$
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
  CREATE TEMP TABLE qm_r3_google_bougie_prechauffage (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qm_r3_google_bougie_prechauffage (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-243-META-20260321', '243', 'META', 'fd35720dec843ad357c8ccf9730fb9c8', '763a3ceeec4c16d561f2a4bd29b75043',
     'Meta SEO',
     $qm_txt${"meta_title":"Bougie de préchauffage HS : symptômes, voyant et test","meta_description":"Démarrage difficile à froid ou fumée inhabituelle ? Découvrez comment faire contrôler les bougies de préchauffage et les autres causes possibles.","og_title":"Bougie de préchauffage HS : symptômes, voyant et test","og_description":"Démarrage difficile à froid ou fumée inhabituelle ? Découvrez comment faire contrôler les bougies de préchauffage et les autres causes possibles.","sources":[{"type":"rag","ref":"gammes/bougie-de-prechauffage.md","field":"diagnostic.symptoms,domain.role,rendering.faq"}]}$qm_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qm_r3_google_bougie_prechauffage) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 120 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qm_r3_google_bougie_prechauffage t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', chr(2)) || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', chr(2))) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 120 AND p.skp_pg_id = 243;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '8e87706a2c326ac2af2fac36eba1ecce' THEN
    RAISE NOTICE 'mandat QM r3_google_bougie_prechauffage : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '1096dba32b0c64984f7754f46ef2c1f7' THEN
    RAISE EXCEPTION 'mandat QM r3_google_bougie_prechauffage : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '1096dba32b0c64984f7754f46ef2c1f7' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qm_r3_google_bougie_prechauffage);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qm_r3_google_bougie_prechauffage t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QM r3_google_bougie_prechauffage : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qm_r3_google_bougie_prechauffage t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QM r3_google_bougie_prechauffage : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qm_r3_google_bougie_prechauffage)) THEN
    RAISE EXCEPTION 'mandat QM r3_google_bougie_prechauffage : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 120 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat QM r3_google_bougie_prechauffage : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Bougie de préchauffage HS : symptômes, voyant et test'::text,
           'meta_description', 'Démarrage difficile à froid ou fumée inhabituelle ? Découvrez comment faire contrôler les bougies de préchauffage et les autres causes possibles.'::text)
   WHERE p.skp_id = 120 AND p.skp_pg_id = 243
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', chr(2)) || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', chr(2))) = '1096dba32b0c64984f7754f46ef2c1f7';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 120)
     OR '8e87706a2c326ac2af2fac36eba1ecce' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', chr(2)) || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', chr(2))) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 120) THEN
    RAISE EXCEPTION 'mandat QM r3_google_bougie_prechauffage : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$qm_r3_google_bougie_prechauffage$;
