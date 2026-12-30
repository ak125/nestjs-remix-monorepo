-- =============================================================================
-- Migration : pulseur d'air d'habitacle (gamme 2669), grand titre de la page gamme R1 (mandat PE)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 2669, 1 ligne : sg_h1. Aucun DDL, aucun DELETE.
-- =============================================================================
-- POURQUOI : même forme de grand titre que les gammes déjà livrées, avec « compatible » et sans promesse.
-- ORDRE : seule, avant ou après la R1 et la R3. Se retire seule.
-- GARDE : md5 du texte de départ. Déjà corrigé : rien à faire. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_h1_pulseur_d_air_d_habitacle_mandat_pe.down.sql, à la main.
-- =============================================================================

DO $pe_h1_aller$
DECLARE
  c_avant constant text := '49d08b74e056ff348911d4f19a54ca9a';
  c_apres constant text := '50a55e4fc4ecf9d17d2ae5bef93c603a';
  v_texte text;
  v_rows  integer;
  v_reste jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_h1, chr(2))), to_jsonb(g) - 'sg_h1' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-2669' AND g.sg_pg_id = '2669' FOR UPDATE;

  IF v_texte = c_apres THEN
    RAISE NOTICE 'mandat PE pulseur_air H1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS DISTINCT FROM c_avant THEN
    RAISE EXCEPTION 'mandat PE pulseur_air H1 (aller) : texte (%) inattendu ; rien n''est écrit', v_texte;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_h1 = 'Pulseur d''air d''habitacle compatible avec votre véhicule'
   WHERE g.sg_id = 'seo-gamme-2669' AND g.sg_pg_id = '2669';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PE pulseur_air H1 (aller) : % ligne(s) écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-2669' AND g.sg_pg_id = '2669' AND md5(coalesce(g.sg_h1, chr(2))) = c_apres) THEN
    RAISE EXCEPTION 'mandat PE pulseur_air H1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_h1' FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-2669' AND g.sg_pg_id = '2669') THEN
    RAISE EXCEPTION 'mandat PE pulseur_air H1 (aller) : une autre colonne a changé';
  END IF;
END
$pe_h1_aller$;
