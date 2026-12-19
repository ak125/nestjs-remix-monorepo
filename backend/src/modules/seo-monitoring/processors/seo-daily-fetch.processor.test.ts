/**
 * SeoDailyFetchProcessor — forme du compte-rendu par source.
 *
 * Complète tests/unit/seo-monitoring/gsc-links-not-implemented.test.ts :
 * clé `message` sans valeur, ordre des sources, statuts et échecs partiels.
 * Toutes les dépendances sont des doubles : ni file, ni Redis, ni base, ni API.
 */

import { Logger } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import type { Job } from 'bull';
import { AdminJobHealthService } from '../../admin/services/admin-job-health.service';
import {
  CruxAlerterService,
  type AlerterRunResult,
} from '../services/crux-alerter.service';
import {
  CruxFieldFetcherService,
  type CruxFetcherResult,
} from '../services/crux-field-fetcher.service';
import {
  Ga4DailyFetcherService,
  type Ga4WindowResult,
} from '../services/ga4-daily-fetcher.service';
import {
  GscDailyFetcherService,
  type GscIngestionDatesReport,
} from '../services/gsc-daily-fetcher.service';
import {
  GscIndexHistoryCollectorService,
  type IndexHistoryFetchResult,
} from '../services/gsc-index-history-collector.service';
import {
  GSC_LINKS_COLLECTOR_NOT_IMPLEMENTED,
  GscLinksFetcherService,
} from '../services/gsc-links-fetcher.service';
import {
  SeoDailyFetchProcessor,
  type DailyFetchTask,
  type SeoDailyFetchJobData,
} from './seo-daily-fetch.processor';

jest.mock('../../../config/app.config', () => ({
  getAppConfig: () => ({ supabase: { readOnly: false } }),
}));

const DATE = '2026-12-13';
const JOB = 'job-de-test';

const RUN = {
  runId: 'run-1',
  rowsFetched: 0,
  rowsInserted: 0,
  apiCalls: 0,
  durationSeconds: 0,
};
const GSC_DATES: GscIngestionDatesReport = {
  window: null,
  refresh: [DATE],
  backfill: [],
  deferred: [],
  decisions: {},
  ingested: [DATE],
  realZero: [],
  notFinal: [],
  finalityUnknown: [],
  failed: [],
};
const GA4_DATES: Ga4WindowResult['dates'] = {
  window: null,
  refresh: [DATE],
  backfill: [],
  deferred: [],
  ingested: [DATE],
  empty: [],
  failed: [],
};
const CRUX: CruxFetcherResult = {
  runId: 'run-1',
  rowsInserted: 0,
  apiCalls: 0,
  durationSeconds: 0,
  originSuccess: 0,
  originSkipped: 0,
  urlSuccess: 0,
  urlSkipped404: 0,
  urlSkippedSticky: 0,
  warnings: [],
};
const ALERTES: AlerterRunResult = {
  evaluated: 0,
  emittedOpen: 0,
  emittedStillOpen: 0,
  emittedResolved: 0,
  errors: [],
};
const INDEXATION: IndexHistoryFetchResult = {
  snapshotDate: DATE,
  runId: 'run-1',
  inspected: 0,
  rowsInserted: 0,
  byStatus: {},
  durationSeconds: 0,
  warnings: [],
};

/** Doubles typés sur les vraies signatures ; par défaut, chaque source aboutit. */
function makeSources() {
  return {
    gsc: jest
      .fn<
        ReturnType<GscDailyFetcherService['fetchAndPersistMultiGrain']>,
        Parameters<GscDailyFetcherService['fetchAndPersistMultiGrain']>
      >()
      .mockResolvedValue({
        ...RUN,
        date: DATE,
        rowsInserted: 5,
        warnings: [],
        dates: GSC_DATES,
      }),
    ga4: jest
      .fn<
        ReturnType<Ga4DailyFetcherService['fetchAndPersistWindow']>,
        Parameters<Ga4DailyFetcherService['fetchAndPersistWindow']>
      >()
      .mockResolvedValue({
        ...RUN,
        date: DATE,
        rowsInserted: 3,
        warnings: [],
        dryRun: false,
        dates: GA4_DATES,
      }),
    links: jest
      .fn<
        ReturnType<GscLinksFetcherService['fetchAndPersist']>,
        Parameters<GscLinksFetcherService['fetchAndPersist']>
      >()
      .mockResolvedValue({
        ...RUN,
        snapshotDate: DATE,
        warnings: [GSC_LINKS_COLLECTOR_NOT_IMPLEMENTED],
      }),
    crux: jest
      .fn<
        ReturnType<CruxFieldFetcherService['fetchAndPersist']>,
        Parameters<CruxFieldFetcherService['fetchAndPersist']>
      >()
      .mockResolvedValue({ ...CRUX, rowsInserted: 2 }),
    alerter: jest
      .fn<ReturnType<CruxAlerterService['runDailyEvaluation']>, []>()
      .mockResolvedValue(ALERTES),
    indexation: jest
      .fn<
        ReturnType<GscIndexHistoryCollectorService['fetchAndPersist']>,
        Parameters<GscIndexHistoryCollectorService['fetchAndPersist']>
      >()
      .mockResolvedValue({
        ...INDEXATION,
        inspected: 4,
        rowsInserted: 4,
        byStatus: { INDEXED: 4 },
      }),
  };
}

