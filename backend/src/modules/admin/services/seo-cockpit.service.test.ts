/**
 * SEO Hub : une lecture en erreur n'est ni un zéro, ni une liste vide, ni une
 * alerte. Un zéro réellement compté reste un zéro.
 */
process.env.SUPABASE_URL ||= 'https://exemple.supabase.co';
process.env.SUPABASE_SERVICE_ROLE_KEY ||= 'cle-de-service-factice';

import {
  CockpitAlertsSchema,
  CockpitDashboardSchema,
  IndexChangesSchema,
} from '@repo/seo-types';
import { SeoCockpitService } from './seo-cockpit.service';

type Reponse = {
  data?: unknown;
  count?: number | null;
  error: { message: string } | null;
};
type Table = Reponse | ((colonne: string) => Reponse);

const PANNE: Reponse = {
  data: null,
  count: null,
  error: { message: 'statement timeout' },
};
const compte = (count: number): Reponse => ({ count, data: null, error: null });

/** Les colonnes lues sont vérifiées : `id` n'existe pas dans `__blog_advice`. */
const CLES: Record<string, string> = {
  __blog_advice: 'ba_id',
  __blog_guide: 'bg_id',
};

function sujet(
  options: {
    tables?: Record<string, Table>;
    completude?: Reponse;
    file?: () => Promise<unknown>;
    recalcul?: unknown;
  } = {},
) {
  const service = Object.create(
    SeoCockpitService.prototype,
  ) as SeoCockpitService;
  const from = (table: string) => {
    let colonne = '';
    const requete: Record<string, unknown> = {};
    for (const m of ['eq', 'in', 'order', 'limit', 'range', 'gte']) {
      requete[m] = () => requete;
    }
    requete.select = (c: string) => {
      colonne = c;
      return requete;
    };
    requete.then = (ok: (r: Reponse) => unknown, ko: (e: unknown) => unknown) =>
      Promise.resolve()
        .then(() => {
          if (CLES[table] && colonne !== CLES[table]) {
            return {
              ...PANNE,
              error: { message: `column ${colonne} does not exist` },
            };
          }
          const reponse = options.tables?.[table] ?? compte(10);
          return typeof reponse === 'function' ? reponse(colonne) : reponse;
        })
        .then(ok, ko);
    return requete;
  };
  const completude = options.completude ?? {
    data: [{ with_title: 10, with_desc: 10 }],
    error: null,
  };
  Object.assign(service, {
    schedulerService: {
      getQueueStats: options.file ?? (async () => ({ waiting: 0, failed: 0 })),
    },
    riskFlagsEngine: {
      refreshAllRiskFlags: async () => options.recalcul ?? { updated: 3 },
    },
    callRpc: async () => completude,
  });
  Object.defineProperty(service, 'supabase', {
    value: { from },
    configurable: true,
  });
  return service;
}

describe('SEO Hub : tableau de bord', () => {
  it('rend un contrat valide, et un zéro compté reste zéro', async () => {
    const tableau = await sujet({
      tables: { __seo_reference: compte(0) },
    }).getUnifiedDashboard();

    expect(() => CockpitDashboardSchema.parse(tableau)).not.toThrow();
    expect(tableau.mesures.r4References).toMatchObject({
      valeur: 0,
      statut: 'verifie',
    });
    expect(tableau.mesures.queueFailed).toMatchObject({
      valeur: 0,
      statut: 'verifie',
    });
  });

  it('compte les conseils par leur vraie clé', async () => {
    const { mesures } = await sujet({
      tables: { __blog_advice: compte(85) },
    }).getUnifiedDashboard();
    expect(mesures.blogArticles).toMatchObject({
      valeur: 85,
      statut: 'verifie',
    });
  });

  it.each(['__seo_page', '__seo_confusion_pairs', '__seo_observable'])(
    'une panne de %s ne touche que sa mesure',
    async (table) => {
      const { mesures } = await sujet({
        tables: { [table]: PANNE },
      }).getUnifiedDashboard();
      const pannes = Object.values(mesures).filter(
        (m) => m.statut === 'indisponible',
      );
      expect(pannes).toHaveLength(1);
      expect(pannes[0]).toMatchObject({
        valeur: null,
        source: table,
        cause: 'statement timeout',
      });
    },
  );

  it('dit non mesuré ce que personne ne relève, au lieu de zéro', async () => {
    const { mesures } = await sujet().getUnifiedDashboard();
    for (const cle of [
      'urlsAtRisk',
      'riskOrphan',
      'riskDuplicate',
      'riskWeakCluster',
      'riskLowCrawl',
      'crawl24h',
    ] as const) {
      expect(mesures[cle]).toMatchObject({
        valeur: null,
        statut: 'non_mesure',
      });
    }
  });

  it('ne conclut pas « bon » quand la moitié du score n’est pas mesurée', async () => {
    const tableau = await sujet().getUnifiedDashboard();
    expect(tableau.score).toEqual({
      min: 50,
      max: 100,
      non_mesures: ['risques par URL', 'passages de Googlebot'],
    });
    expect(tableau.status).toBe('UNKNOWN');
  });

  it('une file en panne n’est pas une file vide', async () => {
    const { mesures, score } = await sujet({
      file: async () => {
        throw new Error('ECONNREFUSED');
      },
    }).getUnifiedDashboard();
    expect(mesures.queueFailed).toMatchObject({
      valeur: null,
      statut: 'indisponible',
      cause: 'ECONNREFUSED',
    });
    expect(score.non_mesures).toContain('files de contrôle');
  });

  it.each<[string, Reponse]>([
    ['erreur', PANNE],
    ['réponse vide', { data: [], error: null }],
    ['champ manquant', { data: [{ with_title: 4 }], error: null }],
  ])('complétude illisible (%s) : ni 0 %%, ni points perdus', async (_, r) => {
    const { mesures, score } = await sujet({
      completude: r,
    }).getUnifiedDashboard();
    expect(mesures.contentCompletion).toMatchObject({
      valeur: null,
      statut: 'indisponible',
    });
    expect(score.max).toBe(100);
    expect(score.non_mesures).toContain('contenu');
  });
});

