/**
 * Unit tests for Ga4DailyFetcherService — hostName anti-pollution guard.
 *
 * Garantit que les requêtes GA4 filtrent sur le hostname de PROD
 * (SITE_HOSTNAME) pour exclure le trafic localhost (CI headless E2E/Lighthouse).
 * Cf. mémoire ga4_prod_tag_not_env_gated_ci_localhost_pollution + PR #1115.
 */
import { protos } from '@google-analytics/data';
import { Test } from '@nestjs/testing';
import { ConfigService } from '@nestjs/config';
import { SITE_HOSTNAME } from '@config/site.constants';
import { Ga4DailyFetcherService } from './ga4-daily-fetcher.service';
import { reconcileGa4DayRows, type Ga4ReportCell } from './ga4-day-rows';
import { GoogleCredentialsService } from './google-credentials.service';
import { SeoMonitoringRunsService } from './seo-monitoring-runs.service';

// Base Supabase en mémoire (présence par date + upsert idempotent date,page,channel).
type Row = Record<string, any>;
const mockGa4Db: {
  rows: Map<string, Row>;
  upserts: Row[][];
  presenceReads: string[];
} = { rows: new Map(), upserts: [], presenceReads: [] };

jest.mock('@supabase/supabase-js', () => ({
  createClient: jest.fn(() => ({
    from: () => ({
      select: () => {
        let date: string | undefined;
        const q: any = {
          eq: (_c: string, v: string) => {
            date = v;
            return q;
          },
          limit: () => q,
          then: (resolve: (v: any) => void) => {
            mockGa4Db.presenceReads.push(date!);
            const found = [...mockGa4Db.rows.values()].some(
              (r) => r.date === date,
            );
            return resolve({ data: found ? [{ date }] : [], error: null });
          },
        };
        return q;
      },
      upsert: async (batch: Row[]) => {
        mockGa4Db.upserts.push(batch);
        for (const r of batch)
          mockGa4Db.rows.set(`${r.date}|${r.page}|${r.channel}`, r);
        return { error: null };
      },
    }),
  })),
}));

function buildService(
  runReport: jest.Mock = jest.fn().mockResolvedValue([{ rows: [] }]),
  env: Record<string, string> = {},
) {
  const credentialsMock = {
    isMonitoringEnabled: jest.fn().mockReturnValue(true),
    getGA4Client: jest.fn().mockReturnValue({ runReport }),
    getGA4PropertyName: jest.fn().mockReturnValue('properties/311870207'),
  } as unknown as GoogleCredentialsService;

  const runsServiceMock = {
    logStarted: jest.fn().mockResolvedValue('test-run-id'),
    logCompleted: jest.fn().mockResolvedValue(undefined),
    logFailed: jest.fn().mockResolvedValue(undefined),
  };

  return Test.createTestingModule({
    providers: [
      Ga4DailyFetcherService,
      { provide: GoogleCredentialsService, useValue: credentialsMock },
      { provide: SeoMonitoringRunsService, useValue: runsServiceMock },
      {
        provide: ConfigService,
        useValue: {
          get: (k: string) =>
            k === 'SUPABASE_URL' ? 'https://mock.supabase.co' : env[k],
        },
      },
    ],
  })
    .compile()
    .then((moduleRef) => {
      const service = moduleRef.get(Ga4DailyFetcherService);
      return { service, runReport, runs: runsServiceMock };
    });
}

