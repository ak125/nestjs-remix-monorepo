-- Retour aux listes antérieures et au complément de niveau 1 de 20261226215500.
SET lock_timeout = '5s';
SET statement_timeout = '30s';

CREATE OR REPLACE FUNCTION public.get_homepage_family_gammes(p_family_id integer)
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

CREATE OR REPLACE FUNCTION public.get_homepage_families()
RETURNS jsonb
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
  SELECT jsonb_build_object(
    'success', true,
    'catalog', jsonb_build_object(
      'families', COALESCE(jsonb_agg(f_obj ORDER BY f_sort, f_id), '[]'::jsonb)
    )
  )
  FROM (
    SELECT
      CASE WHEN f.mf_sort ~ '^[0-9]+(\.[0-9]+)?$' THEN f.mf_sort::numeric ELSE 0 END AS f_sort,
      f.mf_id::text AS f_id,
      jsonb_build_object(
        'mf_id', f.mf_id,
        'mf_name', f.mf_name,
        'mf_pic', f.mf_pic,
        'mf_description', f.mf_description,
        'gammes', COALESCE(gg.gammes, '[]'::jsonb),
        'gammes_count', COALESCE(gg.cnt, 0)
      ) AS f_obj
    FROM public.catalog_family f
    LEFT JOIN LATERAL (
      SELECT
        jsonb_agg(
          jsonb_build_object('pg_id', pg.pg_id, 'pg_name', pg.pg_name, 'pg_alias', pg.pg_alias, 'pg_img', pg.pg_img)
          ORDER BY CASE WHEN cg.mc_sort ~ '^[0-9]+(\.[0-9]+)?$' THEN cg.mc_sort::numeric ELSE 0 END
        ) AS gammes,
        count(*) AS cnt
      FROM public.catalog_gamme cg
      JOIN public.pieces_gamme pg ON pg.pg_id::text = cg.mc_pg_id::text
      WHERE cg.mc_mf_prime::text = f.mf_id::text
    ) gg ON true
    WHERE f.mf_display = '1'
  ) sub;
$$;
