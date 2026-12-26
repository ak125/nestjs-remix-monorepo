/**
 * Mandat CG — « Écrire au client » depuis la fiche commande.
 *
 * Aucun message écrit à la main ne part sans un clic explicite après l'aperçu :
 * la fiche lit les modèles préremplis (`getComposer`), affiche l'aperçu rendu
 * ici même (`preview`), puis envoie (`send`).
 *
 * Mandat NQ-2 : `sendAutomatic` envoie les mails d'annulation et de
 * remboursement, appelé par OrderEmailListener seul, facturation allumée. Même
 * réservation, même transport, mêmes traces ; la clé est la nature du mail, donc
 * un seul mail par commande et par nature.
 *
 * Aperçu obligatoire : `preview` rend un jeton signé par le serveur (HMAC,
 * SESSION_SECRET) qui lie l'auteur, la commande, le destinataire, le modèle,
 * l'objet, le texte et le HTML rendu. `send` recalcule tout et refuse un jeton
 * absent, périmé ou qui ne correspond pas exactement. Rien n'est stocké.
 *
 * Trace de chaque envoi :
 * - une ligne `___xtr_msg` liée à la commande (`msg_ord_id`, objet, contenu),
 *   visible dans la messagerie de l'espace client ;
 * - une ligne `__admin_audit_log` (commande, auteur, résultat), qui sert aussi
 *   d'historique : elle est indexée par (type, id) alors que `___xtr_msg` n'a
 *   aucun index sur `msg_ord_id`.
 *
 * Idempotence : l'identifiant de la ligne `___xtr_msg` dérive de la clé
 * `requestId` tirée par le serveur à l'aperçu et portée par le jeton. La ligne
 * est réservée AVANT l'envoi ; une seconde demande bute sur la clé primaire et
 * n'envoie rien. La réservation n'est retirée que si le mail n'est
 * certainement pas parti. Résultat inconnu ⇒ elle reste, la fiche le dit, et
 * aucun renvoi automatique n'a lieu.
 */