async function run(task: DailyFetchTask, sources = makeSources()) {
  const jobHealth = {
    recordSuccess: jest.fn().mockResolvedValue(undefined),
    recordFailure: jest.fn().mockResolvedValue(undefined),
  };
  const data: SeoDailyFetchJobData = {
    date: DATE,
    task,
    triggeredBy: 'scheduler',
  };
  const progress = jest.fn().mockResolvedValue(undefined);
  const moduleRef = await Test.createTestingModule({
    providers: [
      SeoDailyFetchProcessor,
      {
        provide: GscDailyFetcherService,
        useValue: { fetchAndPersistMultiGrain: sources.gsc },
      },
      {
        provide: Ga4DailyFetcherService,
        useValue: { fetchAndPersistWindow: sources.ga4 },
      },
      {
        provide: GscLinksFetcherService,
        useValue: { fetchAndPersist: sources.links },
      },
      {
        provide: CruxFieldFetcherService,
        useValue: { fetchAndPersist: sources.crux },
      },
      {
        provide: CruxAlerterService,
        useValue: { runDailyEvaluation: sources.alerter },
      },
      {
        provide: GscIndexHistoryCollectorService,
        useValue: { fetchAndPersist: sources.indexation },
      },
      { provide: AdminJobHealthService, useValue: jobHealth },
      { provide: JOB, useValue: { id: 'job-1', data, progress } },
    ],
  }).compile();

  const result = await moduleRef
    .get(SeoDailyFetchProcessor)
    .handleDailyFetch(moduleRef.get<Job<SeoDailyFetchJobData>>(JOB));
  return { result, jobHealth, progress };
}

beforeEach(() => {
  // Horloge figée : les durées valent 0, le JSON se compare octet pour octet.
  jest.spyOn(Date, 'now').mockReturnValue(Date.UTC(2026, 11, 16, 4));
  for (const level of ['log', 'warn', 'error'] as const) {
    jest.spyOn(Logger.prototype, level).mockImplementation(() => undefined);
  }
});

afterEach(() => {
  jest.restoreAllMocks();
});

describe('SeoDailyFetchProcessor — source sans message', () => {
  it('gsc sans compte-rendu par date : clé présente à undefined, absente du JSON', async () => {
    const sources = makeSources();
    sources.gsc.mockResolvedValue({
      ...RUN,
      date: DATE,
      rowsInserted: 7,
      warnings: [],
    });

    const { result } = await run('gsc', sources);

    // toStrictEqual distingue une clé à undefined d'une clé absente.
    expect(result.perSource).toStrictEqual([
      {
        source: 'gsc',
        status: 'ok',
        rowsInserted: 7,
        durationSeconds: 0,
        message: undefined,
      },
    ]);
    expect(JSON.stringify(result.perSource)).toBe(
      '[{"source":"gsc","status":"ok","rowsInserted":7,"durationSeconds":0}]',
    );
  });

  it('gsc_links sans avertissement : même forme', async () => {
    const sources = makeSources();
    sources.links.mockResolvedValue({
      ...RUN,
      snapshotDate: DATE,
      rowsInserted: 12,
      warnings: [],
    });

    const { result } = await run('gsc_links', sources);

    expect(result.perSource).toStrictEqual([
      {
        source: 'gsc_links',
        status: 'ok',
        rowsInserted: 12,
        durationSeconds: 0,
        message: undefined,
      },
    ]);
    expect(JSON.stringify(result.perSource)).toBe(
      '[{"source":"gsc_links","status":"ok","rowsInserted":12,"durationSeconds":0}]',
    );
  });

  it('crux sans évaluation : message vide conservé, y compris en JSON', async () => {
    const { result } = await run('crux');

    expect(JSON.stringify(result.perSource)).toBe(
      '[{"source":"crux","status":"ok","rowsInserted":2,"durationSeconds":0,"message":""}]',
    );
  });
});

