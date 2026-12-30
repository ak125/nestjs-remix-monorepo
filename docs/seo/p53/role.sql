-- Proposition P53. Hors du circuit de migration automatique. Aucun secret.
BEGIN;
SET LOCAL lock_timeout = '3s';
SET LOCAL statement_timeout = '15s';
SET LOCAL search_path = pg_catalog, public, pg_temp;
DO $$
BEGIN
  IF current_database() <> 'postgres' OR to_regrole('seo_measure_importer') IS NOT NULL THEN
    RAISE EXCEPTION 'P53 : base inattendue ou rôle déjà présent';
  END IF;
END $$;
CREATE ROLE seo_measure_importer NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE
  NOINHERIT NOREPLICATION NOBYPASSRLS CONNECTION LIMIT 1;
ALTER ROLE seo_measure_importer SET search_path = pg_catalog, public, pg_temp;
ALTER ROLE seo_measure_importer SET row_security = on;
GRANT USAGE ON SCHEMA public TO seo_measure_importer;
GRANT EXECUTE ON FUNCTION public.match_keyword_text_to_vehicle(text),
  public.match_keyword_text_to_vehicle_batch(text[]) TO seo_measure_importer;
GRANT SELECT (pg_id, pg_name, pg_alias, pg_level, pg_display) ON public.pieces_gamme TO seo_measure_importer;
GRANT SELECT (marque_id, marque_name, marque_display) ON public.auto_marque TO seo_measure_importer;
GRANT SELECT (modele_id, modele_name, modele_marque_id, modele_display) ON public.auto_modele TO seo_measure_importer;
GRANT SELECT (type_id, type_modele_id, type_fuel, type_liter, type_power_ps, type_display) ON public.auto_type TO seo_measure_importer;
GRANT SELECT (pm_name) ON public.pieces_marque TO seo_measure_importer;
GRANT SELECT (rtp_type_id, rtp_pg_id) ON public.pieces_relation_type TO seo_measure_importer;
GRANT SELECT (id, keyword, gamme, pg_id, volume) ON public.__seo_keywords TO seo_measure_importer;
GRANT SELECT, INSERT ON public.__seo_keyword_measure_exports, public.__seo_keyword_observations
  TO seo_measure_importer;

DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['pieces_gamme',
    'auto_marque',
    'auto_modele',
    'auto_type',
    'pieces_marque',
    'pieces_relation_type',
    '__seo_keywords',
    '__seo_keyword_measure_exports',
    '__seo_keyword_observations'] LOOP
    IF NOT (SELECT relrowsecurity FROM pg_class WHERE oid = format('public.%I', t)::regclass)
      THEN RAISE EXCEPTION 'RLS absente sur %', t;
    END IF;
    EXECUTE format('CREATE POLICY p53_lecture ON public.%I FOR SELECT TO seo_measure_importer USING (true)', t);
  END LOOP;
END $$;

CREATE POLICY p53_ajout ON public.__seo_keyword_measure_exports FOR INSERT TO seo_measure_importer
  WITH CHECK (batch_raw_merged IS TRUE AND target_type = 'gamme' AND contract_version = 1
    AND tool = 'google-ads-keyword-planner' AND accepted_lines > 0
    AND EXISTS (SELECT 1 FROM public.pieces_gamme g WHERE g.pg_id::int = target_pg_id
               AND g.pg_display::text = '1' AND g.pg_level::text IN ('1', '2')));
CREATE POLICY p53_ajout ON public.__seo_keyword_observations FOR INSERT TO seo_measure_importer
  WITH CHECK (EXISTS (SELECT 1 FROM public.__seo_keyword_measure_exports e
    WHERE e.id = export_id AND e.batch_raw_merged AND e.target_pg_id = pg_id
      AND source_line BETWEEN 1 AND e.source_lines)
    AND (keyword_id IS NULL OR EXISTS (SELECT 1 FROM public.__seo_keywords k
      WHERE k.id = keyword_id AND k.pg_id = __seo_keyword_observations.pg_id)));
-- NOINHERIT ne neutralise pas les droits de PUBLIC. Refuser tout le lot
-- si les permissions effectives ne permettent pas d'isoler cette identité.
DO $$
DECLARE
  r oid := 'seo_measure_importer'::regrole;
BEGIN
  IF has_schema_privilege(r, 'public', 'CREATE')
     OR EXISTS (SELECT FROM pg_auth_members WHERE member = r) THEN
    RAISE EXCEPTION 'P53 : création ou appartenance interdite';
  END IF;
  IF EXISTS (
    SELECT FROM pg_proc p
    WHERE p.prosecdef AND p.prorettype NOT IN ('trigger'::regtype, 'event_trigger'::regtype)
      AND has_schema_privilege(r, p.pronamespace, 'USAGE')
      AND has_function_privilege(r, p.oid, 'EXECUTE')
  ) THEN
    RAISE EXCEPTION 'P53 : routine privilégiée accessible';
  END IF;
  IF EXISTS (
    SELECT FROM pg_class c
    WHERE c.relnamespace = 'public'::regnamespace AND c.relkind IN ('r','p','v','f')
      AND (has_table_privilege(r, c.oid, 'DELETE,TRUNCATE,TRIGGER')
        OR has_any_column_privilege(r, c.oid, 'UPDATE,REFERENCES')
        OR (c.relname NOT IN ('__seo_keyword_measure_exports','__seo_keyword_observations')
            AND has_any_column_privilege(r, c.oid, 'INSERT')))
  ) THEN
    RAISE EXCEPTION 'P53 : droits excessifs sur les données';
  END IF;
  IF EXISTS (
    SELECT FROM pg_policy
    WHERE polrelid IN ('public.__seo_keyword_measure_exports'::regclass,
                       'public.__seo_keyword_observations'::regclass)
      AND polpermissive AND polcmd IN ('a','*') AND 0 = ANY(polroles)
  ) THEN
    RAISE EXCEPTION 'P53 : politique publique concurrente';
  END IF;
END $$;
COMMIT;
