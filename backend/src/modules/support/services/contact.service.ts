import { randomUUID } from 'crypto';
import { TABLES, contactNameError } from '@repo/database-types';
import {
  Injectable,
  Logger,
  BadRequestException,
  InternalServerErrorException,
  NotFoundException,
} from '@nestjs/common';
import { SupabaseBaseService } from '@database/services/supabase-base.service';
import { NotificationService } from './notification.service';
import { MailService } from '../../../services/mail.service';
import { isValidEmail } from '@common/utils/email-validation.util';
import { quoteFilterValue } from '@common/utils/postgrest-filter.util';

export interface ContactRequest {
  name: string;
  email: string;
  phone?: string;
  subject: string;
  message: string;
  priority: 'urgent' | 'high' | 'normal' | 'low';
  category: 'general' | 'technical' | 'billing' | 'complaint' | 'suggestion';
  vehicle_info?: {
    brand?: string;
    model?: string;
    year?: number;
    license_plate?: string;
  };
  order_number?: string;
  /**
   * Non lu : le client rattaché à la demande vient de la session, jamais du
   * corps de la requête.
   */
  customer_id?: string;
  /**
   * Champ du formulaire qui n'est pas présenté au visiteur (même champ que le
   * formulaire d'inscription). Une demande où il arrive rempli n'est ni
   * enregistrée ni confirmée par mail.
   */
  website?: string;
  /**
   * Mini-CRM V0 — page d'origine du formulaire (document.referrer côté FE).
   * Optionnel : `null` ou absent si l'utilisateur arrive en direct.
   * Stocké dans `___xtr_msg.msg_crm_source_page` à la création.
   */
  source_page?: string | null;
}

/**
 * Mini-CRM V0 — construit la représentation textuelle "Brand Model Year"
 * stockée dans `msg_crm_vehicle_info` pour faciliter la lecture admin
 * sans avoir à parser le JSON du `msg_content`.
 */
function formatVehicleInfoForCrm(
  vi: ContactRequest['vehicle_info'],
): string | null {
  if (!vi) return null;
  const parts = [vi.brand, vi.model, vi.year ? String(vi.year) : null].filter(
    (p): p is string => Boolean(p && p.trim()),
  );
  return parts.length > 0 ? parts.join(' ').slice(0, 500) : null;
}

// Interface ContactFormData hérite de toutes les propriétés de ContactRequest
export type ContactFormData = ContactRequest;

/** Coordonnées saisies dans le formulaire par la personne qui dépose la demande. */
export interface ContactRequester {
  name: string | null;
  email: string | null;
  phone: string | null;
}

/** Sépare le message du bloc JSON de détails écrit à la suite dans `msg_content`. */
const DETAILS_MARKER = '\n\n--- MÉTADONNÉES ---\n';

/**
 * Lit les coordonnées du demandeur dans le contenu d'une demande.
 *
 * Le bloc de détails est écrit après le message : seul le dernier séparateur
 * compte, un message qui reprendrait le séparateur ne change donc pas la
 * lecture. Rend `null` pour une demande déposée avant l'enregistrement des
 * coordonnées ou dont le bloc est illisible.
 */
export function readContactRequester(
  content: unknown,
): ContactRequester | null {
  if (typeof content !== 'string') return null;
  const at = content.lastIndexOf(DETAILS_MARKER);
  if (at === -1) return null;
  // Le JSON indenté ne contient aucune ligne vide : ce qui suit une ligne vide
  // (note ajoutée après coup) n'en fait pas partie.
  const tail = content.slice(at + DETAILS_MARKER.length);
  const end = tail.indexOf('\n\n');
  let details: unknown;
  try {
    details = JSON.parse(end === -1 ? tail : tail.slice(0, end));
  } catch {
    return null;
  }
  const contact = (details as { contact?: unknown } | null)?.contact;
  if (!contact || typeof contact !== 'object') return null;
  const { name, email, phone } = contact as Record<string, unknown>;
  const text = (value: unknown) =>
    typeof value === 'string' && value.trim() !== '' ? value : null;
  return { name: text(name), email: text(email), phone: text(phone) };
}