describe('Ga4DailyFetcherService — hostName anti-pollution guard', () => {
  it('SITE_HOSTNAME dérive bien le host nu de PROD', () => {
    expect(SITE_HOSTNAME).toBe('www.automecanik.com');
  });

  it('sans segment pagePath → filtre hostName EXACT seul', async () => {
    const { service, runReport } = await buildService();

    await service.fetchAndPersist({ date: '2026-06-22', dryRun: true });

    expect(runReport).toHaveBeenCalledTimes(1);
    const req = runReport.mock.calls[0][0];
    expect(req.dimensionFilter).toEqual({
      filter: {
        fieldName: 'hostName',
        stringFilter: { matchType: 'EXACT', value: SITE_HOSTNAME },
      },
    });
  });

  it('avec segment pagePath → andGroup [hostName, pagePath]', async () => {
    const { service, runReport } = await buildService();

    await service.fetchAndPersist({
      date: '2026-06-22',
      pagePathPatterns: ['/pieces'],
      dryRun: true,
    });

    expect(runReport).toHaveBeenCalledTimes(1);
    const req = runReport.mock.calls[0][0];
    expect(req.dimensionFilter.andGroup.expressions).toHaveLength(2);
    expect(req.dimensionFilter.andGroup.expressions[0]).toEqual({
      filter: {
        fieldName: 'hostName',
        stringFilter: { matchType: 'EXACT', value: SITE_HOSTNAME },
      },
    });
    expect(req.dimensionFilter.andGroup.expressions[1]).toEqual({
      filter: {
        fieldName: 'pagePath',
        stringFilter: { matchType: 'CONTAINS', value: '/pieces' },
      },
    });
  });
});

// ─── Rattrapage des trous + pagination + dry-run (2026-09-11) ───────────────

const WINDOW_ENV = {
  SEO_GA4_ROLLING_DAYS: '1',
  SEO_GA4_BACKFILL_LOOKBACK_DAYS: '6',
  SEO_GA4_BACKFILL_MAX_DAYS_PER_RUN: '2',
  SEO_GA4_BACKFILL_FLOOR_DATE: '2026-04-01',
};

function ga4Row(page: string) {
  return {
    dimensionValues: [{ value: page }, { value: 'Organic Search' }],
    metricValues: [
      { value: '3' },
      { value: '1' },
      { value: '0.5' },
      { value: '42' },
    ],
  };
}

function seedPresent(dates: string[]) {
  for (const d of dates) {
    mockGa4Db.rows.set(`${d}|/x|organic search`, {
      date: d,
      page: '/x',
      channel: 'organic search',
    });
  }
}

