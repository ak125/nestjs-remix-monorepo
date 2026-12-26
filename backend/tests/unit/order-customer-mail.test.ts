/**
 * Mandat CG — « Écrire au client » : modèles, aperçu signé, envoi, traces,
 * routes. Base, transport et encaissement sont des doubles en mémoire ; le
 * transport est le jsonTransport de nodemailer, aucun mail ne quitte le test.
 */
import 'reflect-metadata';
import { RequestMethod, type INestApplication } from '@nestjs/common';
import { PATH_METADATA, METHOD_METADATA } from '@nestjs/common/constants';
import { ConfigService } from '@nestjs/config';
import { EVENT_LISTENER_METADATA } from '@nestjs/event-emitter/dist/constants';
import { Test } from '@nestjs/testing';
import { TABLES } from '@repo/database-types';
import request from 'supertest';
import { AuthenticatedGuard } from '@auth/authenticated.guard';
import { PermissionsGuard } from '@auth/guards/permissions.guard';
import { PermissionsService } from '../../src/auth/permissions.service';
import { REQUIRE_PERMISSION_KEY } from '../../src/auth/decorators/require-permission.decorator';
import {
  MailService,
  customerMessageFragment,
  isMailProvenUnsent,
} from '../../src/services/mail.service';
import {
  CUSTOMER_MAIL_TEMPLATES,
  buildAllCustomerMails,
  buildCustomerMail,
} from '../../src/modules/orders/services/customer-mail-templates';
import { OrderBillingService } from '../../src/modules/orders/services/order-billing.service';
import { OrderCustomerMailService } from '../../src/modules/orders/services/order-customer-mail.service';
import { OrderCustomerMailController } from '../../src/modules/orders/controllers/order-customer-mail.controller';
import { OrderAuditListener } from '../../src/modules/orders/listeners/order-audit.listener';
import { OrderEmailListener } from '../../src/modules/orders/listeners/order-email.listener';
import { ORDER_EVENTS } from '../../src/modules/orders/events/order.events';

type Op = { method: string; args: unknown[] };
type Call = { table: string; ops: Op[] };

const ORDER_ID = 'ORD-TEST-CG';
const GUARDS_METADATA = '__guards__';

const CTX = {
  orderId: ORDER_ID,
  orderDate: '2026-11-17T10:30:00Z',
  customerFirstName: 'Léa',
  customerLastName: 'Test',
  lines: [
    {
      name: 'Disque de frein',
      brand: 'MARQUE-TEST',
      reference: 'REF 123',
      quantity: '2',
    },
  ],
};

function fakeDb(opts: {
  order?: Record<string, unknown> | null;
  customer?: Record<string, unknown> | null;
  lines?: Array<Record<string, unknown>>;
  audit?: Array<Record<string, unknown>>;
  msgInsertError?: { code?: string; message: string };
  auditInsertError?: { message: string };
}) {
  const calls: Call[] = [];
  const msgs = new Map<string, Record<string, unknown>>();
  const audit: Array<Record<string, unknown>> = [...(opts.audit ?? [])];

  function resolve(table: string, ops: Op[]) {
    const first = ops[0];
    if (table === TABLES.xtr_msg && first.method === 'insert') {
      const row = first.args[0] as Record<string, unknown>;
      if (opts.msgInsertError)
        return { data: null, error: opts.msgInsertError };
      if (msgs.has(String(row.msg_id))) {
        return {
          data: null,
          error: { code: '23505', message: 'duplicate key value' },
        };
      }
      msgs.set(String(row.msg_id), row);
      return { data: null, error: null };
    }
    if (table === TABLES.xtr_msg && first.method === 'delete') {
      const eq = ops.find((o) => o.method === 'eq');
      msgs.delete(String(eq?.args[1]));
      return { data: null, error: null };
    }
    if (table === TABLES.xtr_msg && first.method === 'select') {
      const ids = (ops.find((o) => o.method === 'in')?.args[1] ??
        []) as string[];
      return {
        data: ids.filter((i) => msgs.has(i)).map((i) => msgs.get(i)),
        error: null,
      };
    }
    if (table === '__admin_audit_log' && first.method === 'insert') {
      if (opts.auditInsertError) {
        return { data: null, error: opts.auditInsertError };
      }
      audit.push({
        ...(first.args[0] as Record<string, unknown>),
        aal_created_at: '2026-11-18T14:00:00Z',
      });
      return { data: null, error: null };
    }
    if (table === '__admin_audit_log' && first.method === 'select') {
      const actions = ops.flatMap((o) =>
        o.args[0] === 'aal_action' ? [o.args[1]].flat() : [],
      );
      return {
        data: [...audit]
          .reverse()
          .filter((r) => actions.includes(r.aal_action as string)),
        error: null,
      };
    }
    if (table === TABLES.xtr_order) {
      return { data: opts.order ?? null, error: null };
    }
    if (table === TABLES.xtr_customer) {
      return { data: opts.customer ?? null, error: null };
    }
    if (table === TABLES.xtr_order_line) {
      return { data: opts.lines ?? [], error: null };
    }
    throw new Error(`table inattendue ${table}`);
  }

  const from = jest.fn((table: string) => {
    const ops: Op[] = [];
    calls.push({ table, ops });
    const chain: Record<string, unknown> = {};
    for (const m of [
      'select',
      'insert',
      'delete',
      'eq',
      'in',
      'order',
      'limit',
    ]) {
      chain[m] = (...args: unknown[]) => {
        ops.push({ method: m, args });
        return chain;
      };
    }
    const done = () => Promise.resolve(resolve(table, ops));
    chain.single = () => done();
    chain.maybeSingle = () => done();
    chain.then = (f: (v: unknown) => unknown, r?: (e: unknown) => unknown) =>
      done().then(f, r);
    return chain;
  });
  return { client: { from }, calls, msgs, audit };
}

