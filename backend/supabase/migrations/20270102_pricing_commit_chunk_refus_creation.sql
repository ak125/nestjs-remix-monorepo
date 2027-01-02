-- ============================================================================
-- Pricing Control Plane V1 — un prix n'est remplacé que s'il est celui du calcul
-- ----------------------------------------------------------------------------
-- POURQUOI : pricing_commit_chunk cherche la ligne par pièce (pri_piece_id_i,
--   pri_type) et ignore p_rows.operation. Une ligne calculée comme première offre
--   (operation = 'INSERT') remplaçait donc un prix déjà en place : pièce retrouvée
--   seulement par sa référence au catalogue, prix créé entre le calcul et
--   l'écriture, ou deux lignes d'un même fichier pour la même pièce. Le contrôle
--   de variation (30 %), la marge en place et les frais n'étaient pas appliqués.
--
--   De même, un prix modifié entre le calcul et l'écriture était remplacé sans que
--   la variation soit mesurée sur le prix réellement remplacé.
--
-- QUOI : une ligne est refusée, sans historique ni écriture, et comptée dans la clé
--   'conflicts' (ajoutée ; 'committed', 'skipped' et 'missing' inchangées) quand :
--     - elle annonce 'INSERT' et la pièce a déjà un prix ;
--     - elle annonce 'UPDATE' et la pièce n'a pas de prix ;
--     - son opération n'est ni 'INSERT' ni 'UPDATE' ;
--     - elle annonce 'UPDATE' et l'état attendu (p_rows.expected : achat, marge,
--       vente, frais de port, frais supplémentaires, TVA) est absent ou diffère de
--       la ligne verrouillée.
--   Le reste du corps est celui de 20261117_pricing_commit_chunk_frs_date_from.sql.
--   Les prix MANUAL_OVERRIDE / FROZEN restent comptés dans 'skipped'.
--
-- SÛRETÉ : CREATE OR REPLACE à signature identique, droits et search_path
--   conservés, aucune donnée modifiée. Le backend antérieur n'envoie pas
--   'expected' : ses mises à jour sont refusées, pas écrites sans contrôle. Le
--   nouveau backend s'arrête si la fonction ne renvoie pas la version de contrôle
--   attendue dans 'checks' (migration absente, annulée ou autre version). 30 s suffisent : aucune table
--   n'est lue ni verrouillée.
--
-- PRÉPARÉE, NON APPLIQUÉE. Zone prix : accord de Marwane requis.
-- RETOUR : 20270102_pricing_commit_chunk_refus_creation.down.sql.
-- ============================================================================

SET LOCAL lock_timeout = '2s';
SET LOCAL statement_timeout = '30s';

CREATE OR REPLACE FUNCTION pricing_commit_chunk(
  p_batch_id  UUID,
  p_chunk_id  UUID,
  p_supplier  TEXT,
  p_operator  TEXT,
  p_rows      JSONB,
  p_activate  BOOLEAN DEFAULT false   -- false = PENDING (cost only, not sellable)
) RETURNS JSONB
LANGUAGE plpgsql
SET search_path TO 'public'
AS $$
DECLARE
  v_row        JSONB;
  v_existing   pieces_price%ROWTYPE;
  v_committed  BIGINT := 0;
  v_skipped    BIGINT := 0;
  v_missing    BIGINT := 0;
  v_conflicts  BIGINT := 0;
  v_new_dispo  TEXT;
  v_pri_ref    TEXT;
  v_frs        TEXT;
  v_date_from  TEXT;
  v_expected   JSONB;
