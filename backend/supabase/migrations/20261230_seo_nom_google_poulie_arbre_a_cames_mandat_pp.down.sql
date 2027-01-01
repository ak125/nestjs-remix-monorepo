-- =============================================================================
-- Retour arrière : 20261230_seo_nom_google_poulie_arbre_a_cames_mandat_pp.sql
--             À la main, jamais automatique. Remet « Poulie d'arbre à came » dans pg_name_meta de la gamme 1067.
-- =============================================================================

DO $pp_1067_retour$
DECLARE
  c_avant  constant text := 'Poulie d''arbre à cames';
  c_apres  constant text := 'Poulie d''arbre à came';
  v_nom    text;
  v_alias  text;
  v_meta   text;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  SELECT g.pg_name, g.pg_alias, g.pg_name_meta, to_jsonb(g) - 'pg_name_meta' INTO v_nom, v_alias, v_meta, v_reste
    FROM public.pieces_gamme g WHERE g.pg_id = 1067 FOR UPDATE;

  IF v_alias IS DISTINCT FROM 'poulie-d-arbre-a-came' THEN
    RAISE EXCEPTION 'mandat PP gamme 1067 (retour) : la gamme 1067 n''est pas la poulie d''arbre à cames (%) ; rien n''est écrit', v_alias;
  END IF;
  IF v_meta = c_apres THEN
    RAISE NOTICE 'mandat PP gamme 1067 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_meta IS DISTINCT FROM c_avant OR v_nom IS DISTINCT FROM 'Poulie d''arbre à came' THEN
    RAISE EXCEPTION 'mandat PP gamme 1067 (retour) : nom (%) ou nom Google (%) inattendu ; rien n''est écrit', v_nom, v_meta;
  END IF;

  UPDATE public.pieces_gamme g SET pg_name_meta = c_apres
   WHERE g.pg_id = 1067 AND g.pg_name_meta = c_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PP gamme 1067 (retour) : % ligne(s) écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : le nom Google écrit, toutes les autres colonnes identiques (nom, alias, adresse, images, etc.).
  IF NOT EXISTS (SELECT 1 FROM public.pieces_gamme g WHERE g.pg_id = 1067 AND g.pg_name_meta = c_apres)
     OR v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'pg_name_meta' FROM public.pieces_gamme g WHERE g.pg_id = 1067) THEN
    RAISE EXCEPTION 'mandat PP gamme 1067 (retour) : nom relu différent ou autre colonne changée';
  END IF;
END
$pp_1067_retour$;
