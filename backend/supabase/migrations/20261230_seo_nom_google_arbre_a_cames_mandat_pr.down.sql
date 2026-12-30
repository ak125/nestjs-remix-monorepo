-- =============================================================================
-- Retour arrière : 20261230_seo_nom_google_arbre_a_cames_mandat_pr.sql
--             À la main, jamais automatique. Remet « Arbre à came » dans pg_name_meta de la gamme 566.
-- =============================================================================

DO $pr_566_retour$
DECLARE
  c_avant  constant text := 'Arbre à cames';
  c_apres  constant text := 'Arbre à came';
  v_nom    text;
  v_alias  text;
  v_meta   text;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  SELECT g.pg_name, g.pg_alias, g.pg_name_meta, to_jsonb(g) - 'pg_name_meta' INTO v_nom, v_alias, v_meta, v_reste
    FROM public.pieces_gamme g WHERE g.pg_id = 566 FOR UPDATE;

  IF v_alias IS DISTINCT FROM 'arbre-a-came' THEN
    RAISE EXCEPTION 'mandat PR gamme 566 (retour) : la gamme 566 n''est pas l''arbre à cames (%) ; rien n''est écrit', v_alias;
  END IF;
  IF v_meta = c_apres THEN
    RAISE NOTICE 'mandat PR gamme 566 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_meta IS DISTINCT FROM c_avant OR v_nom IS DISTINCT FROM 'Arbre à came' THEN
    RAISE EXCEPTION 'mandat PR gamme 566 (retour) : nom (%) ou nom Google (%) inattendu ; rien n''est écrit', v_nom, v_meta;
  END IF;

  UPDATE public.pieces_gamme g SET pg_name_meta = c_apres
   WHERE g.pg_id = 566 AND g.pg_name_meta = c_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PR gamme 566 (retour) : % ligne(s) écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : le nom Google écrit, toutes les autres colonnes identiques (nom, alias, adresse, images, etc.).
  IF NOT EXISTS (SELECT 1 FROM public.pieces_gamme g WHERE g.pg_id = 566 AND g.pg_name_meta = c_apres)
     OR v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'pg_name_meta' FROM public.pieces_gamme g WHERE g.pg_id = 566) THEN
    RAISE EXCEPTION 'mandat PR gamme 566 (retour) : nom relu différent ou autre colonne changée';
  END IF;
END
$pr_566_retour$;
