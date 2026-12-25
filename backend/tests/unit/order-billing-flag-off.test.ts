/**
 * ORDER_BILLING_ENABLED éteint : la fusion de la PR #2150 ne change rien à
 * l'expédition, à la livraison, aux statuts écrits, aux mails envoyés ni aux
 * réponses des routes.
 *
 * Les valeurs attendues sont celles de main a39037e2a3 : ce fichier y passe tel
 * quel (il n'importe que des classes présentes sur main, d'où les
 * constructeurs lus sans type : main a un paramètre de moins). Exception :
 * l'annulation, dont la réponse ne dit plus « client notifié » (mandat CG) et
 * dit ce qu'est devenu le mail (mandat NQ-2).
 *
 * La base est factice, avec deux faits de la vraie base : ___xtr_order_status
 * ne contient que 1 à 5 (clé étrangère), et ___xtr_customer n'a ni
 * `cst_prenom` ni `cst_nom` (types générés de @repo/database-types).
 */
import 'reflect-metadata';
import { createHash } from 'crypto';
import { BadRequestException } from '@nestjs/common';
import { EventEmitter2 } from '@nestjs/event-emitter';
import { EVENT_LISTENER_METADATA } from '@nestjs/event-emitter/dist/constants';
import * as nodemailer from 'nodemailer';
import { TABLES } from '@repo/database-types';
import { OrderActionsController } from '../../src/modules/orders/controllers/order-actions.controller';
import { OrdersController } from '../../src/modules/orders/controllers/orders.controller';
import { ORDER_EVENTS } from '../../src/modules/orders/events/order.events';
import { OrderAuditListener } from '../../src/modules/orders/listeners/order-audit.listener';
import { OrderEmailListener } from '../../src/modules/orders/listeners/order-email.listener';
import { OrderActionsService } from '../../src/modules/orders/services/order-actions.service';
import { OrderCustomerMailService } from '../../src/modules/orders/services/order-customer-mail.service';
import { MailService } from '../../src/services/mail.service';

jest.mock('nodemailer');

type Row = Record<string, unknown>;
type AnyClass<T> = new (...deps: unknown[]) => T;

const ORDER_ID = 'EXEMPLE-1001';
const TRACKING = '6A12345678901';
const FOLLOW = `https://www.laposte.fr/outils/suivre-vos-envois?code=${TRACKING}`;
const BILLING_OFF = {
  isEnabled: () => false,
  paymentVoid: () => Promise.resolve({ enabled: false, paymentVoid: null }),
};
const EVERY_EVENT = [
  ORDER_EVENTS.SHIPPED,
  ORDER_EVENTS.DELIVERED,
  ORDER_EVENTS.CANCELLED,
  ORDER_EVENTS.REFUNDED,
];

