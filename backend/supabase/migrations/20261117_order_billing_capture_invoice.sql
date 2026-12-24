-- =============================================================================
-- Migration : facturation à l'expédition — ajustements, état d'encaissement,
--             numérotation continue des factures (mandat BM, 2026-11-17),
--             avoirs et documents figés (mandat NB, 2026-12-24)
-- Scope     : 4 tables nouvelles, 4 fonctions nouvelles, et des déclencheurs de
--             garde sur ___xtr_invoice et ___xtr_invoice_line. Aucune colonne
--             existante modifiée, aucune donnée existante touchée.
-- Statut    : PRÉPARÉE, NON APPLIQUÉE. Application = workflow manuel
--             « Apply Supabase migrations (manual) », par l'owner.
-- Forward-only. Retour arrière documentaire : .down.sql voisin.
-- =============================================================================
--
-- POURQUOI (décisions D26, D64 amendée, Marwane 2026-11-17) :
--   * la facture part à l'expédition, une fois l'encaissement Verifone réel
--     confirmé, avec les montants réels (moins cher : seul le montant réel est
--     encaissé ; plus cher : supplément payé à part, sur lien) ;
--   * l'ajustement et son motif sont inscrits sur la commande et sur la facture ;
--   * numérotation continue, sans trou.
--
-- MESURÉ (2026-11-17, base réelle, lecture seule) :
--   * ___xtr_invoice : 1 ligne, inv_id = '0' (ligne de remplissage legacy) ;
--     aucune facture n'a jamais été émise par le site. ___xtr_invoice_line : RLS
--     active, politique service_role seule (comme ___xtr_invoice).
--   * Montants de ___xtr_order / ___xtr_order_line : texte « 12.34 » ; HT et TVA
--     vides sur les commandes récentes : le backend calcule le HT.
--
-- NUMÉROTATION SANS TROU : un compteur par année, verrouillé FOR UPDATE dans la
-- même transaction que l'insertion de la facture et de ses lignes. Une erreur
-- annule tout, compteur compris : pas de trou. Pas de SEQUENCE (une séquence
-- n'est pas transactionnelle et laisse des trous). Le verrou sérialise aussi les
-- émissions : le contrôle « une seule facture par commande » se fait sous verrou,
-- sans index ajouté à la table legacy.
-- Format proposé : F<année>-<6 chiffres>, ex. F2026-000001 — à valider par le
-- comptable (docs/facturation/mentions-facture-a-valider.md).
--
-- AVOIRS (mandat NB) : même suite de numéros que les factures, montants
-- négatifs, lignes dans les mêmes tables. Le cumul des avoirs est vérifié sous
-- verrou : ni le TTC, ni le HT, ni la TVA, ni une quantité ne dépasse la facture.
-- Une clé d'idempotence rend le même avoir à une seconde demande identique.
--
-- DOCUMENT ÉMIS = INTANGIBLE : ni modification, ni suppression, ni ajout de
-- ligne, y compris par service_role. Un numéro F… n'entre dans ___xtr_invoice que
-- pendant son émission (dernier numéro du compteur, document pas encore scellé).
-- La ligne de remplissage legacy inv_id = '0' n'est pas concernée.
--
-- DROITS : RLS active et aucune politique pour anon/authenticated sur les
-- 4 tables ; les deux fonctions d'émission sont réservées à service_role (SECURITY DEFINER,
-- search_path fixé), comme les autres RPC de commande.
--
-- assume_in_transaction (squawk) : pas de BEGIN/COMMIT explicite.

SET lock_timeout = '5s';
SET statement_timeout = '30s';

-- 1. Ajustements de paiement d'une commande ---------------------------------
--    reduction  : moins cher (pièce ou port) — seul le montant réel est encaissé ;
--    supplement : plus cher — commande enfant payée sur lien (ord_parent).
CREATE TABLE IF NOT EXISTS public.__order_payment_adjustment (
  opa_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  opa_ord_id text NOT NULL,
  opa_kind text NOT NULL CHECK (opa_kind IN ('reduction', 'supplement')),
  opa_amount_ttc_cents bigint NOT NULL CHECK (opa_amount_ttc_cents > 0),
  opa_reason text NOT NULL CHECK (char_length(btrim(opa_reason)) BETWEEN 3 AND 500),
  opa_supplement_ord_id text NULL,
  opa_created_by text NULL,
  opa_created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT __order_payment_adjustment_supplement_child_chk
    CHECK ((opa_kind = 'supplement') = (opa_supplement_ord_id IS NOT NULL))
);
CREATE INDEX IF NOT EXISTS __order_payment_adjustment_ord_idx
  ON public.__order_payment_adjustment (opa_ord_id);
