-- =============================================================================
-- Migration : titre et description Google de la page conseils R3 de la crémaillère de direction (mandat QX)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme_conseil, gamme 286, ligne META ; public.__seo_r3_keyword_plan, ligne 10,
--             meta_title et meta_description du brief seulement. Aucun DDL, aucun DELETE.
-- =============================================================================
-- ACCORD : ne passe qu'avec l'accord de Marwane. Un refus retire ce seul commit.
-- POURQUOI : nom de la pièce mal écrit dans la ligne META ; l'ancienne description annonce des étapes de démontage
--    pour le lecteur, alors que la page corrigée confie ce travail à un atelier.
-- ORDRE : seule, avant ou après les autres migrations du mandat.
-- GARDE : md5 des textes de départ. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r3_google_cremailliere_de_direction_mandat_qx.down.sql, à la main.

DO $qx_cremailliere_direction_google$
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
  CREATE TEMP TABLE qx_cremailliere_direction_google (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qx_cremailliere_direction_google (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-286-META-20260321', '286', 'META', 'd003043f9cd640ec385e94763f97c6cc', 'df2ac5bad8f2f9c8c47f077856f6e92b',
     'Meta SEO',
     $qx_txt${"meta_title":"Crémaillère de direction : c'est quoi et quand la changer ?","meta_description":"La crémaillère oriente les roues avant de la voiture. Où elle se trouve, signes d'usure, peut-on rouler avec, hydraulique ou électrique : nos réponses."}$qx_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qx_cremailliere_direction_google) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 10 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qx_cremailliere_direction_google t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(CASE WHEN p.skp_seo_brief->'meta_title' IS NULL THEN chr(3) ELSE coalesce(p.skp_seo_brief->>'meta_title', chr(2)) END || chr(1) || CASE WHEN p.skp_seo_brief->'meta_description' IS NULL THEN chr(3) ELSE coalesce(p.skp_seo_brief->>'meta_description', chr(2)) END) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 10 AND p.skp_pg_id = 286;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM 'c6da927e383b53edf85aaf997055f2f7' THEN
    RAISE NOTICE 'mandat QX cremailliere_direction_google : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM 'e9eaae00fed5c4f79c351c1625283bda' THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction_google : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM 'e9eaae00fed5c4f79c351c1625283bda' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qx_cremailliere_direction_google);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qx_cremailliere_direction_google t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction_google : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qx_cremailliere_direction_google t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres
     AND c.sgc_title IS NOT DISTINCT FROM t.titre AND c.sgc_content IS NOT DISTINCT FROM t.texte;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction_google : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qx_cremailliere_direction_google)) THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction_google : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 10 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction_google : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Crémaillère de direction : c''est quoi et quand la changer ?'::text,
           'meta_description', 'La crémaillère oriente les roues avant de la voiture. Où elle se trouve, signes d''usure, peut-on rouler avec, hydraulique ou électrique : nos réponses.'::text)
   WHERE p.skp_id = 10 AND p.skp_pg_id = 286
     AND md5(CASE WHEN p.skp_seo_brief->'meta_title' IS NULL THEN chr(3) ELSE coalesce(p.skp_seo_brief->>'meta_title', chr(2)) END || chr(1) || CASE WHEN p.skp_seo_brief->'meta_description' IS NULL THEN chr(3) ELSE coalesce(p.skp_seo_brief->>'meta_description', chr(2)) END) = 'e9eaae00fed5c4f79c351c1625283bda';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 10)
     OR 'c6da927e383b53edf85aaf997055f2f7' IS DISTINCT FROM (SELECT md5(CASE WHEN p.skp_seo_brief->'meta_title' IS NULL THEN chr(3) ELSE coalesce(p.skp_seo_brief->>'meta_title', chr(2)) END || chr(1) || CASE WHEN p.skp_seo_brief->'meta_description' IS NULL THEN chr(3) ELSE coalesce(p.skp_seo_brief->>'meta_description', chr(2)) END) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 10) THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction_google : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$qx_cremailliere_direction_google$;
