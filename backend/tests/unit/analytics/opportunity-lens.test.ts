import * as fs from 'fs';
import * as os from 'os';
import * as path from 'path';

import { main } from '../../../../scripts/analytics/opportunity-lens';
import {
  aggregate,
  anchorWindows,
  buildReport,
  channelOf,
  clickLoss,
  diagnoseMultiUrl,
  intentKey,
  pageEntity,
  potential,
  renderReport,
  resolveDestination,
  type CtrCurve,
  type LensContext,
  type LensExport,
  type QueryRow,
} from '../../../../scripts/analytics/opportunity-lens.logic';

// Toutes les mesures ci-dessous sont SYNTHÉTIQUES.
const W = anchorWindows(['2026-03-31', '2026-03-30']);
const full = (n: keyof typeof W, days: number) => ({
  ...W[n],
  days_present: days,
});
const windows = {
  current: full('current', 28),
  previous: full('previous', 28),
};
const R1 = 'https://exemple.test/pieces/filtre-a-huile-7.html';
const R3 = 'https://exemple.test/blog-pieces-auto/conseils/filtre-a-huile';
const CLIO =
  'https://exemple.test/pieces/filtre-a-huile-7/renault-140/clio-iii-140004/';
const CLIO_86 = CLIO + '1-5-dci-19052.html';
const CLIO_16 = CLIO + '1-6-16v-19055.html';
const curve: CtrCurve = {
  id: 'courbe-test',
  scope: 'fixture mobile',
  device: 'mobile',
  points: Array.from({ length: 20 }, (_, i) => ({
    rank: i + 1,
    impressions: 5000,
    ctr: 0.02,
  })),
};
const row = (over: Partial<QueryRow> = {}): QueryRow => ({
  page: R1,
  query: 'filtre à huile',
  device: 'mobile',
  window: 'current',
  impressions: 1000,
  clicks: 10,
  position: 8,
  ...over,
});
const make = (over: Partial<LensExport> = {}): LensExport => ({
  version: 1,
  source: {
    id: 'fixture',
    kind: 'synthetique',
    extracted_at: '2026-04-01T00:00:00Z',
  },
  scope: {
    country: 'fra',
    search_type: 'web',
    timezone: 'America/Los_Angeles',
  },
  windows,
  query_rows: [row()],
  page_rows: [],
  ...over,
});
const run = (e: LensExport | LensExport[], ctx: LensContext = {}) =>
  buildReport(Array.isArray(e) ? e : [e], { curves: [curve], ...ctx });

describe('fenêtres et mesures', () => {
  it('ancre les fenêtres sur la dernière journée complète commune', () => {
    expect(W.current).toEqual({ from: '2026-03-03', to: '2026-03-30' });
    expect(W.previous).toEqual({ from: '2026-02-03', to: '2026-03-02' });
    expect(W.long.from).toBe('2025-12-31');
    expect(W.yoy.to).toBe('2025-03-31');
  });

  it('CTR 1 %, 10 clics potentiels à CTR de référence 2 %, jamais une vente', () => {
    const report = run(make());
    const [d] = report.decisions;
    expect(renderReport(report)).toContain(
      '| Totaux de la page | indisponible',
    );
    expect(d.measures[0].ctr).toBe(0.01);
    expect(d.potential.clicks).toBe(10);
    expect(d.signals).toEqual(['RANG_4_15', 'CTR_FAIBLE']);
    expect(renderReport(report)).toContain('jamais une vente');
  });

  it('pondère la position par les impressions', () => {
    const m = aggregate([
      row({ impressions: 900, position: 4 }),
      row({ impressions: 100, position: 14 }),
    ]);
    expect(m.position).toBe(5);
  });

  it('ne chiffre rien sans courbe comparable ni effectif', () => {
    expect(potential(row(), 'desktop', [curve]).clicks).toBeNull();
    expect(
      potential(row({ impressions: 99 }), 'mobile', [curve]).reason,
    ).toContain('insuffisant');
    expect(potential(row(), 'mobile', []).clicks).toBeNull();
  });
});