ALTER TABLE public.__order_payment_adjustment ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.__order_payment_adjustment FROM anon, authenticated;
COMMENT ON TABLE public.__order_payment_adjustment IS
  'Mandat BM : ajustements de paiement (réduction avant encaissement, supplément sur lien) et leur motif.';

-- 2. État d'encaissement d'une commande -------------------------------------
--    source manual        : relevé par l'owner dans le back-office Verifone ;
--    source paybox_direct : réservé à la lecture automatique (Paybox Direct,
--                           type 00017), non branchée — voir le rapport BM.
CREATE TABLE IF NOT EXISTS public.__order_capture_state (
  ocs_ord_id text PRIMARY KEY,
  ocs_state text NOT NULL
    CHECK (ocs_state IN ('authorized', 'captured', 'cancelled', 'refunded')),
  ocs_captured_amount_cents bigint NULL CHECK (ocs_captured_amount_cents >= 0),
  -- Moyen lu dans Verifone. Le site enregistre « credit_card » pour tout paiement
  -- Paybox : cette valeur ne prouve pas une carte. NULL = non renseigné.
  ocs_payment_means text NULL CHECK (ocs_payment_means IN ('card', 'paypal')),
  ocs_source text NOT NULL CHECK (ocs_source IN ('manual', 'paybox_direct')),
  ocs_checked_at timestamptz NOT NULL DEFAULT now(),
  ocs_updated_by text NULL,
  CONSTRAINT __order_capture_state_captured_amount_chk
    CHECK (ocs_state <> 'captured' OR ocs_captured_amount_cents IS NOT NULL)
);
ALTER TABLE public.__order_capture_state ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.__order_capture_state FROM anon, authenticated;
COMMENT ON TABLE public.__order_capture_state IS
  'Mandat BM : état d''encaissement Verifone par commande (autorisé, encaissé, annulé, remboursé) et montant encaissé.';

-- 3. Compteur de numérotation des factures ----------------------------------
CREATE TABLE IF NOT EXISTS public.__invoice_number_counter (
  inc_year bigint PRIMARY KEY CHECK (inc_year BETWEEN 2026 AND 2999),
  inc_last_number bigint NOT NULL CHECK (inc_last_number >= 0)
);
ALTER TABLE public.__invoice_number_counter ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.__invoice_number_counter
  FROM anon, authenticated, service_role;
GRANT SELECT ON TABLE public.__invoice_number_counter TO service_role;
COMMENT ON TABLE public.__invoice_number_counter IS
  'Mandat BM : dernier numéro de facture ou d''avoir émis par année ; modifié seulement par les fonctions d''émission.';

