-- Retour arrière documentaire de 20261117_order_billing_capture_invoice.sql
-- (ignoré par le moteur ; intervention manuelle d'urgence seulement).
-- ATTENTION : à n'exécuter que si AUCUNE facture ni AUCUN avoir n'a été émis.
-- Un document émis ne se supprime pas : la numérotation doit rester continue. Le
-- bloc ci-dessous s'arrête sur une erreur si la table des documents n'est pas vide.
-- À exécuter dans une seule transaction (psql -1 -v ON_ERROR_STOP=1).

SET lock_timeout = '5s';
SET statement_timeout = '30s';

DO $$
BEGIN
  IF to_regclass('public.__invoice_document') IS NOT NULL
     AND EXISTS (SELECT 1 FROM public.__invoice_document) THEN
    RAISE EXCEPTION 'factures ou avoirs émis : retour arrière refusé';
  END IF;
END;
$$;

DROP TRIGGER IF EXISTS guard_issued_invoice_row ON public.___xtr_invoice;
DROP TRIGGER IF EXISTS guard_issued_invoice_truncate ON public.___xtr_invoice;
DROP TRIGGER IF EXISTS guard_issued_invoice_row ON public.___xtr_invoice_line;
DROP TRIGGER IF EXISTS guard_issued_invoice_truncate ON public.___xtr_invoice_line;
DROP FUNCTION IF EXISTS public.issue_credit_note_atomic(text, jsonb, jsonb, jsonb);
DROP FUNCTION IF EXISTS public.issue_order_invoice_atomic(jsonb, jsonb, jsonb);
DROP FUNCTION IF EXISTS public.write_billing_document(text, text, text, text, jsonb, jsonb, jsonb);
DROP TABLE IF EXISTS public.__invoice_document;
DROP FUNCTION IF EXISTS public.guard_issued_invoice();
DROP TABLE IF EXISTS public.__invoice_number_counter;
DROP TABLE IF EXISTS public.__order_capture_state;
DROP TABLE IF EXISTS public.__order_payment_adjustment;
