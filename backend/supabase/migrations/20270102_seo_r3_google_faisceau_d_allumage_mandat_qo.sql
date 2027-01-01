-- =============================================================================
-- Migration : faisceau d'allumage (gamme 685), titre et description Google de la page conseils R3 (mandat QO)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme_conseil, gamme 685, ligne META : titres, descriptions et leurs longueurs ;
--               public.__seo_r3_keyword_plan, 1 ligne : meta_title et meta_description.
--               Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée.
-- =============================================================================
-- ACCORD : ne passe qu'avec l'accord de Marwane. Un refus retire ce seul commit.
-- POURQUOI : la description servie invite à chercher un arc électrique. Les nouveaux textes annoncent
--    les signes, la durée de vie, les précautions et le changement des fils.
-- ORDRE : après la migration R3 de texte. Retirable seule.
-- GARDE : md5 des textes de départ. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r3_google_faisceau_d_allumage_mandat_qo.down.sql, à la main.

DO $qo_r3_google_faisceau_allumage$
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
  CREATE TEMP TABLE qo_r3_google_faisceau_allumage (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qo_r3_google_faisceau_allumage (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-685-META-1771601000001', '685', 'META', 'bb0689d19405d15998fc10c34c4c518a', 'c9f5b99a0c5181a01fc13d25d3f98af9',
     'Meta SEO',
     $qo_txt${"meta_title":"Faisceau d'allumage : symptômes et changement des fils","meta_description":"Ratés, démarrage difficile par temps humide : signes d'un faisceau de bougie usé, durée de vie, précautions et changement des fils un par un.","og_title":"Faisceau d'allumage : symptômes et changement des fils","og_description":"Ratés, démarrage difficile par temps humide : signes d'un faisceau de bougie usé, durée de vie, précautions et changement des fils un par un.","schema_type":"Article","primary_intent":"diagnostic","gate_report":"PASS","char_count_title":54,"char_count_desc":141}$qo_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qo_r3_google_faisceau_allumage) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 169 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qo_r3_google_faisceau_allumage t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 169 AND p.skp_pg_id = 685;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '673168a488115db6365d53bdbf95d8c2' THEN
    RAISE NOTICE 'mandat QO r3_google_faisceau_allumage : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '1d193e82310e5a792ed017977639fe44' THEN
    RAISE EXCEPTION 'mandat QO r3_google_faisceau_allumage : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '1d193e82310e5a792ed017977639fe44' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qo_r3_google_faisceau_allumage);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qo_r3_google_faisceau_allumage t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QO r3_google_faisceau_allumage : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qo_r3_google_faisceau_allumage t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QO r3_google_faisceau_allumage : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qo_r3_google_faisceau_allumage)) THEN
    RAISE EXCEPTION 'mandat QO r3_google_faisceau_allumage : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 169 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat QO r3_google_faisceau_allumage : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Faisceau d''allumage : symptômes et changement des fils'::text,
           'meta_description', 'Ratés, démarrage difficile par temps humide : signes d''un faisceau de bougie usé, durée de vie, précautions et changement des fils un par un.'::text)
   WHERE p.skp_id = 169 AND p.skp_pg_id = 685
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '1d193e82310e5a792ed017977639fe44';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 169)
     OR '673168a488115db6365d53bdbf95d8c2' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 169) THEN
    RAISE EXCEPTION 'mandat QO r3_google_faisceau_allumage : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$qo_r3_google_faisceau_allumage$;
