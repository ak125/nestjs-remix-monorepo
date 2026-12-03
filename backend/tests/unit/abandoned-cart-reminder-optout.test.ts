/**
 * Refus des rappels de panier gardé en base (mandat GC, complément 3 ;
 * décision 226 du 29-11-2026).
 *
 * La colonne ___xtr_customer.cst_cart_reminder_optout_at (migration
 * 20261129_customer_cart_reminder_optout) porte le refus, donné par le lien
 * « Ne plus recevoir ces rappels » du mail ou dans les Paramètres. NULL = le
 * client reçoit les rappels. Ce test verrouille, drapeau allumé :
 *  - refus en base : rien n'est programmé à la détection, rien n'est envoyé à
 *    l'étape 1 h ni à l'étape 24 h ;
 *  - erreur de lecture : jamais lue comme « pas de refus » (rien programmé,
 *    rien envoyé) ;
 *  - le lien du mail (POST /api/cart/unsubscribe/:token) écrit la colonne ;
 *  - les Paramètres écrivent la colonne (refus = date, accord = NULL) sans
 *    toucher au consentement marketing, et inversement.
 *
 * Identifiants fictifs : aucune donnée client.
 *
 * @see backend/src/modules/cart/services/abandoned-cart.service.ts
 * @see backend/src/modules/cart/services/abandoned-cart-data.service.ts
 * @see backend/src/modules/cart/controllers/cart-recovery.controller.ts
 * @see backend/src/modules/users/services/user-data-consolidated.service.ts
 * @see backend/src/modules/users/users-final.controller.ts (profile/cart-reminder)
 */

import 'reflect-metadata';
import { CartRecoveryController } from '../../src/modules/cart/controllers/cart-recovery.controller';
import { AbandonedCartDataService } from '../../src/modules/cart/services/abandoned-cart-data.service';
import { AbandonedCartService } from '../../src/modules/cart/services/abandoned-cart.service';
import { UserDataConsolidatedService } from '../../src/modules/users/services/user-data-consolidated.service';
import { UsersFinalController } from '../../src/modules/users/users-final.controller';

const CANDIDATE = { userId: 42, sessionId: 's-42', timestamp: 0 };
const TOKEN = 'ab12'.repeat(16);
const OPTED_OUT_AT = '2026-11-29T20:00:00.000Z';

type OptOut = boolean | Error;

function optOutMock(value: OptOut) {
  return value instanceof Error
    ? jest.fn().mockRejectedValue(value)
    : jest.fn().mockResolvedValue(value);
}

// ── Détection ──────────────────────────────────────────────────────────────

function scanner(optedOut: OptOut) {
  const emailQueue = { add: jest.fn().mockResolvedValue(undefined) };
  const cache = {
    get: jest.fn((key: string) =>
      Promise.resolve(key === 'abandoned-cart:candidates' ? [CANDIDATE] : null),
    ),
    set: jest.fn().mockResolvedValue(undefined),
  };
  const cartData = {
    getCartWithMetadata: jest.fn().mockResolvedValue({
      items: [{ product_name: 'Disque' }],
      stats: { subtotal: 10 },
    }),
  };
  const data = {
    isCartReminderOptedOut: optOutMock(optedOut),
    findRecentByCstId: jest.fn().mockResolvedValue(null),
    getCustomerEmail: jest
      .fn()
      .mockResolvedValue({ cst_mail: 'client@example.invalid' }),
    insert: jest.fn().mockResolvedValue({ id: 'rec-1' }),
  };
  const service = new AbandonedCartService(
    emailQueue as never,
    cache as never,
    cartData as never,
    data as never,
    { abandonedCartEmailEnabled: true } as never,
    {} as never,
  );
  return { service, emailQueue, cache, data };
}