-- 4. Document émis : contenu figé d'une facture ou d'un avoir ----------------
--    Vendeur, adresses, dates et mentions tels qu'affichés le jour de
--    l'émission. Écrit en dernier par la fonction : il scelle le document.
CREATE TABLE IF NOT EXISTS public.__invoice_document (
  ind_inv_id text PRIMARY KEY CHECK (ind_inv_id ~ '^F[0-9]{4}-[0-9]{6,}$'),
  ind_kind text NOT NULL CHECK (ind_kind IN ('invoice', 'credit_note')),
  ind_ord_id text NOT NULL,
  ind_cst_id text NOT NULL,
  ind_origin_inv_id text NULL REFERENCES public.__invoice_document (ind_inv_id),
  ind_total_ttc_cents bigint NOT NULL,
  ind_total_ht_cents bigint NOT NULL,
  ind_tva_cents bigint NOT NULL,
  ind_snapshot jsonb NOT NULL,
  ind_credited_lines jsonb NULL,
  ind_idempotency_key text NULL
    CHECK (char_length(ind_idempotency_key) BETWEEN 8 AND 100),
  ind_created_by text NULL,
  ind_created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT __invoice_document_totals_chk
    CHECK (ind_total_ht_cents + ind_tva_cents = ind_total_ttc_cents),
  CONSTRAINT __invoice_document_kind_chk CHECK (
    (ind_kind = 'invoice' AND ind_total_ttc_cents > 0
      AND ind_total_ht_cents >= 0 AND ind_tva_cents >= 0
      AND ind_origin_inv_id IS NULL AND ind_credited_lines IS NULL)
    OR
    (ind_kind = 'credit_note' AND ind_total_ttc_cents < 0
      AND ind_total_ht_cents <= 0 AND ind_tva_cents <= 0
      AND ind_origin_inv_id IS NOT NULL AND ind_credited_lines IS NOT NULL
      AND ind_idempotency_key IS NOT NULL)
  )
);
CREATE UNIQUE INDEX IF NOT EXISTS __invoice_document_one_invoice_per_order_uq
  ON public.__invoice_document (ind_ord_id) WHERE ind_kind = 'invoice';
CREATE UNIQUE INDEX IF NOT EXISTS __invoice_document_idempotency_uq
  ON public.__invoice_document (ind_idempotency_key)
  WHERE ind_idempotency_key IS NOT NULL;
CREATE INDEX IF NOT EXISTS __invoice_document_ord_idx
  ON public.__invoice_document (ind_ord_id);
CREATE INDEX IF NOT EXISTS __invoice_document_origin_idx
  ON public.__invoice_document (ind_origin_inv_id);
ALTER TABLE public.__invoice_document ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.__invoice_document
  FROM anon, authenticated, service_role;
GRANT SELECT ON TABLE public.__invoice_document TO service_role;
COMMENT ON TABLE public.__invoice_document IS
  'Mandat NB : contenu figé des factures et avoirs émis ; écrit seulement par les fonctions d''émission, jamais modifié.';

-- 5. Garde : un document émis ne se modifie pas et ne s'efface pas ------------
CREATE OR REPLACE FUNCTION public.guard_issued_invoice()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = public, pg_temp
AS $$
DECLARE
  c_number constant text := '^F[0-9]{4}-[0-9]{6,}$';
  v_old text;
  v_new text;
BEGIN
  IF TG_OP = 'TRUNCATE' THEN
    IF EXISTS (SELECT 1 FROM public.__invoice_document) THEN
      RAISE EXCEPTION 'factures ou avoirs émis : vidage de % refusé', TG_TABLE_NAME
        USING ERRCODE = '23001';
    END IF;
    RETURN NULL;
  END IF;

  IF TG_OP <> 'INSERT' THEN
    v_old := CASE TG_TABLE_NAME
      WHEN '___xtr_invoice' THEN to_jsonb(OLD)->>'inv_id'
      WHEN '___xtr_invoice_line' THEN to_jsonb(OLD)->>'invl_inv_id'
      ELSE to_jsonb(OLD)->>'ind_inv_id'
    END;
    IF v_old ~ c_number THEN
      RAISE EXCEPTION 'document % émis : ni modification ni suppression', v_old
        USING ERRCODE = '23001';
    END IF;
    IF TG_OP = 'DELETE' THEN
      RETURN OLD;
    END IF;
  END IF;

  v_new := CASE TG_TABLE_NAME
    WHEN '___xtr_invoice' THEN to_jsonb(NEW)->>'inv_id'
    WHEN '___xtr_invoice_line' THEN to_jsonb(NEW)->>'invl_inv_id'
    ELSE to_jsonb(NEW)->>'ind_inv_id'
  END;
  -- Un numéro n'entre que pendant son émission : c'est le dernier du compteur
  -- et son document n'est pas encore scellé.
  IF v_new ~ c_number AND (
    EXISTS (SELECT 1 FROM public.__invoice_document WHERE ind_inv_id = v_new)
    OR NOT EXISTS (
      SELECT 1 FROM public.__invoice_number_counter
      WHERE inc_year = substr(v_new, 2, 4)::bigint
        AND 'F' || inc_year::text || '-' || lpad(inc_last_number::text, 6, '0') = v_new
    )
  ) THEN
    RAISE EXCEPTION 'numéro % : écriture réservée à l''émission', v_new
      USING ERRCODE = '23001';
  END IF;
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION public.guard_issued_invoice()
  FROM PUBLIC, anon, authenticated;
