-- =============================================================================
-- Migration : auteur des photos, colonne rip_credit (mandat NM)
-- Date      : 2026-12-25
-- Scope     : public.__seo_r1_image_prompts et public.__seo_r3_image_prompts.
--             Une colonne jsonb facultative par table, sans valeur par défaut,
--             avec son contrôle de forme et son commentaire. Aucune donnée,
--             aucun déclencheur, aucun droit, aucune image touchés.
-- Valeurs   : NULL = non renseigné ; [] = vérifié, personne à citer ; sinon liste
--             de {auteur, source, licence, lien_licence, retouchee}, tous remplis.
-- Ordre     : cette migration d'abord, le code qui lit rip_credit ensuite.
-- Rejouable : oui. Retour : fichier .down.sql, refusé si un crédit est saisi.
-- =============================================================================

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '30s';
SET LOCAL search_path = public, pg_temp;

ALTER TABLE public.__seo_r1_image_prompts ADD COLUMN IF NOT EXISTS rip_credit jsonb
  CONSTRAINT __seo_r1_image_prompts_credit_complet CHECK (jsonb_typeof(rip_credit) = 'array'
    AND jsonb_array_length(rip_credit) = jsonb_array_length(jsonb_path_query_array(rip_credit,
      'strict $[*] ? (@.auteur like_regex "[^ ]" && @.source like_regex "^https://" && @.licence like_regex "[^ ]"
        && @.lien_licence like_regex "^https://" && @.retouchee.type() == "boolean")')));
ALTER TABLE public.__seo_r3_image_prompts ADD COLUMN IF NOT EXISTS rip_credit jsonb
  CONSTRAINT __seo_r3_image_prompts_credit_complet CHECK (jsonb_typeof(rip_credit) = 'array'
    AND jsonb_array_length(rip_credit) = jsonb_array_length(jsonb_path_query_array(rip_credit,
      'strict $[*] ? (@.auteur like_regex "[^ ]" && @.source like_regex "^https://" && @.licence like_regex "[^ ]"
        && @.lien_licence like_regex "^https://" && @.retouchee.type() == "boolean")')));
COMMENT ON COLUMN public.__seo_r1_image_prompts.rip_credit IS 'Auteurs à citer. NULL = non renseigné ; [] = vérifié, personne à citer ; sinon liste de {auteur, source, licence, lien_licence, retouchee}, tous remplis.';
COMMENT ON COLUMN public.__seo_r3_image_prompts.rip_credit IS 'Auteurs à citer. NULL = non renseigné ; [] = vérifié, personne à citer ; sinon liste de {auteur, source, licence, lien_licence, retouchee}, tous remplis.';

-- Une colonne déjà présente sous une autre forme n'est pas acceptée en silence.
DO $nm$
BEGIN
  IF (SELECT count(*) FROM pg_constraint c
       JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attname = 'rip_credit' AND NOT a.attisdropped
      WHERE a.atttypid = 'jsonb'::regtype AND c.contype = 'c' AND c.convalidated
        AND (c.conrelid, c.conname) IN (
          ('public.__seo_r1_image_prompts'::regclass, '__seo_r1_image_prompts_credit_complet'),
          ('public.__seo_r3_image_prompts'::regclass, '__seo_r3_image_prompts_credit_complet'))) <> 2 THEN
    RAISE EXCEPTION 'NM : rip_credit existe sous une autre forme, ou sans son contrôle de crédit complet';
  END IF;
END
$nm$;
