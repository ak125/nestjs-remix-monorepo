-- =============================================================================
-- Retour : 20261225_seo_r1_r3_image_prompts_rip_credit_mandat_nm.sql (mandat NM)
-- Retire rip_credit des deux tables, avec son contrôle et son commentaire.
-- Refusé, sans rien effacer, si un crédit a été saisi ([] compris).
-- Ordre : retirer d'abord le code qui lit rip_credit. Rejouable.
-- Le moteur ne lance pas ce fichier : il se lance à la main.
-- =============================================================================

BEGIN;

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '30s';
SET LOCAL search_path = public, pg_temp;

-- Verrou avant le comptage : aucun crédit ne peut être saisi entre les deux.
LOCK TABLE public.__seo_r1_image_prompts, public.__seo_r3_image_prompts IN ACCESS EXCLUSIVE MODE;

DO $nm$
DECLARE
  t text;
  n bigint;
BEGIN
  FOREACH t IN ARRAY ARRAY['__seo_r1_image_prompts', '__seo_r3_image_prompts'] LOOP
    IF EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = 'public' AND table_name = t AND column_name = 'rip_credit') THEN
      EXECUTE format('SELECT count(*) FROM public.%I WHERE rip_credit IS NOT NULL', t) INTO n;
      IF n > 0 THEN
        RAISE EXCEPTION 'NM : retour refusé, % ligne(s) de % portent un crédit', n, t;
      END IF;
      EXECUTE format('ALTER TABLE public.%I DROP COLUMN rip_credit', t);
    END IF;
  END LOOP;
END
$nm$;

COMMIT;
