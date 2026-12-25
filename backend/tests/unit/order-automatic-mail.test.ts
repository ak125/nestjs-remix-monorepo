/**
 * Mails automatiques d'annulation et de remboursement (mandat NQ-2).
 *
 * Chaîne réelle : contrôleurs → services → événement → abonnés trouvés par
 * leurs décorateurs, comme Nest → OrderCustomerMailService → MailService. Base
 * et transport sont des doubles en mémoire, données fictives.
 */
import 'reflect-metadata';
import { ConflictException } from '@nestjs/common';
import { EventEmitter2 } from '@nestjs/event-emitter';
import { EVENT_LISTENER_METADATA } from '@nestjs/event-emitter/dist/constants';
import * as nodemailer from 'nodemailer';
import { TABLES } from '@repo/database-types';
import { OrderActionsController } from '../../src/modules/orders/controllers/order-actions.controller';
import { OrderBillingAdminController } from '../../src/modules/orders/controllers/order-billing.controller';
import { ORDER_EVENTS } from '../../src/modules/orders/events/order.events';
import { OrderAuditListener } from '../../src/modules/orders/listeners/order-audit.listener';
import { OrderEmailListener } from '../../src/modules/orders/listeners/order-email.listener';
import { OrderActionsService } from '../../src/modules/orders/services/order-actions.service';
import { OrderBillingService } from '../../src/modules/orders/services/order-billing.service';
import { OrderCustomerMailService } from '../../src/modules/orders/services/order-customer-mail.service';
import { MailService } from '../../src/services/mail.service';

jest.mock('nodemailer');

type Row = Record<string, unknown>;
type AnyClass<T> = new (...deps: unknown[]) => T;
type Origin = 'customer' | 'shop';

const ORDER_ID = 'ORD-EXEMPLE';
const CAPTURE = '__order_capture_state';
const AUDIT = '__admin_audit_log';
const REASON = 'pièce indisponible chez notre fournisseur';

const RECAP = `n° ${ORDER_ID} du 01/12/2026 :\n- 1 × Pièce exemple MARQUE, réf. REF-0000`;
const HELLO = 'Bonjour Camille Exemple,';
const BYE = "Cordialement,\nL'équipe AutoMecanik";
const SORRY = 'Nous vous prions de nous excuser pour ce contretemps.';
const UNPAID =
  "Aucun paiement n'a été enregistré pour cette commande. Si vous pensez l'avoir réglée, répondez à ce mail.";
const VOIDED =
  "Votre paiement a été annulé avant d'être encaissé : aucun montant ne sera prélevé. Si votre banque affiche encore une opération en attente, elle disparaîtra sans action de votre part.";
const REFUNDED =
  "Le remboursement est fait sur le moyen de paiement utilisé pour la commande. Son délai d'affichage sur votre compte dépend de votre banque.";
const text = (...parts: string[]) => parts.join('\n\n');

/** Base en mémoire : filtres `eq`/`in`, clé unique sur `msg_id`, pannes au choix. */
function memoryDb(tables: Record<string, Row[]>) {
  const failing: Array<{ table: string; verb: string }> = [];
  const from = (table: string) => {
    const filters: Array<(r: Row) => boolean> = [];
    let verb = 'select';
    let payload: Row = {};
    const run = (): { data: unknown; error: Row | null } => {
      if (failing.some((f) => f.table === table && f.verb === verb)) {
        return { data: null, error: { message: 'panne simulée' } };
      }
      const rows = (tables[table] ??= []);
      const kept = rows.filter((r) => filters.every((f) => f(r)));
      switch (verb) {
        case 'insert':
          if (
            table === TABLES.xtr_msg &&
            rows.some((r) => r.msg_id === payload.msg_id)
          ) {
            return {
              data: null,
              error: { code: '23505', message: 'duplicate key value' },
            };
          }
          rows.push(payload);
          return { data: null, error: null };
        case 'upsert': {
          const i = rows.findIndex((r) => r.ocs_ord_id === payload.ocs_ord_id);
          if (i < 0) rows.push(payload);
          else rows[i] = payload;
          return { data: null, error: null };
        }
        case 'delete':
          tables[table] = rows.filter((r) => !kept.includes(r));
          return { data: null, error: null };
        default:
          return { data: kept.map((r) => ({ ...r })), error: null };
      }
    };
    const one = async () => {
      const { data, error } = run();
      return { data: (data as Row[] | null)?.[0] ?? null, error };
    };
    const chain: Row = {
      select: () => chain,
      order: () => chain,
      limit: () => chain,
      eq: (c: string, v: unknown) => (filters.push((r) => r[c] === v), chain),
      in: (c: string, v: unknown[]) => (
        filters.push((r) => v.includes(r[c])),
        chain
      ),
      single: one,
      maybeSingle: one,
      then: (ok: (v: unknown) => unknown, ko?: (e: unknown) => unknown) =>
        Promise.resolve().then(run).then(ok, ko),
    };
    for (const v of ['insert', 'upsert', 'delete']) {
      chain[v] = (p?: Row) => {
        verb = v;
        payload = p ?? {};
        return chain;
      };
    }
    return chain;
  };
  return {
    client: { from },
    tables,
    fail: (table: string, verb = 'select') => failing.push({ table, verb }),
  };
}