function inject(target: object, client: unknown) {
  Object.defineProperty(target, 'supabase', {
    value: client,
    configurable: true,
  });
}

function mailService(env: Record<string, string>) {
  const mail = new MailService({ get: (k: string) => env[k] } as never);
  const transporter = (
    mail as unknown as {
      transporter: {
        sendMail: (m: unknown) => Promise<{ message: string }>;
      } | null;
    }
  ).transporter;
  const sent: Array<Record<string, unknown>> = [];
  if (transporter) {
    const real = transporter.sendMail.bind(transporter);
    transporter.sendMail = async (m: unknown) => {
      const info = await real(m);
      sent.push(JSON.parse(info.message));
      return info;
    };
  }
  return { mail, sent };
}

const TEST_TRANSPORT = {
  MAIL_TEST_TRANSPORT: 'true',
  // Identifiants factices : le transport d'essai reste prioritaire.
  GMAIL_CLIENT_ID: 'x',
  GMAIL_CLIENT_SECRET: 'x',
  GMAIL_REFRESH_TOKEN: 'x',
};

const ORDER = {
  ord_id: ORDER_ID,
  ord_ords_id: '2',
  ord_cst_id: '900001',
  ord_date: '2026-11-17T10:30:00Z',
};
const CUSTOMER = {
  cst_mail: 'client@example.test',
  cst_fname: 'Léa',
  cst_name: "O'Test <b>",
};
const LINES = [
  {
    orl_pg_name: 'Disque de frein',
    orl_pm_name: 'MARQUE-TEST',
    orl_art_ref: 'REF 123',
    orl_art_quantity: '2',
  },
];

function setup(
  env: Record<string, string> = TEST_TRANSPORT,
  db: Parameters<typeof fakeDb>[0] = {},
) {
  const { mail, sent } = mailService(env);
  const billing = {
    paymentVoid: jest.fn(
      async (): Promise<{ enabled: boolean; paymentVoid: unknown }> => ({
        enabled: false,
        paymentVoid: null,
      }),
    ),
  };
  const config = {
    get: jest.fn((k: string): string | undefined =>
      k === 'SESSION_SECRET' ? 'secret-factice-de-test' : undefined,
    ),
  };
  const service = new OrderCustomerMailService(
    mail,
    billing as unknown as OrderBillingService,
    config as unknown as ConfigService,
  );
  const state = { order: ORDER, customer: CUSTOMER, lines: LINES, ...db };
  const fake = fakeDb(state);
  inject(service, fake.client);
  const proven = (state: 'cancelled' | 'refunded') =>
    billing.paymentVoid.mockResolvedValue({
      enabled: true,
      paymentVoid: { state, label: '', checkedAt: null, source: 'manual' },
    });
  return { service, mail, sent, db: fake, state, billing, config, proven };
}
type Site = ReturnType<typeof setup>;

const TEXT = {
  template: 'free' as const,
  subject: `Votre commande ${ORDER_ID}`,
  body: "Bonjour,\n\nLigne 1 <script>\nLigne 2\n\nCordialement,\nL'équipe AutoMecanik",
};
type Text = Parameters<OrderCustomerMailService['preview']>[1];