export interface ContactResponse {
  message_id: string;
  message: string;
  author_name: string;
  is_from_staff: boolean;
}

export interface ContactTicket {
  msg_id: string;
  msg_cst_id: string | null; // Client de la session ; null sans compte
  msg_cnfa_id?: string | null; // Staff ID si assigné
  msg_ord_id?: string | null; // Order ID si lié à une commande
  msg_date: string;
  msg_subject: string;
  msg_content: string;
  msg_parent_id?: string | null; // Pour les réponses
  msg_open: '0' | '1'; // 1 = ouvert, 0 = fermé
  msg_close: '0' | '1'; // 1 = fermé, 0 = ouvert
  priority?: string; // Ajouté dans le contenu JSON
  category?: string; // Ajouté dans le contenu JSON
  customer?: {
    cst_name: string;
    cst_fname: string;
    cst_mail: string;
    cst_phone?: string;
  };
  staff?: {
    cnfa_name: string;
    cnfa_mail: string;
  };
}

interface XtrMsgRow {
  msg_id: string;
  msg_cst_id: string | null;
  msg_cnfa_id?: string | null;
  msg_ord_id?: string | null;
  msg_date: string;
  msg_subject: string;
  msg_content: string;
  msg_parent_id?: string | null;
  msg_open: '0' | '1';
  msg_close: '0' | '1';
  ___xtr_customer?: {
    cst_name: string;
    cst_fname: string;
    cst_mail: string;
    cst_tel?: string | null;
    cst_gsm?: string | null;
  };
  [key: string]: unknown;
}

@Injectable()
export class ContactService extends SupabaseBaseService {
  protected readonly logger = new Logger(ContactService.name);

  constructor(
    private readonly notificationService: NotificationService,
    private readonly mailService: MailService,
  ) {
    super();
  }

  /**
   * Récupère un ticket par son ID (version simplifiée)
   */
  async getContactById(id: string): Promise<ContactTicket> {
    const { data, error } = await this.supabase
      .from(TABLES.xtr_msg)
      .select('*')
      .eq('msg_id', id)
      .single();

    if (error || !data) {
      this.logger.error('Erreur getContactById:', error);
      throw new NotFoundException('Ticket non trouvé');
    }

    return {
      msg_id: data.msg_id,
      msg_cst_id: data.msg_cst_id,
      msg_cnfa_id: data.msg_cnfa_id,
      msg_ord_id: data.msg_ord_id,
      msg_date: data.msg_date,
      msg_subject: data.msg_subject,
      msg_content: data.msg_content,
      msg_parent_id: data.msg_parent_id,
      msg_open: data.msg_open,
      msg_close: data.msg_close,
      priority: 'normal',
      category: 'general',
    };
  }

  /**
   * Liste les tickets avec filtres et pagination
   */
  async getContacts(
    options: {
      status?: 'open' | 'closed' | 'all';
      priority?: string;
      category?: string;
      assigned_to?: string;
      customer_email?: string;
      page?: number;
      limit?: number;
      sort_by?: string;
      sort_order?: 'asc' | 'desc';
    } = {},
  ): Promise<{
    data: ContactTicket[];
    total: number;
    page: number;
    limit: number;
  }> {
    let query = this.supabase.from(TABLES.xtr_msg).select(
      `
        *,
        ___xtr_customer:msg_cst_id (
          cst_name,
          cst_fname,
          cst_mail,
          cst_tel,
          cst_gsm
        )
      `,
      { count: 'exact' },
    );

    // Application des filtres
    if (options.status && options.status !== 'all') {
      if (options.status === 'open') {
        query = query.eq('msg_open', '1').eq('msg_close', '0');
      } else if (options.status === 'closed') {
        query = query.eq('msg_close', '1');
      }
    }

    if (options.assigned_to) {
      query = query.eq('msg_cnfa_id', options.assigned_to);
    }

    if (options.customer_email) {
      // Filtrer par email client via la jointure
      query = query.eq('___xtr_customer.cst_mail', options.customer_email);
    }

    // Tri
    const sortBy = options.sort_by || 'msg_date';
    const sortOrder = options.sort_order || 'desc';
    query = query.order(sortBy, { ascending: sortOrder === 'asc' });

    // Pagination
    const page = options.page || 1;
    const limit = Math.min(options.limit || 20, 100);
    const offset = (page - 1) * limit;
    query = query.range(offset, offset + limit - 1);

    const { data, error, count } = await query;

    if (error) {
      this.logger.error('Erreur lors de la récupération des tickets:', error);
      throw new BadRequestException('Impossible de récupérer les tickets');
    }

    const transformedData =
      data?.map((item) => this.transformToContactTicket(item)) || [];

    return {
      data: transformedData,
      total: count || 0,
      page,
      limit,
    };
  }

