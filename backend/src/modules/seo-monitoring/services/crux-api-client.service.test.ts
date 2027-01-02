/**
 * CruxApiClient — tentatives, délais et disjoncteur, sans réseau.
 *
 * L'horloge est virtuelle (Date et setTimeout) et `fetch` est simulé : chaque
 * cas vérifie l'instant de chaque appel HTTP, les journaux dans leur ordre et
 * le résultat rendu. Ni clé réelle, ni donnée réelle.
 */
import { Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import {
  CRUX_METRICS_V1,
  CruxApiClient,
  type CruxFetchOutcome,
} from './crux-api-client.service';

type Reply = () => Promise<Response>;

const START = Date.parse('2026-09-11T02:00:00.000Z');
const ORIGIN = 'https://exemple.test';
const ENDPOINT =
  'https://chromeuxreport.googleapis.com/v1/records:queryHistoryRecord';
const CIRCUIT_MS = 300_000;
const NOT_FETCHED: CruxFetchOutcome = {
  response: null,
  status: 0,
  attempts: 0,
  latencyMs: 0,
};

const HISTORY = {
  record: {
    key: { origin: ORIGIN, formFactor: 'PHONE' },
    metrics: {
      largest_contentful_paint: {
        percentilesTimeseries: { p75s: [2300, null] },
      },
      cumulative_layout_shift: {
        percentilesTimeseries: { p75s: ['0.08', 0] },
      },
    },
    collectionPeriods: [
      {
        firstDate: { year: 2026, month: 4, day: 1 },
        lastDate: { year: 2026, month: 4, day: 28 },
      },
    ],
  },
};

const http =
  (status: number, body: unknown = {}): Reply =>
  async () =>
    new Response(JSON.stringify(body), { status });
const unreachable =
  (cause: unknown): Reply =>
  async () => {
    throw cause;
  };
const ok = http(200, HISTORY);
const invalid = http(200, { record: null });
const times = (count: number, reply: Reply): Reply[] =>
  Array.from({ length: count }, () => reply);

/** Un appel HTTP non prévu se voit dans `at`, comparé en entier. */
async function build(
  replies: Reply[],
  env: Record<string, string> = { CRUX_API_KEY: 'cle-fictive' },
) {
  const queue = [...replies];
  const at: number[] = [];
  const requests: Array<{ target: string; init: RequestInit | undefined }> = [];
  const logs: string[] = [];
  jest.spyOn(globalThis, 'fetch').mockImplementation(async (input, init) => {
    at.push(Date.now() - START);
    requests.push({ target: String(input), init });
    const reply = queue.shift() ?? unreachable('appel non prévu');
    return reply();
  });
  for (const level of ['warn', 'error'] as const) {
    jest.spyOn(Logger.prototype, level).mockImplementation((...args) => {
      logs.push(`${level}: ${String(args[0])}`);
    });
  }
  const moduleRef = await Test.createTestingModule({
    providers: [
      CruxApiClient,
      {
        provide: ConfigService,
        useValue: { get: (name: string): string | undefined => env[name] },
      },
    ],
  }).compile();
  return { client: moduleRef.get(CruxApiClient), at, requests, logs };
}

/** Avance l'horloge de minuterie en minuterie, sans jamais la dépasser. */
async function settle<T>(pending: Promise<T>): Promise<T> {
  let done = false;
  const tracked = pending.finally(() => {
    done = true;
  });
  for (let step = 0; !done && step < 100; step++) {
    await jest.advanceTimersToNextTimerAsync();
  }
  return tracked;
}

describe('CruxApiClient', () => {
  beforeEach(() => {
    jest.useFakeTimers({ now: START });
  });

  afterEach(() => {
    jest.useRealTimers();
    jest.restoreAllMocks();
  });

  it('200 : une requête POST par origine, réponse validée, aucun journal', async () => {
    const { client, at, requests, logs } = await build([
      http(200, { ...HISTORY, champInconnu: 1 }),
    ]);

    const outcome = await settle(client.fetchOriginHistory(ORIGIN, 'PHONE'));

    expect(outcome).toEqual({
      response: HISTORY,
      status: 200,
      attempts: 1,
      latencyMs: 0,
    });
    expect(at).toEqual([0]);
    expect(requests).toEqual([
      {
        target: `${ENDPOINT}?key=cle-fictive`,
        init: {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            origin: ORIGIN,
            formFactor: 'PHONE',
            metrics: CRUX_METRICS_V1,
            collectionPeriodCount: 40,
          }),
        },
      },
    ]);
    expect(logs).toEqual([]);
  });

  it('par URL : le corps porte url, jamais origin', async () => {
    const { client, requests } = await build([ok]);

    await settle(client.fetchUrlHistory(`${ORIGIN}/page`, 'DESKTOP'));

    expect(requests.map(({ init }) => init?.body)).toEqual([
      JSON.stringify({
        url: `${ORIGIN}/page`,
        formFactor: 'DESKTOP',
        metrics: CRUX_METRICS_V1,
        collectionPeriodCount: 40,
      }),
    ]);
  });

  it('404 : absence rendue au premier appel, sans reprise ni journal', async () => {
    const { client, at, logs } = await build([http(404)]);

    expect(await settle(client.fetchOriginHistory(ORIGIN, 'PHONE'))).toEqual({
      response: null,
      status: 404,
      attempts: 1,
      latencyMs: 0,
    });
    expect(at).toEqual([0]);
    expect(logs).toEqual([]);
  });

  // Les autres 4xx suivent aujourd'hui les mêmes reprises que 429 et 5xx.
  it.each([429, 500, 503, 400, 403])(
    'HTTP %i : quatre tentatives à 0, 5, 35 et 155 s, puis abandon',
    async (status) => {
      const { client, at, logs } = await build(times(4, http(status)));

      expect(await settle(client.fetchOriginHistory(ORIGIN, 'PHONE'))).toEqual({
        response: null,
        status,
        attempts: 4,
        latencyMs: 155_000,
      });
      expect(at).toEqual([0, 5_000, 35_000, 155_000]);
      expect(logs).toEqual([
        `warn: CrUX HTTP ${status}, retrying in 5000ms (attempt 1/4)`,
        `warn: CrUX HTTP ${status}, retrying in 30000ms (attempt 2/4)`,
        `warn: CrUX HTTP ${status}, retrying in 120000ms (attempt 3/4)`,
        `error: CrUX HTTP ${status} after 4 attempts, giving up`,
      ]);
    },
  );

  it.each([
    ['une Error', new Error('connexion perdue'), 'connexion perdue'],
    ['une valeur brute', 'coupure', 'coupure'],
  ])(
    'fetch rejette %s : mêmes délais, exception absorbée, statut 0',
    async (_label, cause, message) => {
      const { client, at, logs } = await build(times(4, unreachable(cause)));

      expect(await settle(client.fetchOriginHistory(ORIGIN, 'PHONE'))).toEqual({
        response: null,
        status: 0,
        attempts: 4,
        latencyMs: 155_000,
      });
      expect(at).toEqual([0, 5_000, 35_000, 155_000]);
      expect(logs).toEqual(
        Array.from({ length: 4 }, () => `error: CrUX fetch error: ${message}`),
      );
    },
  );

  it.each([
    [1, [0, 5_000]],
    [2, [0, 5_000, 35_000]],
    [3, [0, 5_000, 35_000, 155_000]],
  ])(
    'succès après %i échec(s) : arrêt immédiat',
    async (failures, instants) => {
      const { client, at } = await build([...times(failures, http(503)), ok]);

      expect(await settle(client.fetchOriginHistory(ORIGIN, 'PHONE'))).toEqual({
        response: HISTORY,
        status: 200,
        attempts: failures + 1,
        latencyMs: instants.at(-1),
      });
      expect(at).toEqual(instants);
    },
  );

  it('échecs HTTP et réseau partagent la même suite de délais', async () => {
    const { client, at } = await build([
      http(429),
      unreachable(new Error('coupure')),
      http(404),
    ]);

    expect(await settle(client.fetchOriginHistory(ORIGIN, 'PHONE'))).toEqual({
      response: null,
      status: 404,
      attempts: 3,
      latencyMs: 35_000,
    });
    expect(at).toEqual([0, 5_000, 35_000]);
  });

  it('dernière tentative en échec réseau après des 503 : statut 0', async () => {
    const { client } = await build([
      ...times(3, http(503)),
      unreachable(new Error('coupure')),
    ]);

    expect(await settle(client.fetchOriginHistory(ORIGIN, 'PHONE'))).toEqual({
      response: null,
      status: 0,
      attempts: 4,
      latencyMs: 155_000,
    });
  });

  it('200 au corps illisible : repris comme une erreur réseau', async () => {
    const { client, at, logs } = await build([
      async () => new Response('<html>', { status: 200 }),
      ok,
    ]);

    expect(
      await settle(client.fetchOriginHistory(ORIGIN, 'PHONE')),
    ).toMatchObject({ response: HISTORY, status: 200, attempts: 2 });
    expect(at).toEqual([0, 5_000]);
    expect(logs).toEqual([
      expect.stringMatching(/^error: CrUX fetch error: ./),
    ]);
  });

  it('200 au format inattendu : null sans reprise, journalisé', async () => {
    const { client, at, logs } = await build([invalid]);

    expect(await settle(client.fetchOriginHistory(ORIGIN, 'PHONE'))).toEqual({
      response: null,
      status: 200,
      attempts: 1,
      latencyMs: 0,
    });
    expect(at).toEqual([0]);
    expect(logs).toEqual([
      expect.stringMatching(/^error: CrUX response failed Zod parse: ./),
    ]);
  });

  it('la latence additionne durée des appels et délais', async () => {
    const slow: Reply = async () => {
      await new Promise((resolve) => setTimeout(resolve, 120));
      return new Response('{}', { status: 503 });
    };
    const { client, at } = await build(times(4, slow));

    expect(
      await settle(client.fetchOriginHistory(ORIGIN, 'PHONE')),
    ).toMatchObject({ attempts: 4, latencyMs: 155_480 });
    expect(at).toEqual([0, 5_120, 35_240, 155_360]);
  });

  it('sans clé : aucun appel, indisponible, signalé à la création', async () => {
    const { client, at, logs } = await build([ok], {});

    expect(client.isAvailable()).toBe(false);
    expect(await settle(client.fetchOriginHistory(ORIGIN, 'PHONE'))).toEqual(
      NOT_FETCHED,
    );
    expect(at).toEqual([]);
    expect(logs).toEqual([
      'warn: CRUX_API_KEY unset — CrUX fetches will return null (graceful degrade)',
    ]);
  });

  describe('disjoncteur', () => {
    const run = async (client: CruxApiClient, count: number): Promise<void> => {
      for (let i = 0; i < count; i++) {
        await settle(client.fetchOriginHistory(ORIGIN, 'PHONE'));
      }
    };

    it('s’ouvre au cinquième échec, pendant 5 minutes exactement', async () => {
      const { client, at, logs } = await build([...times(5, invalid), ok]);

      await run(client, 4);
      expect(client.isAvailable()).toBe(true);
      await run(client, 1);
      expect(client.isAvailable()).toBe(false);
      expect(logs.at(-1)).toBe(
        'error: CrUX circuit breaker opened (5 consecutive failures), reset in 300s',
      );

      jest.advanceTimersByTime(CIRCUIT_MS - 1);
      expect(client.isAvailable()).toBe(false);
      expect(await settle(client.fetchOriginHistory(ORIGIN, 'PHONE'))).toEqual(
        NOT_FETCHED,
      );
      expect(logs.at(-1)).toBe(
        'warn: CrUX circuit breaker open, skipping fetch',
      );
      expect(at).toHaveLength(5);

      jest.advanceTimersByTime(1);
      expect(client.isAvailable()).toBe(true);
      expect(
        await settle(client.fetchOriginHistory(ORIGIN, 'PHONE')),
      ).toMatchObject({ response: HISTORY, status: 200 });
      expect(at).toHaveLength(6);
    });

    it('repart de zéro après son ouverture', async () => {
      const { client } = await build(times(10, invalid));

      await run(client, 5);
      jest.advanceTimersByTime(CIRCUIT_MS);
      await run(client, 4);
      expect(client.isAvailable()).toBe(true);
      await run(client, 1);
      expect(client.isAvailable()).toBe(false);
    });

    it.each([
      ['HTTP 503', http(503)],
      ['réseau', unreachable(new Error('coupure'))],
    ])(
      'quatre tentatives %s épuisées comptent pour un seul échec',
      async (_label, reply) => {
        const { client, at } = await build(times(20, reply));

        await run(client, 4);
        expect(client.isAvailable()).toBe(true);
        await run(client, 1);
        expect(client.isAvailable()).toBe(false);
        expect(at).toHaveLength(20);
      },
    );

    it.each([
      ['200', ok],
      ['404', http(404)],
    ])('un %s remet le compteur à zéro', async (_label, reply) => {
      const { client } = await build([
        ...times(4, invalid),
        reply,
        ...times(5, invalid),
      ]);

      await run(client, 9);
      expect(client.isAvailable()).toBe(true);
      await run(client, 1);
      expect(client.isAvailable()).toBe(false);
    });
  });
});
