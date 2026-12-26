/**
 * CommandCenterActionsService — live engine honesty + mode gating.
 *
 * The pure rule functions are covered by command-center-action-rules.test.ts.
 * This proves the END-TO-END guarantee that the unit tests cannot: when the GSC
 * RPC and the pricing queries FAIL, the orchestrator must surface honest
 * `certification` actions (sourceUnavailable), NEVER a business/risk insight on a
 * broken source — and that non-`full` modes expose nothing. supabase-js resolves
 * `{ error }` (it does not throw), so the mock returns errors, not rejections.
 */
import { CommandCenterActionsService } from '../../src/modules/admin/services/command-center-actions.service';
import { TrackingIntegrityService } from '../../src/modules/analytics/tracking-integrity/tracking-integrity.service';
import type { TrackingIntegrityVerdictV1 } from '../../src/modules/analytics/tracking-integrity/tracking-integrity-verdict.schema';

const mockConfigService = {
  get: jest.fn().mockImplementation((key: string) => {
    const map: Record<string, string> = {
      SUPABASE_URL: 'https://test.supabase.co',
      SUPABASE_SERVICE_ROLE_KEY: 'test-service-role-key-placeholder',
    };
    return map[key] ?? 'mock-value';
  }),
  getOrThrow: jest.fn().mockReturnValue('mock-value'),
};

/** A supabase whose every read resolves an error (broken source). */
function brokenSupabase() {
  const err = { data: null, count: null, error: { message: 'boom' } };
  const chain: Record<string, unknown> = {};
  for (const m of [
    'from',
    'select',
    'eq',
    'gt',
    'or',
    'limit',
    'order',
    'gte',
    'lte',
    'lt',
    'in',
    'not',
    'range',
  ]) {
    chain[m] = jest.fn().mockReturnValue(chain);
  }
  // thenable → `await chain...` resolves the error result at the end of the chain
  chain.then = (resolve: (v: typeof err) => unknown) => resolve(err);
  chain.rpc = jest
    .fn()
    .mockResolvedValue({ data: null, error: { message: 'boom' } });
  return chain;
}

function withSupabase<T extends object>(target: T, supabase: unknown): T {
  Object.defineProperty(target, 'supabase', {
    get: () => supabase,
    configurable: true,
  });
  return target;
}

/**
 * By default the REAL tracking-integrity producer reads the same mocked supabase,
 * so a broken source is proven end-to-end; a test may inject a stub producer.
 */
function makeService(
  supabase: ReturnType<typeof brokenSupabase>,
  trackingIntegrity?: Pick<TrackingIntegrityService, 'evaluate'>,
) {
  const producer =
    trackingIntegrity ??
    withSupabase(
      new (TrackingIntegrityService as unknown as new (
        c: unknown,
      ) => TrackingIntegrityService)(mockConfigService),
      supabase,
    );
  return withSupabase(
    new (CommandCenterActionsService as unknown as new (
      c: unknown,
      t: unknown,
    ) => CommandCenterActionsService)(mockConfigService, producer),
    supabase,
  );
}

