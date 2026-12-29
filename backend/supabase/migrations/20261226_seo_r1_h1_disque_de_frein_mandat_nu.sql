-- =============================================================================
-- Migration : grand titre (H1) de la page gamme R1 du disque de frein (mandat NU, complément NV-1)
-- Date      : 2026-12-25
-- Scope     : public.__seo_r1_gamme_slots, gamme 82, 1 ligne : r1s_h1_override.
--               Aucun DDL, aucun DELETE. Adresse de page, titre et description Google inchangés.
-- =============================================================================
-- ACCORD : le H1 ne change qu'avec l'accord de Marwane. Un refus retire ce seul commit.
-- POURQUOI : le titre cite quatre marques. Même forme que le filtre à huile.
-- ORDRE : passe avant ou après 20261226_seo_r1_guide_affiche_mandat_nu.
-- EFFET DU DÉCLENCHEUR : si elle passe la première, le sous-titre d'origine (« qualité ») et deux
--    champs non affichés (r1s_arg1_content, r1s_arg2_content) reçoivent leurs accents.
-- GARDE : titre d'origine : écrit ; déjà corrigé : rien à faire ; tout autre titre : arrêt.
-- RETOUR : 20261226_seo_r1_h1_disque_de_frein_mandat_nu.down.sql, à la main.

DO $nu_h1_disque_aller$
DECLARE
  v_de    constant text := 'Disques de frein — Brembo, ATE, Bosch, TRW | Sélection par véhicule';
  v_vers  constant text := 'Disque de frein compatible avec votre véhicule';
  v_lu    text;
  v_reste jsonb;
  v_rows  integer;
BEGIN
  -- Autres colonnes : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT g.r1s_h1_override, to_jsonb(g) - 'r1s_h1_override' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_hero_subtitle', public.restore_french_accents(g.r1s_hero_subtitle),
           'r1s_arg1_content', public.restore_french_accents(g.r1s_arg1_content),
           'r1s_arg2_content', public.restore_french_accents(g.r1s_arg2_content))
    INTO v_lu, v_reste
    FROM public.__seo_r1_gamme_slots g WHERE g.r1s_pg_id = '82' FOR UPDATE;

  IF v_lu = v_vers THEN
    RAISE NOTICE 'mandat NU h1_disque (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_lu IS DISTINCT FROM v_de THEN
    RAISE EXCEPTION 'mandat NU h1_disque (aller) : grand titre différent du texte attendu ; rien n''est écrit';
  END IF;

  UPDATE public.__seo_r1_gamme_slots g SET r1s_h1_override = v_vers
   WHERE g.r1s_pg_id = '82' AND g.r1s_h1_override = v_de;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat NU h1_disque (aller) : % ligne(s) écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  PERFORM 1 FROM public.__seo_r1_gamme_slots g WHERE g.r1s_pg_id = '82' AND g.r1s_h1_override = v_vers;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'mandat NU h1_disque (aller) : titre relu non conforme';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'r1s_h1_override' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots g WHERE g.r1s_pg_id = '82') THEN
    RAISE EXCEPTION 'mandat NU h1_disque (aller) : une autre colonne a changé';
  END IF;
END
$nu_h1_disque_aller$;
