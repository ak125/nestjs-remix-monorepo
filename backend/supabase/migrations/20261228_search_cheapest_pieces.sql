-- =============================================================================
-- Migration : pièces les moins chères de chaque gamme, pour la recherche
-- Date      : 2026-12-28
-- Scope     : 1 fonction en lecture. Aucune table, aucun index, aucune donnée.
-- Forward-only. Ne réécrit AUCUNE migration historique.
-- =============================================================================
--
-- CAUSE : la recherche par nom de gamme lisait 200 pièces sans ordre dans dix
-- gammes, puis leurs prix. « frein » ne rendait que des mâchoires, et la
-- plaquette la moins chère n'était pas lue.
--
-- RÈGLES
--   * le tarif d'une pièce est celui du panier (PiecePriceDataService et
--     database/services/vendable.ts) : parmi les lignes pieces_price en
--     disponibilité 1, 2 ou 3, non gelées et de prix TTC > 0, le pri_type le
--     plus élevé comparé en nombre. Ce n'est pas toujours la moins chère ;
--   * la pièce, affichée, n'est montrée que si ce tarif est en disponibilité 1
--     et de sa marque, comme les autres chemins de la recherche ;
--   * jamais un tarif gelé ;
--   * ordre rendu : rang de prix dans la gamme (à prix égal, piece_id), puis
--     ordre reçu des gammes. Couper cette suite à p_limit répartit les places :
--     chaque gamme en reçoit une par tour, et celles qu'une petite gamme
--     n'utilise pas vont aux autres.
-- Bornes : dix gammes et 200 pièces au plus.
--
-- DROITS : pieces et pieces_price ne sont lisibles que par service_role
-- (20260423_drop_public_using_true_catalog.sql). La fonction reste INVOKER et
-- n'ouvre rien de plus.
--
-- INDEX : ceux en place (idx_pieces_pg_status_active, idx_pieces_price_piece_id_i).
-- ORDRE : appliquer AVANT de mettre en ligne le code qui l'appelle.
-- Essais : scripts/db/test-search-cheapest-pieces.sh
-- assume_in_transaction (squawk) : pas de BEGIN/COMMIT explicite.
-- RETOUR ARRIÈRE : 20261228_search_cheapest_pieces.down.sql

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '30s';

CREATE OR REPLACE FUNCTION public.get_search_cheapest_pieces(
  p_gamme_ids integer[],
  p_limit integer DEFAULT 200
)
RETURNS TABLE (
  piece_id integer,
  piece_ref text,
  piece_pg_id integer,
  piece_pm_id smallint,
  piece_qty_sale smallint,
  pri_vente_ttc_n numeric,
  pri_consigne_ttc_n numeric
)
LANGUAGE sql
STABLE
SECURITY INVOKER
ROWS 200
SET search_path = ''
AS $function$
  WITH gammes AS (
    SELECT g.id, min(g.place) AS place
      FROM unnest(p_gamme_ids) WITH ORDINALITY AS g(id, place)
     WHERE g.place <= 10
     GROUP BY g.id
  ),
  moins_cheres AS (
    SELECT g.place, v.*,
           row_number() OVER (PARTITION BY g.id ORDER BY v.vente, v.id) AS rang
      FROM gammes g
     CROSS JOIN LATERAL (
       SELECT p.piece_id AS id, p.piece_ref AS ref, p.piece_pg_id AS pg,
              p.piece_pm_id AS pm, p.piece_qty_sale AS qty, t.vente, t.consigne
         FROM public.pieces p
        CROSS JOIN LATERAL (
          SELECT pr.pri_vente_ttc_n AS vente, pr.pri_consigne_ttc_n AS consigne,
                 pr.pri_dispo AS dispo, pr.pri_pm_id AS pm
            FROM public.pieces_price pr
           WHERE pr.pri_piece_id_i = p.piece_id
             AND pr.pri_dispo IN ('1', '2', '3')
             AND pr.pricing_state IS DISTINCT FROM 'FROZEN'
             AND pr.pri_vente_ttc_n > 0
           ORDER BY CASE WHEN btrim(pr.pri_type) ~ '^[0-9]+$'
                         THEN btrim(pr.pri_type)::numeric END DESC NULLS LAST
           LIMIT 1
        ) t
        WHERE p.piece_pg_id = g.id
          AND p.piece_display
          AND t.dispo = '1'
          AND t.pm = p.piece_pm_id::text
        ORDER BY t.vente, p.piece_id
        LIMIT 200
     ) v
  )
  SELECT m.id, m.ref, m.pg, m.pm, m.qty, m.vente, m.consigne
    FROM moins_cheres m
   ORDER BY m.rang, m.place
   LIMIT least(greatest(coalesce(p_limit, 200), 0), 200)
$function$;

COMMENT ON FUNCTION public.get_search_cheapest_pieces(integer[], integer) IS
  'Recherche par nom de gamme : pièces vendables les moins chères, réparties entre dix gammes au plus, 200 pièces au plus. Lecture seule, service_role.';

-- Supabase accorde EXECUTE à anon et authenticated sur toute nouvelle fonction.
REVOKE ALL ON FUNCTION public.get_search_cheapest_pieces(integer[], integer)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_search_cheapest_pieces(integer[], integer)
  TO service_role;