function site(
  opts: {
    order?: Row;
    customer?: Row;
    capture?: Row;
    more?: Record<string, Row[]>;
    billingOn?: boolean;
    env?: Record<string, string>;
  } = {},
) {
  const db = memoryDb({
    [TABLES.xtr_order]: [
      {
        ord_id: ORDER_ID,
        ord_cst_id: '900001',
        ord_ords_id: '1',
        ord_is_pay: '0',
        ord_date: '2026-12-01T09:00:00Z',
        ord_total_ttc: '49.90',
        ord_parent: null,
        ord_date_ship: null,
        ord_date_deliv: null,
        ...opts.order,
      },
    ],
    [TABLES.xtr_customer]: [
      {
        cst_id: '900001',
        cst_mail: 'client@example.test',
        cst_fname: 'Camille',
        cst_name: 'Exemple',
        ...opts.customer,
      },
    ],
    [TABLES.xtr_order_line]: [
      {
        orl_ord_id: ORDER_ID,
        orl_pg_name: 'Pièce exemple',
        orl_pm_name: 'MARQUE',
        orl_art_ref: 'REF-0000',
        orl_art_quantity: '1',
      },
    ],
    [CAPTURE]: opts.capture ? [{ ocs_ord_id: ORDER_ID, ...opts.capture }] : [],
    ...opts.more,
  });

  const sendMail = jest.fn().mockResolvedValue({});
  jest
    .mocked(nodemailer.createTransport)
    .mockReturnValue({ sendMail } as never);
  const env: Record<string, string> = {
    GMAIL_CLIENT_ID: 'factice',
    GMAIL_CLIENT_SECRET: 'factice',
    GMAIL_REFRESH_TOKEN: 'factice',
    GMAIL_USER_EMAIL: 'contact@automecanik.com',
    ...(opts.billingOn === false ? {} : { ORDER_BILLING_ENABLED: 'true' }),
    ...opts.env,
  };
  const config = { get: (k: string) => env[k] } as never;
  const mail = new MailService(config);
  const emitter = new EventEmitter2();

  /** Double de cancel_order_atomic : refuse une commande payée. */
  const ordersService = {
    cancelOrder: jest.fn(async (id: string) => {
      const order = db.tables[TABLES.xtr_order].find((o) => o.ord_id === id);
      if (order?.ord_is_pay === '1') throw new ConflictException('payée');
      Object.assign(order ?? {}, { ord_ords_id: '2' });
    }),
  };
  const billing = new OrderBillingService(
    config,
    ordersService as never,
    mail,
    emitter,
  );
  const customerMail = new OrderCustomerMailService(mail, billing, config);
  const actions = new OrderActionsService(
    emitter,
    ordersService as never,
    {} as never,
    billing,
  );
  const listeners = [
    new OrderEmailListener(mail, billing, customerMail),
    new OrderAuditListener(),
  ];
  for (const target of [billing, customerMail, actions, ...listeners]) {
    Object.defineProperty(target, 'supabase', { value: db.client });
  }
  for (const target of listeners) {
    const methods = target as unknown as Record<string, (e: Row) => unknown>;
    for (const name of Object.getOwnPropertyNames(
      Object.getPrototypeOf(target),
    )) {
      const subscriptions = (Reflect.getMetadata(
        EVENT_LISTENER_METADATA,
        methods[name],
      ) ?? []) as Array<{ event: string }>;
      for (const { event } of subscriptions) {
        emitter.on(event, (e: Row) => methods[name](e));
      }
    }
  }

  const actionsRoute = new OrderActionsController(
    actions,
    mail,
    {} as never,
    {} as never,
    {} as never,
    billing,
  );
  const billingRoute = new (OrderBillingAdminController as unknown as AnyClass<{
    recordCaptureState(id: string, body: Row, req: unknown): Promise<Row>;
  }>)(billing);

  return {
    db,
    emitter,
    sendMail,
    customerMail,
    cancel: (origin?: Origin, reason = REASON) =>
      actionsRoute.cancelOrder(ORDER_ID, { reason, origin }),
    capture: async (body: Row) =>
      (await billingRoute.recordCaptureState(ORDER_ID, body, {
        user: { id: 42 },
      })) as {
        customerMail: { status: string; text: string } | null;
      },
    captureRow: () => db.tables[CAPTURE][0],
    messages: () => db.tables[TABLES.xtr_msg] ?? [],
    audits: (action: string) =>
      (db.tables[AUDIT] ?? []).filter((a) => a.aal_action === action),
  };
}
type Site = ReturnType<typeof site>;

