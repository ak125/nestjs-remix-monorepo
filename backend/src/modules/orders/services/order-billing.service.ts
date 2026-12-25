/**
 * Mandat BM (2026-11-17) — ajustements de paiement, état d'encaissement et
 * facture à l'expédition.
 *
 * Décisions : D26 (le site produit les factures), D64 amendée (facture à
 * l'expédition, une fois l'encaissement Verifone réel confirmé), Marwane
 * 2026-11-17 (moins cher : seul le montant réel est encaissé ; plus cher :
 * lien de supplément, sinon annulation avant encaissement ; ajustement et
 * motif sur la commande et la facture).
 *
 * Drapeau `ORDER_BILLING_ENABLED` (défaut : absent = désactivé). Désactivé :
 * aucune lecture ni écriture des tables du mandat (migration
 * 20261117_order_billing_capture_invoice.sql préparée, non appliquée), routes
 * en 403, aucune facture à l'expédition.
 *
 * L'état d'encaissement est SAISI par l'admin depuis le back-office Verifone
 * (`source = 'manual'`). La lecture automatique quotidienne (Paybox Direct,
 * type 00017) n'est pas branchée : il manque l'identifiant CLÉ, peut-être
 * l'option Paybox Direct, et NUMTRANS/NUMAPPEL ne sont pas enregistrés. La
 * question exacte est dans le rapport du mandat BM.
 *
 * Aucun encaissement ni remboursement n'est déclenché par ce service : il
 * enregistre des faits, calcule le montant à encaisser et émet la facture.
 *
 * Mandat NB (2026-12-24) — avoirs, document figé, modèle version 2 :
 * - une commande antérieure à `ORDER_BILLING_SINCE` (AAAA-MM-JJ) ne reçoit
 *   jamais de facture ; variable absente = aucune facture ;
 * - consigne, outre-mer, étranger : refus avec un message pour l'admin ;
 * - un avoir porte sur une facture émise, dont il cite le numéro et la date.
 *   Le remboursement est un fait saisi par l'admin, jamais déclenché ici.
 */
import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { EventEmitter2, OnEvent } from '@nestjs/event-emitter';
import { TABLES } from '@repo/database-types';
import { OrderStatus, orderFulfilment } from '@repo/domain-commerce';
import { SupabaseBaseService } from '@database/services/supabase-base.service';
import { MailService, type MailDelivery } from '../../../services/mail.service';
import {
  ORDER_EVENTS,
  customerMailOutcomeOf,
  type CancellationOrigin,
  type CustomerMailOutcome,
  type OrderCaptureStateRecordedEvent,
  type OrderShippedEvent,
} from '../events/order.events';
import { OrdersService } from './orders.service';
import {
  BillingCalcError,
  TVA_RATE_PERCENT,
  buildCreditNoteDraft,
  buildInvoiceDraft,
  expectedCaptureCents,
  paymentVoidOf,
  textFromCents,
  type PaymentVoid,
  type BillingAdjustmentRow,
  type BillingLineRow,
  type BillingOrderRow,
  type CreditedLine,
  type DocumentTotals,
  type InvoiceLineRow,
  type PaidSupplement,
} from './order-billing.calc';
import {
  buildDocumentView,
  frozenAddress,
  isMetropolitanFrance,
  parisDay,
  type BillingDocumentView,
  type DocumentRow,
  type DocumentSnapshot,
  type FrozenAddress,
  type PaymentMeans,
} from './billing-document';
import { renderBillingPdf } from './invoice-pdf';
import {
  SELLER_CAPITAL_KEY,
  sellerIdentity,
  type SellerIdentity,
} from './seller-identity';

const ORDER_BILLING_FLAG = 'ORDER_BILLING_ENABLED';
/** Premier jour facturé par le site (AAAA-MM-JJ), date de commande à Paris. */
const ORDER_BILLING_SINCE = 'ORDER_BILLING_SINCE';

const T_ADJUSTMENT = '__order_payment_adjustment';
const T_CAPTURE = '__order_capture_state';
const T_DOCUMENT = '__invoice_document';
/** Code rendu par `issue_credit_note_atomic` : un autre avoir est passé avant. */
const CREDIT_NOTE_STALE = 'NB409';
const CANCELLED: string = OrderStatus.CANCELLED;

export type CaptureState = 'authorized' | 'captured' | 'cancelled' | 'refunded';

export interface CaptureStateRow {
  ocs_ord_id: string;
  ocs_state: CaptureState;
  ocs_captured_amount_cents: number | null;
  ocs_payment_means: PaymentMeans | null;
  ocs_source: 'manual' | 'paybox_direct';
  ocs_checked_at: string;
  ocs_updated_by: string | null;
}

export type IssueOutcome =
  | { issued: true; invoiceNumber: string; mail: MailDelivery | 'failed' }
  | { issued: false; reason: string };

/** Demande d'avoir : `lines` null = avoir total (tout ce qui reste). */
export interface CreditNoteInput {
  idempotencyKey: string;
  lines: CreditedLine[] | null;
  reason: string;
  refundedOn: string;
  refundMeans: PaymentMeans;
}