function site(
  orderOver: Row = {},
  customerOver: Row = {},
  billing: unknown = BILLING_OFF,
) {
  const order: Row = {
    ord_id: ORDER_ID,
    ord_cst_id: 'CLIENT-1001',
    ord_is_pay: '1',
    ord_ords_id: '3',
    ord_date: '2026-12-01T09:00:00Z',
    ord_total_ttc: '145.80',
    ord_date_ship: null,
    ord_tracking: null,
    ...orderOver,
  };
  const customer: Row = {
    cst_id: 'CLIENT-1001',
    cst_mail: 'client@example.test',
    cst_fname: 'Camille',
    cst_name: "D'Exemple",
    ...customerOver,
  };
  const updates: Array<{ patch: Row; filters: unknown[][] }> = [];
  const history: Row[] = [];
  const audit: Row[] = [];
  const from = (table: string) => {
    let columns = '*';
    let patch: Row | null = null;
    const filters: unknown[][] = [];
    const done = () => {
      if (table === TABLES.xtr_customer) {
        return /cst_prenom|cst_nom\b/.test(columns)
          ? { data: null, error: { message: 'column does not exist' } }
          : { data: customer, error: null };
      }
      if (table !== TABLES.xtr_order) return { data: null, error: null };
      if (!patch) return { data: { ...order }, error: null };
      if (!/^[1-5]$/.test(String(patch.ord_ords_id))) {
        return { data: null, error: { message: 'violates foreign key' } };
      }
      updates.push({ patch, filters });
      Object.assign(order, patch);
      return { data: [{ ord_id: ORDER_ID }], error: null };
    };
    const chain: Row = {
      select: (c?: string) => ((columns = c ?? '*'), chain),
      update: (p: Row) => ((patch = p), chain),
      insert: (r: Row) => {
        if (table === '___xtr_order_status_history') history.push(r);
        if (table === '__admin_audit_log') audit.push(r);
        return Promise.resolve({ data: null, error: null });
      },
      eq: (...a: unknown[]) => (filters.push(['eq', ...a]), chain),
      is: (...a: unknown[]) => (filters.push(['is', ...a]), chain),
      single: () => Promise.resolve(done()),
      maybeSingle: () => Promise.resolve(done()),
      then: (f: (v: unknown) => unknown, r?: (e: unknown) => unknown) =>
        Promise.resolve(done()).then(f, r),
    };
    return chain;
  };

  const sendMail = jest.fn().mockResolvedValue({});
  jest
    .mocked(nodemailer.createTransport)
    .mockReturnValue({ sendMail } as never);
  const mail = new MailService({
    get: (k: string) => (k.startsWith('GMAIL_') ? 'factice' : undefined),
  } as never);

  const emitter = new EventEmitter2();
  const events: Array<[string, Row]> = [];
  for (const name of EVERY_EVENT)
    emitter.on(name, (e: Row) => events.push([name, e]));

  const service =
    new (OrderActionsService as unknown as AnyClass<OrderActionsService>)(
      emitter,
      { cancelOrder: () => Promise.resolve() },
      {},
      BILLING_OFF,
    );
  const customerMail = new OrderCustomerMailService(
    mail,
    billing as never,
    { get: () => undefined } as never,
  );
  const listener =
    new (OrderEmailListener as unknown as AnyClass<OrderEmailListener>)(
      mail,
      billing,
      customerMail,
    );
  const auditListener = new OrderAuditListener();
  for (const target of [service, listener, auditListener, customerMail])
    Object.defineProperty(target, 'supabase', { value: { from } });
  const heard: Array<Promise<unknown>> = [];
  // Abonnements lus dans les décorateurs, comme Nest : une méthode ajoutée ou
  // retirée est prise en compte sans toucher à ce fichier.
  for (const target of [listener, auditListener]) {
    const methods = target as unknown as Record<
      string,
      (e: Row) => Promise<void>
    >;
    for (const name of Object.getOwnPropertyNames(
      Object.getPrototypeOf(target),
    )) {
      const subscriptions = (Reflect.getMetadata(
        EVENT_LISTENER_METADATA,
        methods[name],
      ) ?? []) as Array<{ event: string }>;
      for (const { event } of subscriptions)
        emitter.on(event, (e: Row) => {
          const done = methods[name](e);
          heard.push(done);
          return done;
        });
    }
  }

  const admin =
    new (OrderActionsController as unknown as AnyClass<OrderActionsController>)(
      service,
      mail,
      {},
      {},
      {},
      BILLING_OFF,
    );
  const ship = (trackingNumber?: string) =>
    (
      admin.shipOrder as unknown as (
        id: string,
        body: Row,
        req: unknown,
      ) => Promise<Row>
    ).call(admin, ORDER_ID, { trackingNumber }, { user: { id: 7 } });
  return {
    admin,
    ship,
    emitter,
    order,
    updates,
    history,
    audit,
    events,
    sendMail,
    /** Attend les écouteurs. */
    settled: () => Promise.all(heard),
  };
}

