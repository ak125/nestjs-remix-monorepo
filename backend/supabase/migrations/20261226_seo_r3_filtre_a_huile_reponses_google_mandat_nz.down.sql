-- =============================================================================
-- Retour de 20261226_seo_r3_filtre_a_huile_reponses_google_mandat_nz.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $nz_filtre_a_huile_r3_retour$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE nz_filtre_a_huile_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO nz_filtre_a_huile_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-7-S8-1771509122681', '7', 'S8', '687b411494e4cdffa8f10fff7ea82de0', '3926b585d9366a518210cd860268034c',
     'Questions fréquentes sur le filtre à huile :',
     $nz_txt$<details><summary><b>Filtre à huile d'origine ou adaptable : que choisir ?</b></summary><p>Les deux conviennent si la référence correspond à votre véhicule. Vérifiez le type de filtre, le filetage et le diamètre du joint.</p></details>
<details><summary><b>Comment savoir si mon filtre à huile est bouché ?</b></summary><p>Ne vous fiez pas à un signe : changez le filtre à chaque vidange. Si le voyant de pression d'huile s'allume, le filtre n'est pas forcément en cause. Arrêtez-vous en lieu sûr, coupez le moteur et contrôlez d'abord le niveau d'huile.</p></details>
<details><summary><b>Tous les combien changer le filtre à huile ?</b></summary><p>À chaque vidange, selon l'intervalle fixé par le constructeur de votre véhicule. Ne réutilisez jamais un ancien filtre, même récent.</p></details>
<details><summary><b>Peut-on changer le filtre à huile soi-même ?</b></summary><p>Oui, lors de la vidange, si vous pouvez lever et caler la voiture en sécurité. Une clé à filtre peut être nécessaire. Huilez le joint neuf, vissez le filtre jusqu'au contact du joint, puis serrez selon l'indication portée sur le filtre ou son emballage.</p></details>
<details><summary><b>Quelle erreur éviter avec le filtre à huile ?</b></summary><p>Ne serrez pas trop le filtre : il peut fuir. N'oubliez pas de retirer l'ancien joint, qui peut rester collé sur le bloc moteur.</p></details>
<details><summary><b>Peut-on changer le filtre à huile sans faire la vidange ?</b></summary><p>C'est techniquement possible, mais déconseillé : retirer le filtre fait perdre de l'huile, et le filtre neuf travaillerait avec une huile usagée.</p></details>
<details><summary><b>Le joint torique se change-t-il en même temps que le filtre ?</b></summary><p>Oui, à chaque fois. Avec une cartouche, le joint torique est souvent fourni. Vérifiez toujours que l'ancien joint n'est pas resté collé sur le bloc moteur.</p></details>$nz_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM nz_filtre_a_huile_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nz_filtre_a_huile_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NZ filtre_a_huile_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_a_huile_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nz_filtre_a_huile_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM nz_filtre_a_huile_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_a_huile_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM nz_filtre_a_huile_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_a_huile_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nz_filtre_a_huile_r3_retour)) THEN
    RAISE EXCEPTION 'mandat NZ filtre_a_huile_r3_retour : une autre colonne a changé';
  END IF;
END
$nz_filtre_a_huile_r3_retour$;
