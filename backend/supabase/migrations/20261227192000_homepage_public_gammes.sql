-- Accueil uniquement. Après 20261226215500 et avant le changement des clés de cache.
-- Retour manuel via 20261227192000_homepage_public_gammes.down.sql.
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
  WHERE pg.pg_display = '1' AND pg.pg_level IN ('1', '2');
$$;

REVOKE ALL ON FUNCTION public.get_homepage_family_gammes(integer) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_homepage_family_gammes(integer) TO anon, service_role;

-- Les deux parcours utilisent la même liste. Matérialiser une fois par famille
-- pour compter les liens sans rappeler la fonction.
CREATE OR REPLACE FUNCTION public.get_homepage_families()
RETURNS jsonb
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
  WITH visible AS MATERIALIZED (
    SELECT f.mf_id, f.mf_name, f.mf_pic, f.mf_description,
           CASE WHEN f.mf_sort::text ~ '^[0-9]+([.][0-9]+)?$'
                THEN f.mf_sort::numeric ELSE 0 END AS f_sort,
           public.get_homepage_family_gammes(f.mf_id::integer) AS gammes
    FROM public.catalog_family f
    WHERE f.mf_display = '1'
  )
  SELECT jsonb_build_object(
    'success', true,
    'catalog', jsonb_build_object(
      'families', COALESCE(jsonb_agg(jsonb_build_object(
        'mf_id', mf_id, 'mf_name', mf_name, 'mf_pic', mf_pic,
        'mf_description', mf_description, 'gammes', gammes,
        'gammes_count', jsonb_array_length(gammes)
      ) ORDER BY f_sort, mf_id::text), '[]'::jsonb)
    )
  )
  FROM visible;
$$;