describe('perte de clics', () => {
  const loss = (p: number, c: number, over = {}) =>
    clickLoss(
      { clicks: c, window: { ...windows.current, ...over } },
      { clicks: p, window: windows.previous },
    );

  it('déclenche à -31 %, pas à -30 %', () => {
    expect(loss(100, 69)).toMatchObject({ status: 'perte', change_pct: -31 });
    expect(loss(100, 70)).toMatchObject({ status: 'stable', change_pct: -30 });
  });

  it('traite à part base nulle, période incomplète et mesure absente', () => {
    expect(loss(0, 5).status).toBe('base_nulle');
    expect(loss(100, 10, { days_present: 27 }).status).toBe(
      'periode_incomplete',
    );
    expect(loss(100, 10, { days_present: null }).status).toBe(
      'periode_incomplete',
    );
    expect(clickLoss({ clicks: null }, { clicks: 3 }).status).toBe(
      'indisponible',
    );
  });
});

describe('déduplication et rejeu', () => {
  it('deux exports identiques comptent une fois, et le rejeu rend la même sortie', () => {
    const once = run(make());
    const twice = run([
      make(),
      make({ source: { ...make().source, id: 'copie' } }),
    ]);
    expect(twice.duplicates).toBe(1);
    expect(twice.conflicts).toEqual([]);
    expect(twice.decisions).toHaveLength(1);
    expect(twice.decisions[0].id).toBe(once.decisions[0].id);
    expect(twice.decisions[0].potential.clicks).toBe(10);
    expect(JSON.stringify(run(make()))).toBe(JSON.stringify(once));
  });

  it('signale une valeur contradictoire et garde l’extraction la plus récente', () => {
    const newer = make({
      source: {
        id: 'recent',
        kind: 'synthetique',
        extracted_at: '2026-04-02T00:00:00Z',
      },
      query_rows: [row({ clicks: 12 })],
    });
    const report = run([make(), newer]);
    expect(report.conflicts).toHaveLength(1);
    expect(report.decisions[0].measures[0].clicks).toBe(12);
  });

  it('une fenêtre plus ancienne devient un historique, sans s’ajouter', () => {
    const old = anchorWindows(['2025-12-31']);
    const report = run([
      make(),
      make({
        source: {
          id: 'ancien',
          kind: 'synthetique',
          extracted_at: '2026-01-01T00:00:00Z',
        },
        windows: { current: { ...old.current, days_present: 28 } },
      }),
    ]);
    expect(report.decisions).toHaveLength(1);
    expect(report.decisions[0].history).toHaveLength(1);
    expect(report.decisions[0].potential.clicks).toBe(10);
  });

  it('regroupe les formulations, garde les requêtes brutes et les mots du véhicule', () => {
    expect(intentKey('prix filtre à huile')).toBe(
      intentKey('Filtre a huile prix'),
    );
    expect(intentKey('filtre à huile 207')).not.toBe(
      intentKey('filtre à huile 208'),
    );
    const report = run(
      make({ query_rows: [row(), row({ query: 'filtre a huile' })] }),
    );
    expect(report.decisions).toHaveLength(1);
    expect(report.decisions[0].queries).toEqual([
      'filtre a huile',
      'filtre à huile',
    ]);
  });
});

describe('saison et 90 jours', () => {
  it('compare la page à N-1 sans en faire un signal, et garde les 90 jours à part', () => {
    const total = (window: 'current' | 'yoy' | 'long', clicks: number) => ({
      page: R1,
      window,
      impressions: 5000,
      clicks,
      position: 9,
    });
    const report = run(
      make({
        windows: { ...windows, yoy: full('yoy', 28), long: full('long', 90) },
        page_rows: [
          total('current', 50),
          total('yoy', 100),
          total('long', 200),
        ],
      }),
    );
    const [d] = report.decisions;
    expect(d.page_totals.yoy).toMatchObject({
      status: 'perte',
      change_pct: -50,
    });
    expect(d.page_totals.long?.clicks).toBe(200);
    expect(d.page_totals.loss.status).toBe('indisponible');
    expect(d.signals).not.toContain('PERTE_CLICS');
  });
});