describe('Ga4DailyFetcherService — rattrapage des trous', () => {
  beforeEach(() => {
    mockGa4Db.rows = new Map();
    mockGa4Db.upserts = [];
    mockGa4Db.presenceReads = [];
  });

  it('dry-run : aucun journal ni upsert (fetchAndPersist)', async () => {
    const runReport = jest
      .fn()
      .mockResolvedValue([{ rows: [ga4Row('/pieces/a')], rowCount: 1 }]);
    const { service, runs } = await buildService(runReport);
    const r = await service.fetchAndPersist({
      date: '2026-09-08',
      dryRun: true,
    });
    expect(r.rowsFetched).toBe(1);
    expect(r.rowsInserted).toBe(0);
    expect(runs.logStarted).not.toHaveBeenCalled();
    expect(runs.logCompleted).not.toHaveBeenCalled();
    expect(mockGa4Db.upserts).toHaveLength(0);
  });

  it('fenêtre : ancre + jours ABSENTS plafonnés, plus anciens d’abord ; présence lue hors refresh seulement', async () => {
    // Fenêtre 09-03..09-08, refresh = 09-08 ; présents 09-04, 09-06 → absents 09-03, 09-05, 09-07.
    seedPresent(['2026-09-04', '2026-09-06']);
    const runReport = jest.fn().mockImplementation((req: any) =>
      Promise.resolve([
        {
          rows: [ga4Row(`/pieces/${req.dateRanges[0].startDate}`)],
          rowCount: 1,
        },
      ]),
    );
    const { service, runs } = await buildService(runReport, WINDOW_ENV);
    const r = await service.fetchAndPersistWindow({
      anchorDate: '2026-09-08',
      triggeredBy: 'scheduler',
    });

    expect(mockGa4Db.presenceReads.sort()).toEqual([
      '2026-09-03',
      '2026-09-04',
      '2026-09-05',
      '2026-09-06',
      '2026-09-07',
    ]);
    expect(r.dates.refresh).toEqual(['2026-09-08']);
    expect(r.dates.backfill).toEqual(['2026-09-03', '2026-09-05']);
    expect(r.dates.deferred).toEqual(['2026-09-07']);
    expect(
      runReport.mock.calls.map((c) => c[0].dateRanges[0].startDate),
    ).toEqual(['2026-09-08', '2026-09-03', '2026-09-05']);
    expect(r.dates.ingested).toEqual([
      '2026-09-08',
      '2026-09-03',
      '2026-09-05',
    ]);
    expect(
      mockGa4Db.upserts
        .flat()
        .every((row) => typeof row.fetched_at === 'string'),
    ).toBe(true);
    expect(runs.logCompleted).toHaveBeenCalledTimes(1);
    expect(runs.logCompleted.mock.calls[0][1].extra.dates.deferred_count).toBe(
      1,
    );
  });

  it('réponse vide : rien écrit, avertissement explicite avec la raison GA4', async () => {
    const runReport = jest
      .fn()
      .mockResolvedValue([{ rows: [], metadata: { emptyReason: 'NO_DATA' } }]);
    const { service } = await buildService(runReport, {
      ...WINDOW_ENV,
      SEO_GA4_BACKFILL_MAX_DAYS_PER_RUN: '0',
    });
    const r = await service.fetchAndPersistWindow({ anchorDate: '2026-09-08' });
    expect(r.dates.empty).toEqual(['2026-09-08']);
    expect(r.warnings).toContain('ga4_empty:2026-09-08:NO_DATA');
    expect(mockGa4Db.upserts).toHaveLength(0);
  });

  it('pagination : rowCount > lignes reçues → 2e appel avec offset', async () => {
    const runReport = jest
      .fn()
      .mockResolvedValueOnce([
        { rows: [ga4Row('/a'), ga4Row('/b')], rowCount: 3 },
      ])
      .mockResolvedValueOnce([{ rows: [ga4Row('/c')], rowCount: 3 }]);
    const { service } = await buildService(runReport);
    const r = await service.fetchAndPersist({
      date: '2026-09-08',
      rowLimit: 2,
    });
    expect(runReport).toHaveBeenCalledTimes(2);
    expect(runReport.mock.calls[0][0].offset).toBeUndefined();
    expect(runReport.mock.calls[1][0].offset).toBe(2);
    expect(r.rowsInserted).toBe(3);
  });

  it('erreur gRPC quota (8) : run arrêté ; erreur réseau : jour en échec, run poursuivi', async () => {
    const quota = jest
      .fn()
      .mockRejectedValue(
        Object.assign(new Error('RESOURCE_EXHAUSTED'), { code: 8 }),
      );
    const a = await buildService(quota, WINDOW_ENV);
    await expect(
      a.service.fetchAndPersistWindow({ anchorDate: '2026-09-08' }),
    ).rejects.toThrow('RESOURCE_EXHAUSTED');
    expect(quota).toHaveBeenCalledTimes(1);
    expect(a.runs.logFailed.mock.calls[0][1].errorClass).toBe('quota_exceeded');

    const flaky = jest
      .fn()
      .mockRejectedValueOnce(
        Object.assign(new Error('socket hang up'), { code: 14 }),
      )
      .mockResolvedValue([{ rows: [ga4Row('/ok')], rowCount: 1 }]);
    const b = await buildService(flaky, WINDOW_ENV);
    const r = await b.service.fetchAndPersistWindow({
      anchorDate: '2026-09-08',
    });
    expect(r.dates.failed).toEqual([
      expect.objectContaining({ date: '2026-09-08', errorClass: 'network' }),
    ]);
    expect(r.dates.ingested.length).toBeGreaterThan(0);
    expect(b.runs.logFailed).toHaveBeenCalledTimes(1);
  });
});

// ─── GA4 2027 : chaîne vide à la place de « (not set) » (mandat JD) ─────────
//
// Annonce Google du 11 déc. 2026 : début 2027, une dimension sans donnée n'est
// plus rendue « (not set) » mais « "" ». Les fixtures ci-dessous donnent la
// même journée sous les trois formes possibles de l'absence.

