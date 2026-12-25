-- Retour arrière du mandat NU, filtre à carburant (gamme 9) : remet les textes d'origine à l'octet près.
-- À passer à la main seulement. S'arrête sans rien écrire si la ligne a changé depuis.

DO $nu_filtre_a_carburant_retour$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 des cinq textes, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  CREATE TEMP TABLE nu_filtre_a_carburant_retour (sg_id text, sg_pg_id text, md5_avant text, md5_apres text, sg_content text, sg_title text, sg_descrip text, sg_title_draft text, sg_descrip_draft text, PRIMARY KEY (sg_id, sg_pg_id)) ON COMMIT DROP;
  INSERT INTO nu_filtre_a_carburant_retour (sg_id, sg_pg_id, md5_avant, md5_apres, sg_content, sg_title, sg_descrip, sg_title_draft, sg_descrip_draft) VALUES
    ('6', '9', '0426be063be61e3a340e5fedcef1e024', '59aa5df4d5b9a2161f1fa1ede21b90c3',
     $nu_txt$<h2>Filtre à carburant : protéger le circuit d'injection</h2>
<p>Le filtre à carburant retient les impuretés (particules, eau, résidus) présentes dans l'essence ou le diesel avant qu'elles n'atteignent les injecteurs et la pompe haute pression. Sur les moteurs diesel common rail, la filtration est encore plus critique : les injecteurs fonctionnent à <strong>2000 bars</strong> avec des tolérances de l'ordre du micron. Un filtre encrassé ou saturé provoque une perte de puissance, des à-coups et peut endommager irréversiblement les injecteurs.</p>

<h2>Filtre à carburant : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : le filtre est spécifique au moteur (essence vs diesel, dimensions, raccords)</li>
<li><strong>Essence vs diesel</strong> : les filtres diesel intègrent souvent un séparateur d'eau et un réchauffeur</li>
<li><strong>Position</strong> : sous le véhicule (ancien) ou dans le compartiment moteur (récent)</li>
</ul>

<h2>Marques de filtre à carburant : Mann Filter, Bosch, Purflux</h2>
<ul>
<li><strong>Marques en vente</strong> : Mann Filter, Bosch, Purflux et WIX.</li>
</ul>

<h2>Filtre à carburant : quand le remplacer</h2>
<p>Suivez l'intervalle indiqué dans le carnet d'entretien de votre véhicule. Ne pas attendre l'encrassement total : un filtre saturé laisse passer les impuretés et détruit les injecteurs.</p>

<h2>Commander votre filtre à carburant</h2>
<p>Sélectionnez votre véhicule. <strong>Expédié sous 24-48h</strong>.</p>
<ul>
<li><a href="/pieces/filtre-a-air">Filtre à air</a> — souvent remplacé en même temps lors de la révision</li>
<li><a href="/pieces/filtre-a-huile">Filtre à huile</a> — autre filtre de révision</li>
<li><a href="/reference-auto/filtre-a-carburant">Fiche technique filtre à carburant</a></li>
</ul>

<h2>Questions fréquentes</h2>
<details><summary>Filtre à carburant bouché : quels symptômes ?</summary>
<p>Perte de puissance en accélération, à-coups à haut régime, démarrage difficile (surtout à froid sur diesel), voyant moteur. Le moteur manque de carburant car le débit est restreint par le filtre encrassé.</p>
</details>
<details><summary>Tous les combien changer le filtre à carburant ?</summary>
<p>L'intervalle dépend du véhicule : il est indiqué dans le carnet d'entretien. Sur les véhicules récents, le filtre peut être intégré au réservoir (non remplaçable séparément).</p>
</details>$nu_txt$,
     'Filtre à carburant : sélectionnez votre véhicule | AutoMecanik',
     'Filtre à carburant : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     'Filtre à carburant : prix, marques et compatibilité | AutoMecanik',
     'Filtre à carburant. Mann Filter, Bosch, Purflux. Sélectionnez votre véhicule pour les références compatibles. Expédié sous 24-48h.');

  PERFORM 1 FROM public.__seo_gamme g JOIN nu_filtre_a_carburant_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id FOR UPDATE OF g;

  SELECT count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nu_filtre_a_carburant_retour t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NU filtre_a_carburant (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_a_carburant (retour) : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') INTO v_reste
    FROM public.__seo_gamme g JOIN nu_filtre_a_carburant_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  UPDATE public.__seo_gamme g
     SET sg_content = t.sg_content, sg_title = t.sg_title, sg_descrip = t.sg_descrip, sg_title_draft = t.sg_title_draft, sg_descrip_draft = t.sg_descrip_draft
    FROM nu_filtre_a_carburant_retour t
   WHERE g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_a_carburant (retour) : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  SELECT count(*) INTO v_apres FROM nu_filtre_a_carburant_retour t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_a_carburant (retour) : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') FROM public.__seo_gamme g JOIN nu_filtre_a_carburant_retour t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id) THEN
    RAISE EXCEPTION 'mandat NU filtre_a_carburant (retour) : une autre colonne a changé';
  END IF;
END
$nu_filtre_a_carburant_retour$;