describe('part masquée, GA4 et sources refusées', () => {
  it('laisse la part masquée non attribuée et GA4 vide indisponible', () => {
    const report = run(
      make({
        page_rows: [
          {
            page: R1,
            window: 'current',
            impressions: 5000,
            clicks: 100,
            position: 9,
          },
        ],
      }),
    );
    const totals = report.decisions[0].page_totals;
    expect(totals.named_clicks_pct).toBe(10);
    expect(totals.ga4).toBe('indisponible');
    expect(renderReport(report)).toContain('le reste non attribué');
  });

  it('une dimension GA4 absente est inconnue, jamais organic', () => {
    expect(['', '(not set)', null, undefined].map(channelOf)).toEqual(
      Array(4).fill('inconnu'),
    );
    const ga4 = {
      page: '/pieces/filtre-a-huile-7.html',
      window: 'current' as const,
      sessions: 4,
      purchases: null,
    };
    const report = run(make({ ga4_rows: [{ ...ga4, channel: '(not set)' }] }));
    expect(report.decisions[0].page_totals.ga4).toEqual([
      { channel: 'inconnu', sessions: 4, purchases: null },
    ]);
  });

  it('une source refusée est nommée et n’apporte aucune donnée', () => {
    const refused = make({
      source: {
        ...make().source,
        id: 'ga4',
        status: 'refusee',
        reason: 'accès refusé',
      },
    });
    const report = run(refused);
    expect(report.decisions).toEqual([]);
    expect(report.refused).toEqual([{ id: 'ga4', reason: 'accès refusé' }]);
  });
});

describe('page responsable', () => {
  it('lit rôle et identifiants Massdoc dans l’URL', () => {
    expect(pageEntity(CLIO_86)).toMatchObject({
      role: 'R2',
      gamme: 'filtre-a-huile',
      pg_id: 7,
      type_id: 19052,
    });
    expect(pageEntity('/diagnostic-auto').role).toBeNull();
  });

  it('départage R1, R2 et R3 sur les mêmes pages observées', () => {
    const pages = [R1, R3, CLIO_86, CLIO_16].map(pageEntity);
    const path = (q: string) => resolveDestination(q, pages);
    expect(path('filtre à huile prix')).toMatchObject({
      role: 'R1',
      path: pageEntity(R1).path,
    });
    expect(path('quand changer filtre à huile')).toMatchObject({
      role: 'R3',
      path: pageEntity(R3).path,
    });
    expect(path('filtre à huile clio 1.5 dci')).toMatchObject({
      role: 'R2',
      path: pageEntity(CLIO_86).path,
    });
    expect(path('filtre à huile clio')).toMatchObject({
      role: 'R2',
      path: null,
    });
    expect(path('quel filtre à huile choisir').role).toBe('R1');
    expect(path('voyant filtre à huile')).toMatchObject({
      role: null,
      path: null,
      owner: '20',
    });
  });

  it('n’invente aucune URL quand la page responsable n’est pas observée', () => {
    expect(
      resolveDestination('filtre à huile', [pageEntity(CLIO_86)]),
    ).toMatchObject({ role: 'R1', path: null });
  });

  it('distingue complémentaires, variantes et concurrentes', () => {
    const verdict = (urls: string[], previous: string | null = null) =>
      diagnoseMultiUrl(urls.map(pageEntity), {
        current: pageEntity(urls[0]).path,
        previous,
      })?.verdict;
    expect(verdict([R1, R3])).toBe('complementaire');
    expect(verdict([CLIO_86, CLIO_16])).toBe('variantes_vehicule');
    expect(
      verdict([R3, 'https://exemple.test/blog-pieces-auto/filtre-huile-guide']),
    ).toBe('concurrence_probable');
    expect(verdict([R1, R3], pageEntity(R3).path)).toBe('concurrence_probable');
    expect(verdict([R1])).toBeUndefined();
  });

  it('deux pages concurrentes : une action de comparaison, aucune route changée', () => {
    const rival = 'https://exemple.test/blog-pieces-auto/filtre-huile-guide';
    const q = { query: 'quand changer filtre à huile' };
    const [d] = run(
      make({
        query_rows: [
          row({ ...q, page: R3 }),
          row({ ...q, page: rival, clicks: 1 }),
        ],
      }),
    ).decisions;
    expect(d.multi_url?.verdict).toBe('concurrence_probable');
    expect(d.action.text).not.toMatch(/rediriger|supprimer|créer/);
  });
});