COMMENT ON FUNCTION public.guard_issued_invoice() IS
  'Mandat NB : refuse toute modification, suppression ou ajout sur une facture ou un avoir émis.';

DROP TRIGGER IF EXISTS guard_issued_invoice_row ON public.___xtr_invoice;
CREATE TRIGGER guard_issued_invoice_row
  BEFORE INSERT OR UPDATE OR DELETE ON public.___xtr_invoice
  FOR EACH ROW EXECUTE FUNCTION public.guard_issued_invoice();
DROP TRIGGER IF EXISTS guard_issued_invoice_truncate ON public.___xtr_invoice;
CREATE TRIGGER guard_issued_invoice_truncate
  BEFORE TRUNCATE ON public.___xtr_invoice
  FOR EACH STATEMENT EXECUTE FUNCTION public.guard_issued_invoice();

DROP TRIGGER IF EXISTS guard_issued_invoice_row ON public.___xtr_invoice_line;
CREATE TRIGGER guard_issued_invoice_row
  BEFORE INSERT OR UPDATE OR DELETE ON public.___xtr_invoice_line
  FOR EACH ROW EXECUTE FUNCTION public.guard_issued_invoice();
DROP TRIGGER IF EXISTS guard_issued_invoice_truncate ON public.___xtr_invoice_line;
CREATE TRIGGER guard_issued_invoice_truncate
  BEFORE TRUNCATE ON public.___xtr_invoice_line
  FOR EACH STATEMENT EXECUTE FUNCTION public.guard_issued_invoice();

DROP TRIGGER IF EXISTS guard_issued_invoice_row ON public.__invoice_document;
CREATE TRIGGER guard_issued_invoice_row
  BEFORE INSERT OR UPDATE OR DELETE ON public.__invoice_document
  FOR EACH ROW EXECUTE FUNCTION public.guard_issued_invoice();
DROP TRIGGER IF EXISTS guard_issued_invoice_truncate ON public.__invoice_document;
CREATE TRIGGER guard_issued_invoice_truncate
  BEFORE TRUNCATE ON public.__invoice_document
  FOR EACH STATEMENT EXECUTE FUNCTION public.guard_issued_invoice();

-- 6. Écriture d'un document sous le numéro suivant ---------------------------
--    Partie commune aux factures et aux avoirs, appelée dans leur transaction.
--    Réservée au propriétaire : aucun rôle de l'API ne l'exécute.
CREATE OR REPLACE FUNCTION public.write_billing_document(
  p_kind text,
  p_origin_inv_id text,
  p_ord_id text,
  p_cst_id text,
  p_invoice jsonb,
  p_lines jsonb,
  p_document jsonb
)
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_at timestamptz;
  v_now timestamp;
  v_year bigint;
  v_last bigint;
  v_inv_id text;