describe('CommandCenterActionsService — honest by construction', () => {
  it('broken sources → ONLY certification actions, never business/risk', async () => {
    const service = makeService(brokenSupabase());
    const queue = await service.computeActionQueue([], [], 'full');

    // Every produced action is a certification (the broken-source honesty path)
    expect(queue.length).toBeGreaterThanOrEqual(2);
    expect(queue.every((a) => a.action_type === 'certification')).toBe(true);
    expect(queue.some((a) => a.action_type === 'business')).toBe(false);
    expect(queue.some((a) => a.action_type === 'risk')).toBe(false);

    const seo = queue.find((a) => a.id === 'unavailable:seo');
    const pricing = queue.find((a) => a.id === 'unavailable:pricing');
    expect(seo?.action_type).toBe('certification');
    expect(pricing?.action_type).toBe('certification');
    // honest LOW confidence (UNKNOWN), not fake-green
    expect(seo?.data_confidence).toBe(25);
    expect(pricing?.data_confidence).toBe(25);
    // Data → Sales verdict: unreadable source → UNKNOWN → certification, never CERTIFIED
    const tracking = queue.find((a) => a.id === 'data:tracking-integrity');
    expect(tracking?.action_type).toBe('certification');
    expect(tracking?.data_confidence).toBe(25);
    expect(tracking?.reason).toMatch(/Lecture impossible/);
  });

  it('certification dept + broken sources still yields zero business/risk actions', async () => {
    const service = makeService(brokenSupabase());
    const depts = [
      {
        id: 'sales',
        label: 'Ventes',
        certification: 'PARTIAL',
        kpi_primary: 'k',
      },
    ];
    const queue = await service.computeActionQueue(depts as never, [], 'full');
    expect(queue.some((a) => a.id === 'repair:sales')).toBe(true);
    expect(queue.some((a) => a.action_type === 'business')).toBe(false);
    expect(queue.some((a) => a.action_type === 'risk')).toBe(false);
  });

  it('non-full modes expose nothing (no queries, empty queue)', async () => {
    const supabase = brokenSupabase();
    const service = makeService(supabase);
    expect(await service.computeActionQueue([], [], 'light')).toEqual([]);
    expect(await service.computeActionQueue([], [], 'disabled')).toEqual([]);
    expect(supabase.rpc).not.toHaveBeenCalled();
    expect(supabase.from).not.toHaveBeenCalled();
  });
});

describe('CommandCenterActionsService — tracking-integrity-verdict.v1 (Data → Ventes)', () => {
  const window = {
    from: '2026-09-04T12:00:00.000Z',
    to: '2026-10-04T12:00:00.000Z',
    days: 30,
  };
  const stub = (verdict: unknown) => ({
    evaluate: jest.fn().mockResolvedValue(verdict),
  });

  it('NOT_CERTIFIED → repair action carrying the failed checks', async () => {
    const verdict: TrackingIntegrityVerdictV1 = {
      contract: 'tracking-integrity-verdict.v1',
      producer: 'data',
      consumer: 'sales',
      status: 'NOT_CERTIFIED',
      window,
      checks: [
        {
          id: 'order_event_key',
          status: 'FAIL',
          observed: 0,
          expected: 2,
          detail: 'clé',
          samples: ['evt-1'],
        },
        {
          id: 'order_event_coverage',
          status: 'FAIL',
          observed: 0,
          expected: 2,
          detail: 'couverture',
          samples: ['ORD-1'],
        },
      ],
      reason: null,
    };
    const queue = await makeService(
      brokenSupabase(),
      stub(verdict),
    ).computeActionQueue([], [], 'full');
    const action = queue.find((a) => a.id === 'data:tracking-integrity');
    expect(action?.action_type).toBe('repair');
    expect(action?.data_confidence).toBe(90);
    expect(action?.evidence).toContain('order_event_key : 0/2');
  });

  it('a verdict that breaks its contract → unavailable:data, never interpreted', async () => {
    // CERTIFIED without any check: forbidden by the contract
    const forged = {
      contract: 'tracking-integrity-verdict.v1',
      producer: 'data',
      consumer: 'sales',
      status: 'CERTIFIED',
      window,
      checks: [],
      reason: null,
    };
    const queue = await makeService(
      brokenSupabase(),
      stub(forged),
    ).computeActionQueue([], [], 'full');
    expect(queue.find((a) => a.id === 'data:tracking-integrity')).toBe(
      undefined,
    );
    const unavailable = queue.find((a) => a.id === 'unavailable:data');
    expect(unavailable?.action_type).toBe('certification');
    expect(unavailable?.data_confidence).toBe(25);
  });

  it('a producer that throws → unavailable:data', async () => {
    const queue = await makeService(brokenSupabase(), {
      evaluate: jest.fn().mockRejectedValue(new Error('down')),
    }).computeActionQueue([], [], 'full');
    expect(queue.some((a) => a.id === 'unavailable:data')).toBe(true);
  });

  it('non-full modes never ask the producer', async () => {
    const producer = stub(null);
    const service = makeService(brokenSupabase(), producer);
    expect(await service.computeActionQueue([], [], 'light')).toEqual([]);
    expect(producer.evaluate).not.toHaveBeenCalled();
  });
});

/**
 * A supabase whose table reads succeed (empty pricing) and whose rpc() is
 * driven per-function — isolates the SEO v2/v1 path.
 */
