/**
 * Mandat NB — contenu d'une facture ou d'un avoir, prêt à afficher.
 *
 * Une seule vue pour le PDF et pour la page du compte : mêmes libellés, mêmes
 * montants. Elle est construite depuis ce qui a été figé à l'émission
 * (`__invoice_document`, lignes de la facture), jamais depuis la commande.
 */
import { textFromCents, type InvoiceLineDraft } from './order-billing.calc';
import type { SellerIdentity } from './seller-identity';

export type PaymentMeans = 'card' | 'paypal' | 'transfer';

export interface FrozenAddress {
  name: string;
  address: string;
  addressLine2: string;
  zipCode: string;
  city: string;
  country: string;
}

/** Colonne `ind_snapshot` : tout ce que le document affiche hors montants. */
export interface DocumentSnapshot {
  seller: SellerIdentity;
  billing: FrozenAddress;
  delivery: FrozenAddress;
  vatRatePercent: number;
  orderDate: string | null;
  shippedAt: string | null;
  paidAt: string | null;
  /** Moyen lu par l'admin dans Verifone ; null = non renseigné. */
  paymentMeans: PaymentMeans | null;
  credit?: {
    originDate: string;
    settles: boolean;
    reason: string;
    refundedOn: string;
    refundMeans: PaymentMeans;
  };
}

/** Ligne de `__invoice_document` (facture ou avoir émis). */
export interface DocumentRow {
  ind_inv_id: string;
  ind_kind: 'invoice' | 'credit_note';
  ind_ord_id: string;
  ind_cst_id: string;
  ind_origin_inv_id: string | null;
  ind_total_ttc_cents: number;
  ind_total_ht_cents: number;
  ind_tva_cents: number;
  ind_snapshot: DocumentSnapshot;
  ind_credited_lines: Array<{ lineId: string; quantity: number }> | null;
  ind_idempotency_key: string | null;
  ind_created_at: string;
}

export interface BillingDocumentView {
  kind: 'invoice' | 'credit_note';
  title: string;
  number: string;
  meta: Array<{ label: string; value: string }>;
  seller: SellerIdentity;
  parties: Array<{ title: string; lines: string[] }>;
  lines: Array<{
    label: string;
    detail: string | null;
    tax: string;
    quantity: string;
    unitTtc: string;
    totalTtc: string;
  }>;
  totals: { ttc: string; tvaLabel: string; tva: string; ht: string };
  settlement: { strong: string; text: string | null };
  notes: string[];
}

/** Espace insécable. */
const NB = '\xa0';

/** « 1234.50 » → « 1 234,50 € » (espaces insécables). */
export function formatEuro(text: string): string {
  const [whole, decimals = '00'] = text.split('.');
  return `${whole.replace(/\B(?=(\d{3})+$)/g, NB)},${decimals}${NB}€`;
}

/**
 * Jour « AAAA-MM-JJ » à Paris. Une date sans fuseau est déjà un jour français
 * (`inv_date`, `ord_date` hérités) : elle n'est pas décalée.
 */
export function parisDay(value: string | null | undefined): string | null {
  if (!value) return null;
  const local = /^(\d{4}-\d{2}-\d{2})(?:[ T][\d:.]+)?$/.exec(value.trim());
  if (local) return local[1];
  const d = new Date(value);
  return Number.isNaN(d.getTime())
    ? null
    : d.toLocaleDateString('sv-SE', { timeZone: 'Europe/Paris' });
}

/** Jour « JJ/MM/AAAA » à Paris, « — » si la date manque ou est illisible. */
export function frDay(value: string | null | undefined): string {
  const day = parisDay(value);
  return day ? day.split('-').reverse().join('/') : '—';
}

const PAID_BY: Record<PaymentMeans, string> = {
  card: ' par carte bancaire',
  paypal: ' par PayPal',
  transfer: ' par virement',
};
const REFUNDED_TO: Record<PaymentMeans, string> = {
  card: 'sur la carte bancaire du client',
  paypal: 'sur le compte PayPal du client',
  transfer: 'par virement au client',
};

function addressLines(a: FrozenAddress): string[] {
  return [
    a.name,
    a.address,
    a.addressLine2,
    `${a.zipCode} ${a.city}`,
    a.country,
  ].filter(Boolean);
}