type Ga4Metrics = [
  sessions: number,
  keyEvents: number,
  bounceRate: number,
  avgSessionDuration: number,
];

/** Ligne `runReport` ; `undefined` = valeur de dimension manquante. */
function ga4Cell(
  page: string | undefined,
  channel: string | undefined,
  m: Ga4Metrics = [3, 1, 0.5, 42],
) {
  return {
    dimensionValues: [
      page === undefined ? {} : { value: page },
      channel === undefined ? {} : { value: channel },
    ],
    metricValues: m.map((v) => ({ value: String(v) })),
  };
}

/** Une journée au grain pagePath × canal ; `absent` = forme de l'absence. */
function ga4DayResponse(absent: string | undefined) {
  return [
    ga4Cell('/', 'Direct', [40, 0, 0.5, 30]),
    ga4Cell('/', absent, [6, 0, 1, 0]),
    ga4Cell('/pieces/a', 'Organic Search', [20, 2, 0.25, 80]),
    ga4Cell('/pieces/a', absent, [5, 1, 0.4, 12]),
    ga4Cell(absent, 'Direct', [7, 0, 1, 0]),
    ga4Cell(absent, absent, [2, 0, 1, 0]),
    ga4Cell('(other)', 'Organic Social', [4, 0, 0.5, 10]),
  ];
}
const GA4_RESPONSE_BEFORE_2027 = ga4DayResponse('(not set)');
const GA4_RESPONSE_AFTER_2027 = ga4DayResponse('');
const GA4_RESPONSE_MISSING_VALUE = ga4DayResponse(undefined);
const GA4_DAY = '2027-01-15';

/** Lignes en base, sans `fetched_at`, triées par clé. */
function storedRows() {
  return [...mockGa4Db.rows.entries()]
    .sort(([a], [b]) => a.localeCompare(b))
    .map(([, { fetched_at: _fetchedAt, ...row }]) => row);
}
const total = (rows: Row[], k: 'sessions' | 'conversions') =>
  rows.reduce((s, r) => s + r[k], 0);

async function ingest(rows: unknown[], opts: Record<string, unknown> = {}) {
  const runReport = jest
    .fn()
    .mockResolvedValue([{ rows, rowCount: rows.length }]);
  const { service, runs } = await buildService(runReport);
  const result = await service.fetchAndPersist({ date: GA4_DAY, ...opts });
  return { result, runReport, runs };
}