describe('facturation éteinte : comme sur main', () => {
  beforeAll(() => {
    process.env.SUPABASE_URL ??= 'http://localhost:1';
    process.env.SUPABASE_SERVICE_ROLE_KEY ??= 'factice';
  });

  describe('Expédier', () => {
    it('écrit le statut 4, un seul mail, même réponse', async () => {
      const s = site();
      await expect(s.ship(TRACKING)).resolves.toEqual({
        success: true,
        message: 'Commande expédiée et client notifié',
        trackingNumber: TRACKING,
      });
      await s.settled();

      expect(s.updates).toEqual([
        {
          patch: {
            ord_ords_id: '4',
            ord_date_ship: expect.any(String),
            ord_tracking: TRACKING,
            ord_tracking_url: FOLLOW,
            ord_updated_at: expect.any(String),
          },
          filters: [['eq', 'ord_id', ORDER_ID]],
        },
      ]);
      expect(s.history).toEqual([
        {
          osh_ord_id: ORDER_ID,
          osh_ords_id: '4',
          osh_date: expect.any(String),
          osh_admin_id: null,
          osh_comment: `Commande expédiée - Suivi: ${TRACKING}`,
        },
      ]);
      expect(s.events).toEqual([
        [
          ORDER_EVENTS.SHIPPED,
          {
            orderId: ORDER_ID,
            customerId: 'CLIENT-1001',
            trackingNumber: TRACKING,
            changedBy: undefined,
            timestamp: expect.any(String),
          },
        ],
      ]);
      expect(s.sendMail).toHaveBeenCalledTimes(1);
    });

    it("mail d'expédition identique, octet pour octet", async () => {
      const s = site();
      await s.ship(TRACKING);
      await s.settled();
      const [message] = s.sendMail.mock.calls[0];
      expect(message.to).toBe('client@example.test');
      expect(message.subject).toBe(
        `Commande ${ORDER_ID} expediee - Automecanik`,
      );
      const html = String(message.html).replace(/© \d{4}/, '© AAAA');
      // Empreinte du mail rendu par main a39037e2a3 pour cette commande.
      expect(createHash('sha256').update(html).digest('hex')).toBe(
        '6d4d7bd79d6267ada12f69968080a1439e6788bc65121a2877538ced7e589e50',
      );
    });

    it.each<[string, Row]>([
      ['non payée', { ord_is_pay: '0' }],
      ['déjà datée', { ord_date_ship: '2026-12-02T10:00:00Z' }],
    ])('statut 3, commande %s : acceptée', async (_l, over) => {
      const s = site(over);
      await expect(s.ship(TRACKING)).resolves.toMatchObject({ success: true });
      expect(s.updates).toHaveLength(1);
    });

    it.each(['1', '2', '4', '5'])(
      'statut %s : refusée en 400, sans écrire ni écrire au client',
      async (status) => {
        const s = site({ ord_ords_id: status });
        await expect(s.ship(TRACKING)).rejects.toThrow(
          new BadRequestException(
            `Statut invalide: ${status}, attendu: 3 (En cours)`,
          ),
        );
        await s.settled();
        expect(s.updates).toEqual([]);
        expect(s.sendMail).not.toHaveBeenCalled();
      },
    );

    it('numéro de suivi : pris tel quel, seulement exigé', async () => {
      const s = site();
      await expect(s.ship(' ab-1 ')).resolves.toMatchObject({
        trackingNumber: ' ab-1 ',
      });
      expect(s.updates[0].patch.ord_tracking).toBe(' ab-1 ');
      await expect(site().ship()).rejects.toThrow('Numéro de suivi requis');
    });

    it('mail en échec : la route rend l’erreur, le statut reste écrit', async () => {
      const s = site();
      s.sendMail.mockRejectedValue(new Error('SMTP'));
      await expect(s.ship(TRACKING)).rejects.toThrow('SMTP');
      expect(s.order.ord_ords_id).toBe('4');
    });
  });

  describe('Livrer', () => {
    it('statut 4 → 5, sans mail, même réponse', async () => {
      const s = site({
        ord_ords_id: '4',
        ord_date_ship: '2026-12-02T10:00:00Z',
      });
      await expect(s.admin.markAsDelivered(ORDER_ID)).resolves.toEqual({
        success: true,
        message: 'Commande marquée comme livrée',
      });
      expect(s.updates).toEqual([
        {
          patch: {
            ord_ords_id: '5',
            ord_date_deliv: expect.any(String),
            ord_updated_at: expect.any(String),
          },
          filters: [['eq', 'ord_id', ORDER_ID]],
        },
      ]);
      expect(s.history).toMatchObject([{ osh_ords_id: '5' }]);
      expect(s.events.map(([name]) => name)).toEqual([ORDER_EVENTS.DELIVERED]);
      expect(s.sendMail).not.toHaveBeenCalled();
    });

    it('statut 4 sans date : livrée quand même', async () => {
      const s = site({ ord_ords_id: '4' });
      await expect(s.admin.markAsDelivered(ORDER_ID)).resolves.toMatchObject({
        success: true,
      });
    });

    it.each(['1', '3', '5'])(
      'statut %s, même expédiée : refusée en 400',
      async (status) => {
        const s = site({
          ord_ords_id: status,
          ord_date_ship: '2026-12-02T10:00:00Z',
        });
        await expect(s.admin.markAsDelivered(ORDER_ID)).rejects.toThrow(
          new BadRequestException(
            `Statut invalide: ${status}, attendu: 4 (Expédiée)`,
          ),
        );
        expect(s.updates).toEqual([]);
      },
    );
  });

  // Seule différence avec main, où la réponse disait « client notifié ».
  // Facturation simulée active : sans origine choisie, l'annulation n'envoie
  // rien ; REFUNDED n'envoie jamais rien (il ne prouve pas un remboursement).
  // Avec une origine : order-automatic-mail.test.ts.
  it.each([
    ['éteinte', BILLING_OFF, ''],
    [
      'simulée active',
      { ...BILLING_OFF, isEnabled: () => true },
      ' Raison : origine non choisie (demandée par le client ou de notre fait).',
    ],
  ])(
    'Annuler et rembourser, facturation %s : événements et journal, aucun mail',
    async (_state, billing, why) => {
      const s = site({ ord_ords_id: '1' }, {}, billing);
      await expect(
        s.admin.cancelOrder(ORDER_ID, { reason: 'essai' }),
      ).resolves.toEqual({
        success: true,
        message: `Commande annulée. Aucun mail envoyé au client.${why}`,
        customerMail: {
          status: 'not-sent',
          text: `Aucun mail envoyé au client.${why}`,
        },
      });
      s.emitter.emit(ORDER_EVENTS.REFUNDED, {
        orderId: ORDER_ID,
        refundId: 'REMB-1',
        amount: 10,
        reason: 'essai',
        correlationId: 'corr-1',
      });
      await s.settled();
      expect(s.events.map(([name]) => name)).toEqual([
        ORDER_EVENTS.CANCELLED,
        ORDER_EVENTS.REFUNDED,
      ]);
      expect(s.audit).toEqual([
        expect.objectContaining({
          aal_action: 'order_cancelled',
          aal_entity_id: ORDER_ID,
          aal_new_value: { reason: 'essai' },
        }),
        expect.objectContaining({
          aal_action: 'order_refunded',
          aal_entity_id: ORDER_ID,
          aal_new_value: { refundId: 'REMB-1', amount: 10, reason: 'essai' },
          aal_metadata: { correlationId: 'corr-1' },
        }),
      ]);
      expect(s.sendMail).not.toHaveBeenCalled();
    },
  );

  it('compte du client : liste et fiche sans champ de plus', async () => {
    const order = {
      ord_id: ORDER_ID,
      ord_cst_id: 'CLIENT-1001',
      ord_ords_id: '4',
      ord_is_pay: '1',
      ord_date_ship: '2026-12-02T10:00:00Z',
    };
    const pagination = { page: 1, limit: 10, total: 1, totalPages: 1 };
    const ctrl =
      new (OrdersController as unknown as AnyClass<OrdersController>)(
        {
          listOrders: () => Promise.resolve({ data: [order], pagination }),
          getOrderById: () => Promise.resolve(order),
        },
        {},
        {},
        {},
        BILLING_OFF,
      );
    const req = { user: { id: 'CLIENT-1001' }, session: {} } as never;
    const view = { ord_id: ORDER_ID, ord_ords_id: '4', ord_is_pay: '1' };
    await expect(ctrl.listMyOrders({}, req)).resolves.toEqual({
      data: [view],
      pagination,
    });
    await expect(ctrl.getOrderById(ORDER_ID, req)).resolves.toMatchObject({
      data: { ...view, customer_can_cancel: expect.any(Boolean) },
    });
    const { data } = await ctrl.getOrderById(ORDER_ID, req);
    expect(Object.keys(data as Row).sort()).toEqual(
      [...Object.keys(view), 'customer_can_cancel'].sort(),
    );
  });
});
