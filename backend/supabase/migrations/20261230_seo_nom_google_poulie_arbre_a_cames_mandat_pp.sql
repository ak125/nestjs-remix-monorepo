-- =============================================================================
-- Migration : nom Google de la gamme 1067, « Poulie d'arbre à cames » (mandat PP)
-- Date      : 2026-12-30
-- Scope     : public.pieces_gamme, pg_id 1067, 1 ligne : pg_name_meta. Aucun DDL, aucun DELETE.
--               pg_name, pg_alias, pg_name_url, images et adresse de la page inchangés.
-- =============================================================================
-- POURQUOI : le titre Google servi, « Poulie d'arbre à came | … », est fabriqué avec ce nom. Le mot juste est « arbre à cames ».
-- LECTEURS : le code de main affiche ce nom (titre, description, texte des images), il ne le compare
--    jamais par égalité et n'en tire aucune adresse. Liste dans le rapport du mandat PR.
-- GARDE : ancienne valeur, nom et alias. Déjà fait : rien. Autre valeur : erreur, rien n'est écrit.
-- RETOUR : 20261230_seo_nom_google_poulie_arbre_a_cames_mandat_pp.down.sql, à la main.
-- =============================================================================

DO $pp_1067_aller$
DECLARE
  c_avant  constant text := 'Poulie d''arbre à came';
  c_apres  constant text := 'Poulie d''arbre à cames';
  v_nom    text;
  v_alias  text;
  v_meta   text;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  SELECT g.pg_name, g.pg_alias, g.pg_name_meta, to_jsonb(g) - 'pg_name_meta' INTO v_nom, v_alias, v_meta, v_reste
    FROM public.pieces_gamme g WHERE g.pg_id = 1067 FOR UPDATE;

  IF v_alias IS DISTINCT FROM 'poulie-d-arbre-a-came' THEN
    RAISE EXCEPTION 'mandat PP gamme 1067 (aller) : la gamme 1067 n''est pas la poulie d''arbre à cames (%) ; rien n''est écrit', v_alias;
  END IF;
  IF v_meta = c_apres THEN
    RAISE NOTICE 'mandat PP gamme 1067 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_meta IS DISTINCT FROM c_avant OR v_nom IS DISTINCT FROM 'Poulie d''arbre à came' THEN
    RAISE EXCEPTION 'mandat PP gamme 1067 (aller) : nom (%) ou nom Google (%) inattendu ; rien n''est écrit', v_nom, v_meta;
  END IF;

  UPDATE public.pieces_gamme g SET pg_name_meta = c_apres
   WHERE g.pg_id = 1067 AND g.pg_name_meta = c_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PP gamme 1067 (aller) : % ligne(s) écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : le nom Google écrit, toutes les autres colonnes identiques (nom, alias, adresse, images, etc.).
  IF NOT EXISTS (SELECT 1 FROM public.pieces_gamme g WHERE g.pg_id = 1067 AND g.pg_name_meta = c_apres)
     OR v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'pg_name_meta' FROM public.pieces_gamme g WHERE g.pg_id = 1067) THEN
    RAISE EXCEPTION 'mandat PP gamme 1067 (aller) : nom relu différent ou autre colonne changée';
  END IF;
END
$pp_1067_aller$;