async function tokenFor(s: Site, text: Text = TEXT, actor = '42') {
  const { previewToken } = await s.service.preview(ORDER_ID, text, actor);
  if (!previewToken) throw new Error('jeton attendu');
  return previewToken;
}
async function previewAndSend(s: Site, text: Text = TEXT) {
  const previewToken = await tokenFor(s, text);
  return s.service.send(ORDER_ID, { ...text, previewToken }, '42');
}
/** Remplace la remise du message par une erreur de transport. */
function transportFails(s: Site, error: object) {
  const sendMail = jest
    .fn()
    .mockRejectedValue(Object.assign(new Error('essai'), error));
  (s.mail as unknown as { transporter: unknown }).transporter = { sendMail };
  return sendMail;
}
const nothingLeft = (s: Site) => {
  expect(s.sent).toHaveLength(0);
  expect(s.db.msgs.size).toBe(0);
  expect(s.db.audit).toHaveLength(0);
};

describe('modèles « Écrire au client »', () => {
  const all = buildAllCustomerMails(CTX);
  const bodyOf = (t: (typeof CUSTOMER_MAIL_TEMPLATES)[number]) =>
    buildCustomerMail(t, CTX).body;

  it('six modèles, tous avec un passage à compléter sauf la demande de précision', () => {
    expect(all.map((t) => t.template)).toEqual([
      'cancel-payment-voided',
      'cancel-refunded',
      'cancel-payment-to-specify',
      'stock-out-equivalent',
      'ask-vehicle-or-reference',
      'free',
    ]);
    expect(
      all
        .filter((t) => !t.body.includes('[À COMPLÉTER'))
        .map((t) => t.template),
    ).toEqual(['ask-vehicle-or-reference']);
  });

  it('aucun texte ne suppose une carte, un remboursement intégral, un montant ou un lien', () => {
    for (const t of all) {
      const text = `${t.subject}\n${t.body}`;
      expect(text).not.toMatch(/https?:|sur votre carte|intégralement/);
      expect(text).not.toMatch(/\d+,\d{2} €/);
    }
  });

  it('annulation : le motif et le montant remboursé restent à écrire', () => {
    expect(bodyOf('cancel-payment-voided')).toContain(
      'Votre paiement a été annulé avant encaissement : aucun montant ne sera prélevé.',
    );
    expect(bodyOf('cancel-payment-voided')).toContain('Motif : [À COMPLÉTER');
    expect(bodyOf('cancel-refunded')).toContain(
      'Un remboursement de [À COMPLÉTER : montant remboursé, lu dans Paybox]',
    );
  });

  it('rappel de commande : date de Paris, lignes, références', () => {
    expect(bodyOf('ask-vehicle-or-reference')).toContain(
      `Votre commande n° ${ORDER_ID} du 17/11/2026 :\n- 2 × Disque de frein MARQUE-TEST, réf. REF 123`,
    );
  });

  it('client sans nom, date illisible, commande sans ligne : rien d’inventé', () => {
    const mail = buildCustomerMail('ask-vehicle-or-reference', {
      orderId: ORDER_ID,
      orderDate: 'n/a',
      customerFirstName: null,
      customerLastName: ' ',
      lines: [],
    });
    expect(mail.body).toMatch(/^Bonjour,\n/);
    expect(mail.body).toContain('[À COMPLÉTER : date de la commande]');
    expect(mail.body).toContain('[À COMPLÉTER : pièces commandées]');
  });

  it('texte brut → paragraphes échappés', () => {
    expect(customerMessageFragment('a <b>\r\nc\n\n\nd & "e"')).toMatch(
      /^<p [^>]+>a &lt;b&gt;<br>c<\/p>\n<p [^>]+>d &amp; &quot;e&quot;<\/p>$/,
    );
  });
});

