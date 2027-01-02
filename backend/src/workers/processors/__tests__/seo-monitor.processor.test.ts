// backend/src/workers/processors/__tests__/seo-monitor.processor.test.ts

process.env.SUPABASE_URL = process.env.SUPABASE_URL || 'http://localhost:54321';
process.env.SUPABASE_SERVICE_KEY =
  process.env.SUPABASE_SERVICE_KEY || 'test-service-key';
process.env.SUPABASE_SERVICE_ROLE_KEY =
  process.env.SUPABASE_SERVICE_ROLE_KEY || 'test-service-role-key';

import { Logger } from '@nestjs/common';
import { SeoMonitorProcessor } from '../seo-monitor.processor';
import { getTypeModelIndex } from '../../../modules/seo/helpers/auto-type-valid-ids.helper';

jest.mock('../../../modules/seo/helpers/auto-type-valid-ids.helper', () => ({
  ...jest.requireActual(
    '../../../modules/seo/helpers/auto-type-valid-ids.helper',
  ),
  getTypeModelIndex: jest.fn(),
}));

/**
 * Contrat de la sonde `checkUrl` (A1, plan massdoc 2026-09-02).
 *
 * Avant : `.select('rtp_piece_id', { count: 'exact', head: true })` filtré sur
 * `rtp_type_id` + `rtp_ga_id`. Mesuré en PROD (pg_stat_statements) : 110 663
 * appels, 1 167 ms de moyenne, 2 705 blocs lus par appel ≈ 2,3 To de churn du
 * buffer pool — comptage complet sur 368 M lignes, et `rtp_ga_id` n'est pas
 * indexé.
 *
 * Et la colonne était la mauvaise : `rtp_ga_id` est la gamme ARTICLE (sous-
 * gamme TecDoc : « Accessoires de plaquette », « Tête de cardan »…), pas la
 * gamme de la page. Toutes les RPC de la page R2 filtrent `rtp_pg_id`, et sur
 * les 8 couples critiques le comptage via `rtp_ga_id` sous-compte de 1 à 12 %
 * (ex. 893 contre 1 010 pour disques 82 × 29991) — preuve SQL dans la PR.
 *
 * Après : sonde BORNÉE — au plus `WARNING_THRESHOLD` (5) lignes lues via
 * l'index composite `(rtp_type_id, rtp_pg_id)`, sans comptage. La frontière
 * de décision est intacte : 0 → error, 1..4 → warning avec le compte exact,
 * ≥ 5 → ok (piecesCount rapporté = 5, borne de la sonde).
 */

type QueryResult = {
  data?: unknown[] | null;
  error?: { message: string } | null;
  count?: number | null;
};

function supabaseMock(result: QueryResult) {
  const builder: Record<string, jest.Mock> & { then?: unknown } = {};
  for (const m of ['select', 'eq', 'limit']) {
    builder[m] = jest.fn(() => builder);
  }
  // Les query builders Supabase sont des thenables : `await builder` résout.
  builder.then = (
    resolve: (v: QueryResult) => unknown,
    reject: (e: unknown) => unknown,
  ) => Promise.resolve(result).then(resolve, reject);
  const from = jest.fn(() => builder);
  return { client: { from }, from, builder };
}

function buildProcessor(result: QueryResult) {
  const configService = { get: (k: string) => process.env[k] } as never;
  const rpcGate = {} as never;
  const jobHealth = { recordSuccess: jest.fn().mockResolvedValue(undefined) };
  const processor = new SeoMonitorProcessor(
    configService,
    rpcGate,
    jobHealth as never,
  );
  const mock = supabaseMock(result);
  (processor as unknown as { supabase: unknown }).supabase = mock.client;
  type CheckResult = {
    status: 'ok' | 'warning' | 'error';
    piecesCount: number;
    message?: string;
  };
  const checkUrl = (url: string, typeId: number, gammeId: number) =>
    (
      processor as unknown as {
        checkUrl: (u: string, t: number, g: number) => Promise<CheckResult>;
      }
    ).checkUrl(url, typeId, gammeId);
  return { processor, mock, checkUrl };
}

const rows = (n: number) =>
  Array.from({ length: n }, (_, i) => ({ rtp_piece_id: i + 1 }));

