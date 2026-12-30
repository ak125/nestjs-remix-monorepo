/**
 * Contrôle du numéro de commande saisi.
 *
 * Requêtes HTTP réelles sur `api/support/claims` et `api/messages`, avec les
 * vrais services et le vrai filtre d'erreurs. Base en mémoire, clients et
 * commandes fictifs.
 */
import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { TABLES } from '@repo/database-types';
import request from 'supertest';

import { PermissionsService } from '../../src/auth/permissions.service';
import { GlobalErrorFilter } from '../../src/modules/errors/filters/global-error.filter';
import { MessagesController } from '../../src/modules/messages/messages.controller';
import { MessagesService } from '../../src/modules/messages/messages.service';
import { MessageDataService } from '../../src/modules/messages/repositories/message-data.service';
import { OrdersService } from '../../src/modules/orders/services/orders.service';
import { normalizeOrderId } from '../../src/modules/payments/utils/normalize-order-id';
import { ClaimController } from '../../src/modules/support/controllers/claim.controller';
import { ClaimService } from '../../src/modules/support/services/claim.service';

type Row = Record<string, unknown>;

const CLAIMS = '__claims';
const URL = '/api/support/claims';
const MESSAGES = '/api/messages';
/** Nom écrit en dur par `MessageDataService`. */
const MESSAGE_TABLE = '___xtr_msg';

const messageRow = (id: string, customerId: string, staffId: string): Row => ({
  msg_id: id,
  msg_cst_id: customerId,
  msg_cnfa_id: staffId,
  msg_subject: `Sujet ${id}`,
  msg_date: '2026-12-01T00:00:00.000Z',
});

const claimRow = (id: string, customerId: string): Row => ({
  clm_id: id,
  clm_customer_id: customerId,
  clm_status: 'open',
  clm_title: `Titre ${id}`,
  clm_timeline: [],
  clm_created_at: '2026-12-01T00:00:00.000Z',
  clm_updated_at: '2026-12-01T00:00:00.000Z',
});

/** Base en mémoire : `panne` nomme une table dont la lecture échoue. */
function fakeDatabase() {
  const state = {
    panne: undefined as string | undefined,
    inserted: [] as Row[],
    updated: [] as Row[],
    tables: {
      [TABLES.xtr_order]: [
        { ord_id: 'ORD-1700000000000-1', ord_cst_id: 'client-a' },
        { ord_id: '278383', ord_cst_id: 'client-a' },
        { ord_id: 'ORD-1700000000000-2', ord_cst_id: 'client-b' },
        { ord_id: 'ORD-1700000000000-3', ord_cst_id: null },
        { ord_id: 'ORD-1700000000000-4', ord_cst_id: '' },
      ] as Row[],
      [CLAIMS]: [claimRow('CLM-A', 'client-a'), claimRow('CLM-B', 'client-b')],
      [MESSAGE_TABLE]: [
        messageRow('MSG-A', 'client-a', 'client-b'),
        messageRow('MSG-B', 'client-b', '1'),
      ],
    } as Record<string, Row[]>,
  };
  const from = (table: string) => {
    let rows = state.tables[table] ?? [];
    let patch: Row | undefined;
    const result = () => {
      if (state.panne === table) {
        return { data: null, error: { code: '08006', message: 'panne-test' } };
      }
      if (patch) state.updated.push(patch);
      return { data: rows, error: null };
    };
    const one = (absent: unknown) => {
      const { data, error } = result();
      if (error) return { data: null, error };
      return data?.[0]
        ? { data: data[0], error: null }
        : { data: null, error: absent };
    };
    const builder = {
      select: () => builder,
      order: () => builder,
      eq: (column: string, value: unknown) => {
        rows = rows.filter((row) => row[column] === value);
        return builder;
      },
      insert: (row: Row) => {
        state.inserted.push(row);
        rows = [row];
        return builder;
      },
      update: (row: Row) => {
        patch = row;
        return builder;
      },
      single: async () => one({ code: 'PGRST116', message: 'aucune ligne' }),
      maybeSingle: async () => one(null),
      then: (resolve: (value: unknown) => unknown) => resolve(result()),
    };
    return builder;
  };
  return { state, supabase: { from } };
}

const silent = { log: jest.fn(), warn: jest.fn(), error: jest.fn() };