describe('Ga4DailyFetcherService — dimension absente, avant et après 2027', () => {
  beforeEach(() => {
    mockGa4Db.rows = new Map();
    mockGa4Db.upserts = [];
    mockGa4Db.presenceReads = [];
  });

  it('« (not set) », chaîne vide et valeur manquante : mêmes lignes stockées, jamais « organic »', async () => {
    const stored: Row[][] = [];
    for (const response of [
      GA4_RESPONSE_BEFORE_2027,
      GA4_RESPONSE_AFTER_2027,
      GA4_RESPONSE_MISSING_VALUE,
    ]) {
      mockGa4Db.rows = new Map();
      const { result } = await ingest(response);
      expect(result.warnings).toEqual([]);
      expect(result.rowsInserted).toBe(7);
      stored.push(storedRows());
    }
    expect(stored[1]).toEqual(stored[0]);
    expect(stored[2]).toEqual(stored[0]);

    const rows = stored[0];
    expect(rows.map((r) => [r.page, r.channel, r.sessions])).toEqual([
      ['(not set)', '(not set)', 2],
      ['(not set)', 'direct', 7],
      ['(other)', 'organic social', 4],
      ['/', '(not set)', 6],
      ['/', 'direct', 40],
      ['/pieces/a', '(not set)', 5],
      ['/pieces/a', 'organic search', 20],
    ]);
    // Aucune absence reclassée en trafic organique.
    expect(rows.some((r) => r.channel === 'organic')).toBe(false);
    expect(
      total(
        rows.filter((r) => r.channel === 'organic search'),
        'sessions',
      ),
    ).toBe(20);
    // Grain identique : sessions et événements clés conservés.
    expect(total(rows, 'sessions')).toBe(84);
    expect(total(rows, 'conversions')).toBe(3);
    // Métriques non additives recopiées telles quelles, jamais recalculées.
    expect(rows[5]).toMatchObject({
      bounce_rate: 0.4,
      avg_session_duration: 12,
    });
  });

  it('accueil « / » : jamais confondu avec un chemin absent', async () => {
    await ingest(GA4_RESPONSE_AFTER_2027);
    const rows = storedRows();
    expect(
      total(
        rows.filter((r) => r.page === '/'),
        'sessions',
      ),
    ).toBe(46);
    expect(
      total(
        rows.filter((r) => r.page === '(not set)'),
        'sessions',
      ),
    ).toBe(9);
    expect(rows.some((r) => r.page === '')).toBe(false);
  });

  it('réimportation après la bascule : mêmes clés, aucune ligne en double', async () => {
    await ingest(GA4_RESPONSE_BEFORE_2027);
    const before = storedRows();
    await ingest(GA4_RESPONSE_AFTER_2027);
    await ingest(GA4_RESPONSE_AFTER_2027);
    expect(storedRows()).toEqual(before);
    expect(mockGa4Db.rows.size).toBe(7);
    for (const batch of mockGa4Db.upserts) {
      const keys = batch.map((r) => `${r.page}|${r.channel}`);
      expect(new Set(keys).size).toBe(keys.length);
    }
  });

  it('requête GA4 inchangée : mêmes dimensions, filtres, période et métriques, sans emptyFilter', async () => {
    const a = await ingest(GA4_RESPONSE_BEFORE_2027);
    const b = await ingest(GA4_RESPONSE_AFTER_2027);
    const req = a.runReport.mock.calls[0][0];
    expect(b.runReport.mock.calls[0][0]).toEqual(req);
    expect(req).toEqual({
      property: 'properties/311870207',
      dateRanges: [{ startDate: GA4_DAY, endDate: GA4_DAY }],
      dimensions: [
        { name: 'pagePath' },
        { name: 'sessionDefaultChannelGroup' },
      ],
      metrics: [
        { name: 'sessions' },
        { name: 'keyEvents' },
        { name: 'bounceRate' },
        { name: 'averageSessionDuration' },
      ],
      dimensionFilter: {
        filter: {
          fieldName: 'hostName',
          stringFilter: { matchType: 'EXACT', value: SITE_HOSTNAME },
        },
      },
      limit: 100000,
    });
    // Un filtre d'exclusion retirerait les sessions non attribuées des totaux.
    expect(JSON.stringify(req)).not.toContain('emptyFilter');
  });

  it('canaux réels conservés tels quels, connus ou non du référentiel', async () => {
    const channels = [
      'Organic Search',
      'Organic Social',
      'Organic Shopping',
      'Direct',
      'Unassigned',
      '(other)',
      'AI Assistant',
      'Canal Inconnu 2027',
    ];
    await ingest(channels.map((c) => ga4Cell('/p', c)));
    expect(storedRows().map((r) => r.channel)).toEqual(
      channels.map((c) => c.toLowerCase()).sort(),
    );
  });

  it('période de bascule, canal absent sous ses deux formes pour une même page : une ligne, taux pondérés par les sessions', async () => {
    const { result, runs } = await ingest([
      ga4Cell('/pieces/a', '(not set)', [30, 1, 0.5, 10]),
      ga4Cell('/pieces/a', '', [10, 2, 0.1, 50]),
      ga4Cell('/pieces/a', 'Organic Search', [20, 2, 0.25, 80]),
    ]);
    expect(result.warnings).toEqual([`ga4_absent_channel_merged:${GA4_DAY}:1`]);
    expect(runs.logCompleted.mock.calls[0][1].warnings).toEqual(
      result.warnings,
    );
    const rows = storedRows();
    expect(rows).toHaveLength(2);
    expect(rows[0]).toMatchObject({
      page: '/pieces/a',
      channel: '(not set)',
      sessions: 40,
      conversions: 3,
    });
    // (30 × 0,5 + 10 × 0,1) / 40 et (30 × 10 + 10 × 50) / 40 — ni somme ni moyenne simple.
    expect(rows[0].bounce_rate).toBeCloseTo(0.4, 10);
    expect(rows[0].avg_session_duration).toBeCloseTo(20, 10);
    expect(rows[1]).toMatchObject({ channel: 'organic search', sessions: 20 });
  });

  it('page absente sous ses deux formes : indépendance non prouvée, clé non écrite, ligne en base intacte', async () => {
    mockGa4Db.rows.set(`${GA4_DAY}|(not set)|direct`, {
      date: GA4_DAY,
      page: '(not set)',
      channel: 'direct',
      sessions: 99,
      conversions: 4,
    });
    const { result } = await ingest([
      ga4Cell('(not set)', 'Direct', [7, 0, 1, 0]),
      ga4Cell('', 'Direct', [5, 0, 1, 0]),
      ga4Cell('/', 'Direct', [40, 0, 0.5, 30]),
    ]);
    expect(result.warnings).toEqual([`ga4_absent_page_collision:${GA4_DAY}:1`]);
    expect(result.rowsInserted).toBe(1);
    expect(mockGa4Db.upserts.flat().map((r) => r.page)).toEqual(['/']);
    expect(mockGa4Db.rows.get(`${GA4_DAY}|(not set)|direct`)).toMatchObject({
      sessions: 99,
      conversions: 4,
    });
  });

  it('même cellule rendue par deux segments ou deux pages de résultats : comptée une fois', async () => {
    const twoSegments = await ingest([ga4Cell('/pieces/a', 'Direct')], {
      pagePathPatterns: ['/pieces', '/pieces/a'],
    });
    expect(twoSegments.runReport).toHaveBeenCalledTimes(2);
    expect(twoSegments.result.warnings).toEqual([
      `ga4_duplicate_cells:${GA4_DAY}:1`,
    ]);
    expect(storedRows().map((r) => r.sessions)).toEqual([3]);

    mockGa4Db.rows = new Map();
    const runReport = jest
      .fn()
      .mockResolvedValueOnce([
        { rows: [ga4Cell('/a', ''), ga4Cell('/b', '')], rowCount: 3 },
      ])
      .mockResolvedValueOnce([{ rows: [ga4Cell('/b', '')], rowCount: 3 }]);
    const { service } = await buildService(runReport);
    const paged = await service.fetchAndPersist({
      date: GA4_DAY,
      rowLimit: 2,
    });
    expect(runReport.mock.calls[1][0].offset).toBe(2);
    expect(paged.warnings).toEqual([`ga4_duplicate_cells:${GA4_DAY}:1`]);
    expect(storedRows().map((r) => [r.page, r.channel, r.sessions])).toEqual([
      ['/a', '(not set)', 3],
      ['/b', '(not set)', 3],
    ]);
  });

  it('dry-run : lignes normalisées comptées, aucune écriture ni journal', async () => {
    const { result, runs } = await ingest(GA4_RESPONSE_AFTER_2027, {
      dryRun: true,
    });
    expect(result.rowsFetched).toBe(7);
    expect(result.rowsInserted).toBe(0);
    expect(mockGa4Db.upserts).toHaveLength(0);
    expect(runs.logStarted).not.toHaveBeenCalled();
  });
});

