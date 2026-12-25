-- =============================================================================
-- Retour de 20261227_gamme_offered_brands_prepared.sql
-- À jouer à la main (le moteur de migration ignore les .down.sql).
-- Rétablit le corps exact de get_gamme_page_data_cached relevé en base le
-- 2026-12-25 (md5 d576e9b9fd198d4d832661b2371aa57d), retire le job, la fonction,
-- la table et la colonne. Seule perte : des listes recalculables.
-- =============================================================================
BEGIN;
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '30s';

DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM cron.job
    WHERE jobname = 'refresh-gamme-offered-brands'
      AND username = current_user
      AND command LIKE '%migration:20261227_gamme_offered_brands_prepared%'
  ) THEN
    PERFORM cron.unschedule('refresh-gamme-offered-brands');
  END IF;
END;
$$;

CREATE OR REPLACE FUNCTION public.get_gamme_page_data_cached(p_pg_id integer)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_cached_payload JSONB;
  v_cached_stale   BOOLEAN;
  v_built          BOOLEAN;
BEGIN
  SELECT payload, stale
    INTO v_cached_payload, v_cached_stale
    FROM public.__gamme_page_cache
    WHERE pg_id = p_pg_id;

  IF v_cached_payload IS NOT NULL AND v_cached_stale = FALSE THEN
    RETURN v_cached_payload::JSON;
  END IF;

  v_built := public.rebuild_gamme_page_cache(p_pg_id);

  IF v_built = FALSE THEN
    RETURN NULL;
  END IF;

  SELECT payload INTO v_cached_payload
    FROM public.__gamme_page_cache
    WHERE pg_id = p_pg_id;

  RETURN v_cached_payload::JSON;
END;
$function$;

DO $$
BEGIN
  IF (SELECT md5(prosrc) FROM pg_proc
       WHERE oid = 'public.get_gamme_page_data_cached(integer)'::regprocedure)
     <> 'd576e9b9fd198d4d832661b2371aa57d' THEN
    RAISE EXCEPTION 'ABORT: corps rétabli différent du corps d''origine';
  END IF;
END;
$$;

DROP FUNCTION IF EXISTS public.refresh_gamme_offered_brands();
DROP TABLE IF EXISTS public.gamme_offered_brands_run;
ALTER TABLE public.gamme_aggregates DROP COLUMN IF EXISTS offered_brands;
COMMIT;