describe('AbandonedCartService.scanAndEnqueue — refus gardé en base', () => {
  it('sans refus : séquence programmée (témoin)', async () => {
    const { service, emailQueue, data } = scanner(false);

    await expect(service.scanAndEnqueue()).resolves.toEqual({
      detected: 1,
      enqueued: 1,
    });
    expect(data.isCartReminderOptedOut).toHaveBeenCalledWith(42);
    expect(emailQueue.add).toHaveBeenCalledTimes(2);
  });

  it('refus en base : rien capturé, rien programmé', async () => {
    const { service, emailQueue, data } = scanner(true);

    await expect(service.scanAndEnqueue()).resolves.toEqual({
      detected: 0,
      enqueued: 0,
    });
    expect(data.insert).not.toHaveBeenCalled();
    expect(emailQueue.add).not.toHaveBeenCalled();
  });

  it('erreur de lecture : rien programmé, candidat gardé pour le passage suivant', async () => {
    const { service, emailQueue, cache, data } = scanner(new Error('db down'));

    await expect(service.scanAndEnqueue()).resolves.toEqual({
      detected: 0,
      enqueued: 0,
    });
    expect(data.insert).not.toHaveBeenCalled();
    expect(emailQueue.add).not.toHaveBeenCalled();
    expect(cache.set).toHaveBeenCalledWith(
      'abandoned-cart:candidates',
      [CANDIDATE],
      expect.any(Number),
    );
  });
});

// ── Envoi d'une étape ──────────────────────────────────────────────────────

function sender(optedOut: OptOut) {
  const cache = {
    get: jest.fn().mockResolvedValue(null),
    set: jest.fn().mockResolvedValue(undefined),
  };
  const data = {
    findById: jest.fn().mockResolvedValue({
      id: 'rec-1',
      cst_id: 42,
      cst_mail: 'client@example.invalid',
      cst_fname: 'Client',
      cart_snapshot: [],
      cart_subtotal: 10,
      cart_item_count: 1,
      recovery_token: TOKEN,
      email_1h_sent_at: null,
      email_24h_sent_at: null,
      email_72h_sent_at: null,
      status: 'emailing',
      expires_at: '2999-01-01T00:00:00Z',
    }),
    isUnsubscribedByCstId: jest.fn().mockResolvedValue(false),
    isCartReminderOptedOut: optOutMock(optedOut),
    updateEmailSent: jest.fn().mockResolvedValue(undefined),
  };
  const mail = { sendAbandonedCartEmail: jest.fn().mockResolvedValue('sent') };
  const service = new AbandonedCartService(
    {} as never,
    cache as never,
    {} as never,
    data as never,
    { abandonedCartEmailEnabled: true } as never,
    mail as never,
  );
  return { service, data, mail };
}

describe('AbandonedCartService.sendSequenceEmail — refus relu à chaque étape', () => {
  it('sans refus : l’e-mail part (témoin)', async () => {
    const { service, data, mail } = sender(false);

    await expect(service.sendSequenceEmail('rec-1', '1h')).resolves.toBe(true);
    expect(data.isCartReminderOptedOut).toHaveBeenCalledWith(42);
    expect(mail.sendAbandonedCartEmail).toHaveBeenCalledTimes(1);
  });

  it.each(['1h', '24h'])(
    'refus en base : étape %s non envoyée, rien enregistré',
    async (step) => {
      const { service, data, mail } = sender(true);

      await expect(service.sendSequenceEmail('rec-1', step)).resolves.toBe(
        false,
      );
      expect(mail.sendAbandonedCartEmail).not.toHaveBeenCalled();
      expect(data.updateEmailSent).not.toHaveBeenCalled();
    },
  );

  it.each(['1h', '24h'])(
    'erreur de lecture : étape %s en échec, rien envoyé',
    async (step) => {
      const { service, data, mail } = sender(new Error('db down'));

      await expect(service.sendSequenceEmail('rec-1', step)).rejects.toThrow(
        /db down/,
      );
      expect(mail.sendAbandonedCartEmail).not.toHaveBeenCalled();
      expect(data.updateEmailSent).not.toHaveBeenCalled();
    },
  );
});

// ── Lecture et écriture de la colonne (service de données du panier) ──────

function cartDataService(result: { data?: unknown; error: unknown }) {
  const calls: Array<[string, unknown[]]> = [];
  const chain: Record<string, (...args: unknown[]) => unknown> = {};
  for (const method of ['from', 'select', 'eq', 'update']) {
    chain[method] = (...args: unknown[]) => {
      calls.push([method, args]);
      return chain;
    };
  }
  chain.maybeSingle = () => Promise.resolve(result);
  chain.is = (...args: unknown[]) => {
    calls.push(['is', args]);
    return Promise.resolve(result);
  };
  const service = Object.create(
    AbandonedCartDataService.prototype,
  ) as AbandonedCartDataService;
  Object.defineProperty(service, 'supabase', { value: chain });
  Object.defineProperty(service, 'logger', { value: { error: jest.fn() } });
  return { service, calls };
}