const ORDER_COLUMNS =
  'ord_id, ord_cst_id, ord_cba_id, ord_cda_id, ord_is_pay, ord_date_pay, ord_date, ord_date_ship, ord_date_deliv, ord_ords_id, ord_parent, ord_amount_ttc, ord_deposit_ttc, ord_shipping_fee_ttc, ord_total_ttc, ord_billing_snapshot, ord_shipping_snapshot';
const LINE_COLUMNS =
  'orl_id, orl_ord_id, orl_pg_id, orl_pg_name, orl_pm_name, orl_art_ref, orl_art_quantity, orl_art_price_sell_unit_ttc, orl_art_price_sell_ttc, orl_art_deposit_unit_ttc, orl_art_deposit_ttc';

type OrderRow = BillingOrderRow & {
  ord_is_pay: string | null;
  ord_date_pay: string | null;
  ord_date: string | null;
  ord_date_ship: string | null;
  ord_date_deliv: string | null;
  ord_ords_id: string | null;
  ord_parent: string | null;
  ord_billing_snapshot: Record<string, unknown> | null;
  ord_shipping_snapshot: Record<string, unknown> | null;
};

function totalsOf(doc: DocumentRow): DocumentTotals {
  return {
    ttcCents: doc.ind_total_ttc_cents,
    htCents: doc.ind_total_ht_cents,
    tvaCents: doc.ind_tva_cents,
  };
}

function sameLines(a: CreditedLine[], b: CreditedLine[]): boolean {
  const key = (l: CreditedLine[]) =>
    l
      .map((x) => `${x.lineId}=${x.quantity}`)
      .sort()
      .join('|');
  return key(a) === key(b);
}

function readError(what: string, error: { message: string }): Error {
  return new Error(`Lecture ${what} impossible : ${error.message}`);
}

@Injectable()
export class OrderBillingService extends SupabaseBaseService {
  protected readonly logger = new Logger(OrderBillingService.name);

  constructor(
    configService: ConfigService,
    private readonly ordersService: OrdersService,
    private readonly mailService: MailService,
    private readonly eventEmitter: EventEmitter2,
  ) {
    super(configService);
  }

  isEnabled(): boolean {
    return this.configService?.get<string>(ORDER_BILLING_FLAG) === 'true';
  }

  private assertEnabled(): void {
    if (!this.isEnabled()) {
      throw new ForbiddenException(
        `Facturation à l'expédition désactivée (${ORDER_BILLING_FLAG})`,
      );
    }
  }

  // ── Lectures ──────────────────────────────────────────────────────────────

  private async loadOrder(orderId: string): Promise<OrderRow> {
    const { data, error } = await this.supabase
      .from(TABLES.xtr_order)
      .select(ORDER_COLUMNS)
      .eq('ord_id', orderId)
      .maybeSingle();
    if (error) throw readError('de la commande', error);
    if (!data) throw new NotFoundException(`Commande ${orderId} introuvable`);
    return data as unknown as OrderRow;
  }

  private async loadLines(orderId: string): Promise<BillingLineRow[]> {
    const { data, error } = await this.supabase
      .from(TABLES.xtr_order_line)
      .select(LINE_COLUMNS)
      .eq('orl_ord_id', orderId)
      .order('orl_id', { ascending: true });
    if (error) throw readError('des lignes', error);
    return (data ?? []) as unknown as BillingLineRow[];
  }

  private async loadAdjustments(
    orderId: string,
  ): Promise<BillingAdjustmentRow[]> {
    const { data, error } = await this.supabase
      .from(T_ADJUSTMENT)
      .select(
        'opa_id, opa_kind, opa_amount_ttc_cents, opa_reason, opa_supplement_ord_id, opa_created_by, opa_created_at',
      )
      .eq('opa_ord_id', orderId)
      .order('opa_id', { ascending: true });
    if (error) throw readError('des ajustements', error);
    return (data ?? []) as BillingAdjustmentRow[];
  }

  private async loadCapture(orderId: string): Promise<CaptureStateRow | null> {
    const { data, error } = await this.supabase
      .from(T_CAPTURE)
      .select('*')
      .eq('ocs_ord_id', orderId)
      .maybeSingle();
    if (error) throw readError("de l'état d'encaissement", error);
    return (data as CaptureStateRow | null) ?? null;
  }

  private async loadChildren(orderId: string): Promise<OrderRow[]> {
    const { data, error } = await this.supabase
      .from(TABLES.xtr_order)
      .select(ORDER_COLUMNS)
      .eq('ord_parent', orderId);
    if (error) throw readError('des suppléments', error);
    return (data ?? []) as unknown as OrderRow[];
  }

