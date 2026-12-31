/**
 * Audit de crawl budget — chemins GA4 absents et sources fictives (mandat JD).
 *
 * Google remplace début 2027 le libellé « (not set) » par une chaîne vide :
 * les deux formes doivent donner le même audit, sans jamais fabriquer d'URL
 * ni se confondre avec l'accueil « / ».
 */
import { type ConfigService } from '@nestjs/config';

const mockRunReport = jest.fn();
jest.mock('@google-analytics/data', () => ({
  BetaAnalyticsDataClient: jest.fn(() => ({ runReport: mockRunReport })),
}));
jest.mock('googleapis', () => ({ google: {} }));

import {
  CrawlBudgetAuditService,
  fictitiousAuditNotice,
  splitGa4PageRows,
} from './crawl-budget-audit.service';

const GA4_ENV = {
  GA4_PROPERTY_ID: '311870207',
  GA4_CLIENT_EMAIL: 'svc@example.test',
  GA4_PRIVATE_KEY: 'test-key',
};

function makeService(env: Record<string, string> = {}) {
  const config = { get: (key: string) => env[key] } as unknown as ConfigService;
  return new CrawlBudgetAuditService(config);
}

/** Rapport GA4 par pagePath ; `absent` = forme rendue pour un chemin sans donnée. */
function ga4PageReport(absent: string | undefined) {
  const row = (path: string | undefined, sessions: number) => ({
    dimensionValues: [path === undefined ? {} : { value: path }],
    metricValues: [{ value: String(sessions) }],
  });
  return [
    {
      rows: [
        row('/', 500),
        row(absent, 300),
        row('/pieces/filtre-a-huile-5234.html', 120),
        row('(other)', 40),
      ],
    },
  ];
}

describe('splitGa4PageRows', () => {
  it('chemin absent ou agrégé : hors pages auditables, sessions gardées au total', () => {
    const out = splitGa4PageRows(
      [
        { path: '/', sessions: 10 },
        { path: '(not set)', sessions: 4 },
        { path: '', sessions: 3 },
        { path: undefined, sessions: 2 },
        { path: null, sessions: 1 },
        { path: '(other)', sessions: 5 },
        { path: '/pieces/a-1.html', sessions: 7 },
      ],
      'com',
    );
    expect(out.pages).toEqual([
      { url: 'https://www.automecanik.com/', sessions: 10 },
      { url: 'https://www.automecanik.com/pieces/a-1.html', sessions: 7 },
    ]);
    expect(out.totalSessions).toBe(32);
    expect(out.sessionsWithoutUrl).toBe(15);
  });

  it('rapport vide : aucun total inventé', () => {
    expect(splitGa4PageRows([], 'fr')).toEqual({
      pages: [],
      totalSessions: 0,
      sessionsWithoutUrl: 0,
    });
  });
});

describe('CrawlBudgetAuditService — GA4 réel, chemin absent avant et après 2027', () => {
  beforeEach(() => mockRunReport.mockReset());

  it.each([
    ['« (not set) » (avant 2027)', '(not set)'],
    ['chaîne vide (après 2027)', ''],
    ['valeur manquante', undefined],
  ])(
    '%s : même audit, « / » gardé, aucune URL fabriquée',
    async (_label, absent) => {
      mockRunReport.mockResolvedValue(ga4PageReport(absent));
      const res = await makeService(GA4_ENV).auditUrlConsistency({
        domain: 'com',
      });

      expect(res.ga4_urls.top_pages).toEqual([
        { url: 'https://www.automecanik.com/', sessions: 500 },
        {
          url: 'https://www.automecanik.com/pieces/filtre-a-huile-5234.html',
          sessions: 120,
        },
      ]);
      // Périmètre global : les sessions sans URL restent dans le total du rapport.
      expect(res.ga4_urls.total_sessions).toBe(960);
      expect(res.ga4_urls.sessions_without_url).toBe(340);
      const urls = JSON.stringify(res.ga4_urls.top_pages);
      expect(urls).not.toContain('(not set)');
      expect(urls).not.toContain('(other)');
      expect(urls).not.toContain('automecanik.com"');
      // GA4 est mesuré ici ; les URLs de l'app et GSC restent des jeux d'exemple.
      expect(res.fictitious_sources).toEqual(['app_urls', 'gsc_urls']);
    },
  );

  it('requête GA4 de l’audit inchangée : pagePath × sessions, sans filtre d’exclusion', async () => {
    mockRunReport.mockResolvedValue(ga4PageReport(''));
    await makeService(GA4_ENV).auditUrlConsistency({ domain: 'com' });
    expect(mockRunReport).toHaveBeenCalledTimes(1);
    expect(mockRunReport.mock.calls[0][0]).toEqual({
      property: 'properties/311870207',
      dateRanges: [{ startDate: '30daysAgo', endDate: 'today' }],
      dimensions: [{ name: 'pagePath' }],
      metrics: [{ name: 'sessions' }],
      orderBys: [{ metric: { metricName: 'sessions' }, desc: true }],
      limit: 1000,
    });
  });
});

describe('CrawlBudgetAuditService — sources fictives', () => {
  beforeEach(() => mockRunReport.mockReset());

  it('sans identifiants : trois sources fictives, une seule recommandation « non mesuré »', async () => {
    const res = await makeService().auditUrlConsistency({ domain: 'com' });
    expect(mockRunReport).not.toHaveBeenCalled();
    expect(res.fictitious_sources).toEqual([
      'app_urls',
      'gsc_urls',
      'ga4_urls',
    ]);
    expect(res.recommendations).toEqual([
      fictitiousAuditNotice(['app_urls', 'gsc_urls', 'ga4_urls']),
    ]);
    expect(res.recommendations[0]).toContain('NON MESURÉ');
  });

  it('erreur de l’API GA4 : repli sur le jeu d’exemple, signalé comme fictif', async () => {
    mockRunReport.mockRejectedValue(new Error('quota'));
    const res = await makeService(GA4_ENV).auditUrlConsistency({
      domain: 'com',
    });
    expect(res.fictitious_sources).toContain('ga4_urls');
    expect(res.recommendations).toHaveLength(1);
    expect(res.recommendations[0]).toContain('ga4_urls');
  });

  it('audit d’une gamme : aucun taux de crawl ni décision sur des données d’exemple', async () => {
    const res = await makeService().auditGamme(1303);
    expect(res.crawl_rate).toBeNull();
    expect(res.fictitious_sources).toEqual([
      'app_urls',
      'gsc_urls',
      'ga4_urls',
    ]);
    expect(res.recommendations).toEqual([
      fictitiousAuditNotice(['app_urls', 'gsc_urls', 'ga4_urls']),
    ]);
    expect(res.recommendations.join(' ')).not.toMatch(
      /EXCLUSION|INCLUSION|RÉDUCTION/,
    );
  });
});