describe('AbandonedCartDataService — colonne cst_cart_reminder_optout_at', () => {
  it('lit la fiche client par cst_id en texte', async () => {
    const { service, calls } = cartDataService({
      data: { cst_cart_reminder_optout_at: null },
      error: null,
    });

    await expect(service.isCartReminderOptedOut(42)).resolves.toBe(false);
    expect(calls).toEqual([
      ['from', ['___xtr_customer']],
      ['select', ['cst_cart_reminder_optout_at']],
      ['eq', ['cst_id', '42']],
    ]);
  });

  it('date posée : refus', async () => {
    const { service } = cartDataService({
      data: { cst_cart_reminder_optout_at: OPTED_OUT_AT },
      error: null,
    });

    await expect(service.isCartReminderOptedOut(42)).resolves.toBe(true);
  });

  it('erreur base levée, jamais « pas de refus »', async () => {
    const { service } = cartDataService({
      data: null,
      error: { message: 'connection refused' },
    });

    await expect(service.isCartReminderOptedOut(42)).rejects.toThrow(
      /connection refused/,
    );
  });

  it('fiche client absente : traitée comme un refus', async () => {
    const { service } = cartDataService({ data: null, error: null });

    await expect(service.isCartReminderOptedOut(42)).resolves.toBe(true);
  });

  it('écriture du refus : date seule, refus antérieur gardé', async () => {
    const { service, calls } = cartDataService({ error: null });

    await service.recordCartReminderOptOut(42);

    const update = calls.find(([m]) => m === 'update')?.[1][0] as Record<
      string,
      unknown
    >;
    expect(Object.keys(update)).toEqual(['cst_cart_reminder_optout_at']);
    expect(
      Date.parse(update.cst_cart_reminder_optout_at as string),
    ).not.toBeNaN();
    expect(calls).toContainEqual(['eq', ['cst_id', '42']]);
    expect(calls).toContainEqual(['is', ['cst_cart_reminder_optout_at', null]]);
  });

  it('erreur d’écriture levée', async () => {
    const { service } = cartDataService({ error: { message: 'timeout' } });

    await expect(service.recordCartReminderOptOut(42)).rejects.toThrow(
      /timeout/,
    );
  });
});

// ── Lien du mail ───────────────────────────────────────────────────────────

function response() {
  const res = {
    statusCode: 200,
    body: '',
    status: jest.fn((code: number) => {
      res.statusCode = code;
      return res;
    }),
    set: jest.fn(() => res),
    send: jest.fn((body: string) => {
      res.body = body;
      return res;
    }),
    redirect: jest.fn(),
  };
  return res;
}

function recoveryController(
  opts: {
    found?: boolean;
    writeError?: Error;
  } = {},
) {
  const order: string[] = [];
  const data = {
    updateUnsubscribed: jest.fn(async () => {
      order.push('updateUnsubscribed');
      return opts.found === false ? null : { cst_id: 42 };
    }),
    recordCartReminderOptOut: jest.fn(async () => {
      order.push('recordCartReminderOptOut');
      if (opts.writeError) throw opts.writeError;
    }),
  };
  const service = {
    markUnsubscribed: jest.fn(async () => {
      order.push('markUnsubscribed');
    }),
  };
  const ctrl = new CartRecoveryController(
    data as never,
    service as never,
    {} as never,
  );
  return { ctrl, data, service, order };
}

describe('POST /api/cart/unsubscribe/:token — le lien écrit la colonne', () => {
  it('écrit le refus sur la fiche client, garde la clé Redis', async () => {
    const { ctrl, data, service, order } = recoveryController();
    const res = response();

    await ctrl.unsubscribe(TOKEN, res as never);

    expect(data.recordCartReminderOptOut).toHaveBeenCalledWith(42);
    expect(service.markUnsubscribed).toHaveBeenCalledWith(42);
    expect(order).toEqual([
      'updateUnsubscribed',
      'recordCartReminderOptOut',
      'markUnsubscribed',
    ]);
    expect(res.statusCode).toBe(200);
    expect(res.body).toMatch(/Désinscription confirmée/);
  });

  it('écriture impossible : 500, aucune désinscription annoncée', async () => {
    const { ctrl, res } = {
      ...recoveryController({ writeError: new Error('db down') }),
      res: response(),
    };

    await ctrl.unsubscribe(TOKEN, res as never);

    expect(res.statusCode).toBe(500);
    expect(res.body).not.toMatch(/confirm[ée]e/i);
  });

  it('lien inconnu : rien écrit sur la fiche', async () => {
    const { ctrl, data } = recoveryController({ found: false });
    const res = response();

    await ctrl.unsubscribe(TOKEN, res as never);

    expect(data.recordCartReminderOptOut).not.toHaveBeenCalled();
    expect(res.statusCode).toBe(404);
  });
});