function seoSupabase(
  rpcImpl: (name: string) => { data: unknown; error: unknown },
) {
  const ok = { data: [], count: 0, error: null };
  const chain: Record<string, unknown> = {};
  for (const m of [
    'from',
    'select',
    'eq',
    'gt',
    'or',
    'limit',
    'order',
    'gte',
    'lte',
    'lt',
    'in',
  ]) {
    chain[m] = jest.fn().mockReturnValue(chain);
  }
  chain.then = (resolve: (v: typeof ok) => unknown) => resolve(ok);
  chain.rpc = jest
    .fn()
    .mockImplementation((name: string) => Promise.resolve(rpcImpl(name)));
  return chain as ReturnType<typeof brokenSupabase>;
}

describe('PR4: rpc_seo_low_ctr_v4 envelope + explicit v3 → v2 → v1 fallback', () => {
  const gscRow = {
    page: '/pieces/filtre-a-air-8/x-1/y-2/z-3.html',
    impressions: 200,
    clicks: 0,
    avg_position: 4.2,
  };
  const daysAgo = (n: number) =>
    new Date(Date.now() - n * 86_400_000).toISOString().slice(0, 10);
  /** Enveloppe v4 certifiable (grain fidèle, jours complets, couverture ok). */
  const v4Envelope = (
    lastDate: string,
    over: Record<string, unknown> = {},
  ) => ({
    rows: [gscRow],
    total_qualifying: 147,
    data_from: '2026-06-01',
    data_to: lastDate,
    last_data_date: lastDate,
    grain: 'page_totals',
    days_expected: 90,
    days_present: 90,
    days_confirmed: 90,
    missing_dates: [],
    unconfirmed_dates: [],
    retrieval_status: 'complete',
    retrieval_gap_dates: [],
    gsc_aggregation: {
      page_vs_property_clicks_ratio: 1,
      page_vs_property_impressions_ratio: 1.04,
      blocking: false,
    },
    coverage_status: 'ok',
    ...over,
  });

  it('v4 envelope (grain fidèle, jours complets, couverture ok, frais) → CERTIFIED 90, cap + jours dans la raison', async () => {
    // last ingested date 2 days ago → within the 7-day freshness SLA
    const freshDate = daysAgo(2);
    const supabase = seoSupabase((name) =>
      name === 'rpc_seo_low_ctr_v4'
        ? { data: v4Envelope(freshDate), error: null }
        : { data: null, error: { message: `unexpected call to ${name}` } },
    );
    const service = makeService(supabase);
    const queue = await service.computeActionQueue([], [], 'full');
    const product = queue.find((a) => a.id === 'seo:opportunity:product');
    expect(product).toBeDefined();
    expect(product!.action_type).toBe('business');
    expect(product!.data_confidence).toBe(90);
    expect(product!.title).toMatch(/top 1/); // 147 qualifying > 1 shown → cap disclosed
    expect(product!.reason).toMatch(/147 pages qualifiantes/);
    expect(product!.reason).toMatch(
      new RegExp(`2026-06-01 au ${freshDate} \\(90/90 jours confirmés\\)`),
    );
    expect(product!.reason).not.toMatch(/non exhaustif/);
    // v4 est seule à recevoir le plancher de jours attendus (défaut documenté : la
    // config de test renvoie 'mock-value' → invalide → défaut appliqué et loggué).
    // Aucun ratio d'agrégation n'est passé : il ne décide pas du statut.
    expect(supabase.rpc).toHaveBeenCalledTimes(1);
    expect(supabase.rpc).toHaveBeenCalledWith('rpc_seo_low_ctr_v4', {
      p_window_days: 120,
      p_min_impressions: 50,
      p_max_ctr: 0,
      p_limit: 50,
      p_expected_from: '2026-06-01',
    });
  });

  it('v4 avec jours manquants (incomplete_days) → PARTIAL 55, N/M jours et totaux non exhaustifs dits', async () => {
    const freshDate = daysAgo(2);
    const supabase = seoSupabase((name) =>
      name === 'rpc_seo_low_ctr_v4'
        ? {
            data: v4Envelope(freshDate, {
              total_qualifying: 1,
              days_expected: 28,
              days_present: 15,
              days_confirmed: 15,
              coverage_status: 'incomplete_days',
            }),
            error: null,
          }
        : { data: null, error: { message: `unexpected call to ${name}` } },
    );
    const service = makeService(supabase);
    const queue = await service.computeActionQueue([], [], 'full');
    const product = queue.find((a) => a.id === 'seo:opportunity:product');
    expect(product!.data_confidence).toBe(55);
    expect(product!.reason).toMatch(/\(15\/28 jours confirmés\)/);
    expect(product!.reason).toMatch(/jours GSC manquants/);
    expect(product!.reason).toMatch(/Liste non exhaustive/);
    expect(product!.reason).not.toMatch(/Liste complète/);
  });

  it('v4 : tous les jours présents mais 2 non confirmés (ancien ingesteur / réécriture interrompue) → PARTIAL 55, N/M jours confirmés', async () => {
    const freshDate = daysAgo(2);
    const supabase = seoSupabase((name) =>
      name === 'rpc_seo_low_ctr_v4'
        ? {
            data: v4Envelope(freshDate, {
              total_qualifying: 1,
              days_expected: 28,
              days_present: 28,
              days_confirmed: 26,
              unconfirmed_dates: ['2026-09-01', '2026-09-02'],
              coverage_status: 'incomplete_days',
            }),
            error: null,
          }
        : { data: null, error: { message: `unexpected call to ${name}` } },
    );
    const queue = await makeService(supabase).computeActionQueue(
      [],
      [],
      'full',
    );
    const product = queue.find((a) => a.id === 'seo:opportunity:product');
    expect(product!.data_confidence).toBe(55);
    expect(product!.reason).toMatch(/\(26\/28 jours confirmés\)/);
    expect(product!.reason).not.toMatch(/28\/28/);
    expect(product!.reason).toMatch(/non confirmés/);
    expect(product!.reason).not.toMatch(/Liste complète/);
  });

  it('v4 annonçant un autre grain que page_totals → fidélité inconnue, PARTIAL 55', async () => {
    const freshDate = daysAgo(2);
    const supabase = seoSupabase((name) =>
      name === 'rpc_seo_low_ctr_v4'
        ? { data: v4Envelope(freshDate, { grain: 'pages' }), error: null }
        : { data: null, error: { message: `unexpected call to ${name}` } },
    );
    const service = makeService(supabase);
    const queue = await service.computeActionQueue([], [], 'full');
    const product = queue.find((a) => a.id === 'seo:opportunity:product');
    expect(product!.data_confidence).toBe(55);
    expect(product!.reason).toMatch(/fidélité du grain pages inconnue/);
  });

  it('v4 : grain page non récupéré sur un jour commité (coverage_gap) → PARTIAL 55, dit comme tel', async () => {
    const freshDate = daysAgo(2);
    const supabase = seoSupabase((name) =>
      name === 'rpc_seo_low_ctr_v4'
        ? {
            data: v4Envelope(freshDate, {
              retrieval_status: 'gap',
              retrieval_gap_dates: ['2026-08-20'],
              coverage_status: 'coverage_gap',
            }),
            error: null,
          }
        : { data: null, error: { message: `unexpected call to ${name}` } },
    );
    const queue = await makeService(supabase).computeActionQueue(
      [],
      [],
      'full',
    );
    const product = queue.find((a) => a.id === 'seo:opportunity:product');
    expect(product!.data_confidence).toBe(55);
    expect(product!.reason).toMatch(/grain page non récupéré/);
  });

  it('v4 sans impression commitée (insufficient_data) ou sans statut publié → jamais CERTIFIED', async () => {
    const freshDate = daysAgo(2);
    for (const over of [
      { coverage_status: 'insufficient_data' },
      { coverage_status: undefined },
      { coverage_status: null },
    ]) {
      const supabase = seoSupabase((name) =>
        name === 'rpc_seo_low_ctr_v4'
          ? { data: v4Envelope(freshDate, over), error: null }
          : { data: null, error: { message: `unexpected call to ${name}` } },
      );
      const queue = await makeService(supabase).computeActionQueue(
        [],
        [],
        'full',
      );
      const product = queue.find((a) => a.id === 'seo:opportunity:product');
      expect(product!.data_confidence).toBe(55);
    }
  });

  it('v4 : un écart d’agrégation GSC fort (ratios ≪ 1) ne décide pas du statut — jours commités et grain récupéré → CERTIFIED', async () => {
    const freshDate = daysAgo(2);
    const supabase = seoSupabase((name) =>
      name === 'rpc_seo_low_ctr_v4'
        ? {
            data: v4Envelope(freshDate, {
              gsc_aggregation: {
                page_vs_property_clicks_ratio: 0.5,
                page_vs_property_impressions_ratio: 0.6,
                blocking: false,
              },
            }),
            error: null,
          }
        : { data: null, error: { message: `unexpected call to ${name}` } },
    );
    const queue = await makeService(supabase).computeActionQueue(
      [],
      [],
      'full',
    );
    const product = queue.find((a) => a.id === 'seo:opportunity:product');
    expect(product!.data_confidence).toBe(90);
  });

  it('repli v3 annonçant grain page_totals et coverage ok : reste lossy → PARTIAL 55 (un repli ne se présente pas comme certifié)', async () => {
    const freshDate = daysAgo(2);
    const supabase = seoSupabase((name) =>
      name === 'rpc_seo_low_ctr_v3'
        ? {
            data: {
              rows: [gscRow],
              total_qualifying: 1,
              data_from: '2026-06-01',
              data_to: freshDate,
              last_data_date: freshDate,
              grain: 'page_totals',
              days_expected: 90,
              days_present: 90,
              days_confirmed: 90,
              coverage_status: 'ok',
            },
            error: null,
          }
        : {
            data: null,
            error: { message: `function ${name} does not exist` },
          },
    );
    const queue = await makeService(supabase).computeActionQueue(
      [],
      [],
      'full',
    );
    const product = queue.find((a) => a.id === 'seo:opportunity:product');
    expect(product!.data_confidence).toBe(55);
    expect(product!.reason).toMatch(/grain pages non exhaustif/);
  });

  it('v4 absente → repli v3 EXPLICITE (sans les params v4) : grain lossy → PARTIAL 55 même frais et couvert', async () => {
    const freshDate = daysAgo(2);
    const supabase = seoSupabase((name) =>
      name === 'rpc_seo_low_ctr_v3'
        ? {
            data: {
              rows: [gscRow],
              total_qualifying: 1,
              data_from: '2026-06-01',
              data_to: freshDate,
              last_data_date: freshDate,
              coverage_status: 'ok',
            },
            error: null,
          }
        : {
            data: null,
            error: { message: `function ${name} does not exist` },
          },
    );
    const service = makeService(supabase);
    const queue = await service.computeActionQueue([], [], 'full');
    const product = queue.find((a) => a.id === 'seo:opportunity:product');
    expect(product!.action_type).toBe('business');
    expect(product!.data_confidence).toBe(55);
    expect(product!.reason).toMatch(/grain pages non exhaustif/);
    expect(product!.reason).toMatch(/Liste non exhaustive/);
    expect(supabase.rpc).toHaveBeenNthCalledWith(2, 'rpc_seo_low_ctr_v3', {
      p_window_days: 120,
      p_min_impressions: 50,
      p_max_ctr: 0,
      p_limit: 50,
    });
  });

  it('v2 envelope (v4/v3 absentes) → meta wired mais grain requêtes lossy : fresh = PARTIAL 55, cap + real coverage in reason', async () => {
    // Changement délibéré (2026-09-11) : ce cas valait CERTIFIED 90 alors que le grain
    // sommé restitue ~7 % des clics (mesure API) — le 90 ne vaut plus que pour v4.
    const freshDate = daysAgo(2);
    const supabase = seoSupabase((name) =>
      name === 'rpc_seo_low_ctr_v2'
        ? {
            data: {
              rows: [gscRow],
              total_qualifying: 147,
              data_from: '2026-04-01',
              data_to: freshDate,
              last_data_date: freshDate,
            },
            error: null,
          }
        : { data: null, error: { message: `unexpected call to ${name}` } },
    );
    const service = makeService(supabase);
    const queue = await service.computeActionQueue([], [], 'full');
    const product = queue.find((a) => a.id === 'seo:opportunity:product');
    expect(product).toBeDefined();
    expect(product!.action_type).toBe('business');
    expect(product!.data_confidence).toBe(55);
    expect(product!.title).toMatch(/top 1/); // 147 qualifying > 1 shown → cap disclosed
    expect(product!.reason).toMatch(/147 pages qualifiantes/);
    expect(product!.reason).toMatch(new RegExp(`2026-04-01 au ${freshDate}`));
    expect(product!.reason).toMatch(/grain pages non exhaustif/);
  });

  it('v2 stale ingestion → business action survives at PARTIAL (55), staleness said out loud', async () => {
    const staleDate = daysAgo(20);
    const supabase = seoSupabase((name) =>
      name === 'rpc_seo_low_ctr_v2'
        ? {
            data: {
              rows: [gscRow],
              total_qualifying: 1,
              data_from: '2026-04-01',
              data_to: staleDate,
              last_data_date: staleDate,
            },
            error: null,
          }
        : { data: null, error: { message: `unexpected call to ${name}` } },
    );
    const service = makeService(supabase);
    const queue = await service.computeActionQueue([], [], 'full');
    const product = queue.find((a) => a.id === 'seo:opportunity:product');
    expect(product).toBeDefined();
    expect(product!.data_confidence).toBe(55);
    expect(product!.reason).toMatch(/fraîcheur GSC dégradée/i);
  });

  it('v2 unavailable → EXPLICIT v1 fallback: confidence degraded to 55, unknown coverage said out loud', async () => {
    const supabase = seoSupabase((name) =>
      name === 'rpc_seo_low_ctr_v1'
        ? { data: [gscRow], error: null }
        : {
            data: null,
            error: { message: 'function rpc_seo_low_ctr_v2 does not exist' },
          },
    );
    const service = makeService(supabase);
    const queue = await service.computeActionQueue([], [], 'full');
    const product = queue.find((a) => a.id === 'seo:opportunity:product');
    expect(product).toBeDefined();
    expect(product!.action_type).toBe('business'); // 55 ≥ floor 40 — survives flagged « prudence »
    expect(product!.data_confidence).toBe(55);
    expect(product!.reason).toMatch(/total qualifiant inconnu/i);
    expect(product!.reason).toMatch(
      /Couverture réelle des données GSC inconnue/,
    );
  });

  it('v2 returns a v1-style ARRAY (invalid envelope) → explicit v1 fallback at PARTIAL', async () => {
    const supabase = seoSupabase((name) =>
      name === 'rpc_seo_low_ctr_v2'
        ? { data: [gscRow], error: null } // array, no .rows envelope
        : name === 'rpc_seo_low_ctr_v1'
          ? { data: [gscRow], error: null }
          : { data: null, error: { message: `unexpected call to ${name}` } },
    );
    const service = makeService(supabase);
    const queue = await service.computeActionQueue([], [], 'full');
    const product = queue.find((a) => a.id === 'seo:opportunity:product');
    expect(product).toBeDefined();
    expect(product!.data_confidence).toBe(55); // meta unknown → PARTIAL, no fake 90
    expect(product!.reason).toMatch(/total qualifiant inconnu/i);
  });

  it('freshness boundary is calendar-day based: 7 days ago = fresh (90), 8 days ago = stale (55)', async () => {
    // Enveloppe v4 certifiable par ailleurs : seule la fraîcheur fait basculer.
    for (const [lag, expected] of [
      [7, 90],
      [8, 55],
    ] as const) {
      const d = daysAgo(lag);
      const supabase = seoSupabase((name) =>
        name === 'rpc_seo_low_ctr_v4'
          ? { data: v4Envelope(d, { total_qualifying: 1 }), error: null }
          : { data: null, error: { message: `unexpected call to ${name}` } },
      );
      const service = makeService(supabase);
      const queue = await service.computeActionQueue([], [], 'full');
      const product = queue.find((a) => a.id === 'seo:opportunity:product');
      expect(product!.data_confidence).toBe(expected);
    }
  });

  it('v4, v3, v2 AND v1 broken → honest sourceUnavailable certification, never business', async () => {
    const supabase = seoSupabase(() => ({
      data: null,
      error: { message: 'boom' },
    }));
    const service = makeService(supabase);
    const queue = await service.computeActionQueue([], [], 'full');
    expect(queue.find((a) => a.id === 'unavailable:seo')).toBeDefined();
    expect(queue.some((a) => a.id.startsWith('seo:opportunity:'))).toBe(false);
  });
});

