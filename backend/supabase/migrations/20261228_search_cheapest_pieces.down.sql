-- Retour manuel de 20261228_search_cheapest_pieces.sql (ignoré par le moteur).
-- Aucune donnée perdue. Remettre d'abord en ligne le code qui n'appelle pas la
-- fonction : sans elle, la recherche par nom de gamme rend une réponse vide.

SET LOCAL lock_timeout = '5s';

DROP FUNCTION IF EXISTS public.get_search_cheapest_pieces(integer[], integer);