const PAID = { ord_is_pay: '1', ord_ords_id: '3' };
const sentMail = (s: Site) => {
  expect(s.sendMail).toHaveBeenCalledTimes(1);
  return s.sendMail.mock.calls[0][0] as Record<string, string>;
};
const noMail = (
  s: Site,
  outcome: { status: string; text: string } | null,
  reason: string,
) => {
  expect(s.sendMail).not.toHaveBeenCalled();
  expect(outcome?.status).toBe('not-sent');
  expect(outcome?.text).toContain('Aucun mail envoyé au client.');
  expect(outcome?.text).toContain(reason);
};

describe('texte de chaque mail', () => {
  const cases: Array<
    [string, Origin, (s: Site) => Promise<unknown>, Row, string, string]
  > = [
    [
      'jamais payée',
      'shop',
      (s) => s.cancel('shop'),
      {},
      `Votre commande ${ORDER_ID} est annulée`,
      text(
        HELLO,
        `Nous avons annulé votre commande ${RECAP}`,
        `Motif : ${REASON}.`,
        UNPAID,
        SORRY,
        BYE,
      ),
    ],
    [
      'jamais payée',
      'customer',
      (s) => s.cancel('customer'),
      {},
      `Votre commande ${ORDER_ID} est annulée`,
      text(
        HELLO,
        `À votre demande, nous avons annulé votre commande ${RECAP}`,
        UNPAID,
        BYE,
      ),
    ],
    [
      'jamais débitée',
      'shop',
      (s) => s.capture({ state: 'cancelled', origin: 'shop', reason: REASON }),
      PAID,
      `Votre commande ${ORDER_ID} est annulée, vous n'êtes pas débité`,
      text(
        HELLO,
        `Nous ne pouvons pas honorer votre commande ${RECAP}`,
        `Motif : ${REASON}.`,
        VOIDED,
        SORRY,
        BYE,
      ),
    ],
    [
      'jamais débitée',
      'customer',
      (s) =>
        s.capture({ state: 'cancelled', origin: 'customer', reason: REASON }),
      PAID,
      `Votre commande ${ORDER_ID} est annulée, vous n'êtes pas débité`,
      text(
        HELLO,
        `À votre demande, nous avons annulé votre commande ${RECAP}`,
        VOIDED,
        BYE,
      ),
    ],
    [
      'remboursée',
      'shop',
      (s) =>
        s.capture({
          state: 'refunded',
          refundedAmountTtc: '49,90',
          origin: 'shop',
          reason: REASON,
        }),
      PAID,
      `Votre commande ${ORDER_ID} : remboursement de 49,90 €`,
      text(
        HELLO,
        `Nous avons remboursé 49,90 € pour votre commande ${RECAP}`,
        `Motif : ${REASON}.`,
        REFUNDED,
        SORRY,
        BYE,
      ),
    ],
    [
      'remboursée',
      'customer',
      (s) =>
        s.capture({
          state: 'refunded',
          refundedAmountTtc: '49,90',
          origin: 'customer',
          reason: REASON,
        }),
      PAID,
      `Votre commande ${ORDER_ID} : remboursement de 49,90 €`,
      text(
        HELLO,
        `Suite à votre demande, nous avons remboursé 49,90 € pour votre commande ${RECAP}`,
        REFUNDED,
        BYE,
      ),
    ],
  ];

  it.each(cases)(
    '%s, origine %s : un seul mail, texte exact, trace et journal',
    async (_nature, origin, act, order, subject, body) => {
      const s = site({ order });
      const res = await act(s);
      expect(res).toMatchObject({
        customerMail: { status: 'sent', text: 'Mail envoyé au client.' },
      });
      const m = sentMail(s);
      expect(m).toMatchObject({ to: 'client@example.test', subject });
      expect(m.text).toBe(body);
      if (origin === 'customer') {
        expect(m.text).not.toMatch(/Motif|excuser/);
      }
      expect(s.messages()).toHaveLength(1);
      expect(s.audits('customer_mail_sent')).toHaveLength(1);
    },
  );

  it('motif échappé en HTML ; motif vide : ligne retirée', async () => {
    const s = site();
    await s.cancel('shop', '<b>rupture</b> & fin');
    expect(sentMail(s).html).toContain(
      'Motif : &lt;b&gt;rupture&lt;/b&gt; &amp; fin.',
    );
    const blank = site();
    await blank.cancel('shop', '   ');
    expect(sentMail(blank).text).not.toContain('Motif');
  });
});

