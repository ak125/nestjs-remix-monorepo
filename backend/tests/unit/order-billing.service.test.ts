/**
 * Mandat BM — OrderBillingService : ajustements, état d'encaissement saisi,
 * facture à l'expédition une fois l'encaissement confirmé.
 *
 * Verrouille :
 * - drapeau ORDER_BILLING_ENABLED absent ⇒ aucune lecture ni écriture, 403 ;
 *   l'écouteur d'expédition ne fait rien ;
 * - moins cher : réduction enregistrée avec motif, montant à encaisser rendu ;
 *   refusée après encaissement, après facture, ou si elle vide la commande ;
 * - plus cher : commande enfant + ajustement + mail (motif et lien) ;
 *   pas de mail si l'ajustement n'est pas enregistré ;
 * - facture : jamais sans expédition, sans encaissement confirmé au montant
 *   attendu, avec un supplément non payé ou non encaissé ; sinon numéro par
 *   la RPC atomique et mail avec le PDF joint ;
 * - PDF et page du client : rien si la commande ou le document n'est pas à lui ;
 * - mandat NB : historique, consigne, outre-mer et étranger refusés avec un
 *   message ; avoir idempotent, jamais sans facture, jamais au-delà.
 */
import { EventEmitter2 } from '@nestjs/event-emitter';
import 'reflect-metadata';
import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  NotFoundException,
} from '@nestjs/common';
import { TABLES } from '@repo/database-types';
import {
  OrderBillingService,
  type CreditNoteInput,
} from '../../src/modules/orders/services/order-billing.service';
import {
  exampleCredit,
  exampleInvoice,
  exampleOrder,
} from './helpers/billing-example';

const ORDER_ID = 'ORD-1';
const CHILD_ID = 'ORD-2';

type Row = Record<string, unknown>;
type Op = { method: string; args: unknown[] };

interface RpcParams {
  p_origin_inv_id?: string;
  p_invoice: Row;
  p_lines: Row[];
  p_document: Row;
}

interface World {
  orders: Row[];
  lines: Row[];
  adjustments: Row[];
  captures: Row[];
  documents: Row[];
  invoiceLines: Row[];
  customers: Row[];
  failInsert?: string;
}

function world(overrides: Partial<World> = {}): World {
  return {
    orders: [
      {
        ord_id: ORDER_ID,
        ord_cst_id: '81500',
        ord_cba_id: '10',
        ord_cda_id: '11',
        ord_is_pay: '1',
        ord_date_pay: '2026-11-10T09:05:00Z',
        ord_date: '2026-11-10T09:00:00Z',
        ord_date_ship: '2026-11-17T17:00:00Z',
        ord_ords_id: '4',
        ord_parent: null,
        ord_amount_ttc: '100.00',
        ord_deposit_ttc: '0.00',
        ord_shipping_fee_ttc: '9.90',
        ord_total_ttc: '109.90',
        ord_billing_snapshot: {
          firstName: 'Léa',
          lastName: 'Dupont',
          address: '1 rue X',
          zipCode: '75001',
          city: 'Paris',
          country: 'France',
        },
        ord_shipping_snapshot: {
          firstName: 'Léa',
          lastName: 'Dupont',
          address: '2 rue Y',
          zipCode: '20000',
          city: 'Ajaccio',
          country: 'France',
        },
      },
    ],
    lines: [
      {
        orl_id: 'ORD-1-L001',
        orl_ord_id: ORDER_ID,
        orl_pg_name: 'Plaquettes',
        orl_art_quantity: '1',
        orl_art_price_sell_unit_ttc: '100.00',
        orl_art_price_sell_ttc: '100.00',
      },
    ],
    adjustments: [],
    captures: [],
    documents: [],
    invoiceLines: [],
    customers: [
      {
        cst_id: '81500',
        cst_mail: 'c@example.test',
        cst_fname: 'Léa',
        cst_name: 'Dupont',
      },
    ],
    ...overrides,
  };
}

/** Faux Supabase sur un petit monde en mémoire ; filtre les `eq`. */
function fakeDb(w: World) {
  const writes: Array<{ table: string; method: string; row: Row }> = [];
  const tables: Record<string, Row[]> = {
    [TABLES.xtr_order]: w.orders,
    [TABLES.xtr_order_line]: w.lines,
    __order_payment_adjustment: w.adjustments,
    __order_capture_state: w.captures,
    __invoice_document: w.documents,
    [TABLES.xtr_invoice_line]: w.invoiceLines,
    [TABLES.xtr_customer]: w.customers,
  };
  const from = jest.fn((table: string) => {
    const ops: Op[] = [];
    const chain: Record<string, unknown> = {};
    for (const m of ['select', 'eq', 'in', 'order', 'is']) {
      chain[m] = (...args: unknown[]) => {
        ops.push({ method: m, args });
        return chain;
      };
    }
    const write = (method: string) => (row: Row) => {
      if (w.failInsert === table) {
        return Promise.resolve({ data: null, error: { message: 'refusé' } });
      }
      writes.push({ table, method, row });
      return Promise.resolve({ data: null, error: null });
    };
    chain.insert = write('insert');
    chain.upsert = write('upsert');
    const rows = () =>
      (tables[table] ?? []).filter((r) =>
        ops.every((o) =>
          o.method === 'eq'
            ? String(r[o.args[0] as string]) === String(o.args[1])
            : o.method === 'in'
              ? (o.args[1] as unknown[])
                  .map(String)
                  .includes(String(r[o.args[0] as string]))
              : true,
        ),
      );
    chain.maybeSingle = () =>
      Promise.resolve({ data: rows()[0] ?? null, error: null });
    chain.then = (f: (v: unknown) => unknown, r?: (e: unknown) => unknown) =>
      Promise.resolve({ data: rows(), error: null }).then(f, r);
    return chain;
  });
  return { client: { from }, writes, from };
}

