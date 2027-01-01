-- =============================================================================
-- Migration : titre et description Google de la page conseils R3, bougie d'allumage (gamme 686) (mandat QN)
-- Date      : 2027-01-02
-- Scope     : public.__seo_r3_keyword_plan, ligne 175 : deux clés de skp_seo_brief ;
--             public.__seo_gamme_conseil, ligne META de la gamme 686. Aucun DDL, aucun DELETE, aucune adresse modifiée.
-- =============================================================================
-- ACCORD : ces textes ne changent qu'avec l'accord de Marwane. Un refus retire ce seul commit.
-- POURQUOI : la ligne META annonce des kilométrages que la page ne donne plus ; le titre proposé
--    commence par les mots des clients. Textes servis : ceux de skp_seo_brief.
-- ORDRE : après la R3, pour que la description corresponde au texte de la page.
-- GARDE : md5 des textes de départ. Déjà corrigés : rien à faire. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r3_google_bougie_d_allumage_mandat_qn.down.sql, à la main.

DO $qn_r3_google_bougie_allumage$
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
  CREATE TEMP TABLE qn_r3_google_bougie_allumage (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qn_r3_google_bougie_allumage (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-686-META-20260321', '686', 'META', '77b2584da0249583b763cdbc182f17d4', 'c2af4ca4931155461e3e9513e88ad9ec',
     'Meta SEO',
     $qn_txt${"meta_title":"Bougie d'allumage HS : symptômes, test et changement","meta_description":"Ratés, démarrage difficile, voyant qui clignote : les signes d'une bougie d'allumage usée, quand s'arrêter, le contrôle à l'œil et le changement.","og_title":"Bougie d'allumage HS : symptômes, test et changement","og_description":"Ratés, démarrage difficile, voyant qui clignote : les signes d'une bougie d'allumage usée, quand s'arrêter, le contrôle à l'œil et le changement.","sources":[{"type":"rag","ref":"gammes/bougie-d-allumage.md","field":"diagnostic.symptoms,domain.role,rendering.faq"}]}$qn_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qn_r3_google_bougie_allumage) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 175 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qn_r3_google_bougie_allumage t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', chr(2)) || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', chr(2))) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 175 AND p.skp_pg_id = 686;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '7c79d0f26d587aaff9685d4a49c55075' THEN
    RAISE NOTICE 'mandat QN r3_google_bougie_allumage : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '41087ad6a71961fa156d2fe1892b4c56' THEN
    RAISE EXCEPTION 'mandat QN r3_google_bougie_allumage : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '41087ad6a71961fa156d2fe1892b4c56' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qn_r3_google_bougie_allumage);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qn_r3_google_bougie_allumage t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QN r3_google_bougie_allumage : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qn_r3_google_bougie_allumage t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QN r3_google_bougie_allumage : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qn_r3_google_bougie_allumage)) THEN
    RAISE EXCEPTION 'mandat QN r3_google_bougie_allumage : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 175 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat QN r3_google_bougie_allumage : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Bougie d''allumage HS : symptômes, test et changement'::text,
           'meta_description', 'Ratés, démarrage difficile, voyant qui clignote : les signes d''une bougie d''allumage usée, quand s''arrêter, le contrôle à l''œil et le changement.'::text)
   WHERE p.skp_id = 175 AND p.skp_pg_id = 686
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', chr(2)) || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', chr(2))) = '41087ad6a71961fa156d2fe1892b4c56';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 175)
     OR '7c79d0f26d587aaff9685d4a49c55075' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', chr(2)) || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', chr(2))) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 175) THEN
    RAISE EXCEPTION 'mandat QN r3_google_bougie_allumage : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$qn_r3_google_bougie_allumage$;
