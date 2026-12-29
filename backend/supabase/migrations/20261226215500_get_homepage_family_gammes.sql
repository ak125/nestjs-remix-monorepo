-- KO #2498. Complément public de la seule famille demandée sur l'accueil.
-- READ_ONLY emploie anon sans lecture directe des tables. Aucun droit sur les tables.
-- Même appartenance que get_homepage_families, avec le filtre du catalogue public.
-- Appliquer par le circuit manuel avant de vérifier la récupération hors cache.
SET lock_timeout = '5s';
SET statement_timeout = '30s';

CREATE FUNCTION public.get_homepage_family_gammes(p_family_id integer)
RETURNS jsonb
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
  SELECT COALESCE(jsonb_agg(
    jsonb_build_object('pg_id', pg.pg_id, 'pg_name', pg.pg_name,
                       'pg_alias', pg.pg_alias, 'pg_img', pg.pg_img)
    ORDER BY links.position_sort, pg.pg_id
  ), '[]'::jsonb)
  FROM (
    SELECT cg.mc_pg_id::text AS id,
           min(CASE WHEN cg.mc_sort::text ~ '^[0-9]+([.][0-9]+)?$'
                    THEN cg.mc_sort::numeric ELSE 0 END) AS position_sort
    FROM public.catalog_family f
    JOIN public.catalog_gamme cg ON cg.mc_mf_prime::text = f.mf_id::text
    WHERE p_family_id > 0 AND f.mf_id::text = p_family_id::text
      AND f.mf_display = '1'
    GROUP BY cg.mc_pg_id::text
  ) AS links
  JOIN public.pieces_gamme pg ON pg.pg_id::text = links.id
  WHERE pg.pg_display = '1' AND pg.pg_level = '1';
$$;

REVOKE ALL ON FUNCTION public.get_homepage_family_gammes(integer) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_homepage_family_gammes(integer) TO anon, service_role;