function makeService(
  w: World,
  enabled = true,
  env: Record<string, string | undefined> = {},
) {
  const values: Record<string, string | undefined> = {
    ORDER_BILLING_ENABLED: enabled ? 'true' : undefined,
    ORDER_BILLING_SINCE: '2026-11-01',
    ...env,
  };
  const config = { get: (k: string) => values[k] };
  const ordersService = {
    createReasonedSupplementOrder: jest.fn().mockResolvedValue({
      orderId: CHILD_ID,
      totalTtc: 12.5,
      paymentUrl: 'https://dev.example.test/api/paybox/redirect?orderId=ORD-2',
    }),
  };
  const mail = {
    sendSupplementPaymentRequest: jest.fn().mockResolvedValue('test-transport'),
    sendInvoice: jest.fn().mockResolvedValue('test-transport'),
  };
  const service = new OrderBillingService(
    config as never,
    ordersService as never,
    mail as never,
    // Mails d'annulation et de remboursement : order-automatic-mail.test.ts.
    new EventEmitter2(),
  );
  const db = fakeDb(w);
  Object.defineProperty(service, 'supabase', {
    value: db.client,
    configurable: true,
  });
  // Ce que font les fonctions d'émission, sans les contrôles : numéro suivant,
  // document et lignes enregistrés. Les contrôles sont essayés sur un vrai
  // PostgreSQL (scripts/db/test-order-billing-migration.sh).
  const callRpc = jest.fn(async (rpc: string, params: RpcParams) => {
    const { p_invoice, p_lines, p_document } = params;
    const number = `F2026-${String(w.documents.length + 1).padStart(6, '0')}`;
    const cents = (k: string) => Math.round(Number(p_invoice[k]) * 100);
    const origin = w.documents.find(
      (d) => d.ind_inv_id === params.p_origin_inv_id,
    );
    w.documents.push({
      ind_inv_id: number,
      ind_kind:
        rpc === 'issue_order_invoice_atomic' ? 'invoice' : 'credit_note',
      ind_ord_id: origin?.ind_ord_id ?? p_invoice.inv_ord_id,
      ind_cst_id: origin?.ind_cst_id ?? p_invoice.inv_cst_id,
      ind_origin_inv_id: params.p_origin_inv_id ?? null,
      ind_total_ttc_cents: cents('inv_total_ttc'),
      ind_total_ht_cents: cents('inv_total_ht'),
      ind_tva_cents: cents('inv_tva'),
      ind_snapshot: p_document.ind_snapshot,
      ind_credited_lines: p_document.ind_credited_lines ?? null,
      ind_idempotency_key: p_document.ind_idempotency_key ?? null,
      ind_created_at: '2026-11-17T17:00:00Z',
    });
    p_lines.forEach((l, i) =>
      w.invoiceLines.push({
        ...l,
        invl_id: `${number}-L${String(i + 1).padStart(3, '0')}`,
        invl_inv_id: number,
      }),
    );
    return { data: number, error: null } as {
      data: string | null;
      error: { code: string; message: string } | null;
    };
  });
  Object.defineProperty(service, 'callRpc', {
    value: callRpc,
    configurable: true,
  });
  return { service, db, callRpc, mail, ordersService };
}

const creditInput = (over: Partial<CreditNoteInput> = {}): CreditNoteInput => ({
  idempotencyKey: '00000000-0000-4000-8000-0000000000aa',
  lines: null,
  reason: 'pièce retournée',
  refundedOn: '2026-11-20',
  refundMeans: 'card',
  ...over,
});

const captured = (cents: number, ord = ORDER_ID) => ({
  ocs_ord_id: ord,
  ocs_state: 'captured',
  ocs_captured_amount_cents: cents,
  ocs_source: 'manual',
});

