-- =============================================================================
-- Retour de 20270102_seo_r1_google_kit_de_freins_arriere_mandat_ql.sql
-- =============================================================================
-- Remet les valeurs d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $ql_google_r1_retour$
DECLARE
  v_ligne public.__seo_gamme%ROWTYPE;
  v_rows  integer;
BEGIN
  SELECT * INTO v_ligne FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-3859' AND g.sg_pg_id = '3859' FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'mandat QL Google R1 kit_freins_arriere (retour) : ligne absente ; rien n''est écrit';
  END IF;
  IF v_ligne.sg_title IS NOT DISTINCT FROM 'Kit freins arrière : Brembo, ATE, TRW | AutoMecanik'
     AND v_ligne.sg_descrip IS NOT DISTINCT FROM NULL
     AND v_ligne.sg_title_draft IS NOT DISTINCT FROM NULL
     AND v_ligne.sg_descrip_draft IS NOT DISTINCT FROM NULL THEN
    RAISE NOTICE 'mandat QL Google R1 kit_freins_arriere (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF NOT (v_ligne.sg_title IS NOT DISTINCT FROM 'Kit de freins arrière à tambour | AutoMecanik'
     AND v_ligne.sg_descrip IS NOT DISTINCT FROM 'Kit de freins arrière à tambour : mâchoires, cylindres de roue et accessoires selon le kit. Sélectionnez votre véhicule. Expédié sous 24-48h.'
     AND v_ligne.sg_title_draft IS NOT DISTINCT FROM 'Kit de freins arrière à tambour | AutoMecanik'
     AND v_ligne.sg_descrip_draft IS NOT DISTINCT FROM 'Kit de freins arrière à tambour : mâchoires, cylindres de roue et accessoires selon le kit. Sélectionnez votre véhicule. Expédié sous 24-48h.') THEN
    RAISE EXCEPTION 'mandat QL Google R1 kit_freins_arriere (retour) : textes de départ inattendus ; rien n''est écrit';
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_title = 'Kit freins arrière : Brembo, ATE, TRW | AutoMecanik',
    sg_descrip = NULL,
    sg_title_draft = NULL,
    sg_descrip_draft = NULL
   WHERE g.sg_id = 'seo-gamme-3859' AND g.sg_pg_id = '3859';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QL Google R1 kit_freins_arriere (retour) : % ligne(s) écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents. Les autres colonnes n'ont pas bougé.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-3859' AND g.sg_pg_id = '3859'
     AND g.sg_title IS NOT DISTINCT FROM 'Kit freins arrière : Brembo, ATE, TRW | AutoMecanik'
     AND g.sg_descrip IS NOT DISTINCT FROM NULL
     AND g.sg_title_draft IS NOT DISTINCT FROM NULL
     AND g.sg_descrip_draft IS NOT DISTINCT FROM NULL
     AND to_jsonb(g) - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' = to_jsonb(v_ligne) - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') THEN
    RAISE EXCEPTION 'mandat QL Google R1 kit_freins_arriere (retour) : texte relu différent, ou autre colonne changée';
  END IF;
END
$ql_google_r1_retour$;
