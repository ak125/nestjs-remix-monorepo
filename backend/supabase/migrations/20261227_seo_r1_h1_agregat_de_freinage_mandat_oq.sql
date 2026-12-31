-- =============================================================================
-- Migration : grand titre (H1) de la page gamme R1 de l'agrégat de freinage (bloc ABS) (mandat OQ)
-- Date      : 2026-12-30
-- Scope     : public.__seo_r1_gamme_slots, gamme 415, 1 ligne : r1s_h1_override.
--               Aucun DDL, aucun DELETE. Adresse de page, titre et description Google inchangés.
-- =============================================================================
-- ACCORD : le H1 ne change qu'avec l'accord de Marwane. Un refus retire ce seul commit.
-- POURQUOI : le guide affiche « Bloc ABS – groupe hydraulique antiblocage » : ni le nom du catalogue, ni la compatibilité.
--    Même forme que l'étrier, les mâchoires, le cylindre et le capteur ABS.
-- ORDRE : passe avant ou après 20261227_seo_r1_agregat_de_freinage_texte_corrige_mandat_oq.
-- DÉCLENCHEUR : à chaque écriture, la table remet les accents de neuf autres champs. C'est accepté ;
--    tout autre changement arrête la migration.
-- GARDE : titre d'origine : écrit ; déjà corrigé : rien à faire ; tout autre titre : arrêt.
-- RETOUR : 20261227_seo_r1_h1_agregat_de_freinage_mandat_oq.down.sql, à la main.

DO $oq_h1_agregat_de_freinage_aller$
DECLARE
  v_de    constant text := 'Bloc ABS – groupe hydraulique antiblocage';
  v_vers  constant text := 'Bloc ABS (agrégat de freinage) compatible avec votre véhicule';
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
    FROM public.__seo_r1_gamme_slots g WHERE g.r1s_pg_id = '415' FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'mandat OQ h1_agregat_de_freinage (aller) : ligne 415 absente ; rien n''est écrit';
  END IF;

  IF v_lu IS NOT DISTINCT FROM v_vers THEN
    RAISE NOTICE 'mandat OQ h1_agregat_de_freinage (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_lu IS DISTINCT FROM v_de THEN
    RAISE EXCEPTION 'mandat OQ h1_agregat_de_freinage (aller) : grand titre différent du texte attendu ; rien n''est écrit';
  END IF;

  UPDATE public.__seo_r1_gamme_slots g SET r1s_h1_override = v_vers
   WHERE g.r1s_pg_id = '415' AND g.r1s_h1_override IS NOT DISTINCT FROM v_de;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OQ h1_agregat_de_freinage (aller) : % ligne(s) écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  PERFORM 1 FROM public.__seo_r1_gamme_slots g WHERE g.r1s_pg_id = '415' AND g.r1s_h1_override IS NOT DISTINCT FROM v_vers;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'mandat OQ h1_agregat_de_freinage (aller) : titre relu non conforme';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'r1s_h1_override' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots g WHERE g.r1s_pg_id = '415') THEN
    RAISE EXCEPTION 'mandat OQ h1_agregat_de_freinage (aller) : une autre colonne a changé';
  END IF;
END
$oq_h1_agregat_de_freinage_aller$;