describe('preuve de paiement', () => {
  const VOIDED = { ...TEXT, template: 'cancel-payment-voided' as const };
  const REFUNDED = { ...TEXT, template: 'cancel-refunded' as const };

  it.each([
    [
      null,
      'cancel-payment-to-specify',
      ['cancel-payment-voided', 'cancel-refunded'],
    ],
    ['cancelled', 'cancel-payment-voided', ['cancel-refunded']],
    ['refunded', 'cancel-refunded', ['cancel-payment-voided']],
  ] as const)(
    'état enregistré %s : après annulation, modèle %s ; bloqués : %s',
    async (state, suggested, blocked) => {
      const s = setup();
      if (state) s.proven(state);
      const composer = await s.service.getComposer(ORDER_ID);
      expect(composer.cancellationTemplate).toBe(suggested);
      expect(
        composer.templates
          .filter((t) => t.blockedReason)
          .map((t) => t.template),
      ).toEqual(blocked);
    },
  );

  it('modèle affirmatif sans preuve : aperçu et envoi refusés', async () => {
    const s = setup();
    for (const text of [VOIDED, REFUNDED]) {
      await expect(
        s.service.preview(ORDER_ID, text, '42'),
      ).rejects.toMatchObject({ status: 409 });
    }
    s.proven('cancelled');
    const previewToken = await tokenFor(s, VOIDED);
    // L'état change entre l'aperçu et l'envoi : relu, donc refusé.
    s.proven('refunded');
    await expect(
      s.service.send(ORDER_ID, { ...VOIDED, previewToken }, '42'),
    ).rejects.toMatchObject({ status: 409 });
    nothingLeft(s);
  });

  it('état d’encaissement illisible : modèles affirmatifs bloqués, motif dit, les autres restent', async () => {
    const s = setup();
    s.billing.paymentVoid.mockRejectedValue(new Error('lecture impossible'));
    const { templates, cancellationTemplate } =
      await s.service.getComposer(ORDER_ID);
    expect(cancellationTemplate).toBe('cancel-payment-to-specify');
    expect(templates[0].blockedReason).toContain('lecture impossible');
    expect(templates[3].blockedReason).toBeNull();
    await expect(tokenFor(s)).resolves.toEqual(expect.any(String));
  });
});

describe('modèle d’annulation, commande non annulée', () => {
  const PENDING = { order: { ...ORDER, ord_ords_id: '3' } };
  const CANCELLATION = [
    'cancel-payment-voided',
    'cancel-refunded',
    'cancel-payment-to-specify',
  ] as const;
  const refused = {
    status: 409,
    message: expect.stringContaining("Cette commande n'est pas annulée"),
  };

  it('sans état de paiement : les trois refusés à l’aperçu, les autres restent', async () => {
    const s = setup(TEST_TRANSPORT, PENDING);
    for (const template of CANCELLATION) {
      await expect(
        s.service.preview(ORDER_ID, { ...TEXT, template }, '42'),
      ).rejects.toMatchObject(refused);
    }
    const { templates } = await s.service.getComposer(ORDER_ID);
    expect(
      templates.filter((t) => t.blockedReason).map((t) => t.template),
    ).toEqual([...CANCELLATION]);
    await expect(tokenFor(s)).resolves.toEqual(expect.any(String));
    nothingLeft(s);
  });

  it.each([
    ['cancelled', 'cancel-payment-voided'],
    ['refunded', 'cancel-refunded'],
  ] as const)(
    'payée, statut non annulé, état « %s » enregistré : %s permis',
    async (state, template) => {
      const s = setup(TEST_TRANSPORT, PENDING);
      s.proven(state);
      await expect(tokenFor(s, { ...TEXT, template })).resolves.toEqual(
        expect.any(String),
      );
    },
  );

  it('annulation levée entre l’aperçu et l’envoi : envoi refusé', async () => {
    const s = setup();
    const text = { ...TEXT, template: 'cancel-payment-to-specify' as const };
    const previewToken = await tokenFor(s, text);
    s.state.order = PENDING.order;
    await expect(
      s.service.send(ORDER_ID, { ...text, previewToken }, '42'),
    ).rejects.toMatchObject(refused);
    nothingLeft(s);
  });
});

describe('aperçu', () => {
  it('ne part pas, n’écrit rien', async () => {
    const s = setup();
    const p = await s.service.preview(ORDER_ID, TEXT, '42');
    expect(p).toMatchObject({
      complete: true,
      recipient: 'client@example.test',
      previewToken: expect.any(String),
    });
    expect(p.html).toContain('Ligne 1 &lt;script&gt;<br>Ligne 2');
    nothingLeft(s);
    expect(
      s.db.calls
        .flatMap((c) => c.ops)
        .filter(
          (o) => o.method !== 'select' && /insert|delete|update/.test(o.method),
        ),
    ).toEqual([]);
  });

  it('texte incomplet ou client sans adresse : aperçu sans jeton', async () => {
    const incomplete = await setup().service.preview(
      ORDER_ID,
      { ...TEXT, body: buildCustomerMail('free', CTX).body },
      '42',
    );
    expect(incomplete).toMatchObject({ complete: false, previewToken: null });
    for (const cst_mail of [null, '', 'a@example.test, b@example.test']) {
      const s = setup(TEST_TRANSPORT, { customer: { ...CUSTOMER, cst_mail } });
      await expect(
        s.service.preview(ORDER_ID, TEXT, '42'),
      ).resolves.toMatchObject({ recipient: null, previewToken: null });
    }
  });

  it('secret de session absent : pas de jeton, donc pas d’envoi', async () => {
    const s = setup();
    s.config.get.mockReturnValue(undefined);
    await expect(s.service.preview(ORDER_ID, TEXT, '42')).rejects.toMatchObject(
      {
        status: 503,
      },
    );
  });
});

