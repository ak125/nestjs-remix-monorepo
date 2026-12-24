/**
 * Mandats BM et NB — calcul pur de la facture et de l'avoir (aucune E/S).
 *
 * Montants en centimes entiers ; la base stocke du texte « 12.34 ».
 * Tout part du TTC payé : total TTC = somme des lignes TTC (port compris) ;
 * total HT = total TTC ÷ (1 + taux), arrondi au centime ; TVA = TTC − HT.
 * Le taux est `DEFAULT_TVA_RATE`, l'autorité tarifaire existante. Le HT d'une
 * ligne est arrondi pour l'affichage et ne sert jamais à recalculer le total.
 * Le dernier avoir d'une facture solde exactement le HT et la TVA restants.
 * Règle à confirmer par le comptable
 * (docs/facturation/mentions-facture-a-valider.md).
 */
import { DEFAULT_TVA_RATE } from '../../pricing';
import { centimesDuTexte, texteDesCentimes } from './orders.service';

/** Lecture « 12.3 » → 1230 (vide → 0, illisible → null) : helper existant. */
const centsFromText = centimesDuTexte;

/** 1230 → « 12.30 », -500 → « -5.00 » (lignes de réduction). */
export function textFromCents(cents: number): string {
  return cents < 0 ? `-${texteDesCentimes(-cents)}` : texteDesCentimes(cents);
}

/** Taux de TVA en points entiers (20), pour l'affichage et le calcul. */
export const TVA_RATE_PERCENT = Math.round(DEFAULT_TVA_RATE * 100);

/**
 * HT dérivé d'un TTC en centimes, arrondi au centime (demi vers le haut).
 * Calcul en entiers : une division flottante peut manquer un demi-centime.
 */
export function htFromTtc(
  ttcCents: number,
  ratePercent = TVA_RATE_PERCENT,
): number {
  const d = 100 + ratePercent;
  const ht = Math.floor((200 * Math.abs(ttcCents) + d) / (2 * d));
  return ttcCents < 0 && ht > 0 ? -ht : ht;
}

/** Désignation de la ligne de port, dernière ligne d'une facture. */
export const SHIPPING_LABEL = 'Frais de port';

export interface BillingOrderRow {
  ord_id: string;
  ord_cst_id: string;
  ord_cba_id?: string | null;
  ord_cda_id?: string | null;
  ord_amount_ttc: string | null;
  ord_deposit_ttc: string | null;
  ord_shipping_fee_ttc: string | null;
  ord_total_ttc: string | null;
}

export interface BillingLineRow {
  orl_id: string;
  orl_pg_id?: string | null;
  orl_pg_name?: string | null;
  orl_pm_name?: string | null;
  orl_art_ref?: string | null;
  orl_art_quantity?: string | null;
  orl_art_price_sell_unit_ttc?: string | null;
  orl_art_price_sell_ttc?: string | null;
  orl_art_deposit_unit_ttc?: string | null;
  orl_art_deposit_ttc?: string | null;
}

export interface BillingAdjustmentRow {
  opa_kind: 'reduction' | 'supplement';
  opa_amount_ttc_cents: number;
  opa_reason: string;
  opa_supplement_ord_id?: string | null;
}

/** Commande de supplément payée (enfant `ord_parent`) et ses lignes. */
export interface PaidSupplement {
  order: BillingOrderRow;
  lines: BillingLineRow[];
}

export interface InvoiceLineDraft {
  invl_pg_id: string | null;
  invl_pg_name: string;
  invl_pm_name: string | null;
  invl_art_ref: string | null;
  invl_art_quantity: string;
  invl_art_price_sell_unit_ht: string;
  invl_art_price_sell_unit_ttc: string;
  invl_art_price_sell_ht: string;
  invl_art_price_sell_ttc: string;
  invl_art_deposit_unit_ht: string;
  invl_art_deposit_unit_ttc: string;
  invl_art_deposit_ht: string;
  invl_art_deposit_ttc: string;
}

