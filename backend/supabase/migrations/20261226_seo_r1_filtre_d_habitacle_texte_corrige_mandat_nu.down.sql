-- Retour arrière du mandat NU, filtre d'habitacle (gamme 424) : remet les textes d'origine à l'octet près.
-- À passer à la main seulement. S'arrête sans rien écrire si la ligne a changé depuis.

DO $nu_filtre_d_habitacle_retour$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 des cinq textes, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  CREATE TEMP TABLE nu_filtre_d_habitacle_retour (sg_id text, sg_pg_id text, md5_avant text, md5_apres text, sg_content text, sg_title text, sg_descrip text, sg_title_draft text, sg_descrip_draft text, PRIMARY KEY (sg_id, sg_pg_id)) ON COMMIT DROP;
  INSERT INTO nu_filtre_d_habitacle_retour (sg_id, sg_pg_id, md5_avant, md5_apres, sg_content, sg_title, sg_descrip, sg_title_draft, sg_descrip_draft) VALUES
    ('56', '424', 'e44afafd6bc38236d7e1366c49808ab9', 'c1f53250c7fd5fcb7c92266a590906f5',
     $nu_txt$<h2>Filtre d'habitacle : l'air pur pour les passagers</h2>
<p>Le filtre d'habitacle (ou filtre à pollen) purifie l'air extérieur avant qu'il n'entre dans l'habitacle via la ventilation et la climatisation. Il retient les <strong>pollens, poussières fines, particules diesel et odeurs</strong>. Les filtres à charbon actif ajoutent une couche d'absorption des gaz nocifs (NOx, ozone). Un filtre encrassé réduit le débit d'air, embue les vitres et dégage une odeur de moisi.</p>

<h2>Filtre d'habitacle : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : filtrez parmi <strong>30 000 références</strong></li>
<li><strong>Type</strong> : standard (particules) ou charbon actif (particules + odeurs/gaz) — les deux sont interchangeables</li>
<li><strong>Position</strong> : derrière la boîte à gants (la majorité), sous le pare-brise ou sous le capot</li>
</ul>

<h2>Marques : Mann Filter, Bosch, Purflux</h2>
<ul>
<li><strong>OE/OES (12-22 €)</strong> : Mann Filter (CUK), Mahle/Knecht — filtration haute efficacité.</li>
<li><strong>Équipementier (10-18 €)</strong> : Bosch, Purflux, WIX — qualité standard fiable.</li>
<li><strong>Adaptable (5-12 €)</strong> : Ridex — filtration correcte, charbon actif parfois absent.</li>
</ul>

<h2>Filtre d'habitacle prix : de 5 € à 22 €</h2>
<p>Remplacement très simple (5-10 min) sans outil. À changer <strong>tous les ans ou 15 000 km</strong>. Avant l'été (pollen) et l'hiver (condensation) sont les meilleurs moments. Préférez le charbon actif si vous roulez en ville.</p>
<p><a href="/reference-auto/filtre-d-habitacle">Fiche technique</a></p>

<h2>Questions fréquentes</h2>
<details><summary>Standard ou charbon actif : lequel choisir ?</summary>
<p>Le charbon actif filtre les particules ET absorbe les gaz/odeurs (+30-50% de prix). Recommandé en ville ou si vous êtes sensible aux allergies. En campagne avec peu de pollution, le filtre standard suffit. Les deux ont les mêmes dimensions — interchangeables.</p>
</details>$nu_txt$,
     'Filtre d''habitacle : sélectionnez votre véhicule | AutoMecanik',
     'Filtre d''habitacle : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     'Filtre d''habitacle : prix, marques | AutoMecanik',
     'Filtre d''habitacle. Mann Filter, Bosch, Purflux. Sélectionnez votre véhicule. Expédié sous 24-48h.');

  PERFORM 1 FROM public.__seo_gamme g JOIN nu_filtre_d_habitacle_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id FOR UPDATE OF g;

  SELECT count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nu_filtre_d_habitacle_retour t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NU filtre_d_habitacle (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_d_habitacle (retour) : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') INTO v_reste
    FROM public.__seo_gamme g JOIN nu_filtre_d_habitacle_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  UPDATE public.__seo_gamme g
     SET sg_content = t.sg_content, sg_title = t.sg_title, sg_descrip = t.sg_descrip, sg_title_draft = t.sg_title_draft, sg_descrip_draft = t.sg_descrip_draft
    FROM nu_filtre_d_habitacle_retour t
   WHERE g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_d_habitacle (retour) : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  SELECT count(*) INTO v_apres FROM nu_filtre_d_habitacle_retour t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_d_habitacle (retour) : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') FROM public.__seo_gamme g JOIN nu_filtre_d_habitacle_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id) THEN
    RAISE EXCEPTION 'mandat NU filtre_d_habitacle (retour) : une autre colonne a changé';
  END IF;
END
$nu_filtre_d_habitacle_retour$;
