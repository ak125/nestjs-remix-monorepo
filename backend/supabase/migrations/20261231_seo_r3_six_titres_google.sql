-- =============================================================================
-- Migration : six titres Google de pages conseils (R3), comparés à google.fr
-- Date      : 2026-12-31
-- Scope     : public.__seo_r3_keyword_plan, colonne skp_seo_brief, clé meta_title, 6 lignes.
--               Les descriptions restent identiques. Aucun DDL, aucun DELETE, aucune autre clé ni colonne.
-- =============================================================================
-- POURQUOI : mots réellement cherchés absents du titre ; « prix » annoncé par le joint de collecteur alors que la page n'en donne pas.
-- GARDE : clé, gamme et md5 du titre et de la description. Autre état : erreur, rien n'est écrit.
-- ORDRE : après 20261228_seo_r3_titres_google_pages_conseils.sql, déjà passée.
-- RETOUR : 20261231_seo_r3_six_titres_google.down.sql, à la main.

DO $titres_r3$
DECLARE
  v_total constant integer := 6;
  v_avant integer;
  v_apres integer;
  v_rows  integer;
  v_reste jsonb;
BEGIN
  -- Empreinte : md5 du titre et de la description, séparés par chr(1).
  CREATE TEMP TABLE titres_r3 (id integer PRIMARY KEY, pg_id integer, md5_avant text, md5_apres text, alias text, titre text, descr text) ON COMMIT DROP;
  INSERT INTO titres_r3 (id, pg_id, md5_avant, md5_apres, alias, titre, descr) VALUES
    (30, 40, 'e10a9d2ed95f617207566f4147ab859c', '51e40b83e662cb39dc239fad9e00bf8f', 'joint-de-collecteur',
     'Joint de collecteur d''échappement : symptômes, remplacement',
     'Sifflement, claquement à froid, suie noire ? Quand et comment remplacer votre joint de collecteur. Erreurs à éviter et pièces associées.'),
    (292, 158, 'fb84757eb52752d066854ab02d514a0a', 'ff0c977a61644c42e40d6022da5d49b9', 'corps-papillon',
     'Boîtier papillon (corps papillon) : symptômes, remplacement',
     'Ralenti instable, voyant moteur, perte de puissance ? Reconnaître un boîtier papillon (corps papillon) défectueux, le remplacer et éviter les erreurs.'),
    (70, 310, '12f5a958641b3e9ea58272166a02c4e1', '5c68f1a73d834dda4396a21c65ee5ad6', 'galet-tendeur-de-courroie-d-accessoire',
     'Galet tendeur de courroie d''accessoire : quand le changer',
     'Sifflement ou courroie qui patine ? Reconnaître un galet tendeur de courroie d''accessoire HS, choisir le bon et réussir son changement.'),
    (276, 316, '9ccc51cde8bc0fc40dc7c2ccf232fb7d', '566a3220d33f42d948b6550a05d91684', 'thermostat',
     'Thermostat de voiture (calorstat) : symptômes, remplacement',
     'Surchauffe rapide, chauffage froid, surconsommation ? Reconnaître un thermostat (calorstat) défectueux, le changer et purger le circuit.'),
    (169, 685, '0a09f98bc8b9138752daeffac41779de', '1d193e82310e5a792ed017977639fe44', 'faisceau-d-allumage',
     'Faisceau d''allumage ou de bougies : symptômes et changement',
     'Ratés moteur ou arc électrique sur les câbles ? Contrôler le faisceau d''allumage (câbles de bougies), quand le changer et les erreurs à éviter.'),
    (37, 2669, '0a06941be2552324a768a7ea00ad4167', '73d40c93714bd7db306e1dcaddcec31d', 'pulseur-d-air-d-habitacle',
     'Pulseur d''air d''habitacle HS : symptômes et remplacement',
     'Ventilation en panne ? Identifiez les symptômes d''un pulseur d''air défaillant, suivez les étapes de remplacement et évitez les erreurs courantes.');

  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id IN (SELECT id FROM titres_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE e.m = t.md5_avant), count(*) FILTER (WHERE e.m = t.md5_apres)
    INTO v_avant, v_apres
    FROM titres_r3 t
    JOIN public.__seo_r3_keyword_plan p ON p.skp_id = t.id AND p.skp_pg_id = t.pg_id AND jsonb_typeof(p.skp_seo_brief) = 'object'
    CROSS JOIN LATERAL (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) AS m) e;

  IF v_apres = v_total THEN
    RAISE NOTICE 'six titres R3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'six titres R3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(p.skp_id, jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description'))
    INTO v_reste
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id IN (SELECT id FROM titres_r3);

  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = (p.skp_seo_brief - 'meta_title' - 'meta_description')
                         || jsonb_strip_nulls(jsonb_build_object('meta_title', t.titre, 'meta_description', t.descr))
    FROM titres_r3 t
   WHERE p.skp_id = t.id AND p.skp_pg_id = t.pg_id;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'six titres R3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  SELECT count(*) INTO v_apres
    FROM titres_r3 t JOIN public.__seo_r3_keyword_plan p ON p.skp_id = t.id
   WHERE md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'six titres R3 : % ligne(s) relue(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (
       SELECT jsonb_object_agg(p.skp_id, jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description'))
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id IN (SELECT id FROM titres_r3)) THEN
    RAISE EXCEPTION 'six titres R3 : une autre donnée a changé';
  END IF;
END
$titres_r3$;