describe('l’envoi exige l’aperçu exact', () => {
  type Change = [string, (s: Site, token: string) => Promise<unknown>];
  const changes: Change[] = [
    [
      'texte',
      (s, previewToken) =>
        s.service.send(
          ORDER_ID,
          { ...TEXT, body: `${TEXT.body}.`, previewToken },
          '42',
        ),
    ],
    [
      'objet',
      (s, previewToken) =>
        s.service.send(
          ORDER_ID,
          { ...TEXT, subject: 'Autre objet', previewToken },
          '42',
        ),
    ],
    [
      'modèle',
      (s, previewToken) =>
        s.service.send(
          ORDER_ID,
          { ...TEXT, template: 'ask-vehicle-or-reference', previewToken },
          '42',
        ),
    ],
    [
      'auteur',
      (s, previewToken) =>
        s.service.send(ORDER_ID, { ...TEXT, previewToken }, '43'),
    ],
    [
      'commande',
      (s, previewToken) =>
        s.service.send('ORD-TEST-CG-2', { ...TEXT, previewToken }, '42'),
    ],
    [
      'destinataire',
      (s, previewToken) => {
        s.state.customer = { ...CUSTOMER, cst_mail: 'autre@example.test' };
        return s.service.send(ORDER_ID, { ...TEXT, previewToken }, '42');
      },
    ],
    [
      'mise en page',
      (s, previewToken) => {
        const render = s.mail.renderCustomerMessage.bind(s.mail);
        jest
          .spyOn(s.mail, 'renderCustomerMessage')
          .mockImplementation((a, b) => `${render(a, b)}<!-- v2 -->`);
        return s.service.send(ORDER_ID, { ...TEXT, previewToken }, '42');
      },
    ],
    [
      'échéance réécrite',
      (s, token) => {
        const [, id, mac] = token.split('.');
        return s.service.send(
          ORDER_ID,
          { ...TEXT, previewToken: `${Date.now() + 9e9}.${id}.${mac}` },
          '42',
        );
      },
    ],
    [
      'clé réécrite',
      (s, token) => {
        const [exp, , mac] = token.split('.');
        return s.service.send(
          ORDER_ID,
          {
            ...TEXT,
            previewToken: `${exp}.0f8fad5b-d9cb-469f-a165-70867728950e.${mac}`,
          },
          '42',
        );
      },
    ],
    [
      'jeton inventé',
      (s) => s.service.send(ORDER_ID, { ...TEXT, previewToken: 'x' }, '42'),
    ],
  ];
  it.each(changes)(
    '%s différent : refus, rien ne part',
    async (_what, attempt) => {
      const s = setup();
      const token = await tokenFor(s);
      await expect(attempt(s, token)).rejects.toMatchObject({ status: 409 });
      nothingLeft(s);
    },
  );

  it('aperçu de plus de 30 minutes : refus', async () => {
    const s = setup();
    const previewToken = await tokenFor(s);
    const now = Date.now();
    const clock = jest.spyOn(Date, 'now').mockReturnValue(now + 31 * 60 * 1000);
    await expect(
      s.service.send(ORDER_ID, { ...TEXT, previewToken }, '42'),
    ).rejects.toMatchObject({ status: 409 });
    clock.mockRestore();
    nothingLeft(s);
  });
});

