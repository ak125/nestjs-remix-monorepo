/**
 * Contrôle des champs du formulaire de message.
 *
 * Requêtes HTTP réelles sur `api/messages`, avec les vrais services et le vrai
 * filtre d'erreurs. Base en mémoire, clients fictifs.
 */
import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import request from 'supertest';

import { GlobalErrorFilter } from '../../src/modules/errors/filters/global-error.filter';
import { MessagesController } from '../../src/modules/messages/messages.controller';
import { MessagesService } from '../../src/modules/messages/messages.service';
import { MessageDataService } from '../../src/modules/messages/repositories/message-data.service';
import { OrdersService } from '../../src/modules/orders';
import { memoryDatabase } from '../helpers/memory-table';

const URL = '/api/messages';
const TABLE = '___xtr_msg';
const silent = { log: jest.fn(), warn: jest.fn(), error: jest.fn() };

/** Sans le constructeur : il exige la configuration de la base. */
function bare<T>(type: { prototype: object }, fields: object): T {
  return Object.assign(Object.create(type.prototype), {
    logger: silent,
    ...fields,
  }) as T;
}

describe('contrôle des champs du formulaire de message', () => {
  let app: INestApplication;
  let db: ReturnType<typeof memoryDatabase>;
  let emit: jest.Mock;

  beforeEach(async () => {
    db = memoryDatabase({
      [TABLE]: [
        {
          msg_id: 'MSG-A',
          msg_cst_id: 'client-a',
          msg_cnfa_id: null,
          msg_subject: 'Sujet A',
          msg_content: 'Texte A',
          msg_date: '2026-12-01T00:00:00.000Z',
        },
      ],
    });
    emit = jest.fn();
    const moduleRef = await Test.createTestingModule({
      controllers: [MessagesController],
      providers: [
        {
          provide: OrdersService,
          useValue: { checkOrderNumber: async () => undefined },
        },
        {
          provide: MessagesService,
          useValue: bare(MessagesService, {
            messageDataService: bare(MessageDataService, {
              supabase: db.client,
              tableName: TABLE,
            }),
            eventEmitter: { emit },
          }),
        },
      ],
    }).compile();
    app = moduleRef.createNestApplication({ logger: false });
    app.use((req: any, _res: unknown, next: () => void) => {
      const id = req.headers['x-test-client'];
      const equipe = id === 'equipe';
      req.isAuthenticated = () => Boolean(id);
      req.user = {
        id,
        level: equipe ? 7 : 1,
        isAdmin: equipe,
        authSource: equipe ? 'admin' : 'customer',
      };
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

  const post = (path: string, body: object, client = 'client-a') =>
    request(app.getHttpServer())
      .post(`${URL}${path}`)
      .set('x-test-client', client)
      .send(body);

  const send = (fields: object, client?: string) =>
    post(
      '',
      {
        customerId: 'client-a',
        subject: 'Sujet fictif',
        content: 'Texte fictif',
        ...fields,
      },
      client,
    );

  const expectRefused = (res: request.Response) => {
    expect(res.status).toBe(400);
    expect(JSON.stringify(res.body)).not.toMatch(/redirect|rule/i);
    expect(db.tables[TABLE]).toHaveLength(1);
    expect(emit).not.toHaveBeenCalled();
  };

  const RESERVED = [
    'REDIRECT_RULE',
    'redirect_rule',
    'Redirect_Rule',
    '  REDIRECT_RULE  ',
    '\tREDIRECT_RULE\n',
    '\xa0REDIRECT_RULE\u{200b}',
  ];

  it.each(RESERVED)('sujet réservé au site : refus (%j)', async (subject) => {
    expectRefused(await send({ subject }));
  });

  it("sujet réservé au site : même refus pour l'équipe", async () => {
    expectRefused(await send({ subject: 'REDIRECT_RULE' }, 'equipe'));
  });

  it.each([[{ a: 1 }], [['a']]])(
    "sujet ou texte qui n'est pas du texte : refus (%j)",
    async (value) => {
      expectRefused(await send({ subject: value }));
      expectRefused(await send({ content: value }));
    },
  );

  const RECORDS = [
    '{"type":"essai","titre":"Essai"}',
    ' \n {"type": "essai"} \n ',
    '{}',
    '[{"type":"essai"}]',
    '[[{"type":"essai"}]]',
  ];

  it.each(RECORDS)('texte au format JSON : refus (%j)', async (content) => {
    expectRefused(await send({ content }));
    expectRefused(await send({ content }, 'equipe'));
    expectRefused(await post('/MSG-A/reply', { content }));
    expectRefused(
      await post('/MSG-A/reply', { content, userId: 'client-a' }, 'equipe'),
    );
  });

  it('le refus est le même pour le sujet et pour le texte', async () => {
    const subject = await send({ subject: 'REDIRECT_RULE' });
    const content = await send({ content: '{}' });
    expect([subject.status, content.status]).toEqual([400, 400]);
    expect(subject.body.message).toBe(content.body.message);
  });

  const ORDINARY = [
    'Bonjour, où en est ma commande ?',
    'Le code affiché est {P0301}, que faire ?',
    'if (a) { return "b"; }',
    'Voici le retour : {"code":"P0301"} merci',
    '{ filtre à huile }',
    '[Urgent] pièce reçue cassée',
    '[1]',
    '42',
    'REDIRECT_RULE',
  ];

  it.each(ORDINARY)('message ordinaire : enregistré (%j)', async (content) => {
    const res = await send({ content });
    expect(res.status).toBe(201);
    expect(db.tables[TABLE][1]).toMatchObject({
      msg_cst_id: 'client-a',
      msg_subject: 'Sujet fictif',
      msg_content: content,
    });
    expect(emit).toHaveBeenCalledTimes(1);

    const reply = await post('/MSG-A/reply', { content });
    expect(reply.status).toBe(201);
    expect(db.tables[TABLE][2]).toMatchObject({
      msg_subject: 'Re: Sujet A',
      msg_content: content,
    });
  });

  it('sujet ordinaire qui contient un mot réservé : enregistré', async () => {
    const res = await send({ subject: 'Question sur REDIRECT_RULE' });
    expect(res.status).toBe(201);
  });
});
