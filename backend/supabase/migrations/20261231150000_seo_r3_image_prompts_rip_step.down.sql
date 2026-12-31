-- =============================================================================
-- Retour : 20261231150000_seo_r3_image_prompts_rip_step.sql
-- Le retour consiste à revenir au code précédent et à GARDER la colonne et ses
-- numéros. Vide, elle est sans effet.
-- Le code précédent garde l'ancien numéro d'une photo remplacée : suspendre alors
-- les remplacements de photos numérotées, ou revérifier leurs numéros.
-- Ce fichier ne supprime jamais rien. Colonne présente : il refuse. Colonne
-- absente : sans effet. Retirer la colonne demanderait une nouvelle migration,
-- relue et décidée à part.
-- Le moteur ne lance pas ce fichier.
-- =============================================================================

DO $rip_step$
BEGIN
  IF EXISTS (
    SELECT 1 FROM pg_attribute
     WHERE attrelid = 'public.__seo_r3_image_prompts'::regclass
       AND attname = 'rip_step' AND NOT attisdropped
  ) THEN
    RAISE EXCEPTION 'retour refusé : la colonne rip_step et ses numéros sont gardés';
  END IF;
  RAISE NOTICE 'rip_step absente : rien à retirer';
END
$rip_step$;
