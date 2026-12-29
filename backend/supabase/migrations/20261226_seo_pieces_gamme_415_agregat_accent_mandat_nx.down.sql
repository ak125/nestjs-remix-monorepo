-- =============================================================================
-- Retour arrière : 20261226_seo_pieces_gamme_415_agregat_accent_mandat_nx.sql
--             À la main, jamais automatique. Remet « Agregat de freinage » dans les deux colonnes.
-- =============================================================================

DO $nx_415_retour$
DECLARE
  c_avant  constant text := 'Agrégat de freinage';
  c_apres  constant text := 'Agregat de freinage';
  v_nom    text;
  v_meta   text;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  SELECT g.pg_name, g.pg_name_meta, to_jsonb(g) - 'pg_name' - 'pg_name_meta' INTO v_nom, v_meta, v_reste
    FROM public.pieces_gamme g WHERE g.pg_id = 415 FOR UPDATE;

  IF v_nom = c_apres AND v_meta = c_apres THEN
    RAISE NOTICE 'mandat NX gamme 415 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_nom IS DISTINCT FROM c_avant OR v_meta IS DISTINCT FROM c_avant THEN
    RAISE EXCEPTION 'mandat NX gamme 415 (retour) : nom (%) ou nom Google (%) inattendu ; rien n''est écrit', v_nom, v_meta;
  END IF;

  UPDATE public.pieces_gamme g
     SET pg_name = c_apres, pg_name_meta = c_apres
   WHERE g.pg_id = 415 AND g.pg_name = c_avant AND g.pg_name_meta = c_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat NX gamme 415 (retour) : % ligne(s) écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : les deux noms écrits, toutes les autres colonnes identiques (alias, adresse, images, etc.).
  IF NOT EXISTS (SELECT 1 FROM public.pieces_gamme g WHERE g.pg_id = 415 AND g.pg_name = c_apres AND g.pg_name_meta = c_apres)
     OR v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'pg_name' - 'pg_name_meta' FROM public.pieces_gamme g WHERE g.pg_id = 415) THEN
    RAISE EXCEPTION 'mandat NX gamme 415 (retour) : nom relu différent ou autre colonne changée';
  END IF;
END
$nx_415_retour$;