describe('SeoMonitorProcessor.checkUrl — sonde de présence bornée (A1)', () => {
  it('filtre rtp_type_id + rtp_pg_id (jamais rtp_ga_id), sans count exact, borné à 5 lignes', async () => {
    const { mock, checkUrl } = buildProcessor({ data: rows(5), error: null });

    await checkUrl('/pieces/filtre-a-huile-7/x/y/z-8217.html', 8217, 7);

    expect(mock.from).toHaveBeenCalledWith('pieces_relation_type');
    // Sélection plate : ni `{ count: 'exact' }` ni `head: true`.
    expect(mock.builder.select).toHaveBeenCalledWith('rtp_piece_id');
    expect(mock.builder.eq).toHaveBeenCalledWith('rtp_type_id', 8217);
    expect(mock.builder.eq).toHaveBeenCalledWith('rtp_pg_id', 7);
    expect(mock.builder.eq).not.toHaveBeenCalledWith(
      'rtp_ga_id',
      expect.anything(),
    );
    expect(mock.builder.limit).toHaveBeenCalledWith(5);
  });

  it('0 ligne → status error (risque désindexation), piecesCount 0', async () => {
    const { checkUrl } = buildProcessor({ data: [], error: null });

    const result = await checkUrl('/pieces/x', 8217, 7);

    expect(result.status).toBe('error');
    expect(result.piecesCount).toBe(0);
    expect(result.message).toMatch(/0 pièce/);
  });

  it('1..4 lignes → status warning avec le compte exact', async () => {
    const { checkUrl } = buildProcessor({ data: rows(3), error: null });

    const result = await checkUrl('/pieces/x', 8217, 7);

    expect(result.status).toBe('warning');
    expect(result.piecesCount).toBe(3);
  });

  it('5 lignes (borne de la sonde) → status ok, piecesCount = 5 (≥ 5)', async () => {
    const { checkUrl } = buildProcessor({ data: rows(5), error: null });

    const result = await checkUrl('/pieces/x', 8217, 7);

    expect(result.status).toBe('ok');
    expect(result.piecesCount).toBe(5);
  });

  it('erreur DB → status error, piecesCount -1, message explicite', async () => {
    const { checkUrl } = buildProcessor({
      data: null,
      error: { message: 'connection reset' },
    });

    const result = await checkUrl('/pieces/x', 8217, 7);

    expect(result.status).toBe('error');
    expect(result.piecesCount).toBe(-1);
    expect(result.message).toMatch(/Erreur DB: connection reset/);
  });
});

/**
 * Échantillon aléatoire (incident #2144). Avant : appel à la RPC
 * `get_random_vehicle_gamme_combinations`, absente de la base ; l'erreur était
 * convertie en liste vide et le job se terminait en succès sans tester une
 * seule page. Après : tirage dans `__sitemap_p_link` (table du sitemap pièces),
 * filtrage des types périmés, et échec du job si l'échantillon est vide ou
 * illisible.
 */
type TableResult = {
  data?: unknown[] | null;
  error?: { message: string } | null;
};

function linkRow(mapId: number, typeId: number, modeleId = 100) {
  return {
    map_id: mapId,
    map_pg_alias: 'filtre-a-huile',
    map_pg_id: 7,
    map_marque_alias: 'peugeot',
    map_marque_id: 128,
    map_modele_alias: 'partner-i',
    map_modele_id: modeleId,
    map_type_alias: '1-4',
    map_type_id: typeId,
  };
}

/** Client Supabase factice : une file de réponses par table. */
function tableMock(queues: Record<string, TableResult[]>) {
  const calls: Array<{ table: string; ops: Array<[string, unknown[]]> }> = [];
  const from = jest.fn((table: string) => {
    const call = { table, ops: [] as Array<[string, unknown[]]> };
    calls.push(call);
    const builder: Record<string, unknown> = {};
    for (const m of ['select', 'eq', 'gte', 'order', 'limit', 'range', 'in']) {
      builder[m] = (...args: unknown[]) => {
        call.ops.push([m, args]);
        return builder;
      };
    }
    builder.then = (
      resolve: (v: TableResult) => unknown,
      reject: (e: unknown) => unknown,
    ) => {
      const queue = queues[table] ?? [];
      const next = queue.length > 1 ? queue.shift()! : queue[0];
      return Promise.resolve(next ?? { data: [], error: null }).then(
        resolve,
        reject,
      );
    };
    return builder;
  });
  return { client: { from }, from, calls };
}