describe('CommandCenterActionsService — fraîcheur des collectes Search Console / GA4 (mandat AT)', () => {
  const DAY = 86_400_000;
  /** Date YYYY-MM-DD d'il y a n jours (UTC), relative à l'horloge du test. */
  const day = (n: number) =>
    new Date(Date.now() - n * DAY).toISOString().slice(0, 10);

  interface Ga4Row {
    date: string;
    sessions: number;
    /** Absent : ligne déjà réputée « organic search ». Présent : filtre de la requête appliqué. */
    channel?: string;
  }

  /**
   * Supabase simulé par table : property_total renvoie les jours confirmés
   * fournis (le filtre commit_version est vérifié), __seo_ga4_daily le dernier
   * jour puis, pour la lecture paginée, les lignes organiques des dates demandées.
   */
  function collectionsSupabase({
    gsc,
    ga4Last,
    organic,
    failOn,
  }: {
    gsc: Array<{ date: string; clicks: number }>;
    ga4Last: string | null;
    organic: Ga4Row[];
    failOn?: string;
  }) {
    const ranges: Array<[number, number]> = [];
    const notCalls: unknown[][] = [];
    const channels: unknown[] = [];
    const from = jest.fn((table: string) => {
      const q: Record<string, unknown[]> = {};
      const chain: Record<string, unknown> = {};
      for (const m of [
        'select',
        'eq',
        'in',
        'not',
        'order',
        'limit',
        'range',
        'gt',
        'or',
        'gte',
        'lte',
        'lt',
      ]) {
        chain[m] = (...args: unknown[]) => {
          q[m] = args;
          if (m === 'range') ranges.push(args as [number, number]);
          if (m === 'not') notCalls.push(args);
          if (m === 'eq' && args[0] === 'channel') channels.push(args[1]);
          return chain;
        };
      }
      chain.then = (resolve: (v: unknown) => unknown) => {
        if (failOn === table)
          return resolve({ data: null, count: null, error: { message: 'x' } });
        if (table === '__seo_gsc_daily_property_total')
          return resolve({ data: gsc, error: null });
        if (table === '__seo_ga4_daily' && q.range) {
          const [lo, hi] = q.range as [number, number];
          const dates = (q.in?.[1] ?? []) as string[];
          const channel = q.eq?.[0] === 'channel' ? q.eq[1] : undefined;
          const rows = organic.filter(
            (r) =>
              dates.includes(r.date) &&
              (r.channel === undefined || r.channel === channel),
          );
          return resolve({
            data: rows.slice(lo, hi + 1),
            count: rows.length,
            error: null,
          });
        }
        if (table === '__seo_ga4_daily')
          return resolve({
            data: ga4Last ? [{ date: ga4Last }] : [],
            error: null,
          });
        return resolve({ data: null, count: null, error: { message: 'x' } });
      };
      return chain;
    });
    return {
      supabase: {
        from,
        rpc: jest
          .fn()
          .mockResolvedValue({ data: null, error: { message: 'boom' } }),
      },
      ranges,
      notCalls,
      channels,
    };
  }

  const gscDays = (from: number, to: number, clicks: number) =>
    Array.from({ length: to - from + 1 }, (_, i) => ({
      date: day(from + i),
      clicks,
    }));
  const organicDays = (from: number, to: number, perPage: number[]) =>
    Array.from({ length: to - from + 1 }, (_, i) =>
      perPage.map((sessions) => ({ date: day(from + i), sessions })),
    ).flat();

  async function collectionActions(
    fake: ReturnType<typeof collectionsSupabase>,
  ) {
    const service = makeService(fake.supabase as never, {
      evaluate: jest.fn().mockRejectedValue(new Error('hors sujet')),
    });
    const queue = await service.computeActionQueue([], [], 'full');
    return queue.filter((a) => a.id.startsWith('data:collection'));
  }

  it('sources fraîches et écart dans le seuil : aucune action', async () => {
    const fake = collectionsSupabase({
      gsc: gscDays(3, 16, 50),
      ga4Last: day(3),
      organic: organicDays(3, 9, [27, 28]),
    });
    expect(await collectionActions(fake)).toEqual([]);
    // jours Search Console confirmés seulement, canal organique seulement
    expect(fake.notCalls).toEqual([['commit_version', 'is', null]]);
    expect(fake.channels).toEqual(['organic search']);
  });

  it('canal GA4 absent ou autre canal : hors recoupement, seules les sessions « organic search » comptent', async () => {
    const perChannel = (channel: string, sessions: number) =>
      organicDays(3, 9, [sessions]).map((r) => ({ ...r, channel }));
    const fake = collectionsSupabase({
      gsc: gscDays(3, 16, 50),
      ga4Last: day(3),
      organic: [
        ...perChannel('organic search', 55),
        ...perChannel('(not set)', 900),
        ...perChannel('organic', 900),
        ...perChannel('organic social', 400),
        ...perChannel('direct', 2000),
      ],
    });
    // 55 sessions pour 50 clics par jour : 10 %, sous le seuil. Une absence
    // comptée comme organique donnerait un écart de plus de 1 000 %.
    expect(await collectionActions(fake)).toEqual([]);
    expect(fake.channels).toEqual(['organic search']);
  });

  it('Search Console à 4 j de retard : réparation Data, fraîcheur des deux sources en preuve', async () => {
    const fake = collectionsSupabase({
      gsc: gscDays(5, 18, 50),
      ga4Last: day(3),
      organic: organicDays(5, 11, [27, 28]),
    });
    const actions = await collectionActions(fake);
    expect(actions.map((a) => a.id)).toEqual(['data:collection-freshness:gsc']);
    expect(actions[0]).toMatchObject({
      department: 'data',
      source: 'data',
      action_type: 'repair',
      owner_go_required: false,
    });
    expect(actions[0].evidence[0]).toBe(
      `Search Console : dernier jour ${day(5)}, retard 4 j (alerte au-delà de 3 j)`,
    );
    expect(actions[0].evidence[1]).toMatch(/^GA4 : dernier jour .*retard 2 j/);
  });

  it('GA4 sans aucune ligne : certification (fraîcheur inconnue), pas de recoupement', async () => {
    const actions = await collectionActions(
      collectionsSupabase({
        gsc: gscDays(3, 16, 50),
        ga4Last: null,
        organic: [],
      }),
    );
    expect(actions.map((a) => [a.id, a.action_type])).toEqual([
      ['data:collection-freshness:ga4', 'certification'],
    ]);
    expect(actions[0].evidence[2]).toBe(
      'Recoupement GA4 / Search Console : aucun jour commun',
    );
  });

  it('écart GA4 / Search Console au-delà de 20 % : signalé en certification, lecture GA4 paginée', async () => {
    // 7 jours × 180 pages = 1260 lignes : deux pages de lecture
    const perPage = Array.from({ length: 180 }, (_, i) => (i < 80 ? 1 : 0));
    const fake = collectionsSupabase({
      gsc: gscDays(3, 16, 50),
      ga4Last: day(3),
      organic: organicDays(3, 9, perPage),
    });
    const actions = await collectionActions(fake);
    expect(fake.ranges).toEqual([
      [0, 999],
      [1000, 1999],
    ]);
    expect(actions.map((a) => a.id)).toEqual([
      'data:collection-crosscheck:ga4-gsc',
    ]);
    expect(actions[0]).toMatchObject({
      action_type: 'certification',
      title: 'Écart GA4 / Search Console de 60 % (seuil 20 %)',
    });
    expect(actions[0].evidence[2]).toBe(
      `Recoupement ${day(9)} → ${day(3)} (7 j) : GA4 560 sessions « organic search » / Search Console 350 clics — écart 60 % (seuil 20 %)`,
    );
  });

  it('lecture en échec : certification « non vérifiable », jamais « à jour »', async () => {
    const actions = await collectionActions(
      collectionsSupabase({
        gsc: [],
        ga4Last: null,
        organic: [],
        failOn: '__seo_gsc_daily_property_total',
      }),
    );
    expect(actions.map((a) => [a.id, a.action_type])).toEqual([
      ['data:collection-freshness', 'certification'],
    ]);
  });
});