// ── Paramètres : service users ─────────────────────────────────────────────

type Result = { data: unknown; error: unknown };

function usersData(results: Result[]) {
  const calls: Array<[string, unknown[]]> = [];
  const queue = [...results];
  const chain: Record<string, (...args: unknown[]) => unknown> = {};
  for (const method of ['from', 'select', 'eq', 'update']) {
    chain[method] = (...args: unknown[]) => {
      calls.push([method, args]);
      return chain;
    };
  }
  chain.maybeSingle = () => Promise.resolve(queue.shift());
  const service = Object.create(
    UserDataConsolidatedService.prototype,
  ) as UserDataConsolidatedService;
  Object.defineProperty(service, 'supabase', { value: chain });
  Object.defineProperty(service, 'logger', {
    value: { error: jest.fn(), log: jest.fn(), warn: jest.fn() },
  });
  const updates = () =>
    calls.filter(([m]) => m === 'update').map(([, args]) => args[0]);
  return { service, calls, updates };
}

const ACCEPTED = { cst_cart_reminder_optout_at: null };
const REFUSED = { cst_cart_reminder_optout_at: OPTED_OUT_AT };

describe('UserDataConsolidatedService — choix des rappels de panier', () => {
  it('get : NULL = rappels acceptés', async () => {
    const { service } = usersData([{ data: ACCEPTED, error: null }]);

    await expect(service.getCartReminder('usr_1')).resolves.toEqual({
      enabled: true,
      optedOutAt: null,
    });
  });

  it('get : date = rappels refusés', async () => {
    const { service } = usersData([{ data: REFUSED, error: null }]);

    await expect(service.getCartReminder('usr_1')).resolves.toEqual({
      enabled: false,
      optedOutAt: OPTED_OUT_AT,
    });
  });

  it('get : erreur base levée, jamais « rappels acceptés »', async () => {
    const { service } = usersData([
      { data: null, error: { message: 'connection refused' } },
    ]);

    await expect(service.getCartReminder('usr_1')).rejects.toThrow(
      /connection refused/,
    );
  });

  it('get : client introuvable levé', async () => {
    const { service } = usersData([{ data: null, error: null }]);

    await expect(service.getCartReminder('usr_1')).rejects.toThrow(
      /introuvable/,
    );
  });

  it('set : décocher écrit la date, et seulement elle', async () => {
    const { service, updates } = usersData([
      { data: ACCEPTED, error: null },
      { data: REFUSED, error: null },
    ]);

    await expect(service.setCartReminder('usr_1', false)).resolves.toEqual({
      enabled: false,
      optedOutAt: OPTED_OUT_AT,
    });
    const [update] = updates() as Array<Record<string, unknown>>;
    expect(Object.keys(update)).toEqual(['cst_cart_reminder_optout_at']);
    expect(
      Date.parse(update.cst_cart_reminder_optout_at as string),
    ).not.toBeNaN();
  });

  it('set : recocher remet NULL, et seulement elle', async () => {
    const { service, updates } = usersData([
      { data: REFUSED, error: null },
      { data: ACCEPTED, error: null },
    ]);

    await expect(service.setCartReminder('usr_1', true)).resolves.toEqual({
      enabled: true,
      optedOutAt: null,
    });
    expect(updates()).toEqual([{ cst_cart_reminder_optout_at: null }]);
  });

  it('set : choix inchangé → aucune écriture, date d’origine gardée', async () => {
    const { service, updates } = usersData([{ data: REFUSED, error: null }]);

    await expect(service.setCartReminder('usr_1', false)).resolves.toEqual({
      enabled: false,
      optedOutAt: OPTED_OUT_AT,
    });
    expect(updates()).toHaveLength(0);
  });

  it('set : lecture impossible → rien écrit, erreur levée', async () => {
    const { service, updates } = usersData([
      { data: null, error: { message: 'connection refused' } },
    ]);

    await expect(service.setCartReminder('usr_1', false)).rejects.toThrow(
      /connection refused/,
    );
    expect(updates()).toHaveLength(0);
  });

  it('set : erreur d’écriture levée', async () => {
    const { service } = usersData([
      { data: ACCEPTED, error: null },
      { data: null, error: { message: 'timeout' } },
    ]);

    await expect(service.setCartReminder('usr_1', false)).rejects.toThrow(
      /timeout/,
    );
  });

  it('retirer le consentement marketing ne touche pas à ce choix', async () => {
    const { service, updates } = usersData([
      {
        data: {
          cst_marketing_consent_at: '2026-10-19T10:00:00.000Z',
          cst_marketing_consent_source: 'register',
        },
        error: null,
      },
      {
        data: {
          cst_marketing_consent_at: null,
          cst_marketing_consent_source: null,
        },
        error: null,
      },
    ]);

    await service.setMarketingConsent('usr_1', false, 'account_settings');

    for (const update of updates() as Array<Record<string, unknown>>) {
      expect(Object.keys(update)).not.toContain('cst_cart_reminder_optout_at');
    }
  });
});

