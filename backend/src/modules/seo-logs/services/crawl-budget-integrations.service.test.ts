/**
 * Expériences de crawl budget — aucune donnée d'exemple lue comme une mesure
 * (mandat JD, anomalie secondaire).
 *
 * Avant ce correctif, `getOrganicTraffic()` rendait 4500 sessions, 125
 * conversions et 15000 de revenu, et `getCrawlStats()` des volumes de crawl,
 * tous inventés ; une baseline de ce type est restée en base.
 */
import type { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AuthenticatedGuard } from '@auth/authenticated.guard';
import { IsAdminGuard } from '@auth/is-admin.guard';
import { CrawlBudgetAuditController } from '../controllers/crawl-budget-audit.controller';
import { CrawlBudgetExperimentController } from '../controllers/crawl-budget-experiment.controller';
import { CrawlBudgetAuditService } from './crawl-budget-audit.service';
import {
  CRAWL_BUDGET_NOT_MEASURED,
  CRAWL_BUDGET_SITEMAP_SOURCE_NOT_WIRED,
  CrawlBudgetOrchestratorService,
  GoogleAnalyticsService,
  GoogleSearchConsoleService,
  SitemapGeneratorService,
} from './crawl-budget-integrations.service';
import { CrawlBudgetSupabaseService } from './crawl-budget-supabase.service';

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

  it.each([
    ['aucune source mesurée', {}],
    [
      'crawl seul mesuré',
      { gsc: { getCrawlStats: async () => MEASURED_CRAWL } },
    ],
    [
      'trafic seul mesuré',
      { ga: { getOrganicTraffic: async () => MEASURED_TRAFFIC } },
    ],
  ])(
    'collecte quotidienne — %s : WAIT, valeur vide, aucune ligne écrite',
    async (_label, sources) => {
      const { service, supabase } = makeOrchestrator(sources);
      await expect(service.collectDailyMetrics('exp-1')).resolves.toEqual({
        state: 'WAIT',
        reason: `${CRAWL_BUDGET_NOT_MEASURED}, aucune métrique écrite`,
        metric: null,
      });
      expect(supabase.addMetric).not.toHaveBeenCalled();
    },
  );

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

    const collected = await service.collectDailyMetrics('exp-1');
    expect(collected).toMatchObject({
      state: 'MEASURED',
      reason: null,
      metric: { organic_sessions: 100 },
    });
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