  /** Facture et avoirs émis pour une commande, dans l'ordre des numéros. */
  private async loadDocuments(orderId: string): Promise<DocumentRow[]> {
    const { data, error } = await this.supabase
      .from(T_DOCUMENT)
      .select('*')
      .eq('ind_ord_id', orderId)
      .order('ind_inv_id', { ascending: true });
    if (error) throw readError('des factures et avoirs', error);
    return (data ?? []) as unknown as DocumentRow[];
  }

  private async loadInvoice(orderId: string): Promise<DocumentRow | null> {
    const documents = await this.loadDocuments(orderId);
    return documents.find((d) => d.ind_kind === 'invoice') ?? null;
  }

  private async loadInvoiceLines(number: string): Promise<InvoiceLineRow[]> {
    const { data, error } = await this.supabase
      .from(TABLES.xtr_invoice_line)
      .select('*')
      .eq('invl_inv_id', number)
      .order('invl_id', { ascending: true });
    if (error) throw readError('des lignes de facture', error);
    return (data ?? []) as unknown as InvoiceLineRow[];
  }

  /** Vendeur affiché par le PDF et par la page du compte. */
  seller(): SellerIdentity {
    return sellerIdentity(this.configService?.get<string>(SELLER_CAPITAL_KEY));
  }

  /** Vue d'ensemble pour le composant admin (prêt à brancher). */
  async getBilling(orderId: string) {
    this.assertEnabled();
    const order = await this.loadOrder(orderId);
    const [adjustments, capture, children, documents] = await Promise.all([
      this.loadAdjustments(orderId),
      this.loadCapture(orderId),
      this.loadChildren(orderId),
      this.loadDocuments(orderId),
    ]);
    const invoice = documents.find((d) => d.ind_kind === 'invoice');
    const credits = documents.filter((d) => d.ind_kind === 'credit_note');
    const invoiceLines = invoice
      ? await this.loadInvoiceLines(invoice.ind_inv_id)
      : [];
    const credited = credits.flatMap((c) => c.ind_credited_lines ?? []);
    return {
      orderId,
      paid: order.ord_is_pay === '1',
      shippedAt: order.ord_date_ship,
      totalTtc: order.ord_total_ttc,
      expectedCaptureTtc: textFromCents(
        expectedCaptureCents(order, adjustments),
      ),
      capture,
      paymentVoid: paymentVoidOf(capture),
      adjustments,
      supplements: children.map((c) => ({
        orderId: c.ord_id,
        totalTtc: c.ord_total_ttc,
        paid: c.ord_is_pay === '1',
        cancelled: c.ord_ords_id === CANCELLED,
      })),
      invoice: invoice
        ? {
            number: invoice.ind_inv_id,
            date: invoice.ind_created_at,
            totalTtc: textFromCents(invoice.ind_total_ttc_cents),
            remainingTtc: textFromCents(
              credits.reduce(
                (s, c) => s + c.ind_total_ttc_cents,
                invoice.ind_total_ttc_cents,
              ),
            ),
            lines: invoiceLines.map((l) => ({
              id: l.invl_id,
              label: [l.invl_pm_name, l.invl_pg_name, l.invl_art_ref]
                .filter(Boolean)
                .join(' — '),
              unitTtc: l.invl_art_price_sell_unit_ttc,
              remainingQuantity: credited
                .filter((c) => c.lineId === l.invl_id)
                .reduce((q, c) => q - c.quantity, Number(l.invl_art_quantity)),
            })),
          }
        : null,
      creditNotes: credits.map((c) => ({
        number: c.ind_inv_id,
        date: c.ind_created_at,
        totalTtc: textFromCents(c.ind_total_ttc_cents),
        reason: c.ind_snapshot.credit?.reason ?? '',
      })),
    };
  }

  // ── Paiement annulé ou remboursé (complément BM n° 2) ─────────────────────

  /**
   * Marque « ne pas expédier » d'une commande. `enabled: false` = drapeau
   * absent : la table n'est pas lue (migration non appliquée) et rien n'est
   * marqué, comme toute la facturation. Une erreur de lecture est levée,
   * jamais rendue comme « aucune marque ». Aucun mail n'est envoyé ici.
   */
  async paymentVoid(
    orderId: string,
  ): Promise<{ enabled: boolean; paymentVoid: PaymentVoid | null }> {
    if (!this.isEnabled()) return { enabled: false, paymentVoid: null };
    return {
      enabled: true,
      paymentVoid: paymentVoidOf(await this.loadCapture(orderId)),
    };
  }

  /** Mêmes marques pour les commandes d'une page de liste (100 au plus). */
  async listPaymentVoids(orderIds: string[]): Promise<{
    enabled: boolean;
    voids: Array<PaymentVoid & { orderId: string }>;
  }> {
    if (!this.isEnabled()) return { enabled: false, voids: [] };
    if (orderIds.length === 0) return { enabled: true, voids: [] };
    const { data, error } = await this.supabase
      .from(T_CAPTURE)
      .select('ocs_ord_id, ocs_state, ocs_checked_at, ocs_source')
      .in('ocs_ord_id', orderIds)
      .in('ocs_state', ['cancelled', 'refunded']);
    if (error) throw readError("des états d'encaissement", error);
    const rows = (data ?? []) as Array<
      Pick<
        CaptureStateRow,
        'ocs_ord_id' | 'ocs_state' | 'ocs_checked_at' | 'ocs_source'
      >
    >;
    return {
      enabled: true,
      voids: rows.flatMap((r) => {
        const v = paymentVoidOf(r);
        return v ? [{ orderId: r.ocs_ord_id, ...v }] : [];
      }),
    };
  }