export interface InvoiceDraft {
  invoice: {
    inv_ord_id: string;
    inv_cst_id: string;
    inv_cba_id: string | null;
    inv_cda_id: string | null;
    inv_amount_ht: string;
    inv_amount_ttc: string;
    inv_deposit_ht: string;
    inv_deposit_ttc: string;
    inv_shipping_fee_ht: string;
    inv_shipping_fee_ttc: string;
    inv_total_ht: string;
    inv_total_ttc: string;
    inv_tva: string;
    inv_info: string;
  };
  lines: InvoiceLineDraft[];
  /** Montant TTC attendu à l'encaissement de la commande d'origine. */
  expectedCaptureCents: number;
  totalTtcCents: number;
}

export class BillingCalcError extends Error {}

function cents(value: unknown, where: string): number {
  const c = centsFromText(value);
  if (c === null) {
    throw new BillingCalcError(`Montant illisible (${where}) : « ${value} »`);
  }
  return c;
}

function euro(c: number): string {
  return `${textFromCents(c).replace('.', ',')} €`;
}

/** Montant TTC encaissable sur la commande d'origine après réductions. */
export function expectedCaptureCents(
  order: BillingOrderRow,
  adjustments: BillingAdjustmentRow[],
): number {
  const total = cents(order.ord_total_ttc, `total ${order.ord_id}`);
  const reductions = adjustments
    .filter((a) => a.opa_kind === 'reduction')
    .reduce((s, a) => s + a.opa_amount_ttc_cents, 0);
  return total - reductions;
}

function lineDraft(line: BillingLineRow, label?: string): InvoiceLineDraft {
  const qty = Number(line.orl_art_quantity ?? '1');
  if (!Number.isInteger(qty) || qty <= 0) {
    throw new BillingCalcError(`Quantité illisible (ligne ${line.orl_id})`);
  }
  const unitTtc = cents(line.orl_art_price_sell_unit_ttc, line.orl_id);
  const totalTtc = cents(line.orl_art_price_sell_ttc, line.orl_id);
  // Tout part du TTC payé : le total de la ligne est prix × quantité, sinon
  // la facture montrerait une multiplication fausse.
  if (unitTtc * qty !== totalTtc) {
    throw new BillingCalcError(
      `Ligne ${line.orl_id} : prix unitaire × quantité différent de son total, facture à établir à la main`,
    );
  }
  return amountLine(
    {
      invl_pg_id: line.orl_pg_id ?? null,
      invl_pg_name: label ?? line.orl_pg_name ?? '',
      invl_pm_name: line.orl_pm_name ?? null,
      invl_art_ref: line.orl_art_ref ?? null,
    },
    qty,
    unitTtc,
  );
}

type LineLabel = Pick<
  InvoiceLineDraft,
  'invl_pg_id' | 'invl_pg_name' | 'invl_pm_name' | 'invl_art_ref'
>;

/** Ligne au prix unitaire TTC donné ; quantité négative sur un avoir. */
function amountLine(
  label: LineLabel,
  quantity: number,
  unitTtc: number,
): InvoiceLineDraft {
  const totalTtc = unitTtc * quantity;
  return {
    ...label,
    invl_art_quantity: String(quantity),
    invl_art_price_sell_unit_ht: textFromCents(htFromTtc(unitTtc)),
    invl_art_price_sell_unit_ttc: textFromCents(unitTtc),
    invl_art_price_sell_ht: textFromCents(htFromTtc(totalTtc)),
    invl_art_price_sell_ttc: textFromCents(totalTtc),
    // Consigne refusée à l'émission : colonnes historiques laissées à zéro.
    invl_art_deposit_unit_ht: '0.00',
    invl_art_deposit_unit_ttc: '0.00',
    invl_art_deposit_ht: '0.00',
    invl_art_deposit_ttc: '0.00',
  };
}

function textLabel(name: string): LineLabel {
  return {
    invl_pg_id: null,
    invl_pg_name: name,
    invl_pm_name: null,
    invl_art_ref: null,
  };
}

/** Consigne : TVA à trancher par le comptable, aucune facture d'ici là. */
function refuseDeposit(order: BillingOrderRow, lines: BillingLineRow[]): void {
  const deposits = [
    cents(order.ord_deposit_ttc, `consigne ${order.ord_id}`),
    ...lines.map((l) => cents(l.orl_art_deposit_ttc, l.orl_id)),
  ];
  if (deposits.some((d) => d !== 0)) {
    throw new BillingCalcError(
      `Commande ${order.ord_id} avec consigne : TVA de la consigne à confirmer par le comptable, facture non émise`,
    );
  }
}

