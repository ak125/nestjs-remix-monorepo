/**
 * GscIndexHistoryCollectorService — comportement hors réseau.
 *
 * Sitemaps (fetch), API URL Inspection (googleapis) et base (supabase-js) sont
 * des doubles locaux : une adresse de sitemap non déclarée fait échouer le test.
 * Couvre : extraction des <loc>, liste vide distincte d'un sitemap indisponible,
 * plafond et espacement par strate, ordre déterministe, réponse d'inspection
 * incomplète, quota, dry-run, flag coupé et échec d'écriture.
 */
import { Test } from '@nestjs/testing';
import { ConfigService } from '@nestjs/config';
import { SITE_ORIGIN } from '@config/site.constants';
import {
  GscIndexHistoryCollectorService,
  type IndexHistoryFetchOptions,
  type IndexHistoryFetchResult,
} from './gsc-index-history-collector.service';
import { GoogleCredentialsService } from './google-credentials.service';
import { SeoMonitoringRunsService } from './seo-monitoring-runs.service';

interface InspectRequest {
  requestBody: { inspectionUrl: string; siteUrl: string };
}
interface InspectResponse {
  data: {
    inspectionResult?: {
      indexStatusResult?: {
        verdict?: string | null;
        coverageState?: string | null;
      };
    };
  };
}
type Row = Record<string, unknown>;

const mockInspect = jest.fn<Promise<InspectResponse>, [InspectRequest]>();
const mockUpsert = jest.fn<
  Promise<{ error: { message: string } | null }>,
  [string, Row[]]
>();

jest.mock('googleapis', () => ({
  google: {
    searchconsole: () => ({
      urlInspection: {
        index: { inspect: (req: InspectRequest) => mockInspect(req) },
      },
    }),
  },
}));
jest.mock('@google-analytics/data', () => ({
  BetaAnalyticsDataClient: class {},
}));
jest.mock('@supabase/supabase-js', () => ({
  createClient: () => ({
    from: (table: string) => ({
      upsert: (rows: Row[]) => mockUpsert(table, rows),
    }),
  }),
}));

const SITE_URL = 'sc-domain:exemple.invalid';
const SITEMAPS = {
  r1: '/sitemap-categories.xml',
  r2: '/sitemap-pieces-1.xml',
  r8: '/sitemap-vehicules.xml',
  r3: '/sitemap-blog.xml',
} as const;
type Strate = keyof typeof SITEMAPS;

const runs = {
  logStarted: jest.fn(async () => 'run-1'),
  logCompleted: jest.fn(async (): Promise<void> => {}),
  logFailed: jest.fn(async (): Promise<void> => {}),
};

const sitemap = (urls: string[]): string =>
  `<urlset>${urls.map((u) => `<url><loc>${u}</loc></url>`).join('')}</urlset>`;
const serie = (prefix: string, n: number): string[] =>
  Array.from({ length: n }, (_, i) => `${prefix}-${i}`);

/** Sitemaps servis localement ; un nombre = statut HTTP en erreur. */
function serveSitemaps(served: Partial<Record<Strate, string | number>>) {
  const byUrl = new Map<string, string | number>();
  for (const strate of ['r1', 'r2', 'r8', 'r3'] as const) {
    byUrl.set(
      `${SITE_ORIGIN}${SITEMAPS[strate]}`,
      served[strate] ?? sitemap([]),
    );
  }
  return jest.spyOn(globalThis, 'fetch').mockImplementation(async (input) => {
    const answer = byUrl.get(String(input));
    if (answer === undefined) throw new Error(`appel inattendu ${input}`);
    return typeof answer === 'number'
      ? new Response(null, { status: answer })
      : new Response(answer);
  });
}

async function buildService(env: Record<string, string> = {}) {
  const values: Record<string, string> = {
    SUPABASE_URL: 'https://supabase.invalid',
    SEO_INDEX_HISTORY_ENABLED: 'true',
    ...env,
  };
  const moduleRef = await Test.createTestingModule({
    providers: [
      GscIndexHistoryCollectorService,
      {
        provide: GoogleCredentialsService,
        useValue: {
          isMonitoringEnabled: () => true,
          getGSCAuth: () => ({}),
          getGSCSiteUrl: () => SITE_URL,
        },
      },
      { provide: SeoMonitoringRunsService, useValue: runs },
      {
        provide: ConfigService,
        useValue: { get: (key: string) => values[key] },
      },
    ],
  }).compile();
  return moduleRef.get(GscIndexHistoryCollectorService);
}

