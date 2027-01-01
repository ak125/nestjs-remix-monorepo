/**
 * Rapports SEO : ce que le service ne mesure pas s'écrit `null` et se nomme.
 * Ni zéro, ni « bonne santé », ni diagnostic tiré de valeurs supposées.
 */
process.env.SUPABASE_URL ||= 'https://exemple.supabase.co';
process.env.SUPABASE_SERVICE_ROLE_KEY ||= 'cle-de-service-factice';

import { SeoPilotageController } from '../controllers/seo-pilotage.controller';
import {
  formatMonthlySummary,
  formatWeeklySummary,
} from '../types/seo-pilotage.types';
import { SeoPilotageService } from './seo-pilotage.service';

type Reponse = { data?: unknown[]; count?: number; error: unknown };
const PANNE: Reponse = { error: { message: 'statement timeout' } };
const page = (url: string) => ({ url, page_role: 'R1', temperature: 'cold' });

function sujet(lecture: Reponse, sante: Reponse) {
  const requete: Record<string, unknown> = {};
  for (const m of ['select', 'eq', 'in', 'ilike', 'limit'])
    requete[m] = () => requete;
  requete.then = (ok: (r: Reponse) => unknown) =>
    Promise.resolve(lecture).then(ok);
  const service = Object.create(
    SeoPilotageService.prototype,
  ) as SeoPilotageService;
  Object.assign(service, {
    logger: { log: jest.fn(), warn: jest.fn(), error: jest.fn() },
    callRpc: async () => sante,
  });
  Object.defineProperty(service, 'supabase', {
    value: { from: () => requete },
  });
  return service;
}
const VIDE: Reponse = { data: [], count: 0, error: null };
const NOTE: Reponse = {
  data: [{ page_role: 'R1', total: 12, with_risk: 0, avg_score: 80 }],
  error: null,
};

describe('rapports SEO', () => {
  it('base en panne : aucune bonne santé, aucun zéro, la cause est nommée', async () => {
    const r = await sujet(PANNE, PANNE).generateWeeklyReport();
    expect(r.summary.health).toBeNull();
    expect(r.indexationErrors).toBeNull();
    expect(r.byRole.R1.pageCount).toBeNull();
    expect(r.nonMesure.join()).toMatch(/lecture en échec/);
    expect(formatWeeklySummary(r)).not.toMatch(/✅|: 0/);
  });

  it('lecture bonne : la santé est calculée, une liste vide reste vide', async () => {
    const r = await sujet(VIDE, NOTE).generateWeeklyReport();
    expect(r.summary.health).toBe('healthy');
    expect(r.indexationErrors).toEqual([]);
    expect(r.byRole.R1.pageCount).toBe(12);
    expect(r.byRole.R2.pageCount).toBe(0);
    expect(r.summary.totalClicks).toBeNull();
    expect(formatWeeklySummary(r)).toMatch(/noindex : 0/);
  });

  it('mois : ni indexation supposée, ni cannibalisation « aucune »', async () => {
    const lu = { data: [page('/a')], count: 850, error: null };
    const r = await sujet(lu, NOTE).generateMonthlyReport();
    expect(r.summary).toMatchObject({ indexedPages: null, health: null });
    expect(r.cannibalization).toBeNull();
    expect(r.zombiePages).toMatchObject({ total: 850, byRole: null });
    expect(r.zombiePages.topZombies?.[0].impressions90d).toBeNull();
    expect(r.roleCoverage.R1).toMatchObject({
      totalPages: 850,
      indexedPages: null,
    });
    expect(formatMonthlySummary(r)).toMatch(/Cannibalisation : non mesuré/);
  });

  it('mois en panne : pages froides inconnues, pas zéro', async () => {
    const r = await sujet(PANNE, PANNE).generateMonthlyReport();
    expect(r.zombiePages.total).toBeNull();
    expect(r.roleCoverage.R1.totalPages).toBeNull();
    expect(r.nonMesure.join()).toMatch(/pages froides : lecture en échec/);
  });

  it('diagnostics : seule l’adresse R1 est jugée, le reste est nommé', async () => {
    const lu = {
      data: [page('/pieces/bruit-frein-1.html'), page('/pieces/filtre-7.html')],
      error: null,
    };
    const r = await sujet(lu, NOTE).generateAutoDiagnosticsReport();
    expect(r.diagnostics.map((d) => d.type)).toEqual(['router_contamination']);
    expect(r.nonMesure).toHaveLength(1);
    const vide = await sujet(PANNE, PANNE).generateAutoDiagnosticsReport();
    expect(vide.totalDiagnostics).toBe(0);
    expect(vide.nonMesure).toHaveLength(2);
  });

  it('une page seule : aucun diagnostic tiré de mesures supposées', () => {
    const c = new SeoPilotageController(sujet(VIDE, NOTE));
    expect(c.diagnoseUrl('/pieces/filtre-7.html')).toMatchObject({
      diagnostics: null,
    });
  });
});
