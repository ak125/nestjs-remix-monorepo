-- Rollback: 20261213_seo_keyword_measure_provenance
-- Retire la vue, les deux tables puis la fonction de garde. DESTRUCTIF : les mesures
-- importées et leurs provenances sont perdues (elles se réimportent depuis RAW), d'où le
-- GO owner avant de le lancer. __seo_keywords n'est pas touchée : les lignes qu'un import
-- y aurait insérées restent, voir docs/seo/import-mesures-seo-raw.md (§ Retour arrière)
-- pour les retirer AVANT ce fichier, tant que keyword_id permet encore de les désigner.
-- L'engine est forward-only : ce fichier se lance à la main.
BEGIN;
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '30s';

DROP VIEW IF EXISTS public.v_seo_keyword_measures_latest;
DROP TABLE IF EXISTS public.__seo_keyword_observations;
DROP TABLE IF EXISTS public.__seo_keyword_measure_exports;
DROP FUNCTION IF EXISTS public.__seo_keyword_measures_guard();
COMMIT;