  /**
   * Met à jour le statut d'un ticket
   */
  async updateContactStatus(
    id: string,
    status: 'open' | 'closed',
    assignedTo?: string,
    internalNote?: string,
  ): Promise<ContactTicket> {
    const updateData: Record<string, string | null> = {};

    if (status === 'open') {
      updateData.msg_open = '1';
      updateData.msg_close = '0';
    } else {
      updateData.msg_open = '0';
      updateData.msg_close = '1';
    }

    if (assignedTo) {
      updateData.msg_cnfa_id = assignedTo;
    }

    const { data, error } = await this.supabase
      .from(TABLES.xtr_msg)
      .update(updateData)
      .eq('msg_id', id)
      .select(
        `
        *,
        ___xtr_customer:msg_cst_id (
          cst_name,
          cst_fname,
          cst_mail,
          cst_tel,
          cst_gsm
        )
      `,
      )
      .single();

    if (error) {
      throw new BadRequestException('Impossible de mettre à jour le ticket');
    }

    // Ajouter une note interne si fournie (comme réponse)
    if (internalNote) {
      await this.addResponse({
        message_id: id,
        message: `[NOTE INTERNE] ${internalNote}`,
        author_name: 'Système',
        is_from_staff: true,
      });
    }

    // Notification de changement de statut
    const transformedTicket = this.transformToContactTicket(data);
    await this.sendNotifications(transformedTicket, 'status_updated');

    return transformedTicket;
  }

  /**
   * Ajoute une réponse à un ticket
   */
  async addResponse(
    responseData: ContactResponse,
  ): Promise<Record<string, unknown>> {
    // Récupérer le ticket parent
    const parentTicket = await this.getContactById(responseData.message_id);

    const responseRecord = {
      msg_cst_id: parentTicket.msg_cst_id,
      msg_cnfa_id: responseData.is_from_staff ? 'STAFF' : null,
      msg_date: new Date().toISOString(),
      msg_subject: `Re: ${parentTicket.msg_subject}`,
      msg_content: responseData.message,
      msg_parent_id: responseData.message_id,
      msg_open: '1',
      msg_close: '0',
    };

    const { data, error } = await this.supabase
      .from(TABLES.xtr_msg)
      .insert(responseRecord)
      .select()
      .single();

    if (error) {
      throw new BadRequestException("Impossible d'ajouter la réponse");
    }

    // Notification de nouvelle réponse
    await this.sendNotifications(parentTicket, 'response_added', data);

    return data;
  }

  /**
   * Récupère les réponses d'un ticket (conversation complète)
   */
  async getTicketResponses(
    ticketId: string,
  ): Promise<Record<string, unknown>[]> {
    const { data, error } = await this.supabase
      .from(TABLES.xtr_msg)
      .select(
        `
        *,
        ___xtr_customer:msg_cst_id (
          cst_name,
          cst_fname,
          cst_mail
        )
      `,
      )
      .or(
        `msg_id.eq.${quoteFilterValue(ticketId)},msg_parent_id.eq.${quoteFilterValue(ticketId)}`,
      )
      .order('msg_date', { ascending: true });

    if (error) {
      throw new BadRequestException('Impossible de récupérer les réponses');
    }

    return data || [];
  }