BEGIN
  IF p_lines IS NULL OR jsonb_typeof(p_lines) <> 'array'
     OR jsonb_array_length(p_lines) = 0 THEN
    RAISE EXCEPTION 'au moins une ligne requise' USING ERRCODE = '22023';
  END IF;
  IF jsonb_typeof(p_document->'ind_snapshot') IS DISTINCT FROM 'object' THEN
    RAISE EXCEPTION 'contenu figé du document requis' USING ERRCODE = '22023';
  END IF;
  -- Le total est la somme des lignes TTC, port compris.
  IF (SELECT sum((l->>'invl_art_price_sell_ttc')::numeric)
      FROM jsonb_array_elements(p_lines) AS l)
     IS DISTINCT FROM (p_invoice->>'inv_total_ttc')::numeric THEN
    RAISE EXCEPTION 'total TTC différent de la somme des lignes'
      USING ERRCODE = '22023';
  END IF;

  -- Date et année lues sous verrou, pas au début de la transaction : une
  -- émission qui a attendu ne porte pas une date antérieure au numéro précédent.
  PERFORM pg_advisory_xact_lock(hashtextextended('write_billing_document', 0));
  v_at := clock_timestamp();
  v_now := v_at AT TIME ZONE 'Europe/Paris';
  v_year := extract(year FROM v_now)::bigint;

  -- Numéro suivant : la ligne du compteur reste verrouillée jusqu'au COMMIT.
  -- Une erreur plus loin annule aussi cet incrément : pas de numéro perdu.
  INSERT INTO public.__invoice_number_counter AS c (inc_year, inc_last_number)
  VALUES (v_year, 1)
  ON CONFLICT (inc_year)
    DO UPDATE SET inc_last_number = c.inc_last_number + 1
  RETURNING c.inc_last_number INTO v_last;
  v_inv_id := 'F' || v_year::text || '-' || lpad(v_last::text, 6, '0');

  INSERT INTO public.___xtr_invoice (
    inv_id, inv_ord_id, inv_cst_id, inv_cba_id, inv_cda_id, inv_date,
    inv_amount_ht, inv_amount_ttc, inv_deposit_ht, inv_deposit_ttc,
    inv_shipping_fee_ht, inv_shipping_fee_ttc, inv_total_ht, inv_total_ttc,
    inv_tva, inv_info
  ) VALUES (
    v_inv_id, p_ord_id, p_cst_id, p_invoice->>'inv_cba_id',
    p_invoice->>'inv_cda_id', to_char(v_now, 'YYYY-MM-DD HH24:MI:SS'),
    p_invoice->>'inv_amount_ht', p_invoice->>'inv_amount_ttc',
    p_invoice->>'inv_deposit_ht', p_invoice->>'inv_deposit_ttc',
    p_invoice->>'inv_shipping_fee_ht', p_invoice->>'inv_shipping_fee_ttc',
    p_invoice->>'inv_total_ht', p_invoice->>'inv_total_ttc',
    p_invoice->>'inv_tva', p_invoice->>'inv_info'
  );

  INSERT INTO public.___xtr_invoice_line (
    invl_id, invl_inv_id, invl_pg_id, invl_pg_name, invl_pm_name,
    invl_art_ref, invl_art_quantity,
    invl_art_price_sell_unit_ht, invl_art_price_sell_unit_ttc,
    invl_art_price_sell_ht, invl_art_price_sell_ttc,
    invl_art_deposit_unit_ht, invl_art_deposit_unit_ttc,
    invl_art_deposit_ht, invl_art_deposit_ttc
  )
  SELECT
    v_inv_id || '-L' || lpad(e.rang::text, 3, '0'), v_inv_id,
    e.l->>'invl_pg_id', e.l->>'invl_pg_name', e.l->>'invl_pm_name',
    e.l->>'invl_art_ref', e.l->>'invl_art_quantity',
    e.l->>'invl_art_price_sell_unit_ht', e.l->>'invl_art_price_sell_unit_ttc',
    e.l->>'invl_art_price_sell_ht', e.l->>'invl_art_price_sell_ttc',
    e.l->>'invl_art_deposit_unit_ht', e.l->>'invl_art_deposit_unit_ttc',
    e.l->>'invl_art_deposit_ht', e.l->>'invl_art_deposit_ttc'
  FROM jsonb_array_elements(p_lines) WITH ORDINALITY AS e(l, rang);

  -- Scelle le document : la garde refuse toute écriture après cette ligne.
  INSERT INTO public.__invoice_document (
    ind_inv_id, ind_kind, ind_ord_id, ind_cst_id, ind_origin_inv_id,
    ind_total_ttc_cents, ind_total_ht_cents, ind_tva_cents,
    ind_snapshot, ind_credited_lines, ind_idempotency_key, ind_created_by,
    ind_created_at
  ) VALUES (
    v_inv_id, p_kind, p_ord_id, p_cst_id, p_origin_inv_id,
    ((p_invoice->>'inv_total_ttc')::numeric * 100)::bigint,
    ((p_invoice->>'inv_total_ht')::numeric * 100)::bigint,
    ((p_invoice->>'inv_tva')::numeric * 100)::bigint,
    p_document->'ind_snapshot',
    CASE WHEN p_kind = 'credit_note' THEN p_document->'ind_credited_lines' END,
    p_document->>'ind_idempotency_key',
    p_document->>'ind_created_by',
    v_at
  );
  RETURN v_inv_id;
