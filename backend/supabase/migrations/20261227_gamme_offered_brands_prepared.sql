-- =============================================================================
-- Migration : marques en vente des pages gamme (R1) préparées en base
-- Date      : 2026-12-27
-- Scope     : 1 colonne nullable (gamme_aggregates.offered_brands), 1 table à
--             une ligne (heure du dernier calcul réussi), 1 fonction de calcul,
--             1 job pg_cron, et le corps de get_gamme_page_data_cached.
--             Aucune donnée de page n'est écrite par la migration elle-même :
--             le premier passage du job remplit la colonne.
-- Forward-only. Ne réécrit AUCUNE migration historique.
-- =============================================================================
--
-- CAUSE : la page R1 lit la liste des marques à part et ne l'attend pas plus de
-- 300 ms (GammeRpcService.getPageBrands). Sur une grosse gamme, la première
-- lecture dépasse ce délai et la page part sans le bloc des marques. Le code
-- sait déjà lire « offered_brands » avec les données de la gamme ; la base ne le
-- fournissait pas.
--
-- RÈGLE (la même que GammeRpcService.getOfferedBrands) :
--   * pièce en vente = database/services/vendable.ts : pri_dispo 1, 2 ou 3,
--     tarif non gelé, prix TTC > 0, pièce affichée ;
--   * nom de pièce principal = le plus fréquent parmi les pièces en vente de la
--     gamme ; à égalité, le premier dans l'ordre des codes (COLLATE "C") ;
--   * une marque affichée apparaît si elle vend au moins une pièce de ce nom ;
--     deux fiches du même nom : une seule, celle qui a un logo d'abord.
-- scripts/db/test-gamme-offered-brands.sh compare les deux définitions.
--
-- FRAÎCHEUR : job toutes les 15 minutes, décalé de refresh-gamme-aggregates (job
-- */15) qui réécrit les mêmes lignes. Une ligne n'est écrite que si sa liste
-- change. L'heure du dernier calcul réussi est à part : un calcul en échec
-- n'écrit rien, l'ancienne liste reste, et au bout de 2 heures elle n'est plus
-- fournie. La clé est alors absente et le code relit la liste à part.
-- Gamme sans ligne dans gamme_aggregates : clé absente, même lecture à part.
--
-- Le cache __gamme_page_cache n'est pas concerné : la liste est ajoutée à la
-- lecture, jamais figée dans la page.
--
-- assume_in_transaction (squawk) : pas de BEGIN/COMMIT explicite.
-- RETOUR ARRIÈRE : 20261227_gamme_offered_brands_prepared.down.sql

SET lock_timeout = '5s';
SET statement_timeout = '30s';

-- Garde d'entrée : le corps remplacé doit être celui que le retour rétablit,
-- ou déjà celui de cette migration (second passage).
DO $precheck$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_proc p
     WHERE p.oid = to_regprocedure('public.get_gamme_page_data_cached(integer)')
       AND p.prosecdef
       AND pg_get_userbyid(p.proowner) = 'postgres'
       AND (md5(p.prosrc) = 'd576e9b9fd198d4d832661b2371aa57d'
            OR p.prosrc ~ 'gamme_offered_brands_run')
  ) THEN
    RAISE EXCEPTION 'ABORT: public.get_gamme_page_data_cached(integer) absente ou différente du corps attendu';
  END IF;
END
$precheck$;

ALTER TABLE public.gamme_aggregates
  ADD COLUMN IF NOT EXISTS offered_brands jsonb;

COMMENT ON COLUMN public.gamme_aggregates.offered_brands IS
  'Marques en vente de la gamme (page R1) : [{pm_id, pm_name, pm_logo?}]. [] = aucune, NULL = jamais calculée. Écrite par refresh_gamme_offered_brands ; fraîcheur dans gamme_offered_brands_run.';

CREATE TABLE IF NOT EXISTS public.gamme_offered_brands_run (
  only_row    boolean     PRIMARY KEY DEFAULT true CHECK (only_row),
  computed_at timestamptz NOT NULL
);
ALTER TABLE public.gamme_offered_brands_run ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.gamme_offered_brands_run FROM PUBLIC, anon, authenticated;
GRANT SELECT, INSERT, UPDATE ON public.gamme_offered_brands_run TO service_role;

COMMENT ON TABLE public.gamme_offered_brands_run IS
  'Une seule ligne : heure du dernier calcul réussi de gamme_aggregates.offered_brands.';

-- SECURITY INVOKER : le job tourne sous postgres, le serveur sous service_role.
CREATE OR REPLACE FUNCTION public.refresh_gamme_offered_brands()
RETURNS integer
LANGUAGE plpgsql
VOLATILE
SECURITY INVOKER
SET search_path = ''
AS $function$
DECLARE
  v_changed integer;