describe('routes crawl-budget — valeur vide et état explicite, jamais un chiffre inventé', () => {
  /** Forme relevée en base (une expérience) : à plat, sans provenance. */
  const STORED_FLAT_BASELINE = {
    organicRevenue: 15000,
    organicSessions: 4500,
    organicConversions: 125,
  };
  const MEASURED_BASELINE = {
    crawl: MEASURED_CRAWL,
    traffic: MEASURED_TRAFFIC,
    measured: { crawl: true, traffic: true },
  };
  const experiment = (baseline: unknown) => ({
    id: 'exp-1',
    name: 'test',
    status: 'running',
    baseline,
  });
  const INVENTED = /4500|15000|\b125\b|50000|42000|12500|\b84\b/;
  const WAIT_BASELINE = {
    baseline: null,
    baseline_state: 'WAIT',
    baseline_reason: CRAWL_BUDGET_NOT_MEASURED,
  };

  const gsc = { getCrawlStats: jest.fn() };
  const ga = { getOrganicTraffic: jest.fn() };
  const supabase = {
    listExperiments: jest.fn(),
    getExperiment: jest.fn(),
    updateStatus: jest.fn(),
    addMetric: jest.fn(),
  };
  let app: INestApplication;

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      controllers: [
        CrawlBudgetAuditController,
        CrawlBudgetExperimentController,
      ],
      providers: [
        CrawlBudgetOrchestratorService,
        { provide: GoogleSearchConsoleService, useValue: gsc },
        { provide: GoogleAnalyticsService, useValue: ga },
        {
          provide: SitemapGeneratorService,
          useFactory: () =>
            new SitemapGeneratorService(
              supabase as unknown as CrawlBudgetSupabaseService,
            ),
        },
        { provide: CrawlBudgetAuditService, useValue: {} },
        { provide: CrawlBudgetSupabaseService, useValue: supabase },
      ],
    })
      .overrideGuard(AuthenticatedGuard)
      .useValue({ canActivate: () => true })
      .overrideGuard(IsAdminGuard)
      .useValue({ canActivate: () => true })
      .compile();
    app = moduleRef.createNestApplication({ logger: false });
    await app.init();
  });

  afterAll(async () => {
    await app.close();
  });

  beforeEach(() => {
    jest.resetAllMocks();
    gsc.getCrawlStats.mockResolvedValue(null);
    ga.getOrganicTraffic.mockResolvedValue(null);
  });

  it.each([
    ['d’exemple, à plat (forme en base)', STORED_FLAT_BASELINE],
    ['d’exemple, écrite avant le marqueur', LEGACY_FICTITIOUS_BASELINE],
    ['vide', {}],
    ['absente', null],
    [
      'à moitié mesurée',
      {
        ...LEGACY_FICTITIOUS_BASELINE,
        measured: { crawl: true, traffic: false },
      },
    ],
  ])(
    'liste, détail et statut — baseline %s : null + WAIT',
    async (_label, baseline) => {
      supabase.listExperiments.mockResolvedValue([experiment(baseline)]);
      supabase.getExperiment.mockResolvedValue(experiment(baseline));
      supabase.updateStatus.mockResolvedValue(experiment(baseline));
      const http = request(app.getHttpServer());

      const list = await http.get('/seo-logs/crawl-budget/experiments');
      const detail = await http.get('/seo-logs/crawl-budget/experiments/exp-1');
      const status = await http
        .patch('/seo-logs/crawl-budget/experiments/exp-1/status')
        .send({ status: 'paused' });

      for (const res of [list, detail, status]) {
        expect(res.status).toBe(200);
        expect(res.body.success).toBe(true);
        expect(res.text).not.toMatch(INVENTED);
      }
      const expected = { ...experiment(null), ...WAIT_BASELINE };
      expect(list.body.data).toEqual([expected]);
      expect(detail.body.data).toEqual(expected);
      expect(status.body.data).toEqual(expected);
    },
  );

  it('baseline mesurée : rendue telle quelle, état MEASURED', async () => {
    supabase.getExperiment.mockResolvedValue(experiment(MEASURED_BASELINE));
    const res = await request(app.getHttpServer()).get(
      '/seo-logs/crawl-budget/experiments/exp-1',
    );
    expect(res.body.data).toEqual({
      ...experiment(MEASURED_BASELINE),
      baseline_state: 'MEASURED',
      baseline_reason: null,
    });
  });

  it('expérience introuvable : data null, comme avant', async () => {
    supabase.getExperiment.mockResolvedValue(null);
    const res = await request(app.getHttpServer()).get(
      '/seo-logs/crawl-budget/experiments/inconnue',
    );
    expect(res.status).toBe(200);
    expect(res.body).toEqual({ success: true, data: null });
  });

  it('collect-metrics sans mesure : 200, data null, état WAIT, rien d’écrit', async () => {
    const res = await request(app.getHttpServer()).post(
      '/seo-logs/crawl-budget/experiments/exp-1/collect-metrics',
    );
    expect(res.status).toBe(200);
    expect(res.body).toEqual({
      success: true,
      state: 'WAIT',
      message: `${CRAWL_BUDGET_NOT_MEASURED}, aucune métrique écrite`,
      data: null,
    });
    expect(supabase.addMetric).not.toHaveBeenCalled();
  });

  it('collect-metrics avec deux sources mesurées : 200, métrique rendue, état MEASURED', async () => {
    gsc.getCrawlStats.mockResolvedValue(MEASURED_CRAWL);
    ga.getOrganicTraffic.mockResolvedValue(MEASURED_TRAFFIC);
    supabase.addMetric.mockImplementation(async (row: unknown) => row);
    const res = await request(app.getHttpServer()).post(
      '/seo-logs/crawl-budget/experiments/exp-1/collect-metrics',
    );
    expect(res.status).toBe(200);
    expect(res.body).toMatchObject({
      success: true,
      state: 'MEASURED',
      data: { experiment_id: 'exp-1', organic_sessions: 100 },
    });
  });

  it('collect-metrics : une panne d’écriture reste une erreur, pas un WAIT', async () => {
    gsc.getCrawlStats.mockResolvedValue(MEASURED_CRAWL);
    ga.getOrganicTraffic.mockResolvedValue(MEASURED_TRAFFIC);
    supabase.addMetric.mockRejectedValue(new Error('écriture refusée'));
    const res = await request(app.getHttpServer()).post(
      '/seo-logs/crawl-budget/experiments/exp-1/collect-metrics',
    );
    expect(res.status).toBe(500);
  });

  it.each([
    ['exclude', undefined],
    ['include', undefined],
    ['reduce', 50],
  ])(
    'sitemap filtré (%s) sans source d’URL : état WAIT, liste vide, ni URL d’exemple ni <urlset>',
    async (action, reduction_percent) => {
      supabase.getExperiment.mockResolvedValue({
        ...experiment(null),
        action,
        target_families: ['PNEU_VIEUX'],
        reduction_percent,
      });
      const res = await request(app.getHttpServer()).get(
        '/seo-logs/crawl-budget/experiments/exp-1/sitemap.xml',
      );
      expect(res.status).toBe(200);
      expect(res.body).toEqual({
        success: true,
        state: 'WAIT',
        message: CRAWL_BUDGET_SITEMAP_SOURCE_NOT_WIRED,
        data: null,
        urls: [],
      });
      expect(res.text).not.toMatch(/products\/piece|<loc>|<urlset|https?:\/\//);
    },
  );

  it('sitemap filtré : seules des URL fournies par la source y entrent, le filtre de l’expérience s’applique', async () => {
    supabase.getExperiment.mockResolvedValue({
      ...experiment(null),
      action: 'exclude',
      target_families: ['PNEU_VIEUX'],
    });
    const source = jest
      .spyOn(
        SitemapGeneratorService.prototype as unknown as {
          getAllProductUrls: () => Promise<unknown[]>;
        },
        'getAllProductUrls',
      )
      .mockResolvedValue([
        { url: 'https://example.test/a', familyCode: 'FREIN', priority: 0.8 },
        {
          url: 'https://example.test/b',
          familyCode: 'PNEU_VIEUX',
          priority: 0.5,
        },
      ]);
    try {
      const res = await request(app.getHttpServer()).get(
        '/seo-logs/crawl-budget/experiments/exp-1/sitemap.xml',
      );
      expect(res.status).toBe(200);
      expect(res.text.match(/<loc>[^<]*<\/loc>/g)).toEqual([
        '<loc>https://example.test/a</loc>',
      ]);
    } finally {
      source.mockRestore();
    }
  });

  it('top-gammes : liste vide et état WAIT, ni gamme ni recommandation d’exemple', async () => {
    const res = await request(app.getHttpServer()).get(
      '/seo-logs/crawl-budget/audit/top-gammes?metric=sessions&limit=5',
    );
    expect(res.status).toBe(200);
    expect(res.body).toEqual({
      success: true,
      data: {
        metric: 'sessions',
        limit: 5,
        order: 'desc',
        state: 'WAIT',
        reason: 'Classement des gammes non branché : non mesuré',
        results: [],
      },
    });
  });
});