  // ── Ajustements ───────────────────────────────────────────────────────────

  /**
   * Moins cher : enregistre la réduction et son motif, rend le montant TTC à
   * encaisser. Possible seulement avant l'encaissement et avant la facture.
   * L'encaissement du montant réduit se fait dans le back-office Verifone
   * (aucun appel ici).
   */
  async recordReduction(
    orderId: string,
    input: { amountTtcCents: number; reason: string },
    userId?: string,
  ) {
    this.assertEnabled();
    const order = await this.loadOrder(orderId);
    if (order.ord_is_pay !== '1' || order.ord_ords_id === CANCELLED) {
      throw new ConflictException(
        `Commande ${orderId} non payée ou annulée : pas de réduction`,
      );
    }
    const [capture, invoice, adjustments] = await Promise.all([
      this.loadCapture(orderId),
      this.loadInvoice(orderId),
      this.loadAdjustments(orderId),
    ]);
    if (capture && capture.ocs_state !== 'authorized') {
      throw new ConflictException(
        `Encaissement déjà « ${capture.ocs_state} » : réduction impossible, traiter un remboursement à la main`,
      );
    }
    if (invoice) {
      throw new ConflictException(
        `Facture ${invoice.ind_inv_id} déjà émise : réduction impossible`,
      );
    }
    const remaining =
      expectedCaptureCents(order, adjustments) - input.amountTtcCents;
    if (remaining <= 0) {
      throw new ConflictException(
        `Réduction supérieure ou égale au montant restant à encaisser : annuler la commande plutôt`,
      );
    }
    const { error } = await this.supabase.from(T_ADJUSTMENT).insert({
      opa_ord_id: orderId,
      opa_kind: 'reduction',
      opa_amount_ttc_cents: input.amountTtcCents,
      opa_reason: input.reason,
      opa_supplement_ord_id: null,
      opa_created_by: userId ?? null,
    });
    if (error) throw new Error(`Réduction non enregistrée : ${error.message}`);
    this.logger.log(
      `Réduction ${textFromCents(input.amountTtcCents)} € TTC sur ${orderId} (utilisateur ${userId ?? 'inconnu'}) ; à encaisser : ${textFromCents(remaining)} €`,
    );
    return {
      orderId,
      reductionTtc: textFromCents(input.amountTtcCents),
      amountToCaptureTtc: textFromCents(remaining),
    };
  }

  /**
   * Plus cher : commande enfant avec lien de paiement, ajustement et motif
   * enregistrés, mail au client avec le motif et le lien. Sans accord du
   * client, l'admin annule la commande avant encaissement (route existante) :
   * possible seulement avant l'encaissement, vérifié avant toute écriture.
   */
  async requestSupplement(
    orderId: string,
    input: { amountTtcCents: number; reason: string },
    userId?: string,
  ) {
    this.assertEnabled();
    const capture = await this.loadCapture(orderId);
    if (capture && capture.ocs_state !== 'authorized') {
      throw new ConflictException(
        `Encaissement déjà « ${capture.ocs_state} » : supplément impossible, à traiter à la main`,
      );
    }
    const child = await this.ordersService.createReasonedSupplementOrder(
      orderId,
      input,
      { userId },
    );
    const { error } = await this.supabase.from(T_ADJUSTMENT).insert({
      opa_ord_id: orderId,
      opa_kind: 'supplement',
      opa_amount_ttc_cents: input.amountTtcCents,
      opa_reason: input.reason,
      opa_supplement_ord_id: child.orderId,
      opa_created_by: userId ?? null,
    });
    if (error) {
      // Le supplément existe, non payé et sans mail : l'admin le voit et peut
      // l'annuler ; on n'envoie pas de lien sans trace de l'ajustement.
      throw new Error(
        `Supplément ${child.orderId} créé mais ajustement non enregistré (${error.message}) : aucun mail envoyé`,
      );
    }
    const customer = await this.loadCustomer(orderId);
    let mail: MailDelivery | 'failed';
    try {
      mail = await this.mailService.sendSupplementPaymentRequest(customer, {
        parentOrderId: orderId,
        supplementOrderId: child.orderId,
        amountTtc: textFromCents(input.amountTtcCents),
        reason: input.reason,
        paymentUrl: child.paymentUrl,
      });
    } catch (e) {
      this.logger.error(
        `Mail de supplément ${child.orderId} non envoyé : ${e}`,
      );
      mail = 'failed';
    }
    return {
      orderId,
      supplementOrderId: child.orderId,
      amountTtc: textFromCents(input.amountTtcCents),
      paymentUrl: child.paymentUrl,
      mail,
    };
  }

