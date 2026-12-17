-- Mandat JD (2026-12-13) — GA4 2027 : chaîne vide à la place de « (not set) ».
-- PROPOSÉE SEULEMENT : jamais appliquée par le mandat. Application = décision de
-- l'owner, après la revue indépendante, par le workflow « Apply Supabase
-- migrations (manual) » (only_ids = 20261213_seo_conversion_rpc_url_pages_only).
--
-- Changement, et rien d'autre : dans `rpc_seo_conversion_v1`, le CTE `traffic`
-- ne retient que les lignes de `__seo_ga4_daily` dont `page` est un chemin
-- d'URL (commence par « / »). Une dimension pagePath absente — « (not set) »
-- aujourd'hui, chaîne vide début 2027 — ou agrégée « (other) » n'est pas une
-- page : elle ne peut porter ni taux de conversion ni score d'impact. La page
-- d'accueil « / » reste une page. Signature, forme du JSON, volatilité (STABLE),
-- SECURITY INVOKER, search_path (redéclaré ici : CREATE OR REPLACE remet
-- proconfig à zéro) et droits (CREATE OR REPLACE les conserve) sont inchangés.
-- Le corps est celui servi, relevé le 2026-12-13 07:32 UTC (md5(prosrc)
-- 9ac17b0ddb5588bb14f64edd4a2cf6fc, 2 403 caractères, identique à
-- 20260518_seo_control_002_rpcs.sql), avec cette seule condition en plus.
--
-- État des données au 2026-12-13 : aucune ligne de `__seo_ga4_daily` n'a de page
-- hors « /… » (167 514 lignes, /home/deploy/mandats/JD/sql/). La migration ne
-- change donc aucun résultat aujourd'hui ; elle ferme le cas avant 2027.
--
-- C'est ici le vrai correctif : le prédicat agit avant GROUP BY, HAVING et
-- LIMIT. Le filtre du lecteur applicatif (seo-control.service.ts) n'est qu'une
-- garde défensive : il agit après LIMIT, donc une valeur absente y prendrait la
-- place d'une vraie page dans les p_limit lignes rendues.
-- `rpc_seo_control_snapshot_v1` (clé conversionGap) appelle cette fonction par
-- son nom, sans copie du corps : elle reçoit le correctif sans être modifiée
-- (définition servie relue le 2026-12-17, sql/18 ; essai éphémère D1 à D8).
--
-- Droits : fonction SECURITY INVOKER, aucun REVOKE ni GRANT ici. Les droits en
-- place (dont EXECUTE à anon et authenticated) sont conservés tels quels.
--
-- Garde : le corps en place doit être celui relevé (ou celui de ce fichier,
-- rejeu) ; sinon la transaction s'arrête sans rien écrire.
-- Retour : 20261213_seo_conversion_rpc_url_pages_only.down.sql (manuel).
-- Transaction : le runner (scripts/ci/apply-supabase-migration.py) encadre le
-- fichier de BEGIN/COMMIT ; pas de BEGIN/COMMIT ici.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '30s';

DO $garde_rpc$
DECLARE
  v_md5 text;
BEGIN
  SELECT md5(prosrc) INTO v_md5
    FROM pg_proc
   WHERE oid = 'public.rpc_seo_conversion_v1(integer,timestamp with time zone,integer)'::regprocedure;
  IF v_md5 IS DISTINCT FROM '9ac17b0ddb5588bb14f64edd4a2cf6fc' AND v_md5 IS DISTINCT FROM '47711f59eda629dd6a5f1d3d9b229c13' THEN
    RAISE EXCEPTION 'mandat JD : corps de rpc_seo_conversion_v1 inattendu (md5 %), ni le corps relevé le 2026-12-13 ni celui de ce fichier ; rien n''est écrit', v_md5;
  END IF;
END
$garde_rpc$;

CREATE OR REPLACE FUNCTION public.rpc_seo_conversion_v1(
  p_window_days INT,
  p_now TIMESTAMPTZ DEFAULT NOW(),
  p_limit INT DEFAULT 20
) RETURNS JSONB LANGUAGE sql STABLE SET search_path = public AS $$
  WITH bounds AS (
    SELECT
      (p_now::DATE - p_window_days) AS from_d,
      p_now::DATE AS to_d
  ),
  traffic AS (
    SELECT
      page,
      SUM(sessions)::BIGINT AS sessions
    FROM __seo_ga4_daily, bounds
    WHERE date >= bounds.from_d AND date < bounds.to_d
      -- Mandat JD : une valeur GA4 absente ou agrégée ((not set), '', (other)) n'est pas une page
      AND page LIKE '/%'
    GROUP BY page
    HAVING SUM(sessions) > 50
  ),
  conv AS (
    -- Aggregated per URL (one order with N lines = N rows, intentional V1)
    SELECT
      ol.orl_website_url AS page,
      COUNT(DISTINCT ol.orl_ord_id)::BIGINT AS orders_count,
      COALESCE(SUM(NULLIF(ol.orl_art_price_sell_ttc, '')::NUMERIC), 0)::FLOAT8 AS revenue
    FROM ___xtr_order_line ol
    INNER JOIN ___xtr_order o ON o.ord_id = ol.orl_ord_id
    INNER JOIN bounds ON o.ord_date::DATE >= bounds.from_d AND o.ord_date::DATE < bounds.to_d
    WHERE o.ord_is_pay = '1'
      AND ol.orl_website_url IS NOT NULL
      AND ol.orl_website_url <> 'System'
    GROUP BY ol.orl_website_url
  ),
  joined AS (
    SELECT
      t.page,
      _seo_resolve_surface_key(t.page) AS surface_key,
      t.sessions,
      COALESCE(c.orders_count, 0)::BIGINT AS orders_count,
      CASE WHEN t.sessions > 0
           THEN ROUND(COALESCE(c.orders_count, 0)::NUMERIC / t.sessions * 100, 2)::FLOAT8
           ELSE 0::FLOAT8 END AS conversion_rate,
      COALESCE(c.revenue, 0)::FLOAT8 AS revenue,
      ROUND(
        (t.sessions::NUMERIC
        * GREATEST(0::NUMERIC, 0.01::NUMERIC - (COALESCE(c.orders_count, 0)::NUMERIC / NULLIF(t.sessions, 0)::NUMERIC)))::NUMERIC,
        2
      )::FLOAT8 AS business_impact_score,
      CASE
        WHEN COALESCE(c.orders_count, 0) = 0 AND t.sessions > 200 THEN 'critical'
        WHEN COALESCE(c.orders_count, 0) = 0 AND t.sessions > 100 THEN 'high'
        ELSE 'medium' END AS severity
    FROM traffic t
    LEFT JOIN conv c USING (page)
  )
  SELECT COALESCE(
    jsonb_agg(
      jsonb_build_object(
        'page', j.page,
        'surface_key', j.surface_key,
        'sessions', j.sessions,
        'orders_count', j.orders_count,
        'conversion_rate', j.conversion_rate,
        'revenue', j.revenue,
        'business_impact_score', j.business_impact_score,
        'impact_score_version', 'v1',
        'severity', j.severity
      )
      ORDER BY j.business_impact_score DESC
    ),
    '[]'::jsonb
  )
  FROM (
    SELECT *
    FROM joined
    ORDER BY business_impact_score DESC
    LIMIT p_limit
  ) j;
$$;
