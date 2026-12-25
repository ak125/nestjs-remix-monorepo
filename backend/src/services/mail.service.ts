/**
 * Service Mail unifie pour tous les emails transactionnels
 * Utilise Gmail OAuth2 via Nodemailer + ConfigService
 *
 * Templates :
 * - Mots de passe : password-changed, password-reset, password-reset-confirmation
 * - Commandes : confirmation, expedition, rappel paiement, annulation
 * - Compte : activation guest
 * - Contact : avis interne à la réception d'une demande
 */

import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as nodemailer from 'nodemailer';
import { SITE_ORIGIN } from '../config/app.config';
import { RETURN_POLICY } from '../modules/cart';

/**
 * Issue réelle d'un envoi. `dry-run` = transport non configuré : rien n'est
 * parti, seule une ligne de log a été écrite. Un appelant qui persiste un état
 * « envoyé » doit exiger `sent`.
 */
export type MailDelivery = 'sent' | 'dry-run' | 'test-transport';

/** Pièce jointe (facture PDF du mandat BM). */
export interface MailAttachment {
  filename: string;
  content: Buffer;
  contentType: string;
}

export interface MailOptions {
  to: string;
  subject: string;
  template: string;
  context: Record<string, unknown>;
}

export interface OrderLineEmailData {
  orl_pg_name: string;
  orl_art_ref: string | null;
  orl_pm_name: string | null;
  orl_art_quantity: string | number;
  orl_art_price_sell_unit_ttc: string | number;
  orl_art_price_sell_ttc: string | number;
  orl_art_deposit_unit_ttc?: string | number | null;
}

export interface OrderEmailData {
  ord_id: string | number;
  ord_total_ttc: string | number;
  ord_amount_ttc?: string | number;
  ord_deposit_ttc?: string | number;
  ord_shipping_fee_ttc?: string | number;
  ord_date: string;
  lines?: OrderLineEmailData[];
}

export interface CustomerEmailData {
  cst_mail: string;
  cst_fname: string;
  cst_name: string;
}

/** Demande déposée par le formulaire de contact, telle que saisie. */
export interface ContactRequestEmailData {
  ticketId: string;
  subject: string;
  name: string;
  email: string;
  phone?: string | null;
  message: string;
}