type TaskType = 'check-critical-urls' | 'check-random-sample';

function buildJobProcessor(
  taskType: TaskType,
  queues: Record<string, TableResult[]>,
) {
  const configService = { get: (k: string) => process.env[k] } as never;
  const jobHealth = {
    recordSuccess: jest.fn().mockResolvedValue(undefined),
    recordFailure: jest.fn().mockResolvedValue(undefined),
  };
  const processor = new SeoMonitorProcessor(
    configService,
    {} as never,
    jobHealth as never,
  );
  const mock = tableMock(queues);
  (processor as unknown as { supabase: unknown }).supabase = mock.client;
  const callRpc = jest.fn();
  (processor as unknown as { callRpc: unknown }).callRpc = callRpc;
  const job = {
    id: 'test-1',
    data: { taskType, triggeredBy: 'api' },
    progress: jest.fn().mockResolvedValue(undefined),
  };
  const run = () => processor.handleMonitoring(job as never);
  return { processor, mock, jobHealth, callRpc, run, job };
}

const buildSampleProcessor = (queues: Record<string, TableResult[]>) =>
  buildJobProcessor('check-random-sample', queues);

/** Lecture de présence attendue pour une page : sa table et ses deux filtres. */
const probeOf = (typeId: number, gammeId: number) => ({
  table: 'pieces_relation_type',
  ops: expect.arrayContaining([
    ['eq', ['rtp_type_id', typeId]],
    ['eq', ['rtp_pg_id', gammeId]],
  ]),
});

/** Rend le journal d'erreurs muet et en garde les alertes structurées, dans l'ordre. */
function captureAlerts() {
  const alerts: unknown[] = [];
  jest
    .spyOn(Logger.prototype, 'error')
    .mockImplementation((message: unknown) => {
      if (typeof message === 'object') alerts.push(message);
    });
  return alerts;
}

