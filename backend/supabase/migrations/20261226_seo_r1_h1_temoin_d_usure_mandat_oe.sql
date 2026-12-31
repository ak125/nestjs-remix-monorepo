-- =============================================================================
-- Migration : grand titre (H1) de la page gamme R1 du témoin d'usure (mandat OE)
-- Date      : 2026-12-25
-- Scope     : public.__seo_r1_gamme_slots, gamme 407, 1 ligne : r1s_h1_override.
--               Aucun DDL, aucun DELETE. Adresse de page, titre et description Google inchangés.
-- =============================================================================
-- ACCORD : le H1 ne change qu'avec l'accord de Marwane. Un refus retire ce seul commit.
-- POURQUOI : « capteur électrique » est faux pour les témoins à languette, qui sont mécaniques ; le client
--    cherche d'abord si la pièce va sur sa voiture. Même forme que l'étrier et le disque de frein.
-- ORDRE : passe avant ou après 20261226_seo_r1_temoin_d_usure_texte_corrige_mandat_oe.
-- DÉCLENCHEUR : à chaque écriture, la table remet les accents de neuf autres champs. C'est accepté ;
--    tout autre changement arrête la migration.
-- GARDE : titre d'origine : écrit ; déjà corrigé : rien à faire ; tout autre titre : arrêt.
-- RETOUR : 20261226_seo_r1_h1_temoin_d_usure_mandat_oe.down.sql, à la main.

DO $oe_h1_temoin_aller$
DECLARE
  v_de    constant text := 'Témoin d''usure plaquettes – capteur électrique';
  v_vers  constant text := 'Témoin d''usure de frein compatible avec votre véhicule';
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
    FROM public.__seo_r1_gamme_slots g WHERE g.r1s_pg_id = '407' FOR UPDATE;

  IF v_lu = v_vers THEN
    RAISE NOTICE 'mandat OE h1_temoin (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_lu IS DISTINCT FROM v_de THEN
    RAISE EXCEPTION 'mandat OE h1_temoin (aller) : grand titre différent du texte attendu ; rien n''est écrit';
  END IF;

  UPDATE public.__seo_r1_gamme_slots g SET r1s_h1_override = v_vers
   WHERE g.r1s_pg_id = '407' AND g.r1s_h1_override = v_de;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OE h1_temoin (aller) : % ligne(s) écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  PERFORM 1 FROM public.__seo_r1_gamme_slots g WHERE g.r1s_pg_id = '407' AND g.r1s_h1_override = v_vers;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'mandat OE h1_temoin (aller) : titre relu non conforme';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'r1s_h1_override' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots g WHERE g.r1s_pg_id = '407') THEN
    RAISE EXCEPTION 'mandat OE h1_temoin (aller) : une autre colonne a changé';
  END IF;
END
$oe_h1_temoin_aller$;