END;
$$;
REVOKE ALL ON FUNCTION public.write_billing_document(text, text, text, text, jsonb, jsonb, jsonb)
  FROM PUBLIC, anon, authenticated, service_role;
COMMENT ON FUNCTION public.write_billing_document(text, text, text, text, jsonb, jsonb, jsonb) IS
  'Mandat NB : écrit une facture ou un avoir sous le numéro suivant ; interne aux fonctions d''émission.';

-- 7. Émission atomique d'une facture ----------------------------------------
--    Le backend calcule les montants (OrderBillingService, testé) ; la base
--    attribue le numéro, revérifie les conditions et insère tout d'un bloc.
CREATE OR REPLACE FUNCTION public.issue_order_invoice_atomic(
  p_invoice jsonb,
  p_lines jsonb,
  p_document jsonb
)
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_ord_id text := p_invoice->>'inv_ord_id';
  v_cst_id text;
BEGIN
  -- Conditions D64 revérifiées en base : payée, expédiée, encaissement confirmé.
  -- La ligne de la commande est verrouillée : deux émissions de la même commande
  -- passent l'une après l'autre.
  SELECT ord_cst_id INTO v_cst_id
  FROM public.___xtr_order
  WHERE ord_id = v_ord_id AND ord_is_pay = '1' AND ord_date_ship IS NOT NULL
  FOR UPDATE;
  IF v_cst_id IS NULL THEN
    RAISE EXCEPTION 'commande % non payée ou non expédiée', v_ord_id
      USING ERRCODE = 'P0001';
  END IF;
  IF EXISTS (SELECT 1 FROM public.___xtr_invoice WHERE inv_ord_id = v_ord_id) THEN
    RAISE EXCEPTION 'facture déjà émise pour la commande %', v_ord_id
      USING ERRCODE = '23505';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM public.__order_capture_state
    WHERE ocs_ord_id = v_ord_id AND ocs_state = 'captured'
  ) THEN
    RAISE EXCEPTION 'encaissement non confirmé pour la commande %', v_ord_id
      USING ERRCODE = 'P0001';
  END IF;

  RETURN public.write_billing_document(
    'invoice', NULL, v_ord_id, v_cst_id, p_invoice, p_lines, p_document
  );
END;
$$;
REVOKE ALL ON FUNCTION public.issue_order_invoice_atomic(jsonb, jsonb, jsonb)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.issue_order_invoice_atomic(jsonb, jsonb, jsonb)
  TO service_role;
COMMENT ON FUNCTION public.issue_order_invoice_atomic(jsonb, jsonb, jsonb) IS
  'Mandat BM : émet une facture (numéro continu F<année>-NNNNNN) pour une commande payée, expédiée et encaissée ; une seule par commande.';

-- 8. Émission atomique d'un avoir -------------------------------------------
--    p_document : ind_snapshot, ind_credited_lines [{lineId, quantity}],
--    ind_idempotency_key, ind_created_by, previous_count (nombre d'avoirs que le
--    backend a pris en compte dans son calcul).
CREATE OR REPLACE FUNCTION public.issue_credit_note_atomic(
  p_origin_inv_id text,
  p_invoice jsonb,
  p_lines jsonb,
  p_document jsonb
)
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_key text := p_document->>'ind_idempotency_key';
  v_origin public.__invoice_document%ROWTYPE;
  v_known public.__invoice_document%ROWTYPE;
  v_ttc bigint := ((p_invoice->>'inv_total_ttc')::numeric * 100)::bigint;
  v_ht bigint := ((p_invoice->>'inv_total_ht')::numeric * 100)::bigint;
  v_tva bigint := ((p_invoice->>'inv_tva')::numeric * 100)::bigint;
  v_previous bigint;
