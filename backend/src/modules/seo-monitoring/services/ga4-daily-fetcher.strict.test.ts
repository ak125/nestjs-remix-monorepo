/**
 * Ga4DailyFetcherService — journal des runs, sous options TypeScript strictes.
 *
 * Complète ga4-daily-fetcher.test.ts : `expected_pages` facultatif, premier
 * jour en échec, échecs multiples et dry-run. Le vrai SeoMonitoringRunsService
 * écrit dans un Supabase simulé : c'est la ligne de journal émise qui est
 * vérifiée. Ni base, ni API Google, ni réseau.
 */
import { ConfigService } from '@nestjs/config';
import { Logger } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import {
  Ga4DailyFetcherService,
  type Ga4FetchOptions,
} from './ga4-daily-fetcher.service';
import { GoogleCredentialsService } from './google-credentials.service';
import { SeoMonitoringRunsService } from './seo-monitoring-runs.service';

interface JournalEvent {
  event_type: string;
  severity: string;
  payload: Record<string, unknown>;
}

const mockDb: {
  present: string[];
  events: JournalEvent[];
  upserts: Array<Array<{ date: string }>>;
} = { present: [], events: [], upserts: [] };

jest.mock('@supabase/supabase-js', () => ({
  createClient: () => ({
    from: (table: string) =>
      table === '__seo_event_log'
        ? {
            insert: async (event: JournalEvent): Promise<{ error: null }> => {
              mockDb.events.push(event);
              return { error: null };
            },
          }
        : {
            select: () => ({
              eq: (_column: string, date: string) => ({
                limit: async (): Promise<{
                  data: Array<{ date: string }>;
                  error: null;
                }> => ({
                  data: mockDb.present.includes(date) ? [{ date }] : [],
                  error: null,
                }),
              }),
            }),
            upsert: async (
              batch: Array<{ date: string }>,
            ): Promise<{ error: null }> => {
              mockDb.upserts.push(batch);
              return { error: null };
            },
          },
  }),
}));

const ANCHOR = '2026-09-08';
const PROPERTY = 'properties/1';
// Fenêtre 09-03..09-08, rafraîchissement 09-08, deux jours rattrapés par run.
const WINDOW_ENV: Record<string, string> = {
  SEO_GA4_ROLLING_DAYS: '1',
  SEO_GA4_BACKFILL_LOOKBACK_DAYS: '6',
  SEO_GA4_BACKFILL_MAX_DAYS_PER_RUN: '2',
  SEO_GA4_BACKFILL_FLOOR_DATE: '2026-04-01',
};

const grpcError = (message: string, code: number) =>
  Object.assign(new Error(message), { code });

/** Une ligne GA4 par jour, sauf pour les jours de `failures`, qui échouent. */
async function build(failures: Record<string, Error> = {}) {
  const requestedDays: string[] = [];
  const runReport = async (req: {
    dateRanges: Array<{ startDate: string }>;
  }) => {
    const day = req.dateRanges.map((range) => range.startDate).join();
    requestedDays.push(day);
    const failure = failures[day];
    if (failure) throw failure;
    return [
      {
        rows: [
          {
            dimensionValues: [{ value: '/pieces/a' }, { value: 'Direct' }],
            metricValues: [{ value: '3' }, { value: '1' }],
          },
        ],
        rowCount: 1,
      },
    ];
  };
  const moduleRef = await Test.createTestingModule({
    providers: [
      Ga4DailyFetcherService,
      SeoMonitoringRunsService,
      {
        provide: GoogleCredentialsService,
        useValue: {
          isMonitoringEnabled: () => true,
          getGA4Client: () => ({ runReport }),
          getGA4PropertyName: () => PROPERTY,
        },
      },
      {
        provide: ConfigService,
        useValue: {
          get: (key: string) =>
            key === 'SUPABASE_URL' ? 'https://mock.invalid' : WINDOW_ENV[key],
        },
      },
    ],
  }).compile();
  return { service: moduleRef.get(Ga4DailyFetcherService), requestedDays };
}

const eventTypes = () => mockDb.events.map((event) => event.event_type);

beforeEach(() => {
  mockDb.present = [];
  mockDb.events = [];
  mockDb.upserts = [];
  for (const level of ['log', 'warn', 'error'] as const) {
    jest.spyOn(Logger.prototype, level).mockImplementation(() => undefined);
  }
});

afterEach(() => {
  jest.restoreAllMocks();
});

describe('Ga4DailyFetcherService — expected_pages du journal', () => {
  const cases: Array<
    [string, Pick<Ga4FetchOptions, 'pagePathPatterns'>, number | null, number]
  > = [
    ['segments absents', {}, null, 1],
    ['liste vide', { pagePathPatterns: [] }, 0, 0],
    ['un segment', { pagePathPatterns: ['/pieces'] }, 1, 1],
    ['deux segments', { pagePathPatterns: ['/pieces', '/blog'] }, 2, 2],
  ];

  it.each(cases)(
    '%s : valeur journalisée et nombre d’appels GA4',
    async (_label, options, expectedPages, apiCalls) => {
      const { service, requestedDays } = await build();
      const result = await service.fetchAndPersist({
        date: ANCHOR,
        ...options,
      });

      expect(mockDb.events[0]).toStrictEqual({
        event_type: 'ingestion_run_started',
        severity: 'info',
        payload: {
          runtime: expect.any(Object),
          run_id: result.runId,
          source: 'ga4',
          scope: `${PROPERTY}@${ANCHOR}`,
          expected_pages: expectedPages,
        },
      });
      expect(requestedDays).toHaveLength(apiCalls);
      expect(result.apiCalls).toBe(apiCalls);
      expect(eventTypes()).toEqual([
        'ingestion_run_started',
        'ingestion_run_completed',
      ]);
    },
  );

  it('dry-run : aucun journal, avec ou sans segments', async () => {
    const { service } = await build();
    for (const options of [{}, { pagePathPatterns: ['/pieces'] }]) {
      const result = await service.fetchAndPersist({
        date: ANCHOR,
        dryRun: true,
        ...options,
      });
      expect(result.runId).toBe('dry-run');
      expect(result.rowsFetched).toBe(1);
    }
    expect(mockDb.events).toEqual([]);
    expect(mockDb.upserts).toEqual([]);
  });
});

