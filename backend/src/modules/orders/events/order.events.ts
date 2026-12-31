/**
 * Order Events — EventEmitter2 Event Definitions
 */

export const ORDER_EVENTS = {
  CREATED: 'order.created',
  PAID: 'order.paid',
  STATUS_CHANGED: 'order.status_changed',
  VALIDATED: 'order.validated',
  SHIPPED: 'order.shipped',
  DELIVERED: 'order.delivered',
  CANCELLED: 'order.cancelled',
  REFUNDED: 'order.refunded',
  CAPTURE_STATE_RECORDED: 'order.capture_state_recorded',
  LINE_STATUS_CHANGED: 'order.line.status_changed',
  LINE_SUPPLIER_CONFIRMED: 'order.line.supplier_confirmed',
} as const;

/** Base event with optional correlation ID for request tracing */
export interface OrderEventBase {
  timestamp: string;
  correlationId?: string;
}

/** F1 attribution : source d'ajout par-ligne propagée sur l'event de création */
export interface OrderLineSource {
  lineId: string;
  productId: string | null;
  websiteUrl: string | null;
}

export interface OrderCreatedEvent extends OrderEventBase {
  orderId: string;
  customerId: string;
  totalTtc: number;
  linesCount: number;
  /** F1 : attribution add-to-cart par-ligne (source d'ajout). Vide si non capturée. */
  lines?: OrderLineSource[];
}

export interface OrderPaidEvent extends OrderEventBase {
  orderId: string;
  customerId: string;
  amount: number;
  paymentRef: string;
  gateway: string;
}

export interface OrderStatusChangedEvent extends OrderEventBase {
  orderId: string;
  previousStatus: string;
  newStatus: string;
  changedBy?: string;
  comment?: string;
}

export interface OrderShippedEvent extends OrderEventBase {
  orderId: string;
  customerId: string;
  trackingNumber: string;
  /** Lien de suivi enregistré sur la commande (`ord_tracking_url`). */
  trackingUrl?: string;
  changedBy?: string;
}

export interface OrderDeliveredEvent extends OrderEventBase {
  orderId: string;
  customerId: string;
  changedBy?: string;
}

/** Qui a voulu l'annulation : choisi par l'admin, jamais déduit du motif. */
export type CancellationOrigin = 'customer' | 'shop';

export interface OrderCancelledEvent extends OrderEventBase {
  orderId: string;
  customerId: string;
  reason: string;
  /** Absente : aucun mail automatique. */
  origin?: CancellationOrigin;
  changedBy?: string;
}

/**
 * État d'encaissement saisi par l'admin, émis après l'écriture. Seul événement
 * qui dit le sort réel du paiement : REFUNDED suit une écriture en base, sans
 * appel à la banque.
 */
export interface OrderCaptureStateRecordedEvent extends OrderEventBase {
  orderId: string;
  state: 'authorized' | 'captured' | 'cancelled' | 'refunded';
  /** Ligne lue avant l'écriture, qui l'écrase ; null = première saisie. */
  previous:
    | {
        state: string;
        capturedAmountCents: number | null;
        /** `timestamp` de la saisie remplacée : il la désigne au journal. */
        checkedAt: string;
      }
    | null
    | 'unreadable';
  /** Montant remboursé saisi ; aucune colonne ne le garde. */
  refundedAmountCents?: number;
  origin?: CancellationOrigin;
  /** Motif saisi ; aucune colonne ne le garde. */
  reason?: string;
  changedBy?: string;
}

/** Ce qu'est devenu le mail au client, avec la phrase à afficher. */
export interface CustomerMailOutcome {
  status: 'sent' | 'already-sent' | 'unconfirmed' | 'not-sent';
  text: string;
}

export function customerMailOutcome(
  status: CustomerMailOutcome['status'],
  reason?: string,
): CustomerMailOutcome {
  const text = {
    sent: 'Mail envoyé au client.',
    'already-sent': 'Mail déjà envoyé au client : aucun second envoi.',
    unconfirmed:
      "Envoi du mail non confirmé : vérifiez la boîte d'envoi avant d'écrire au client.",
    'not-sent': 'Aucun mail envoyé au client.',
  }[status];
  return { status, text: reason ? `${text} Raison : ${reason}.` : text };
}

/** Réponse de l'abonné aux mails, reconnue parmi celles des autres. */
export interface CustomerMailAnswer {
  customerMail: CustomerMailOutcome;
}

/** Réponses rendues par `emitAsync`. Aucune ⇒ résultat inconnu. */
export function customerMailOutcomeOf(answers: unknown): CustomerMailOutcome {
  const answer = (Array.isArray(answers) ? answers : []).find(
    (a): a is CustomerMailAnswer =>
      typeof a === 'object' && a !== null && 'customerMail' in a,
  );
  return answer?.customerMail ?? customerMailOutcome('unconfirmed');
}

export interface OrderRefundedEvent extends OrderEventBase {
  orderId: string;
  refundId: string;
  amount: number;
  reason: string;
  initiatedBy: string;
}

export interface OrderLineStatusChangedEvent extends OrderEventBase {
  /** Identifiants texte en base (`orl_id` mixte : numérique ou « <ord>-L001 »). */
  orderId: number | string;
  lineId: number | string;
  previousStatus: number | string | null;
  newStatus: number;
  changedBy?: number | string;
  comment?: string;
}

/** Décision 50 : fournisseur et prix d'achat confirmés sur une ligne. */
export interface OrderLineSupplierConfirmedEvent extends OrderEventBase {
  orderId: string;
  lineId: string;
  pieceId: number;
  splId: string;
  supplierName: string;
  unitPurchaseHt: number;
  quantity: number;
  purchaseHt: number;
  confirmedBy?: string;
}