describe('OrderBillingService (mandat BM)', () => {
  beforeAll(() => {
    process.env.SUPABASE_URL ||= 'http://localhost:54321';
    process.env.SUPABASE_SERVICE_ROLE_KEY ||= 'test-service-role-key';
  });

  describe('drapeau ORDER_BILLING_ENABLED désactivé', () => {
    it.each([
      ['getBilling', (s: OrderBillingService) => s.getBilling(ORDER_ID)],
      [
        'recordReduction',
        (s: OrderBillingService) =>
          s.recordReduction(ORDER_ID, { amountTtcCents: 100, reason: 'abc' }),
      ],
      [
        'requestSupplement',
        (s: OrderBillingService) =>
          s.requestSupplement(ORDER_ID, { amountTtcCents: 100, reason: 'abc' }),
      ],
      [
        'recordCaptureState',
        (s: OrderBillingService) =>
          s.recordCaptureState(ORDER_ID, { state: 'authorized' }),
      ],
      [
        'tryIssueInvoice',
        (s: OrderBillingService) => s.tryIssueInvoice(ORDER_ID),
      ],
      ['renderPdf', (s: OrderBillingService) => s.renderPdf(ORDER_ID)],
      [
        'issueCreditNote',
        (s: OrderBillingService) => s.issueCreditNote(ORDER_ID, creditInput()),
      ],
    ])('%s : 403 sans toucher la base', async (_n, call) => {
      const { service, db } = makeService(world(), false);
      await expect(call(service)).rejects.toBeInstanceOf(ForbiddenException);
      expect(db.from).not.toHaveBeenCalled();
    });

    it("l'expédition n'émet rien", async () => {
      const { service, db, callRpc } = makeService(world(), false);
      await service.onOrderShipped({ orderId: ORDER_ID } as never);
      expect(db.from).not.toHaveBeenCalled();
      expect(callRpc).not.toHaveBeenCalled();
    });
  });

  describe('réduction (moins cher)', () => {
    const notShipped = () =>
      world({
        orders: [
          { ...world().orders[0], ord_date_ship: null, ord_ords_id: '3' },
        ],
      });

    it('enregistre motif et montant, rend le montant à encaisser', async () => {
      const { service, db } = makeService(notShipped());
      const res = await service.recordReduction(
        ORDER_ID,
        { amountTtcCents: 1500, reason: 'Pièce moins chère' },
        '7',
      );
      expect(res).toEqual({
        orderId: ORDER_ID,
        reductionTtc: '15.00',
        amountToCaptureTtc: '94.90',
      });
      expect(db.writes).toEqual([
        {
          table: '__order_payment_adjustment',
          method: 'insert',
          row: {
            opa_ord_id: ORDER_ID,
            opa_kind: 'reduction',
            opa_amount_ttc_cents: 1500,
            opa_reason: 'Pièce moins chère',
            opa_supplement_ord_id: null,
            opa_created_by: '7',
          },
        },
      ]);
    });

    it.each([
      ['déjà encaissée', { captures: [captured(10990)] }],
      [
        'facture émise',
        {
          documents: [
            {
              ind_inv_id: 'F2026-000001',
              ind_ord_id: ORDER_ID,
              ind_kind: 'invoice',
            },
          ],
        },
      ],
    ])('refusée si %s', async (_l, extra) => {
      const { service, db } = makeService({ ...notShipped(), ...extra });
      await expect(
        service.recordReduction(ORDER_ID, {
          amountTtcCents: 100,
          reason: 'abc',
        }),
      ).rejects.toBeInstanceOf(ConflictException);
      expect(db.writes).toHaveLength(0);
    });

    it('refusée si elle vide la commande (annuler plutôt)', async () => {
      const { service, db } = makeService(notShipped());
      await expect(
        service.recordReduction(ORDER_ID, {
          amountTtcCents: 10990,
          reason: 'abc',
        }),
      ).rejects.toBeInstanceOf(ConflictException);
      expect(db.writes).toHaveLength(0);
    });

    it('refusée sur une commande non payée', async () => {
      const w = notShipped();
      w.orders[0].ord_is_pay = '0';
      const { service } = makeService(w);
      await expect(
        service.recordReduction(ORDER_ID, {
          amountTtcCents: 100,
          reason: 'abc',
        }),
      ).rejects.toBeInstanceOf(ConflictException);
    });
  });

  describe('supplément (plus cher)', () => {
    it('commande enfant, ajustement lié, mail avec motif et lien', async () => {
      const { service, db, mail, ordersService } = makeService(world());
      const res = await service.requestSupplement(
        ORDER_ID,
        { amountTtcCents: 1250, reason: 'Référence plus chère' },
        '7',
      );
      expect(ordersService.createReasonedSupplementOrder).toHaveBeenCalledWith(
        ORDER_ID,
        { amountTtcCents: 1250, reason: 'Référence plus chère' },
        { userId: '7' },
      );
      expect(db.writes[0].row).toMatchObject({
        opa_kind: 'supplement',
        opa_amount_ttc_cents: 1250,
        opa_supplement_ord_id: CHILD_ID,
        opa_reason: 'Référence plus chère',
      });
      expect(mail.sendSupplementPaymentRequest).toHaveBeenCalledWith(
        { cst_mail: 'c@example.test', cst_fname: 'Léa', cst_name: 'Dupont' },
        expect.objectContaining({
          parentOrderId: ORDER_ID,
          supplementOrderId: CHILD_ID,
          amountTtc: '12.50',
          reason: 'Référence plus chère',
          paymentUrl: expect.stringContaining('/api/paybox/redirect?'),
        }),
      );
      expect(res.mail).toBe('test-transport');
    });

    it("pas de mail si l'ajustement n'est pas enregistré", async () => {
      const { service, mail } = makeService({
        ...world(),
        failInsert: '__order_payment_adjustment',
      });
      await expect(
        service.requestSupplement(ORDER_ID, {
          amountTtcCents: 1250,
          reason: 'abc',
        }),
      ).rejects.toThrow(/aucun mail envoyé/);
      expect(mail.sendSupplementPaymentRequest).not.toHaveBeenCalled();
    });

    // Le mail promet « rien ne vous sera prélevé » : faux dès que l'argent a
    // été encaissé, annulé ou rendu.
    it.each(['captured', 'cancelled', 'refunded'])(
      'encaissement « %s » : refusé, ni écriture ni mail',
      async (state) => {
        const { service, db, mail, ordersService } = makeService(
          world({ captures: [{ ...captured(10990), ocs_state: state }] }),
        );
        await expect(
          service.requestSupplement(ORDER_ID, {
            amountTtcCents: 1250,
            reason: 'abc',
          }),
        ).rejects.toThrow(
          new ConflictException(
            `Encaissement déjà « ${state} » : supplément impossible, à traiter à la main`,
          ),
        );
        expect(
          ordersService.createReasonedSupplementOrder,
        ).not.toHaveBeenCalled();
        expect(db.writes).toHaveLength(0);
        expect(mail.sendSupplementPaymentRequest).not.toHaveBeenCalled();
      },
    );

    it.each([
      [
        'authorized',
        [
          {
            ocs_ord_id: ORDER_ID,
            ocs_state: 'authorized',
            ocs_captured_amount_cents: null,
            ocs_source: 'manual',
          },
        ],
      ],
      ['non renseigné', []],
    ])('encaissement « %s » : accepté', async (_l, captures) => {
      const { service, db, mail, ordersService } = makeService(
        world({ captures }),
      );
      await service.requestSupplement(ORDER_ID, {
        amountTtcCents: 1250,
        reason: 'abc',
      });
      expect(ordersService.createReasonedSupplementOrder).toHaveBeenCalledTimes(
        1,
      );
      expect(db.writes).toHaveLength(1);
      expect(mail.sendSupplementPaymentRequest).toHaveBeenCalledTimes(1);
    });
  });

  describe('encaissement saisi et facture', () => {
    it('saisie « captured » au bon montant sur commande expédiée ⇒ facture et mail avec PDF', async () => {
      const w = world();
      const { service, db, callRpc, mail } = makeService(w);
      // L'upsert du faux client n'alimente pas le monde : on le reflète.
      db.client.from.mockClear();
      const res = await (async () => {
        w.captures.push(captured(10990));
        return service.recordCaptureState(
          ORDER_ID,
          { state: 'captured', capturedAmountCents: 10990 },
          '7',
        );
      })();
      expect(db.writes[0]).toMatchObject({
        table: '__order_capture_state',
        method: 'upsert',
        row: {
          ocs_state: 'captured',
          ocs_captured_amount_cents: 10990,
          ocs_source: 'manual',
        },
      });
      expect(res.invoice).toEqual({
        issued: true,
        invoiceNumber: 'F2026-000001',
        mail: 'test-transport',
      });
      expect(callRpc).toHaveBeenCalledTimes(1);
      const [rpc, params, ctx] = callRpc.mock.calls[0] as unknown as [
        string,
        RpcParams,
        Row,
      ];
      expect(rpc).toBe('issue_order_invoice_atomic');
      expect(ctx).toEqual({ isServiceRole: true, source: 'internal' });
      expect(params.p_invoice).toMatchObject({
        inv_ord_id: ORDER_ID,
        inv_total_ttc: '109.90',
      });
      expect(params.p_lines).toHaveLength(2);
      // Tout ce qui s'affiche est figé avec la facture.
      expect(params.p_document.ind_snapshot).toMatchObject({
        seller: { name: 'AUTO PIÈCES EQUIPEMENTS', capital: null },
        billing: { name: 'Léa Dupont', address: '1 rue X', zipCode: '75001' },
        delivery: { address: '2 rue Y', zipCode: '20000' },
        vatRatePercent: 20,
        orderDate: '2026-11-10T09:00:00Z',
        shippedAt: '2026-11-17T17:00:00Z',
        paidAt: '2026-11-10T09:05:00Z',
        paymentMeans: null,
      });
      const [, data, pdf] = mail.sendInvoice.mock.calls[0];
      expect(data).toEqual({
        orderId: ORDER_ID,
        invoiceNumber: 'F2026-000001',
        totalTtc: '109.90',
      });
      expect((pdf as Buffer).subarray(0, 8).toString('latin1')).toBe(
        '%PDF-1.4',
      );
    });

    it.each<[string, (w: World) => void, RegExp]>([
      [
        'non expédiée',
        (w) => {
          w.orders[0].ord_date_ship = null;
          w.captures.push(captured(10990));
        },
        /non expédiée/,
      ],
      [
        'encaissement non confirmé',
        () => undefined,
        /encaissement non confirmé/,
      ],
      [
        'écart de montant',
        (w) => {
          w.captures.push(captured(10000));
        },
        /écart d'encaissement/,
      ],
      [
        'déjà facturée',
        (w) => {
          w.captures.push(captured(10990));
          w.documents.push({
            ind_inv_id: 'F2026-000009',
            ind_ord_id: ORDER_ID,
            ind_kind: 'invoice',
          });
        },
        /déjà émise/,
      ],
      [
        "commande de l'historique",
        (w) => {
          w.captures.push(captured(10990));
          w.orders[0].ord_date = '2026-10-31T22:59:00Z';
        },
        /antérieure au 2026-11-01/,
      ],
      [
        'consigne',
        (w) => {
          w.captures.push(captured(10990));
          w.lines[0].orl_art_deposit_ttc = '20.00';
        },
        /consigne.*comptable/,
      ],
      [
        'consigne portée par la commande seule',
        (w) => {
          w.captures.push(captured(10990));
          w.orders[0].ord_deposit_ttc = '20.00';
        },
        /consigne.*comptable/,
      ],
      [
        'consigne sur un supplément payé',
        (w) => {
          w.captures.push(captured(10990), captured(1250, CHILD_ID));
          w.orders.push({
            ...w.orders[0],
            ord_id: CHILD_ID,
            ord_parent: ORDER_ID,
            ord_amount_ttc: '12.50',
            ord_shipping_fee_ttc: '0.00',
            ord_total_ttc: '12.50',
          });
          w.lines.push({
            ...w.lines[0],
            orl_id: 'ORD-2-L001',
            orl_ord_id: CHILD_ID,
            orl_art_price_sell_unit_ttc: '12.50',
            orl_art_price_sell_ttc: '12.50',
            orl_art_deposit_ttc: '5.00',
          });
        },
        /Commande ORD-2 avec consigne.*comptable/,
      ],
      ...(
        [
          ['facturation outre-mer', 'facturation', '97400', 'France'],
          ['livraison Nouvelle-Calédonie', 'livraison', '98800', 'France'],
          ['livraison à Monaco', 'livraison', '98000', 'Monaco'],
          ["livraison à l'étranger", 'livraison', '1000', 'Belgique'],
          [
            'livraison étrangère, code postal à cinq chiffres',
            'livraison',
            '10115',
            'Allemagne',
          ],
          ['pays absent', 'livraison', '75001', ''],
        ] as const
      ).map(
        ([name, kind, zipCode, country]): [
          string,
          (w: World) => void,
          RegExp,
        ] => [
          name,
          (w) => {
            const key =
              kind === 'livraison'
                ? 'ord_shipping_snapshot'
                : 'ord_billing_snapshot';
            w.captures.push(captured(10990));
            w.orders[0][key] = {
              ...(w.orders[0][key] as Row),
              zipCode,
              country,
            };
          },
          new RegExp(
            `${kind} hors France métropolitaine \\(${zipCode}, .*comptable`,
          ),
        ],
      ),
      [
        'livraison outre-mer',
        (w) => {
          w.captures.push(captured(10990));
          w.orders[0].ord_shipping_snapshot = {
            ...(w.orders[0].ord_shipping_snapshot as Row),
            zipCode: '97400',
          };
        },
        /livraison hors France métropolitaine \(97400, France\).*comptable/,
      ],
      [
        "facturation à l'étranger",
        (w) => {
          w.captures.push(captured(10990));
          w.orders[0].ord_billing_snapshot = {
            ...(w.orders[0].ord_billing_snapshot as Row),
            zipCode: '1000',
            country: 'Belgique',
          };
        },
        /facturation hors France métropolitaine \(1000, Belgique\)/,
      ],
      [
        'adresse figée absente',
        (w) => {
          w.captures.push(captured(10990));
          w.orders[0].ord_shipping_snapshot = null;
        },
        /adresse de livraison figée à la commande absente/,
      ],
      [
        'supplément non payé',
        (w) => {
          w.captures.push(captured(10990));
          w.orders.push({
            ...w.orders[0],
            ord_id: CHILD_ID,
            ord_parent: ORDER_ID,
            ord_is_pay: '0',
            ord_ords_id: '1',
          });
        },
        /supplément ORD-2 non payé/,
      ],
      [
        'supplément payé non encaissé',
        (w) => {
          w.captures.push(captured(10990));
          w.orders.push({
            ...w.orders[0],
            ord_id: CHILD_ID,
            ord_parent: ORDER_ID,
            ord_total_ttc: '12.50',
          });
        },
        /supplément ORD-2 non encaissé/,
      ],
      [
        'montants de la commande ≠ lignes',
        (w) => {
          w.captures.push(captured(10990));
          w.orders[0].ord_amount_ttc = '90.00';
        },
        /différents de ses lignes/,
      ],
    ])('pas de facture : %s', async (_l, setup, reason) => {
      const w = world();
      setup(w);
      const { service, callRpc, mail } = makeService(w);
      const out = await service.tryIssueInvoice(ORDER_ID);
      expect(out.issued).toBe(false);
      expect((out as { reason: string }).reason).toMatch(reason);
      expect(callRpc).not.toHaveBeenCalled();
      expect(mail.sendInvoice).not.toHaveBeenCalled();
    });

    it('supplément annulé ignoré ; supplément payé et encaissé facturé avec son motif', async () => {
      const w = world({
        adjustments: [
          {
            opa_ord_id: ORDER_ID,
            opa_kind: 'supplement',
            opa_amount_ttc_cents: 1250,
            opa_reason: 'Référence plus chère',
            opa_supplement_ord_id: CHILD_ID,
          },
        ],
      });
      w.captures.push(captured(10990), captured(1250, CHILD_ID));
      w.orders.push(
        {
          ...w.orders[0],
          ord_id: 'ORD-3',
          ord_parent: ORDER_ID,
          ord_ords_id: '2',
          ord_is_pay: '0',
        },
        {
          ...w.orders[0],
          ord_id: CHILD_ID,
          ord_parent: ORDER_ID,
          ord_amount_ttc: '12.50',
          ord_shipping_fee_ttc: '0.00',
          ord_total_ttc: '12.50',
        },
      );
      w.lines.push({
        orl_id: 'ORD-2-L001',
        orl_ord_id: CHILD_ID,
        orl_pg_name: 'Supplément : Référence plus chère',
        orl_art_quantity: '1',
        orl_art_price_sell_unit_ttc: '12.50',
        orl_art_price_sell_ttc: '12.50',
      });
      const { service, callRpc } = makeService(w);
      const out = await service.tryIssueInvoice(ORDER_ID);
      expect(out.issued).toBe(true);
      const { p_invoice, p_lines } = (
        callRpc.mock.calls[0] as unknown as [
          string,
          { p_invoice: Row; p_lines: Row[] },
        ]
      )[1];
      expect(p_invoice.inv_total_ttc).toBe('122.40');
      expect(p_lines[1].invl_pg_name).toBe(
        'Supplément (commande ORD-2) : Référence plus chère',
      );
    });

    it("encaissement du supplément ⇒ tentative de facture sur la commande d'origine", async () => {
      const w = world();
      w.orders.push({
        ...w.orders[0],
        ord_id: CHILD_ID,
        ord_parent: ORDER_ID,
        ord_total_ttc: '12.50',
      });
      const { service } = makeService(w);
      const spy = jest.spyOn(service, 'tryIssueInvoice');
      await service.recordCaptureState(CHILD_ID, {
        state: 'captured',
        capturedAmountCents: 1250,
      });
      expect(spy).toHaveBeenCalledWith(ORDER_ID);
    });

    it('supplément expédié : pas de facture à part, elle compterait deux fois', async () => {
      const w = world();
      w.orders[0].ord_parent = 'ORD-0';
      w.captures.push(captured(10990));
      const { service, callRpc, mail } = makeService(w);
      const out = await service.tryIssueInvoice(ORDER_ID);
      expect(out).toMatchObject({ issued: false });
      expect('reason' in out && out.reason).toContain('ORD-0');
      expect(callRpc).not.toHaveBeenCalled();
      expect(mail.sendInvoice).not.toHaveBeenCalled();
    });

    it('émise entre-temps par une autre demande : dit, sans erreur ni second mail', async () => {
      const w = world();
      w.captures.push(captured(10990));
      const { service, callRpc, mail } = makeService(w);
      callRpc.mockResolvedValueOnce({
        data: null,
        error: { code: '23505', message: 'facture déjà émise' },
      });
      await expect(service.tryIssueInvoice(ORDER_ID)).resolves.toEqual({
        issued: false,
        reason: 'facture déjà émise',
      });
      expect(mail.sendInvoice).not.toHaveBeenCalled();
    });

    it('mail en échec : facture émise quand même, échec rendu', async () => {
      const w = world();
      w.captures.push(captured(10990));
      const { service, mail } = makeService(w);
      mail.sendInvoice.mockRejectedValueOnce(new Error('smtp'));
      await expect(service.tryIssueInvoice(ORDER_ID)).resolves.toEqual({
        issued: true,
        invoiceNumber: 'F2026-000001',
        mail: 'failed',
      });
    });

    it('expédition ⇒ tentative de facture, sans jeter si elle attend', async () => {
      const { service, callRpc } = makeService(world());
      await expect(
        service.onOrderShipped({ orderId: ORDER_ID } as never),
      ).resolves.toBeUndefined();
      expect(callRpc).not.toHaveBeenCalled();
    });
  });

  // Complément BM n° 2 (2026-11-18) : paiement annulé ou remboursé dans
  // Paybox ⇒ marque « ne pas expédier », aucune facture, aucun mail.
  describe('paiement annulé ou remboursé', () => {
    const voided = (state: string, ord = ORDER_ID) => ({
      ocs_ord_id: ord,
      ocs_state: state,
      ocs_captured_amount_cents: null,
      ocs_source: 'manual',
      ocs_checked_at: '2026-11-18T12:33:00Z',
    });

    it.each([
      ['cancelled', 'Paiement annulé'],
      ['refunded', 'Remboursée — ne pas expédier'],
    ])(
      '%s : marque rendue, facture refusée avec ce motif, aucun mail',
      async (state, label) => {
        const w = world();
        w.captures.push(voided(state));
        const { service, callRpc, mail } = makeService(w);
        await expect(service.paymentVoid(ORDER_ID)).resolves.toEqual({
          enabled: true,
          paymentVoid: {
            state,
            label,
            checkedAt: '2026-11-18T12:33:00Z',
            source: 'manual',
          },
        });
        await expect(service.tryIssueInvoice(ORDER_ID)).resolves.toEqual({
          issued: false,
          reason: label,
        });
        expect((await service.getBilling(ORDER_ID)).paymentVoid?.label).toBe(
          label,
        );
        expect(callRpc).not.toHaveBeenCalled();
        expect(mail.sendInvoice).not.toHaveBeenCalled();
      },
    );

    it('saisie « cancelled » : enregistrée, aucun mail au client', async () => {
      const { service, db, mail } = makeService(world());
      const res = await service.recordCaptureState(ORDER_ID, {
        state: 'cancelled',
      });
      expect(res.invoice).toEqual({
        issued: false,
        reason: 'encaissement non confirmé',
      });
      expect(db.writes).toEqual([
        expect.objectContaining({
          table: '__order_capture_state',
          method: 'upsert',
        }),
      ]);
      expect(mail.sendInvoice).not.toHaveBeenCalled();
      expect(mail.sendSupplementPaymentRequest).not.toHaveBeenCalled();
    });

    it('autorisé ou encaissé : aucune marque', async () => {
      const w = world();
      w.captures.push(captured(10990));
      const { service } = makeService(w);
      await expect(service.paymentVoid(ORDER_ID)).resolves.toEqual({
        enabled: true,
        paymentVoid: null,
      });
    });

    it('liste : seules les commandes de la page annulées ou remboursées', async () => {
      const w = world();
      w.captures.push(
        voided('cancelled', 'ORD-A'),
        voided('refunded', 'ORD-B'),
        captured(1000, 'ORD-C'),
        voided('cancelled', 'ORD-HORS-PAGE'),
      );
      const { service } = makeService(w);
      const res = await service.listPaymentVoids(['ORD-A', 'ORD-B', 'ORD-C']);
      expect(res.enabled).toBe(true);
      expect(res.voids.map((v) => [v.orderId, v.label])).toEqual([
        ['ORD-A', 'Paiement annulé'],
        ['ORD-B', 'Remboursée — ne pas expédier'],
      ]);
    });

    it('drapeau absent : enabled false, la table n’est pas lue', async () => {
      const w = world();
      w.captures.push(voided('cancelled'));
      const { service, db } = makeService(w, false);
      await expect(service.paymentVoid(ORDER_ID)).resolves.toEqual({
        enabled: false,
        paymentVoid: null,
      });
      await expect(service.listPaymentVoids([ORDER_ID])).resolves.toEqual({
        enabled: false,
        voids: [],
      });
      expect(db.from).not.toHaveBeenCalled();
    });

    it('erreur de lecture : levée, jamais « aucune marque »', async () => {
      const { service, db } = makeService(world());
      db.from.mockImplementationOnce(() => ({
        select: () => ({
          eq: () => ({
            maybeSingle: () =>
              Promise.resolve({ data: null, error: { message: 'absente' } }),
          }),
        }),
      }));
      await expect(service.paymentVoid(ORDER_ID)).rejects.toThrow(
        "Lecture de l'état d'encaissement impossible",
      );
    });
  });

  it("premier jour facturé absent : aucune facture, la base n'est pas écrite", async () => {
    const w = world({ captures: [captured(10990)] });
    const { service, callRpc } = makeService(w, true, {
      ORDER_BILLING_SINCE: undefined,
    });
    await expect(service.tryIssueInvoice(ORDER_ID)).resolves.toMatchObject({
      issued: false,
      reason: expect.stringContaining('ORDER_BILLING_SINCE'),
    });
    expect(callRpc).not.toHaveBeenCalled();
  });

  it('capital : figé seulement si la configuration le porte', async () => {
    const w = world({ captures: [captured(10990)] });
    const { service, callRpc } = makeService(w, true, {
      ORDER_BILLING_SELLER_CAPITAL: '1 €',
    });
    await service.tryIssueInvoice(ORDER_ID);
    expect(callRpc.mock.calls[0][1].p_document.ind_snapshot).toMatchObject({
      seller: { capital: 'Capital social : 1 €' },
    });
  });

  // ── Avoir ────────────────────────────────────────────────────────────────
  const EXAMPLE = 'EXEMPLE-1001';
  /** Commande fictive de référence, facture F2026-000001 émise. */
  function invoiced(withCredit = false): World {
    const invoice = exampleInvoice();
    const credit = exampleCredit();
    return world({
      orders: [
        {
          ...world().orders[0],
          ...exampleOrder().order,
          ord_cst_id: 'CLIENT-EXEMPLE',
        },
      ],
      documents: [
        { ...invoice.doc },
        ...(withCredit ? [{ ...credit.doc }] : []),
      ] as unknown as Row[],
      invoiceLines: [
        ...invoice.lines.map((l) => ({ ...l, invl_inv_id: 'F2026-000001' })),
        ...(withCredit
          ? credit.lines.map((l) => ({ ...l, invl_inv_id: 'F2026-000002' }))
          : []),
      ] as unknown as Row[],
    });
  }
  const L2 = { lineId: 'F2026-000001-L002', quantity: 1 };

  describe('avoir', () => {
    it('partiel : montants de référence, facture citée, rien d’autre touché', async () => {
      const w = invoiced();
      const before = JSON.stringify(w.documents[0]);
      const { service, callRpc, mail, db } = makeService(w);
      await expect(
        service.issueCreditNote(EXAMPLE, creditInput({ lines: [L2] }), '7'),
      ).resolves.toEqual({
        number: 'F2026-000002',
        totalTtc: '-39.90',
        replayed: false,
      });
      const [rpc, params] = callRpc.mock.calls[0];
      expect(rpc).toBe('issue_credit_note_atomic');
      expect(params).toMatchObject({
        p_origin_inv_id: 'F2026-000001',
        p_invoice: {
          inv_total_ttc: '-39.90',
          inv_total_ht: '-33.25',
          inv_tva: '-6.65',
        },
        p_document: {
          ind_credited_lines: [L2],
          ind_created_by: '7',
          previous_count: 0,
          ind_snapshot: {
            credit: {
              originDate: '2026-12-24T09:30:00Z',
              settles: false,
              reason: 'pièce retournée',
              refundedOn: '2026-11-20',
              refundMeans: 'card',
            },
          },
        },
      });
      expect(JSON.stringify(w.documents[0])).toBe(before);
      expect(db.writes).toHaveLength(0);
      expect(mail.sendInvoice).not.toHaveBeenCalled();
    });

    it('même demande deux fois : même avoir, une seule émission', async () => {
      const { service, callRpc } = makeService(invoiced());
      const input = creditInput({ lines: [L2] });
      const first = await service.issueCreditNote(EXAMPLE, input);
      const second = await service.issueCreditNote(EXAMPLE, input);
      expect(second).toEqual({ ...first, replayed: true });
      expect(callRpc).toHaveBeenCalledTimes(1);
      await expect(
        service.issueCreditNote(EXAMPLE, { ...input, reason: 'autre motif' }),
      ).rejects.toBeInstanceOf(ConflictException);
      expect(callRpc).toHaveBeenCalledTimes(1);
    });

    it("clé d'un avoir partiel réutilisée pour un avoir total : refusée, pas « déjà servie »", async () => {
      const { service, callRpc } = makeService(invoiced());
      await service.issueCreditNote(EXAMPLE, creditInput({ lines: [L2] }));
      await expect(
        service.issueCreditNote(EXAMPLE, creditInput()),
      ).rejects.toBeInstanceOf(ConflictException);
      expect(callRpc).toHaveBeenCalledTimes(1);
    });

    it('avoir total demandé deux fois : même avoir', async () => {
      const { service, callRpc } = makeService(invoiced());
      const first = await service.issueCreditNote(EXAMPLE, creditInput());
      await expect(
        service.issueCreditNote(EXAMPLE, creditInput()),
      ).resolves.toEqual({ ...first, replayed: true });
      expect(callRpc).toHaveBeenCalledTimes(1);
    });

    it('partiel puis total : la facture est soldée, un de plus est refusé', async () => {
      const w = invoiced();
      const { service } = makeService(w);
      await service.issueCreditNote(EXAMPLE, creditInput({ lines: [L2] }));
      const rest = await service.issueCreditNote(
        EXAMPLE,
        creditInput({ idempotencyKey: '00000000-0000-4000-8000-0000000000bb' }),
      );
      expect(rest.totalTtc).toBe('-105.90');
      const sum = (k: string) =>
        w.documents.reduce((s, d) => s + Number(d[k]), 0);
      expect([
        sum('ind_total_ttc_cents'),
        sum('ind_total_ht_cents'),
        sum('ind_tva_cents'),
      ]).toEqual([0, 0, 0]);
      const billing = await service.getBilling(EXAMPLE);
      expect(billing.invoice).toMatchObject({ remainingTtc: '0.00' });
      expect(billing.invoice?.lines.map((l) => l.remainingQuantity)).toEqual([
        0, 0, 0,
      ]);
      expect(billing.creditNotes).toHaveLength(2);
      await expect(
        service.issueCreditNote(
          EXAMPLE,
          creditInput({
            idempotencyKey: '00000000-0000-4000-8000-0000000000cc',
          }),
        ),
      ).rejects.toBeInstanceOf(ConflictException);
    });

    it('un autre avoir passé entre-temps : relu et recalculé une fois', async () => {
      const w = invoiced();
      const { service, callRpc } = makeService(w);
      callRpc.mockImplementationOnce(async () => {
        w.documents.push({ ...exampleCredit().doc } as unknown as Row);
        return { data: null, error: { code: 'NB409', message: 'périmé' } };
      });
      const out = await service.issueCreditNote(EXAMPLE, creditInput());
      expect(callRpc).toHaveBeenCalledTimes(2);
      expect(callRpc.mock.calls[1][1].p_document.previous_count).toBe(1);
      expect(out.totalTtc).toBe('-105.90');
    });

    it.each([
      ['P0001', ConflictException],
      ['23505', ConflictException],
      ['08006', Error],
    ])('refus de la base %s : rendu, jamais un succès', async (code, type) => {
      const { service, callRpc } = makeService(invoiced());
      callRpc.mockResolvedValue({
        data: null,
        error: { code, message: 'non' },
      });
      await expect(
        service.issueCreditNote(EXAMPLE, creditInput()),
      ).rejects.toBeInstanceOf(type);
    });

    it.each<[string, () => World, Partial<CreditNoteInput>, unknown]>([
      ['sans facture', () => world(), {}, ConflictException],
      [
        'quantité au-delà de la facture',
        invoiced,
        { lines: [{ ...L2, quantity: 2 }] },
        ConflictException,
      ],
      [
        'remboursement daté dans le futur',
        invoiced,
        { refundedOn: '2999-01-01' },
        BadRequestException,
      ],
    ])('refusé : %s', async (_l, w, over, type) => {
      const current = w();
      const { service, callRpc } = makeService(current);
      await expect(
        service.issueCreditNote(
          String(current.orders[0].ord_id),
          creditInput(over),
        ),
      ).rejects.toBeInstanceOf(type);
      expect(callRpc).not.toHaveBeenCalled();
    });
  });

  // ── Page du compte et PDF : un client ne voit que ses documents ───────────
  it('facture et avoir émis restent figés : la commande modifiée ensuite ne change ni la page ni le PDF', async () => {
    const w = world();
    w.captures.push(captured(10990));
    const before = makeService(w).service;
    await before.tryIssueInvoice(ORDER_ID);
    await before.issueCreditNote(
      ORDER_ID,
      creditInput({ lines: [{ lineId: 'F2026-000001-L001', quantity: 1 }] }),
    );
    const rendered = async (s: OrderBillingService) => ({
      // `seller` hors document : vendeur du jour, pour le récapitulatif d'une
      // commande sans facture. Chaque document porte le sien.
      page: {
        ...(await s.findCustomerDocuments(ORDER_ID, '81500')),
        seller: 0,
      },
      invoice: (await s.renderPdf(ORDER_ID)).content.toString('latin1'),
      credit: (
        await s.renderPdf(ORDER_ID, { creditNumber: 'F2026-000002' })
      ).content.toString('latin1'),
    });
    const issued = await rendered(before);
    expect(issued.page.documents.map((d) => d.kind)).toEqual([
      'invoice',
      'credit_note',
    ]);
    const text = JSON.stringify(issued.page);
    for (const value of ['Léa Dupont', '1 rue X', '2 rue Y', '17/11/2026'])
      expect(text).toContain(value);

    // Acheteur, adresses, dates, moyen, montants, lignes, client, encaissement.
    const other = {
      firstName: 'Autre',
      lastName: 'Personne',
      address: '9 rue Changée',
      zipCode: '69001',
      city: 'Lyon',
      country: 'France',
    };
    Object.assign(w.orders[0], {
      ord_billing_snapshot: other,
      ord_shipping_snapshot: other,
      ord_date: '2026-12-20T09:00:00Z',
      ord_date_pay: '2026-12-21T09:00:00Z',
      ord_date_ship: '2026-12-22T09:00:00Z',
      ord_is_pay: '0',
      ord_ords_id: '2',
      ord_amount_ttc: '1.00',
      ord_shipping_fee_ttc: '1.00',
      ord_total_ttc: '2.00',
    });
    Object.assign(w.lines[0], {
      orl_pg_name: 'Autre pièce',
      orl_art_quantity: '9',
      orl_art_price_sell_unit_ttc: '1.00',
      orl_art_price_sell_ttc: '9.00',
    });
    Object.assign(w.customers[0], { cst_fname: 'Autre', cst_name: 'Personne' });
    w.captures.length = 0;
    w.adjustments.push({
      opa_ord_id: ORDER_ID,
      opa_kind: 'reduction',
      opa_amount_ttc_cents: 500,
      opa_reason: 'après coup',
    });

    // Service neuf, autre configuration : aucune mémoire de l'émission.
    const after = makeService(w, true, {
      ORDER_BILLING_SELLER_CAPITAL: '999 999 €',
    }).service;
    expect(await rendered(after)).toEqual(issued);
  });

  describe('documents du client', () => {
    it('propriétaire : facture et avoir, PDF de chacun', async () => {
      const { service } = makeService(invoiced(true));
      const out = await service.findCustomerDocuments(
        EXAMPLE,
        'CLIENT-EXEMPLE',
      );
      expect(out.invoice).toEqual({
        invoiceNumber: 'F2026-000001',
        issuedAt: '2026-12-24T09:30:00Z',
      });
      expect(out.documents.map((d) => [d.kind, d.number])).toEqual([
        ['invoice', 'F2026-000001'],
        ['credit_note', 'F2026-000002'],
      ]);
      const pdf = await service.renderPdf(EXAMPLE, {
        ownerCustomerId: 'CLIENT-EXEMPLE',
      });
      expect(pdf.filename).toBe('facture-F2026-000001.pdf');
      const credit = await service.renderPdf(EXAMPLE, {
        ownerCustomerId: 'CLIENT-EXEMPLE',
        creditNumber: 'F2026-000002',
      });
      expect(credit.filename).toBe('avoir-F2026-000002.pdf');
      expect(credit.content.toString('latin1')).toContain('F2026-000002');
    });

    it('second client : ni numéro, ni document, ni PDF', async () => {
      const { service, db } = makeService(invoiced(true));
      const out = await service.findCustomerDocuments(EXAMPLE, 'CLIENT-B');
      expect(out.invoice).toBeNull();
      expect(out.documents).toEqual([]);
      for (const creditNumber of [undefined, 'F2026-000001', 'F2026-000002']) {
        await expect(
          service.renderPdf(EXAMPLE, {
            ownerCustomerId: 'CLIENT-B',
            creditNumber,
          }),
        ).rejects.toBeInstanceOf(NotFoundException);
      }
      // La commande n'est pas à lui : les documents ne sont pas même lus.
      expect(db.from).not.toHaveBeenCalledWith('__invoice_document');
    });

    it("document d'un autre client sur sa propre commande : écarté", async () => {
      const w = invoiced(true);
      w.orders[0].ord_cst_id = 'CLIENT-B';
      const { service } = makeService(w);
      await expect(
        service.findCustomerDocuments(EXAMPLE, 'CLIENT-B'),
      ).resolves.toMatchObject({ invoice: null, documents: [] });
      await expect(
        service.renderPdf(EXAMPLE, { ownerCustomerId: 'CLIENT-B' }),
      ).rejects.toBeInstanceOf(NotFoundException);
    });

    it("avoir d'une autre commande : 404, même pour l'admin", async () => {
      const { service } = makeService(invoiced(true));
      await expect(
        service.renderPdf(EXAMPLE, { creditNumber: 'F2026-000099' }),
      ).rejects.toBeInstanceOf(NotFoundException);
      // Le numéro de la facture n'ouvre pas la route des avoirs.
      await expect(
        service.renderPdf(EXAMPLE, { creditNumber: 'F2026-000001' }),
      ).rejects.toBeInstanceOf(NotFoundException);
    });

    it('drapeau éteint : vendeur seul, aucune lecture', async () => {
      const { service, db } = makeService(invoiced(true), false);
      const out = await service.findCustomerDocuments(
        EXAMPLE,
        'CLIENT-EXEMPLE',
      );
      expect(out).toMatchObject({
        seller: { name: 'AUTO PIÈCES EQUIPEMENTS' },
        invoice: null,
        documents: [],
      });
      expect(db.from).not.toHaveBeenCalled();
    });

    it('commande sans facture : rien à afficher, PDF 404', async () => {
      const { service } = makeService(world());
      await expect(
        service.findCustomerDocuments(ORDER_ID, '81500'),
      ).resolves.toMatchObject({ invoice: null, documents: [] });
      await expect(
        service.renderPdf(ORDER_ID, { ownerCustomerId: '81500' }),
      ).rejects.toBeInstanceOf(NotFoundException);
    });
  });
});