describe('Ga4DailyFetcherService — fenêtre avec jours en échec', () => {
  it('plusieurs échecs : le premier rencontré est journalisé, les autres jours sont traités', async () => {
    const { service, requestedDays } = await build({
      '2026-09-08': new Error('panne du 8'),
      '2026-09-03': grpcError('panne du 3', 14),
    });
    const result = await service.fetchAndPersistWindow({ anchorDate: ANCHOR });

    expect(requestedDays).toEqual(['2026-09-08', '2026-09-03', '2026-09-04']);
    expect(result.dates.ingested).toEqual(['2026-09-04']);
    expect(result.dates.failed).toEqual([
      { date: '2026-09-08', errorClass: 'unknown', message: 'panne du 8' },
      { date: '2026-09-03', errorClass: 'network', message: 'panne du 3' },
    ]);
    expect(eventTypes()).toEqual([
      'ingestion_run_started',
      'ingestion_run_failed',
    ]);
    expect(mockDb.events[1]).toMatchObject({
      severity: 'critical',
      payload: {
        run_id: result.runId,
        source: 'ga4',
        anchor_date: ANCHOR,
        error_class: 'unknown',
        error_message: '2 jour(s) en échec — 2026-09-08: panne du 8',
        partial_rows_inserted: 1,
        retry_scheduled: false,
        dates: {
          ingested: ['2026-09-04'],
          failed: [
            { date: '2026-09-08', error_class: 'unknown' },
            { date: '2026-09-03', error_class: 'network' },
          ],
        },
      },
    });
  });

  it('seul un jour rattrapé échoue : run journalisé en échec, jamais en succès', async () => {
    const { service } = await build({
      '2026-09-04': grpcError('panne du 4', 14),
    });
    const result = await service.fetchAndPersistWindow({ anchorDate: ANCHOR });

    expect(result.dates.ingested).toEqual(['2026-09-08', '2026-09-03']);
    expect(eventTypes()).toEqual([
      'ingestion_run_started',
      'ingestion_run_failed',
    ]);
    expect(mockDb.events[1]?.payload).toMatchObject({
      error_class: 'network',
      error_message: '1 jour(s) en échec — 2026-09-04: panne du 4',
      partial_rows_inserted: 2,
    });
  });

  it('quota épuisé après un échec partiel : arrêt, une seule ligne d’échec, erreur propagée', async () => {
    const { service, requestedDays } = await build({
      '2026-09-08': grpcError('panne du 8', 14),
      '2026-09-03': grpcError('RESOURCE_EXHAUSTED', 8),
    });

    await expect(
      service.fetchAndPersistWindow({ anchorDate: ANCHOR }),
    ).rejects.toThrow('RESOURCE_EXHAUSTED');
    expect(requestedDays).toEqual(['2026-09-08', '2026-09-03']);
    expect(eventTypes()).toEqual([
      'ingestion_run_started',
      'ingestion_run_failed',
    ]);
    expect(mockDb.events[1]).toMatchObject({
      severity: 'high',
      payload: {
        error_class: 'quota_exceeded',
        error_message: 'RESOURCE_EXHAUSTED',
        partial_rows_inserted: 0,
      },
    });
  });

  it('aucun échec : un seul run terminé, jours déjà présents ignorés', async () => {
    mockDb.present = ['2026-09-03', '2026-09-04', '2026-09-05'];
    const { service } = await build();
    const result = await service.fetchAndPersistWindow({ anchorDate: ANCHOR });

    expect(result.dates.failed).toEqual([]);
    expect(eventTypes()).toEqual([
      'ingestion_run_started',
      'ingestion_run_completed',
    ]);
    expect(mockDb.events[1]?.payload).toMatchObject({
      rows_inserted: 3,
      api_calls: 3,
      dates: { ingested: ['2026-09-08', '2026-09-06', '2026-09-07'] },
    });
  });

  it('dry-run : échecs rapportés à l’appelant, ni journal ni écriture', async () => {
    const { service } = await build({
      '2026-09-08': grpcError('panne du 8', 14),
    });
    const result = await service.fetchAndPersistWindow({
      anchorDate: ANCHOR,
      dryRun: true,
    });

    expect(result.runId).toBe('dry-run');
    expect(result.dates.failed).toEqual([
      { date: '2026-09-08', errorClass: 'network', message: 'panne du 8' },
    ]);
    expect(result.warnings).toContain('failed:2026-09-08:network');
    expect(result.dates.ingested).toEqual(['2026-09-03', '2026-09-04']);
    expect(mockDb.events).toEqual([]);
    expect(mockDb.upserts).toEqual([]);
  });
});
