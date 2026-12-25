-- =============================================================================
-- Fixture du banc scripts/db/test-gamme-offered-brands.sh. Données SYNTHÉTIQUES.
-- Types et droits relevés en lecture seule le 2026-12-25. Base jetable seulement.
-- =============================================================================
CREATE EXTENSION IF NOT EXISTS pg_cron;

CREATE TABLE public.pieces (
  piece_id integer PRIMARY KEY, piece_pm_id smallint, piece_pg_id integer,
  piece_fil_name varchar, piece_display boolean
);
CREATE INDEX idx_pieces_pg_id ON public.pieces (piece_pg_id);
CREATE TABLE public.pieces_price (
  pri_piece_id text, pri_type text, pri_piece_id_i integer, pri_dispo text,
  pri_vente_ttc_n numeric, pricing_state text NOT NULL DEFAULT 'ACTIVE',
  PRIMARY KEY (pri_piece_id, pri_type)
);
CREATE INDEX idx_pieces_price_piece_id_i ON public.pieces_price (pri_piece_id_i);
CREATE TABLE public.pieces_marque (
  pm_id integer PRIMARY KEY, pm_name text, pm_logo text, pm_display text
);
CREATE TABLE public.gamme_aggregates (
  ga_pg_id integer UNIQUE, computed_at timestamptz DEFAULT now()
);
CREATE TABLE public.__gamme_page_cache (
  pg_id integer PRIMARY KEY, payload jsonb, stale boolean NOT NULL DEFAULT false
);
DO $$ DECLARE t text; BEGIN
  FOREACH t IN ARRAY ARRAY['pieces','pieces_price','pieces_marque','gamme_aggregates','__gamme_page_cache'] LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t);
    EXECUTE format('REVOKE ALL ON public.%I FROM anon, authenticated', t);
  END LOOP;
END $$;

-- Double de la reconstruction : gamme >= 900000 = hors catalogue.
CREATE FUNCTION public.rebuild_gamme_page_cache(p integer) RETURNS boolean
LANGUAGE plpgsql SECURITY DEFINER SET search_path = 'public' AS $$
BEGIN
  IF p >= 900000 THEN RETURN false; END IF;
  INSERT INTO __gamme_page_cache VALUES (p, jsonb_build_object('page_info', jsonb_build_object('pg_id', p), 'rebuilt', true), false)
  ON CONFLICT (pg_id) DO UPDATE SET payload = EXCLUDED.payload, stale = false;
  RETURN true;
END $$;

INSERT INTO public.pieces_marque VALUES
  (1,'BOSCH','bosch.webp','1'), (2,'NRF','nrf.webp','1'), (3,'VDO',NULL,'1'),
  (4,'VDO','vdo.webp','1'), (5,'LPR','lpr.webp','0'), (6,'ATE',NULL,'1');

CREATE FUNCTION public.t_piece(id int, pg int, pm int, nom text, dispo text DEFAULT '1',
  etat text DEFAULT 'ACTIVE', prix numeric DEFAULT 10, affichee boolean DEFAULT true)
RETURNS void LANGUAGE sql AS $$
  INSERT INTO public.pieces VALUES (id, pm, pg, nom, affichee);
  INSERT INTO public.pieces_price VALUES (id::text, '0', id, dispo, prix, etat);
$$;

-- 7 : pièce principale ; NRF ne vend que des boîtiers.
SELECT public.t_piece(i, 7, 1, 'Filtre à huile') FROM generate_series(1,3) i;
SELECT public.t_piece(i, 7, 2, 'Boîtier filtre à huile') FROM generate_series(4,5) i;
-- 20 : égalité 2 contre 2 ; « Filtre » passe avant « filtre » et « Écrou ».
SELECT public.t_piece(i, 20, 2, 'filtre') FROM generate_series(10,11) i;
SELECT public.t_piece(i, 20, 6, 'Écrou') FROM generate_series(12,13) i;
SELECT public.t_piece(i, 20, 1, 'Filtre') FROM generate_series(14,15) i;
-- 30 : deux fiches VDO, une marque masquée, une marque sans logo.
SELECT public.t_piece(20+pm, 30, pm, 'Injecteur') FROM generate_series(3,6) pm;
-- 40 : rien en vente. 50 : vend, mais sans ligne dans gamme_aggregates.
SELECT public.t_piece(40, 40, 1, 'Joint', '0');
SELECT public.t_piece(50, 50, 1, 'Joint');
-- Une pièce à deux tarifs compte une fois : 60 garde « A » (2 pièces) devant « B » (1).
SELECT public.t_piece(60, 60, 2, 'B');
INSERT INTO public.pieces_price VALUES ('60','1',60,'1',11,'ACTIVE'), ('60','2',60,'2',12,'ACTIVE');
SELECT public.t_piece(i, 60, 1, 'A') FROM generate_series(61,62) i;

INSERT INTO public.gamme_aggregates (ga_pg_id) VALUES (7),(20),(30),(40),(60);

-- Grille « vendable » : une gamme par combinaison, à partir de 1000.
CREATE TABLE public.t_grille AS
SELECT 1000 + row_number() OVER ()::int AS pg, d.dispo, e.etat, x.prix, a.affichee
  FROM (VALUES ('0'),('1'),('2'),('3'),('4'),(''),(' 1'),(NULL)) d(dispo)
 CROSS JOIN (VALUES ('ACTIVE'),('FROZEN'),('frozen'),('DRAFT')) e(etat)
 CROSS JOIN (VALUES (10.5),(0.01),(0),(-1),(NULL)) x(prix)
 CROSS JOIN (VALUES (true),(false),(NULL)) a(affichee);
SELECT public.t_piece(pg, pg, 1, 'Pièce', dispo, etat, prix, affichee) FROM public.t_grille;
INSERT INTO public.gamme_aggregates (ga_pg_id) SELECT pg FROM public.t_grille;

INSERT INTO public.__gamme_page_cache
SELECT ga_pg_id, jsonb_build_object('page_info', jsonb_build_object('pg_id', ga_pg_id)), false
  FROM public.gamme_aggregates;
INSERT INTO public.__gamme_page_cache VALUES (50, '{"page_info":{"pg_id":50}}', false);