// ── Paramètres : API ───────────────────────────────────────────────────────

describe('/api/users/profile/cart-reminder', () => {
  const choice = { enabled: false, optedOutAt: OPTED_OUT_AT };

  function usersController() {
    const usersService = {
      getCartReminder: jest.fn().mockResolvedValue(choice),
      setCartReminder: jest.fn().mockResolvedValue(choice),
      setMarketingConsent: jest.fn(),
    };
    const controller = new UsersFinalController(usersService as never);
    return { controller, usersService };
  }

  const req = (userId?: string) =>
    ({ user: userId ? { id: userId } : undefined }) as never;

  it('GET : choix du client connecté', async () => {
    const { controller, usersService } = usersController();

    await expect(controller.getCartReminder(req('usr_1'))).resolves.toEqual({
      success: true,
      data: choice,
    });
    expect(usersService.getCartReminder).toHaveBeenCalledWith('usr_1');
  });

  it('GET : erreur de lecture → 500', async () => {
    const { controller, usersService } = usersController();
    usersService.getCartReminder.mockRejectedValue(new Error('db down'));

    await expect(
      controller.getCartReminder(req('usr_1')),
    ).rejects.toMatchObject({ status: 500 });
  });

  it.each([true, false])(
    'PUT enabled=%s : écrit le choix, pas le consentement',
    async (enabled) => {
      const { controller, usersService } = usersController();

      await controller.updateCartReminder(req('usr_1'), { enabled });

      expect(usersService.setCartReminder).toHaveBeenCalledWith(
        'usr_1',
        enabled,
      );
      expect(usersService.setMarketingConsent).not.toHaveBeenCalled();
    },
  );

  it.each([
    ['corps vide', {}],
    ['chaîne au lieu d’un booléen', { enabled: 'on' }],
    ['champ en plus', { enabled: true, granted: true }],
  ])('PUT %s → 400, rien écrit', async (_label, body) => {
    const { controller, usersService } = usersController();

    await expect(
      controller.updateCartReminder(req('usr_1'), body),
    ).rejects.toMatchObject({ status: 400 });
    expect(usersService.setCartReminder).not.toHaveBeenCalled();
  });

  it('PUT : erreur d’écriture → 500', async () => {
    const { controller, usersService } = usersController();
    usersService.setCartReminder.mockRejectedValue(new Error('db down'));

    await expect(
      controller.updateCartReminder(req('usr_1'), { enabled: false }),
    ).rejects.toMatchObject({ status: 500 });
  });

  it.each(['get', 'put'])('%s anonyme → 401', async (verb) => {
    const { controller, usersService } = usersController();
    const call =
      verb === 'get'
        ? controller.getCartReminder(req())
        : controller.updateCartReminder(req(), { enabled: false });

    await expect(call).rejects.toMatchObject({ status: 401 });
    expect(usersService.getCartReminder).not.toHaveBeenCalled();
    expect(usersService.setCartReminder).not.toHaveBeenCalled();
  });
});
