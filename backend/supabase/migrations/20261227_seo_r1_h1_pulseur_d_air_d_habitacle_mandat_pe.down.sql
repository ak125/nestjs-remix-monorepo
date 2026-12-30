-- =============================================================================
-- Retour arrière : 20261227_seo_r1_h1_pulseur_d_air_d_habitacle_mandat_pe.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte servi avant ce mandat, mêmes gardes que l'aller.
-- =============================================================================

DO $pe_h1_retour$
DECLARE
  c_avant constant text := '50a55e4fc4ecf9d17d2ae5bef93c603a';
  c_apres constant text := '49d08b74e056ff348911d4f19a54ca9a';
  v_texte text;
  v_rows  integer;
  v_reste jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_h1, chr(2))), to_jsonb(g) - 'sg_h1' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-2669' AND g.sg_pg_id = '2669' FOR UPDATE;

  IF v_texte = c_apres THEN
    RAISE NOTICE 'mandat PE pulseur_air H1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS DISTINCT FROM c_avant THEN
    RAISE EXCEPTION 'mandat PE pulseur_air H1 (retour) : texte (%) inattendu ; rien n''est écrit', v_texte;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_h1 = 'Pulseur d''air d''habitacle — trouvez la référence compatible'
   WHERE g.sg_id = 'seo-gamme-2669' AND g.sg_pg_id = '2669';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PE pulseur_air H1 (retour) : % ligne(s) écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-2669' AND g.sg_pg_id = '2669' AND md5(coalesce(g.sg_h1, chr(2))) = c_apres) THEN
    RAISE EXCEPTION 'mandat PE pulseur_air H1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_h1' FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-2669' AND g.sg_pg_id = '2669') THEN
    RAISE EXCEPTION 'mandat PE pulseur_air H1 (retour) : une autre colonne a changé';
  END IF;
END
$pe_h1_retour$;