describe('offre, priorité, vidéo', () => {
  it('alerte sur marge et montage inconnus, sans note artificielle', () => {
    const report = run(
      make({
        query_rows: [
          row({ page: CLIO_86, query: 'filtre à huile clio 1.5 dci' }),
        ],
      }),
    );
    expect(report.decisions[0].alerts).toEqual(
      expect.arrayContaining([
        'marge inconnue',
        'montage non prouvé',
        'offre inconnue : aucune recommandation d’achat',
      ]),
    );
    expect(report.grid.status).toBe('incomplet');
    expect(JSON.stringify(report)).not.toMatch(/"score"/);
  });

  it('sans offre vendable, oriente vers le catalogue', () => {
    const offers = [
      {
        gamme: 'filtre-a-huile',
        sellable: false,
        margin_known: null,
        fitment_proven: null,
        source: 'fixture',
      },
    ];
    const [d] = run(make(), { offers }).decisions;
    expect(d.action).toMatchObject({
      code: 'DIAGNOSTIC_CATALOGUE',
      owner: '10',
    });
  });

  it('propose de réutiliser la vidéo existante', () => {
    const videos = [
      {
        video_id: 'fafa-filtre-huile-001',
        gamme: 'filtre-a-huile',
        mode: 'SHORT',
        status: 'DRAFT_ONLY',
      },
    ];
    const [d] = run(
      make({
        query_rows: [row({ query: 'quand changer filtre à huile', page: R3 })],
      }),
      { videos },
    ).decisions;
    expect(d.video.existing[0]).toContain('fafa-filtre-huile-001');
    expect(d.video.reason).toContain('ne pas en créer une autre');
    expect(d.geo.useful).toBe(true);
  });

  it('montre un cas de vérification même sans signal, et dit s’il manque', () => {
    const e = make({
      query_rows: [
        row({ query: 'prix filtre à huile', position: 36, clicks: 0 }),
      ],
    });
    const report = run(e, {
      curves: [],
      verify: ['filtre à huile prix', 'requête absente'],
    });
    expect(report.decisions[0]).toMatchObject({
      verification: true,
      signals: [],
      action: { code: 'AUCUNE' },
    });
    expect(report.verifications.map((v) => v.status)).toEqual([
      'mesurée',
      'absente des mesures',
    ]);
  });

  it('ne tranche pas entre deux motorisations de même nom', () => {
    const sister = CLIO + '1-5-dci-19053.html';
    const query = 'filtre à huile clio 3 1.5 dci';
    const old = anchorWindows(['2025-12-31']);
    const recent = make({ query_rows: [row({ query, page: sister })] });
    const past = (rows: Partial<LensExport>) =>
      make({
        source: {
          id: 'ancien',
          kind: 'synthetique',
          extracted_at: '2026-01-01T00:00:00Z',
        },
        windows: { current: { ...old.current, days_present: 28 } },
        query_rows: [],
        ...rows,
      });
    // Google montre deux variantes selon la période : la page responsable reste à départager.
    const [split] = run([
      recent,
      past({ query_rows: [row({ query, page: CLIO_86 })] }),
    ]).decisions;
    expect(split.destination).toMatchObject({
      role: 'R2',
      path: null,
      owner: '10',
    });
    expect(split.action.code).toBe('DEPARTAGER_DESTINATION');
    // Une seule variante vue pour la requête, l'autre connue par ses totaux : alerte.
    const [alone] = run([
      recent,
      past({
        page_rows: [
          {
            page: CLIO_86,
            window: 'current',
            impressions: 5,
            clicks: 0,
            position: 9,
          },
        ],
      }),
    ]).decisions;
    expect(alone.destination.path).toBe(pageEntity(sister).path);
    expect(alone.alerts.join()).toContain(
      'puissance en ch : même nom aussi pour type_id 19052',
    );
  });

  it('ne propose qu’un témoin de même gamme, même rôle et volume proche', () => {
    const page = (path: string, impressions: number) => ({
      page: 'https://exemple.test/pieces/' + path,
      window: 'current' as const,
      impressions,
      clicks: 0,
      position: 9,
    });
    const rows = [row({ page: CLIO_86, query: 'filtre à huile clio 1.5 dci' })];
    const control = (other: number) =>
      run(
        make({
          query_rows: rows,
          page_rows: [
            { ...page('', 1000), page: CLIO_86 },
            { ...page('', other), page: CLIO_16 },
          ],
        }),
      ).experiment[0].control;
    expect(control(1500)).toBe(pageEntity(CLIO_16).path);
    expect(control(3000)).toBeNull();
  });

  it('se généralise à une autre gamme sans exception de code', () => {
    const page =
      'https://exemple.test/pieces/courroie-d-accessoire-10/renault-140/clio-iii-140004/1-5-dci-19052.html';
    const [d] = run(
      make({
        query_rows: [
          row({ page, query: 'courroie accessoire clio 3 1.5 dci' }),
        ],
      }),
    ).decisions;
    expect(d).toMatchObject({
      pg_id: 10,
      type_id: 19052,
      destination: { role: 'R2' },
    });
    for (const f of ['opportunity-lens.ts', 'opportunity-lens.logic.ts']) {
      const code = fs.readFileSync(
        path.resolve(__dirname, '../../../../scripts/analytics', f),
        'utf8',
      );
      expect(code).not.toMatch(/filtre-a-huile|courroie/);
    }
  });
});