describe('reconcileGa4DayRows — métriques non additives', () => {
  const c = (
    rawChannel: string | undefined,
    sessions: number,
    bounceRate: number | null,
    avgSessionDuration: number | null,
  ): Ga4ReportCell => ({
    rawPage: '/p',
    rawChannel,
    sessions,
    conversions: 0,
    bounceRate,
    avgSessionDuration,
  });

  it('métrique manquante sur une cellule porteuse de sessions : taux indéterminé (null), pas un zéro', () => {
    const { rows } = reconcileGa4DayRows(GA4_DAY, [
      c('(not set)', 10, 0.5, null),
      c('', 30, 0.1, 20),
    ]);
    expect(rows).toHaveLength(1);
    expect(rows[0].sessions).toBe(40);
    expect(rows[0].bounce_rate).toBeCloseTo(0.2, 10);
    expect(rows[0].avg_session_duration).toBeNull();
  });

  it('cellule sans session : ne pèse pas dans le taux ; aucune session : null', () => {
    const one = reconcileGa4DayRows(GA4_DAY, [
      c('(not set)', 0, 1, 999),
      c(undefined, 8, 0.25, 40),
    ]);
    expect(one.rows[0]).toMatchObject({
      sessions: 8,
      bounce_rate: 0.25,
      avg_session_duration: 40,
    });
    const none = reconcileGa4DayRows(GA4_DAY, [
      c('(not set)', 0, 1, 5),
      c('', 0, 0, 7),
    ]);
    expect(none.rows[0]).toMatchObject({
      sessions: 0,
      bounce_rate: null,
      avg_session_duration: null,
    });
  });

  it('libellé « (Not Set) » et blancs seuls : même absence ; jour vide : aucune ligne ni avertissement', () => {
    const { rows, warnings } = reconcileGa4DayRows(GA4_DAY, [
      { ...c('(Not Set)', 1, 0, 0), rawPage: '   ' },
    ]);
    expect(rows[0]).toMatchObject({ page: '(not set)', channel: '(not set)' });
    expect(warnings).toEqual([]);
    expect(reconcileGa4DayRows(GA4_DAY, [])).toEqual({
      rows: [],
      warnings: [],
    });
  });
});

