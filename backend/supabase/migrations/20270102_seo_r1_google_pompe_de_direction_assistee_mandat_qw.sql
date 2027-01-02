-- =============================================================================
-- Migration : titre et description Google de la page gamme R1 de la pompe de direction assistée (mandat QW)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme, gamme 12, 1 ligne : sg_title_draft et sg_descrip_draft.
--               Aucun DDL, aucun DELETE. Texte, grand titre et adresse de page inchangés.
-- =============================================================================
-- ACCORD : ne passe qu'avec l'accord de Marwane. Un refus retire ce seul commit.
-- POURQUOI : le titre en base contient « prix », que le code refuse ; la page sert alors un titre
--    calculé. La description en base cite des marques, ce que la page ne fait plus.
-- ORDRE : seule, avant ou après les autres migrations du mandat.
-- GARDE : les deux textes de départ, mot pour mot. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r1_google_pompe_de_direction_assistee_mandat_qw.down.sql, à la main.

DO $qw_r1_google_aller$
DECLARE
  v_titre_avant  constant text := 'Pompe de direction assistée : prix, marques | AutoMecanik';
  v_desc_avant   constant text := 'Pompe de direction assistée. TRW, Bosch, Febi. Sélectionnez votre véhicule. Expédié sous 24-48h.';
  v_titre_apres  constant text := 'Pompe de direction assistée compatible | AutoMecanik';
  v_desc_apres   constant text := 'Pompe de direction assistée, à courroie ou électrohydraulique : sélectionnez votre véhicule, puis vérifiez la référence et la poulie. Expédié sous 24-48h.';
  v_titre text;
  v_desc  text;
  v_reste jsonb;
  v_rows  integer;
BEGIN
  SELECT g.sg_title_draft, g.sg_descrip_draft, to_jsonb(g) - 'sg_title_draft' - 'sg_descrip_draft' INTO v_titre, v_desc, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '8' AND g.sg_pg_id = '12' FOR UPDATE;

  IF v_titre IS NOT DISTINCT FROM v_titre_apres AND v_desc IS NOT DISTINCT FROM v_desc_apres THEN
    RAISE NOTICE 'mandat QW pompe_direction R1 Google (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_titre IS DISTINCT FROM v_titre_avant OR v_desc IS DISTINCT FROM v_desc_avant THEN
    RAISE EXCEPTION 'mandat QW pompe_direction R1 Google (aller) : titre (%) ou description (%) inattendu ; rien n''est écrit', v_titre, v_desc;
  END IF;

  UPDATE public.__seo_gamme g SET sg_title_draft = v_titre_apres, sg_descrip_draft = v_desc_apres
   WHERE g.sg_id = '8' AND g.sg_pg_id = '12';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QW pompe_direction R1 Google (aller) : % ligne(s) écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '8' AND g.sg_title_draft = v_titre_apres AND g.sg_descrip_draft = v_desc_apres) THEN
    RAISE EXCEPTION 'mandat QW pompe_direction R1 Google (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '8') THEN
    RAISE EXCEPTION 'mandat QW pompe_direction R1 Google (aller) : une autre colonne a changé';
  END IF;
END
$qw_r1_google_aller$;
