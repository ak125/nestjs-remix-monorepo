/**
 * Commande fictive de référence du mandat NB : 2 × 48,00 + 39,90 + port 9,90 =
 * 145,80 € TTC. Aucune donnée de client : nom, adresse et références inventés.
 */
import {
  TVA_RATE_PERCENT,
  buildCreditNoteDraft,
  buildInvoiceDraft,
  type BillingLineRow,
  type BillingOrderRow,
  type CreditedLine,
  type InvoiceLineDraft,
  type InvoiceLineRow,
} from '../../../src/modules/orders/services/order-billing.calc';
import type {
  DocumentRow,
  DocumentSnapshot,
} from '../../../src/modules/orders/services/billing-document';
import { sellerIdentity } from '../../../src/modules/orders/services/seller-identity';

export const INVOICE_NUMBER = 'F2026-000001';
export const CREDIT_NUMBER = 'F2026-000002';

/** Commande de référence ; `discUnit` = prix du disque (48,00 par défaut). */
export function exampleOrder(discUnit = 48): {
  order: BillingOrderRow;
  lines: BillingLineRow[];
} {
  const discs = discUnit * 2;
  return {
    order: {
      ord_id: 'EXEMPLE-1001',
      ord_cst_id: 'CLIENT-EXEMPLE',
      ord_cba_id: null,
      ord_cda_id: null,
      ord_amount_ttc: (discs + 39.9).toFixed(2),
      ord_deposit_ttc: '0.00',
      ord_shipping_fee_ttc: '9.90',
      ord_total_ttc: (discs + 49.8).toFixed(2),
    },
    lines: [
      {
        orl_id: 'EXEMPLE-1001-L001',
        orl_pg_name: 'Disque de frein',
        orl_pm_name: 'Marque Exemple',
        orl_art_ref: 'DF-0001',
        orl_art_quantity: '2',
        orl_art_price_sell_unit_ttc: discUnit.toFixed(2),
        orl_art_price_sell_ttc: discs.toFixed(2),
      },
      {
        orl_id: 'EXEMPLE-1001-L002',
        orl_pg_name: 'Plaquettes de frein',
        orl_pm_name: 'Marque Exemple',
        orl_art_ref: 'PF-0002',
        orl_art_quantity: '1',
        orl_art_price_sell_unit_ttc: '39.90',
        orl_art_price_sell_ttc: '39.90',
      },
    ],
  };
}

export const exampleSnapshot: DocumentSnapshot = {
  seller: sellerIdentity(),
  billing: {
    name: 'Camille Exemple',
    address: '1 rue du Modèle',
    addressLine2: '',
    zipCode: '75000',
    city: 'Ville-Exemple',
    country: 'France',
  },
  delivery: {
    name: 'Camille Exemple',
    address: '2 rue du Colis',
    addressLine2: '',
    zipCode: '75000',
    city: 'Ville-Exemple',
    country: 'France',
  },
  vatRatePercent: TVA_RATE_PERCENT,
  orderDate: '2026-12-22T09:00:00Z',
  shippedAt: '2026-12-24T09:00:00Z',
  paidAt: '2026-12-22T09:05:00Z',
  paymentMeans: 'card',
};

/** Lignes telles que la base les rend : identifiant de ligne ajouté. */
export function issuedLines(
  number: string,
  lines: InvoiceLineDraft[],
): InvoiceLineRow[] {
  return lines.map((l, i) => ({
    ...l,
    invl_id: `${number}-L${String(i + 1).padStart(3, '0')}`,
  }));
}

const toCents = (text: string) => Math.round(Number(text) * 100);

export function exampleInvoice(discUnit = 48): {
  doc: DocumentRow;
  lines: InvoiceLineRow[];
} {
  const draft = buildInvoiceDraft({
    ...exampleOrder(discUnit),
    adjustments: [],
    paidSupplements: [],
    capturedCents: Math.round(discUnit * 200) + 4980,
  });
  return {
    doc: {
      ind_inv_id: INVOICE_NUMBER,
      ind_kind: 'invoice',
      ind_ord_id: 'EXEMPLE-1001',
      ind_cst_id: 'CLIENT-EXEMPLE',
      ind_origin_inv_id: null,
      ind_total_ttc_cents: toCents(draft.invoice.inv_total_ttc),
      ind_total_ht_cents: toCents(draft.invoice.inv_total_ht),
      ind_tva_cents: toCents(draft.invoice.inv_tva),
      ind_snapshot: exampleSnapshot,
      ind_credited_lines: null,
      ind_idempotency_key: null,
      ind_created_at: '2026-12-24T09:30:00Z',
    },
    lines: issuedLines(INVOICE_NUMBER, draft.lines),
  };
}

/** Avoir sur la facture de référence ; par défaut, les plaquettes. */
export function exampleCredit(
  request: CreditedLine[] | null = [
    { lineId: `${INVOICE_NUMBER}-L002`, quantity: 1 },
  ],
): { doc: DocumentRow; lines: InvoiceLineRow[] } {
  const { doc, lines } = exampleInvoice();
  const draft = buildCreditNoteDraft({
    invoiceNumber: INVOICE_NUMBER,
    totals: {
      ttcCents: doc.ind_total_ttc_cents,
      htCents: doc.ind_total_ht_cents,
      tvaCents: doc.ind_tva_cents,
    },
    lines,
    previous: [],
    request,
    reason: 'pièce retournée',
  });
  return {
    doc: {
      ...doc,
      ind_inv_id: CREDIT_NUMBER,
      ind_kind: 'credit_note',
      ind_origin_inv_id: INVOICE_NUMBER,
      ind_total_ttc_cents: toCents(draft.invoice.inv_total_ttc),
      ind_total_ht_cents: toCents(draft.invoice.inv_total_ht),
      ind_tva_cents: toCents(draft.invoice.inv_tva),
      ind_snapshot: {
        ...doc.ind_snapshot,
        credit: {
          originDate: doc.ind_created_at,
          settles: draft.settles,
          reason: 'pièce retournée',
          refundedOn: '2026-12-30',
          refundMeans: 'card',
        },
      },
      ind_credited_lines: draft.creditedLines,
      ind_idempotency_key: '00000000-0000-4000-8000-000000000001',
      ind_created_at: '2026-12-30T10:00:00Z',
    },
    lines: issuedLines(CREDIT_NUMBER, draft.lines),
  };
}
