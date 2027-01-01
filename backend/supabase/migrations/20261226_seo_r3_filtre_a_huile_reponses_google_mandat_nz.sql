-- =============================================================================
-- Migration : filtre à huile, réponses ajoutées à la page conseils R3 (mandat NZ)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil (sgc_content), gamme 7, section S8, 1 ligne.
--               Aucun DDL, aucun DELETE.
-- =============================================================================
-- POURQUOI : deux questions posées sur Google n'avaient pas de réponse complète : filtre impossible à
--    dévisser, filtre mal monté.
-- TEXTE : une question ajoutée ; trois réponses voisines retouchées, pour ne rien dire deux fois.
--    Nissan et Ryco (clé, clé à douille), MAHLE et Ryco (ancien joint), MAHLE seul (serrage, attribué).
-- GARDE : la ligne est tenue par sa clé, sa gamme, sa section et le md5 de son texte. À l'état attendu :
--    corrigée. Déjà corrigée : rien à faire. Tout autre cas : erreur, rien n'est écrit.
-- ORDRE : après 20261225_seo_r3_filtre_a_huile_texte_corrige_mandat_np.sql, déjà dans main.
-- RETOUR : 20261226_seo_r3_filtre_a_huile_reponses_google_mandat_nz.down.sql, à la main.

DO $nz_filtre_a_huile_r3$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE nz_filtre_a_huile_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO nz_filtre_a_huile_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-7-S8-1771509122681', '7', 'S8', '3926b585d9366a518210cd860268034c', '687b411494e4cdffa8f10fff7ea82de0',
     'Questions fréquentes sur le filtre à huile :',
     $nz_txt$<details><summary><b>Filtre à huile d'origine ou adaptable : que choisir ?</b></summary><p>Les deux conviennent si la référence correspond à votre véhicule. Vérifiez le type de filtre, le filetage et le diamètre du joint.</p></details>
<details><summary><b>Comment savoir si mon filtre à huile est bouché ?</b></summary><p>Ne vous fiez pas à un signe : changez le filtre à chaque vidange. Si le voyant de pression d'huile s'allume, le filtre n'est pas forcément en cause. Arrêtez-vous en lieu sûr, coupez le moteur et contrôlez d'abord le niveau d'huile.</p></details>
<details><summary><b>Tous les combien changer le filtre à huile ?</b></summary><p>À chaque vidange, selon l'intervalle fixé par le constructeur de votre véhicule. Ne réutilisez jamais un ancien filtre, même récent.</p></details>
<details><summary><b>Peut-on changer le filtre à huile soi-même ?</b></summary><p>Oui, lors de la vidange, si vous pouvez lever et caler la voiture en sécurité. Huilez le joint neuf, vissez le filtre jusqu'au contact du joint, puis serrez selon l'indication portée sur le filtre ou son emballage.</p></details>
<details><summary><b>Que faire si le filtre à huile ne se dévisse pas ?</b></summary><p>Utilisez une clé à filtre à huile. Selon le moteur, il faut une clé à douille adaptée au filtre. S'il ne vient toujours pas, confiez-le à un atelier.</p></details>
<details><summary><b>Quelle erreur éviter avec le filtre à huile ?</b></summary><p>Ne serrez pas trop le filtre : il peut fuir. Selon MAHLE, la clé sert à l'enlever, jamais à le serrer. Vérifiez aussi que l'ancien joint n'est pas resté collé sur le bloc moteur : deux joints superposés provoquent une fuite.</p></details>
<details><summary><b>Peut-on changer le filtre à huile sans faire la vidange ?</b></summary><p>C'est techniquement possible, mais déconseillé : retirer le filtre fait perdre de l'huile, et le filtre neuf travaillerait avec une huile usagée.</p></details>
<details><summary><b>Le joint torique se change-t-il en même temps que le filtre ?</b></summary><p>Oui, à chaque fois. Avec une cartouche, le joint torique est souvent fourni.</p></details>$nz_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM nz_filtre_a_huile_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nz_filtre_a_huile_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NZ filtre_a_huile_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_a_huile_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nz_filtre_a_huile_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM nz_filtre_a_huile_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_a_huile_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM nz_filtre_a_huile_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_a_huile_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nz_filtre_a_huile_r3)) THEN
    RAISE EXCEPTION 'mandat NZ filtre_a_huile_r3 : une autre colonne a changé';
  END IF;
END
$nz_filtre_a_huile_r3$;