describe('motif facultatif de l’état de paiement', () => {
  const states: Row[] = [
    { state: 'cancelled' },
    { state: 'refunded', refundedAmountTtc: '49,90' },
  ];

  it.each(states)(
    'absent ou vide, %j : mail sans ligne « Motif »',
    async (st) => {
      for (const reason of [undefined, '', '   ']) {
        const s = site({ order: PAID });
        await s.capture({ ...st, origin: 'shop', reason });
        expect(sentMail(s).text).not.toContain('Motif');
      }
    },
  );

  it.each(states)('%j : échappé, au journal, jamais en base', async (st) => {
    const s = site({ order: PAID });
    await s.capture({ ...st, origin: 'shop', reason: ' <b>rupture</b> ' });
    expect(sentMail(s).html).toContain('Motif : &lt;b&gt;rupture&lt;/b&gt;.');
    expect(s.audits('capture_state_recorded')[0].aal_new_value).toMatchObject({
      origin: 'shop',
      reason: '<b>rupture</b>',
    });
    expect(JSON.stringify(s.captureRow())).not.toContain('rupture');
  });

  it('demande du client : motif au journal, absent du mail', async () => {
    const s = site({ order: PAID });
    await s.capture({ state: 'cancelled', origin: 'customer', reason: REASON });
    expect(sentMail(s).html).not.toContain(REASON);
    expect(s.audits('capture_state_recorded')[0].aal_new_value).toMatchObject({
      reason: REASON,
    });
  });

  it('200 caractères acceptés, 201 refusés sans écriture', async () => {
    const s = site({ order: PAID });
    const st = { state: 'cancelled', origin: 'shop' };
    await expect(
      s.capture({ ...st, reason: 'a'.repeat(201) }),
    ).rejects.toMatchObject({ status: 400 });
    expect(s.captureRow()).toBeUndefined();
    await s.capture({ ...st, reason: 'a'.repeat(200) });
    expect(sentMail(s).text).toContain(`Motif : ${'a'.repeat(200)}.`);
  });
});

describe('facturation éteinte', () => {
  it('annulation : aucun mail, la réponse n’en annonce pas', async () => {
    const s = site({ billingOn: false });
    const res = await s.cancel('shop');
    expect(res.message).toBe('Commande annulée. Aucun mail envoyé au client.');
    expect(s.sendMail).not.toHaveBeenCalled();
    expect(s.messages()).toHaveLength(0);
  });

  it('événement d’état de paiement reçu quand même : aucun mail', async () => {
    const s = site({ billingOn: false, order: PAID });
    await s.emitter.emitAsync(ORDER_EVENTS.CAPTURE_STATE_RECORDED, {
      orderId: ORDER_ID,
      state: 'cancelled',
      previous: null,
      origin: 'shop',
    });
    expect(s.sendMail).not.toHaveBeenCalled();
  });
});

describe('annulation : commande relue avant l’envoi', () => {
  it.each([
    ['payée', { ord_ords_id: '2', ord_is_pay: '1' }, 'la commande est payée'],
    [
      'datée d’un paiement',
      { ord_ords_id: '2', ord_date_pay: '2026-12-02T09:00:00Z' },
      'la commande est payée',
    ],
    [
      'paiement illisible',
      { ord_ords_id: '2', ord_is_pay: null },
      'état de paiement illisible',
    ],
    ['non annulée', { ord_ords_id: '1' }, "la commande n'est pas annulée"],
  ])('%s : aucun mail, motif dit', async (_label, order, reason) => {
    const s = site({ order });
    const outcome = await s.customerMail.sendAutomatic(
      ORDER_ID,
      { nature: 'cancelled-unpaid', reason: REASON },
      'shop',
    );
    noMail(s, outcome, reason);
  });

  it('commande payée : annulation refusée, ni événement ni mail', async () => {
    const s = site({ order: PAID });
    await expect(s.cancel('shop')).rejects.toBeInstanceOf(ConflictException);
    expect(s.sendMail).not.toHaveBeenCalled();
    expect(s.audits('order_cancelled')).toHaveLength(0);
  });
});

it('REFUNDED seul : aucun mail, journal gardé', async () => {
  const s = site({ order: PAID });
  await s.emitter.emitAsync(ORDER_EVENTS.REFUNDED, {
    orderId: ORDER_ID,
    refundId: 'REMB-1',
    amount: 49.9,
    reason: 'essai',
  });
  expect(s.sendMail).not.toHaveBeenCalled();
  expect(s.audits('order_refunded')).toHaveLength(1);
});

