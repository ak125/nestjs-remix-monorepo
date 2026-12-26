-- =============================================================================
-- Migration : filtre à air, réponses ajoutées à la page conseils R3 (mandat NZ)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil (sgc_content), gamme 8, section S1, 1 ligne.
--               Aucun DDL, aucun DELETE.
-- =============================================================================
-- POURQUOI : la question « où se trouve le filtre à air » n'avait qu'une réponse courte.
-- TEXTE : la ligne « Emplacement » précisée. Nissan et MAHLE (boîtier, couvercle), Hella et Wikipédia
--    (avant le moteur).
-- GARDE : la ligne est tenue par sa clé, sa gamme, sa section et le md5 de son texte. À l'état attendu :
--    corrigée. Déjà corrigée : rien à faire. Tout autre cas : erreur, rien n'est écrit.
-- ORDRE : après 20261225_seo_r3_filtre_a_air_texte_corrige_mandat_np.sql, déjà dans main.
-- RETOUR : 20261226_seo_r3_filtre_a_air_reponses_google_mandat_nz.down.sql, à la main.

DO $nz_filtre_a_air_r3$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE nz_filtre_a_air_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO nz_filtre_a_air_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('23', '8', 'S1', 'd812c4dde086011acf6b3a1c72076c1e', '0e52a5bad7e44adabd4a58522ec9d965',
     'Fonction du filtre à air :',
     $nz_txt$Le filtre à air nettoie l'air aspiré par le moteur avant son entrée dans les cylindres. Il retient les poussières, le sable, les insectes et les particules qui useraient les segments, les soupapes et les parois des cylindres.<br><br><b>Types de filtres :</b><br><ul><li><b>Filtre à air sec (papier plissé) :</b> le plus répandu</li><li><b>Filtre à air lavable, dit « sport » :</b> réutilisable après nettoyage</li></ul><b>Emplacement :</b> dans un boîtier fermé par un couvercle, sous le capot, sur le trajet de l'air avant le moteur. La notice de votre voiture montre où il se trouve.<br><br>Pièces liées : <b>boîtier de filtre à air</b>, <b>débitmètre d'air</b>, <b>durite d'admission</b>, <b>boîtier papillon</b>.$nz_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM nz_filtre_a_air_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nz_filtre_a_air_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NZ filtre_a_air_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_a_air_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nz_filtre_a_air_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM nz_filtre_a_air_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_a_air_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM nz_filtre_a_air_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_a_air_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nz_filtre_a_air_r3)) THEN
    RAISE EXCEPTION 'mandat NZ filtre_a_air_r3 : une autre colonne a changé';
  END IF;
END
$nz_filtre_a_air_r3$;