describe('EmptyFilter — sérialisation réelle par la bibliothèque verrouillée', () => {
  const { Filter, FilterExpression } = protos.google.analytics.data.v1beta;
  const hex = (bytes: Uint8Array) => Buffer.from(bytes).toString('hex');
  const absentPage = { fieldName: 'pagePath', emptyFilter: {} };
  // decode() rend des instances Filter ; le type exposé (IFilter) n’a pas le oneof.
  const oneFilterOf = (
    filter: protos.google.analytics.data.v1beta.IFilter | null | undefined,
  ) => Filter.fromObject(filter ?? {}).oneFilter;

  it('emptyFilter: {} occupe le oneof du filtre et s’encode (champ 8, message vide)', () => {
    const filter = Filter.fromObject(absentPage);
    expect(filter.oneFilter).toBe('emptyFilter');
    expect(hex(Filter.encode(filter).finish())).toBe(
      '0a0870616765506174684200',
    );
  });

  it('notExpression + emptyFilter (exclusion d’une dimension absente) : encodage et relecture', () => {
    const expression = { notExpression: { filter: absentPage } };
    expect(FilterExpression.verify(expression)).toBeNull();
    const bytes = FilterExpression.encode(
      FilterExpression.fromObject(expression),
    ).finish();
    expect(hex(bytes)).toBe('1a0e220c0a0870616765506174684200');
    const back = FilterExpression.decode(bytes);
    expect(back.notExpression?.filter?.fieldName).toBe('pagePath');
    expect(oneFilterOf(back.notExpression?.filter)).toBe('emptyFilter');
  });

  it('se combine au filtre hostName existant dans un andGroup', () => {
    // fromObject : la conversion que le client applique à la requête.
    const message = FilterExpression.fromObject({
      andGroup: {
        expressions: [
          {
            filter: {
              fieldName: 'hostName',
              stringFilter: { matchType: 'EXACT', value: SITE_HOSTNAME },
            },
          },
          { notExpression: { filter: absentPage } },
        ],
      },
    });
    expect(FilterExpression.verify(message)).toBeNull();
    const back = FilterExpression.decode(
      FilterExpression.encode(message).finish(),
    );
    const [host, notAbsent] = back.andGroup?.expressions ?? [];
    expect(host.filter?.stringFilter?.value).toBe(SITE_HOSTNAME);
    expect(oneFilterOf(notAbsent.notExpression?.filter)).toBe('emptyFilter');
  });
});
