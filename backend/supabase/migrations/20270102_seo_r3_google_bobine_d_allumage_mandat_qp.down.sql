-- =============================================================================
-- Retour de 20270102_seo_r3_google_bobine_d_allumage_mandat_qp.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $qp_r3_google_bobine_allumage_retour$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
  v_google text;
  v_autres jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1) ; NULL vaut chr(2), distinct d'une chaîne vide.
  CREATE TEMP TABLE qp_r3_google_bobine_allumage_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qp_r3_google_bobine_allumage_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('468', '689', 'META', '7934b59bf8e05f950c2c9d6b13a6b613', 'c495ff7c383ba339e9859953191f807a',
     'Consulter nos articles sur les bobines d''allumage :',
     '<b>Remplacer une bobine d''allumage HS sur la Twingo II 1.2 16v</b>.');

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qp_r3_google_bobine_allumage_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 21 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qp_r3_google_bobine_allumage_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', chr(2)) || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', chr(2))) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 21 AND p.skp_pg_id = 689;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '8d673427d8c438541d64f35b18539760' THEN
    RAISE NOTICE 'mandat QP r3_google_bobine_allumage_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '8b5291fe6a339a1a49dc6c8441f65311' THEN
    RAISE EXCEPTION 'mandat QP r3_google_bobine_allumage_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '8b5291fe6a339a1a49dc6c8441f65311' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qp_r3_google_bobine_allumage_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qp_r3_google_bobine_allumage_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QP r3_google_bobine_allumage_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qp_r3_google_bobine_allumage_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QP r3_google_bobine_allumage_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qp_r3_google_bobine_allumage_retour)) THEN
    RAISE EXCEPTION 'mandat QP r3_google_bobine_allumage_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 21 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat QP r3_google_bobine_allumage_retour : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Bobine d''allumage : raté moteur, diagnostic, remplacement'::text,
           'meta_description', 'Bobine d''allumage : reconnaître un raté avec les codes P030x, tester la bobine et la remplacer sans endommager le catalyseur.'::text)
   WHERE p.skp_id = 21 AND p.skp_pg_id = 689
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', chr(2)) || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', chr(2))) = '8b5291fe6a339a1a49dc6c8441f65311';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 21)
     OR '8d673427d8c438541d64f35b18539760' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', chr(2)) || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', chr(2))) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 21) THEN
    RAISE EXCEPTION 'mandat QP r3_google_bobine_allumage_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$qp_r3_google_bobine_allumage_retour$;