/** Échappe une valeur avant de l'insérer dans le HTML d'un mail. */
function escapeHtml(value: unknown): string {
  return String(value ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

@Injectable()
export class MailService {
  private readonly logger = new Logger(MailService.name);
  private transporter: nodemailer.Transporter | null = null;
  private fromEmail: string;
  private appUrl: string;
  private isConfigured = false;
  private testTransport = false;

  constructor(private readonly configService: ConfigService) {
    const clientId = this.configService.get<string>('GMAIL_CLIENT_ID');
    const clientSecret = this.configService.get<string>('GMAIL_CLIENT_SECRET');
    const refreshToken = this.configService.get<string>('GMAIL_REFRESH_TOKEN');
    const userEmail =
      this.configService.get<string>('GMAIL_USER_EMAIL') ||
      'contact@automecanik.com';
    this.appUrl = this.configService.get<string>('APP_URL') || SITE_ORIGIN;
    this.fromEmail = `Automecanik <${userEmail}>`;

    const appPassword = this.configService.get<string>('GMAIL_APP_PASSWORD');

    // Mandat BM : transport d'essai. Prioritaire sur Gmail : aucun message ne
    // quitte le serveur (nodemailer jsonTransport sérialise le message et le
    // rend à l'appelant). Le DEV porte des identifiants Gmail réels : sans ce
    // drapeau, un essai d'expédition y enverrait un vrai mail au client.
    if (this.configService.get<string>('MAIL_TEST_TRANSPORT') === 'true') {
      this.transporter = nodemailer.createTransport({ jsonTransport: true });
      this.isConfigured = true;
      this.testTransport = true;
      this.logger.warn(
        'Mail transport = TEST (jsonTransport) — aucun mail réel ne part',
      );
    } else if (clientId && clientSecret && refreshToken) {
      this.transporter = nodemailer.createTransport({
        host: 'smtp.gmail.com',
        port: 587,
        secure: false,
        auth: {
          type: 'OAuth2',
          user: userEmail,
          clientId,
          clientSecret,
          refreshToken,
        },
      } as nodemailer.TransportOptions);
      this.isConfigured = true;
      this.logger.log('Mail transport configured (Gmail OAuth2)');
    } else if (appPassword && userEmail) {
      this.transporter = nodemailer.createTransport({
        host: 'smtp.gmail.com',
        port: 587,
        secure: false,
        auth: { user: userEmail, pass: appPassword },
      });
      this.isConfigured = true;
      this.logger.log('Mail transport configured (Gmail App Password)');
    } else {
      this.logger.warn(
        'Gmail credentials missing — emails will be logged only',
      );
    }
  }

  // ============================================================
  // API GENERIQUE (templates par nom)
  // ============================================================

  async sendMail(options: MailOptions): Promise<void> {
    const html = this.renderTemplate(options.template, options.context);
    await this.doSend(options.to, options.subject, html);
  }

  // ============================================================
  // API COMMANDES / PAIEMENTS
  // ============================================================

  async sendOrderConfirmation(
    order: OrderEmailData,
    customer: CustomerEmailData,
  ): Promise<void> {
    const html = this.getOrderConfirmationTemplate(order, customer);
    await this.doSend(
      customer.cst_mail,
      `Commande ${order.ord_id} confirmee - Automecanik`,
      html,
    );
  }

  async sendShippingNotification(
    order: OrderEmailData,
    customer: CustomerEmailData,
    trackingNumber: string,
    trackingUrl?: string,
  ): Promise<void> {
    // Sans lien de suivi enregistré (facturation éteinte), le mail d'origine.
    const html = trackingUrl
      ? this.getShippingTemplate(
          { ...order, ord_id: escapeHtml(order.ord_id) },
          {
            ...customer,
            cst_fname: escapeHtml(customer.cst_fname),
            cst_name: escapeHtml(customer.cst_name),
          },
          escapeHtml(trackingNumber),
          {
            follow: escapeHtml(
              /^https:\/\//.test(trackingUrl)
                ? trackingUrl
                : `https://www.laposte.fr/outils/suivre-vos-envois?code=${encodeURIComponent(trackingNumber)}`,
            ),
            account: escapeHtml(
              `${this.appUrl}/account/orders/${encodeURIComponent(String(order.ord_id))}`,
            ),
          },
        )
      : this.getShippingTemplate(order, customer, trackingNumber);
    await this.doSend(
      customer.cst_mail,
      `Commande ${order.ord_id} expediee - Automecanik`,
      html,
    );
  }

  /**
   * Mandat BM : la commande coûte plus cher que payé. Le client reçoit le
   * motif et le lien de paiement du supplément ; sans son accord, la commande
   * est annulée avant encaissement (action admin existante).
   */
  async sendSupplementPaymentRequest(
    customer: CustomerEmailData,
    data: {
      parentOrderId: string;
      supplementOrderId: string;
      amountTtc: string;
      reason: string;
      paymentUrl: string;
    },
  ): Promise<MailDelivery> {
    const amount = escapeHtml(data.amountTtc.replace('.', ','));
    const html = `<!DOCTYPE html><html><head><meta charset="utf-8"></head>
<body style="font-family: Arial, sans-serif; color: #1f2937; line-height: 1.6;">
  <p>Bonjour ${escapeHtml(customer.cst_fname)} ${escapeHtml(customer.cst_name)},</p>
  <p>Pour préparer votre commande <strong>#${escapeHtml(data.parentOrderId)}</strong>, un supplément de <strong>${amount} € TTC</strong> est nécessaire.</p>
  <p><strong>Motif :</strong> ${escapeHtml(data.reason)}</p>
  <p>Si vous êtes d'accord, réglez ce supplément ici :</p>
  <p><a href="${escapeHtml(data.paymentUrl)}" style="display:inline-block;background:#2563eb;color:#fff;padding:12px 24px;border-radius:6px;text-decoration:none;font-weight:bold;">Payer le supplément (${amount} €)</a></p>
  <p>Sans votre accord, votre commande sera annulée avant tout encaissement : rien ne vous sera prélevé.</p>
  <p>Référence du supplément : ${escapeHtml(data.supplementOrderId)}</p>
</body></html>`;
    return this.doSend(
      customer.cst_mail,
      `Commande ${data.parentOrderId} : supplément à valider - Automecanik`,
      html,
    );
  }

  /** Mandat BM : facture émise à l'expédition, PDF joint. */
  async sendInvoice(
    customer: CustomerEmailData,
    data: { orderId: string; invoiceNumber: string; totalTtc: string },
    pdf: Buffer,
  ): Promise<MailDelivery> {
    const accountUrl = escapeHtml(
      `${this.appUrl}/account/orders/${encodeURIComponent(data.orderId)}`,
    );
    const html = `<!DOCTYPE html><html><head><meta charset="utf-8"></head>
<body style="font-family: Arial, sans-serif; color: #1f2937; line-height: 1.6;">
  <p>Bonjour ${escapeHtml(customer.cst_fname)} ${escapeHtml(customer.cst_name)},</p>
  <p>Veuillez trouver ci-joint la facture <strong>${escapeHtml(data.invoiceNumber)}</strong> de votre commande <strong>#${escapeHtml(data.orderId)}</strong>, d'un montant de <strong>${escapeHtml(data.totalTtc.replace('.', ','))} € TTC</strong>.</p>
  <p>Elle reste téléchargeable dans votre espace client : <a href="${accountUrl}">${accountUrl}</a></p>
</body></html>`;
    return this.doSend(
      customer.cst_mail,
      `Facture ${data.invoiceNumber} - commande ${data.orderId} - Automecanik`,
      html,
      [
        {
          filename: `facture-${data.invoiceNumber}.pdf`,
          content: pdf,
          contentType: 'application/pdf',
        },
      ],
    );
  }

  async sendPaymentReminder(
    order: OrderEmailData,
    customer: CustomerEmailData,
  ): Promise<void> {
    const html = this.getPaymentReminderTemplate(order, customer);
    await this.doSend(
      customer.cst_mail,
      `Rappel : Paiement en attente pour commande ${order.ord_id}`,
      html,
    );
  }

  async sendCancellationEmail(
    order: OrderEmailData,
    customer: CustomerEmailData,
    reason: string,
  ): Promise<void> {
    const html = this.getCancellationTemplate(order, customer, reason);
    await this.doSend(
      customer.cst_mail,
      `Commande ${order.ord_id} annulee - Automecanik`,
      html,
    );
  }

  async sendRefundConfirmation(
    order: OrderEmailData,
    customer: CustomerEmailData,
    amount: number,
    reason: string,
  ): Promise<void> {
    const formattedAmount = amount.toFixed(2).replace('.', ',');
    const body = `
      <p>Bonjour <strong>${customer.cst_fname} ${customer.cst_name}</strong>,</p>
      <p>Nous vous confirmons le remboursement de votre commande <strong>#${order.ord_id}</strong>.</p>
      <div class="info-box" style="border-left-color:#10b981;background:#f0fdf4;">
        <p style="margin:0 0 12px;font-weight:600;color:#059669;">Remboursement confirme</p>
        <p style="margin:0 0 8px;color:#065f46;"><strong>Montant :</strong> ${formattedAmount} EUR</p>
        <p style="margin:0;color:#065f46;"><strong>Raison :</strong> ${reason}</p>
      </div>
      <p>Le remboursement sera credite sur votre moyen de paiement sous 5 a 7 jours ouvres.</p>
      <p>Pour toute question, n'hesitez pas a nous contacter.</p>
      <div class="cta"><a href="${this.appUrl}/account/orders">Voir mes commandes</a></div>`;
    const html = this.wrapLayout(
      'Remboursement Confirme',
      'linear-gradient(135deg,#10b981 0%,#059669 100%)',
      body,
    );
    await this.doSend(
      customer.cst_mail,
      `Remboursement commande ${order.ord_id} - Automecanik`,
      html,
    );
  }

  async sendWelcomeEmail(email: string, firstName: string): Promise<void> {
    const html = this.getWelcomeTemplate(firstName);
    await this.doSend(email, 'Bienvenue sur Automecanik !', html);
  }

  async sendAdminOrderNotification(
    order: OrderEmailData,
    customer: CustomerEmailData,
  ): Promise<void> {
    const adminEmail = this.configService.get<string>('ADMIN_ORDER_EMAIL');
    if (!adminEmail) {
      this.logger.warn(
        'ADMIN_ORDER_EMAIL not set — skipping admin notification',
      );
      return;
    }

    const amount = parseFloat(String(order.ord_total_ttc || 0)).toFixed(2);
    const date = new Date(order.ord_date).toLocaleDateString('fr-FR', {
      day: 'numeric',
      month: 'long',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
    });

    const html = this.wrapLayout(
      'Nouvelle commande payee',
      '#10b981',
      `<p><strong>Commande #${order.ord_id}</strong> payee avec succes.</p>
      <table style="width:100%;border-collapse:collapse;margin:16px 0;">
        <tr><td style="padding:8px;border-bottom:1px solid #e5e7eb;font-weight:600;">Montant</td><td style="padding:8px;border-bottom:1px solid #e5e7eb;">${amount} EUR</td></tr>
        <tr><td style="padding:8px;border-bottom:1px solid #e5e7eb;font-weight:600;">Client</td><td style="padding:8px;border-bottom:1px solid #e5e7eb;">${customer.cst_fname} ${customer.cst_name}</td></tr>
        <tr><td style="padding:8px;border-bottom:1px solid #e5e7eb;font-weight:600;">Email</td><td style="padding:8px;border-bottom:1px solid #e5e7eb;">${customer.cst_mail}</td></tr>
        <tr><td style="padding:8px;font-weight:600;">Date</td><td style="padding:8px;">${date}</td></tr>
      </table>
      <p style="text-align:center;">
        <a href="${this.appUrl}/admin/orders" style="background:#10b981;color:#fff;padding:12px 24px;border-radius:6px;text-decoration:none;font-weight:bold;">
          Voir dans l'admin
        </a>
      </p>`,
    );

    await this.doSend(
      adminEmail,
      `[COMMANDE] #${order.ord_id} — ${amount}EUR — ${customer.cst_mail}`,
      html,
    );
  }

  /**
   * Avis interne : une demande de contact vient d'être enregistrée. Il part vers
   * la boîte de l'équipe, celle qui expédie déjà les mails du site. L'objet ne
   * reprend aucun texte saisi par le visiteur ; dans le corps, tout est échappé.
   */
  async sendContactRequestNotice(
    request: ContactRequestEmailData,
  ): Promise<MailDelivery> {
    const rows = [
      ['Numéro', request.ticketId],
      ['Objet', request.subject],
      ['Nom', request.name],
      ['Adresse', request.email],
      ['Téléphone', request.phone],
    ]
      .filter(([, value]) => value)
      .map(
        ([label, value]) =>
          `<tr><td style="padding:8px;border-bottom:1px solid #e5e7eb;font-weight:600;">${label}</td><td style="padding:8px;border-bottom:1px solid #e5e7eb;">${escapeHtml(value)}</td></tr>`,
      )
      .join('');
    const html = this.wrapLayout(
      'Nouvelle demande de contact',
      '#6366f1',
      `<table style="width:100%;border-collapse:collapse;margin:0 0 16px;">${rows}</table>
      <p style="white-space:pre-wrap;">${escapeHtml(request.message)}</p>`,
    );
    return this.doSend(
      this.fromEmail,
      `Nouvelle demande de contact ${request.ticketId} - Automecanik`,
      html,
    );
  }

  async sendGuestAccountActivation(
    email: string,
    resetToken: string,
    orderId?: string,
  ): Promise<void> {
    const html = this.getGuestActivationTemplate(email, resetToken, orderId);
    await this.doSend(email, `Activez votre compte Automecanik`, html);
  }

  // ============================================================
  // RELANCE PANIER ABANDONNE
  // ============================================================

  async sendAbandonedCartEmail(params: {
    to: string;
    firstName: string;
    subject: string;
    items: Array<{
      product_name?: string;
      product_brand?: string;
      product_image?: string;
      quantity?: number;
      price?: number;
    }>;
    subtotal: number;
    recoveryUrl: string;
    unsubscribeUrl: string;
    trackingPixelUrl: string;
    step: '1h' | '24h';
  }): Promise<MailDelivery> {
    const {
      to,
      firstName,
      subject,
      items,
      subtotal,
      recoveryUrl,
      unsubscribeUrl,
      trackingPixelUrl,
      step,
    } = params;

    const itemRows = items
      .map((item) => {
        const name = item.product_name || 'Article';
        const brand = item.product_brand || '';
        const qty = item.quantity || 1;
        const price = (item.price || 0).toFixed(2).replace('.', ',');
        const imgHtml = item.product_image
          ? `<img src="${item.product_image}" alt="${name}" style="width:50px;height:50px;object-fit:contain;border-radius:4px;" />`
          : `<div style="width:50px;height:50px;background:#f3f4f6;border-radius:4px;"></div>`;
        return `<tr>
          <td style="padding:8px;border-bottom:1px solid #e5e7eb;">${imgHtml}</td>
          <td style="padding:8px;border-bottom:1px solid #e5e7eb;">
            <strong>${name}</strong>${brand ? `<br/><span style="color:#6b7280;font-size:13px;">${brand}</span>` : ''}
          </td>
          <td style="padding:8px;border-bottom:1px solid #e5e7eb;text-align:center;">${qty}</td>
          <td style="padding:8px;border-bottom:1px solid #e5e7eb;text-align:right;white-space:nowrap;">${price} EUR</td>
        </tr>`;
      })
      .join('');

    const formattedSubtotal = subtotal.toFixed(2).replace('.', ',');

    // Texte sobre (décision 61) : aucune urgence, rareté ou échéance affirmée
    // sans fondement. Deux e-mails au plus ; le second l'annonce.
    const introText: Record<'1h' | '24h', string> = {
      '1h': 'Vous avez laissé des articles dans votre panier. Il reste enregistré : vous pouvez reprendre votre commande quand vous le souhaitez.',
      '24h':
        'Votre panier est toujours enregistré. Ce message est le dernier que nous vous envoyons à son sujet.',
    };

    const body = `
      <p>Bonjour <strong>${firstName}</strong>,</p>
      <p>${introText[step]}</p>
      <table style="width:100%;border-collapse:collapse;margin:16px 0;">
        <thead>
          <tr style="background:#f9fafb;">
            <th style="padding:8px;text-align:left;border-bottom:2px solid #e5e7eb;width:60px;"></th>
            <th style="padding:8px;text-align:left;border-bottom:2px solid #e5e7eb;">Article</th>
            <th style="padding:8px;text-align:center;border-bottom:2px solid #e5e7eb;">Qté</th>
            <th style="padding:8px;text-align:right;border-bottom:2px solid #e5e7eb;">Prix</th>
          </tr>
        </thead>
        <tbody>${itemRows}</tbody>
        <tfoot>
          <tr>
            <td colspan="3" style="padding:12px 8px;text-align:right;font-weight:600;">Sous-total (hors livraison) :</td>
            <td style="padding:12px 8px;text-align:right;font-weight:600;font-size:16px;">${formattedSubtotal} EUR</td>
          </tr>
        </tfoot>
      </table>
      <p style="color:#6b7280;font-size:13px;">Prix relevés au moment de l'ajout au panier ; les frais de livraison sont calculés et affichés avant le paiement.</p>
      <p style="text-align:center;margin:24px 0;">
        <a href="${recoveryUrl}"
           style="display:inline-block;background:#f59e0b;color:#fff;padding:14px 32px;border-radius:6px;text-decoration:none;font-weight:bold;font-size:16px;">
          Retrouver mon panier
        </a>
      </p>
      <p style="color:#9ca3af;font-size:12px;text-align:center;margin-top:24px;">
        Vous recevez cet e-mail car un panier est enregistré sur votre compte Automecanik.<br/>
        <a href="${unsubscribeUrl}" style="color:#9ca3af;">Ne plus recevoir ces rappels</a>
      </p>
      <img src="${trackingPixelUrl}" width="1" height="1" alt="" style="display:none;" />`;

    const html = this.wrapLayout('Votre panier', '#f59e0b', body);
    return this.doSendWithHeaders(to, subject, html, {
      'List-Unsubscribe': `<${unsubscribeUrl}>`,
      'List-Unsubscribe-Post': 'List-Unsubscribe=One-Click',
    });
  }

  // ============================================================
  // DIAGNOSTIC
  // ============================================================

  async testConnection(): Promise<boolean> {
    try {
      if (!this.isConfigured || !this.transporter) {
        this.logger.error('Credentials Gmail non configures');
        return false;
      }
      await this.transporter.verify();
      this.logger.log('Connexion Gmail OAuth2 OK');
      return true;
    } catch (error: unknown) {
      this.logger.error(
        `Test connexion echoue: ${error instanceof Error ? error.message : String(error)}`,
      );
      return false;
    }
  }

  // ============================================================
  // TRANSPORT INTERNE
  // ============================================================

  private async doSend(
    to: string,
    subject: string,
    html: string,
    attachments?: MailAttachment[],
  ): Promise<MailDelivery> {
    if (!this.isConfigured || !this.transporter) {
      this.logger.warn(`[DRY-RUN] Email to ${to}: ${subject}`);
      return 'dry-run';
    }

    try {
      await this.transporter.sendMail({
        from: this.fromEmail,
        to,
        subject,
        html,
        ...(attachments?.length ? { attachments } : {}),
      });
      if (this.testTransport) {
        this.logger.warn(
          `[TEST-TRANSPORT] Email NOT sent to ${to}: ${subject} (pièces jointes : ${attachments?.length ?? 0})`,
        );
        return 'test-transport';
      }
      this.logger.log(`Email sent to ${to}: ${subject}`);
      return 'sent';
    } catch (error) {
      this.logger.error(`Failed to send email to ${to}:`, error);
      throw error;
    }
  }

  private async doSendWithHeaders(
    to: string,
    subject: string,
    html: string,
    headers: Record<string, string>,
  ): Promise<MailDelivery> {
    if (!this.isConfigured || !this.transporter) {
      this.logger.warn(`[DRY-RUN] Email to ${to}: ${subject}`);
      return 'dry-run';
    }

    try {
      await this.transporter.sendMail({
        from: this.fromEmail,
        to,
        subject,
        html,
        headers,
      });
      if (this.testTransport) {
        this.logger.warn(
          `[TEST-TRANSPORT] Email NOT sent to ${to}: ${subject}`,
        );
        return 'test-transport';
      }
      this.logger.log(`Email sent to ${to}: ${subject}`);
      return 'sent';
    } catch (error) {
      this.logger.error(`Failed to send email to ${to}:`, error);
      throw error;
    }
  }

  // ============================================================
  // TEMPLATES : MOTS DE PASSE
  // ============================================================

  private renderTemplate(
    template: string,
    context: Record<string, unknown>,
  ): string {
    const firstName = escapeHtml(context.firstName || 'Client');

    switch (template) {
      // Mail court : un titre et un paragraphe de texte, échappés.
      case 'generic':
        return this.wrapLayout(
          escapeHtml(context.title),
          '#6366f1',
          `<p>${escapeHtml(context.body)}</p>`,
        );

      case 'password-changed':
        return this.wrapLayout(
          'Mot de passe modifie',
          '#6366f1',
          `<p>Bonjour ${firstName},</p>
          <p>Votre mot de passe a ete modifie avec succes le <strong>${context.timestamp}</strong>.</p>
          <p>Si vous n'etes pas a l'origine de cette modification, contactez-nous immediatement.</p>`,
        );

      case 'password-reset':
        return this.wrapLayout(
          'Reinitialisation du mot de passe',
          '#f59e0b',
          `<p>Bonjour ${firstName},</p>
          <p>Vous avez demande la reinitialisation de votre mot de passe.</p>
          <p>Cliquez sur le bouton ci-dessous pour definir un nouveau mot de passe :</p>
          <p style="text-align:center;margin:24px 0;">
            <a href="${this.appUrl}/reset-password?token=${context.resetToken}"
               style="background:#f59e0b;color:#fff;padding:12px 24px;border-radius:6px;text-decoration:none;font-weight:bold;">
              Reinitialiser mon mot de passe
            </a>
          </p>
          <p style="color:#6b7280;font-size:14px;">Ce lien expire le ${context.expiresAt}.</p>
          <p style="color:#6b7280;font-size:14px;">Si vous n'avez pas fait cette demande, ignorez cet email.</p>`,
        );

      case 'password-reset-confirmation':
        return this.wrapLayout(
          'Mot de passe reinitialise',
          '#10b981',
          `<p>Bonjour ${firstName},</p>
          <p>Votre mot de passe a ete reinitialise avec succes le <strong>${context.timestamp}</strong>.</p>
          <p>Vous pouvez maintenant vous connecter avec votre nouveau mot de passe.</p>
          <p style="text-align:center;margin:24px 0;">
            <a href="${this.appUrl}/connexion"
               style="background:#10b981;color:#fff;padding:12px 24px;border-radius:6px;text-decoration:none;font-weight:bold;">
              Se connecter
            </a>
          </p>`,
        );

      default:
        this.logger.warn(`Unknown email template: ${template}`);
        return `<p>${escapeHtml(JSON.stringify(context))}</p>`;
    }
  }

  private wrapLayout(title: string, color: string, body: string): string {
    return `<!DOCTYPE html>
<html><head><meta charset="utf-8"></head>
<body style="margin:0;padding:0;background:#f3f4f6;font-family:Arial,sans-serif;">
  <div style="max-width:600px;margin:0 auto;padding:20px;">
    <div style="background:${color};padding:24px;border-radius:8px 8px 0 0;text-align:center;">
      <h1 style="color:#fff;margin:0;font-size:20px;">${title}</h1>
    </div>
    <div style="background:#fff;padding:24px;border-radius:0 0 8px 8px;">
      ${body}
    </div>
    <p style="text-align:center;color:#9ca3af;font-size:12px;margin-top:16px;">
      Automecanik - Pieces auto au meilleur prix
    </p>
  </div>
</body></html>`;
  }

  // ============================================================
  // TEMPLATES : COMMANDES / PAIEMENTS
  // ============================================================

  private getOrderConfirmationTemplate(
    order: OrderEmailData,
    customer: CustomerEmailData,
  ): string {
    return `
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
      line-height: 1.6;
      color: #1f2937;
      margin: 0;
      padding: 0;
      background-color: #f3f4f6;
    }
    .container {
      max-width: 600px;
      margin: 40px auto;
      background: white;
      border-radius: 12px;
      overflow: hidden;
      box-shadow: 0 4px 6px -1px rgb(0 0 0 / 0.1);
    }
    .header {
      background: linear-gradient(135deg, #6366f1 0%, #4f46e5 100%);
      color: white;
      padding: 32px 24px;
      text-align: center;
    }
    .header h1 {
      margin: 0;
      font-size: 28px;
      font-weight: 700;
    }
    .content {
      padding: 32px 24px;
    }
    .order-box {
      background: #f9fafb;
      padding: 20px;
      margin: 24px 0;
      border-radius: 8px;
      border-left: 4px solid #6366f1;
    }
    .order-box h2 {
      margin: 0 0 16px 0;
      font-size: 18px;
      color: #4f46e5;
    }
    .detail-row {
      display: flex;
      justify-content: space-between;
      padding: 8px 0;
      border-bottom: 1px solid #e5e7eb;
    }
    .detail-row:last-child {
      border-bottom: none;
    }
    .detail-label {
      font-weight: 600;
      color: #6b7280;
    }
    .button {
      display: inline-block;
      background: #4f46e5;
      color: white !important;
      padding: 14px 28px;
      text-decoration: none;
      border-radius: 8px;
      font-weight: 600;
      margin-top: 24px;
      transition: background 0.2s;
    }
    .button:hover {
      background: #4338ca;
    }
    .footer {
      text-align: center;
      padding: 24px;
      background: #f9fafb;
      color: #6b7280;
      font-size: 13px;
    }
    .emoji {
      font-size: 48px;
      margin-bottom: 16px;
    }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <div class="emoji">✅</div>
      <h1>Commande Confirmée</h1>
    </div>

    <div class="content">
      <p>Bonjour <strong>${customer.cst_fname} ${customer.cst_name}</strong>,</p>
      <p>Votre commande a été validée avec succès et est maintenant en cours de préparation. 🎉</p>

      <div class="order-box">
        <h2>📦 Détails de votre commande</h2>
        <div class="detail-row">
          <span class="detail-label">Numéro de commande</span>
          <strong>#${order.ord_id}</strong>
        </div>
        <div class="detail-row">
          <span class="detail-label">Montant total</span>
          <strong>${parseFloat(String(order.ord_total_ttc || 0)).toFixed(2)} €</strong>
        </div>
        <div class="detail-row">
          <span class="detail-label">Date</span>
          <span>${new Date(order.ord_date).toLocaleDateString('fr-FR', {
            day: 'numeric',
            month: 'long',
            year: 'numeric',
          })}</span>
        </div>
        <div class="detail-row">
          <span class="detail-label">Statut</span>
          <span style="color: #10b981; font-weight: 600;">✓ En préparation</span>
        </div>
      </div>

      <p>📧 Vous recevrez un email avec le numéro de suivi dès que votre colis sera expédié.</p>

      <div style="text-align: center;">
        <a href="${this.appUrl}/account/orders/${order.ord_id}" class="button">
          Voir ma commande
        </a>
      </div>
    </div>

    <div class="footer">
      <p>Cet email a été envoyé automatiquement, merci de ne pas y répondre.</p>
      <p style="margin-top: 8px;">© ${new Date().getFullYear()} AutoParts - Tous droits réservés</p>
    </div>
  </div>
</body>
</html>
    `.trim();
  }

  private getShippingTemplate(
    order: OrderEmailData,
    customer: CustomerEmailData,
    trackingNumber: string,
    links?: { follow: string; account: string },
  ): string {
    const followUrl =
      links?.follow ??
      `https://www.laposte.fr/outils/suivre-vos-envois?code=${trackingNumber}`;
    const accountLine = links
      ? `
      <p>Le suivi est aussi dans votre espace client : <a href="${links.account}">${links.account}</a></p>`
      : '';
    return `
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
      line-height: 1.6;
      color: #1f2937;
      margin: 0;
      padding: 0;
      background-color: #f3f4f6;
    }
    .container {
      max-width: 600px;
      margin: 40px auto;
      background: white;
      border-radius: 12px;
      overflow: hidden;
      box-shadow: 0 4px 6px -1px rgb(0 0 0 / 0.1);
    }
    .header {
      background: linear-gradient(135deg, #10b981 0%, #059669 100%);
      color: white;
      padding: 32px 24px;
      text-align: center;
    }
    .header h1 {
      margin: 0;
      font-size: 28px;
      font-weight: 700;
    }
    .content { padding: 32px 24px; }
    .tracking-box {
      background: #f0fdf4;
      padding: 24px;
      margin: 24px 0;
      border-radius: 8px;
      border: 2px solid #10b981;
      text-align: center;
    }
    .tracking-number {
      font-size: 24px;
      font-weight: 700;
      color: #059669;
      letter-spacing: 2px;
      margin: 12px 0;
    }
    .button {
      display: inline-block;
      background: #10b981;
      color: white !important;
      padding: 14px 28px;
      text-decoration: none;
      border-radius: 8px;
      font-weight: 600;
      margin-top: 16px;
    }
    .footer {
      text-align: center;
      padding: 24px;
      background: #f9fafb;
      color: #6b7280;
      font-size: 13px;
    }
    .emoji {
      font-size: 48px;
      margin-bottom: 16px;
    }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <div class="emoji">📦</div>
      <h1>Colis Expédié</h1>
    </div>

    <div class="content">
      <p>Bonjour <strong>${customer.cst_fname} ${customer.cst_name}</strong>,</p>
      <p>Bonne nouvelle ! Votre commande <strong>#${order.ord_id}</strong> a été expédiée. 🚚</p>

      <div class="tracking-box">
        <p style="margin: 0 0 8px 0; font-weight: 600; color: #059669;">Numéro de suivi</p>
        <div class="tracking-number">${trackingNumber}</div>
        <a href="${followUrl}" class="button">
          Suivre mon colis
        </a>
      </div>${accountLine}

      <p>💡 <strong>Délai de livraison estimé :</strong> 2 à 5 jours ouvrés</p>
      <p>📱 Vous pouvez suivre votre colis en temps réel avec le numéro ci-dessus.</p>
    </div>

    <div class="footer">
      <p>Cet email a été envoyé automatiquement, merci de ne pas y répondre.</p>
      <p style="margin-top: 8px;">© ${new Date().getFullYear()} AutoParts - Tous droits réservés</p>
    </div>
  </div>
</body>
</html>
    `.trim();
  }

  private getPaymentReminderTemplate(
    order: OrderEmailData,
    customer: CustomerEmailData,
  ): string {
    return `
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
      line-height: 1.6;
      color: #1f2937;
      margin: 0;
      padding: 0;
      background-color: #f3f4f6;
    }
    .container {
      max-width: 600px;
      margin: 40px auto;
      background: white;
      border-radius: 12px;
      overflow: hidden;
      box-shadow: 0 4px 6px -1px rgb(0 0 0 / 0.1);
    }
    .header {
      background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%);
      color: white;
      padding: 32px 24px;
      text-align: center;
    }
    .header h1 {
      margin: 0;
      font-size: 28px;
      font-weight: 700;
    }
    .content { padding: 32px 24px; }
    .warning-box {
      background: #fffbeb;
      padding: 20px;
      margin: 24px 0;
      border-radius: 8px;
      border-left: 4px solid #f59e0b;
    }
    .button {
      display: inline-block;
      background: #f59e0b;
      color: white !important;
      padding: 14px 28px;
      text-decoration: none;
      border-radius: 8px;
      font-weight: 600;
      margin-top: 16px;
    }
    .footer {
      text-align: center;
      padding: 24px;
      background: #f9fafb;
      color: #6b7280;
      font-size: 13px;
    }
    .emoji {
      font-size: 48px;
      margin-bottom: 16px;
    }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <div class="emoji">💳</div>
      <h1>Paiement en Attente</h1>
    </div>

    <div class="content">
      <p>Bonjour <strong>${customer.cst_fname} ${customer.cst_name}</strong>,</p>
      <p>Nous n'avons pas encore reçu le paiement pour votre commande <strong>#${order.ord_id}</strong>.</p>

      <div class="warning-box">
        <p style="margin: 0; font-weight: 600; color: #d97706;">⏰ Montant à régler</p>
        <p style="font-size: 32px; font-weight: 700; color: #d97706; margin: 12px 0;">
          ${parseFloat(String(order.ord_total_ttc || 0)).toFixed(2)} €
        </p>
      </div>

      <p>Pour finaliser votre commande et lancer la préparation, veuillez procéder au paiement.</p>

      <div style="text-align: center;">
        <a href="${this.appUrl}/checkout-payment?orderId=${order.ord_id}" class="button">
          Payer maintenant
        </a>
      </div>

      <p style="margin-top: 32px; color: #6b7280; font-size: 14px;">
        ℹ️ Si vous avez déjà effectué le paiement, veuillez ignorer cet email.
      </p>
    </div>

    <div class="footer">
      <p>Cet email a été envoyé automatiquement, merci de ne pas y répondre.</p>
      <p style="margin-top: 8px;">© ${new Date().getFullYear()} AutoParts - Tous droits réservés</p>
    </div>
  </div>
</body>
</html>
    `.trim();
  }

  private getCancellationTemplate(
    order: OrderEmailData,
    customer: CustomerEmailData,
    reason: string,
  ): string {
    return `
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
      line-height: 1.6;
      color: #1f2937;
      margin: 0;
      padding: 0;
      background-color: #f3f4f6;
    }
    .container {
      max-width: 600px;
      margin: 40px auto;
      background: white;
      border-radius: 12px;
      overflow: hidden;
      box-shadow: 0 4px 6px -1px rgb(0 0 0 / 0.1);
    }
    .header {
      background: linear-gradient(135deg, #ef4444 0%, #dc2626 100%);
      color: white;
      padding: 32px 24px;
      text-align: center;
    }
    .header h1 {
      margin: 0;
      font-size: 28px;
      font-weight: 700;
    }
    .content { padding: 32px 24px; }
    .info-box {
      background: #fef2f2;
      padding: 20px;
      margin: 24px 0;
      border-radius: 8px;
      border-left: 4px solid #ef4444;
    }
    .button {
      display: inline-block;
      background: #6366f1;
      color: white !important;
      padding: 14px 28px;
      text-decoration: none;
      border-radius: 8px;
      font-weight: 600;
      margin-top: 16px;
    }
    .footer {
      text-align: center;
      padding: 24px;
      background: #f9fafb;
      color: #6b7280;
      font-size: 13px;
    }
    .emoji {
      font-size: 48px;
      margin-bottom: 16px;
    }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <div class="emoji">❌</div>
      <h1>Commande Annulée</h1>
    </div>

    <div class="content">
      <p>Bonjour <strong>${customer.cst_fname} ${customer.cst_name}</strong>,</p>
      <p>Nous vous informons que votre commande <strong>#${order.ord_id}</strong> a été annulée.</p>

      <div class="info-box">
        <p style="margin: 0 0 12px 0; font-weight: 600; color: #dc2626;">📋 Raison de l'annulation</p>
        <p style="margin: 0; color: #991b1b;">${reason}</p>
      </div>

      <p>💰 Si vous avez déjà effectué le paiement, vous serez remboursé sous 5 à 7 jours ouvrés.</p>
      <p>📧 Pour toute question, n'hésitez pas à nous contacter.</p>

      <div style="text-align: center;">
        <a href="${this.appUrl}/account/orders" class="button">
          Voir mes commandes
        </a>
      </div>
    </div>

    <div class="footer">
      <p>Cet email a été envoyé automatiquement, merci de ne pas y répondre.</p>
      <p style="margin-top: 8px;">© ${new Date().getFullYear()} AutoParts - Tous droits réservés</p>
    </div>
  </div>
</body>
</html>
    `.trim();
  }

  private getGuestActivationTemplate(
    email: string,
    resetToken: string,
    orderId?: string,
  ): string {
    const setPasswordUrl = `${this.appUrl}/client/set-password?token=${resetToken}`;
    const orderInfo = orderId
      ? `<p>Votre commande <strong>#${orderId}</strong> est en cours de traitement.</p>`
      : '';

    return `
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
      line-height: 1.6;
      color: #1f2937;
      margin: 0;
      padding: 0;
      background-color: #f3f4f6;
    }
    .container {
      max-width: 600px;
      margin: 40px auto;
      background: white;
      border-radius: 12px;
      overflow: hidden;
      box-shadow: 0 4px 6px -1px rgb(0 0 0 / 0.1);
    }
    .header {
      background: linear-gradient(135deg, #8b5cf6 0%, #7c3aed 100%);
      color: white;
      padding: 32px 24px;
      text-align: center;
    }
    .header h1 {
      margin: 0;
      font-size: 28px;
      font-weight: 700;
    }
    .content { padding: 32px 24px; }
    .activation-box {
      background: #f5f3ff;
      padding: 24px;
      margin: 24px 0;
      border-radius: 8px;
      border: 2px solid #8b5cf6;
      text-align: center;
    }
    .button {
      display: inline-block;
      background: #7c3aed;
      color: white !important;
      padding: 14px 28px;
      text-decoration: none;
      border-radius: 8px;
      font-weight: 600;
      margin-top: 16px;
    }
    .footer {
      text-align: center;
      padding: 24px;
      background: #f9fafb;
      color: #6b7280;
      font-size: 13px;
    }
    .emoji {
      font-size: 48px;
      margin-bottom: 16px;
    }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <div class="emoji">🔑</div>
      <h1>Bienvenue !</h1>
    </div>

    <div class="content">
      <p>Bonjour,</p>
      <p>Un compte a été créé pour vous sur <strong>Automecanik</strong> avec l'adresse <strong>${email}</strong>.</p>
      ${orderInfo}

      <div class="activation-box">
        <p style="margin: 0 0 8px 0; font-weight: 600; color: #7c3aed;">Définissez votre mot de passe</p>
        <p style="margin: 0 0 16px 0; color: #6b7280;">Pour accéder à votre espace client et suivre vos commandes</p>
        <a href="${setPasswordUrl}" class="button">
          Créer mon mot de passe
        </a>
      </div>

      <p>Ce lien est valable <strong>7 jours</strong>.</p>
      <p>Si vous n'êtes pas à l'origine de cette action, vous pouvez ignorer cet email.</p>
    </div>

    <div class="footer">
      <p>Cet email a été envoyé automatiquement, merci de ne pas y répondre.</p>
      <p style="margin-top: 8px;">&copy; ${new Date().getFullYear()} Automecanik - Tous droits réservés</p>
    </div>
  </div>
</body>
</html>
    `.trim();
  }

  private getWelcomeTemplate(firstName: string): string {
    const name = firstName || 'Client';
    const year = new Date().getFullYear();
    return `<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Bienvenue sur Automecanik</title>
  <style>
    body{font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,'Helvetica Neue',Arial,sans-serif;line-height:1.6;color:#1f2937;margin:0;padding:0;background:#f0f2f5}
    .wrap{max-width:600px;margin:32px auto}
    .card{background:#fff;border-radius:12px;overflow:hidden;box-shadow:0 2px 12px rgba(0,0,0,.08)}
    .hero{background:linear-gradient(135deg,#1e3a5f 0%,#2563eb 100%);color:#fff;padding:40px 32px;text-align:center}
    .hero h1{margin:0 0 8px;font-size:26px;font-weight:700;letter-spacing:-.3px}
    .hero p{margin:0;font-size:15px;opacity:.85}
    .body{padding:32px}
    .body p{margin:0 0 16px;font-size:15px;color:#374151}
    .steps{margin:24px 0}
    .step{display:flex;align-items:flex-start;margin-bottom:20px}
    .step-num{flex-shrink:0;width:36px;height:36px;border-radius:50%;background:#2563eb;color:#fff;font-weight:700;font-size:16px;text-align:center;line-height:36px;margin-right:14px}
    .step-text{flex:1}
    .step-text strong{display:block;font-size:15px;color:#1f2937;margin-bottom:2px}
    .step-text span{font-size:13px;color:#6b7280}
    .cta{text-align:center;margin:28px 0 8px}
    .cta a{display:inline-block;background:#2563eb;color:#fff!important;padding:14px 32px;text-decoration:none;border-radius:8px;font-weight:600;font-size:15px}
    .guarantee{background:#f0fdf4;border:1px solid #bbf7d0;border-radius:8px;padding:16px 20px;margin:24px 0 0;text-align:center}
    .guarantee strong{color:#166534;font-size:14px}
    .guarantee span{display:block;color:#4b5563;font-size:13px;margin-top:4px}
    .help{background:#f9fafb;padding:24px 32px;text-align:center}
    .help p{margin:0 0 8px;font-size:14px;color:#4b5563}
    .help a{color:#2563eb;text-decoration:none;font-weight:500}
    .footer{text-align:center;padding:20px 32px;font-size:12px;color:#9ca3af}
    .footer a{color:#9ca3af;text-decoration:underline}
    @media(max-width:620px){.wrap{margin:0}.card{border-radius:0}.hero{padding:32px 20px}.body{padding:24px 20px}}
  </style>
</head>
<body>
  <div class="wrap"><div class="card">
    <div class="hero">
      <h1>Bienvenue chez Automecanik !</h1>
      <p>Votre compte a bien &eacute;t&eacute; cr&eacute;&eacute;</p>
    </div>
    <div class="body">
      <p>Bonjour <strong>${name}</strong>,</p>
      <p>Nous sommes ravis de vous compter parmi nos clients. Votre compte est actif et pr&ecirc;t &agrave; l&rsquo;emploi.</p>
      <p style="font-weight:600;color:#1f2937">Comment commander vos pi&egrave;ces :</p>
      <div class="steps">
        <div class="step">
          <div class="step-num">1</div>
          <div class="step-text">
            <strong>S&eacute;lectionnez votre v&eacute;hicule</strong>
            <span>Indiquez la marque, le mod&egrave;le et la motorisation pour afficher uniquement les pi&egrave;ces compatibles.</span>
          </div>
        </div>
        <div class="step">
          <div class="step-num">2</div>
          <div class="step-text">
            <strong>Trouvez vos pi&egrave;ces</strong>
            <span>Parcourez notre catalogue de plus de 4&nbsp;millions de r&eacute;f&eacute;rences aux meilleurs prix.</span>
          </div>
        </div>
        <div class="step">
          <div class="step-num">3</div>
          <div class="step-text">
            <strong>Recevez votre commande</strong>
            <span>Exp&eacute;dition sous 24 &agrave; 48h. Livraison suivie &agrave; domicile ou en point relais.</span>
          </div>
        </div>
      </div>
      <div class="cta">
        <a href="${this.appUrl}">Acc&eacute;der &agrave; mon compte</a>
      </div>
      <div class="guarantee">
        <strong>Retours ${RETURN_POLICY.returnWindowDays} jours</strong>
        <span>Toutes nos pi&egrave;ces sont garanties compatibles avec votre v&eacute;hicule.</span>
      </div>
    </div>
    <div class="help">
      <p>Une question ? Notre &eacute;quipe est l&agrave; pour vous aider.</p>
      <p><a href="mailto:contact@automecanik.com">contact@automecanik.com</a></p>
    </div>
    <div class="footer">
      <p>&copy; ${year} Automecanik &mdash; Pi&egrave;ces automobiles en ligne</p>
      <p><a href="${this.appUrl}">automecanik.com</a></p>
    </div>
  </div></div>
</body>
</html>`.trim();
  }
}