/**
 * Facture aux montants réels : lignes de la commande, réductions (lignes
 * négatives avec leur motif), suppléments payés (leurs lignes, avec leur
 * motif), port en dernière ligne. Refuse une consigne, et refuse si les
 * montants de la commande ne sont pas ceux de ses lignes : un écart non
 * expliqué ne part pas sur une facture.
 */
export function buildInvoiceDraft(input: {
  order: BillingOrderRow;
  lines: BillingLineRow[];
  adjustments: BillingAdjustmentRow[];
  paidSupplements: PaidSupplement[];
  capturedCents: number;
}): InvoiceDraft {
  const { order, lines, adjustments, paidSupplements, capturedCents } = input;
  if (lines.length === 0) {
    throw new BillingCalcError(`Commande ${order.ord_id} sans ligne`);
  }

  refuseDeposit(order, lines);
  for (const s of paidSupplements) refuseDeposit(s.order, s.lines);

  const drafts: InvoiceLineDraft[] = [];
  let piecesTtc = 0;
  for (const l of lines) {
    drafts.push(lineDraft(l));
    piecesTtc += cents(l.orl_art_price_sell_ttc, l.orl_id);
  }
  const shippingTtc = cents(order.ord_shipping_fee_ttc, `port ${order.ord_id}`);
  if (
    piecesTtc !== cents(order.ord_amount_ttc, `pièces ${order.ord_id}`) ||
    piecesTtc + shippingTtc !==
      cents(order.ord_total_ttc, `total ${order.ord_id}`)
  ) {
    throw new BillingCalcError(
      `Montants de la commande ${order.ord_id} différents de ses lignes : facture à établir à la main`,
    );
  }

  const notes: string[] = [];
  for (const a of adjustments.filter((x) => x.opa_kind === 'reduction')) {
    drafts.push(
      amountLine(
        textLabel(`Réduction : ${a.opa_reason}`),
        1,
        -a.opa_amount_ttc_cents,
      ),
    );
    piecesTtc -= a.opa_amount_ttc_cents;
    notes.push(
      `réduction ${euro(a.opa_amount_ttc_cents)} TTC — ${a.opa_reason}`,
    );
  }

  const supplementReasons = new Map(
    adjustments
      .filter((a) => a.opa_kind === 'supplement' && a.opa_supplement_ord_id)
      .map((a) => [String(a.opa_supplement_ord_id), a]),
  );
  for (const s of paidSupplements) {
    const adj = supplementReasons.get(s.order.ord_id);
    const reason = adj?.opa_reason ?? 'supplément payé';
    let supTotal = 0;
    for (const l of s.lines) {
      drafts.push(
        lineDraft(l, `Supplément (commande ${s.order.ord_id}) : ${reason}`),
      );
      supTotal += cents(l.orl_art_price_sell_ttc, l.orl_id);
    }
    if (supTotal !== cents(s.order.ord_total_ttc, `total ${s.order.ord_id}`)) {
      throw new BillingCalcError(
        `Montant du supplément ${s.order.ord_id} différent de ses lignes : facture à établir à la main`,
      );
    }
    piecesTtc += supTotal;
    notes.push(
      `supplément ${euro(supTotal)} TTC (commande ${s.order.ord_id}) — ${reason}`,
    );
  }

  if (shippingTtc !== 0) {
    drafts.push(amountLine(textLabel(SHIPPING_LABEL), 1, shippingTtc));
  }

  const totalTtc = piecesTtc + shippingTtc;
  if (totalTtc <= 0) {
    throw new BillingCalcError(
      `Total facturé nul ou négatif (${order.ord_id})`,
    );
  }
  // Le total d'abord ; le HT du port est arrondi, celui des pièces est le reste.
  const totalHt = htFromTtc(totalTtc);
  const shippingHt = htFromTtc(shippingTtc);
  const amountHt = totalHt - shippingHt;

  const expected = expectedCaptureCents(order, adjustments);
  const info = [
    `Montant encaissé sur la commande : ${euro(capturedCents)} TTC`,
    notes.length ? `Ajustements : ${notes.join(' ; ')}` : 'Aucun ajustement',
  ].join('. ');

  return {
    invoice: {
      inv_ord_id: order.ord_id,
      inv_cst_id: order.ord_cst_id,
      inv_cba_id: order.ord_cba_id ?? null,
      inv_cda_id: order.ord_cda_id ?? null,
      inv_amount_ht: textFromCents(amountHt),
      inv_amount_ttc: textFromCents(piecesTtc),
      inv_deposit_ht: '0.00',
      inv_deposit_ttc: '0.00',
      inv_shipping_fee_ht: textFromCents(shippingHt),
      inv_shipping_fee_ttc: textFromCents(shippingTtc),
      inv_total_ht: textFromCents(totalHt),
      inv_total_ttc: textFromCents(totalTtc),
      inv_tva: textFromCents(totalTtc - totalHt),
      inv_info: info,
    },
    lines: drafts,
    expectedCaptureCents: expected,
    totalTtcCents: totalTtc,
  };
}