describe('SEO Hub : alertes', () => {
  it('une complétude en panne ne crée pas l’alerte « toutes les gammes »', async () => {
    const lu = await sujet({
      tables: { pieces_gamme: compte(232) },
      completude: PANNE,
    }).getConsolidatedAlerts();
    expect(lu.alertes).toEqual([]);
    expect(lu.sources).toContainEqual(
      expect.objectContaining({
        source: 'complétude des gammes',
        statut: 'indisponible',
        cause: 'statement timeout',
      }),
    );
  });

  it('liste vide valide : toutes les sources sont vérifiées', async () => {
    const lu = await sujet().getConsolidatedAlerts();
    expect(() => CockpitAlertsSchema.parse(lu)).not.toThrow();
    expect(lu.alertes).toEqual([]);
    expect(lu.sources.every((s) => s.statut === 'verifie')).toBe(true);
  });

  it('garde les vraies alertes', async () => {
    const lu = await sujet({
      tables: { pieces_gamme: compte(232) },
      completude: {
        data: [{ with_title: 140, with_desc: 140 }],
        error: null,
      },
      file: async () => ({ waiting: 0, failed: 2 }),
    }).getConsolidatedAlerts();
    expect(lu.alertes.map((a) => [a.type, a.severity])).toEqual([
      ['CONTENT_GAP', 'HIGH'],
      ['QUEUE', 'MEDIUM'],
    ]);
  });
});

describe('SEO Hub : indexation', () => {
  const releve = (
    url: string,
    index_status: string,
    snapshot_date: string,
  ) => ({
    url,
    index_status,
    snapshot_date,
  });
  const avec = (data: unknown[]) =>
    sujet({ tables: { __seo_index_history: { data, error: null } } });

  beforeAll(() => {
    jest.useFakeTimers({ now: new Date('2026-12-30T12:00:00Z') });
  });
  afterAll(() => {
    jest.useRealTimers();
  });

  it('aucun relevé : non mesuré, pas « aucun changement »', async () => {
    const lu = await avec([]).getIndexChanges();
    expect(lu.source.statut).toBe('non_mesure');
  });

  it('déduit le changement de deux relevés de la même page', async () => {
    const lu = await avec([
      releve('/a', 'NOT_INDEXED', '2026-12-29'),
      releve('/b', 'INDEXED', '2026-12-29'),
      releve('/a', 'INDEXED', '2026-12-28'),
      releve('/b', 'INDEXED', '2026-12-28'),
      releve('/c', 'NOT_FOUND', '2026-12-28'),
    ]).getIndexChanges();
    expect(() => IndexChangesSchema.parse(lu)).not.toThrow();
    expect(lu).toMatchObject({
      urls_comparees: 2,
      changements: [
        {
          url: '/a',
          oldStatus: 'INDEXED',
          newStatus: 'NOT_INDEXED',
          changedAt: '2026-12-29',
        },
      ],
      source: { statut: 'partiel', observe_le: '2026-12-29' },
    });
  });

  it('signale une source périmée', async () => {
    const lu = await avec([
      releve('/a', 'INDEXED', '2026-11-30'),
    ]).getIndexChanges();
    expect(lu.source).toMatchObject({
      statut: 'ancien',
      observe_le: '2026-11-30',
    });
  });

  it('une panne remonte', async () => {
    await expect(
      sujet({ tables: { __seo_index_history: PANNE } }).getIndexChanges(),
    ).rejects.toMatchObject({ message: 'statement timeout' });
  });
});

describe('SEO Hub : recalcul et historique', () => {
  it('un recalcul en échec n’est pas un succès à zéro page', async () => {
    await expect(
      sujet({
        recalcul: { updated: 0, error: 'permission denied' },
      }).refreshAllRisks(),
    ).rejects.toThrow('permission denied');
    await expect(sujet().refreshAllRisks()).resolves.toMatchObject({
      count: 3,
    });
  });

  it('l’historique en panne n’est pas un historique vide', async () => {
    await expect(
      sujet({ tables: { gamme_seo_audit: PANNE } }).getAuditHistory(),
    ).rejects.toMatchObject({ message: 'statement timeout' });
  });

  it('borne le mois au mois courant quand la semaine commence le mois d’avant', async () => {
    jest.useFakeTimers({ now: new Date(2026, 6, 2, 12) }); // jeudi 2 juillet
    const bornes: string[] = [];
    const service = sujet();
    const { from } = (
      service as unknown as {
        supabase: { from: (t: string) => Record<string, unknown> };
      }
    ).supabase;
    Object.defineProperty(service, 'supabase', {
      value: {
        from: (t: string) => {
          const requete = from(t);
          requete.gte = (_: string, borne: string) => {
            bornes.push(borne);
            return requete;
          };
          return requete;
        },
      },
    });
    Object.assign(service, {
      callRpc: async () => ({ data: [], error: null }),
    });
    await service.getAuditStats();
    jest.useRealTimers();
    expect(bornes).toEqual([
      new Date(2026, 6, 2).toISOString(),
      new Date(2026, 5, 28).toISOString(),
      new Date(2026, 6, 1).toISOString(),
    ]);
  });
});