describe('SeoMonitorProcessor — échantillon aléatoire (#2144)', () => {
  const mockedIndex = getTypeModelIndex as jest.MockedFunction<
    typeof getTypeModelIndex
  >;

  beforeEach(() => {
    mockedIndex.mockReset();
    jest.spyOn(Math, 'random').mockReturnValue(0.5);
  });

  afterEach(() => {
    jest.restoreAllMocks();
  });

  it('tire dans __sitemap_p_link, écarte les types périmés et teste les pages restantes', async () => {
    // type 10 vivant (modèle 100), type 20 orphelin, type 30 rattaché ailleurs
    mockedIndex.mockResolvedValue(
      new Map<number, number | null>([
        [10, 100],
        [30, 999],
      ]),
    );
    const { mock, jobHealth, callRpc, run } = buildSampleProcessor({
      __sitemap_p_link: [
        { data: [{ map_id: 1000 }], error: null },
        { data: [linkRow(11, 10)], error: null },
        { data: [linkRow(12, 20)], error: null },
        { data: [linkRow(13, 30)], error: null },
        { data: [linkRow(11, 10)], error: null }, // doublon, puis répété
      ],
      pieces_relation_type: [{ data: rows(5), error: null }],
    });

    const result = await run();

    expect(callRpc).not.toHaveBeenCalled();
    const sampleCalls = mock.calls.filter(
      (c) => c.table === '__sitemap_p_link',
    );
    // 1 lecture de la borne + 20 tirages
    expect(sampleCalls).toHaveLength(21);
    expect(sampleCalls[0]?.ops).toContainEqual([
      'order',
      ['map_id', { ascending: false }],
    ]);
    // Math.random = 0.5, max = 1000 → point de départ 501
    expect(sampleCalls[1]?.ops).toContainEqual(['gte', ['map_id', 501]]);
    expect(sampleCalls[1]?.ops).toContainEqual(['limit', [1]]);

    const probes = mock.calls.filter((c) => c.table === 'pieces_relation_type');
    expect(probes).toHaveLength(1);
    expect(probes[0]?.ops).toContainEqual(['eq', ['rtp_type_id', 10]]);
    expect(probes[0]?.ops).toContainEqual(['eq', ['rtp_pg_id', 7]]);
    expect(result.totalChecked).toBe(1);
    expect(result.okCount).toBe(1);
    expect(jobHealth.recordSuccess).toHaveBeenCalledTimes(1);
  });

  it('vérifie chaque page tirée, dans l’ordre du tirage, avec sa progression et ses alertes', async () => {
    const alerts = captureAlerts();
    mockedIndex.mockResolvedValue(
      new Map<number, number | null>([
        [10, 100],
        [20, 200],
        [30, 300],
      ]),
    );
    const { mock, jobHealth, run, job } = buildSampleProcessor({
      __sitemap_p_link: [
        { data: [{ map_id: 1000 }], error: null },
        { data: [linkRow(11, 10, 100)], error: null },
        { data: [{ ...linkRow(12, 20, 200), map_pg_id: 82 }], error: null },
        { data: [{ ...linkRow(13, 30, 300), map_pg_id: 402 }], error: null },
      ],
      pieces_relation_type: [
        { data: rows(5), error: null },
        { data: [], error: null },
        { data: rows(2), error: null },
      ],
    });

    const result = await run();

    expect(
      mock.calls.filter((c) => c.table === 'pieces_relation_type'),
    ).toEqual([probeOf(10, 7), probeOf(20, 82), probeOf(30, 402)]);
    // 10 au départ, 80 points répartis sur les 3 pages retenues (pas sur les
    // 20 tirages), puis analyse (90) et fin (100).
    expect(job.progress.mock.calls).toEqual([
      [10],
      [36],
      [63],
      [90],
      [90],
      [100],
    ]);

    const missing = {
      url: '/pieces/filtre-a-huile-82/peugeot-128/partner-i-200/1-4-20.html',
      typeId: 20,
      gammeId: 82,
      piecesCount: 0,
    };
    const scarce = {
      url: '/pieces/filtre-a-huile-402/peugeot-128/partner-i-300/1-4-30.html',
      typeId: 30,
      gammeId: 402,
      piecesCount: 2,
    };
    expect(result).toMatchObject({
      totalChecked: 3,
      okCount: 1,
      warningCount: 1,
      errorCount: 1,
      alerts: [
        { ...missing, status: 'error' },
        { ...scarce, status: 'warning' },
      ],
    });
    expect(alerts).toMatchObject([
      { event: 'seo_page_no_results', severity: 'critical', ...missing },
      { event: 'seo_page_no_results', severity: 'warning', ...scarce },
    ]);
    expect(jobHealth.recordSuccess).toHaveBeenCalledTimes(1);
  });

  it('progression refusée en cours de boucle → le job échoue et les pages suivantes ne sont pas lues', async () => {
    captureAlerts();
    mockedIndex.mockResolvedValue(
      new Map<number, number | null>([
        [10, 100],
        [20, 200],
        [30, 300],
      ]),
    );
    const { mock, jobHealth, run, job } = buildSampleProcessor({
      __sitemap_p_link: [
        { data: [{ map_id: 1000 }], error: null },
        { data: [linkRow(11, 10, 100)], error: null },
        { data: [linkRow(12, 20, 200)], error: null },
        { data: [linkRow(13, 30, 300)], error: null },
      ],
      pieces_relation_type: [{ data: rows(5), error: null }],
    });
    // Départ, page 1, puis refus après la page 2.
    job.progress
      .mockResolvedValueOnce(undefined)
      .mockResolvedValueOnce(undefined)
      .mockRejectedValueOnce(new Error('progression refusée'));

    await expect(run()).rejects.toThrow('progression refusée');
    expect(
      mock.calls.filter((c) => c.table === 'pieces_relation_type'),
    ).toEqual([probeOf(10, 7), probeOf(20, 7)]);
    expect(jobHealth.recordSuccess).not.toHaveBeenCalled();
  });

  it('lecture de la borne en erreur → le job échoue, aucun succès enregistré', async () => {
    const { jobHealth, run } = buildSampleProcessor({
      __sitemap_p_link: [{ data: null, error: { message: 'timeout' } }],
    });

    await expect(run()).rejects.toThrow(/__sitemap_p_link.*timeout/);
    expect(jobHealth.recordSuccess).not.toHaveBeenCalled();
  });

  it('table vide → le job échoue', async () => {
    const { jobHealth, run } = buildSampleProcessor({
      __sitemap_p_link: [{ data: [], error: null }],
    });

    await expect(run()).rejects.toThrow(/est vide/);
    expect(jobHealth.recordSuccess).not.toHaveBeenCalled();
  });

  it('tirage en erreur → le job échoue', async () => {
    const { jobHealth, run } = buildSampleProcessor({
      __sitemap_p_link: [
        { data: [{ map_id: 1000 }], error: null },
        { data: null, error: { message: 'connection reset' } },
      ],
    });

    await expect(run()).rejects.toThrow(/tirage.*connection reset/);
    expect(jobHealth.recordSuccess).not.toHaveBeenCalled();
  });

  it('aucune page servie après filtrage → le job échoue (jamais 0 page en succès)', async () => {
    mockedIndex.mockResolvedValue(new Map<number, number | null>());
    const { jobHealth, run, mock } = buildSampleProcessor({
      __sitemap_p_link: [
        { data: [{ map_id: 1000 }], error: null },
        { data: [linkRow(12, 20)], error: null },
      ],
    });

    await expect(run()).rejects.toThrow(/Échantillon aléatoire vide/);
    expect(jobHealth.recordSuccess).not.toHaveBeenCalled();
    expect(
      mock.calls.filter((c) => c.table === 'pieces_relation_type'),
    ).toHaveLength(0);
  });

  it('auto_type illisible → le job échoue', async () => {
    mockedIndex.mockRejectedValue(new Error('auto_type read failed'));
    const { jobHealth, run } = buildSampleProcessor({
      __sitemap_p_link: [
        { data: [{ map_id: 1000 }], error: null },
        { data: [linkRow(11, 10)], error: null },
      ],
    });

    await expect(run()).rejects.toThrow(/auto_type read failed/);
    expect(jobHealth.recordSuccess).not.toHaveBeenCalled();
  });

  it("un job échoué alimente l'alerte existante (recordFailure)", () => {
    const { processor, jobHealth } = buildSampleProcessor({});

    processor.handleFailedJob(
      { id: 'test-1', attemptsMade: 2 } as never,
      new Error('Échantillon aléatoire vide'),
    );

    expect(jobHealth.recordFailure).toHaveBeenCalledWith(
      'seo-monitor',
      'Échantillon aléatoire vide',
    );
  });
});