describe('SeoDailyFetchProcessor — tâche all', () => {
  it('rapporte les cinq sources dans l’ordre, liens ignorés et jamais « ok »', async () => {
    const { result, jobHealth, progress } = await run('all');

    expect(result.perSource).toStrictEqual([
      {
        source: 'gsc',
        status: 'ok',
        rowsInserted: 5,
        durationSeconds: 0,
        message:
          'refresh=1 backfill=0 deferred=0 ingested=1 real_zero=0 not_final=0 finality_unknown=0 failed=0',
      },
      {
        source: 'ga4',
        status: 'ok',
        rowsInserted: 3,
        durationSeconds: 0,
        message: 'refresh=1 backfill=0 deferred=0 ingested=1 empty=0 failed=0',
      },
      {
        source: 'gsc_links',
        status: 'skipped',
        rowsInserted: 0,
        durationSeconds: 0,
        message: GSC_LINKS_COLLECTOR_NOT_IMPLEMENTED,
      },
      {
        source: 'crux',
        status: 'ok',
        rowsInserted: 2,
        durationSeconds: 0,
        message: '',
      },
      {
        source: 'indexation',
        status: 'ok',
        rowsInserted: 4,
        durationSeconds: 0,
        message: 'inspected=4 {"INDEXED":4}',
      },
    ]);
    expect(result.totalRowsInserted).toBe(14);
    expect(progress.mock.calls).toEqual([[20], [40], [60], [80], [100]]);
    expect(jobHealth.recordSuccess).toHaveBeenCalledTimes(1);
    expect(jobHealth.recordFailure).not.toHaveBeenCalled();
  });

  it('un échec levé et un échec rapporté n’arrêtent pas les sources suivantes', async () => {
    const sources = makeSources();
    sources.gsc.mockRejectedValue(new Error('ETIMEDOUT'));
    sources.ga4.mockResolvedValue({
      ...RUN,
      date: DATE,
      warnings: [],
      dryRun: false,
      dates: {
        ...GA4_DATES,
        ingested: [],
        failed: [
          { date: DATE, errorClass: 'quota_exceeded', message: 'quota' },
        ],
      },
    });

    const { result, jobHealth } = await run('all', sources);

    expect(result.perSource.map((p) => [p.source, p.status])).toEqual([
      ['gsc', 'failed'],
      ['ga4', 'failed'],
      ['gsc_links', 'skipped'],
      ['crux', 'ok'],
      ['indexation', 'ok'],
    ]);
    expect(result.totalRowsInserted).toBe(6);
    expect(jobHealth.recordSuccess).not.toHaveBeenCalled();
    expect(jobHealth.recordFailure.mock.calls).toEqual([
      [
        'seo-daily-fetch',
        'gsc: ETIMEDOUT | ga4: refresh=1 backfill=0 deferred=0 ingested=0 empty=0 failed=1',
      ],
    ]);
  });

  it('gsc : un jour en échec rend la source « échouée » avec son décompte', async () => {
    const sources = makeSources();
    sources.gsc.mockResolvedValue({
      ...RUN,
      date: DATE,
      warnings: [],
      dates: {
        ...GSC_DATES,
        ingested: [],
        failed: [
          { date: DATE, errorClass: 'quota_exceeded', message: 'quota' },
        ],
      },
    });

    const { result, jobHealth } = await run('gsc', sources);

    const message =
      'refresh=1 backfill=0 deferred=0 ingested=0 real_zero=0 not_final=0 finality_unknown=0 failed=1';
    expect(result.perSource).toStrictEqual([
      {
        source: 'gsc',
        status: 'failed',
        rowsInserted: 0,
        durationSeconds: 0,
        message,
      },
    ]);
    expect(jobHealth.recordFailure).toHaveBeenCalledWith(
      'seo-daily-fetch',
      `gsc: ${message}`,
    );
  });

  it('sources coupées ou sans accès : toutes ignorées avec leur raison, aucun échec', async () => {
    const sources = makeSources();
    sources.gsc.mockResolvedValue({
      ...RUN,
      date: DATE,
      warnings: ['monitoring_disabled'],
    });
    sources.ga4.mockResolvedValue({
      ...RUN,
      date: DATE,
      warnings: ['credentials_missing'],
      dryRun: false,
      dates: GA4_DATES,
    });
    sources.crux.mockResolvedValue({
      ...CRUX,
      warnings: ['crux_client_unavailable'],
    });
    sources.indexation.mockResolvedValue({
      ...INDEXATION,
      warnings: ['index_history_disabled'],
    });

    const { result, jobHealth } = await run('all', sources);

    expect(
      result.perSource.map((p) => [p.source, p.status, p.message]),
    ).toEqual([
      ['gsc', 'skipped', 'monitoring_disabled'],
      ['ga4', 'skipped', 'credentials_missing'],
      ['gsc_links', 'skipped', GSC_LINKS_COLLECTOR_NOT_IMPLEMENTED],
      ['crux', 'skipped', 'crux_client_unavailable'],
      ['indexation', 'skipped', 'index_history_disabled'],
    ]);
    expect(sources.alerter).not.toHaveBeenCalled();
    expect(jobHealth.recordFailure).not.toHaveBeenCalled();
  });
});