  /**
   * Escalade un ticket (assigne à un staff et marque comme prioritaire)
   */
  async escalateTicket(
    id: string,
    staffId: string,
    reason: string,
  ): Promise<ContactTicket> {
    // Récupérer le ticket actuel
    const ticket = await this.getContactById(id);

    // Mettre à jour avec escalade
    const escalationNote = `[ESCALADE] ${reason}`;
    const updatedContent = `${ticket.msg_content}\n\n--- ESCALADÉ ---\n${escalationNote}`;

    const { data, error } = await this.supabase
      .from(TABLES.xtr_msg)
      .update({
        msg_cnfa_id: staffId,
        msg_content: updatedContent,
      })
      .eq('msg_id', id)
      .select(
        `
        *,
        ___xtr_customer:msg_cst_id (
          cst_name,
          cst_fname,
          cst_mail,
          cst_tel,
          cst_gsm
        )
      `,
      )
      .single();

    if (error) {
      throw new BadRequestException("Impossible d'escalader le ticket");
    }

    const transformedTicket = this.transformToContactTicket(data);

    // Notification d'escalade
    await this.sendNotifications(transformedTicket, 'escalated');

    return transformedTicket;
  }

  /**
   * Statistiques rapides basées sur ___xtr_msg
   */
  async getQuickStats(): Promise<any> {
    try {
      // Messages ouverts
      const { count: openCount } = await this.supabase
        .from(TABLES.xtr_msg)
        .select('*', { count: 'exact', head: true })
        .eq('msg_open', '1')
        .eq('msg_close', '0');

      // Messages fermés
      const { count: closedCount } = await this.supabase
        .from(TABLES.xtr_msg)
        .select('*', { count: 'exact', head: true })
        .eq('msg_close', '1');

      // Messages des dernières 24h
      const yesterday = new Date();
      yesterday.setDate(yesterday.getDate() - 1);

      const { count: recentCount } = await this.supabase
        .from(TABLES.xtr_msg)
        .select('*', { count: 'exact', head: true })
        .gte('msg_date', yesterday.toISOString());

      return {
        total_tickets: (openCount || 0) + (closedCount || 0),
        open_tickets: openCount || 0,
        closed_tickets: closedCount || 0,
        tickets_last_24h: recentCount || 0,
      };
    } catch (error) {
      this.logger.error('Erreur lors de la récupération des stats:', error);
      return {
        total_tickets: 0,
        open_tickets: 0,
        closed_tickets: 0,
        tickets_last_24h: 0,
      };
    }
  }

  // Méthodes privées

  private validateContactData(data: ContactRequest): void {
    if (typeof data.name !== 'string' || data.name.trim().length < 2) {
      throw new BadRequestException(
        'Le nom doit contenir au moins 2 caractères',
      );
    }

    const nameError = contactNameError(data.name);
    if (nameError) {
      throw new BadRequestException(nameError);
    }

    if (!isValidEmail(data.email)) {
      throw new BadRequestException('Email invalide');
    }

    if (!data.subject || data.subject.trim().length < 5) {
      throw new BadRequestException(
        'Le sujet doit contenir au moins 5 caractères',
      );
    }

    if (!data.message || data.message.trim().length < 10) {
      throw new BadRequestException(
        'Le message doit contenir au moins 10 caractères',
      );
    }

    if (data.phone && !this.isValidPhone(data.phone)) {
      throw new BadRequestException('Numéro de téléphone invalide');
    }
  }

  private isValidPhone(phone: string): boolean {
    const phoneRegex = /^[\d\s\-\+\(\)]{8,}$/;
    return phoneRegex.test(phone);
  }

