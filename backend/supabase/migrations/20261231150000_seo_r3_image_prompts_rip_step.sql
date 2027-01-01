-- =============================================================================
-- Migration : étape montrée par une photo de page conseils, colonne rip_step
-- Date      : 2026-12-31
-- Scope     : public.__seo_r3_image_prompts. Une colonne smallint facultative,
--             sans valeur par défaut, avec son contrôle et son commentaire.
--             Aucune ligne, aucun droit, aucune règle d'accès touchés.
-- Valeurs   : NULL = photo sous le texte ; sinon numéro affiché à l'écran, dès 1.
-- Ordre     : Appliquer et vérifier la migration avant de mettre en service le
--             code qui écrit rip_step. Poser les numéros après vérification des
--             deux voies.
-- Rejouable : oui. Colonne déjà conforme : rien n'est réécrit. Toute autre
--             forme est refusée. Retour : garder la colonne (.down.sql).
-- =============================================================================

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '30s';
SET LOCAL search_path = public, pg_temp;

-- Verrou avant le contrôle : la forme vérifiée ne peut plus changer.
LOCK TABLE public.__seo_r3_image_prompts IN ACCESS EXCLUSIVE MODE;

DO $rip_step$
DECLARE
  t constant regclass := 'public.__seo_r3_image_prompts'::regclass;
  c constant name := '__seo_r3_image_prompts_step_positif';
  k constant text := 'Étape que la photo montre (dépose, repose), comptée à partir de 1 comme à l''écran. NULL = photo sous le texte.';
  col smallint;
BEGIN
  SELECT attnum INTO col FROM pg_attribute
   WHERE attrelid = t AND attname = 'rip_step' AND NOT attisdropped;

  IF col IS NULL THEN
    IF EXISTS (SELECT 1 FROM pg_constraint WHERE conrelid = t AND conname = c) THEN
      RAISE EXCEPTION 'rip_step : le nom % est déjà pris par un autre contrôle', c;
    END IF;
    ALTER TABLE public.__seo_r3_image_prompts ADD COLUMN IF NOT EXISTS rip_step smallint
      CONSTRAINT __seo_r3_image_prompts_step_positif CHECK (rip_step >= 1);
    EXECUTE format('COMMENT ON COLUMN public.__seo_r3_image_prompts.rip_step IS %L', k);
    SELECT attnum INTO col FROM pg_attribute
     WHERE attrelid = t AND attname = 'rip_step' AND NOT attisdropped;
  END IF;

  -- Même contrôle après l'ajout et au second passage : forme exacte, ou refus.
  IF NOT EXISTS (
    SELECT 1 FROM pg_attribute a
     WHERE a.attrelid = t AND a.attnum = col
       AND a.atttypid = 'pg_catalog.int2'::regtype
       AND NOT a.attnotnull AND NOT a.atthasdef
       AND a.attidentity = '' AND a.attgenerated = ''
       AND a.attacl IS NULL
       AND col_description(t, col) IS NOT DISTINCT FROM k
  ) THEN
    RAISE EXCEPTION 'rip_step existe sous une autre forme (type, défaut, droits ou commentaire)';
  END IF;

  IF (SELECT count(*) FROM pg_constraint WHERE conrelid = t AND col = ANY (conkey)) <> 1
     OR NOT EXISTS (
    SELECT 1 FROM pg_constraint
     WHERE conrelid = t AND conname = c AND contype = 'c' AND convalidated
       AND conkey = ARRAY[col]
       AND pg_get_constraintdef(oid) = 'CHECK ((rip_step >= 1))'
  ) THEN
    RAISE EXCEPTION 'rip_step existe sans son contrôle exact %, ou avec un autre', c;
  END IF;
END
$rip_step$;