/** Lance la collecte en avançant l'horloge simulée (pacing entre inspections). */
async function collect(
  options: IndexHistoryFetchOptions = {},
  env: Record<string, string> = {},
): Promise<IndexHistoryFetchResult> {
  const service = await buildService(env);
  let settled = false;
  const run = service
    .fetchAndPersist({ snapshotDate: '2026-12-01', ...options })
    .finally(() => {
      settled = true;
    });
  run.catch((): void => {}); // le rejet est observé par l'appelant, plus bas
  while (!settled) await jest.advanceTimersByTimeAsync(50);
  return run;
}

const inspected = (): string[] =>
  mockInspect.mock.calls.map(([req]) => req.requestBody.inspectionUrl);

describe('GscIndexHistoryCollectorService (hors réseau)', () => {
  beforeEach(() => {
    jest.clearAllMocks();
    jest.useFakeTimers({
      doNotFake: ['nextTick', 'queueMicrotask', 'setImmediate'],
      now: new Date('2026-12-01T06:00:00.000Z'),
    });
    mockInspect.mockResolvedValue({
      data: { inspectionResult: { indexStatusResult: { verdict: 'PASS' } } },
    });
    mockUpsert.mockResolvedValue({ error: null });
  });

  afterEach(() => {
    jest.useRealTimers();
    jest.restoreAllMocks();
  });

  describe('pools lus dans les sitemaps', () => {
    it('extrait chaque <loc> dans l’ordre du document, contenu inchangé', async () => {
      serveSitemaps({
        r1: [
          '<?xml version="1.0"?><urlset>',
          '<url><loc>https://exemple.invalid/b</loc><lastmod>2026-01-01</lastmod></url>',
          '<url>\n  <loc>https://exemple.invalid/a?x=1&amp;y=2</loc>\n',
          '<image:image><image:loc>https://exemple.invalid/i.jpg</image:loc></image:image></url>',
          '<url><loc></loc></url>',
          '<url><loc>https://exemple.invalid/c</loc></url></urlset>',
        ].join(''),
      });

      const result = await collect();

      expect(inspected()).toEqual([
        'https://exemple.invalid/b',
        'https://exemple.invalid/a?x=1&amp;y=2',
        'https://exemple.invalid/c',
      ]);
      expect(result.warnings).toEqual([]);
    });

    it('sitemaps sans <loc> : échantillon vide signalé, ni inspection ni écriture', async () => {
      serveSitemaps({});

      const result = await collect();

      expect(result).toMatchObject({
        runId: 'run-1',
        inspected: 0,
        rowsInserted: 0,
        byStatus: {},
        warnings: ['empty_sample'],
      });
      expect(mockInspect).not.toHaveBeenCalled();
      expect(mockUpsert).not.toHaveBeenCalled();
      expect(runs.logCompleted).toHaveBeenCalledTimes(1);
    });

    it('sitemap indisponible : strate signalée, les autres restent servies', async () => {
      serveSitemaps({ r1: sitemap(['r1-0']), r2: 503, r8: sitemap(['r8-0']) });

      const result = await collect();

      expect(inspected()).toEqual(['r1-0', 'r8-0']);
      expect(result.warnings).toEqual([
        'sitemap_fetch_failed:r2_pages:HTTP 503',
      ]);
    });
  });

  describe('plafond et ordre', () => {
    it('au-delà du plafond, espace les URL ; au plafond ou en dessous, garde tout', async () => {
      serveSitemaps({
        r1: sitemap(serie('r1', 450)), // plafond 200
        r2: sitemap(serie('r2', 401)), // plafond 400
        r8: sitemap(serie('r8', 300)), // plafond 300, atteint
        r3: sitemap(serie('r3', 1)), // sous le plafond
      });

      await collect({ maxPerRun: 2000, dryRun: true });

      const of = (s: Strate) => inspected().filter((u) => u.startsWith(s));
      expect(of('r1')).toHaveLength(200);
      expect(of('r1')).toEqual(
        Array.from(
          { length: 200 },
          (_, i) => `r1-${Math.floor((i * 450) / 200)}`,
        ),
      );
      expect(of('r1').slice(0, 5)).toEqual([
        'r1-0',
        'r1-2',
        'r1-4',
        'r1-6',
        'r1-9',
      ]);
      expect(of('r1').at(-1)).toBe('r1-447');
      expect(of('r2')).toEqual(serie('r2', 400));
      expect(of('r8')).toEqual(serie('r8', 300));
      expect(of('r3')).toEqual(['r3-0']);
    });

    it('alterne les strates par priorité, sans doublon, à l’identique d’un passage à l’autre', async () => {
      serveSitemaps({
        r1: sitemap(['a', 'b']),
        r2: sitemap(['c', 'a']),
        r8: sitemap(['d']),
        r3: sitemap(['e', 'f']),
      });
      const expected = ['a', 'c', 'd', 'e', 'b', 'f'];

      await collect();
      expect(inspected()).toEqual(expected);

      mockInspect.mockClear();
      await collect();
      expect(inspected()).toEqual(expected);

      mockInspect.mockClear();
      await collect({ maxPerRun: 3 });
      expect(inspected()).toEqual(expected.slice(0, 3));
    });

    it('garde au moins 150 ms entre deux inspections par défaut', async () => {
      serveSitemaps({ r1: sitemap(serie('r1', 4)) });
      const times: number[] = [];
      mockInspect.mockImplementation(async () => {
        times.push(Date.now());
        return { data: {} };
      });

      await collect();

      expect(times).toHaveLength(4);
      let previous = -Infinity;
      for (const t of times) {
        expect(t - previous).toBeGreaterThanOrEqual(150);
        previous = t;
      }
    });
  });

  describe('inspection et écriture', () => {
    it('réponse incomplète : UNKNOWN, jamais un faux INDEXED', async () => {
      serveSitemaps({ r1: sitemap(['u0', 'u1', 'u2', 'u3', 'u4']) });
      mockInspect
        .mockResolvedValueOnce({ data: {} })
        .mockResolvedValueOnce({
          data: { inspectionResult: { indexStatusResult: {} } },
        })
        .mockResolvedValueOnce({
          data: {
            inspectionResult: {
              indexStatusResult: { verdict: null, coverageState: null },
            },
          },
        })
        .mockResolvedValueOnce({
          data: {
            inspectionResult: {
              indexStatusResult: {
                coverageState: 'Crawled - currently not indexed',
              },
            },
          },
        });

      const result = await collect();

      expect(result.byStatus).toEqual({
        UNKNOWN: 3,
        NOT_INDEXED: 1,
        INDEXED: 1,
      });
      expect(result.rowsInserted).toBe(5);
      expect(mockUpsert).toHaveBeenCalledTimes(1);
      const [table, rows] = mockUpsert.mock.calls[0] ?? [];
      expect(table).toBe('__seo_index_history');
      expect(
        rows?.map((r) => [r.url, r.index_status, r.last_indexed_at === null]),
      ).toEqual([
        ['u0', 'UNKNOWN', true],
        ['u1', 'UNKNOWN', true],
        ['u2', 'UNKNOWN', true],
        ['u3', 'NOT_INDEXED', true],
        ['u4', 'INDEXED', false],
      ]);
    });

    it('quota atteint : arrêt, et les lignes déjà obtenues sont écrites', async () => {
      serveSitemaps({ r1: sitemap(['u0', 'u1', 'u2']) });
      mockInspect
        .mockResolvedValueOnce({ data: {} })
        .mockRejectedValueOnce(new Error('Quota exceeded'));

      const result = await collect();

      expect(inspected()).toEqual(['u0', 'u1']);
      expect(result).toMatchObject({
        inspected: 1,
        rowsInserted: 1,
        warnings: ['quota_reached_at:1'],
      });
    });

    it('dry-run : inspecte sans écrire dans l’historique', async () => {
      serveSitemaps({ r1: sitemap(['u0']) });

      const result = await collect({ dryRun: true });

      expect(result).toMatchObject({ inspected: 1, rowsInserted: 0 });
      expect(mockUpsert).not.toHaveBeenCalled();
    });

    it('flag coupé : aucun appel', async () => {
      const fetchSpy = serveSitemaps({ r1: sitemap(['u0']) });

      const result = await collect({}, { SEO_INDEX_HISTORY_ENABLED: 'false' });

      expect(result.warnings).toEqual(['index_history_disabled']);
      expect(fetchSpy).not.toHaveBeenCalled();
      expect(mockInspect).not.toHaveBeenCalled();
      expect(runs.logStarted).not.toHaveBeenCalled();
    });

    it('échec d’écriture : journalisé puis propagé', async () => {
      serveSitemaps({ r1: sitemap(['u0']) });
      mockUpsert.mockResolvedValue({ error: { message: 'refus' } });

      await expect(collect()).rejects.toThrow(
        'upsert __seo_index_history: refus',
      );
      expect(runs.logFailed).toHaveBeenCalledTimes(1);
      expect(runs.logCompleted).not.toHaveBeenCalled();
    });
  });
});
