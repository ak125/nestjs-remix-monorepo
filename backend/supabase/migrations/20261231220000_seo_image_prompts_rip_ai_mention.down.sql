-- =============================================================================
-- Retour : 20261231220000_seo_image_prompts_rip_ai_mention.sql
-- Le retour consiste à revenir au code précédent et à GARDER les colonnes. Attention :
-- le code précédent n'affiche pas la mention ; retirer d'abord des pages les images
-- qui la portent. Ce fichier ne supprime jamais rien et le moteur ne le lance pas.
-- =============================================================================

DO $rip_ai$
BEGIN
  IF EXISTS (
    SELECT 1 FROM pg_attribute
     WHERE attrelid IN ('public.__seo_r1_image_prompts'::regclass, 'public.__seo_r3_image_prompts'::regclass)
       AND attname = 'rip_ai_mention' AND NOT attisdropped
  ) THEN
    RAISE EXCEPTION 'retour refusé : les colonnes rip_ai_mention sont gardées';
  END IF;
  RAISE NOTICE 'rip_ai_mention absente : rien à retirer';
END
$rip_ai$;
