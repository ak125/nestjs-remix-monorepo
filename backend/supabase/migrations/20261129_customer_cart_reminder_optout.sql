-- =============================================================================
-- Migration : ___xtr_customer — refus des rappels de panier (mandat GC, complément 3)
-- Date      : 2026-11-29
-- Severity  : LOW (additif : une colonne NULLABLE sans DEFAULT + reprise des refus)
-- Canon     : décisions 61 et 226 ; message de Marwane du 27-11-2026 (« si il
--             refuse on le sera »)
-- =============================================================================
--
-- PURPOSE
-- -------
-- La relance des paniers abandonnés part sans consentement marketing (PR #2295).
-- Le refus du client doit donc être gardé à part du consentement, et en base :
--
--   * cst_cart_reminder_optout_at  date du refus des rappels de panier, donné
--                                  par le lien « Ne plus recevoir ces rappels »
--                                  du mail ou par la page Paramètres ;
--                                  NULL = le client reçoit les rappels.
--   Indépendante de cst_marketing_consent_at : retirer son consentement
--   marketing ne change pas ce choix, et ce choix ne touche pas au consentement.
--
-- Reprise : les refus déjà donnés par le lien du mail vivent dans
-- __abandoned_cart_emails (status = 'unsubscribed'). Pour chaque cst_id
-- concerné, la colonne reçoit le plus ancien unsubscribed_at. Une ligne
-- désinscrite sans date (cas que le code n'écrit pas, mais que la table
-- permet) reçoit now() : un refus n'est jamais perdu faute de date.
-- __abandoned_cart_emails.cst_id est INTEGER, ___xtr_customer.cst_id est TEXT :
-- la jointure compare en texte.
--
-- Pas d'index : les lectures passent par cst_id (clé de la fiche client).
--
-- IDEMPOTENCE / SÛRETÉ
-- --------------------
--   * ADD COLUMN IF NOT EXISTS ; la reprise n'écrit que les lignes encore
--     NULL — ré-exécution = no-op. Bloc $precheck$ : refuse une colonne déjà
--     présente sous un autre type et l'absence de la table des relances.
--   * Colonne NULLABLE sans DEFAULT → métadonnée pure, pas de réécriture de
--     la table ; la reprise ne touche que les clients ayant refusé.
--   * Rien n'est supprimé.
--   * Transaction gérée par le runner (.squawk.toml : assume_in_transaction).
--   * Grants table-level existants (service_role, postgres) : couvrent la
--     nouvelle colonne, aucun GRANT ajouté.
--
-- ROLLBACK (documentation seule — NON exécuté) : 20261129_customer_cart_reminder_optout.down.sql
-- =============================================================================

SET LOCAL lock_timeout      = '5s';
SET LOCAL statement_timeout = '60s';

-- Pré-condition (lecture seule). ADD COLUMN IF NOT EXISTS ignorerait sans bruit
-- une colonne déjà là sous un autre type, et la reprise lit la table des relances.
DO $precheck$
DECLARE
  bad_type text;
BEGIN
  IF to_regclass('public.__abandoned_cart_emails') IS NULL THEN
    RAISE EXCEPTION 'ABORT: table public.__abandoned_cart_emails absente (reprise des refus impossible)';
  END IF;

  SELECT data_type
    INTO bad_type
    FROM information_schema.columns
   WHERE table_schema = 'public'
     AND table_name   = '___xtr_customer'
     AND column_name  = 'cst_cart_reminder_optout_at'
     AND data_type   <> 'timestamp with time zone';

  IF bad_type IS NOT NULL THEN
    RAISE EXCEPTION 'ABORT: cst_cart_reminder_optout_at déjà présente avec un autre type (%)', bad_type;
  END IF;
END
$precheck$;

ALTER TABLE public.___xtr_customer
  ADD COLUMN IF NOT EXISTS cst_cart_reminder_optout_at timestamptz NULL;

-- Reprise des refus donnés par le lien du mail (le plus ancien par client).
UPDATE public.___xtr_customer AS c
   SET cst_cart_reminder_optout_at = u.first_optout_at
  FROM (
        SELECT cst_id,
               COALESCE(min(unsubscribed_at), now()) AS first_optout_at
          FROM public.__abandoned_cart_emails
         WHERE status = 'unsubscribed'
         GROUP BY cst_id
       ) AS u
 WHERE c.cst_id = u.cst_id::text
   AND c.cst_cart_reminder_optout_at IS NULL;

COMMENT ON COLUMN public.___xtr_customer.cst_cart_reminder_optout_at IS
  'Date du refus des rappels de panier abandonné (lien du mail ou page Paramètres). '
  'NULL = le client reçoit les rappels. Indépendante du consentement marketing '
  '(cst_marketing_consent_at). Lue avant chaque envoi de rappel.';

-- =============================================================================
-- End of migration.
-- =============================================================================