  private async loadCustomer(orderId: string) {
    const order = await this.loadOrder(orderId);
    const { data, error } = await this.supabase
      .from(TABLES.xtr_customer)
      .select('cst_mail, cst_fname, cst_name')
      .eq('cst_id', order.ord_cst_id)
      .maybeSingle();
    if (error) throw readError('du client', error);
    if (!data?.cst_mail) {
      throw new ConflictException(`Client de ${orderId} sans adresse e-mail`);
    }
    return {
      cst_mail: String(data.cst_mail),
      cst_fname: String(data.cst_fname ?? ''),
      cst_name: String(data.cst_name ?? ''),
    };
  }

  // ── Encaissement (saisie manuelle) ────────────────────────────────────────

  /**
   * Enregistre l'état relevé dans le back-office Verifone, puis tente la
   * facture si la commande est expédiée. Le montant encaissé est un fait : il
   * est enregistré même s'il diffère du montant attendu, et l'écart bloque la
   * facture (message explicite).
   *
   * Mandat NQ-2 : l'événement émis après l'écriture porte l'ancienne ligne, que
   * l'upsert écrase, le montant remboursé et le motif, qu'aucune colonne ne
   * garde.
   * `customerMail` : réponse de l'abonné aux mails, null si l'état n'en appelle
   * aucun.
   */
  async recordCaptureState(
    orderId: string,
    input: {
      state: CaptureState;
      capturedAmountCents?: number;
      paymentMeans?: PaymentMeans;
      refundedAmountCents?: number;
      origin?: CancellationOrigin;
      reason?: string;
    },
    userId?: string,
  ) {
    this.assertEnabled();
    if (input.state === 'captured' && input.capturedAmountCents == null) {
      throw new BadRequestException('Montant encaissé requis');
    }
    const order = await this.loadOrder(orderId);
    if (order.ord_is_pay !== '1') {
      throw new ConflictException(`Commande ${orderId} non payée`);
    }
    const previous = await this.loadCapture(orderId).then(
      (r) =>
        r && {
          state: r.ocs_state,
          capturedAmountCents: r.ocs_captured_amount_cents,
          checkedAt: r.ocs_checked_at,
        },
      (e: unknown) => {
        this.logger.warn(`Ancien état d'encaissement de ${orderId} : ${e}`);
        return 'unreadable' as const;
      },
    );
    const row = {
      ocs_ord_id: orderId,
      ocs_state: input.state,
      ocs_captured_amount_cents:
        input.state === 'captured' ? input.capturedAmountCents : null,
      ocs_payment_means: input.paymentMeans ?? null,
      ocs_source: 'manual' as const,
      ocs_checked_at: new Date().toISOString(),
      ocs_updated_by: userId ?? null,
    };
    const { error } = await this.supabase
      .from(T_CAPTURE)
      .upsert(row, { onConflict: 'ocs_ord_id' });
    if (error) {
      throw new Error(`État d'encaissement non enregistré : ${error.message}`);
    }
    this.logger.log(
      `Encaissement ${orderId} = ${input.state}${row.ocs_captured_amount_cents != null ? ` (${textFromCents(row.ocs_captured_amount_cents)} €)` : ''} saisi par ${userId ?? 'inconnu'}`,
    );
    const answers = await this.eventEmitter.emitAsync(
      ORDER_EVENTS.CAPTURE_STATE_RECORDED,
      {
        orderId,
        state: input.state,
        previous,
        refundedAmountCents: input.refundedAmountCents,
        origin: input.origin,
        reason: input.reason,
        changedBy: userId,
        timestamp: row.ocs_checked_at,
      } satisfies OrderCaptureStateRecordedEvent,
    );
    const customerMail: CustomerMailOutcome | null =
      input.state === 'cancelled' || input.state === 'refunded'
        ? customerMailOutcomeOf(answers)
        : null;
    // Le supplément payé est encaissé à part : sa facture est celle du parent.
    const invoiceTarget =
      order.ord_parent && order.ord_parent !== '0' ? order.ord_parent : orderId;
    const invoice =
      input.state === 'captured'
        ? await this.tryIssueInvoice(invoiceTarget)
        : ({ issued: false, reason: 'encaissement non confirmé' } as const);
    return { orderId, capture: row, invoice, customerMail };
  }

  // ── Facture ───────────────────────────────────────────────────────────────

  /** Expédition : la facture part si l'encaissement est déjà confirmé. */
  @OnEvent(ORDER_EVENTS.SHIPPED)
  async onOrderShipped(event: OrderShippedEvent): Promise<void> {
    if (!this.isEnabled()) return;
    try {
      const outcome = await this.tryIssueInvoice(event.orderId);
      this.logger.log(
        'reason' in outcome
          ? `Facture de ${event.orderId} en attente : ${outcome.reason}`
          : `Facture ${outcome.invoiceNumber} émise à l'expédition de ${event.orderId} (mail : ${outcome.mail})`,
      );
    } catch (e) {
      this.logger.error(`Facture de ${event.orderId} non émise : ${e}`);
    }
  }

