import { SeoPilotageService } from '../../../src/modules/seo/services/seo-pilotage.service';
import { formatMonthlySummary } from '../../../src/modules/seo/types/seo-pilotage.types';
it('ne déduit ni indexation, ni santé, ni trafic de la seule présence dans le catalogue', async () => {
  const db = {
    select: () => db,
    from: () => db,
    in: () => db,
    eq: async () => ({ count: 2, error: null }),
    limit: async () => ({
      data: [{ page_role: 'R1', temperature: 'cold', url: '/exemple' }],
      error: null,
    }),
    not: async () => ({
      data: [{ page_role: 'R1' }, { page_role: 'R1' }],
      error: null,
    }),
  };
  const svc = Object.create(SeoPilotageService.prototype);
  Object.defineProperties(svc, {
    supabase: { value: db },
    logger: { value: { log: jest.fn(), error: jest.fn() } },
  });
  const report = await (svc as SeoPilotageService).generateMonthlyReport();
  expect(report.summary).toMatchObject({
    health: null,
    indexedPages: null,
    totalClicks: null,
  });
  expect(report.cannibalization).toBeNull();
  expect(report.zombiePages.topZombies[0].impressions90d).toBeNull();
  expect(formatMonthlySummary(report)).toMatch(/non mesuré/i);
  expect(formatMonthlySummary(report)).not.toContain('Impressions: 0');
});

it('garde un score nul critique, suspend une source incomplète et ne déclare pas un trafic nul', async () => {
  const svc = Object.create(SeoPilotageService.prototype);
  Object.defineProperties(svc, {
    logger: { value: { log: jest.fn() } },
    getRoleHealthSummary: { value: async () => [] },
    getIndexationErrors: { value: async () => [] },
  });
  expect(svc.calculateOverallHealth([{ avg_score: 0, with_risk: 0 }])).toBe(
    'critical',
  );
  expect(svc.calculateOverallHealth([])).toBeNull();
  expect(
    svc.calculateOverallHealth([{ avg_score: null, with_risk: 0 }]),
  ).toBeNull();
  const report = await (svc as SeoPilotageService).generateWeeklyReport();
  expect(report.summary).toMatchObject({ health: null, totalClicks: null });
  expect(report.newErrors).toBeNull();
});
