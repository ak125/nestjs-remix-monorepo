-- Rôle arrêté, sessions terminées. Conserver toutes les mesures.
BEGIN;
SET LOCAL lock_timeout = '3s';
ALTER ROLE seo_measure_importer NOLOGIN;
DROP POLICY p53_ajout ON public.__seo_keyword_measure_exports;
DROP POLICY p53_ajout ON public.__seo_keyword_observations;
DROP POLICY p53_lecture ON public.pieces_gamme;
REVOKE ALL PRIVILEGES ON TABLE public.pieces_gamme FROM seo_measure_importer;
DROP POLICY p53_lecture ON public.auto_marque;
REVOKE ALL PRIVILEGES ON TABLE public.auto_marque FROM seo_measure_importer;
DROP POLICY p53_lecture ON public.auto_modele;
REVOKE ALL PRIVILEGES ON TABLE public.auto_modele FROM seo_measure_importer;
DROP POLICY p53_lecture ON public.auto_type;
REVOKE ALL PRIVILEGES ON TABLE public.auto_type FROM seo_measure_importer;
DROP POLICY p53_lecture ON public.pieces_marque;
REVOKE ALL PRIVILEGES ON TABLE public.pieces_marque FROM seo_measure_importer;
DROP POLICY p53_lecture ON public.pieces_relation_type;
REVOKE ALL PRIVILEGES ON TABLE public.pieces_relation_type FROM seo_measure_importer;
DROP POLICY p53_lecture ON public.__seo_keywords;
REVOKE ALL PRIVILEGES ON TABLE public.__seo_keywords FROM seo_measure_importer;
DROP POLICY p53_lecture ON public.__seo_keyword_measure_exports;
REVOKE ALL PRIVILEGES ON TABLE public.__seo_keyword_measure_exports FROM seo_measure_importer;
DROP POLICY p53_lecture ON public.__seo_keyword_observations;
REVOKE ALL PRIVILEGES ON TABLE public.__seo_keyword_observations FROM seo_measure_importer;
REVOKE EXECUTE ON FUNCTION public.match_keyword_text_to_vehicle(text),
  public.match_keyword_text_to_vehicle_batch(text[]) FROM seo_measure_importer;
REVOKE USAGE ON SCHEMA public FROM seo_measure_importer;
DROP ROLE seo_measure_importer;
COMMIT;