// ── Avoir (mandat NB) ───────────────────────────────────────────────────────

/** Ligne d'une facture émise, relue en base. */
export type InvoiceLineRow = InvoiceLineDraft & { invl_id: string };

/** Totaux d'un document, en centimes (négatifs sur un avoir). */
export interface DocumentTotals {
  ttcCents: number;
  htCents: number;
  tvaCents: number;
}

export interface CreditedLine {
  lineId: string;
  quantity: number;
}

export interface CreditNoteDraft {
  invoice: Omit<
    InvoiceDraft['invoice'],
    'inv_ord_id' | 'inv_cst_id' | 'inv_cba_id' | 'inv_cda_id'
  >;
  lines: InvoiceLineDraft[];
  creditedLines: CreditedLine[];
  /** Vrai si, cet avoir compris, toute la facture est annulée. */
  settles: boolean;
}

function signedCents(text: string, where: string): number {
  return text.startsWith('-')
    ? -cents(text.slice(1), where)
    : cents(text, where);
}

/**
 * Avoir sur une facture émise. `request` null = avoir total : tout ce qui n'est
 * pas déjà couvert par un avoir, réductions et port compris. Sinon, des lignes
 * de la facture et leur quantité. Le cumul des avoirs ne dépasse jamais la
 * facture, ni en quantité ni en montant. Celui qui solde la facture reprend le
 * HT et la TVA restants au centime près, sans nouvel arrondi.
 */