  /**
   * Émet la facture si — et seulement si — la commande est payée, expédiée,
   * encaissée au montant attendu, sans supplément en attente, et chaque
   * supplément payé encaissé à son montant. Sinon rend la raison, sans écrire.
   */
  async tryIssueInvoice(orderId: string): Promise<IssueOutcome> {
    this.assertEnabled();
    const order = await this.loadOrder(orderId);
    if (order.ord_is_pay !== '1')
      return { issued: false, reason: 'commande non payée' };
    // Un supplément est porté par la facture de sa commande d'origine : le
    // facturer à part compterait deux fois la même somme.
    if (order.ord_parent && order.ord_parent !== '0')
      return {
        issued: false,
        reason: `supplément de la commande ${order.ord_parent} : facturé avec elle, sinon à établir à la main`,
      };
    // Statut « Expédiée » ou « Livrée » (ORDER_FULFILMENT_STATUS), sinon la
    // date d'expédition posée par le même bouton (commandes antérieures).
    if (orderFulfilment(order) === null)
      return { issued: false, reason: 'commande non expédiée' };
    // La facture porte la date d'expédition : elle n'est pas devinée.
    if (!order.ord_date_ship)
      return { issued: false, reason: "date d'expédition absente" };
    const tooEarly = this.beforeBillingStart(order);
    if (tooEarly) return { issued: false, reason: tooEarly };
    const existing = await this.loadInvoice(orderId);
    if (existing)
      return {
        issued: false,
        reason: `facture ${existing.ind_inv_id} déjà émise`,
      };
    const addresses = this.billableAddresses(order);
    if ('refusal' in addresses)
      return { issued: false, reason: addresses.refusal };

    const [lines, adjustments, capture, children] = await Promise.all([
      this.loadLines(orderId),
      this.loadAdjustments(orderId),
      this.loadCapture(orderId),
      this.loadChildren(orderId),
    ]);
    const voided = paymentVoidOf(capture);
    if (voided) return { issued: false, reason: voided.label };
    if (
      capture?.ocs_state !== 'captured' ||
      capture.ocs_captured_amount_cents == null
    ) {
      return { issued: false, reason: 'encaissement non confirmé' };
    }
    const expected = expectedCaptureCents(order, adjustments);
    if (capture.ocs_captured_amount_cents !== expected) {
      return {
        issued: false,
        reason: `écart d'encaissement : ${textFromCents(capture.ocs_captured_amount_cents)} € encaissés, ${textFromCents(expected)} € attendus`,
      };
    }

    const live = children.filter((c) => c.ord_ords_id !== CANCELLED);
    const unpaid = live.find((c) => c.ord_is_pay !== '1');
    if (unpaid) {
      return {
        issued: false,
        reason: `supplément ${unpaid.ord_id} non payé : obtenir l'accord du client ou annuler`,
      };
    }
    const paidSupplements: PaidSupplement[] = [];
    for (const child of live) {
      const childCapture = await this.loadCapture(child.ord_id);
      const childTotal = expectedCaptureCents(child, []);
      if (
        childCapture?.ocs_state !== 'captured' ||
        childCapture.ocs_captured_amount_cents !== childTotal
      ) {
        return {
          issued: false,
          reason: `supplément ${child.ord_id} non encaissé à son montant (${textFromCents(childTotal)} €)`,
        };
      }
      paidSupplements.push({
        order: child,
        lines: await this.loadLines(child.ord_id),
      });
    }

    let draft;
    try {
      draft = buildInvoiceDraft({
        order,
        lines,
        adjustments,
        paidSupplements,
        capturedCents: capture.ocs_captured_amount_cents,
      });
    } catch (e) {
      if (e instanceof BillingCalcError)
        return { issued: false, reason: e.message };
      throw e;
    }

    const snapshot: DocumentSnapshot = {
      seller: this.seller(),
      ...addresses,
      vatRatePercent: TVA_RATE_PERCENT,
      orderDate: order.ord_date,
      shippedAt: order.ord_date_ship,
      paidAt: order.ord_date_pay,
      paymentMeans: capture.ocs_payment_means ?? null,
    };
    const { data: invoiceNumber, error } = await this.callRpc<string>(
      'issue_order_invoice_atomic',
      {
        p_invoice: draft.invoice,
        p_lines: draft.lines,
        p_document: { ind_snapshot: snapshot },
      },
      { isServiceRole: true, source: 'internal' },
    );
    // Expédition et encaissement saisis en même temps : l'autre demande a émis.
    if ((error as { code?: string } | null)?.code === '23505')
      return { issued: false, reason: 'facture déjà émise' };
    if (error || !invoiceNumber) {
      throw new Error(
        `Émission de la facture de ${orderId} refusée : ${error?.message ?? 'numéro absent'}`,
      );
    }
    this.logger.log(`Facture ${invoiceNumber} émise pour ${orderId}`);

    let mail: MailDelivery | 'failed';
    try {
      const pdf = await this.renderPdf(orderId);
      const customer = await this.loadCustomer(orderId);
      mail = await this.mailService.sendInvoice(
        customer,
        { orderId, invoiceNumber, totalTtc: draft.invoice.inv_total_ttc },
        pdf.content,
      );
    } catch (e) {
      // La facture est émise et téléchargeable : seul le mail a échoué.
      this.logger.error(
        `Mail de la facture ${invoiceNumber} non envoyé : ${e}`,
      );
      mail = 'failed';
    }
    return { issued: true, invoiceNumber, mail };
  }