describe('envoi', () => {
  it('mail identique à l’aperçu, expéditeur contact@, une trace, un journal', async () => {
    const s = setup();
    const { html } = await s.service.preview(ORDER_ID, TEXT, '42');
    const r = await previewAndSend(s);
    expect(r).toEqual({
      status: 'test-transport',
      msgId: expect.stringMatching(/^cg_[0-9a-f]{32}$/),
      auditRecorded: true,
    });
    expect(s.sent).toHaveLength(1);
    expect(s.sent[0]).toMatchObject({
      from: { address: 'contact@automecanik.com', name: 'Automecanik.com' },
      to: [{ address: 'client@example.test', name: '' }],
      subject: TEXT.subject,
      html,
      text: TEXT.body,
    });
    expect([...s.db.msgs.values()]).toEqual([
      {
        msg_id: r.msgId,
        msg_cst_id: '900001',
        msg_ord_id: ORDER_ID,
        msg_cnfa_id: '42',
        msg_date: expect.any(String),
        msg_subject: TEXT.subject,
        msg_content: customerMessageFragment(TEXT.body),
        msg_open: '0',
        msg_close: '0',
      },
    ]);
    expect(s.db.audit).toHaveLength(1);
    expect(s.db.audit[0]).toMatchObject({
      aal_action: 'customer_mail_sent',
      aal_entity_type: 'order',
      aal_entity_id: ORDER_ID,
      aal_user_id: '42',
      aal_new_value: {
        msgId: r.msgId,
        template: 'free',
        subject: TEXT.subject,
        delivery: 'test-transport',
      },
    });
  });

  it('deux demandes simultanées du même aperçu : un mail, une trace, un journal', async () => {
    const s = setup();
    const input = { ...TEXT, previewToken: await tokenFor(s) };
    const results = await Promise.all([
      s.service.send(ORDER_ID, input, '42'),
      s.service.send(ORDER_ID, input, '42'),
    ]);
    // La seconde ne peut pas encore savoir si la première a réussi.
    expect(results.map((r) => r.status).sort()).toEqual([
      'test-transport',
      'unconfirmed',
    ]);
    await expect(s.service.send(ORDER_ID, input, '42')).resolves.toEqual({
      status: 'already-processed',
      msgId: results[0].msgId,
    });
    expect([s.sent.length, s.db.msgs.size, s.db.audit.length]).toEqual([
      1, 1, 1,
    ]);
  });

  it('deux aperçus : deux envois voulus, deux traces', async () => {
    const s = setup();
    const a = await previewAndSend(s);
    const b = await previewAndSend(s);
    expect(a.msgId).not.toBe(b.msgId);
    expect(s.sent).toHaveLength(2);
  });

  it.each([
    ['identifiants refusés', { code: 'EAUTH', command: 'AUTH XOAUTH2' }],
    ['destinataire refusé', { code: 'EENVELOPE', responseCode: 550 }],
    ['connexion jamais ouverte', { code: 'ESOCKET', syscall: 'connect' }],
    ['contenu refusé par le serveur', { code: 'EMESSAGE', responseCode: 554 }],
  ])(
    '%s : pas parti, réservation retirée, même aperçu réutilisable',
    async (_w, error) => {
      const s = setup();
      const input = { ...TEXT, previewToken: await tokenFor(s) };
      const real = (s.mail as unknown as { transporter: unknown }).transporter;
      transportFails(s, error);
      await expect(s.service.send(ORDER_ID, input, '42')).rejects.toMatchObject(
        {
          status: 503,
        },
      );
      nothingLeft(s);
      (s.mail as unknown as { transporter: unknown }).transporter = real;
      await expect(
        s.service.send(ORDER_ID, input, '42'),
      ).resolves.toMatchObject({
        status: 'test-transport',
      });
    },
  );

  it.each([
    ['délai dépassé', { code: 'ETIMEDOUT', command: 'CONN' }],
    ['coupure en cours d’envoi', { code: 'ECONNECTION', command: 'CONN' }],
    ['erreur inconnue', {}],
  ])(
    '%s : résultat inconnu, dit tel quel, jamais renvoyé',
    async (_w, error) => {
      const s = setup();
      const input = { ...TEXT, previewToken: await tokenFor(s) };
      const sendMail = transportFails(s, error);
      const first = await s.service.send(ORDER_ID, input, '42');
      const second = await s.service.send(ORDER_ID, input, '42');
      expect([first.status, second.status]).toEqual([
        'unconfirmed',
        'unconfirmed',
      ]);
      expect(sendMail).toHaveBeenCalledTimes(1);
      expect(s.db.msgs.size).toBe(1);
      const { history } = await s.service.getComposer(ORDER_ID);
      expect(history?.map((h) => h.delivery)).toEqual(['unconfirmed']);
    },
  );

  it('EMESSAGE sans code de réponse ne prouve rien', () => {
    expect(isMailProvenUnsent({ code: 'EMESSAGE' })).toBe(false);
    expect(isMailProvenUnsent(null)).toBe(false);
  });

  it('transport absent : erreur, réservation retirée, aucun journal', async () => {
    const s = setup({});
    await expect(previewAndSend(s)).rejects.toMatchObject({ status: 503 });
    nothingLeft(s);
  });

  it('boîte configurée autre que contact@ : refus avant toute écriture', async () => {
    const s = setup({
      ...TEST_TRANSPORT,
      GMAIL_USER_EMAIL: 'autre@example.test',
    });
    await expect(previewAndSend(s)).rejects.toMatchObject({ status: 503 });
    nothingLeft(s);
    expect(s.db.calls.some((c) => c.table === TABLES.xtr_msg)).toBe(false);
    await expect(
      s.mail.sendCustomerMessage('client@example.test', 'Objet', 'Texte'),
    ).rejects.toThrow(/contact@automecanik\.com/);
  });

  it('trace impossible : aucun mail', async () => {
    const s = setup(TEST_TRANSPORT, { msgInsertError: { message: 'panne' } });
    await expect(previewAndSend(s)).rejects.toMatchObject({ status: 503 });
    expect(s.sent).toHaveLength(0);
  });

  it('journal en panne après l’envoi : envoi confirmé, panne signalée, pas de renvoi', async () => {
    const s = setup(TEST_TRANSPORT, { auditInsertError: { message: 'panne' } });
    const input = { ...TEXT, previewToken: await tokenFor(s) };
    await expect(s.service.send(ORDER_ID, input, '42')).resolves.toMatchObject({
      status: 'test-transport',
      auditRecorded: false,
    });
    // Sans journal, la seconde demande ne peut pas affirmer que c'est parti.
    await expect(s.service.send(ORDER_ID, input, '42')).resolves.toMatchObject({
      status: 'unconfirmed',
    });
    expect(s.sent).toHaveLength(1);
  });

  it('historique : journal de la commande, puis messages par clé primaire', async () => {
    const s = setup();
    const { msgId } = await previewAndSend(s);
    const { history, historyError } = await s.service.getComposer(ORDER_ID);
    expect(historyError).toBeNull();
    expect(history).toEqual([
      {
        msgId,
        sentAt: '2026-11-18T14:00:00Z',
        authorId: '42',
        template: 'free',
        subject: TEXT.subject,
        delivery: 'test-transport',
        content: customerMessageFragment(TEXT.body),
      },
    ]);
    const reads = s.db.calls.filter(
      (c) => c.table === TABLES.xtr_msg && c.ops[0].method === 'select',
    );
    expect(reads.map((c) => c.ops.slice(1))).toEqual([
      [{ method: 'in', args: ['msg_id', [msgId]] }],
    ]);
  });
});

