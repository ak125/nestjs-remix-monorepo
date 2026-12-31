-- Retour arrière du mandat PO, grand titre du galet enrouleur de courroie de distribution (313) : remet le titre d'origine.
-- Les accents remis par le déclencheur dans les autres champs restent. À passer à la main seulement.
-- S'arrête sans rien écrire si le titre a changé depuis.

DO $po_h1_galet_enrouleur_distribution_retour$
DECLARE
  v_de    constant text := 'Galet enrouleur de distribution compatible avec votre véhicule';
  v_vers  constant text := NULL;
  v_lu    text;
  v_reste jsonb;
  v_rows  integer;
BEGIN
  -- Autres colonnes : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT g.r1s_h1_override, to_jsonb(g) - 'r1s_h1_override' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_micro_seo_block', public.restore_french_accents(g.r1s_micro_seo_block),
           'r1s_hero_subtitle', public.restore_french_accents(g.r1s_hero_subtitle),
           'r1s_compatibilities_intro', public.restore_french_accents(g.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(g.r1s_equipementiers_line),
           'r1s_family_cross_sell_intro', public.restore_french_accents(g.r1s_family_cross_sell_intro),
           'r1s_arg1_content', public.restore_french_accents(g.r1s_arg1_content),
           'r1s_arg2_content', public.restore_french_accents(g.r1s_arg2_content),
           'r1s_arg3_content', public.restore_french_accents(g.r1s_arg3_content),
           'r1s_arg4_content', public.restore_french_accents(g.r1s_arg4_content))
    INTO v_lu, v_reste
    FROM public.__seo_r1_gamme_slots g WHERE g.r1s_pg_id = '313' FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'mandat PO h1_galet_enrouleur_distribution (retour) : ligne 313 absente ; rien n''est écrit';
  END IF;

  IF v_lu IS NOT DISTINCT FROM v_vers THEN
    RAISE NOTICE 'mandat PO h1_galet_enrouleur_distribution (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_lu IS DISTINCT FROM v_de THEN
    RAISE EXCEPTION 'mandat PO h1_galet_enrouleur_distribution (retour) : grand titre différent du texte attendu ; rien n''est écrit';
  END IF;

  UPDATE public.__seo_r1_gamme_slots g SET r1s_h1_override = v_vers
   WHERE g.r1s_pg_id = '313' AND g.r1s_h1_override IS NOT DISTINCT FROM v_de;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PO h1_galet_enrouleur_distribution (retour) : % ligne(s) écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  PERFORM 1 FROM public.__seo_r1_gamme_slots g WHERE g.r1s_pg_id = '313' AND g.r1s_h1_override IS NOT DISTINCT FROM v_vers;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'mandat PO h1_galet_enrouleur_distribution (retour) : titre relu non conforme';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'r1s_h1_override' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots g WHERE g.r1s_pg_id = '313') THEN
    RAISE EXCEPTION 'mandat PO h1_galet_enrouleur_distribution (retour) : une autre colonne a changé';
  END IF;
END
$po_h1_galet_enrouleur_distribution_retour$;