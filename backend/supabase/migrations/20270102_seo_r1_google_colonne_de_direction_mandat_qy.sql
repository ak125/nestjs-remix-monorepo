-- =============================================================================
-- Migration : titre et description Google de la page gamme R1 de la colonne de direction (mandat QY)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme, gamme 1211, 1 ligne : sg_title_draft et sg_descrip_draft.
--               Aucun DDL, aucun DELETE. Texte, grand titre et adresse de page inchangés.
-- =============================================================================
-- ACCORD : ne passe qu'avec l'accord de Marwane. Un refus retire ce seul commit.
-- POURQUOI : aucun titre ni description choisis en base (NULL) ; la page sert alors des textes
--    calculés, qui peuvent citer des marques et des nombres.
-- ORDRE : seule, avant ou après les autres migrations du mandat.
-- GARDE : les deux textes de départ, mot pour mot. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r1_google_colonne_de_direction_mandat_qy.down.sql, à la main.

DO $qy_r1_google_aller$
DECLARE
  v_titre_avant  constant text := NULL;
  v_desc_avant   constant text := NULL;
  v_titre_apres  constant text := 'Colonne de direction compatible par véhicule | AutoMecanik';
  v_desc_apres   constant text := 'Colonne de direction. Sélectionnez votre véhicule. Expédié sous 24-48h.';
  v_titre text;
  v_desc  text;
  v_reste jsonb;
  v_rows  integer;
BEGIN
  SELECT g.sg_title_draft, g.sg_descrip_draft, to_jsonb(g) - 'sg_title_draft' - 'sg_descrip_draft' INTO v_titre, v_desc, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '95' AND g.sg_pg_id = '1211' FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'mandat QY colonne_direction R1 Google (aller) : ligne absente ; rien n''est écrit';
  END IF;

  IF v_titre IS NOT DISTINCT FROM v_titre_apres AND v_desc IS NOT DISTINCT FROM v_desc_apres THEN
    RAISE NOTICE 'mandat QY colonne_direction R1 Google (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_titre IS DISTINCT FROM v_titre_avant OR v_desc IS DISTINCT FROM v_desc_avant THEN
    RAISE EXCEPTION 'mandat QY colonne_direction R1 Google (aller) : titre (%) ou description (%) inattendu ; rien n''est écrit', v_titre, v_desc;
  END IF;

  UPDATE public.__seo_gamme g SET sg_title_draft = v_titre_apres, sg_descrip_draft = v_desc_apres
   WHERE g.sg_id = '95' AND g.sg_pg_id = '1211';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QY colonne_direction R1 Google (aller) : % ligne(s) écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '95' AND g.sg_title_draft IS NOT DISTINCT FROM v_titre_apres AND g.sg_descrip_draft IS NOT DISTINCT FROM v_desc_apres) THEN
    RAISE EXCEPTION 'mandat QY colonne_direction R1 Google (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '95') THEN
    RAISE EXCEPTION 'mandat QY colonne_direction R1 Google (aller) : une autre colonne a changé';
  END IF;
END
$qy_r1_google_aller$;