/** Sans le constructeur : il exige la configuration de la base. */
function bare<T>(type: { prototype: object }, fields: object): T {
  const instance = Object.create(type.prototype);
  for (const [key, value] of Object.entries({ logger: silent, ...fields })) {
    Object.defineProperty(instance, key, { value });
  }
  return instance as T;
}

describe('contrôle du numéro de commande saisi', () => {
  let app: INestApplication;
  let db: ReturnType<typeof fakeDatabase>;
  let notifyClaimOpened: jest.Mock;
  let emit: jest.Mock;

  beforeEach(async () => {
    db = fakeDatabase();
    notifyClaimOpened = jest.fn(async () => undefined);
    emit = jest.fn();
    const { supabase } = db;
    const moduleRef = await Test.createTestingModule({
      controllers: [ClaimController, MessagesController],
      providers: [
        PermissionsService,
        { provide: OrdersService, useValue: bare(OrdersService, { supabase }) },
        {
          provide: ClaimService,
          useValue: bare(ClaimService, {
            supabase,
            TABLE: CLAIMS,
            notificationService: { notifyClaimOpened },
          }),
        },
        {
          provide: MessagesService,
          useValue: bare(MessagesService, {
            messageDataService: bare(MessageDataService, {
              supabase,
              tableName: MESSAGE_TABLE,
            }),
            eventEmitter: { emit },
          }),
        },
      ],
    }).compile();
    app = moduleRef.createNestApplication({ logger: false });
    app.use((req: any, _res: unknown, next: () => void) => {
      const id = req.headers['x-test-client'];
      req.isAuthenticated = () => Boolean(id);
      const equipe = id === 'equipe';
      req.user = id
        ? {
            id,
            email: `${id}@example.test`,
            firstName: 'Essai',
            level: equipe ? 7 : 1,
            isAdmin: equipe,
            authSource: equipe ? 'admin' : 'customer',
          }
        : undefined;
      next();
    });
    app.useGlobalFilters(
      new GlobalErrorFilter({
        logError: async () => undefined,
        handle404: async () => ({ shouldRedirect: false }),
      } as never),
    );
    await app.init();
  });

  afterEach(() => app.close());

  const submit = (fields: object, client = 'client-a') =>
    request(app.getHttpServer())
      .post(URL)
      .set('x-test-client', client)
      .send({
        type: 'other',
        title: 'Titre fictif',
        description: 'Description fictive assez longue',
        expectedResolution: 'Échange du produit',
        ...fields,
      });

  /** Réponse complète, moins l'heure. */
  const answer = (res: request.Response) => {
    const { timestamp, ...body } = res.body;
    return { status: res.status, type: res.type, body };
  };

  const expectNothingDone = () => {
    expect(db.state.inserted).toEqual([]);
    expect(notifyClaimOpened).not.toHaveBeenCalled();
    expect(emit).not.toHaveBeenCalled();
  };

  it.each([
    ['absent', {}],
    ['nul', { orderId: null }],
    ['vide', { orderId: '' }],
    ['espaces', { orderId: '   ' }],
  ])('dépôt accepté : numéro %s', async (_label, fields) => {
    const res = await submit(fields);
    expect(res.status).toBe(201);
    expect(db.state.inserted).toHaveLength(1);
    expect(db.state.inserted[0]).toMatchObject({
      clm_customer_id: 'client-a',
      clm_order_id: null,
    });
    expect(notifyClaimOpened).toHaveBeenCalledTimes(1);
  });

  it.each([
    ['ORD-1700000000000-1', 'ORD-1700000000000-1'],
    ['278383', '278383'],
    [278383, '278383'],
    ['  278383 ', '278383'],
  ])('dépôt accepté : numéro « %s »', async (orderId, stored) => {
    const res = await submit({ orderId });
    expect(res.status).toBe(201);
    expect(res.body.orderId).toBe(stored);
    expect(db.state.inserted).toHaveLength(1);
    expect(db.state.inserted[0].clm_order_id).toBe(stored);
    expect(normalizeOrderId(stored)).toBe(stored);
  });

  it.each([
    ['cas 1', { orderId: 'ORD-1700000000000-2' }],
    ['cas 2', { orderId: 'ORD-1700000000000-3' }],
    ['cas 3', { orderId: 'ORD-1700000000000-4' }],
    ['cas 4', { orderId: 'ORD-1700000000000-2', customerId: 'client-b' }],
    ['cas 5', { orderId: ['ORD-1700000000000-2'] }],
    ['cas 6', { orderId: { eq: 'ORD-1700000000000-2' } }],
    ['cas 7', { orderId: true }],
  ])('réponse unique : %s', async (_label, fields) => {
    const reference = await submit({ orderId: 'ORD-1700000000000-999' });
    const res = await submit(fields);

    expect(reference.status).toBe(404);
    expect(reference.body).toMatchObject({
      field: 'orderId',
      message:
        'Nous ne pouvons pas associer ce numéro de commande à votre compte. ' +
        'Vérifiez-le ou laissez le champ vide.',
    });
    expect(answer(res)).toEqual(answer(reference));
    expectNothingDone();
  });

  it('panne de lecture : erreur claire, rien de fait', async () => {
    db.state.panne = TABLES.xtr_order;
    const res = await submit({ orderId: 'ORD-1700000000000-1' });
    expect(res.status).toBe(503);
    expect(res.body.message).toBe(
      "Votre numéro de commande n'a pas pu être vérifié. " +
        'Réessayez dans quelques minutes.',
    );
    expect(JSON.stringify(res.body)).not.toContain('panne-test');
    expectNothingDone();
  });

  it('panne de lecture : un dépôt sans numéro reste accepté', async () => {
    db.state.panne = TABLES.xtr_order;
    expect((await submit({})).status).toBe(201);
  });

  const get = (path: string) =>
    request(app.getHttpServer()).get(path).set('x-test-client', 'client-a');

  it.each(['', '?customerId=client-b', '?customerId='])(
    'liste « %s »',
    async (query) => {
      const res = await get(`${URL}${query}`);
      expect(res.status).toBe(200);
      expect(res.body.map((claim: { id: string }) => claim.id)).toEqual([
        'CLM-A',
      ]);
    },
  );

  it.each(['client-a', 'equipe'])(
    'liste : panne de lecture signalée, pas une liste vide (%s)',
    async (session) => {
      const list = () =>
        request(app.getHttpServer()).get(URL).set('x-test-client', session);

      db.state.panne = CLAIMS;
      const failed = await list();
      expect(failed.status).toBe(500);
      expect(failed.body.message).toBe('Lecture des réclamations impossible');
      expect(JSON.stringify(failed.body)).not.toMatch(/panne-test|__claims/);

      db.state.panne = undefined;
      db.state.tables[CLAIMS] = [];
      const empty = await list();
      expect(empty.status).toBe(200);
      expect(empty.body).toEqual([]);
    },
  );

  /** Réponse complète, l'identifiant demandé remplacé par une marque. */
  const answerFor = (res: request.Response, id: string) =>
    JSON.parse(JSON.stringify(answer(res)).split(id).join('<id>'));

  it('lecture : réponse unique', async () => {
    expect((await get(`${URL}/CLM-A`)).body.id).toBe('CLM-A');
    const reference = await get(`${URL}/CLM-X`);
    const res = await get(`${URL}/CLM-B`);
    expect(reference.status).toBe(404);
    expect(answerFor(res, 'CLM-B')).toEqual(answerFor(reference, 'CLM-X'));
  });

  it.each([{ rating: 5 }, { rating: 99 }, {}])(
    'satisfaction : réponse unique (%j)',
    async (body) => {
      const rate = (id: string) =>
        request(app.getHttpServer())
          .post(`${URL}/${id}/satisfaction`)
          .set('x-test-client', 'client-a')
          .send(body);
      const reference = await rate('CLM-X');
      const res = await rate('CLM-B');
      expect(reference.status).toBe(404);
      expect(answerFor(res, 'CLM-B')).toEqual(answerFor(reference, 'CLM-X'));
      expect(db.state.updated).toEqual([]);
    },
  );

  describe('messages', () => {
    const send = (fields: object, client = 'client-a') =>
      request(app.getHttpServer())
        .post(MESSAGES)
        .set('x-test-client', client)
        .send({ subject: 'Sujet fictif', content: 'Texte fictif', ...fields });

    const act = (verb: 'put' | 'post', path: string, client: string) =>
      request(app.getHttpServer())
        [verb](`${MESSAGES}/${path}`)
        .set('x-test-client', client)
        .send({ content: 'Texte fictif', userId: 'client-a' });

    /** Expéditeur et destinataire de l'événement « message créé ». */
    const created = () =>
      emit.mock.calls
        .filter(([name]) => name === 'message.created')
        .map(([, { senderId, recipientId }]) => ({ senderId, recipientId }));

    it('marquer lu : réponse unique', async () => {
      const reference = await act('put', 'MSG-X/read', 'client-a');
      const res = await act('put', 'MSG-B/read', 'client-a');
      expect(reference.status).toBe(404);
      expect(reference.body.message).toBe('Message non trouvé');
      expect(answerFor(res, 'MSG-B')).toEqual(answerFor(reference, 'MSG-X'));
      expect(db.state.updated).toEqual([]);
      expect(emit).not.toHaveBeenCalled();
    });

    it('marquer lu : accepté', async () => {
      expect((await act('put', 'MSG-A/read', 'client-a')).status).toBe(200);
      expect(db.state.updated).toEqual([{ msg_open: 1 }]);
    });

    it.each([
      ['absent', {}],
      ['cas 1', { staffId: 'client-b' }],
      ['cas 2', { staffId: 'client-b', senderId: 'client-b' }],
    ])('expéditeur tiré de la session : %s', async (_label, fields) => {
      expect((await send(fields)).status).toBe(201);
      expect(db.state.inserted).toHaveLength(1);
      expect(db.state.inserted[0]).toMatchObject({
        msg_cst_id: 'client-a',
        msg_cnfa_id: null,
      });
      expect(created()).toEqual([
        { senderId: 'client-a', recipientId: 'client-a' },
      ]);
    });

    it('réponse : expéditeur tiré de la session', async () => {
      expect((await act('post', 'MSG-A/reply', 'client-a')).status).toBe(201);
      expect(created()).toEqual([
        { senderId: 'client-a', recipientId: 'client-a' },
      ]);
    });

    it.each([
      [undefined, null],
      ['', null],
      ['   ', null],
      ['ORD-1700000000000-1', 'ORD-1700000000000-1'],
      [278383, '278383'],
      ['  278383 ', '278383'],
    ])('envoi accepté : numéro « %s »', async (orderId, stored) => {
      expect((await send({ orderId })).status).toBe(201);
      expect(db.state.inserted).toHaveLength(1);
      expect(db.state.inserted[0].msg_ord_id).toBe(stored);
    });

    /** Réponse complète, moins l'adresse demandée. */
    const sameRule = (res: request.Response, url: string) =>
      JSON.parse(JSON.stringify(answer(res)).split(url).join('<url>'));

    it.each([
      ['absent', 'ORD-1700000000000-999'],
      ['cas 1', 'ORD-1700000000000-2'],
      ['cas 2', 'ORD-1700000000000-3'],
      ['cas 3', 'ORD-1700000000000-4'],
      ['cas 4', ['ORD-1700000000000-2']],
      ['cas 5', { eq: 'ORD-1700000000000-2' }],
      ['cas 6', true],
    ])('même refus que les réclamations : %s', async (_label, orderId) => {
      const reference = await submit({ orderId: 'ORD-1700000000000-999' });
      const res = await send({ orderId });
      expect(res.status).toBe(404);
      expect(sameRule(res, MESSAGES)).toEqual(sameRule(reference, URL));
      expectNothingDone();
    });

    it('même panne que les réclamations, rien de fait', async () => {
      db.state.panne = TABLES.xtr_order;
      const orderId = 'ORD-1700000000000-1';
      const reference = await submit({ orderId });
      const res = await send({ orderId });
      expect(res.status).toBe(503);
      expect(sameRule(res, MESSAGES)).toEqual(sameRule(reference, URL));
      expectNothingDone();
    });

    it('équipe : envoi inchangé', async () => {
      const res = await send(
        {
          customerId: 'client-a',
          staffId: '7',
          senderId: 'client-b',
          orderId: 'ORD-1700000000000-2',
        },
        'equipe',
      );
      expect(res.status).toBe(201);
      expect(db.state.inserted[0]).toMatchObject({
        msg_cst_id: 'client-a',
        msg_cnfa_id: '7',
        msg_ord_id: 'ORD-1700000000000-2',
      });
      expect(created()).toEqual([{ senderId: '7', recipientId: 'client-a' }]);
    });

    it('équipe : réponse inchangée', async () => {
      expect((await act('post', 'MSG-A/reply', 'equipe')).status).toBe(201);
      expect(created()).toEqual([
        { senderId: 'client-b', recipientId: 'client-a' },
      ]);
    });
  });
});