  private buildMessageContent(contactData: ContactRequest): string {
    const metadata = {
      priority: contactData.priority,
      category: contactData.category,
      vehicle_info: contactData.vehicle_info,
      // Coordonnées saisies : elles permettent de rappeler une demande déposée
      // sans compte (lues par `readContactRequester`).
      contact: {
        name: contactData.name,
        email: contactData.email,
        phone: contactData.phone || null,
      },
      created_at: new Date().toISOString(),
    };

    return `${contactData.message}${DETAILS_MARKER}${JSON.stringify(metadata, null, 2)}`;
  }

  private transformToContactTicket(data: XtrMsgRow): ContactTicket {
    // Extraire les métadonnées du contenu si elles existent
    let priority = 'normal';
    let category = 'general';

    try {
      const metadataMatch = data.msg_content.match(
        /--- MÉTADONNÉES ---\n(.*)/s,
      );
      if (metadataMatch) {
        const metadata = JSON.parse(metadataMatch[1]);
        priority = metadata.priority || 'normal';
        category = metadata.category || 'general';
      }
    } catch {
      // Ignore parsing errors
    }

    return {
      msg_id: data.msg_id,
      msg_cst_id: data.msg_cst_id,
      msg_cnfa_id: data.msg_cnfa_id,
      msg_ord_id: data.msg_ord_id,
      msg_date: data.msg_date,
      msg_subject: data.msg_subject,
      msg_content: data.msg_content,
      msg_parent_id: data.msg_parent_id,
      msg_open: data.msg_open,
      msg_close: data.msg_close,
      priority,
      category,
      customer: data.___xtr_customer
        ? {
            cst_name: data.___xtr_customer.cst_name,
            cst_fname: data.___xtr_customer.cst_fname,
            cst_mail: data.___xtr_customer.cst_mail,
            // Colonnes réelles de la fiche : fixe, sinon mobile.
            cst_phone:
              data.___xtr_customer.cst_tel ||
              data.___xtr_customer.cst_gsm ||
              undefined,
          }
        : undefined,
    };
  }

  private async sendNotifications(
    ticket: ContactTicket,
    event: string,
    additionalData?: Record<string, unknown>,
  ): Promise<void> {
    try {
      const customerName = ticket.customer
        ? `${ticket.customer.cst_fname} ${ticket.customer.cst_name}`.trim()
        : 'Client';

      switch (event) {
        case 'created':
          await this.notificationService.sendContactConfirmation({
            customerName,
            email: ticket.customer?.cst_mail || '',
            subject: ticket.msg_subject,
            priority: ticket.priority as 'urgent' | 'high' | 'normal' | 'low',
          });
          await this.notificationService.sendNotification({
            type: 'contact',
            priority: ticket.priority as 'urgent' | 'high' | 'normal' | 'low',
            title: 'Nouveau ticket de support',
            message: `Ticket ${ticket.msg_id} créé par ${customerName}`,
            metadata: {
              ticketId: ticket.msg_id,
              customerId: ticket.msg_cst_id,
            },
          });
          break;
        case 'status_updated':
          await this.notificationService.sendNotification({
            type: 'contact',
            priority: 'normal',
            title: 'Statut du ticket mis à jour',
            message: `Ticket ${ticket.msg_id} - Nouveau statut: ${ticket.msg_open === '1' ? 'ouvert' : 'fermé'}`,
            metadata: { ticketId: ticket.msg_id, status: ticket.msg_open },
          });
          break;
        case 'response_added':
          await this.notificationService.sendNotification({
            type: 'contact',
            priority: 'normal',
            title: 'Nouvelle réponse ajoutée',
            message: `Nouvelle réponse sur le ticket ${ticket.msg_id}`,
            metadata: { ticketId: ticket.msg_id, response: additionalData },
          });
          break;
        case 'escalated':
          await this.notificationService.sendNotification({
            type: 'contact',
            priority: 'urgent',
            title: 'Ticket escaladé',
            message: `Ticket ${ticket.msg_id} escaladé et assigné`,
            metadata: {
              ticketId: ticket.msg_id,
              assignedTo: ticket.msg_cnfa_id,
            },
          });
          break;
      }
    } catch (error) {
      this.logger.warn("Erreur lors de l'envoi des notifications:", error);
      // Ne pas faire échouer l'opération principale si les notifications échouent
    }
  }

