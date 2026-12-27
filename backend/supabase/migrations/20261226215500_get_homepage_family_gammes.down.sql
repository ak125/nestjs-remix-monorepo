-- Secours manuel après retrait de l'appel applicatif. Pour le circuit normal,
-- publier une nouvelle migration corrective, sans modifier le journal existant.
SET lock_timeout = '5s';
SET statement_timeout = '30s';
DROP FUNCTION IF EXISTS public.get_homepage_family_gammes(integer);
