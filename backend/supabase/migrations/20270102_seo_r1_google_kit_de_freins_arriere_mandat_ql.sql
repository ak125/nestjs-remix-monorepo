-- =============================================================================
-- Migration : kit de freins arrière (gamme 3859), titre et description Google de la page gamme R1 (mandat QL)
-- Date      : 2027-01-01
-- Scope     : public.__seo_gamme, gamme 3859, 1 ligne : sg_title, sg_descrip, sg_title_draft, sg_descrip_draft.
--               Aucun DDL, aucun DELETE. Texte, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : l'ancien titre cite trois marques, et la page sert une formule automatique avec marques
--    et nombre de références, faute de textes préparés (sg_title_draft et sg_descrip_draft vides).
-- ORDRE : seule, avant ou après les autres migrations du mandat. Retirable seule.
-- GARDE : valeurs de départ exactes. Déjà corrigées : rien à faire. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r1_google_kit_de_freins_arriere_mandat_ql.down.sql, à la main.

DO $ql_google_r1_aller$
DECLARE
  v_ligne public.__seo_gamme%ROWTYPE;
  v_rows  integer;
BEGIN
  SELECT * INTO v_ligne FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-3859' AND g.sg_pg_id = '3859' FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'mandat QL Google R1 kit_freins_arriere (aller) : ligne absente ; rien n''est écrit';
  END IF;
  IF v_ligne.sg_title IS NOT DISTINCT FROM 'Kit de freins arrière à tambour | AutoMecanik'
     AND v_ligne.sg_descrip IS NOT DISTINCT FROM 'Kit de freins arrière à tambour : mâchoires, cylindres de roue et accessoires selon le kit. Sélectionnez votre véhicule. Expédié sous 24-48h.'
     AND v_ligne.sg_title_draft IS NOT DISTINCT FROM 'Kit de freins arrière à tambour | AutoMecanik'
     AND v_ligne.sg_descrip_draft IS NOT DISTINCT FROM 'Kit de freins arrière à tambour : mâchoires, cylindres de roue et accessoires selon le kit. Sélectionnez votre véhicule. Expédié sous 24-48h.' THEN
    RAISE NOTICE 'mandat QL Google R1 kit_freins_arriere (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF NOT (v_ligne.sg_title IS NOT DISTINCT FROM 'Kit freins arrière : Brembo, ATE, TRW | AutoMecanik'
     AND v_ligne.sg_descrip IS NOT DISTINCT FROM NULL
     AND v_ligne.sg_title_draft IS NOT DISTINCT FROM NULL
     AND v_ligne.sg_descrip_draft IS NOT DISTINCT FROM NULL) THEN
    RAISE EXCEPTION 'mandat QL Google R1 kit_freins_arriere (aller) : textes de départ inattendus ; rien n''est écrit';
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_title = 'Kit de freins arrière à tambour | AutoMecanik',
    sg_descrip = 'Kit de freins arrière à tambour : mâchoires, cylindres de roue et accessoires selon le kit. Sélectionnez votre véhicule. Expédié sous 24-48h.',
    sg_title_draft = 'Kit de freins arrière à tambour | AutoMecanik',
    sg_descrip_draft = 'Kit de freins arrière à tambour : mâchoires, cylindres de roue et accessoires selon le kit. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = 'seo-gamme-3859' AND g.sg_pg_id = '3859';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QL Google R1 kit_freins_arriere (aller) : % ligne(s) écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents. Les autres colonnes n'ont pas bougé.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-3859' AND g.sg_pg_id = '3859'
     AND g.sg_title IS NOT DISTINCT FROM 'Kit de freins arrière à tambour | AutoMecanik'
     AND g.sg_descrip IS NOT DISTINCT FROM 'Kit de freins arrière à tambour : mâchoires, cylindres de roue et accessoires selon le kit. Sélectionnez votre véhicule. Expédié sous 24-48h.'
     AND g.sg_title_draft IS NOT DISTINCT FROM 'Kit de freins arrière à tambour | AutoMecanik'
     AND g.sg_descrip_draft IS NOT DISTINCT FROM 'Kit de freins arrière à tambour : mâchoires, cylindres de roue et accessoires selon le kit. Sélectionnez votre véhicule. Expédié sous 24-48h.'
     AND to_jsonb(g) - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' = to_jsonb(v_ligne) - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') THEN
    RAISE EXCEPTION 'mandat QL Google R1 kit_freins_arriere (aller) : texte relu différent, ou autre colonne changée';
  END IF;
END
$ql_google_r1_aller$;