  /**
   * Méthodes pour le contrôleur
   */
  async getTicket(id: string): Promise<ContactTicket> {
    return this.getContactById(id);
  }

  /**
   * Enregistre une demande déposée par le formulaire de contact.
   *
   * @param sessionCustomerId client de la session, ou `null` pour un visiteur
   *   sans compte. Aucun client n'est déduit des champs saisis.
   */
  async submitContactForm(
    contactData: ContactFormData,
    sessionCustomerId: string | null = null,
  ): Promise<ContactTicket> {
    try {
      this.validateContactData(contactData);

      // Créer le message de support
      const messageContent = this.buildMessageContent(contactData);

      // Identifiant opaque généré sans relire la table : relire ___xtr_msg pour
      // en déduire un max+1 retombait sur une clé existante (23505), la lecture
      // étant plafonnée par PostgREST et non atomique.
      const msgId = `msg_${randomUUID()}`;

      const trimmedSourcePage =
        typeof contactData.source_page === 'string'
          ? contactData.source_page.trim().slice(0, 1000)
          : '';

      const ticketData = {
        msg_id: msgId,
        msg_cst_id: sessionCustomerId,
        msg_ord_id: contactData.order_number || null,
        msg_date: new Date().toISOString(),
        msg_subject: contactData.subject,
        msg_content: messageContent,
        msg_open: '1' as const,
        msg_close: '0' as const,
        // Mini-CRM V0 — colonnes structurées (cf. migration 20260528_xtr_msg_crm_v0).
        // status='new' marque ce ticket comme lead trackable côté /admin/leads.
        msg_crm_status: 'new' as const,
        msg_crm_source_page: trimmedSourcePage || null,
        msg_crm_vehicle_info: formatVehicleInfoForCrm(contactData.vehicle_info),
        msg_crm_updated_at: new Date().toISOString(),
      };

      // Le champ `website` n'est pas présenté au visiteur. S'il arrive rempli,
      // la demande n'est ni enregistrée ni confirmée par mail ; la réponse
      // garde la forme d'un dépôt enregistré.
      if (contactData.website) {
        this.logger.warn(
          'Formulaire de contact : champ website rempli, demande non enregistrée',
        );
        return this.toSubmittedTicket(
          { ...ticketData, msg_cnfa_id: null, msg_parent_id: null },
          contactData,
        );
      }

      const { data, error } = await this.supabase
        .from(TABLES.xtr_msg)
        .insert(ticketData)
        .select('*')
        .single();

      if (error) {
        this.logger.error('Erreur création ticket:', error);
        // Panne d'enregistrement, pas une erreur de saisie : 500, jamais 400.
        throw new InternalServerErrorException('Impossible de créer le ticket');
      }

      this.logger.log(
        `Nouveau ticket créé: ${data.msg_id} - ${contactData.subject}`,
      );

      // Avis à l'équipe, en parallèle de la confirmation au client.
      const staffNotice = this.sendStaffNotice(data.msg_id, contactData);

      // Envoyer email de confirmation au client (non-bloquant)
      if (contactData.email) {
        try {
          await this.mailService.sendMail({
            to: contactData.email,
            subject: `Votre demande #${data.msg_id} a bien été reçue - AutoMecanik`,
            template: 'generic',
            // Texte fixe et numéro de la demande : aucun texte saisi dans le
            // formulaire n'est repris dans le mail.
            context: {
              title: 'Demande reçue',
              body: `Bonjour, votre demande #${data.msg_id} a bien été reçue. Nous reviendrons vers vous rapidement.`,
            },
          });
        } catch (emailError) {
          this.logger.warn(
            `Email confirmation contact non envoye (non-bloquant): ${emailError}`,
          );
        }
      }

      await staffNotice;

      return this.toSubmittedTicket(data, contactData);
    } catch (error) {
      this.logger.error('Erreur dans submitContactForm:', error);
      throw error;
    }
  }