export function buildCreditNoteDraft(input: {
  invoiceNumber: string;
  totals: DocumentTotals;
  lines: InvoiceLineRow[];
  previous: Array<{ totals: DocumentTotals; creditedLines: CreditedLine[] }>;
  request: CreditedLine[] | null;
  reason: string;
}): CreditNoteDraft {
  const { invoiceNumber, totals, lines, previous, request, reason } = input;

  const left = new Map(
    lines.map((l) => [l.invl_id, Number(l.invl_art_quantity)]),
  );
  for (const c of previous.flatMap((p) => p.creditedLines)) {
    left.set(c.lineId, (left.get(c.lineId) ?? 0) - c.quantity);
  }
  const remainingOf = (key: keyof DocumentTotals) =>
    previous.reduce((s, p) => s + p.totals[key], totals[key]);
  const remaining = {
    ttc: remainingOf('ttcCents'),
    ht: remainingOf('htCents'),
    tva: remainingOf('tvaCents'),
  };

  if (request) {
    const ids = request.map((r) => r.lineId);
    if (ids.length === 0 || new Set(ids).size !== ids.length) {
      throw new BillingCalcError('Une ligne au moins, chacune une seule fois');
    }
    for (const r of request) {
      const available = left.get(r.lineId);
      if (available === undefined) {
        throw new BillingCalcError(
          `Ligne ${r.lineId} absente de la facture ${invoiceNumber}`,
        );
      }
      if (!Number.isInteger(r.quantity) || r.quantity <= 0) {
        throw new BillingCalcError(`Quantité invalide (ligne ${r.lineId})`);
      }
      if (r.quantity > available) {
        throw new BillingCalcError(
          `Ligne ${r.lineId} : ${r.quantity} demandé, ${available} restant après les avoirs déjà émis`,
        );
      }
    }
  }
  const asked = request && new Map(request.map((r) => [r.lineId, r.quantity]));
  const credited = lines
    .map((line) => ({
      line,
      quantity: (asked ? asked.get(line.invl_id) : left.get(line.invl_id)) ?? 0,
    }))
    .filter((c) => c.quantity > 0);
  if (credited.length === 0 || remaining.ttc <= 0) {
    throw new BillingCalcError(
      `Facture ${invoiceNumber} déjà entièrement annulée par avoir`,
    );
  }

  let creditTtc = 0;
  let creditShipping = 0;
  const drafts = credited.map(({ line, quantity }) => {
    const unit = signedCents(line.invl_art_price_sell_unit_ttc, line.invl_id);
    creditTtc += unit * quantity;
    if (line.invl_pg_name === SHIPPING_LABEL && !line.invl_art_ref) {
      creditShipping += unit * quantity;
    }
    return amountLine(
      {
        invl_pg_id: line.invl_pg_id,
        invl_pg_name: line.invl_pg_name,
        invl_pm_name: line.invl_pm_name,
        invl_art_ref: line.invl_art_ref,
      },
      -quantity,
      unit,
    );
  });
  if (creditTtc <= 0) {
    throw new BillingCalcError("Montant de l'avoir nul ou négatif");
  }
  if (creditTtc > remaining.ttc) {
    throw new BillingCalcError(
      `Avoir de ${euro(creditTtc)} supérieur au reste de la facture (${euro(remaining.ttc)}) : ajouter la ligne de réduction`,
    );
  }

  const settles = creditTtc === remaining.ttc;
  // Borné par le HT et la TVA restants : l'arrondi d'un avoir partiel ne peut
  // pas prendre plus que ce que la facture porte encore.
  const creditHt = settles
    ? remaining.ht
    : Math.min(
        Math.max(htFromTtc(creditTtc), creditTtc - remaining.tva),
        remaining.ht,
      );
  // Port seul : tout le HT de l'avoir est celui du port, arrondi final compris.
  const shippingHt =
    creditShipping === creditTtc
      ? creditHt
      : Math.min(htFromTtc(creditShipping), creditHt);
  return {
    invoice: {
      inv_amount_ht: textFromCents(shippingHt - creditHt),
      inv_amount_ttc: textFromCents(creditShipping - creditTtc),
      inv_deposit_ht: '0.00',
      inv_deposit_ttc: '0.00',
      inv_shipping_fee_ht: textFromCents(0 - shippingHt),
      inv_shipping_fee_ttc: textFromCents(0 - creditShipping),
      inv_total_ht: textFromCents(0 - creditHt),
      inv_total_ttc: textFromCents(0 - creditTtc),
      inv_tva: textFromCents(creditHt - creditTtc),
      inv_info: `Avoir sur la facture ${invoiceNumber} — ${reason}`,
    },
    lines: drafts,
    creditedLines: credited.map(({ line, quantity }) => ({
      lineId: line.invl_id,
      quantity,
    })),
    settles,
  };
}

// ── Paiement annulé ou remboursé (complément BM n° 2, 2026-11-18) ───────────
// Décision de Marwane (« occupez-vous du process ») : une commande dont
// l'encaissement est annulé ou remboursé dans Paybox n'est ni expédiée ni
// facturée, et l'admin le dit. Seule source des libellés : le serveur les
// rend, l'interface les affiche tels quels.

type PaymentVoidState = 'cancelled' | 'refunded';

const PAYMENT_VOID_LABEL: Readonly<Record<PaymentVoidState, string>> =
  Object.freeze({
    cancelled: 'Paiement annulé',
    refunded: 'Remboursée — ne pas expédier',
  });

export interface PaymentVoid {
  state: PaymentVoidState;
  label: string;
  checkedAt: string | null;
  source: string | null;
}

/** État d'encaissement → marque « ne pas expédier », ou null. */
export function paymentVoidOf(
  row:
    | {
        ocs_state: string;
        ocs_checked_at?: string | null;
        ocs_source?: string | null;
      }
    | null
    | undefined,
): PaymentVoid | null {
  if (!row) return null;
  const state = row.ocs_state;
  if (state !== 'cancelled' && state !== 'refunded') return null;
  return {
    state,
    label: PAYMENT_VOID_LABEL[state],
    checkedAt: row.ocs_checked_at ?? null,
    source: row.ocs_source ?? null,
  };
}