/**
 * Pages critiques : liste fixe du processeur, reprise ici à la main. Une page
 * perdue, déplacée ou associée à un autre couple type + gamme doit se voir ;
 * un changement voulu de la liste se reporte dans ce tableau.
 */
describe('SeoMonitorProcessor — pages critiques', () => {
  const CRITICAL_PAGES: Array<{
    url: string;
    typeId: number;
    gammeId: number;
  }> = [
    {
      url: '/pieces/filtre-a-huile-7/peugeot-128/partner-i-combispace-128094/1-4-phase-1-8217.html',
      typeId: 8217,
      gammeId: 7,
    },
    {
      url: '/pieces/filtre-a-huile-7/peugeot-128/partner-i-128093/1-4-phase-1-7977.html',
      typeId: 7977,
      gammeId: 7,
    },
    {
      url: '/pieces/disque-de-frein-82/volkswagen-173/golf-vi-173046/2-0-gti-30971.html',
      typeId: 30971,
      gammeId: 82,
    },
    {
      url: '/pieces/disque-de-frein-82/volkswagen-173/golf-vi-173046/1-6-29991.html',
      typeId: 29991,
      gammeId: 82,
    },
    {
      url: '/pieces/plaquette-de-frein-402/volkswagen-173/transporter-iv-fourgon-173146/2-5-tdi-8773.html',
      typeId: 8773,
      gammeId: 402,
    },
    {
      url: '/pieces/plaquette-de-frein-402/volkswagen-173/transporter-iv-fourgon-173146/1-9-td-6318.html',
      typeId: 6318,
      gammeId: 402,
    },
    {
      url: '/pieces/amortisseur-854/bmw-33/serie-3-e46-33027/2-2-320-i-15452.html',
      typeId: 15452,
      gammeId: 854,
    },
    {
      url: '/pieces/amortisseur-854/bmw-33/serie-3-e46-33027/1-9-316-i-11042.html',
      typeId: 11042,
      gammeId: 854,
    },
  ];
  const ALL_PROBES = CRITICAL_PAGES.map((p) => probeOf(p.typeId, p.gammeId));

  const buildCriticalProcessor = (probes: TableResult[]) =>
    buildJobProcessor('check-critical-urls', { pieces_relation_type: probes });

  afterEach(() => {
    jest.restoreAllMocks();
  });

  it('lit les 8 pages dans l’ordre, avec leur type et leur gamme, et avance de 10 par page', async () => {
    const alerts = captureAlerts();
    const { mock, jobHealth, callRpc, run, job } = buildCriticalProcessor([
      { data: rows(5), error: null },
    ]);

    const result = await run();

    expect(mock.calls).toEqual(ALL_PROBES);
    expect(callRpc).not.toHaveBeenCalled();
    // 10 au départ, 8 pages, puis analyse (90) et fin (100).
    expect(job.progress.mock.calls).toEqual([
      [10],
      [20],
      [30],
      [40],
      [50],
      [60],
      [70],
      [80],
      [90],
      [90],
      [100],
    ]);
    expect(result).toMatchObject({
      totalChecked: 8,
      okCount: 8,
      warningCount: 0,
      errorCount: 0,
      alerts: [],
    });
    expect(alerts).toEqual([]);
    expect(jobHealth.recordSuccess).toHaveBeenCalledTimes(1);
    expect(jobHealth.recordSuccess).toHaveBeenCalledWith(
      'seo-monitor',
      expect.any(Number),
    );
  });

  it('une page en erreur n’arrête pas la boucle, et chaque alerte désigne sa page', async () => {
    const alerts = captureAlerts();
    const { mock, jobHealth, run } = buildCriticalProcessor([
      { data: [], error: null },
      { data: rows(3), error: null },
      { data: rows(5), error: null },
      { data: null, error: { message: 'connection reset' } },
      { data: rows(5), error: null },
    ]);

    const result = await run();

    expect(mock.calls).toEqual(ALL_PROBES);
    expect(result).toMatchObject({
      totalChecked: 8,
      okCount: 5,
      warningCount: 1,
      errorCount: 2,
      alerts: [
        { ...CRITICAL_PAGES[0], status: 'error', piecesCount: 0 },
        { ...CRITICAL_PAGES[1], status: 'warning', piecesCount: 3 },
        { ...CRITICAL_PAGES[3], status: 'error', piecesCount: -1 },
      ],
    });
    expect(alerts).toMatchObject([
      { ...CRITICAL_PAGES[0], severity: 'critical', piecesCount: 0 },
      { ...CRITICAL_PAGES[1], severity: 'warning', piecesCount: 3 },
      { ...CRITICAL_PAGES[3], severity: 'critical', piecesCount: -1 },
    ]);
    expect(jobHealth.recordSuccess).toHaveBeenCalledTimes(1);
  });

  it('peu de pièces sans aucune erreur → rapporté dans le résultat, sans alerte', async () => {
    const alerts = captureAlerts();
    const { run } = buildCriticalProcessor([
      { data: rows(4), error: null },
      { data: rows(5), error: null },
    ]);

    const result = await run();

    expect(result).toMatchObject({
      okCount: 7,
      warningCount: 1,
      errorCount: 0,
      alerts: [{ ...CRITICAL_PAGES[0], status: 'warning', piecesCount: 4 }],
    });
    expect(alerts).toEqual([]);
  });

  it('progression refusée en cours de boucle → le job échoue et les pages suivantes ne sont pas lues', async () => {
    captureAlerts();
    const { mock, jobHealth, run, job } = buildCriticalProcessor([
      { data: rows(5), error: null },
    ]);
    // Départ, page 1, puis refus après la page 2.
    job.progress
      .mockResolvedValueOnce(undefined)
      .mockResolvedValueOnce(undefined)
      .mockRejectedValueOnce(new Error('progression refusée'));

    await expect(run()).rejects.toThrow('progression refusée');
    expect(mock.calls).toEqual(ALL_PROBES.slice(0, 2));
    expect(jobHealth.recordSuccess).not.toHaveBeenCalled();
  });
});