describe('montant remboursé', () => {
  const captured = (cents: number) => ({
    ocs_state: 'captured',
    ocs_captured_amount_cents: cents,
  });

  it.each([
    ['absent', undefined, undefined, 'absent ou nul'],
    ['nul', '0', undefined, 'absent ou nul'],
    ['partiel', '20,00', undefined, 'différent du montant de référence'],
    ['trop grand', '60,00', undefined, 'différent du montant de référence'],
    // Réduction accordée : encaissé 40,00 €, total de commande 49,90 €.
    ['égal au total mais pas à l’encaissé', '49,90', captured(4000), '40.00 €'],
  ])(
    '%s : saisie enregistrée, aucun mail',
    async (_label, refundedAmountTtc, capture, reason) => {
      const s = site({ order: PAID, capture });
      const { customerMail } = await s.capture({
        state: 'refunded',
        origin: 'shop',
        ...(refundedAmountTtc === undefined ? {} : { refundedAmountTtc }),
      });
      noMail(s, customerMail, reason);
      expect(s.captureRow()).toMatchObject({
        ocs_state: 'refunded',
        ocs_captured_amount_cents: null,
      });
      expect(s.messages()).toHaveLength(0);
    },
  );

  it.each([
    ['réduction : encaissé 40,00 €', '40,00', 4000],
    ['supplément : encaissé 62,40 €', '62,40', 6240],
  ])(
    '%s, remboursé en entier : mail avec ce montant',
    async (_label, amount, cents) => {
      const checkedAt = '2026-12-01T10:00:00+00:00';
      const s = site({
        order: PAID,
        capture: { ...captured(cents), ocs_checked_at: checkedAt },
      });
      await s.capture({
        state: 'refunded',
        origin: 'shop',
        refundedAmountTtc: amount,
      });
      expect(sentMail(s).subject).toContain(`remboursement de ${amount} €`);
      // Le montant ne va que dans l'événement et le journal.
      expect(s.captureRow().ocs_captured_amount_cents).toBeNull();
      expect(s.audits('capture_state_recorded')).toEqual([
        expect.objectContaining({
          aal_user_id: '42',
          aal_old_value: {
            previous: {
              state: 'captured',
              capturedAmountCents: cents,
              checkedAt,
            },
          },
          aal_new_value: {
            state: 'refunded',
            checkedAt: s.captureRow().ocs_checked_at,
            refundedAmountCents: cents,
            origin: 'shop',
          },
        }),
      ]);
    },
  );

  it.each(['', '0', 'n/a', null])(
    'total de commande %p et rien d’encaissé : référence illisible, aucun mail',
    async (ord_total_ttc) => {
      const s = site({ order: { ...PAID, ord_total_ttc } });
      const { customerMail } = await s.capture({
        state: 'refunded',
        origin: 'shop',
        refundedAmountTtc: '49,90',
      });
      noMail(s, customerMail, 'llisible');
    },
  );
});

describe('origine absente', () => {
  it('annulation et état de paiement : écrits, aucun mail, l’écran le dit', async () => {
    const s = site();
    const res = await s.cancel(undefined, 'à la demande du client');
    noMail(s, res.customerMail, 'origine non choisie');
    expect(res.message).toMatch(/^Commande annulée\. Aucun mail envoyé/);

    const paid = site({ order: PAID });
    const { customerMail } = await paid.capture({ state: 'cancelled' });
    noMail(paid, customerMail, 'origine non choisie');
    expect(paid.captureRow().ocs_state).toBe('cancelled');
  });

  it('origine inconnue : refusée par les deux routes, rien d’écrit', async () => {
    const s = site();
    await expect(s.cancel('autre' as Origin)).rejects.toMatchObject({
      status: 400,
    });
    await expect(
      s.capture({ state: 'cancelled', origin: 'autre' }),
    ).rejects.toMatchObject({ status: 400 });
    expect(s.db.tables[TABLES.xtr_order][0].ord_ords_id).toBe('1');
    expect(s.captureRow()).toBeUndefined();
  });
});