BEGIN
  -- Verrou sur la facture : ses avoirs s'émettent l'un après l'autre.
  SELECT * INTO v_origin
  FROM public.__invoice_document
  WHERE ind_inv_id = p_origin_inv_id AND ind_kind = 'invoice'
  FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'facture % introuvable : pas d''avoir sans facture', p_origin_inv_id
      USING ERRCODE = 'P0001';
  END IF;

  -- Même demande déjà servie : même numéro, rien de nouveau.
  SELECT * INTO v_known
  FROM public.__invoice_document
  WHERE ind_idempotency_key = v_key;
  IF FOUND THEN
    IF v_known.ind_origin_inv_id = p_origin_inv_id
       AND v_known.ind_total_ttc_cents = v_ttc
       AND v_known.ind_credited_lines = p_document->'ind_credited_lines'
       AND v_known.ind_snapshot->'credit' = p_document->'ind_snapshot'->'credit' THEN
      RETURN v_known.ind_inv_id;
    END IF;
    RAISE EXCEPTION 'demande d''avoir déjà servie avec un autre contenu (%)', v_known.ind_inv_id
      USING ERRCODE = '23505';
  END IF;

  SELECT count(*),
         v_ttc + v_origin.ind_total_ttc_cents + coalesce(sum(ind_total_ttc_cents), 0),
         v_ht + v_origin.ind_total_ht_cents + coalesce(sum(ind_total_ht_cents), 0),
         v_tva + v_origin.ind_tva_cents + coalesce(sum(ind_tva_cents), 0)
  INTO v_previous, v_ttc, v_ht, v_tva
  FROM public.__invoice_document
  WHERE ind_origin_inv_id = p_origin_inv_id;

  -- Un autre avoir est passé entre le calcul et l'émission : à recalculer.
  IF v_previous IS DISTINCT FROM (p_document->>'previous_count')::bigint THEN
    RAISE EXCEPTION 'avoirs de la facture % modifiés entre-temps', p_origin_inv_id
      USING ERRCODE = 'NB409';
  END IF;
  -- v_ttc, v_ht, v_tva : reste de la facture après cet avoir. Aucun n'est négatif
  -- et HT + TVA = TTC : un avoir qui solde le TTC solde donc aussi le HT et la TVA.
  IF v_ttc < 0 OR v_ht < 0 OR v_tva < 0 THEN
    RAISE EXCEPTION 'cumul des avoirs supérieur à la facture %', p_origin_inv_id
      USING ERRCODE = 'P0001';
  END IF;

  -- Quantités : chaque ligne citée existe et n'est pas dépassée, avoirs compris.
  IF EXISTS (
    SELECT 1
    FROM (
      SELECT c->>'lineId' AS line_id, sum((c->>'quantity')::bigint) AS credited,
             min((c->>'quantity')::bigint) AS smallest
      FROM (
        SELECT jsonb_array_elements(p_document->'ind_credited_lines') AS c
        UNION ALL
        SELECT jsonb_array_elements(d.ind_credited_lines)
        FROM public.__invoice_document d
        WHERE d.ind_origin_inv_id = p_origin_inv_id
      ) AS cited
      GROUP BY 1
    ) AS total
    LEFT JOIN public.___xtr_invoice_line l
      ON l.invl_id = total.line_id AND l.invl_inv_id = p_origin_inv_id
    WHERE l.invl_id IS NULL
       OR total.smallest <= 0
       OR total.credited > l.invl_art_quantity::bigint
  ) THEN
    RAISE EXCEPTION 'quantité d''avoir supérieure à la facture %, ou ligne inconnue', p_origin_inv_id
      USING ERRCODE = 'P0001';
  END IF;

  -- Commande et client : ceux de la facture, jamais ceux de la demande.
  RETURN public.write_billing_document(
    'credit_note', p_origin_inv_id, v_origin.ind_ord_id, v_origin.ind_cst_id,
    p_invoice, p_lines, p_document
  );
END;
$$;
REVOKE ALL ON FUNCTION public.issue_credit_note_atomic(text, jsonb, jsonb, jsonb)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.issue_credit_note_atomic(text, jsonb, jsonb, jsonb)
  TO service_role;
COMMENT ON FUNCTION public.issue_credit_note_atomic(text, jsonb, jsonb, jsonb) IS
  'Mandat NB : émet un avoir sur une facture émise, même suite de numéros ; cumul borné par la facture, idempotent par clé.';