BEGIN
  WITH on_sale AS (
    SELECT p.piece_pg_id AS pg_id, p.piece_fil_name AS piece_name,
           p.piece_pm_id AS pm_id, count(DISTINCT p.piece_id) AS pieces
      FROM public.pieces p
      JOIN public.pieces_price pp ON pp.pri_piece_id_i = p.piece_id
     WHERE p.piece_display
       AND p.piece_fil_name IS NOT NULL
       AND pp.pri_dispo IN ('1', '2', '3')
       AND pp.pricing_state <> 'FROZEN'
       AND pp.pri_vente_ttc_n > 0
     GROUP BY 1, 2, 3
  ), main_name AS (
    SELECT DISTINCT ON (pg_id) pg_id, piece_name
      FROM on_sale
     GROUP BY pg_id, piece_name
     ORDER BY pg_id, sum(pieces) DESC, piece_name COLLATE "C"
  ), brands AS (
    SELECT DISTINCT ON (s.pg_id, btrim(m.pm_name))
           s.pg_id, m.pm_id, btrim(m.pm_name) AS pm_name, m.pm_logo
      FROM main_name n
      JOIN on_sale s ON s.pg_id = n.pg_id AND s.piece_name = n.piece_name
      JOIN public.pieces_marque m ON m.pm_id = s.pm_id
     WHERE m.pm_display = '1'
       AND btrim(m.pm_name) <> ''
     ORDER BY s.pg_id, btrim(m.pm_name), (coalesce(m.pm_logo, '') = ''), m.pm_id
  ), lists AS (
    SELECT pg_id,
           jsonb_agg(
             jsonb_strip_nulls(jsonb_build_object(
               'pm_id', pm_id::text, 'pm_name', pm_name, 'pm_logo', pm_logo))
             ORDER BY pm_name) AS list
      FROM brands
     GROUP BY pg_id
  )
  UPDATE public.gamme_aggregates a
     SET offered_brands = c.list
    FROM (SELECT g.ga_pg_id, coalesce(l.list, '[]'::jsonb) AS list
            FROM public.gamme_aggregates g
            LEFT JOIN lists l ON l.pg_id = g.ga_pg_id) c
   WHERE a.ga_pg_id = c.ga_pg_id
     AND a.offered_brands IS DISTINCT FROM c.list;
  GET DIAGNOSTICS v_changed = ROW_COUNT;

  INSERT INTO public.gamme_offered_brands_run AS r (only_row, computed_at)
  VALUES (true, now())
  ON CONFLICT (only_row) DO UPDATE SET computed_at = EXCLUDED.computed_at;

  RETURN v_changed;
END;
$function$;

REVOKE ALL ON FUNCTION public.refresh_gamme_offered_brands() FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.refresh_gamme_offered_brands() TO service_role;

COMMENT ON FUNCTION public.refresh_gamme_offered_brands() IS
  'Recalcule gamme_aggregates.offered_brands pour toutes les gammes ; n''écrit que les listes qui changent et rend leur nombre. Même règle que GammeRpcService.getOfferedBrands.';

-- Signature, droits, propriétaire et search_path inchangés.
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
  v_brands         JSONB;
BEGIN
  SELECT payload, stale
    INTO v_cached_payload, v_cached_stale
    FROM public.__gamme_page_cache
    WHERE pg_id = p_pg_id;

  IF v_cached_payload IS NULL OR v_cached_stale IS DISTINCT FROM FALSE THEN
    v_built := public.rebuild_gamme_page_cache(p_pg_id);

    IF v_built = FALSE THEN
      RETURN NULL;
    END IF;

    SELECT payload INTO v_cached_payload
      FROM public.__gamme_page_cache
      WHERE pg_id = p_pg_id;
  END IF;

  -- Marques en vente : ajoutées à la lecture si le calcul a moins de 2 heures.
  -- Sinon la clé est absente et le backend lit la liste à part.
  SELECT jsonb_build_object('offered_brands', a.offered_brands)
    INTO v_brands
    FROM public.gamme_aggregates a
    JOIN public.gamme_offered_brands_run r
      ON r.computed_at > now() - interval '2 hours'
   WHERE a.ga_pg_id = p_pg_id
     AND a.offered_brands IS NOT NULL;

  RETURN (v_cached_payload || coalesce(v_brands, '{}'::jsonb))::JSON;
END;
$function$;

DO $cron$
DECLARE
  v_job cron.job%ROWTYPE;
  v_command text := '/* migration:20261227_gamme_offered_brands_prepared */ SELECT public.refresh_gamme_offered_brands();';
BEGIN
  IF EXISTS (
    SELECT 1 FROM cron.job
    WHERE jobname = 'refresh-gamme-offered-brands' AND username <> current_user
  ) THEN
    RAISE EXCEPTION 'refresh-gamme-offered-brands already exists under another owner — refusing to create a duplicate';
  END IF;

  SELECT * INTO v_job FROM cron.job
   WHERE jobname = 'refresh-gamme-offered-brands' AND username = current_user;

  IF NOT FOUND THEN
    PERFORM cron.schedule('refresh-gamme-offered-brands', '7-59/15 * * * *', v_command);
  ELSIF v_job.schedule <> '7-59/15 * * * *'
     OR btrim(v_job.command) <> btrim(v_command)
     OR v_job.active IS NOT TRUE THEN
    RAISE EXCEPTION 'Unexpected existing definition for refresh-gamme-offered-brands — refusing to overwrite';
  END IF;
END
$cron$;

DO $postcheck$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_proc p
     WHERE p.oid = to_regprocedure('public.get_gamme_page_data_cached(integer)')
       AND p.provolatile = 'v' AND p.prosecdef
       AND pg_get_userbyid(p.proowner) = 'postgres'
       AND p.proconfig = ARRAY['search_path=public']
  ) THEN
    RAISE EXCEPTION 'ABORT: état de get_gamme_page_data_cached inattendu';
  END IF;
  IF has_function_privilege('anon', 'public.refresh_gamme_offered_brands()', 'EXECUTE')
     OR has_function_privilege('authenticated', 'public.refresh_gamme_offered_brands()', 'EXECUTE')
     OR has_table_privilege('anon', 'public.gamme_offered_brands_run', 'SELECT')
     OR has_table_privilege('authenticated', 'public.gamme_offered_brands_run', 'SELECT') THEN
    RAISE EXCEPTION 'ABORT: calcul ou heure du calcul ouverts à anon ou authenticated';
  END IF;
END
$postcheck$;
