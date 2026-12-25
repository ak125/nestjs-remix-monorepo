import { Injectable, Logger } from '@nestjs/common';
import { OnEvent } from '@nestjs/event-emitter';
import { SupabaseBaseService } from '@database/services/supabase-base.service';
import {
  MailService,
  isMailProvenUnsent,
} from '../../../services/mail.service';
import {
  ORDER_EVENTS,
  customerMailOutcome,
  type CustomerMailAnswer,
  type CustomerMailOutcome,
  type OrderCancelledEvent,
  type OrderCaptureStateRecordedEvent,
  type OrderShippedEvent,
} from '../events/order.events';
import { TABLES } from '@repo/database-types';
import { OrderBillingService } from '../services/order-billing.service';
import {
  OrderCustomerMailService,
  type AutomaticMailRequest,
} from '../services/order-customer-mail.service';

const answer = (customerMail: CustomerMailOutcome): CustomerMailAnswer => ({
  customerMail,
});

/**
 * Mails automatiques des événements de commande, facturation allumée
 * seulement : expédition, annulation d'une commande jamais payée, paiement
 * annulé ou remboursé (état saisi par l'admin).
 *
 * ORDER_EVENTS.REFUNDED n'envoie rien : il suit une écriture en base, sans
 * appel à la banque, et ne prouve pas un remboursement. OrderAuditListener le
 * journalise.
 *
 * Chaque méthode rend ce qu'est devenu le mail ; l'émetteur, par `emitAsync`,
 * le dit à l'écran.
 */
@Injectable()
export class OrderEmailListener extends SupabaseBaseService {
  protected readonly logger = new Logger(OrderEmailListener.name);

  constructor(
    private readonly mailService: MailService,
    private readonly billing: OrderBillingService,
    private readonly customerMail: OrderCustomerMailService,
  ) {
    super();
  }

  /**
   * Facturation éteinte : cet écouteur n'envoie rien, comme avant le mandat BM
   * (il lisait des colonnes absentes de ___xtr_customer). Le mail d'expédition
   * part alors du contrôleur, et le journal le dit.
   */
  private isSilent(what: string, orderId: string): boolean {
    if (this.billing.isEnabled()) return false;
    this.logger.warn(
      `${what} email NOT sent by listener for order ${orderId}: ORDER_BILLING_ENABLED éteint`,
    );
    return true;
  }

  @OnEvent(ORDER_EVENTS.SHIPPED)
  async onOrderShipped(event: OrderShippedEvent): Promise<CustomerMailAnswer> {
    if (this.isSilent('Shipping', event.orderId)) {
      return answer(customerMailOutcome('not-sent'));
    }
    try {
      const { order, customer } = await this.loadOrderAndCustomer(
        event.orderId,
      );
      if (!order || !customer?.cst_mail) {
        this.logger.warn(
          `Shipping email NOT sent for order ${event.orderId}: commande ou mail client introuvable`,
        );
        return answer(
          customerMailOutcome(
            'not-sent',
            'commande ou adresse mail introuvable',
          ),
        );
      }

      const delivery = await this.mailService.sendShippingNotification(
        {
          ord_id: order.ord_id,
          ord_total_ttc: order.ord_total_ttc,
          ord_date: order.ord_date,
        },
        {
          cst_mail: customer.cst_mail,
          cst_fname: customer.cst_fname || '',
          cst_name: customer.cst_name || '',
        },
        event.trackingNumber,
        event.trackingUrl || order.ord_tracking_url || undefined,
      );
      this.logger.log(`Shipping email ${delivery} for order ${event.orderId}`);
      return answer(
        customerMailOutcome(delivery === 'sent' ? 'sent' : 'not-sent'),
      );
    } catch (error) {
      this.logger.warn(`Shipping email failed (non-blocking): ${error}`);
      return answer(
        customerMailOutcome(
          isMailProvenUnsent(error) ? 'not-sent' : 'unconfirmed',
        ),
      );
    }
  }

  @OnEvent(ORDER_EVENTS.CANCELLED)
  async onOrderCancelled(
    event: OrderCancelledEvent,
  ): Promise<CustomerMailAnswer> {
    if (this.isSilent('Cancellation', event.orderId)) {
      return answer(customerMailOutcome('not-sent'));
    }
    return answer(
      await this.customerMail.sendAutomatic(
        event.orderId,
        { nature: 'cancelled-unpaid', reason: event.reason },
        event.origin,
        event.changedBy,
      ),
    );
  }

  /** Mail seulement sur un vrai passage à « annulé » ou « remboursé ». */
  @OnEvent(ORDER_EVENTS.CAPTURE_STATE_RECORDED)
  async onCaptureStateRecorded(
    event: OrderCaptureStateRecordedEvent,
  ): Promise<CustomerMailAnswer | undefined> {
    const { orderId, state, previous } = event;
    if (state !== 'cancelled' && state !== 'refunded') return undefined;
    if (this.isSilent('Payment state', orderId)) {
      return answer(customerMailOutcome('not-sent'));
    }
    if (previous === 'unreadable') {
      return answer(
        customerMailOutcome('not-sent', 'ancien état du paiement illisible'),
      );
    }
    if (previous?.state === state) {
      return answer(
        customerMailOutcome('not-sent', 'cet état était déjà enregistré'),
      );
    }
    // « Aucun montant ne sera prélevé » serait faux après un encaissement.
    if (
      state === 'cancelled' &&
      (previous?.state === 'captured' || previous?.state === 'refunded')
    ) {
      return answer(
        customerMailOutcome(
          'not-sent',
          'un encaissement ou un remboursement était enregistré',
        ),
      );
    }
    const reason = event.reason ?? '';
    const request: AutomaticMailRequest =
      state === 'cancelled'
        ? { nature: 'payment-voided', reason }
        : {
            nature: 'payment-refunded',
            reason,
            refundedAmountCents: event.refundedAmountCents,
            capturedAmountCents: previous?.capturedAmountCents ?? null,
          };
    return answer(
      await this.customerMail.sendAutomatic(
        orderId,
        request,
        event.origin,
        event.changedBy,
      ),
    );
  }

  private async loadOrderAndCustomer(orderId: string) {
    const { data: order } = await this.supabase
      .from(TABLES.xtr_order)
      .select('ord_id, ord_cst_id, ord_total_ttc, ord_date, ord_tracking_url')
      .eq('ord_id', orderId)
      .single();

    if (!order) return { order: null, customer: null };

    // Mandat BM : `cst_prenom` / `cst_nom` n'existent pas dans
    // ___xtr_customer (mesuré 2026-11-17) ; les demander faisait échouer la
    // requête, le client restait null et AUCUN mail n'était envoyé.
    const { data: customer, error } = await this.supabase
      .from(TABLES.xtr_customer)
      .select('cst_mail, cst_fname, cst_name')
      .eq('cst_id', order.ord_cst_id)
      .single();
    if (error) {
      this.logger.warn(
        `Client de la commande ${orderId} illisible : ${error.message}`,
      );
    }

    return { order, customer: customer || null };
  }
}