import {
  BadRequestException,
  ConflictException,
  Injectable,
  Logger,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import {
  createHash,
  createHmac,
  randomUUID,
  timingSafeEqual,
} from 'node:crypto';
import { TABLES } from '@repo/database-types';
import { OrderStatus, orderFulfilment } from '@repo/domain-commerce';
import { SupabaseBaseService } from '@database/services/supabase-base.service';
import {
  MailService,
  customerMessageFragment,
  isMailProvenUnsent,
  type MailDelivery,
} from '../../../services/mail.service';
// Import direct : l'index de messages charge MessagesModule, qui importe OrdersModule.
import { assertMessageFields } from '../../messages/message-fields.util';
import {
  customerMailOutcome,
  type CancellationOrigin,
  type CustomerMailOutcome,
} from '../events/order.events';
import {
  PLACEHOLDER_MARK,
  buildAllCustomerMails,
  buildAutomaticMail,
  templateAfterCancellation,
  templateBlockedReason,
  type AutomaticMailFact,
  type CustomerMailContext,
  type CustomerMailTemplate,
  type PaymentProof,
} from './customer-mail-templates';
import { textFromCents } from './order-billing.calc';
import { OrderBillingService } from './order-billing.service';
import { centimesDuTexte } from './orders.service';

const AUDIT_SENT = 'customer_mail_sent';
const AUDIT_UNCONFIRMED = 'customer_mail_unconfirmed';
const AUDIT_TABLE = '__admin_audit_log';
const AUDIT_CAPTURE_STATE = 'capture_state_recorded';
/** Au-delà, la liste est dite incomplète plutôt que tronquée en silence. */
const MAX_CAPTURE_ENTRIES = 200;

/** Refus du mail « jamais débitée », affichés à l'admin. */
const WRITE_BY_HAND = 'écrivez au client à la main';
export const CAPTURE_WAS_RECORDED = `un encaissement ou un remboursement a déjà été saisi pour cette commande ; ${WRITE_BY_HAND}`;

const ORDER_COLUMNS =
  'ord_id, ord_cst_id, ord_date, ord_ords_id, ord_is_pay, ord_date_pay, ord_total_ttc, ord_parent, ord_date_ship, ord_date_deliv';

interface MailOrder {
  ord_id: string;
  ord_cst_id: string | number;
  ord_date: string | null;
  ord_ords_id: string | null;
  ord_is_pay: string | null;
  ord_date_pay: string | null;
  ord_total_ttc: string | null;
  ord_parent: string | null;
  ord_date_ship: string | null;
  ord_date_deliv: string | null;
}

interface MailCustomer {
  cst_mail: string | null;
  cst_fname: string | null;
  cst_name: string | null;
}

const PREVIEW_TTL_MS = 30 * 60 * 1000;

interface CustomerMailInput {
  template: CustomerMailTemplate;
  subject: string;
  body: string;
}

type CustomerMailHistoryEntry = {
  msgId: string;
  sentAt: string | null;
  authorId: string | null;
  template: string | null;
  subject: string | null;
  delivery: string | null;
  content: string | null;
};

type CustomerMailSendResult =
  | {
      status: Exclude<MailDelivery, 'dry-run'>;
      msgId: string;
      auditRecorded: boolean;
    }
  | { status: 'already-processed'; msgId: string }
  /** Envoi en cours ailleurs, ou résultat inconnu : à vérifier, pas à refaire. */
  | { status: 'unconfirmed'; msgId: string };

/** Fait déclencheur d'un mail automatique, avant contrôle du montant. */
export type AutomaticMailRequest =
  | Extract<AutomaticMailFact, { nature: 'cancelled-unpaid' }>
  | {
      nature: 'payment-voided';
      reason: string;
      /** Saisie remplacée par celle-ci ; null = première saisie. */
      previous: { checkedAt: string } | null;
    }
  | {
      nature: 'payment-refunded';
      reason: string;
      refundedAmountCents: number | undefined;
      /** Montant encaissé enregistré avant la saisie, s'il existait. */
      capturedAmountCents: number | null;
    };

/** Un envoi à réserver puis à remettre au transport. */
interface Delivery {
  orderId: string;
  customerId: string;
  actorId: string | null;
  /** Clé de l'envoi : même commande + même clé ⇒ un seul mail. */
  requestId: string;
  recipient: string;
  template: string;
  subject: string;
  body: string;
}

/** Ce que l'aperçu fige ; l'envoi doit présenter exactement la même chose. */
interface PreviewBinding extends CustomerMailInput {
  actorId: string;
  orderId: string;
  recipient: string;
  html: string;
}

/** Identifiant `___xtr_msg` déterministe : même commande + même clé ⇒ même ligne. */
function customerMailMessageId(orderId: string, requestId: string): string {
  return `cg_${createHash('sha256')
    .update(`${orderId}:${requestId}`)
    .digest('hex')
    .slice(0, 32)}`;
}

function missingPlaceholders(
  input: Pick<CustomerMailInput, 'subject' | 'body'>,
): boolean {
  return (
    input.subject.includes(PLACEHOLDER_MARK) ||
    input.body.includes(PLACEHOLDER_MARK)
  );
}

/**
 * Saisie d'état lue au journal ; null si elle est illisible. L'heure est
 * comparée en nombre : la base ne la rend pas dans le format écrit.
 */
function captureEntryOf(value: unknown): { state: string; at: number } | null {
  if (typeof value !== 'object' || value === null) return null;
  const { state, checkedAt } = value as Record<string, unknown>;
  const at = typeof checkedAt === 'string' ? Date.parse(checkedAt) : NaN;
  return typeof state === 'string' && !Number.isNaN(at) ? { state, at } : null;
}

/** Une adresse et une seule, sinon null. */
function recipientOf(customer: MailCustomer | null) {
  const mail = customer?.cst_mail?.trim() ?? '';
  return /^[^\s,;<>"]+@[^\s,;<>"@]+$/.test(mail) ? mail : null;
}

/**
 * Montant remboursé, s'il est exactement le montant de référence : l'encaissé
 * enregistré, sinon le total de la commande. Sinon refus : un remboursement
 * partiel ou incertain s'écrit à la main.
 */
function fullRefundCents(
  request: Extract<AutomaticMailRequest, { nature: 'payment-refunded' }>,
  order: MailOrder,
): number {
  const refunded = request.refundedAmountCents;
  if (!refunded) throw new ConflictException('montant remboursé absent ou nul');
  const reference =
    request.capturedAmountCents ?? centimesDuTexte(order.ord_total_ttc);
  if (!reference) {
    throw new ConflictException('montant de référence illisible');
  }
  if (refunded !== reference) {
    throw new ConflictException(
      `montant remboursé (${textFromCents(refunded)} €) différent du montant de référence (${textFromCents(reference)} €)`,
    );
  }
  return refunded;
}

@Injectable()
export class OrderCustomerMailService extends SupabaseBaseService {
  protected readonly logger = new Logger(OrderCustomerMailService.name);

  constructor(
    private readonly mailService: MailService,
    private readonly billing: OrderBillingService,
    private readonly config: ConfigService,
  ) {
    super();
  }

  async getComposer(orderId: string) {
    const { order, customer } = await this.loadOrder(orderId);
    const context = await this.mailContext(order, customer);
    const proof = await this.readPaymentProof(orderId);
    const templates = buildAllCustomerMails(context).map((t) => ({
      ...t,
      blockedReason: this.blockedReason(t.template, proof, order),
    }));
    let history: CustomerMailHistoryEntry[] | null = null;
    let historyError: string | null = null;
    try {
      history = await this.history(orderId);
    } catch (e) {
      historyError = e instanceof Error ? e.message : String(e);
    }
    return {
      orderId: order.ord_id,
      recipient: recipientOf(customer),
      templates,
      cancellationTemplate: templateAfterCancellation(proof.state),
      history,
      historyError,
    };
  }

  /**
   * Aperçu : le HTML exact que `send` remettra au transport. Rien ne part, rien
   * n'est écrit. Le jeton d'envoi n'est rendu que si le texte est complet et le
   * destinataire connu.
   */
  async preview(orderId: string, input: CustomerMailInput, actorId: string) {
    assertMessageFields({ subject: input.subject, content: input.body });
    const { order, customer } = await this.loadOrder(orderId);
    await this.assertTemplateAllowed(order, input.template);
    const recipient = recipientOf(customer);
    const html = this.mailService.renderCustomerMessage(
      input.subject,
      input.body,
    );
    const complete = !missingPlaceholders(input);
    return {
      subject: input.subject,
      html,
      complete,
      recipient,
      previewToken:
        complete && recipient
          ? this.signPreview(
              { ...input, actorId, orderId, recipient, html },
              Date.now() + PREVIEW_TTL_MS,
              randomUUID(),
            )
          : null,
    };
  }

  async send(
    orderId: string,
    { previewToken, ...input }: CustomerMailInput & { previewToken: string },
    actorId: string,
  ): Promise<CustomerMailSendResult> {
    assertMessageFields({ subject: input.subject, content: input.body });
    if (missingPlaceholders(input)) {
      throw new BadRequestException(
        `Le texte contient encore « ${PLACEHOLDER_MARK} … » : complétez-le avant l'envoi`,
      );
    }
    const { order, customer } = await this.loadOrder(orderId);
    const recipient = recipientOf(customer);
    if (!recipient) {
      throw new BadRequestException(
        `Commande ${orderId} : client sans adresse mail utilisable, aucun envoi possible`,
      );
    }
    const requestId = this.verifyPreview(previewToken, {
      ...input,
      actorId,
      orderId,
      recipient,
      html: this.mailService.renderCustomerMessage(input.subject, input.body),
    });
    await this.assertTemplateAllowed(order, input.template);
    return this.deliver({
      ...input,
      orderId,
      customerId: String(order.ord_cst_id),
      actorId,
      requestId,
      recipient,
    });
  }

  /**
   * Mail automatique d'annulation ou de remboursement. Ne lève jamais : la
   * saisie de l'admin est déjà écrite, et la réponse dit ce qu'est devenu le
   * mail. Tout doute avant l'envoi ⇒ aucun mail, avec sa raison.
   */
  async sendAutomatic(
    orderId: string,
    request: AutomaticMailRequest,
    origin: CancellationOrigin | undefined,
    changedBy?: string,
  ): Promise<CustomerMailOutcome> {
    let delivery: Delivery;
    try {
      delivery = await this.prepareAutomatic(orderId, request, origin);
    } catch (e) {
      const reason = e instanceof Error ? e.message : String(e);
      this.logger.warn(
        `Mail automatique ${request.nature} non envoyé pour ${orderId} : ${reason}`,
      );
      return customerMailOutcome('not-sent', reason);
    }
    try {
      const { status } = await this.deliver({
        ...delivery,
        actorId: changedBy ?? null,
      });
      this.logger.log(
        `Mail automatique ${request.nature} pour ${orderId} : ${status}`,
      );
      switch (status) {
        case 'sent':
        case 'unconfirmed':
          return customerMailOutcome(status);
        case 'already-processed':
          return customerMailOutcome('already-sent');
        case 'test-transport':
          return customerMailOutcome('not-sent', "transport d'essai");
      }
    } catch (e) {
      const message = e instanceof Error ? e.message : String(e);
      this.logger.error(
        `Mail automatique ${request.nature} en échec pour ${orderId} : ${message}`,
      );
      // `deliver` ne lève cette erreur que si rien n'est parti.
      return e instanceof ServiceUnavailableException
        ? customerMailOutcome('not-sent', message)
        : customerMailOutcome('unconfirmed');
    }
  }

  /** Relit la commande et refuse, par une erreur, tout envoi douteux. */
  private async prepareAutomatic(
    orderId: string,
    request: AutomaticMailRequest,
    origin: CancellationOrigin | undefined,
  ): Promise<Delivery> {
    if (!origin) {
      throw new ConflictException(
        'origine non choisie (demandée par le client ou de notre fait)',
      );
    }
    const { order, customer } = await this.loadOrder(orderId);
    let fact: AutomaticMailFact;
    if (request.nature === 'cancelled-unpaid') {
      if (order.ord_ords_id !== OrderStatus.CANCELLED) {
        throw new ConflictException("la commande n'est pas annulée");
      }
      // Même règle que cancel_order_atomic : drapeau ou date de paiement.
      if (order.ord_is_pay !== '0' || order.ord_date_pay) {
        throw new ConflictException(
          order.ord_is_pay === '1' || order.ord_date_pay
            ? 'la commande est payée'
            : 'état de paiement illisible',
        );
      }
      fact = request;
    } else {
      await this.assertNotFulfilled(order);
      const { reason } = request;
      if (request.nature === 'payment-voided') {
        await this.assertNeverCaptured(orderId, request.previous);
        fact = { nature: request.nature, reason };
      } else {
        fact = {
          nature: request.nature,
          reason,
          refundedAmountCents: fullRefundCents(request, order),
        };
      }
    }
    const recipient = recipientOf(customer);
    if (!recipient) {
      throw new ConflictException('client sans adresse mail utilisable');
    }
    const mail = buildAutomaticMail(
      fact,
      origin,
      await this.mailContext(order, customer),
    );
    if (missingPlaceholders(mail)) {
      throw new ConflictException('date ou pièces de la commande illisibles');
    }
    assertMessageFields({ subject: mail.subject, content: mail.body });
    return {
      ...mail,
      orderId,
      customerId: String(order.ord_cst_id),
      actorId: null,
      requestId: `auto:${fact.nature}`,
      recipient,
      template: `auto-${fact.nature}`,
    };
  }

  /**
   * Expédiée, livrée ou facturée ⇒ refus : un retour n'est pas une pièce
   * indisponible. Un supplément suit sa commande d'origine, qui porte
   * l'expédition et la facture.
   */
  private async assertNotFulfilled(order: MailOrder): Promise<void> {
    const parentId =
      order.ord_parent && order.ord_parent !== '0' ? order.ord_parent : null;
    const parent = parentId ? (await this.loadOrder(parentId)).order : null;
    for (const o of parent ? [order, parent] : [order]) {
      if (orderFulfilment(o) || o.ord_date_ship || o.ord_date_deliv) {
        throw new ConflictException('commande déjà expédiée ou livrée');
      }
    }
    const { invoice } = await this.billing.getBilling(parentId ?? order.ord_id);
    if (invoice) throw new ConflictException('commande déjà facturée');
  }

  /**
   * « Aucun montant ne sera prélevé » serait faux après un encaissement, même
   * corrigé depuis. La table d'état ne garde que la dernière saisie : le journal
   * admin garde les autres, mais son écriture peut échouer sans bloquer la
   * saisie. Chaque saisie désigne celle qu'elle a remplacée ; si celle-ci manque
   * au journal, il est incomplet et le mail est refusé.
   */
  private async assertNeverCaptured(
    orderId: string,
    previous: { checkedAt: string } | null,
  ): Promise<void> {
    // Index existant (aal_entity_type, aal_entity_id).
    const { data, error } = await this.supabase
      .from(AUDIT_TABLE)
      .select('aal_old_value, aal_new_value')
      .eq('aal_entity_type', 'order')
      .eq('aal_entity_id', orderId)
      .eq('aal_action', AUDIT_CAPTURE_STATE)
      .limit(MAX_CAPTURE_ENTRIES);
    if (error || !data) {
      throw new ConflictException(
        `journal des saisies illisible ; ${WRITE_BY_HAND}`,
      );
    }
    const entries = (
      data as Array<{
        aal_old_value: { previous?: unknown } | null;
        aal_new_value: unknown;
      }>
    ).map((r) => ({
      entry: captureEntryOf(r.aal_new_value),
      replaced: r.aal_old_value?.previous ?? null,
    }));
    const states = entries.flatMap(({ entry, replaced }) => [
      entry?.state,
      captureEntryOf(replaced)?.state,
    ]);
    if (states.some((s) => s === 'captured' || s === 'refunded')) {
      throw new ConflictException(CAPTURE_WAS_RECORDED);
    }
    const recorded = new Set(entries.map(({ entry }) => entry?.at));
    const complete =
      entries.length < MAX_CAPTURE_ENTRIES &&
      (previous === null || recorded.has(Date.parse(previous.checkedAt))) &&
      entries.every(({ entry, replaced }) => {
        if (!entry) return false;
        if (replaced === null) return true;
        const before = captureEntryOf(replaced);
        return !!before && recorded.has(before.at);
      });
    if (!complete) {
      throw new ConflictException(
        `journal des saisies incomplet ; ${WRITE_BY_HAND}`,
      );
    }
  }

  /**
   * Réserve la ligne `___xtr_msg`, envoie, journalise. Lève
   * ServiceUnavailableException si, et seulement si, rien n'est parti.
   */
  private async deliver(d: Delivery): Promise<CustomerMailSendResult> {
    const { orderId, actorId, requestId } = d;
    if (!this.mailService.isCustomerServiceMailbox()) {
      throw new ServiceUnavailableException(
        "Mail non envoyé : la boîte d'envoi configurée n'est pas celle du service client",
      );
    }

    const msgId = customerMailMessageId(orderId, requestId);
    const { error: reserveError } = await this.supabase
      .from(TABLES.xtr_msg)
      .insert({
        msg_id: msgId,
        msg_cst_id: d.customerId,
        msg_ord_id: orderId,
        msg_cnfa_id: actorId,
        msg_date: new Date().toISOString(),
        msg_subject: d.subject,
        msg_content: customerMessageFragment(d.body),
        msg_open: '0',
        msg_close: '0',
      });
    if (reserveError?.code === '23505') {
      return this.alreadyReserved(orderId, msgId);
    }
    if (reserveError) {
      throw new ServiceUnavailableException(
        `Trace du message non écrite (${reserveError.message}) : aucun mail envoyé`,
      );
    }

    const trace = { msgId, template: d.template, subject: d.subject };
    let delivery: MailDelivery;
    try {
      delivery = await this.mailService.sendCustomerMessage(
        d.recipient,
        d.subject,
        d.body,
      );
    } catch (e) {
      if (isMailProvenUnsent(e)) {
        await this.release(msgId);
        throw new ServiceUnavailableException(
          `Mail non envoyé : ${e instanceof Error ? e.message : String(e)}`,
        );
      }
      await this.audit(orderId, actorId, requestId, AUDIT_UNCONFIRMED, {
        ...trace,
        delivery: 'unconfirmed',
      });
      return { status: 'unconfirmed', msgId };
    }
    if (delivery === 'dry-run') {
      await this.release(msgId);
      throw new ServiceUnavailableException(
        "Transport de mail non configuré : rien n'est parti",
      );
    }
    const auditRecorded = await this.audit(
      orderId,
      actorId,
      requestId,
      AUDIT_SENT,
      { ...trace, delivery },
    );
    return { status: delivery, msgId, auditRecorded };
  }

  async history(orderId: string): Promise<CustomerMailHistoryEntry[]> {
    const { data, error } = await this.supabase
      .from(AUDIT_TABLE)
      .select('aal_created_at, aal_user_id, aal_new_value')
      .eq('aal_entity_type', 'order')
      .eq('aal_entity_id', orderId)
      .in('aal_action', [AUDIT_SENT, AUDIT_UNCONFIRMED])
      .order('aal_created_at', { ascending: false })
      .limit(50);
    if (error) {
      throw new Error(`Historique illisible : ${error.message}`);
    }
    const rows = (data ?? []) as Array<{
      aal_created_at: string | null;
      aal_user_id: string | null;
      aal_new_value: Record<string, unknown> | null;
    }>;
    const ids = rows
      .map((r) => r.aal_new_value?.msgId)
      .filter((v): v is string => typeof v === 'string');
    const contents = new Map<string, string | null>();
    if (ids.length) {
      // Lecture par clé primaire : pas de parcours de ___xtr_msg.
      const { data: msgs, error: msgError } = await this.supabase
        .from(TABLES.xtr_msg)
        .select('msg_id, msg_content')
        .in('msg_id', ids);
      if (msgError) {
        throw new Error(`Messages illisibles : ${msgError.message}`);
      }
      for (const m of (msgs ?? []) as Array<{
        msg_id: string;
        msg_content: string | null;
      }>) {
        contents.set(m.msg_id, m.msg_content);
      }
    }
    return rows.map((r) => {
      const v = r.aal_new_value ?? {};
      const msgId = typeof v.msgId === 'string' ? v.msgId : '';
      const text = (k: string) => (typeof v[k] === 'string' ? v[k] : null);
      return {
        msgId,
        sentAt: r.aal_created_at,
        authorId: r.aal_user_id,
        template: text('template'),
        subject: text('subject'),
        delivery: text('delivery'),
        content: contents.get(msgId) ?? null,
      };
    });
  }

  /**
   * Clé déjà utilisée : « déjà traité » seulement si le journal le prouve.
   * Sinon l'autre demande est en cours, ou son résultat est inconnu.
   */
  private async alreadyReserved(
    orderId: string,
    msgId: string,
  ): Promise<CustomerMailSendResult> {
    this.logger.warn(
      `Mail client ${msgId} (commande ${orderId}) déjà réservé : aucun second envoi`,
    );
    const { data, error } = await this.supabase
      .from(AUDIT_TABLE)
      .select('aal_new_value')
      .eq('aal_entity_type', 'order')
      .eq('aal_entity_id', orderId)
      .eq('aal_action', AUDIT_SENT)
      .order('aal_created_at', { ascending: false })
      .limit(50);
    const rows = (data ?? []) as Array<{
      aal_new_value: { msgId?: unknown } | null;
    }>;
    const proven =
      !error && rows.some(({ aal_new_value: v }) => v?.msgId === msgId);
    return { status: proven ? 'already-processed' : 'unconfirmed', msgId };
  }

  /** Journal admin. Son échec est signalé, jamais caché ni propagé. */
  private async audit(
    orderId: string,
    actorId: string | null,
    requestId: string,
    action: string,
    value: Record<string, unknown>,
  ): Promise<boolean> {
    let failure: string | null;
    try {
      const { error } = await this.supabase.from(AUDIT_TABLE).insert({
        aal_action: action,
        aal_entity_type: 'order',
        aal_entity_id: orderId,
        aal_user_id: actorId,
        aal_old_value: null,
        aal_new_value: value,
        aal_metadata: { requestId },
      });
      failure = error?.message ?? null;
    } catch (e) {
      failure = e instanceof Error ? e.message : String(e);
    }
    if (failure) {
      this.logger.error(
        `Mail client ${value.msgId} (${value.delivery}) : journal admin non écrit : ${failure}`,
      );
    }
    return !failure;
  }

  private async release(msgId: string): Promise<void> {
    const { error } = await this.supabase
      .from(TABLES.xtr_msg)
      .delete()
      .eq('msg_id', msgId);
    if (error) {
      this.logger.error(
        `Réservation ${msgId} non retirée après échec d'envoi : ${error.message}`,
      );
    }
  }

  // ── Jeton d'aperçu ────────────────────────────────────────────────────────

  private signPreview(b: PreviewBinding, expiresAt: number, requestId: string) {
    const secret = this.config.get<string>('SESSION_SECRET');
    if (!secret) {
      throw new ServiceUnavailableException(
        'Aperçu impossible : secret de session absent',
      );
    }
    const mac = createHmac('sha256', secret)
      .update(
        JSON.stringify([
          'order-customer-mail/v1',
          expiresAt,
          requestId,
          b.actorId,
          b.orderId,
          b.recipient,
          b.template,
          b.subject,
          b.body,
          b.html,
        ]),
      )
      .digest('base64url');
    return `${expiresAt}.${requestId}.${mac}`;
  }

  /** Rend la clé d'envoi portée par le jeton, ou refuse. */
  private verifyPreview(token: string, b: PreviewBinding): string {
    const [exp = '', requestId = ''] = token.split('.');
    const expected = Buffer.from(this.signPreview(b, Number(exp), requestId));
    const given = Buffer.from(token);
    if (
      given.length !== expected.length ||
      !timingSafeEqual(given, expected) ||
      Number(exp) <= Date.now()
    ) {
      throw new ConflictException(
        'Aperçu périmé ou différent de ce qui est envoyé : refaites l’aperçu, rien n’est parti',
      );
    }
    return requestId;
  }

  // ── Preuve de paiement ────────────────────────────────────────────────────

  private async readPaymentProof(
    orderId: string,
  ): Promise<{ state: PaymentProof; error: string | null }> {
    try {
      const { paymentVoid } = await this.billing.paymentVoid(orderId);
      return { state: paymentVoid?.state ?? null, error: null };
    } catch (e) {
      return { state: null, error: e instanceof Error ? e.message : String(e) };
    }
  }

  private blockedReason(
    template: CustomerMailTemplate,
    proof: { state: PaymentProof; error: string | null },
    order: MailOrder,
  ): string | null {
    const reason = templateBlockedReason(
      template,
      proof.state,
      order.ord_ords_id === OrderStatus.CANCELLED,
    );
    return reason && proof.error
      ? `État d'encaissement illisible : ${proof.error}`
      : reason;
  }

  private async assertTemplateAllowed(
    order: MailOrder,
    template: CustomerMailTemplate,
  ): Promise<void> {
    const reason = this.blockedReason(
      template,
      await this.readPaymentProof(order.ord_id),
      order,
    );
    if (reason) throw new ConflictException(`Modèle bloqué. ${reason}`);
  }

  // ── Lectures ──────────────────────────────────────────────────────────────

  private async loadOrder(orderId: string) {
    const { data: order, error } = await this.supabase
      .from(TABLES.xtr_order)
      .select(ORDER_COLUMNS)
      .eq('ord_id', orderId)
      .maybeSingle();
    if (error) {
      throw new ServiceUnavailableException(
        `Commande ${orderId} illisible : ${error.message}`,
      );
    }
    if (!order) {
      throw new NotFoundException(`Commande ${orderId} introuvable`);
    }
    const { data: customer, error: customerError } = await this.supabase
      .from(TABLES.xtr_customer)
      .select('cst_mail, cst_fname, cst_name')
      .eq('cst_id', order.ord_cst_id)
      .maybeSingle();
    if (customerError) {
      throw new ServiceUnavailableException(
        `Client de la commande ${orderId} illisible : ${customerError.message}`,
      );
    }
    return {
      order: order as unknown as MailOrder,
      customer: customer as MailCustomer | null,
    };
  }

  private async mailContext(
    order: MailOrder,
    customer: MailCustomer | null,
  ): Promise<CustomerMailContext> {
    const lines = await this.loadLines(order.ord_id);
    return {
      orderId: order.ord_id,
      orderDate: order.ord_date ?? null,
      customerFirstName: customer?.cst_fname ?? null,
      customerLastName: customer?.cst_name ?? null,
      lines: lines.map((l) => ({
        name: l.orl_pg_name ?? null,
        brand: l.orl_pm_name ?? null,
        reference: l.orl_art_ref ?? null,
        quantity: l.orl_art_quantity ?? null,
      })),
    };
  }

  private async loadLines(orderId: string) {
    const { data, error } = await this.supabase
      .from(TABLES.xtr_order_line)
      .select('orl_pg_name, orl_pm_name, orl_art_ref, orl_art_quantity')
      .eq('orl_ord_id', orderId);
    if (error) {
      throw new ServiceUnavailableException(
        `Lignes de la commande ${orderId} illisibles : ${error.message}`,
      );
    }
    return (data ?? []) as Array<{
      orl_pg_name: string | null;
      orl_pm_name: string | null;
      orl_art_ref: string | null;
      orl_art_quantity: string | number | null;
    }>;
  }
}