describe('commande déjà expédiée, livrée ou facturée', () => {
  const invoice = (orderId: string) => ({
    __invoice_document: [
      {
        ind_kind: 'invoice',
        ind_inv_id: 'F-TEST-1',
        ind_ord_id: orderId,
        ind_total_ttc_cents: 4990,
      },
    ],
  });

  it.each([
    ['statut expédiée', { ...PAID, ord_ords_id: '7' }, {}, 'expédiée'],
    ['statut livrée', { ...PAID, ord_ords_id: '8' }, {}, 'expédiée ou livrée'],
    [
      'date d’expédition',
      { ...PAID, ord_date_ship: '2026-12-02T09:00:00Z' },
      {},
      'expédiée',
    ],
    ['facture émise', PAID, invoice(ORDER_ID), 'commande déjà facturée'],
  ])('%s : saisie écrite, aucun mail', async (_label, order, more, reason) => {
    const s = site({ order, more });
    const { customerMail } = await s.capture({
      state: 'cancelled',
      origin: 'shop',
    });
    noMail(s, customerMail, reason);
    expect(s.captureRow().ocs_state).toBe('cancelled');
  });

  it('supplément d’une commande expédiée : aucun mail', async () => {
    const s = site({ order: { ...PAID, ord_parent: 'ORD-PARENT' } });
    s.db.tables[TABLES.xtr_order].push({
      ...s.db.tables[TABLES.xtr_order][0],
      ord_id: 'ORD-PARENT',
      ord_parent: null,
      ord_date_ship: '2026-12-02T09:00:00Z',
    });
    const { customerMail } = await s.capture({
      state: 'cancelled',
      origin: 'shop',
    });
    noMail(s, customerMail, 'expédiée');
  });

  it('factures illisibles : aucun mail', async () => {
    const s = site({ order: PAID });
    s.db.fail('__invoice_document');
    const outcome = await s.customerMail.sendAutomatic(
      ORDER_ID,
      { nature: 'payment-voided', reason: '', previous: null },
      'shop',
    );
    expect(outcome.status).toBe('not-sent');
    expect(s.sendMail).not.toHaveBeenCalled();
  });
});

describe('un seul mail, sur un vrai changement', () => {
  const VOID = { state: 'cancelled', origin: 'shop' };

  it('même état saisi deux fois : un seul mail', async () => {
    const s = site({ order: PAID });
    await s.capture(VOID);
    const { customerMail } = await s.capture(VOID);
    expect(customerMail).toMatchObject({ status: 'not-sent' });
    expect(customerMail?.text).toContain('déjà enregistré');
    sentMail(s);
  });

  it('annulé, autorisé, annulé : la réservation empêche le second envoi', async () => {
    const s = site({ order: PAID });
    await s.capture(VOID);
    await expect(s.capture({ state: 'authorized' })).resolves.toMatchObject({
      customerMail: null,
    });
    await expect(s.capture(VOID)).resolves.toMatchObject({
      customerMail: { status: 'already-sent' },
    });
    sentMail(s);
  });

  it('deux saisies simultanées : un seul mail', async () => {
    const s = site({ order: PAID });
    const both = await Promise.all([s.capture(VOID), s.capture(VOID)]);
    sentMail(s);
    expect(s.messages()).toHaveLength(1);
    expect(both.filter((r) => r.customerMail?.status === 'sent')).toHaveLength(
      1,
    );
  });

  it('ancien état illisible : saisie écrite, aucun mail', async () => {
    const s = site({ order: PAID });
    s.db.fail(CAPTURE);
    const seen: Row[] = [];
    s.emitter.on(ORDER_EVENTS.CAPTURE_STATE_RECORDED, (e: Row) => {
      seen.push(e);
    });
    // La tentative de facture relit la même table : son erreur suit la saisie.
    await s.capture(VOID).catch(() => undefined);
    expect(seen).toEqual([expect.objectContaining({ previous: 'unreadable' })]);
    expect(s.captureRow().ocs_state).toBe('cancelled');
    expect(s.sendMail).not.toHaveBeenCalled();
  });

  it.each(['captured', 'refunded'])(
    'ancien état « %s », saisi « annulé » : enregistré, aucun mail « jamais débité »',
    async (ocs_state) => {
      const s = site({
        order: PAID,
        capture: { ocs_state, ocs_captured_amount_cents: null },
      });
      const { customerMail } = await s.capture(VOID);
      noMail(s, customerMail, 'encaissement ou un remboursement');
      expect(s.captureRow().ocs_state).toBe('cancelled');
    },
  );

  it('écriture refusée : ni événement ni mail', async () => {
    const s = site({ order: PAID });
    s.db.fail(CAPTURE, 'upsert');
    await expect(s.capture(VOID)).rejects.toThrow();
    expect(s.audits('capture_state_recorded')).toHaveLength(0);
    expect(s.sendMail).not.toHaveBeenCalled();
  });

  it.each(['authorized', 'captured'])(
    'état « %s » : aucun mail',
    async (state) => {
      const s = site({ order: PAID });
      const res = await s.capture({
        state,
        ...(state === 'captured'
          ? { capturedAmountTtc: '49,90', paymentMeans: 'card' }
          : {}),
      });
      expect(res.customerMail).toBeNull();
      expect(s.sendMail).not.toHaveBeenCalled();
    },
  );
});