  /** Commande de l'historique : motif du refus, ou null si elle est facturable. */
  private beforeBillingStart(order: OrderRow): string | null {
    const since = parisDay(
      this.configService?.get<string>(ORDER_BILLING_SINCE),
    );
    if (!since)
      return `premier jour facturé non configuré (${ORDER_BILLING_SINCE})`;
    const day = parisDay(order.ord_date);
    return !day || day < since
      ? `commande antérieure au ${since} : aucune facture pour l'historique`
      : null;
  }

  /** Adresses figées à la commande, ou le motif du refus pour l'admin. */
  private billableAddresses(
    order: OrderRow,
  ): { billing: FrozenAddress; delivery: FrozenAddress } | { refusal: string } {
    const billing = frozenAddress(order.ord_billing_snapshot);
    const delivery = frozenAddress(order.ord_shipping_snapshot);
    if (!billing || !delivery) {
      const missing = billing ? 'livraison' : 'facturation';
      return {
        refusal: `adresse de ${missing} figée à la commande absente ou incomplète`,
      };
    }
    for (const [label, a] of [
      ['facturation', billing],
      ['livraison', delivery],
    ] as const) {
      if (!isMetropolitanFrance(a)) {
        return {
          refusal: `adresse de ${label} hors France métropolitaine (${a.zipCode}, ${a.country || 'pays non renseigné'}) : TVA à confirmer par le comptable, facture non émise`,
        };
      }
    }
    return { billing, delivery };
  }

  // ── Avoir ─────────────────────────────────────────────────────────────────

  /**
   * Émet un avoir total ou partiel sur la facture de la commande. Même suite de
   * numéros que les factures ; la facture d'origine n'est pas modifiée. Une
   * seconde demande avec la même clé rend le même avoir. Aucun mail, aucun
   * remboursement : la date et le moyen saisis sont ceux du remboursement fait
   * par ailleurs.
   */
  async issueCreditNote(
    orderId: string,
    input: CreditNoteInput,
    userId?: string,
  ): Promise<{ number: string; totalTtc: string; replayed: boolean }> {
    this.assertEnabled();
    const today = parisDay(new Date().toISOString()) ?? '';
    if (input.refundedOn > today) {
      throw new BadRequestException('Date de remboursement dans le futur');
    }
    // Deux tours : si un autre avoir est passé entre la lecture et l'émission,
    // la base refuse et le reste de la facture est relu une fois.
    for (let attempt = 1; ; attempt++) {
      const documents = await this.loadDocuments(orderId);
      const invoice = documents.find((d) => d.ind_kind === 'invoice');
      if (!invoice) {
        throw new ConflictException(
          `Aucune facture émise pour ${orderId} : pas d'avoir sans facture`,
        );
      }
      const known = documents.find(
        (d) => d.ind_idempotency_key === input.idempotencyKey,
      );
      if (known) return this.replayCreditNote(known, input);

      const previous = documents.filter((d) => d.ind_kind === 'credit_note');
      let draft;
      try {
        draft = buildCreditNoteDraft({
          invoiceNumber: invoice.ind_inv_id,
          totals: totalsOf(invoice),
          lines: await this.loadInvoiceLines(invoice.ind_inv_id),
          previous: previous.map((d) => ({
            totals: totalsOf(d),
            creditedLines: d.ind_credited_lines ?? [],
          })),
          request: input.lines,
          reason: input.reason,
        });
      } catch (e) {
        if (e instanceof BillingCalcError)
          throw new ConflictException(e.message);
        throw e;
      }

      const snapshot: DocumentSnapshot = {
        ...invoice.ind_snapshot,
        credit: {
          originDate: invoice.ind_created_at,
          settles: draft.settles,
          reason: input.reason,
          refundedOn: input.refundedOn,
          refundMeans: input.refundMeans,
        },
      };
      const { data: number, error } = await this.callRpc<string>(
        'issue_credit_note_atomic',
        {
          p_origin_inv_id: invoice.ind_inv_id,
          p_invoice: draft.invoice,
          p_lines: draft.lines,
          p_document: {
            ind_snapshot: snapshot,
            ind_credited_lines: draft.creditedLines,
            ind_idempotency_key: input.idempotencyKey,
            ind_created_by: userId ?? null,
            previous_count: previous.length,
          },
        },
        { isServiceRole: true, source: 'internal' },
      );
      if (number) {
        this.logger.log(
          `Avoir ${number} émis sur ${invoice.ind_inv_id} (commande ${orderId}, utilisateur ${userId ?? 'inconnu'})`,
        );
        return {
          number,
          totalTtc: draft.invoice.inv_total_ttc,
          replayed: false,
        };
      }
      const code = (error as { code?: string } | null)?.code;
      if (code === CREDIT_NOTE_STALE && attempt === 1) continue;
      const message = `Avoir sur ${invoice.ind_inv_id} refusé : ${error?.message ?? 'numéro absent'}`;
      if (code === CREDIT_NOTE_STALE || code === '23505' || code === 'P0001') {
        throw new ConflictException(message);
      }
      throw new Error(message);
    }
  }