export function buildDocumentView(
  doc: DocumentRow,
  lines: InvoiceLineDraft[],
): BillingDocumentView {
  const s = doc.ind_snapshot;
  const rate = `TVA ${s.vatRatePercent}${NB}%`;
  const euros = (cents: number) => formatEuro(textFromCents(cents));
  const issued = frDay(doc.ind_created_at);
  const credit = s.credit;
  const origin = doc.ind_origin_inv_id ?? '';

  const meta = credit
    ? [
        ['Numéro', doc.ind_inv_id],
        ["Date de l'avoir", issued],
        [credit.settles ? 'Annule' : 'Annule en partie', origin],
        ['Facture du', frDay(credit.originDate)],
        ['Commande', doc.ind_ord_id],
      ]
    : [
        ['Numéro', doc.ind_inv_id],
        ['Date de la facture', issued],
        ['Commande', doc.ind_ord_id],
        ['Date de commande', frDay(s.orderDate)],
        ['Expédiée le', frDay(s.shippedAt)],
      ];

  return {
    kind: doc.ind_kind,
    title: credit ? 'Avoir' : 'Facture',
    number: doc.ind_inv_id,
    meta: meta.map(([label, value]) => ({ label, value })),
    seller: s.seller,
    parties: [
      { title: 'Facturé à', lines: addressLines(s.billing) },
      { title: 'Livré à', lines: addressLines(s.delivery) },
    ],
    lines: lines.map((l) => ({
      label: l.invl_pg_name,
      detail:
        [l.invl_pm_name, l.invl_art_ref && `réf. ${l.invl_art_ref}`]
          .filter(Boolean)
          .join(', ') || null,
      tax: `Prix unitaire HT ${formatEuro(l.invl_art_price_sell_unit_ht)}, ${rate}`,
      quantity: l.invl_art_quantity,
      unitTtc: formatEuro(l.invl_art_price_sell_unit_ttc),
      totalTtc: formatEuro(l.invl_art_price_sell_ttc),
    })),
    totals: {
      ttc: euros(doc.ind_total_ttc_cents),
      tvaLabel: `dont ${rate}`,
      tva: euros(doc.ind_tva_cents),
      ht: euros(doc.ind_total_ht_cents),
    },
    settlement: credit
      ? {
          strong: `${euros(-doc.ind_total_ttc_cents)} remboursés le ${frDay(credit.refundedOn)} ${REFUNDED_TO[credit.refundMeans]}.`,
          text: null,
        }
      : {
          strong: `Payée le ${frDay(s.paidAt)}${s.paymentMeans ? PAID_BY[s.paymentMeans] : ''}.`,
          text: `Reste à payer${NB}: ${euros(0)}`,
        },
    notes: credit
      ? [
          `Motif de l'avoir${NB}: ${credit.reason}`,
          `La facture ${origin} reste inchangée. Cet avoir corrige son montant et sa TVA.`,
        ]
      : [`Livraison de biens. Escompte pour paiement anticipé${NB}: néant.`],
  };
}

// ── Adresses figées et territoire ───────────────────────────────────────────

const text = (v: unknown) => (typeof v === 'string' ? v.trim() : '');

/** Copie d'adresse prise à la commande → adresse du document, ou null. */
export function frozenAddress(snapshot: unknown): FrozenAddress | null {
  const s = (snapshot ?? {}) as Record<string, unknown>;
  const country = text(s.country);
  const address: FrozenAddress = {
    name: `${text(s.firstName)} ${text(s.lastName)}`.trim(),
    address: text(s.address),
    addressLine2: text(s.addressLine2),
    zipCode: text(s.zipCode).replace(/\s+/g, ''),
    city: text(s.city),
    country: /^(fr|france)$/i.test(country) ? 'France' : country,
  };
  return address.name && address.address && address.zipCode && address.city
    ? address
    : null;
}

/**
 * France métropolitaine, Corse comprise : seul territoire où le taux de 20 %
 * est appliqué ici. Outre-mer (97x, 98x), Monaco et étranger : refus jusqu'à la
 * réponse du comptable. Rien n'est deviné : un pays absent est refusé aussi.
 */
export function isMetropolitanFrance(a: FrozenAddress): boolean {
  return (
    a.country === 'France' && /^(?:0[1-9]|[1-8]\d|9[0-5])\d{3}$/.test(a.zipCode)
  );
}
