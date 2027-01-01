-- =============================================================================
-- Retour de 20270102_seo_r1_google_bobine_d_allumage_mandat_qp.sql
-- =============================================================================
-- Remet les deux textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $qp_r1_google_retour$
DECLARE
  v_titre_avant  constant text := 'Bobine d''allumage pour moteur essence | AutoMecanik';
  v_desc_avant   constant text := 'Bobine d''allumage pour moteur essence : sélectionnez votre véhicule, puis vérifiez la référence et le connecteur. Expédié sous 24-48h.';
  v_titre_apres  constant text := 'Bobine d''allumage : prix, marques et compatibilité | AutoMecanik';
  v_desc_apres   constant text := 'Bobine d''allumage. Bosch, NGK. Sélectionnez votre véhicule pour les références compatibles. Expédié sous 24-48h.';
  v_titre text;
  v_desc  text;
  v_reste jsonb;
  v_rows  integer;
BEGIN
  SELECT g.sg_title_draft, g.sg_descrip_draft, to_jsonb(g) - 'sg_title_draft' - 'sg_descrip_draft' INTO v_titre, v_desc, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '82' AND g.sg_pg_id = '689' FOR UPDATE;

  IF v_titre IS NOT DISTINCT FROM v_titre_apres AND v_desc IS NOT DISTINCT FROM v_desc_apres THEN
    RAISE NOTICE 'mandat QP bobine_allumage R1 Google (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_titre IS DISTINCT FROM v_titre_avant OR v_desc IS DISTINCT FROM v_desc_avant THEN
    RAISE EXCEPTION 'mandat QP bobine_allumage R1 Google (retour) : titre (%) ou description (%) inattendu ; rien n''est écrit', v_titre, v_desc;
  END IF;

  UPDATE public.__seo_gamme g SET sg_title_draft = v_titre_apres, sg_descrip_draft = v_desc_apres
   WHERE g.sg_id = '82' AND g.sg_pg_id = '689';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QP bobine_allumage R1 Google (retour) : % ligne(s) écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '82' AND g.sg_title_draft = v_titre_apres AND g.sg_descrip_draft = v_desc_apres) THEN
    RAISE EXCEPTION 'mandat QP bobine_allumage R1 Google (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '82') THEN
    RAISE EXCEPTION 'mandat QP bobine_allumage R1 Google (retour) : une autre colonne a changé';
  END IF;
END
$qp_r1_google_retour$;
