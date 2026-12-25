/**
 * Mandat CG — « Écrire au client » depuis la fiche commande.
 *
 * Aucun mail ne part sans un clic explicite après l'aperçu : la fiche lit les
 * modèles préremplis (`getComposer`), affiche l'aperçu rendu ici même
 * (`preview`), puis envoie (`send`).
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
  PLACEHOLDER_MARK,
  buildAllCustomerMails,
  templateAfterCancellation,
  templateBlockedReason,
  type CustomerMailTemplate,
  type PaymentProof,
} from './customer-mail-templates';
import { OrderBillingService } from './order-billing.service';

const AUDIT_SENT = 'customer_mail_sent';
const AUDIT_UNCONFIRMED = 'customer_mail_unconfirmed';
const AUDIT_TABLE = '__admin_audit_log';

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

function missingPlaceholders(input: CustomerMailInput): boolean {
  return (
    input.subject.includes(PLACEHOLDER_MARK) ||
    input.body.includes(PLACEHOLDER_MARK)
  );
}

/** Une adresse et une seule, sinon null. */
function recipientOf(customer: { cst_mail: string | null } | null) {
  const mail = customer?.cst_mail?.trim() ?? '';
  return /^[^\s,;<>"]+@[^\s,;<>"@]+$/.test(mail) ? mail : null;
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
    const lines = await this.loadLines(orderId);
    const proof = await this.readPaymentProof(orderId);
    const templates = buildAllCustomerMails({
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
    }).map((t) => ({
      ...t,
      blockedReason: this.blockedReason(t.template, proof),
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
    const { customer } = await this.loadOrder(orderId);
    await this.assertTemplateAllowed(orderId, input.template);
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
    await this.assertTemplateAllowed(orderId, input.template);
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
        msg_cst_id: String(order.ord_cst_id),
        msg_ord_id: orderId,
        msg_cnfa_id: actorId,
        msg_date: new Date().toISOString(),
        msg_subject: input.subject,
        msg_content: customerMessageFragment(input.body),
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

    const trace = { msgId, template: input.template, subject: input.subject };
    let delivery: MailDelivery;
    try {
      delivery = await this.mailService.sendCustomerMessage(
        recipient,
        input.subject,
        input.body,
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
    actorId: string,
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
  ): string | null {
    const reason = templateBlockedReason(template, proof.state);
    return reason && proof.error
      ? `État d'encaissement illisible : ${proof.error}`
      : reason;
  }

  private async assertTemplateAllowed(
    orderId: string,
    template: CustomerMailTemplate,
  ): Promise<void> {
    const reason = this.blockedReason(
      template,
      await this.readPaymentProof(orderId),
    );
    if (reason) throw new ConflictException(`Modèle bloqué. ${reason}`);
  }

  // ── Lectures ──────────────────────────────────────────────────────────────

  private async loadOrder(orderId: string) {
    const { data: order, error } = await this.supabase
      .from(TABLES.xtr_order)
      .select('ord_id, ord_cst_id, ord_date')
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
      order: order as {
        ord_id: string;
        ord_cst_id: string | number;
        ord_date: string | null;
      },
      customer: customer as {
        cst_mail: string | null;
        cst_fname: string | null;
        cst_name: string | null;
      } | null,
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
