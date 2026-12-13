/**
 * Expériences de crawl budget — aucune donnée d'exemple lue comme une mesure
 * (mandat JD, anomalie secondaire).
 *
 * Avant ce correctif, `getOrganicTraffic()` rendait 4500 sessions, 125
 * conversions et 15000 de revenu, et `getCrawlStats()` des volumes de crawl,
 * tous inventés ; une baseline de ce type est restée en base.
 */
import {
  CRAWL_BUDGET_NOT_MEASURED,
  CrawlBudgetOrchestratorService,
  GoogleAnalyticsService,
  GoogleSearchConsoleService,
  type SitemapGeneratorService,
} from './crawl-budget-integrations.service';
import { type CrawlBudgetSupabaseService } from './crawl-budget-supabase.service';
import { ExternalServiceException } from '@common/exceptions';

/** Baseline telle qu'écrite avant le correctif : valeurs d'exemple, sans provenance. */
const LEGACY_FICTITIOUS_BASELINE = {
  period: '30d',
  families: ['PNEU_VIEUX'],
  crawl: {
    totalCrawledUrls: 50000,
    crawlRequestsCount: 150000,
    avgCrawlRate: 5000,
    indexedUrls: 42000,
    indexationRate: 84,
  },
  traffic: {
    organicSessions: 4500,
    organicConversions: 125,
    organicRevenue: 15000,
  },
};

/** Métriques qui, lues contre la baseline, déclencheraient KEEP_EXCLUSION et REVERT. */
const METRICS = [
  { indexation_rate: 95, organic_sessions: 10 },
  { indexation_rate: 97, organic_sessions: 12 },
];

function makeOrchestrator(opts: {
  baseline?: unknown;
  metrics?: unknown[];
  gsc?: Partial<GoogleSearchConsoleService>;
  ga?: Partial<GoogleAnalyticsService>;
}) {
  const supabase = {
    createExperiment: jest.fn(async (row: Record<string, unknown>) => row),
    getExperiment: jest.fn(async () => ({
      id: 'exp-1',
      baseline: opts.baseline,
    })),
    getMetrics: jest.fn(async () => opts.metrics ?? []),
    addMetric: jest.fn(async (row: Record<string, unknown>) => row),
  };
  const service = new CrawlBudgetOrchestratorService(
    supabase as unknown as CrawlBudgetSupabaseService,
    Object.assign(new GoogleSearchConsoleService(), opts.gsc),
    Object.assign(new GoogleAnalyticsService(), opts.ga),
    {} as SitemapGeneratorService,
  );
  return { service, supabase };
}

const MEASURED_CRAWL = {
  totalCrawledUrls: 900,
  crawlRequestsCount: 1200,
  avgCrawlRate: 40,
  indexedUrls: 720,
  indexationRate: 80,
};
const MEASURED_TRAFFIC = { organicSessions: 100, organicConversions: 3 };

describe('collectes GSC/GA4 du crawl budget — non branchées', () => {
  it('rendent null (non mesuré), jamais de valeurs d’exemple', async () => {
    await expect(
      new GoogleAnalyticsService().getOrganicTraffic(
        '0',
        '2026-12-01',
        '2026-12-10',
      ),
    ).resolves.toBeNull();
    await expect(
      new GoogleSearchConsoleService().getCrawlStats(
        'https://example.test',
        '2026-12-01',
        '2026-12-10',
      ),
    ).resolves.toBeNull();
  });
});

describe('CrawlBudgetOrchestratorService — données fictives', () => {
  it('création : baseline marquée non mesurée, sans 4500 / 125 / 15000', async () => {
    const { service, supabase } = makeOrchestrator({});
    await service.createExperiment({
      name: 'test',
      action: 'exclude',
      targetFamilies: ['PNEU_VIEUX'],
    } as never);

    const { baseline } = supabase.createExperiment.mock.calls[0][0] as {
      baseline: Record<string, unknown>;
    };
    expect(baseline).toMatchObject({
      crawl: null,
      traffic: null,
      measured: { crawl: false, traffic: false },
    });
    expect(JSON.stringify(baseline)).not.toMatch(
      /4500|15000|"organicConversions"/,
    );
  });

  it('collecte quotidienne : échec explicite, aucune ligne de métrique écrite', async () => {
    const { service, supabase } = makeOrchestrator({});
    const error = await service.collectDailyMetrics('exp-1').catch((e) => e);
    expect(error).toBeInstanceOf(ExternalServiceException);
    expect(error.message).toContain(CRAWL_BUDGET_NOT_MEASURED);
    expect(error.getStatus()).toBe(502);
    expect(supabase.addMetric).not.toHaveBeenCalled();
  });

  it('une seule source mesurée ne suffit pas : toujours aucune écriture', async () => {
    const { service, supabase } = makeOrchestrator({
      gsc: { getCrawlStats: async () => MEASURED_CRAWL },
    });
    const error = await service.collectDailyMetrics('exp-1').catch((e) => e);
    expect(error).toBeInstanceOf(ExternalServiceException);
    expect(error.serviceName).toBe('ga4');
    expect(supabase.addMetric).not.toHaveBeenCalled();
  });

  it.each([
    [
      'baseline d’exemple écrite avant le correctif',
      LEGACY_FICTITIOUS_BASELINE,
    ],
    ['expérience sans baseline', undefined],
    [
      'baseline marquée non mesurée',
      {
        crawl: null,
        traffic: null,
        measured: { crawl: false, traffic: false },
      },
    ],
    [
      'une seule des deux sources mesurée',
      {
        crawl: MEASURED_CRAWL,
        traffic: null,
        measured: { crawl: true, traffic: false },
      },
    ],
  ])(
    'recommandations — %s : WAIT, ni KEEP_EXCLUSION ni REVERT ni NEUTRAL',
    async (_label, baseline) => {
      const { service } = makeOrchestrator({ baseline, metrics: METRICS });
      const recos = await service.getRecommendations('exp-1');
      expect(recos).toEqual([
        {
          action: 'WAIT',
          reason: `${CRAWL_BUDGET_NOT_MEASURED} (baseline), aucune recommandation calculée`,
          confidence: 1.0,
        },
      ]);
    },
  );

  it('chemin mesuré conservé : deux sources réelles → métrique écrite et recommandation calculée', async () => {
    const { service, supabase } = makeOrchestrator({
      baseline: {
        crawl: MEASURED_CRAWL,
        traffic: MEASURED_TRAFFIC,
        measured: { crawl: true, traffic: true },
      },
      metrics: METRICS,
      gsc: { getCrawlStats: async () => MEASURED_CRAWL },
      ga: { getOrganicTraffic: async () => MEASURED_TRAFFIC },
    });

    await service.collectDailyMetrics('exp-1');
    expect(supabase.addMetric).toHaveBeenCalledTimes(1);
    expect(supabase.addMetric.mock.calls[0][0]).toMatchObject({
      experiment_id: 'exp-1',
      total_crawled_urls: 900,
      indexation_rate: 80,
      organic_sessions: 100,
      organic_conversions: 3,
    });

    const actions = (await service.getRecommendations('exp-1')).map(
      (r) => r.action,
    );
    expect(actions).toEqual(['KEEP_EXCLUSION', 'REVERT']);
  });

  it('aucune métrique collectée : message d’attente d’origine inchangé', async () => {
    const { service } = makeOrchestrator({
      baseline: LEGACY_FICTITIOUS_BASELINE,
    });
    expect(await service.getRecommendations('exp-1')).toEqual([
      {
        action: 'WAIT',
        reason: 'Pas encore de données collectées',
        confidence: 1.0,
      },
    ]);
  });
});
