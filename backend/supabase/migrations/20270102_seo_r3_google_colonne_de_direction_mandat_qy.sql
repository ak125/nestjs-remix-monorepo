-- =============================================================================
-- Migration : titre et description Google de la page conseils R3 de la colonne de direction (mandat QY)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme_conseil, gamme 1211, ligne META ; public.__seo_r3_keyword_plan, ligne 35,
--             meta_title et meta_description du brief seulement. Aucun DDL, aucun DELETE.
-- =============================================================================
-- ACCORD : ne passe qu'avec l'accord de Marwane. Un refus retire ce seul commit.
-- POURQUOI : la ligne META annonce un prix, des tests et un coût que la page ne donne pas (textes de partage compris) ; la description du plan
--    annonce les étapes du changement au lecteur, alors que la page corrigée confie ce travail à un atelier.
-- ORDRE : seule, avant ou après les autres migrations du mandat.
-- GARDE : md5 des textes de départ. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r3_google_colonne_de_direction_mandat_qy.down.sql, à la main.

DO $qy_colonne_direction_google$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
  v_google text;
  v_autres jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1). NULL vaut chr(2) : il ne se confond pas avec un texte vide.
  CREATE TEMP TABLE qy_colonne_direction_google (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qy_colonne_direction_google (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-1211-META-20260321', '1211', 'META', '0831c00ba6499b0aac8d25726b4a0864', 'dd62f67a8db34ef33ec2151aebb4139f',
     'Meta SEO',
     $qy_txt${"og_title": "Colonne de direction : rôle, symptômes et changement", "meta_title": "Colonne de direction : rôle, symptômes et changement", "gate_report": "PASS", "schema_type": "HowTo", "og_description": "À quoi sert la colonne de direction, où elle se trouve, symptômes d'usure, peut-on rouler avec, cardan, axe et changement en atelier : nos réponses.", "primary_intent": "diagnostic", "char_count_desc": 148, "char_count_title": 52, "meta_description": "À quoi sert la colonne de direction, où elle se trouve, symptômes d'usure, peut-on rouler avec, cardan, axe et changement en atelier : nos réponses."}$qy_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qy_colonne_direction_google) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 35 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qy_colonne_direction_google t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(CASE WHEN p.skp_seo_brief->'meta_title' IS NULL THEN chr(3) ELSE coalesce(p.skp_seo_brief->>'meta_title', chr(2)) END || chr(1) || CASE WHEN p.skp_seo_brief->'meta_description' IS NULL THEN chr(3) ELSE coalesce(p.skp_seo_brief->>'meta_description', chr(2)) END) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 35 AND p.skp_pg_id = 1211;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM 'd274f5f39b5f5138a2473c8846fab712' THEN
    RAISE NOTICE 'mandat QY colonne_direction_google : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '38828a8628a49ef3409d93a0314da1bd' THEN
    RAISE EXCEPTION 'mandat QY colonne_direction_google : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '38828a8628a49ef3409d93a0314da1bd' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qy_colonne_direction_google);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qy_colonne_direction_google t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QY colonne_direction_google : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qy_colonne_direction_google t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres
     AND c.sgc_title IS NOT DISTINCT FROM t.titre AND c.sgc_content IS NOT DISTINCT FROM t.texte;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QY colonne_direction_google : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qy_colonne_direction_google)) THEN
    RAISE EXCEPTION 'mandat QY colonne_direction_google : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 35 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat QY colonne_direction_google : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Colonne de direction : rôle, symptômes et changement'::text,
           'meta_description', 'À quoi sert la colonne de direction, où elle se trouve, symptômes d''usure, peut-on rouler avec, cardan, axe et changement en atelier : nos réponses.'::text)
   WHERE p.skp_id = 35 AND p.skp_pg_id = 1211
     AND md5(CASE WHEN p.skp_seo_brief->'meta_title' IS NULL THEN chr(3) ELSE coalesce(p.skp_seo_brief->>'meta_title', chr(2)) END || chr(1) || CASE WHEN p.skp_seo_brief->'meta_description' IS NULL THEN chr(3) ELSE coalesce(p.skp_seo_brief->>'meta_description', chr(2)) END) = '38828a8628a49ef3409d93a0314da1bd';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 35)
     OR 'd274f5f39b5f5138a2473c8846fab712' IS DISTINCT FROM (SELECT md5(CASE WHEN p.skp_seo_brief->'meta_title' IS NULL THEN chr(3) ELSE coalesce(p.skp_seo_brief->>'meta_title', chr(2)) END || chr(1) || CASE WHEN p.skp_seo_brief->'meta_description' IS NULL THEN chr(3) ELSE coalesce(p.skp_seo_brief->>'meta_description', chr(2)) END) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 35) THEN
    RAISE EXCEPTION 'mandat QY colonne_direction_google : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$qy_colonne_direction_google$;
