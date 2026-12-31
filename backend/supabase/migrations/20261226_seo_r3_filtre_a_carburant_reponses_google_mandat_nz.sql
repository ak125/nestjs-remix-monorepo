-- =============================================================================
-- Migration : filtre à carburant, réponses ajoutées à la page conseils R3 (mandat NZ)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil (sgc_content), gamme 9, section S8, 1 ligne.
--               Aucun DDL, aucun DELETE.
-- =============================================================================
-- POURQUOI : la réponse sur la purge ne disait pas pourquoi chasser l'air, ni le risque de flamme.
-- TEXTE : une réponse retouchée. Kia et Ryco (air à chasser, pompe) ; Kia seul (flamme, attribué).
-- GARDE : la ligne est tenue par sa clé, sa gamme, sa section et le md5 de son texte. À l'état attendu :
--    corrigée. Déjà corrigée : rien à faire. Tout autre cas : erreur, rien n'est écrit.
-- ORDRE : après 20261225_seo_r3_filtre_a_carburant_texte_corrige_mandat_np.sql, déjà dans main.
-- RETOUR : 20261226_seo_r3_filtre_a_carburant_reponses_google_mandat_nz.down.sql, à la main.

DO $nz_filtre_a_carburant_r3$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE nz_filtre_a_carburant_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO nz_filtre_a_carburant_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-9-S8-1771439251944', '9', 'S8', '7ca712bca7159a8156eb487f53415351', '730e3f3cae854fe119cb4a2bf754f8ea',
     'Questions fréquentes sur le filtre à carburant :',
     $nz_txt$<details><summary><b>Essence ou diesel : même fréquence de remplacement ?</b></summary><p>Pas forcément : l'intervalle dépend du véhicule et du moteur. Suivez celui du constructeur, indiqué dans le carnet d'entretien.</p></details>
<details><summary><b>Comment savoir si mon filtre à carburant est bouché ?</b></summary><p>Les signes possibles sont une perte de puissance à l'accélération, des à-coups ou un démarrage difficile. D'autres pièces de l'injection peuvent donner les mêmes signes.</p></details>
<details><summary><b>Faut-il purger l'air après le remplacement d'un filtre diesel ?</b></summary><p>Oui : l'air entré dans le circuit doit être chassé avant de redémarrer. S'il y a une pompe d'amorçage, actionnez-la jusqu'à sentir une résistance ferme. Selon Kia, ne fumez pas et n'approchez aucune flamme pendant cette opération.</p></details>
<details><summary><b>Filtre à carburant ou injecteurs : comment distinguer ?</b></summary><p>Les signes se ressemblent. Commencez par le filtre s'il est à échéance. Si le problème continue avec un filtre neuf, faites lire les défauts par un professionnel.</p></details>
<details><summary><b>Ma voiture a des à-coups : que vérifier ?</b></summary><p>À l'accélération, un filtre à carburant bouché est une cause possible. Vérifiez la date de son dernier remplacement, puis demandez un diagnostic si les à-coups continuent.</p></details>$nz_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM nz_filtre_a_carburant_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nz_filtre_a_carburant_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NZ filtre_a_carburant_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_a_carburant_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nz_filtre_a_carburant_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM nz_filtre_a_carburant_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_a_carburant_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM nz_filtre_a_carburant_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NZ filtre_a_carburant_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM nz_filtre_a_carburant_r3)) THEN
    RAISE EXCEPTION 'mandat NZ filtre_a_carburant_r3 : une autre colonne a changé';
  END IF;
END
$nz_filtre_a_carburant_r3$;