BEGIN
  -- Serialize concurrent chunk writes for the same supplier (released at tx end).
  PERFORM pg_advisory_xact_lock(hashtext(coalesce(p_supplier, 'pricing')));

  UPDATE price_import_batch_chunks SET status = 'COMMITTING' WHERE chunk_id = p_chunk_id;

  FOR v_row IN SELECT * FROM jsonb_array_elements(p_rows)
  LOOP
    -- Fournisseur réel et date du tarif portés par la ligne (NULL si absents).
    v_frs       := NULLIF(v_row->>'frs', '');
    v_date_from := NULLIF(v_row->>'date_from', '');

    SELECT * INTO v_existing
    FROM pieces_price
    WHERE pri_piece_id_i = (v_row->>'piece_id_i')::BIGINT
      AND pri_type = coalesce(v_row->>'pri_type', '0')
    FOR UPDATE;

    IF FOUND THEN
      -- UPDATE (re-price). Never touch manually-set / frozen prices.
      IF v_existing.pricing_state IN ('MANUAL_OVERRIDE', 'FROZEN') THEN
        v_skipped := v_skipped + 1;
        CONTINUE;
      END IF;

      -- Le contrôle de variation, la marge et les frais ne valent que pour le prix
      -- lu au calcul. Création annoncée, état attendu absent ou prix changé depuis :
      -- la ligne est refusée et comptée, rien n'est écrit.
      v_expected := v_row->'expected';
      IF v_row->>'operation' IS DISTINCT FROM 'UPDATE'
        OR jsonb_typeof(v_expected) IS DISTINCT FROM 'object'
        OR (v_expected->>'achat_ht')::NUMERIC      IS DISTINCT FROM v_existing.pri_achat_ht_n
        OR (v_expected->>'marge')::NUMERIC         IS DISTINCT FROM v_existing.pri_marge_n
        OR (v_expected->>'vente_ht')::NUMERIC      IS DISTINCT FROM v_existing.pri_vente_ht_n
        OR (v_expected->>'frais_port_ht')::NUMERIC IS DISTINCT FROM v_existing.pri_frais_port_ht_n
        OR (v_expected->>'frais_supp_ht')::NUMERIC IS DISTINCT FROM v_existing.pri_frais_supp_ht_n
        OR (v_expected->>'tva')::NUMERIC           IS DISTINCT FROM v_existing.pri_tva_n
      THEN
        v_conflicts := v_conflicts + 1;
        CONTINUE;
      END IF;

      -- ACTIVATE → '1'; PENDING → preserve existing dispo (cost-only, no sellability change).
      v_new_dispo := CASE WHEN p_activate THEN '1' ELSE v_existing.pri_dispo END;

      INSERT INTO pieces_price_history (
        batch_id, chunk_id, pri_piece_id_i, pri_type, operation,
        old_gros_ht, new_gros_ht, old_remise, new_remise,
        old_achat_ht, new_achat_ht, old_marge, new_marge,
        old_vente_ht, new_vente_ht, old_vente_ttc, new_vente_ttc,
        old_dispo, new_dispo,
        old_frs, new_frs, old_date_from, new_date_from
      ) VALUES (
        p_batch_id, p_chunk_id, v_existing.pri_piece_id_i, v_existing.pri_type, 'UPDATE',
        v_existing.pri_gros_ht_n,  (v_row->>'gros_ht')::NUMERIC,
        v_existing.pri_remise_n,   (v_row->>'remise')::NUMERIC,
        v_existing.pri_achat_ht_n, (v_row->>'achat_ht')::NUMERIC,
        v_existing.pri_marge_n,    (v_row->>'marge')::NUMERIC,
        v_existing.pri_vente_ht_n, (v_row->>'vente_ht')::NUMERIC,
        v_existing.pri_vente_ttc_n,(v_row->>'vente_ttc')::NUMERIC,
        v_existing.pri_dispo,      v_new_dispo,
        v_existing.pri_frs,        v_frs,
        v_existing.pri_date_from,  v_date_from
      );

      -- pri_ref intentionally preserved on re-price (do not rewrite an existing row's reference).
      UPDATE pieces_price SET
        pri_gros_ht_n   = (v_row->>'gros_ht')::NUMERIC,   pri_gros_ht   = (v_row->>'gros_ht'),
        pri_remise_n    = (v_row->>'remise')::NUMERIC,    pri_remise    = (v_row->>'remise'),
        pri_achat_ht_n  = (v_row->>'achat_ht')::NUMERIC,  pri_achat_ht  = (v_row->>'achat_ht'),
        pri_marge_n     = (v_row->>'marge')::NUMERIC,     pri_marge     = (v_row->>'marge'),
        pri_vente_ht_n  = (v_row->>'vente_ht')::NUMERIC,  pri_vente_ht  = (v_row->>'vente_ht'),
        pri_vente_ttc_n = (v_row->>'vente_ttc')::NUMERIC, pri_vente_ttc = (v_row->>'vente_ttc'),
        pri_dispo = v_new_dispo,  -- ACTIVATE='1' ; PENDING=preserved (cost-only re-price)
        pri_frs       = coalesce(v_frs, v_existing.pri_frs),
        pri_date_from = coalesce(v_date_from, v_existing.pri_date_from),
        pricing_updated_by = p_operator,
        pricing_updated_source = 'import:' || p_batch_id::text
      WHERE pri_piece_id_i = v_existing.pri_piece_id_i
        AND pri_type = v_existing.pri_type;
    ELSE
      -- Mise à jour annoncée alors que le prix a disparu, ou opération inconnue :
      -- refusée et comptée, jamais transformée en création.
      IF v_row->>'operation' IS DISTINCT FROM 'INSERT' THEN
        v_conflicts := v_conflicts + 1;
        CONTINUE;
      END IF;

      -- INSERT (recovery): the catalog piece exists but lost its price row.
      -- ACTIVATE → '1' (sellable) ; PENDING → '0' (non-sellable) + reason.
      v_new_dispo := CASE WHEN p_activate THEN '1' ELSE '0' END;

      -- pri_ref = imported supplier ref if carried in the payload, else the
      -- canonical catalog reference (pieces.piece_ref). Required by the dispo
      -- activation resolver (it matches pieces_price BY pri_ref).
      v_pri_ref := COALESCE(
        NULLIF(v_row->>'ref', ''),
        (SELECT p.piece_ref FROM pieces p WHERE p.piece_id = (v_row->>'piece_id_i')::int)
      );

      INSERT INTO pieces_price_history (
        batch_id, chunk_id, pri_piece_id_i, pri_type, operation,
        new_gros_ht, new_remise, new_achat_ht, new_marge, new_vente_ht, new_vente_ttc, new_dispo,
        new_frs, new_date_from
      ) VALUES (
        p_batch_id, p_chunk_id, (v_row->>'piece_id_i')::BIGINT, coalesce(v_row->>'pri_type','0'), 'INSERT',
        (v_row->>'gros_ht')::NUMERIC, (v_row->>'remise')::NUMERIC, (v_row->>'achat_ht')::NUMERIC,
        (v_row->>'marge')::NUMERIC, (v_row->>'vente_ht')::NUMERIC, (v_row->>'vente_ttc')::NUMERIC, v_new_dispo,
        v_frs, v_date_from
      );

      INSERT INTO pieces_price (
        pri_piece_id, pri_piece_id_i, pri_type, pri_pm_id, pri_ref,
        pri_gros_ht, pri_gros_ht_n, pri_remise, pri_remise_n,
        pri_achat_ht, pri_achat_ht_n, pri_marge, pri_marge_n,
        pri_vente_ht, pri_vente_ht_n, pri_vente_ttc, pri_vente_ttc_n,
        pri_dispo, pri_frs, pri_date_from,
        pricing_state, pricing_state_reason, pricing_updated_by, pricing_updated_source
      ) VALUES (
        (v_row->>'piece_id_i'), (v_row->>'piece_id_i')::BIGINT, coalesce(v_row->>'pri_type','0'), (v_row->>'pm_id'), v_pri_ref,
        (v_row->>'gros_ht'), (v_row->>'gros_ht')::NUMERIC, (v_row->>'remise'), (v_row->>'remise')::NUMERIC,
        (v_row->>'achat_ht'), (v_row->>'achat_ht')::NUMERIC, (v_row->>'marge'), (v_row->>'marge')::NUMERIC,
        (v_row->>'vente_ht'), (v_row->>'vente_ht')::NUMERIC, (v_row->>'vente_ttc'), (v_row->>'vente_ttc')::NUMERIC,
        v_new_dispo, v_frs, v_date_from,
        'ACTIVE',
        CASE WHEN p_activate THEN NULL ELSE 'pending_stock_check' END,
        p_operator, 'import:' || p_batch_id::text
      );
    END IF;

    v_committed := v_committed + 1;
  END LOOP;

  UPDATE price_import_batch_chunks SET status = 'COMMITTED' WHERE chunk_id = p_chunk_id;

  RETURN jsonb_build_object('committed', v_committed, 'skipped', v_skipped, 'missing', v_missing, 'conflicts', v_conflicts, 'checks', 'expected-price-state.v1');
EXCEPTION WHEN OTHERS THEN
  UPDATE price_import_batch_chunks SET status = 'FAILED' WHERE chunk_id = p_chunk_id;
  RAISE;
END;
$$;

COMMENT ON FUNCTION pricing_commit_chunk(uuid, uuid, text, text, jsonb, boolean) IS
  'Pricing Control Plane V1 atomic chunk commit. p_activate=false (default) = PENDING (cost only: INSERT pri_dispo=0 + pending_stock_check, UPDATE preserves dispo); p_activate=true = activate (pri_dispo=1). INSERT persists pri_ref = COALESCE(payload ref, pieces.piece_ref). Writes pri_frs = payload frs and pri_date_from = payload date_from on committed rows only (kept when absent), traced in pieces_price_history old/new_frs and old/new_date_from (20261117). A row whose operation does not match the locked price row, or whose expected price state differs from it, is refused and counted in conflicts (20270102).';
