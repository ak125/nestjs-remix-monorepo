import * as fs from 'fs';
import * as os from 'os';
import * as path from 'path';

import { main as importLinks } from '../../../../scripts/analytics/backlinks-gsc';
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
  reprise10,
  type Fiche10,
  type CtrCurve,
  type LensContext,
  type LensExport,
  type PageRow,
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
const pageRow = (over: Partial<PageRow> = {}): PageRow => ({
  page: R1,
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
    expect(d.needs[0].measures[0].ctr).toBe(0.01);
    expect(d.potential.clicks).toBe(10);
    expect(d.signals).toEqual(['RANG_4_15', 'CTR_FAIBLE']);
    expect(renderReport(report)).toContain('jamais une vente');
  });

  it('échappe la barre oblique inverse et la barre verticale dans le rendu', () => {
    const text = renderReport(
      run(
        make({
          scope: {
            country: 'a\\|b',
            search_type: 'c\\d',
            timezone: 'e|f',
          },
        }),
      ),
    );
    expect(text).toContain('a\\\\\\|b');
    expect(text).toContain('c\\\\d');
    expect(text).toContain('e\\|f');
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
    expect(report.decisions[0].needs[0].measures[0].clicks).toBe(12);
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
    expect(report.decisions[0].needs[0].history).toHaveLength(1);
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

describe('page responsable : carburant et génération', () => {
  const at = (path: string) =>
    pageEntity('https://exemple.test/pieces/filtre-a-huile-7/' + path);
  const TIPO_D = at('fiat-58/tipo-ii-berline-58182/1-6-d-66224.html');
  const TIPO = at('fiat-58/tipo-ii-58181/1-4-66200.html');
  const CORSA = at('opel-123/corsa-d-123048/1-3-cdti-19726.html');
  const III = pageEntity(CLIO_86);
  const go = (q: string, ...pages: ReturnType<typeof at>[]) =>
    resolveDestination('filtre à huile ' + q, pages);
  const SURE = 'véhicule et motorisation nommés';

  it('un diesel n’est jamais responsable d’une requête essence, ni l’inverse', () => {
    const d = go('fiat tipo 1.6 essence', TIPO_D);
    expect(d).toMatchObject({ role: 'R2', path: null, owner: '10' });
    expect(d.reason).toContain('carburant');
    const vti = at('peugeot-128/301-128023/1-2-vti-58768.html');
    expect(go('301 1.2 diesel', vti).path).toBeNull();
    expect(go('301 1.2 hdi', vti).path).toBeNull();
    const hybrid = at(
      'hyundai-76/tucson-ii-76108/1-6-crdi-hybrid-48v-68882.html',
    );
    expect(go('tucson 2 1.6 essence', hybrid).path).toBeNull();
    // La variante compatible reste choisie quand elle est observée.
    const petrol = at('fiat-58/tipo-ii-berline-58182/1-6-66225.html');
    expect(go('tipo 1.6 essence', TIPO_D, petrol).path).toBe(petrol.path);
  });

  it('garde le « d » de la motorisation, collé ou non, sans le confondre avec une élision', () => {
    expect(TIPO_D.engine).toEqual(['1.6', 'd']);
    expect(go('tipo 2 1.6', TIPO_D).reason).toContain(
      'motorisation incomplète',
    );
    for (const q of ['1.6 d', '1.6d', '1,6 d', '1.6 diesel', '1.6 gasoil'])
      expect(go('tipo 2 ' + q, TIPO_D)).toMatchObject({
        path: TIPO_D.path,
        reason: SURE,
      });
    expect(intentKey('courroie 206 1.9d avec clim')).toBe(
      intentKey('courroie 206 1.9 d avec clim'),
    );
    expect(intentKey('courroie 206 1.9 d')).not.toBe(
      intentKey('courroie 206 1.9'),
    );
    expect(intentKey('courroie d accessoire')).toBe(
      intentKey("courroie d'accessoire"),
    );
    expect(intentKey('courroie d accessoire')).toBe(
      intentKey('courroie accessoire'),
    );
  });

  it('un carburant que l’URL ne dit pas reste non vérifié', () => {
    for (const fuel of ['essence', 'gpl']) {
      const d = go('tipo 2 1.4 ' + fuel, TIPO);
      expect(d.path).toBe(TIPO.path);
      expect(d.reason).not.toContain(SURE);
      expect(d.alerts.join()).toContain('carburant non vérifié');
    }
    // Un sigle absent de l’URL n’est pas confirmé par son seul carburant.
    expect(go('tipo 2 1.6 multijet', TIPO_D).reason).toContain(
      'motorisation incomplète',
    );
  });

  it('compare chiffres arabes et romains, une génération contraire écarte la page', () => {
    for (const q of ['clio 3 1.5 dci', 'clio iii 1.5 dci'])
      expect(go(q, III)).toMatchObject({ path: III.path, reason: SURE });
    for (const q of ['clio 4 1.5 dci', 'clio iv 1.5 dci']) {
      const d = go(q, III);
      expect(d).toMatchObject({ role: 'R2', path: null, owner: '10' });
      expect(d.reason).toContain('génération');
    }
    const IV = at('renault-140/clio-iv-140005/1-5-dci-55555.html');
    expect(go('clio 4 1.5 dci', III, IV).path).toBe(IV.path);
    expect(go('corsa c 1.3 cdti', CORSA).path).toBeNull();
    expect(go('corsa d 1.3 cdti', CORSA).reason).toBe(SURE);
  });

  it('une génération absente de la requête est à confirmer', () => {
    for (const [q, page] of [
      ['opel corsa 1.3 cdti', CORSA],
      ['clio 1.5 dci', III],
      [
        'mercedes classe c 220 cdi',
        at('mercedes-benz-108/classe-c-w203-108038/c-220-cdi-54930.html'),
      ],
    ] as const) {
      const d = go(q, page);
      expect(d.path).toBe(page.path);
      expect(d.reason).not.toContain(SURE);
      expect(d.alerts.join()).toContain('génération à confirmer');
    }
  });

  it('un nombre qui n’est pas une génération n’écarte aucune page', () => {
    for (const q of [
      'clio 1.5 dci 5 portes',
      'clio 5 portes 1.5 dci',
      'clio 15 dci',
      'clio 1,5 dci',
      'clio 1.5 dci phase 2',
    ])
      expect(go(q, III).path).toBe(III.path);
    // Modèle sans génération dans l’URL : rien à confirmer.
    const p206 = at('peugeot-128/206-128014/1-4-hdi-30091.html');
    expect(go('206 1.4 hdi', p206)).toMatchObject({ reason: SURE, alerts: [] });
  });

  it('porte la réserve jusque dans la fiche', () => {
    const page = 'https://exemple.test' + CORSA.path;
    const report = run(
      make({
        query_rows: [row({ page, query: 'filtre à huile corsa 1.3 cdti' })],
      }),
    );
    expect(report.decisions[0].alerts.join()).toContain(
      'génération à confirmer',
    );
    expect(renderReport(report)).toContain('génération à confirmer');
  });
});

describe('disparitions des mesures', () => {
  const before = (over: Partial<QueryRow> = {}) =>
    row({ window: 'previous', clicks: 40, ...over });
  const total = (
    page: string,
    window: 'current' | 'previous',
    clicks = 50,
  ) => ({
    page,
    window,
    impressions: 900,
    clicks,
    position: 5,
  });
  const gone = before({ query: 'filtre à huile 207' });

  it('montre la requête et la page disparues, avec les clics de départ', () => {
    const report = run(
      make({
        query_rows: [row(), before(), gone],
        page_rows: [total(R1, 'current'), total(R3, 'previous', 60)],
      }),
    );
    expect(report.disappeared).toMatchObject([
      { kind: 'page', page: pageEntity(R3).path, previous_clicks: 60 },
      { kind: 'requête', query: gone.query, previous_clicks: 40 },
    ]);
    const text = renderReport(report);
    const lines = text.split('\n').filter((l) => l.includes('207'));
    expect(lines.join()).toContain('40 clics');
    expect(text).toContain('Google masque les requêtes rares');
    expect(text).not.toMatch(/-100 %|−100 %|: 0 clic/);
  });

  it('ne dit rien si une fenêtre est incomplète ou inconnue', () => {
    for (const days of [27, null]) {
      for (const name of ['current', 'previous'] as const) {
        const report = run(
          make({
            windows: {
              ...windows,
              [name]: { ...windows[name], days_present: days },
            },
            query_rows: [row(), gone],
            page_rows: [total(R3, 'previous', 60)],
          }),
        );
        expect(report.disappeared).toEqual([]);
        expect(report.small_disappearances).toBe(0);
      }
    }
  });

  it('compte sans détailler sous le plancher de petite base', () => {
    const at = (clicks: number) =>
      run(make({ query_rows: [row(), { ...gone, clicks }] }));
    expect(at(29).disappeared).toEqual([]);
    expect(at(29).small_disappearances).toBe(1);
    expect(at(30).disappeared).toHaveLength(1);
  });

  it('se tait si un export plus récent montre encore la requête, et suit --gamme', () => {
    const later = anchorWindows(['2026-04-27']);
    const newer = make({
      source: { ...make().source, id: 'suivant' },
      windows: { current: { ...later.current, days_present: 28 } },
      query_rows: [row({ query: gone.query })],
    });
    const base = make({ query_rows: [row(), gone] });
    expect(run([base]).disappeared).toHaveLength(1);
    expect(run([base, newer]).disappeared).toEqual([]);
    expect(run(base, { gamme: 'autre' }).disappeared).toEqual([]);
  });
});

describe('une fiche par gamme, rôle d’intention et page responsable', () => {
  const q = (query: string, over: Partial<QueryRow> = {}) =>
    row({ page: CLIO_86, query: 'filtre à huile ' + query, ...over });

  it('réunit les requêtes d’une même page, chacune avec ses mesures et signaux', () => {
    const rows = [
      q('clio 3 1.5 dci', { impressions: 1000, clicks: 10 }),
      q('clio 1.5 dci', { impressions: 500, clicks: 4, position: 18 }),
    ];
    const report = run(make({ query_rows: rows }));
    expect(report.decisions).toHaveLength(1);
    const [d] = report.decisions;
    expect(d.queries).toEqual([
      'filtre à huile clio 1.5 dci',
      'filtre à huile clio 3 1.5 dci',
    ]);
    expect(
      d.needs.map((n) => [n.measures[0].impressions, n.measures[0].clicks]),
    ).toEqual([
      [1000, 10],
      [500, 4],
    ]);
    expect(d.needs[0].signals).toEqual(['RANG_4_15', 'CTR_FAIBLE']);
    expect(d.needs[1].signals).toContain('RANG_16_30');
    // 10 et 6 clics : la somme des besoins, chacun compté une fois.
    expect(d.potential.clicks).toBe(16);
    const text = renderReport(report);
    expect(text.match(/^## opp-/gm)).toHaveLength(1);
    for (const r of rows) expect(text).toContain('« ' + r.query + ' »');
  });

  it('garde les mesures de chaque formulation d’un même besoin', () => {
    const [d] = run(
      make({
        query_rows: [row(), row({ query: 'filtre a huile', clicks: 3 })],
      }),
    ).decisions;
    expect(d.needs).toHaveLength(1);
    expect(d.needs[0].formulations).toMatchObject([
      { query: 'filtre a huile', clicks: 3 },
      { query: 'filtre à huile', clicks: 10 },
    ]);
  });

  it('ne perd pas une formulation vue seulement sur un autre jeu', () => {
    const [d] = run([
      make({ query_rows: [q('206 1.9 d')] }),
      make({
        source: { ...make().source, id: '90 jours' },
        windows: { current: full('long', 90) },
        query_rows: [q('206 1.9d', { clicks: 7 })],
      }),
    ]).decisions;
    expect(d.queries).toEqual([
      'filtre à huile 206 1.9 d',
      'filtre à huile 206 1.9d',
    ]);
    expect(d.needs[0].formulations).toMatchObject([
      { clicks: 10, source: 'fixture' },
      { clicks: 7, source: '90 jours' },
    ]);
  });

  it('laisse séparés les besoins sans page établie', () => {
    const report = run(make({ query_rows: [q('1.5 dci'), q('1.2 puretech')] }));
    expect(report.decisions.map((d) => d.destination.path)).toEqual([
      null,
      null,
    ]);
    expect(new Set(report.decisions.map((d) => d.id)).size).toBe(2);
  });

  it('garde le même identifiant quand une requête s’ajoute à la page', () => {
    const one = run(make({ query_rows: [q('clio 3 1.5 dci')] }));
    const two = run(
      make({ query_rows: [q('clio 3 1.5 dci'), q('clio 1.5 dci')] }),
    );
    expect(two.decisions[0].id).toBe(one.decisions[0].id);
  });

  it('n’additionne pas les potentiels de deux fenêtres', () => {
    const old = anchorWindows(['2025-12-31']);
    const [d] = run([
      make({ query_rows: [q('clio 3 1.5 dci')] }),
      make({
        source: { ...make().source, id: 'ancien' },
        windows: { current: { ...old.current, days_present: 28 } },
        query_rows: [q('clio 1.5 dci')],
      }),
    ]).decisions;
    expect(d.needs).toHaveLength(2);
    expect(d.potential.clicks).toBe(10);
    expect(d.potential.reason).toContain('autre fenêtre');
  });

  it('une perte de la page seule ne marque aucune requête', () => {
    const [d] = run(
      make({
        query_rows: [q('clio 3 1.5 dci', { position: 2 })],
        page_rows: (['current', 'previous'] as const).map((window) => ({
          page: CLIO_86,
          window,
          impressions: 5000,
          clicks: window === 'current' ? 40 : 100,
          position: 3,
        })),
      }),
      { curves: [] },
    ).decisions;
    expect(d.signals).toEqual(['PERTE_CLICS']);
    expect(d.needs[0].signals).toEqual([]);
  });
});

describe('ordre des exports', () => {
  it('à date de fin égale, la fenêtre courte passe devant, quel que soit l’ordre', () => {
    const e = (id: string, window: 'current' | 'long', clicks: number) =>
      make({
        source: { ...make().source, id },
        windows: { current: full(window, window === 'long' ? 90 : 28) },
        query_rows: [row({ clicks })],
      });
    const list = [
      e('28 jours', 'current', 10),
      e('90 jours', 'long', 30),
      // Même fenêtre, autre marché : l’identifiant départage.
      {
        ...e('autre', 'current', 12),
        scope: { ...make().scope, country: null },
      },
      make({ source: { ...make().source, id: 'z', status: 'refusee' } }),
      make({ source: { ...make().source, id: 'a', status: 'refusee' } }),
      // Même identifiant, même extraction, valeur différente.
      e('28 jours', 'current', 11),
    ];
    const both = [list, [...list].reverse()].map((l) => {
      const report = run(l);
      return JSON.stringify(report) + renderReport(report);
    });
    expect(both[1]).toBe(both[0]);
    const [short] = run(list.slice(0, 2)).decisions;
    expect(short.needs[0].measures[0].source).toBe('28 jours');
    expect(short.needs[0].history[0].source).toBe('90 jours');
  });
});

describe('coût du calcul', () => {
  it('croît comme la taille de l’export, pas comme son carré', () => {
    const calls = (n: number) => {
      const pages = Array.from(
        { length: n },
        (_, i) =>
          'https://exemple.test/pieces/filtre-a-huile-7/renault-140/clio-iii-140004/1-5-dci-' +
          (20000 + i) +
          '.html',
      );
      const e = make({
        query_rows: pages.map((page, i) =>
          row({ page, query: 'filtre à huile clio 1.5 dci v' + i }),
        ),
        page_rows: pages.map((page) => pageRow({ page })),
      });
      const spy = jest.spyOn(String.prototype, 'replace');
      try {
        run(e);
        return spy.mock.calls.length;
      } finally {
        spy.mockRestore();
      }
    };
    expect(calls(120) / calls(60)).toBeLessThan(2.5);
  });
});

describe('petite base', () => {
  const lost = (previous: number, current: number) =>
    run(
      make({
        query_rows: [
          row({ clicks: current, position: 2 }),
          row({ window: 'previous', clicks: previous, position: 2 }),
        ],
        page_rows: [
          pageRow({ clicks: current }),
          pageRow({ window: 'previous', clicks: previous }),
        ],
      }),
      { curves: [], verify: ['filtre à huile'] },
    );

  it('sous 30 clics au départ, la baisse est écrite, sans signal ni action', () => {
    for (const [previous, current] of [
      [1, 0],
      [4, 0],
      [29, 5],
    ]) {
      const report = lost(previous, current);
      const [d] = report.decisions;
      expect(d.signals).toEqual([]);
      expect(d.action.code).toBe('AUCUNE');
      expect(d.needs[0].loss.status).toBe('petite_base');
      expect(d.page_totals.loss.status).toBe('petite_base');
      expect(renderReport(report)).toContain(
        'évolution : petite base (' + d.page_totals.loss.change_pct + ' %)',
      );
    }
  });

  it('à 30 clics, la perte garde son signal et son action', () => {
    const [d] = lost(30, 20).decisions;
    expect(d.signals).toEqual(['PERTE_CLICS']);
    expect(d.action.code).toBe('EXPLIQUER_PERTE');
  });
});

describe('perte d’une page dite une seule fois', () => {
  const lostPage = (page: string) => [
    pageRow({ page, clicks: 40 }),
    pageRow({ page, window: 'previous', clicks: 100 }),
  ];
  const needs = [
    'filtre à huile moteur',
    'filtre à huile auto',
    'filtre huile',
  ];
  const spoken = (r: ReturnType<typeof run>) =>
    r.decisions.filter((d) => d.page_totals.loss.status === 'perte').length +
    r.page_losses.length;

  it('va sur une ligne quand aucune fiche ne porte la page', () => {
    const report = run(
      make({
        query_rows: needs.map((query) => row({ page: R3, query })),
        page_rows: lostPage(R3),
      }),
    );
    expect(report.decisions.length).toBeGreaterThan(0);
    for (const d of report.decisions)
      expect(d.signals).not.toContain('PERTE_CLICS');
    expect(report.page_losses).toEqual([
      expect.objectContaining({
        page: '/blog-pieces-auto/conseils/filtre-a-huile',
        previous_clicks: 100,
        clicks: 40,
        change_pct: -60,
      }),
    ]);
    expect(spoken(report)).toBe(1);
    expect(renderReport(report).match(/-60 %/g)).toHaveLength(1);
  });

  it('une petite base est écrite une fois aussi, sans signal', () => {
    const page_rows = [
      pageRow({ page: R3, clicks: 1 }),
      pageRow({ page: R3, window: 'previous', clicks: 4 }),
      pageRow(),
    ];
    const report = run(
      make({
        query_rows: needs.map((query) => row({ page: R3, query })),
        page_rows,
      }),
    );
    expect(report.page_losses).toHaveLength(1);
    expect(report.page_losses[0]).toMatchObject({ small_base: true });
    expect(report.small_page_losses).toBe(1);
    expect(renderReport(report).match(/-75 %/g)).toHaveLength(1);
    for (const d of report.decisions)
      expect(d.signals).not.toContain('PERTE_CLICS');
  });

  it('va sur une seule fiche quand deux rôles visent la même page', () => {
    const report = run(
      make({
        query_rows: ['filtre à huile', 'prix filtre à huile'].map((query) =>
          row({ query }),
        ),
        page_rows: lostPage(R1),
      }),
    );
    expect(report.decisions).toHaveLength(2);
    expect(
      report.decisions.filter((d) => d.signals.includes('PERTE_CLICS')),
    ).toHaveLength(1);
    expect(spoken(report)).toBe(1);
    expect(renderReport(report).match(/-60 %/g)).toHaveLength(1);
  });
});

describe('page R1 vue ailleurs dans l’export', () => {
  const onAdvice = (query: string, page_rows = [pageRow()]) =>
    run(make({ query_rows: [row({ page: R3, query })], page_rows }), {
      verify: [query],
    });

  it('propose la page R1, dit qu’elle n’est pas vue sur la requête et garde la page visible', () => {
    const report = onAdvice('filtre à huile moteur');
    const [d] = report.decisions;
    expect(d.destination).toMatchObject({
      role: 'R1',
      path: '/pieces/filtre-a-huile-7.html',
    });
    expect(d.pg_id).toBe(7);
    expect(d.destination.reason).toContain('pas vue sur cette requête');
    expect(d.needs[0].visible_page).toBe(
      '/blog-pieces-auto/conseils/filtre-a-huile',
    );
    expect(renderReport(report)).toContain(
      '/blog-pieces-auto/conseils/filtre-a-huile (R3, visible)',
    );
  });

  it('compte sur la fiche les besoins où la page R1 n’est pas vue', () => {
    const [d] = run(
      make({
        query_rows: [
          row(),
          row({ page: R3, query: 'filtre à huile moteur' }),
          row({ page: R3, query: 'filtre à huile voiture' }),
        ],
        page_rows: [pageRow()],
      }),
    ).decisions;
    expect(d.needs).toHaveLength(3);
    expect(d.destination.reason).toBe(
      'gamme sans véhicule : choix en R1 ; page R1 de la gamme présente dans l’export, pas vue sur 2 besoins sur 3',
    );
  });

  it('ne prend jamais la page R1 d’une autre gamme', () => {
    const other = pageRow({
      page: 'https://exemple.test/pieces/filtre-a-air-8.html',
    });
    const [d] = onAdvice('filtre à huile moteur', [other]).decisions;
    expect(d.destination.path).toBeNull();
    expect(d.destination.reason).toContain('aucune URL R1 observée');
  });

  it('ne prend pas un nom de véhicule pour un geste', () => {
    const [d] = onAdvice('filtre à huile passat').decisions;
    expect(d.intent_role).toBe('R1');
  });

  it('laisse sur le conseil R3 une question ou un geste', () => {
    for (const query of [
      'changer filtre à huile',
      'démontage filtre à huile',
      'où se trouve le filtre à huile',
    ]) {
      const [d] = onAdvice(query).decisions;
      expect(d.intent_role).toBe('R3');
      expect(d.destination).toMatchObject({
        role: 'R3',
        path: '/blog-pieces-auto/conseils/filtre-a-huile',
      });
    }
  });
});

describe('requêtes sans rapport établi', () => {
  const report = (query: string, page = R1) =>
    run(
      make({
        query_rows: [row({ page, query })],
        page_rows: [pageRow({ page: CLIO_86 })],
      }),
    );

  it.each(['857187 euros', '2012', 'auto cash', 'concurrent-pieces.example'])(
    '« %s » est listée à part, sans signal ni potentiel',
    (query) => {
      const r = report(query);
      expect(r.decisions).toEqual([]);
      expect(r.unrelated).toEqual([
        {
          query,
          gamme: 'filtre-a-huile',
          page: '/pieces/filtre-a-huile-7.html',
          impressions: 1000,
          clicks: 10,
        },
      ]);
      expect(renderReport(r)).toContain('« ' + query + ' »');
    },
  );

  it.each([
    '7701476589',
    '7701 476 589',
    'purflux ls946',
    '857187',
    'valeo 857187',
    'clio 3',
    'renault 1.5 dci',
    'filtres huiles',
    'filtrre moteur',
  ])('« %s » reste une demande de la gamme', (query) => {
    const r = report(query);
    expect(r.unrelated).toEqual([]);
    expect(r.decisions).toHaveLength(1);
  });

  it('ne juge pas une requête vue sur une page sans gamme', () => {
    expect(report('auto cash', 'https://exemple.test/').unrelated).toEqual([]);
  });

  it('donne un sort à chaque requête de l’export, une seule fois', () => {
    const r = run(
      make({
        query_rows: [
          row(),
          row({ query: '2012' }),
          row({ query: 'filtre à huile rare', position: 60 }),
          row({ query: 'filtre huile ancien', window: 'previous' }),
          row({ query: 'site:exemple.test filtre' }),
        ],
      }),
      { curves: [] },
    );
    const fate = Object.fromEntries(r.queries.map((q) => [q.query, q.state]));
    expect(r.queries).toHaveLength(5);
    expect(fate).toEqual({
      'filtre à huile': 'fiche',
      '2012': 'sans_rapport',
      'filtre à huile rare': 'sans_signal',
      'filtre huile ancien': 'hors_fenetre',
      'site:exemple.test filtre': 'operateur',
    });
    expect(r.queries.find((q) => q.state === 'fiche')?.card).toBe(
      r.decisions[0].id,
    );
  });

  it('garde la trace d’une intention vue sur deux gammes et sur une page sans gamme', () => {
    const { queries } = run(
      make({
        query_rows: [
          row({ query: 'filtre' }),
          row({ query: 'filtre', page: '/pieces/filtre-a-air-8.html' }),
          row({ query: 'filtré', page: '/blog-pieces-auto/auto' }),
        ],
      }),
    );
    expect(queries).toContainEqual({
      query: 'filtré',
      gamme: null,
      state: 'page_sans_gamme',
      card: null,
    });
  });
});

describe('CLI hors ligne', () => {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'lens-'));
  const file = path.join(dir, 'export.json');
  beforeAll(() => fs.writeFileSync(file, JSON.stringify(make())));
  afterAll(() => fs.rmSync(dir, { recursive: true }));

  it('lit l’historique des liens et garde un total ambigu hors de la preuve', () => {
    const csv = path.join(dir, 'links.csv'),
      history = path.join(dir, 'history.json'),
      out = path.join(dir, 'links');
    const context = path.join(dir, 'context.json');
    fs.writeFileSync(csv, 'Target page,Incoming links\n' + R1 + ',0');
    fs.writeFileSync(
      context,
      JSON.stringify({
        catalogue: [
          {
            pg_id: 7,
            rank: 1,
            slug: 'filtre-a-huile',
            family: 'Filtres',
            ads: [],
          },
        ],
      }),
    );
    for (const d of ['2026-03-01', '2026-03-01', '2026-04-01'])
      importLinks([
        '--export',
        csv,
        '--date',
        d,
        '--propriete',
        new URL(R1).hostname,
        '--historique',
        history,
      ]);
    const args = ['--export', file, '--contexte', context, '--sortie', out];
    main([...args, '--liens', history]);
    const report = JSON.parse(
      fs.readFileSync(path.join(out, 'decisions.json'), 'utf8'),
    );
    expect(report.dossiers[0].liens).toMatchObject([
      { kind: 'pages_cibles', date: '2026-03-01', target: R1 },
      { kind: 'pages_cibles', date: '2026-04-01', target: R1 },
    ]);
    expect(JSON.stringify(report.dossiers[0].liens)).not.toContain('"liens":0');
  });
  it('rend les mêmes octets quand les --export changent d’ordre', () => {
    const long = path.join(dir, 'long.json');
    fs.writeFileSync(
      long,
      JSON.stringify(
        make({
          source: { ...make().source, id: 'fixture 90 jours' },
          windows: { current: full('long', 90) },
          query_rows: [row({ clicks: 30 })],
        }),
      ),
    );
    const bytes = [
      [file, long],
      [long, file],
    ].map((files, i) => {
      const out = path.join(dir, 'ordre-' + i);
      main([...files.flatMap((f) => ['--export', f]), '--sortie', out]);
      return ['decisions.json', 'decisions.md']
        .map((f) => fs.readFileSync(path.join(out, f), 'utf8'))
        .join();
    });
    expect(bytes[1]).toBe(bytes[0]);
  });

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

describe('rapprochement hors ligne', () => {
  it('ne compare pas des appareils différents', () => {
    const r = run(
      make({
        query_rows: [
          row(),
          row({ window: 'previous', device: 'desktop', clicks: 90 }),
        ],
      }),
    );
    expect(r.decisions[0].needs[0].loss.status).toBe('indisponible');
  });
  it('conserve le rang, un dossier, le renvoi vidéo et les liens documentés', () => {
    const catalogue = [
      { pg_id: 8, rank: 1, family: 'A', slug: 'filtre-a-air', ads: [] },
      { pg_id: 7, rank: 2, family: 'B', slug: 'filtre-a-huile', ads: [] },
    ];
    const r = run(
      make({ query_rows: [row({ query: 'comment changer filtre à huile' })] }),
      {
        catalogue: catalogue.slice().reverse(),
        backlinks: [{ target: R1, reference: 'export A', date: '2026-02-01' }],
      },
    );
    expect(r.dossiers.map((x) => x.pg_id)).toEqual([8, 7]);
    expect(r.dossiers[1].video).toContain('08-medias.md');
    expect(r.dossiers[1].liens.length).toBe(1);
    expect(() =>
      run(make(), { catalogue: [...catalogue, ...catalogue] }),
    ).toThrow();
  });
});

it('ne déduit aucun rang absent et sépare les blocs', () => {
  const base = {
    query: 'filtre à huile',
    date: '2026-02-01',
    reference: 'capture test',
    market: 'FR',
    device: 'mobile' as const,
  };
  const results = Array.from({ length: 10 }, (_, i) => ({
    rank: i + 1,
    kind: 'organic' as const,
    url: 'https://example.org/' + i,
    pageType: 'guide',
    intent: 'conseil',
  }));
  const r = run(make(), {
    serp: [
      { ...base, results },
      {
        ...base,
        results: [...results.slice(0, 6), { ...results[7], kind: 'video' }],
      },
      base,
    ],
  });
  expect(r.concurrence.map((s) => [s.coverage, s.organic.length])).toEqual([
    ['complet', 10],
    ['partiel', 6],
    ['indisponible', 0],
  ]);
});

describe('Massdoc · reprise locale du 10', () => {
  const type = (id: string, power: string) => ({
    type_id: id,
    type_id_i: id,
    type_display: '1',
    type_marque_id: '140',
    type_modele_id: '140004',
    modele_id: '140004',
    modele_marque_id: '140',
    modele_display: '1',
    modele_name: 'Clio III',
    marque_display: '1',
    marque_name: 'Renault',
    type_name: '1.5 dCi',
    type_power_ps: power,
    type_fuel: 'Diesel',
  });
  const types = [type('19052', '86'), type('19055', '64'), type('100', '86')];
  const fixture = (query = 'filtre à huile clio 3') => {
    const r = run(
      make({
        query_rows: [
          row({ page: CLIO_86, query, impressions: 999 }),
          row({ page: CLIO + '1-5-dci-19055.html', query, impressions: 1 }),
          row({ page: R1, query: 'filtre à huile' }),
        ],
      }),
      {
        catalogue: [
          {
            pg_id: 7,
            rank: 1,
            slug: 'filtre-a-huile',
            family: 'Filtres',
            ads: [],
          },
        ],
      },
    );
    const card = r.decisions.find((d) => d.action.owner === '10') as Fiche10;
    return { r, card };
  };
  it('aucun vote par impressions, un seul renvoi R1, aucun remplacement de destination', () => {
    const { r, card } = fixture();
    const before = JSON.stringify(r);
    expect(reprise10(r, types, [], [])).toEqual([card.id]);
    const b = card.controle10!.besoins[0];
    expect(b.suite).toBe('CHOIX_VEHICULE');
    expect(b.selecteur).toBe(pageEntity(R1).path);
    expect(b.observations.map((p) => p.vehicle?.typesAffichables)).toEqual([
      3, 3,
    ]);
    expect(card.destination.path).toBeNull();
    expect(reprise10(r, types, [], [])).toEqual([]);
    delete card.controle10;
    expect(JSON.stringify(r)).toEqual(before);
  });
  it('une sœur évolue, seul son modèle est rouvert', () => {
    const { r, card } = fixture();
    reprise10(r, types, [], []);
    const more = [
      ...types,
      { ...type('99', '86'), type_modele_id: '9', modele_id: '9' },
    ];
    expect(reprise10(r, more, [], [])).toEqual([]);
    expect(reprise10(r, [...more, type('98', '90')], [], [])).toEqual([
      card.id,
    ]);
    expect(
      card.controle10!.besoins[0].observations[0].vehicle?.typesAffichables,
    ).toBe(4);
  });
  it.each([
    { modele_display: '2' },
    { marque_display: '0' },
    { type_display: '2' },
    { modele_marque_id: '22' },
    { type_modele_id: '12' },
  ])('suspend une identité invalide %j', (change) => {
    const { r, card } = fixture();
    reprise10(r, [{ ...types[0], ...change }, types[1]], [], []);
    expect(card.controle10!.besoins[0].suite).toBe('VERIFIER_IDENTITE');
  });
  it('distingue absence de preuve, témoin et absence de lien', () => {
    const { r, card } = fixture();
    const links = [{ rtp_type_id: '19052', rtp_pg_id: '7', n_liens: '15' }];
    reprise10(r, types, [], links);
    const evidence = () =>
      card
        .controle10!.besoins[0].observations.map((o) => o.vehicle?.liens)
        .sort();
    expect(evidence()).toEqual(['NON_DOCUMENTE', 'TEMOIN_GAMME']);
    reprise10(r, types, [{ type_id_i: '19055' }], links);
    expect(evidence()).toEqual(['AUCUNE_RELATION_DIRECTE', 'TEMOIN_GAMME']);
    expect(() => reprise10(r, types, [{ type_id_i: '19052' }], links)).toThrow(
      /incohérent/,
    );
  });
  it('rejette le doublon, conserve une identité absente et refuse la double attribution', () => {
    const { r, card } = fixture();
    expect(() => reprise10(r, [types[0], types[0]], [], [])).toThrow(/double/);
    reprise10(r, [types[1]], [], []);
    expect(
      card.controle10!.besoins[0].observations.some(
        (o) => o.error === 'TYPE_ABSENT',
      ),
    ).toBe(true);
    r.dossiers[0].cards.push(card.id);
    expect(() => reprise10(r, types, [], [])).toThrow(/double/);
  });
  it('ne confond ni CV fiscaux ni génération avec la puissance', () => {
    for (const [value, power] of [
      ['86 cv', null],
      ['86ch', '86'],
      ['86 chevaux', '86'],
    ] as const) {
      const { r, card } = fixture('filtre à huile clio 3 ' + value);
      reprise10(r, types, [], []);
      expect(card.controle10!.besoins[0].criteria.power).toBe(power);
      expect(card.destination.path).toBeNull();
    }
  });
  it('relit sa propre sortie et refuse un lien ou un dossier à la place', () => {
    const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'reprise10-'));
    try {
      const put = (name: string, text: string) => {
        fs.writeFileSync(path.join(tmp, name), text);
        return path.join(tmp, name);
      };
      const keys = Object.keys(types[0]);
      const rows = [
        keys,
        ...types.map((t) => keys.map((k) => String(t[k as keyof typeof t]))),
      ];
      const { r } = fixture('filtre à huile clio 3 86 ch');
      const out = path.join(tmp, 'sortie');
      const args = [
        ...['--reprise', put('r.json', JSON.stringify(r))],
        ...['--massdoc', put('t.csv', rows.map((c) => c.join(';')).join('\n'))],
        ...['--sans-liens', put('s.csv', 'type_id_i\n')],
        ...['--temoins', put('l.csv', 'type_id_i\n')],
        ...['--sortie', out],
      ];
      expect(JSON.parse(main(args)).ecritures).toBe(2);
      expect(JSON.parse(main(args)).ecritures).toBe(0);
      const target = path.join(out, 'decisions.md');
      const copy = path.join(tmp, 'copie.md');
      fs.renameSync(target, copy);
      // Même contenu derrière le lien : seul le type du fichier motive le refus.
      fs.symlinkSync(copy, target);
      expect(() => main(args)).toThrow(/Sortie différente/);
      fs.unlinkSync(target);
      fs.mkdirSync(target);
      expect(() => main(args)).toThrow(/Sortie différente/);
    } finally {
      fs.rmSync(tmp, { recursive: true, force: true });
    }
  });
  it('refuse les modes mélangés et les lectures réseau', () => {
    expect(() => main(['--massdoc', 'x', '--export', 'x'])).toThrow(/ensemble/);
    expect(() =>
      main([
        '--reprise',
        'https://example.test',
        '--massdoc',
        't',
        '--temoins',
        'l',
        '--sans-liens',
        's',
        '--sortie',
        'r',
      ]),
    ).toThrow(/réseau/);
  });
});
