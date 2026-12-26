-- Base d'essai de scripts/db/test-order-billing-migration.sh : tables legacy
-- réduites à leurs colonnes utiles, rôles et droits par défaut comme sur
-- Supabase, commandes fictives. Jamais jouée sur une base réelle.
CREATE ROLE anon NOLOGIN;
CREATE ROLE authenticated NOLOGIN;
CREATE ROLE service_role NOLOGIN BYPASSRLS;
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT ALL ON TABLES TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT EXECUTE ON FUNCTIONS TO anon, authenticated, service_role;

CREATE TABLE public.___xtr_order (
  ord_id text PRIMARY KEY, ord_cst_id text, ord_is_pay text,
  ord_date_ship timestamptz
);
CREATE TABLE public.___xtr_invoice (
  inv_id text PRIMARY KEY, inv_ord_id text, inv_cst_id text, inv_cba_id text,
  inv_cda_id text, inv_date text, inv_amount_ht text, inv_amount_ttc text,
  inv_deposit_ht text, inv_deposit_ttc text, inv_shipping_fee_ht text,
  inv_shipping_fee_ttc text, inv_total_ht text, inv_total_ttc text,
  inv_tva text, inv_da_id text, inv_info text
);
CREATE TABLE public.___xtr_invoice_line (
  invl_id text PRIMARY KEY, invl_inv_id text, invl_pg_id text,
  invl_pg_name text, invl_pm_id text, invl_pm_name text, invl_art_ref text,
  invl_art_ref_clean text, invl_art_quantity text,
  invl_art_price_sell_unit_ht text, invl_art_price_sell_unit_ttc text,
  invl_art_price_sell_ht text, invl_art_price_sell_ttc text,
  invl_art_deposit_unit_ht text, invl_art_deposit_unit_ttc text,
  invl_art_deposit_ht text, invl_art_deposit_ttc text
);
ALTER TABLE public.___xtr_invoice ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.___xtr_invoice_line ENABLE ROW LEVEL SECURITY;
INSERT INTO public.___xtr_invoice (inv_id) VALUES ('0');

INSERT INTO public.___xtr_order
SELECT 'EXEMPLE-' || n, 'CLIENT-' || n, '1', now()
FROM generate_series(1001, 1040) AS n;
INSERT INTO public.___xtr_order VALUES
  ('EXEMPLE-IMPAYEE', 'CLIENT-A', '0', now()),
  ('EXEMPLE-NON-EXPEDIEE', 'CLIENT-A', '1', NULL),
  ('EXEMPLE-NON-ENCAISSEE', 'CLIENT-A', '1', now());

-- Émissions d'essai. Commande de référence : 2 × 48,00 + 39,90 + port 9,90.
-- Écrites avant la migration : leur corps n'est vérifié qu'à l'appel.
SET check_function_bodies = off;
CREATE SCHEMA essai;
GRANT USAGE ON SCHEMA essai TO service_role;
CREATE FUNCTION essai.ligne(ref text, qte int, pu numeric, total numeric)
RETURNS jsonb LANGUAGE sql AS $$
  SELECT jsonb_build_object('invl_art_ref', ref, 'invl_pg_name', ref,
    'invl_art_quantity', qte::text,
    'invl_art_price_sell_unit_ttc', pu::text,
    'invl_art_price_sell_ttc', total::text);
$$;
CREATE FUNCTION essai.facture(p_ord text, p_lignes jsonb DEFAULT NULL)
RETURNS text LANGUAGE sql AS $$
  SELECT public.issue_order_invoice_atomic(
    jsonb_build_object('inv_ord_id', p_ord, 'inv_total_ttc', '145.80',
      'inv_total_ht', '121.50', 'inv_tva', '24.30'),
    coalesce(p_lignes, jsonb_build_array(
      essai.ligne('DF-0001', 2, 48.00, 96.00),
      essai.ligne('PF-0002', 1, 39.90, 39.90),
      essai.ligne('PORT', 1, 9.90, 9.90))),
    '{"ind_snapshot": {"seller": {"name": "ESSAI"}}}'::jsonb);
$$;
-- Avoir sur une seule ligne de la facture (rang 1 à 3).
CREATE FUNCTION essai.avoir(
  p_fac text, p_cle text, p_avant int, p_rang int, p_qte int,
  p_ttc numeric, p_ht numeric, p_tva numeric, p_motif text DEFAULT 'retour')
RETURNS text LANGUAGE sql AS $$
  SELECT public.issue_credit_note_atomic(p_fac,
    jsonb_build_object('inv_total_ttc', p_ttc::text, 'inv_total_ht', p_ht::text,
      'inv_tva', p_tva::text),
    jsonb_build_array(essai.ligne('AVOIR', -p_qte, abs(p_ttc) / p_qte, p_ttc)),
    jsonb_build_object(
      'ind_snapshot', jsonb_build_object('credit', jsonb_build_object('reason', p_motif)),
      'ind_credited_lines', jsonb_build_array(jsonb_build_object(
        'lineId', p_fac || '-L00' || p_rang, 'quantity', p_qte)),
      'ind_idempotency_key', p_cle, 'previous_count', p_avant));
$$;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA essai TO service_role;
