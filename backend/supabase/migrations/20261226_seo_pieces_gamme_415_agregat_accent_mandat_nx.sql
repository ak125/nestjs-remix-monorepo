-- =============================================================================
-- Migration : accent du nom de la gamme 415, « Agrégat de freinage » (mandat NX, complément NX-1)
-- Date      : 2026-12-25
-- Scope     : public.pieces_gamme, pg_id 415, 1 ligne : pg_name, pg_name_meta. Aucun DDL, aucun DELETE.
--              Alias, pg_name_url, images et adresse de la page inchangés.
-- =============================================================================
-- POURQUOI : « Agregat » sans accent s'affiche sur le site et dans le titre Google de la page.
-- COMPARAISONS : lecture en base du 25 déc. 2026 par le lanceur du mandat : aucun piece_fil_name
--    des pièces de la 415 ne commence par ce nom, aucune ligne de __seo_keywords ne le porte.
-- GARDE : les deux anciennes valeurs. Déjà fait : rien. Autre valeur : erreur, rien n'est écrit.
-- RETOUR : 20261226_seo_pieces_gamme_415_agregat_accent_mandat_nx.down.sql, à la main.
-- =============================================================================

DO $nx_415_aller$
DECLARE
  c_avant  constant text := 'Agregat de freinage';
  c_apres  constant text := 'Agrégat de freinage';
  v_nom    text;
  v_meta   text;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  SELECT g.pg_name, g.pg_name_meta, to_jsonb(g) - 'pg_name' - 'pg_name_meta' INTO v_nom, v_meta, v_reste
    FROM public.pieces_gamme g WHERE g.pg_id = 415 FOR UPDATE;

  IF v_nom = c_apres AND v_meta = c_apres THEN
    RAISE NOTICE 'mandat NX gamme 415 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_nom IS DISTINCT FROM c_avant OR v_meta IS DISTINCT FROM c_avant THEN
    RAISE EXCEPTION 'mandat NX gamme 415 (aller) : nom (%) ou nom Google (%) inattendu ; rien n''est écrit', v_nom, v_meta;
  END IF;

  UPDATE public.pieces_gamme g
     SET pg_name = c_apres, pg_name_meta = c_apres
   WHERE g.pg_id = 415 AND g.pg_name = c_avant AND g.pg_name_meta = c_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat NX gamme 415 (aller) : % ligne(s) écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : les deux noms écrits, toutes les autres colonnes identiques (alias, adresse, images, etc.).
  IF NOT EXISTS (SELECT 1 FROM public.pieces_gamme g WHERE g.pg_id = 415 AND g.pg_name = c_apres AND g.pg_name_meta = c_apres)
     OR v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'pg_name' - 'pg_name_meta' FROM public.pieces_gamme g WHERE g.pg_id = 415) THEN
    RAISE EXCEPTION 'mandat NX gamme 415 (aller) : nom relu différent ou autre colonne changée';
  END IF;
END
$nx_415_aller$;