describe('mail « jamais débitée » : saisies relues au journal', () => {
  const VOID = { state: 'cancelled', origin: 'shop' };
  const AUTHORIZED = { state: 'authorized' };
  const CAPTURED = {
    state: 'captured',
    capturedAmountTtc: '49,90',
    paymentMeans: 'card',
  };
  const WAS_CAPTURED =
    'un encaissement ou un remboursement a déjà été saisi pour cette commande ; écrivez au client à la main';
  const INCOMPLETE =
    'journal des saisies incomplet ; écrivez au client à la main';
  const journal = (s: Site) => s.audits('capture_state_recorded');

  it.each([
    ['encaissé', CAPTURED],
    ['remboursé', { state: 'refunded' }],
  ])('%s, autorisé, annulé : aucun mail', async (_label, first) => {
    const s = site({ order: PAID });
    await s.capture(first);
    await s.capture(AUTHORIZED);
    const { customerMail } = await s.capture(VOID);
    noMail(s, customerMail, WAS_CAPTURED);
    expect(s.captureRow().ocs_state).toBe('cancelled');
    expect(journal(s)).toHaveLength(3);
  });

  it('saisie « encaissé » perdue : l’ancien état de la suivante la révèle', async () => {
    const s = site({ order: PAID });
    await s.capture(CAPTURED);
    s.db.tables[AUDIT].splice(0);
    await s.capture(AUTHORIZED);
    noMail(s, (await s.capture(VOID)).customerMail, WAS_CAPTURED);
  });

  it('journal illisible : saisie écrite, aucun mail', async () => {
    const s = site({ order: PAID });
    await s.capture(AUTHORIZED);
    s.db.fail(AUDIT);
    noMail(
      s,
      (await s.capture(VOID)).customerMail,
      'journal des saisies illisible ; écrivez au client à la main',
    );
    expect(s.captureRow().ocs_state).toBe('cancelled');
  });

  it('écriture du journal en échec : saisies écrites, aucun mail', async () => {
    const s = site({ order: PAID });
    s.db.fail(AUDIT, 'insert');
    await s.capture(AUTHORIZED);
    noMail(s, (await s.capture(VOID)).customerMail, INCOMPLETE);
    expect(s.captureRow().ocs_state).toBe('cancelled');
  });

  it('« encaissé » puis « autorisé » perdus entre deux « autorisé » : incomplet', async () => {
    const s = site({ order: PAID });
    // Deux saisies distinctes ont des heures distinctes.
    const clock = jest.spyOn(Date.prototype, 'toISOString');
    let second = 0;
    clock.mockImplementation(
      () => `2026-12-01T10:00:${String(++second).padStart(2, '0')}.000Z`,
    );
    try {
      for (const e of [AUTHORIZED, CAPTURED, AUTHORIZED]) await s.capture(e);
      s.db.tables[AUDIT].splice(1);
      noMail(s, (await s.capture(VOID)).customerMail, INCOMPLETE);
    } finally {
      clock.mockRestore();
    }
  });

  it('ancien état jamais passé par le journal, heure absente : incomplet', async () => {
    const s = site({ order: PAID, capture: { ocs_state: 'authorized' } });
    noMail(s, (await s.capture(VOID)).customerMail, INCOMPLETE);
  });

  it('plus de saisies que la lecture n’en rend : incomplet', async () => {
    const s = site({ order: PAID });
    await s.capture(AUTHORIZED);
    const [row] = journal(s);
    s.db.tables[AUDIT].push(...Array.from({ length: 199 }, () => row));
    noMail(s, (await s.capture(VOID)).customerMail, INCOMPLETE);
  });

  it('première saisie « annulé » : mail envoyé', async () => {
    const s = site({ order: PAID });
    const { customerMail } = await s.capture(VOID);
    expect(customerMail).toMatchObject({ status: 'sent' });
    sentMail(s);
  });

  it('autorisé puis annulé : mail envoyé, même si la base rend l’heure autrement', async () => {
    const s = site({ order: PAID });
    await s.capture(AUTHORIZED);
    const row = s.captureRow();
    row.ocs_checked_at = String(row.ocs_checked_at).replace('Z', '+00:00');
    const { customerMail } = await s.capture(VOID);
    expect(customerMail).toMatchObject({ status: 'sent' });
    sentMail(s);
  });
});

