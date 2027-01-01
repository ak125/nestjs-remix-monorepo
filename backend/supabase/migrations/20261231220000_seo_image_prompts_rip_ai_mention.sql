-- =============================================================================
-- Migration : mention sous une image faite ou modifiée par IA, colonne rip_ai_mention
-- Date      : 2026-12-31
-- Scope     : public.__seo_r1_image_prompts et public.__seo_r3_image_prompts.
--             Une colonne texte facultative, sans valeur par défaut, avec son contrôle
--             et son commentaire. Aucune ligne, aucun droit, aucune règle d'accès touchés.
-- Valeurs   : NULL = aucune mention ; generee = « Visuel généré par IA » ;
--             modifiee = « Photo modifiée par IA ». Indépendante de rip_credit : une
--             image refaite d'après une photo sous licence peut porter les deux.
-- Ordre     : Appliquer et vérifier avant de mettre en service le code qui écrit la
--             colonne. Toute écriture SQL qui change rip_image_url fixe aussi
--             rip_ai_mention et rip_credit.
-- Rejouable : oui. Colonnes déjà conformes : rien n'est réécrit. Toute autre forme
--             est refusée, sans rien changer. Retour : garder les colonnes (.down.sql).
-- =============================================================================

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '30s';
SET LOCAL search_path = public, pg_temp;

-- Verrou avant le contrôle : la forme vérifiée ne peut plus changer.
LOCK TABLE public.__seo_r1_image_prompts, public.__seo_r3_image_prompts
  IN ACCESS EXCLUSIVE MODE;

DO $rip_ai$
DECLARE
  k constant text := 'Mention sous l''image. NULL = aucune ; generee = « Visuel généré par IA » ; modifiee = « Photo modifiée par IA ». Indépendante de rip_credit.';
  t regclass;
  c name;
  col smallint;
BEGIN
  FOREACH t IN ARRAY ARRAY[
    'public.__seo_r1_image_prompts'::regclass,
    'public.__seo_r3_image_prompts'::regclass
  ] LOOP
    c := (SELECT relname FROM pg_class WHERE oid = t) || '_mention_ia';
    SELECT attnum INTO col FROM pg_attribute
     WHERE attrelid = t AND attname = 'rip_ai_mention' AND NOT attisdropped;

    IF col IS NULL THEN
      IF EXISTS (SELECT 1 FROM pg_constraint WHERE conrelid = t AND conname = c) THEN
        RAISE EXCEPTION '% : le nom % est déjà pris par un autre contrôle', t, c;
      END IF;
      EXECUTE format(
        'ALTER TABLE %s ADD COLUMN rip_ai_mention text CONSTRAINT %I CHECK (rip_ai_mention IN (''generee'', ''modifiee''))',
        t, c);
      EXECUTE format('COMMENT ON COLUMN %s.rip_ai_mention IS %L', t, k);
      SELECT attnum INTO col FROM pg_attribute
       WHERE attrelid = t AND attname = 'rip_ai_mention' AND NOT attisdropped;
    END IF;

    -- Même contrôle après l'ajout et au second passage : forme exacte, ou refus.
    IF NOT EXISTS (
      SELECT 1 FROM pg_attribute a
       WHERE a.attrelid = t AND a.attnum = col
         AND a.atttypid = 'pg_catalog.text'::regtype
         AND NOT a.attnotnull AND NOT a.atthasdef
         AND a.attidentity = '' AND a.attgenerated = ''
         AND a.attacl IS NULL
         AND col_description(t, col) IS NOT DISTINCT FROM k
    ) THEN
      RAISE EXCEPTION '%.rip_ai_mention existe sous une autre forme', t;
    END IF;

    IF (SELECT count(*) FROM pg_constraint WHERE conrelid = t AND col = ANY (conkey)) <> 1
       OR NOT EXISTS (
      SELECT 1 FROM pg_constraint
       WHERE conrelid = t AND conname = c AND contype = 'c' AND convalidated
         AND pg_get_constraintdef(oid) = 'CHECK ((rip_ai_mention = ANY (ARRAY[''generee''::text, ''modifiee''::text])))'
    ) THEN
      RAISE EXCEPTION '%.rip_ai_mention existe sans son contrôle exact %, ou avec un autre', t, c;
    END IF;
  END LOOP;
END
$rip_ai$;