describe('routes /api/admin/orders/:id/customer-mail', () => {
  const BASE = `/api/admin/orders/${ORDER_ID}/customer-mail`;
  let app: INestApplication;
  let s: Site;
  let user: { id?: string; level?: number } | null;

  beforeEach(async () => {
    s = setup();
    user = { id: '42', level: 7 };
    const module = await Test.createTestingModule({
      controllers: [OrderCustomerMailController],
      providers: [
        PermissionsService,
        { provide: MailService, useValue: s.mail },
        { provide: OrderBillingService, useValue: s.billing },
        { provide: ConfigService, useValue: s.config },
        OrderCustomerMailService,
      ],
    }).compile();
    inject(module.get(OrderCustomerMailService), s.db.client);
    app = module.createNestApplication({ logger: false });
    app.use((req: Record<string, unknown>, _res: unknown, next: () => void) => {
      req.user = user ?? undefined;
      req.isAuthenticated = () => user !== null;
      next();
    });
    await app.init();
  });
  afterEach(() => app.close());

  const http = () => request(app.getHttpServer());
  const calls = [
    ['lecture', () => http().get(BASE)],
    ['aperçu', () => http().post(`${BASE}/preview`).send(TEXT)],
    [
      'envoi',
      () =>
        http()
          .post(BASE)
          .send({ ...TEXT, previewToken: 'x' }),
    ],
  ] as const;

  it.each(calls)(
    '%s : sans session, refus sans aucune lecture',
    async (_n, call) => {
      user = null;
      await call().expect(403);
      expect(s.db.calls).toEqual([]);
    },
  );

  it.each(calls)('%s : droit canSendEmails exigé', async (_n, call) => {
    for (const level of [1, 5]) {
      user = { id: '42', level };
      await call().expect(403);
    }
    expect(s.db.calls).toEqual([]);
    for (const level of [3, 7]) {
      user = { id: '42', level };
      expect((await call()).status).not.toBe(403);
    }
  });

  it('gardes de classe et droit sur chaque route, carte exhaustive', () => {
    const proto = OrderCustomerMailController.prototype as unknown as Record<
      string,
      object
    >;
    expect(
      Reflect.getMetadata(GUARDS_METADATA, OrderCustomerMailController),
    ).toEqual([AuthenticatedGuard, PermissionsGuard]);
    expect(
      Object.getOwnPropertyNames(proto)
        .filter(
          (n) =>
            n !== 'constructor' &&
            Reflect.getMetadata(METHOD_METADATA, proto[n]) !== undefined,
        )
        .map((n) => [
          Reflect.getMetadata(METHOD_METADATA, proto[n]),
          Reflect.getMetadata(PATH_METADATA, proto[n]),
          Reflect.getMetadata(REQUIRE_PERMISSION_KEY, proto[n]),
        ]),
    ).toEqual([
      [RequestMethod.GET, ':orderId/customer-mail', 'canSendEmails'],
      [RequestMethod.POST, ':orderId/customer-mail/preview', 'canSendEmails'],
      [RequestMethod.POST, ':orderId/customer-mail', 'canSendEmails'],
    ]);
  });

  it('aperçu puis envoi ; envoi direct refusé', async () => {
    const preview = await http().post(`${BASE}/preview`).send(TEXT).expect(201);
    await http().post(BASE).send(TEXT).expect(400);
    await http()
      .post(BASE)
      .send({ ...TEXT, previewToken: 'x' })
      .expect(409);
    nothingLeft(s);
    const sent = await http()
      .post(BASE)
      .send({ ...TEXT, previewToken: preview.body.previewToken })
      .expect(201);
    expect(sent.body.status).toBe('test-transport');
    expect(s.sent[0].html).toBe(preview.body.html);
  });

  it.each([
    ['champ en trop', { extra: true }],
    ['modèle inconnu', { template: 'inconnu' }],
    ['objet hors format, cas 1', { subject: 'Objet\r\nBcc: x@example.test' }],
    ['objet hors format, cas 2', { subject: 'Objet du mail\n' }],
    ['objet trop court', { subject: 'ab' }],
    ['texte trop court', { body: 'court' }],
    ['objet non textuel', { subject: { a: 1 } }],
    [
      'objet refusé par la validation des messages',
      { subject: 'REDIRECT_RULE' },
    ],
    [
      'texte refusé par la validation des messages',
      { body: '{"cle":"valeur"}' },
    ],
  ])(
    '%s : 400 à l’aperçu et à l’envoi, aucune lecture ni écriture',
    async (_n, over) => {
      await http()
        .post(`${BASE}/preview`)
        .send({ ...TEXT, ...over })
        .expect(400);
      await http()
        .post(BASE)
        .send({ ...TEXT, previewToken: 'x', ...over })
        .expect(400);
      expect(s.db.calls).toEqual([]);
    },
  );

  it('passage à compléter : 400 à l’envoi, aucune écriture', async () => {
    const body = buildCustomerMail('free', CTX).body;
    await http()
      .post(BASE)
      .send({ ...TEXT, body, previewToken: 'x' })
      .expect(400);
    nothingLeft(s);
  });

  it('client sans adresse : 400 ; commande absente : 404 ; auteur inconnu : 401', async () => {
    s.state.customer = { ...CUSTOMER, cst_mail: '' };
    await http()
      .post(BASE)
      .send({ ...TEXT, previewToken: 'x' })
      .expect(400);
    (s.state as { order: unknown }).order = null;
    await http().get(BASE).expect(404);
    user = { level: 7 };
    await http().post(`${BASE}/preview`).send(TEXT).expect(401);
    nothingLeft(s);
  });
});

describe('abonnés aux événements de commande', () => {
  const eventsOf = (target: { prototype: object }) => {
    const proto = target.prototype as Record<string, object>;
    return Object.getOwnPropertyNames(proto)
      .filter((n) => typeof proto[n] === 'function')
      .flatMap(
        (n) =>
          (Reflect.getMetadata(EVENT_LISTENER_METADATA, proto[n]) ??
            []) as Array<{ event: string }>,
      )
      .map((m) => m.event);
  };

  it('un seul abonné par mail automatique, aucun à REFUNDED ; le journal garde les trois événements', () => {
    expect(eventsOf(OrderEmailListener)).toEqual([
      ORDER_EVENTS.SHIPPED,
      ORDER_EVENTS.CANCELLED,
      ORDER_EVENTS.CAPTURE_STATE_RECORDED,
    ]);
    for (const event of [
      ORDER_EVENTS.CANCELLED,
      ORDER_EVENTS.REFUNDED,
      ORDER_EVENTS.CAPTURE_STATE_RECORDED,
    ]) {
      expect(
        eventsOf(OrderAuditListener).filter((e) => e === event),
      ).toHaveLength(1);
    }
  });
});