describe('transport', () => {
  const VOID = { state: 'cancelled', origin: 'shop' };

  it('refus prouvé : saisie gardée, « Aucun mail envoyé », réservation libérée', async () => {
    const s = site({ order: PAID });
    s.sendMail.mockRejectedValue(
      Object.assign(new Error('refus'), { code: 'EAUTH' }),
    );
    const { customerMail } = await s.capture(VOID);
    expect(customerMail).toMatchObject({ status: 'not-sent' });
    expect(s.captureRow().ocs_state).toBe('cancelled');
    expect(s.messages()).toHaveLength(0);
  });

  it('coupure : « non confirmé », et jamais de renvoi', async () => {
    const s = site();
    s.sendMail.mockRejectedValue(
      Object.assign(new Error('coupure'), { code: 'ESOCKET' }),
    );
    const res = await s.cancel('shop');
    expect(res.message).toContain('Envoi du mail non confirmé');
    expect(s.messages()).toHaveLength(1);

    s.sendMail.mockResolvedValue({});
    const again = await s.cancel('shop');
    expect(again.message).toContain('Envoi du mail non confirmé');
    sentMail(s);
  });

  it.each([null, '', 'a@example.test, b@example.test'])(
    'adresse client %p : aucun mail',
    async (cst_mail) => {
      const s = site({ customer: { cst_mail } });
      const res = await s.cancel('shop');
      noMail(s, res.customerMail, 'client sans adresse mail utilisable');
    },
  );

  it('transport absent ou autre boîte : aucun mail', async () => {
    for (const env of [
      { GMAIL_CLIENT_ID: '' },
      { GMAIL_USER_EMAIL: 'autre@example.test' },
    ]) {
      const s = site({ env });
      const res = await s.cancel('shop');
      noMail(s, res.customerMail, 'Raison');
      expect(s.messages()).toHaveLength(0);
    }
  });
});

it('expédition, facturation allumée : « client notifié » seulement si le mail est parti', async () => {
  const s = site({ order: PAID });
  const outcomes: string[] = [];
  s.emitter.on(ORDER_EVENTS.SHIPPED, () => undefined);
  const event = {
    orderId: ORDER_ID,
    customerId: '900001',
    trackingNumber: '6A12345678901',
    timestamp: '2026-12-25T00:00:00Z',
  };
  const ship = async () => {
    const answers = await s.emitter.emitAsync(ORDER_EVENTS.SHIPPED, event);
    outcomes.push(
      ...answers.flatMap((a) =>
        a?.customerMail ? [a.customerMail.status as string] : [],
      ),
    );
  };
  await ship();
  s.sendMail.mockRejectedValue(
    Object.assign(new Error('refus'), { code: 'EAUTH' }),
  );
  await ship();
  s.sendMail.mockRejectedValue(new Error('coupure'));
  await ship();
  expect(outcomes).toEqual(['sent', 'not-sent', 'unconfirmed']);
});

describe('valider, expédier facturation éteinte : le message suit le transport', () => {
  const routes = (send: jest.Mock) =>
    new OrderActionsController(
      {
        validateOrder: jest.fn(),
        shipOrder: jest.fn().mockResolvedValue({ success: true }),
        getOrder: jest.fn().mockResolvedValue({ ord_id: ORDER_ID }),
        getCustomer: jest.fn().mockResolvedValue({}),
      } as never,
      { sendOrderConfirmation: send, sendShippingNotification: send } as never,
      {} as never,
      {} as never,
      {} as never,
      { isEnabled: () => false } as never,
    );
  const acts: Array<
    [string, (c: OrderActionsController) => Promise<{ message: string }>]
  > = [
    ['Commande validée', (c) => c.validateOrder(ORDER_ID)],
    [
      'Commande expédiée',
      (c) => c.shipOrder(ORDER_ID, { trackingNumber: 'AB1' }, {} as never),
    ],
  ];

  it.each(acts)('%s', async (done, act) => {
    const sent = await act(routes(jest.fn().mockResolvedValue('sent')));
    expect(sent.message).toBe(`${done} et client notifié`);

    for (const delivery of ['dry-run', 'test-transport']) {
      const { message } = await act(
        routes(jest.fn().mockResolvedValue(delivery)),
      );
      expect(message).toBe(`${done}. Aucun mail envoyé au client.`);
    }

    const refused = Object.assign(new Error('refus'), { code: 'EAUTH' });
    await expect(
      act(routes(jest.fn().mockRejectedValue(refused))),
    ).rejects.toThrow(`${done}. Aucun mail envoyé au client. (refus)`);
    await expect(
      act(routes(jest.fn().mockRejectedValue(new Error('coupure')))),
    ).rejects.toThrow(/Envoi du mail non confirmé/);
  });
});
