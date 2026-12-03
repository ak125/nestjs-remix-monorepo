-- Rollback de 20261129_customer_cart_reminder_optout.sql — documentation seule,
-- ignoré par le runner (forward-only, voir README). Intervention opérateur
-- uniquement.
--
-- ⚠ Supprimer cette colonne efface les refus donnés dans la page Paramètres :
-- les rappels repartiraient vers ces clients. Les refus donnés par le lien du
-- mail restent dans __abandoned_cart_emails (status = 'unsubscribed').
-- Avant toute exécution, exporter les refus :
--   SELECT cst_id, cst_cart_reminder_optout_at
--   FROM public.___xtr_customer WHERE cst_cart_reminder_optout_at IS NOT NULL;

SET LOCAL lock_timeout      = '5s';
SET LOCAL statement_timeout = '60s';

ALTER TABLE public.___xtr_customer
  DROP COLUMN IF EXISTS cst_cart_reminder_optout_at;
