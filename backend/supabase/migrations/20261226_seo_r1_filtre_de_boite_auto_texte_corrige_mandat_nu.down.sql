-- Retour arrière du mandat NU, filtre de boîte auto (gamme 416) : remet les textes d'origine à l'octet près.
-- À passer à la main seulement. S'arrête sans rien écrire si la ligne a changé depuis.

DO $nu_filtre_de_boite_auto_retour$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 des cinq textes, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  CREATE TEMP TABLE nu_filtre_de_boite_auto_retour (sg_id text, sg_pg_id text, md5_avant text, md5_apres text, sg_content text, sg_title text, sg_descrip text, sg_title_draft text, sg_descrip_draft text, PRIMARY KEY (sg_id, sg_pg_id)) ON COMMIT DROP;
  INSERT INTO nu_filtre_de_boite_auto_retour (sg_id, sg_pg_id, md5_avant, md5_apres, sg_content, sg_title, sg_descrip, sg_title_draft, sg_descrip_draft) VALUES
    ('seo_416', '416', '9fee1c28984094e470e70e319cb1820e', '433d8d21130de6ea1517532f847136bb',
     $nu_txt$<h2>Filtre de boîte automatique : la protection de votre transmission</h2>
<p>Le filtre de boîte automatique retient les impuretés métalliques et les résidus d'usure présents dans l'<strong>huile de transmission automatique</strong> (ATF). Placé à l'intérieur du carter de boîte, il protège les composants internes (convertisseur de couple, trains épicycloïdaux, électrovannes) contre l'encrassement. Un filtre bouché provoque des passages de rapport saccadés, des à-coups et à terme un endommagement irréversible de la boîte.</p>
<h2>Filtre de boîte auto prix : de 15 € à 60 €</h2>
<p>Remplacement groupé avec la vidange d'huile ATF (tous les 60 000 à 80 000 km selon constructeur). Main-d'œuvre 1-2h. Utiliser l'<strong>huile ATF spécifique</strong> préconisée par le constructeur.</p>
<p><a href="/reference-auto/filtre-de-boite-auto">Fiche technique</a></p>$nu_txt$,
     'Filtre de boîte auto : sélectionnez votre véhicule | AutoMecanik',
     'Filtre de boîte auto : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     'Filtre de boîte auto : prix | AutoMecanik',
     'Filtre de boîte automatique. Sélectionnez votre véhicule. Expédié sous 24-48h.');

  PERFORM 1 FROM public.__seo_gamme g JOIN nu_filtre_de_boite_auto_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id FOR UPDATE OF g;

  SELECT count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nu_filtre_de_boite_auto_retour t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NU filtre_de_boite_auto (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_de_boite_auto (retour) : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') INTO v_reste
    FROM public.__seo_gamme g JOIN nu_filtre_de_boite_auto_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  UPDATE public.__seo_gamme g
     SET sg_content = t.sg_content, sg_title = t.sg_title, sg_descrip = t.sg_descrip, sg_title_draft = t.sg_title_draft, sg_descrip_draft = t.sg_descrip_draft
    FROM nu_filtre_de_boite_auto_retour t
   WHERE g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_de_boite_auto (retour) : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  SELECT count(*) INTO v_apres FROM nu_filtre_de_boite_auto_retour t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_de_boite_auto (retour) : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') FROM public.__seo_gamme g JOIN nu_filtre_de_boite_auto_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id) THEN
    RAISE EXCEPTION 'mandat NU filtre_de_boite_auto (retour) : une autre colonne a changé';
  END IF;
END
$nu_filtre_de_boite_auto_retour$;