  /** Demande déjà servie : même contenu → même avoir, sinon refus. */
  private replayCreditNote(known: DocumentRow, input: CreditNoteInput) {
    const credit = known.ind_snapshot.credit;
    const same =
      credit?.reason === input.reason &&
      credit.refundedOn === input.refundedOn &&
      credit.refundMeans === input.refundMeans &&
      // « Tout ce qui reste » solde toujours la facture : un avoir partiel
      // émis avec la même clé n'est pas la réponse à une demande d'avoir total.
      (input.lines === null
        ? credit.settles
        : sameLines(input.lines, known.ind_credited_lines ?? []));
    if (!same) {
      throw new ConflictException(
        `Demande déjà servie par l'avoir ${known.ind_inv_id} avec un autre contenu`,
      );
    }
    return {
      number: known.ind_inv_id,
      totalTtc: textFromCents(known.ind_total_ttc_cents),
      replayed: true,
    };
  }

  // ── Affichage : page du compte et PDF ─────────────────────────────────────

  /**
   * Facture et avoirs de la commande, si elle appartient au client. Le client
   * est vérifié sur la commande ET sur chaque document ; sinon liste vide, comme
   * pour une commande sans facture : rien ne fuit.
   */
  private async loadOwnedDocuments(
    orderId: string,
    customerId: string,
  ): Promise<DocumentRow[]> {
    const { data, error } = await this.supabase
      .from(TABLES.xtr_order)
      .select('ord_id, ord_cst_id')
      .eq('ord_id', orderId)
      .maybeSingle();
    if (error) throw readError('de la commande', error);
    if (!data || String(data.ord_cst_id) !== String(customerId)) return [];
    const documents = await this.loadDocuments(orderId);
    return documents.filter((d) => String(d.ind_cst_id) === String(customerId));
  }

  /**
   * Facture et avoirs du client connecté, prêts à afficher. `invoice` null si
   * le drapeau est éteint, si la facture n'existe pas encore ou si la commande
   * n'est pas la sienne.
   */
  async findCustomerDocuments(
    orderId: string,
    customerId: string,
  ): Promise<{
    seller: SellerIdentity;
    invoice: { invoiceNumber: string; issuedAt: string | null } | null;
    documents: BillingDocumentView[];
  }> {
    const documents = this.isEnabled()
      ? await this.loadOwnedDocuments(orderId, customerId)
      : [];
    const invoice = documents.find((d) => d.ind_kind === 'invoice');
    return {
      seller: this.seller(),
      invoice: invoice
        ? {
            invoiceNumber: invoice.ind_inv_id,
            issuedAt: invoice.ind_created_at,
          }
        : null,
      documents: await Promise.all(
        documents.map(async (d) =>
          buildDocumentView(d, await this.loadInvoiceLines(d.ind_inv_id)),
        ),
      ),
    };
  }

  /**
   * PDF de la facture de la commande, ou de l'avoir `creditNumber`. Construit
   * depuis le document figé, jamais recalculé. `ownerCustomerId` : le client
   * connecté ; 404 si la commande ou le document n'est pas à lui.
   */
  async renderPdf(
    orderId: string,
    options: { ownerCustomerId?: string; creditNumber?: string } = {},
  ): Promise<{ filename: string; content: Buffer }> {
    this.assertEnabled();
    const { ownerCustomerId, creditNumber } = options;
    const documents =
      ownerCustomerId === undefined
        ? await this.loadDocuments(orderId)
        : await this.loadOwnedDocuments(orderId, ownerCustomerId);
    const doc = documents.find((d) =>
      creditNumber === undefined
        ? d.ind_kind === 'invoice'
        : d.ind_kind === 'credit_note' && d.ind_inv_id === creditNumber,
    );
    if (!doc) {
      throw new NotFoundException(
        creditNumber === undefined ? 'Facture non trouvée' : 'Avoir non trouvé',
      );
    }
    const lines = await this.loadInvoiceLines(doc.ind_inv_id);
    return {
      filename: `${doc.ind_kind === 'invoice' ? 'facture' : 'avoir'}-${doc.ind_inv_id}.pdf`,
      content: renderBillingPdf(buildDocumentView(doc, lines)),
    };
  }
}
