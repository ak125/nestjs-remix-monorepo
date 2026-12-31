-- =============================================================================
-- Retour de 20261226_seo_r3_filtre_d_habitacle_reponses_google_mandat_nz.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $nz_filtre_d_habitacle_r3_retour$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE nz_filtre_d_habitacle_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO nz_filtre_d_habitacle_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-424-S8-1771439216125', '424', 'S8', 'a581d6031f52708c3780c100b0ec9267', '2301f7cf4b75c69a74958f1db88e6f20',
     'Questions fréquentes sur le filtre d''habitacle :',
     $nz_txt$<details><summary><b>Comment choisir un filtre d'habitacle compatible avec mon véhicule ?</b></summary><p>Renseignez la marque, le modèle, la motorisation et l'année, puis vérifiez la référence et les dimensions du filtre.</p></details>
<details><summary><b>Quand remplacer le filtre d'habitacle ?</b></summary><p>À l'intervalle indiqué dans le carnet d'entretien, au moins une fois par an en général. Remplacez-le plus tôt en cas de buée persistante, de mauvaises odeurs ou de débit d'air réduit.</p></details>
<details><summary><b>Puis-je changer le filtre d'habitacle moi-même ?</b></summary><p>Oui, sur beaucoup de véhicules : le filtre est souvent derrière la boîte à gants ou sous le tableau de bord. Consultez la notice pour y accéder et respectez le sens de montage.</p></details>$nz_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM nz_filtre_d_habitacle_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nz_filtre_d_habitacle_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NZ filtre_d_habitacle_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_d_habitacle_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nz_filtre_d_habitacle_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM nz_filtre_d_habitacle_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_d_habitacle_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM nz_filtre_d_habitacle_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_d_habitacle_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nz_filtre_d_habitacle_r3_retour)) THEN
    RAISE EXCEPTION 'mandat NZ filtre_d_habitacle_r3_retour : une autre colonne a changé';
  END IF;
END
$nz_filtre_d_habitacle_r3_retour$;