  /** Avis interne d'une demande enregistrée. Non bloquant : ne rejette jamais. */
  private async sendStaffNotice(
    ticketId: string,
    contactData: ContactFormData,
  ): Promise<void> {
    try {
      await this.mailService.sendContactRequestNotice({
        ticketId,
        subject: contactData.subject,
        name: contactData.name,
        email: contactData.email,
        phone: contactData.phone,
        message: contactData.message,
      });
    } catch (error) {
      this.logger.warn(
        `Avis interne de la demande ${ticketId} non envoyé (non bloquant): ${error}`,
      );
    }
  }

  /** Réponse rendue au dépôt d'une demande. */
  private toSubmittedTicket(
    row: XtrMsgRow,
    contactData: ContactFormData,
  ): ContactTicket {
    return {
      msg_id: row.msg_id,
      msg_cst_id: row.msg_cst_id,
      msg_cnfa_id: row.msg_cnfa_id,
      msg_ord_id: row.msg_ord_id,
      msg_date: row.msg_date,
      msg_subject: row.msg_subject,
      msg_content: row.msg_content,
      msg_parent_id: row.msg_parent_id,
      msg_open: row.msg_open,
      msg_close: row.msg_close,
      priority: contactData.priority,
      category: contactData.category,
    };
  }

  async getAllTickets(): Promise<ContactTicket[]> {
    // Version simplifiée temporaire sans jointures
    try {
      const { data, error } = await this.supabase
        .from(TABLES.xtr_msg)
        .select('*')
        .limit(20);

      if (error) {
        this.logger.error('Erreur getAllTickets:', error);
        return [];
      }

      return (data || []).map((item) => ({
        msg_id: item.msg_id,
        msg_cst_id: item.msg_cst_id,
        msg_cnfa_id: item.msg_cnfa_id,
        msg_ord_id: item.msg_ord_id,
        msg_date: item.msg_date,
        msg_subject: item.msg_subject,
        msg_content: item.msg_content,
        msg_parent_id: item.msg_parent_id,
        msg_open: item.msg_open,
        msg_close: item.msg_close,
        priority: 'normal',
        category: 'general',
      }));
    } catch (error) {
      this.logger.error('Erreur dans getAllTickets:', error);
      return [];
    }
  }

  async getStats(): Promise<any> {
    return this.getQuickStats();
  }

  async updateTicketStatus(id: string, status: string): Promise<ContactTicket> {
    return this.updateContactStatus(id, status as 'open' | 'closed');
  }

  async assignTicket(id: string, staffId: string): Promise<ContactTicket> {
    return this.updateContactStatus(id, 'open', staffId);
  }

  async addTicketResponse(
    ticketId: string,
    responseData: {
      message: string;
      author: string;
      authorType: 'staff' | 'customer';
      [key: string]: unknown;
    },
  ): Promise<ContactTicket> {
    const response = {
      message_id: ticketId,
      message: responseData.message,
      author_name: responseData.author,
      is_from_staff: responseData.authorType === 'staff',
    };
    await this.addResponse(response);
    return this.getTicket(ticketId);
  }

  async addSatisfactionRating(
    ticketId: string,
    rating: number,
    feedback?: string,
  ): Promise<ContactTicket> {
    const satisfaction = {
      message_id: ticketId,
      message: `[SATISFACTION] Note: ${rating}/5${feedback ? ` - ${feedback}` : ''}`,
      author_name: 'Client',
      is_from_staff: false,
    };
    await this.addResponse(satisfaction);
    return this.getTicket(ticketId);
  }
}
