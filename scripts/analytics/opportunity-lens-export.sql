-- =====================================================
-- Opportunity Lens — export lu par opportunity-lens.ts (LECTURE SEULE)
-- =====================================================
-- Rend UN document JSON : requêtes nommées (page x requête x appareil), totaux page
-- fidèles et GA4 agrégé à part, sur les fenêtres de opportunity-lens.ts --fenetres.
-- La table des requêtes n'a pas de pays : scope.country reste nul.
-- La base massdoc est partagée avec la PROD : lancement sur accord nommé seulement
-- (décision 224) ; aucun agent ne lance ce fichier de lui-même.
--
--   psql -X -q -At -v ON_ERROR_STOP=1 -v dernier_jour=AAAA-MM-JJ -v page='%/pieces/%' \
--     -f scripts/analytics/opportunity-lens-export.sql > export.json
-- =====================================================
BEGIN TRANSACTION READ ONLY;

WITH fenetres(nom, du, au) AS (
  SELECT v.nom, :'dernier_jour'::date - v.debut, :'dernier_jour'::date - v.fin
  FROM (VALUES ('current', 27, 0), ('previous', 55, 28), ('long', 89, 0), ('yoy', 391, 364))
    AS v(nom, debut, fin)
),
couverture AS (
  SELECT f.nom, f.du, f.au, count(t.date) AS jours
  FROM fenetres f
  LEFT JOIN __seo_gsc_daily_property_total t
    ON t.date BETWEEN f.du AND f.au AND t.commit_version IS NOT NULL
  GROUP BY f.nom, f.du, f.au
),
requetes AS (
  SELECT f.nom, g.page, g.query, g.device,
         sum(g.impressions) AS impressions, sum(g.clicks) AS clicks,
         sum(g.position * g.impressions) / NULLIF(sum(g.impressions), 0) AS position
  FROM fenetres f
  JOIN __seo_gsc_daily g ON g.date BETWEEN f.du AND f.au
  WHERE g.page LIKE :'page'
  GROUP BY f.nom, g.page, g.query, g.device
),
pages AS (
  SELECT f.nom, p.page,
         sum(p.impressions) AS impressions, sum(p.clicks) AS clicks,
         sum(p.position * p.impressions) / NULLIF(sum(p.impressions), 0) AS position
  FROM fenetres f
  JOIN __seo_gsc_daily_page_totals p ON p.date BETWEEN f.du AND f.au
  WHERE p.page LIKE :'page'
  GROUP BY f.nom, p.page
),
ga4 AS (
  -- Jour GA4 = Europe/Paris, jour GSC = heure du Pacifique : agrégés à part.
  SELECT f.nom, a.page, a.channel, sum(a.sessions) AS sessions
  FROM fenetres f
  JOIN __seo_ga4_daily a ON a.date BETWEEN f.du AND f.au
  WHERE a.page LIKE replace(:'page', 'https://www.automecanik.com', '')
  GROUP BY f.nom, a.page, a.channel
)
SELECT json_build_object(
  'version', 1,
  'source', json_build_object(
    'id', 'gsc-' || :'dernier_jour', 'kind', 'reel',
    'extracted_at', to_char(now() AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"')),
  'scope', json_build_object('country', NULL, 'search_type', 'web', 'timezone', 'America/Los_Angeles'),
  'windows', (SELECT json_object_agg(nom, json_build_object('from', du, 'to', au, 'days_present', jours)) FROM couverture),
  'query_rows', COALESCE((SELECT json_agg(json_build_object(
      'window', nom, 'page', page, 'query', query, 'device', NULLIF(device, 'all'),
      'impressions', impressions, 'clicks', clicks, 'position', position)
      ORDER BY nom, page, query, device) FROM requetes), '[]'::json),
  'page_rows', COALESCE((SELECT json_agg(json_build_object(
      'window', nom, 'page', page, 'impressions', impressions, 'clicks', clicks, 'position', position)
      ORDER BY nom, page) FROM pages), '[]'::json),
  'ga4_rows', COALESCE((SELECT json_agg(json_build_object(
      'window', nom, 'page', page, 'channel', channel, 'sessions', sessions, 'purchases', NULL)
      ORDER BY nom, page, channel) FROM ga4), '[]'::json)
);

ROLLBACK;
