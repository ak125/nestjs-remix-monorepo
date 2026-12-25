-- =============================================================================
-- Migration : filtre d'habitacle, réponses ajoutées à la page conseils R3 (mandat NZ)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil (sgc_content), gamme 424, section S8, 1 ligne.
--               Aucun DDL, aucun DELETE.
-- =============================================================================
-- POURQUOI : pas de repère en kilomètres, ni de réponse pour un filtre jamais changé.
-- TEXTE : une réponse retouchée. Carglass et Renault (un an, 15 000 à 20 000 km) ; Filtron et MAHLE
--    (air, buée) ; MAHLE et Hella (odeurs).
-- GARDE : la ligne est tenue par sa clé, sa gamme, sa section et le md5 de son texte. À l'état attendu :
--    corrigée. Déjà corrigée : rien à faire. Tout autre cas : erreur, rien n'est écrit.
-- ORDRE : après 20261225_seo_r3_filtre_d_habitacle_texte_corrige_mandat_np.sql, déjà dans main.
-- RETOUR : 20261226_seo_r3_filtre_d_habitacle_reponses_google_mandat_nz.down.sql, à la main.

DO $nz_filtre_d_habitacle_r3$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE nz_filtre_d_habitacle_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO nz_filtre_d_habitacle_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-424-S8-1771439216125', '424', 'S8', '2301f7cf4b75c69a74958f1db88e6f20', 'a581d6031f52708c3780c100b0ec9267',
     'Questions fréquentes sur le filtre d''habitacle :',
     $nz_txt$<details><summary><b>Comment choisir un filtre d'habitacle compatible avec mon véhicule ?</b></summary><p>Renseignez la marque, le modèle, la motorisation et l'année, puis vérifiez la référence et les dimensions du filtre.</p></details>
<details><summary><b>Quand remplacer le filtre d'habitacle ?</b></summary><p>À l'intervalle indiqué dans le carnet d'entretien : le repère courant est une fois par an, ou tous les 15 000 à 20 000 km. Encrassé ou jamais changé, il laisse passer moins d'air, les vitres s'embuent plus facilement et de mauvaises odeurs apparaissent. À ces signes, remplacez-le sans attendre.</p></details>
<details><summary><b>Puis-je changer le filtre d'habitacle moi-même ?</b></summary><p>Oui, sur beaucoup de véhicules : le filtre est souvent derrière la boîte à gants ou sous le tableau de bord. Consultez la notice pour y accéder et respectez le sens de montage.</p></details>$nz_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM nz_filtre_d_habitacle_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nz_filtre_d_habitacle_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NZ filtre_d_habitacle_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_d_habitacle_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nz_filtre_d_habitacle_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM nz_filtre_d_habitacle_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_d_habitacle_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM nz_filtre_d_habitacle_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_d_habitacle_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nz_filtre_d_habitacle_r3)) THEN
    RAISE EXCEPTION 'mandat NZ filtre_d_habitacle_r3 : une autre colonne a changé';
  END IF;
END
$nz_filtre_d_habitacle_r3$;