describe('CLI hors ligne', () => {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'lens-'));
  const file = path.join(dir, 'export.json');
  beforeAll(() => fs.writeFileSync(file, JSON.stringify(make())));
  afterAll(() => fs.rmSync(dir, { recursive: true }));

  it('écrit deux fichiers et rend les mêmes octets au second passage', () => {
    const out = path.join(dir, 'sortie');
    const args = [
      '--export',
      file,
      '--gamme',
      'filtre-a-huile',
      '--sortie',
      out,
    ];
    main(args);
    const first = fs
      .readdirSync(out)
      .map((f) => fs.readFileSync(path.join(out, f), 'utf8'));
    main(args);
    expect(fs.readdirSync(out)).toEqual(['decisions.json', 'decisions.md']);
    expect(
      fs
        .readdirSync(out)
        .map((f) => fs.readFileSync(path.join(out, f), 'utf8')),
    ).toEqual(first);
    // La vidéo existante est lue dans les briefs réels du dépôt.
    expect(first[1]).toContain('fafa-filtre-huile-001');
  });

  it.each([
    ['--export', 'postgresql://hote.test:5432/base'],
    ['--export', 'https://exemple.test/export.json'],
    ['--export', '//hote.test/partage'],
    ['--export', 'host=hote.test dbname=base'],
    ['--base', 'dev'],
  ])('refuse %s %s avant toute connexion', (name, value) => {
    expect(() =>
      main([name, value, '--sortie', path.join(dir, 'non')]),
    ).toThrow(/réseau/);
    expect(fs.existsSync(path.join(dir, 'non'))).toBe(false);
  });

  it('refuse d’écrire des mesures réelles dans le dépôt public', () => {
    const real = path.join(dir, 'reel.json');
    fs.writeFileSync(
      real,
      JSON.stringify(make({ source: { ...make().source, kind: 'reel' } })),
    );
    expect(() =>
      main(['--export', real, '--sortie', path.resolve(__dirname, 'non')]),
    ).toThrow(/public/);
  });
});
