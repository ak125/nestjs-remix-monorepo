/**
 * Mesures de département lues en base (mandat LA) : fournisseurs (12), logistique
 * (15), finance (17), prix (16), stratégie (03), juridique (18).
 *
 * Deux garanties :
 *   1. une lecture en erreur, tronquée ou sans date lisible donne « pas de mesure »
 *      (valeur null, UNKNOWN, non certifiée), jamais un zéro ;
 *   2. seules des colonnes d'identifiant, de statut et de date sont lues : aucun
 *      montant, aucune donnée de client.
 * Toutes les données sont des doublures ; aucune valeur ne vient de la base.
 */
import { TABLES } from '@repo/database-types';
import {
  trackingWindow,
  unknownVerdict,
} from '../../src/modules/analytics/tracking-integrity/tracking-integrity.service';
import { CommandCenterKpiService } from '../../src/modules/admin/services/command-center-kpi.service';
import {
  ORDER_ID_FORMAT,
  ageInDays,
  countLinesWithoutSupplier,
  countUnshipped,
  latestInstant,
  parseInstant,
  supplierRecorded,
  toBillingIntegrityKpi,
  toDelaysAndReturnsKpi,
  toGammeScoreAgeKpi,
  toLastPriceBatchAgeKpi,
  toLegalPagesLastChangeKpi,
  toPaidLinesWithoutSupplierKpi,
  toPaidOrdersUnshippedKpi,
  unshippedNote,
} from '../../src/modules/admin/services/command-center-action-rules/department-kpi.rules';
import type { LiveKpiMeasure } from '../../src/modules/admin/services/command-center-action-rules/live-kpi';
import { fournisseurPose } from '../../src/modules/orders/services/order-line-supplier.service';

const NOW = new Date('2026-12-22T12:00:00.000Z');
const SINCE = '2026-11-22T12:00:00.000Z';
const NO_MEASURE = { value: null, status: 'UNKNOWN', certified: false };

describe('parseInstant / ageInDays / latestInstant', () => {
  it('lit un ISO-8601, le rendu Postgres et une date sans fuseau (UTC)', () => {
    const expected = Date.UTC(2026, 11, 10, 9, 30, 0);
    expect(parseInstant('2026-12-10T09:30:00.000Z')).toBe(expected);
    expect(parseInstant('2026-12-10 09:30:00+00')).toBe(expected);
    expect(parseInstant('2026-12-10T10:30:00+01:00')).toBe(expected);
    expect(parseInstant('2026-12-10 09:30:00')).toBe(expected);
    expect(parseInstant('2026-12-10 09:30:00.123456+00')).toBe(expected + 123);
    expect(parseInstant('2026-12-10')).toBe(Date.UTC(2026, 11, 10));
  });

  it('valeur vide, absente ou hors format → null, jamais une date inventée', () => {
    for (const v of [null, undefined, '', '   ', '0', 'hier', 20261210, {}])
      expect(parseInstant(v)).toBeNull();
    expect(parseInstant('2026-13-45 99:99:99')).toBeNull();
  });

  it('âge en jours entiers ; une date future vaut 0', () => {
    expect(ageInDays(Date.UTC(2026, 11, 10, 12), NOW)).toBe(12);
    expect(ageInDays(Date.UTC(2026, 11, 10, 13), NOW)).toBe(11);
    expect(ageInDays(Date.UTC(2026, 11, 23), NOW)).toBe(0);
  });

  it('plus récente date lisible ; aucune date lisible → null', () => {
    expect(
      latestInstant(['2026-06-11T08:00:00+00:00', null, '2026-06-01', 'x']),
    ).toBe(Date.UTC(2026, 5, 11, 8));
    expect(latestInstant([])).toBeNull();
    expect(latestInstant([null, ''])).toBeNull();
  });
});

describe('fournisseur enregistré sur une ligne', () => {
  it('même règle que fournisseurPose (order-line-supplier.service.ts)', () => {
    for (const v of [null, undefined, '', '  ', '0', ' 0 ', '12', ' 7 ', 'ABC'])
      expect(supplierRecorded(v)).toBe(fournisseurPose(v));
  });

  it('compte les lignes sans fournisseur', () => {
    expect(
      countLinesWithoutSupplier([
        { orl_spl_id: '12' },
        { orl_spl_id: null },
        { orl_spl_id: '0' },
        { orl_spl_id: ' ' },
      ]),
    ).toEqual({ lines: 4, withoutSupplier: 3 });
  });
});

describe('règles des mesures', () => {
  it('format des identifiants de commande admis dans un filtre', () => {
    expect(ORDER_ID_FORMAT.test('ORD-1766400000-123')).toBe(true);
    expect(ORDER_ID_FORMAT.test('12345')).toBe(true);
    expect(ORDER_ID_FORMAT.test('a"b')).toBe(false);
    expect(ORDER_ID_FORMAT.test('a,b')).toBe(false);
    expect(ORDER_ID_FORMAT.test('')).toBe(false);
  });

  it('commandes non expédiées : compte, plus ancienne date de paiement, dates illisibles', () => {
    const counts = countUnshipped([
      { ord_date_pay: '2026-12-10T12:00:00.000Z', ord_date_ship: null },
      { ord_date_pay: '2026-12-01T12:00:00.000Z', ord_date_ship: '   ' },
      { ord_date_pay: '2026-11-25T12:00:00.000Z', ord_date_ship: '2026-11-26' },
      { ord_date_pay: null, ord_date_ship: null },
    ]);
    expect(counts).toEqual({
      orders: 4,
      unshipped: 3,
      oldestPaidAt: Date.UTC(2026, 11, 1, 12),
      undated: 1,
    });
    expect(toPaidOrdersUnshippedKpi(counts, 30)).toMatchObject({
      id: 'paid_orders_unshipped',
      value: 3,
      unit: '/4',
      status: 'UNKNOWN',
      certified: true,
    });
    // Une date de paiement illisible : l'âge porte sur les autres, non certifié.
    expect(toDelaysAndReturnsKpi(counts, NOW, 30)).toMatchObject({
      id: 'delays_and_returns',
      value: 21,
      unit: ' j',
      status: 'UNKNOWN',
      certified: false,
    });
    expect(unshippedNote(counts)).toContain('1 commande');
  });

  it('aucune commande en attente → âge 0 mesuré, sans constat', () => {
    const counts = countUnshipped([
      { ord_date_pay: '2026-12-10T12:00:00.000Z', ord_date_ship: '2026-12-11' },
    ]);
    expect(toDelaysAndReturnsKpi(counts, NOW, 30)).toMatchObject({
      value: 0,
      status: 'UNKNOWN',
      certified: true,
    });
    expect(toPaidOrdersUnshippedKpi(counts, 30)).toMatchObject({
      value: 0,
      unit: '/1',
    });
    expect(unshippedNote(counts)).toBeNull();
  });

  it('commandes en attente toutes sans date de paiement lisible → pas de mesure de l’âge', () => {
    const counts = countUnshipped([{ ord_date_pay: '', ord_date_ship: null }]);
    expect(toDelaysAndReturnsKpi(counts, NOW, 30)).toMatchObject(NO_MEASURE);
    expect(toPaidOrdersUnshippedKpi(counts, 30)).toMatchObject({ value: 1 });
  });

  it('lecture absente → pas de mesure, pour chaque règle', () => {
    for (const kpi of [
      toPaidLinesWithoutSupplierKpi(null, 30),
      toPaidOrdersUnshippedKpi(null, 30),
      toDelaysAndReturnsKpi(null, NOW, 30),
      toBillingIntegrityKpi(null, 30),
      toLastPriceBatchAgeKpi(null, NOW),
      toGammeScoreAgeKpi(null, NOW),
      toLegalPagesLastChangeKpi(null, NOW),
    ])
      expect(kpi).toMatchObject({ ...NO_MEASURE, source: 'db' });
  });

  it('table lue mais sans date lisible → pas de mesure, jamais 0 jour', () => {
    for (const dates of [[], [null], ['pas une date']]) {
      expect(toLastPriceBatchAgeKpi(dates, NOW)).toMatchObject(NO_MEASURE);
      expect(toGammeScoreAgeKpi(dates, NOW)).toMatchObject(NO_MEASURE);
      expect(toLegalPagesLastChangeKpi(dates, NOW)).toMatchObject(NO_MEASURE);
    }
  });

  it('mesure lue sans seuil décidé : valeur, statut UNKNOWN, lecture certifiée', () => {
    expect(
      toPaidLinesWithoutSupplierKpi({ lines: 4, withoutSupplier: 3 }, 30),
    ).toEqual({
      id: 'paid_lines_without_supplier',
      label:
        'Fournisseurs — lignes de commandes payées sans fournisseur enregistré (30 j)',
      value: 3,
      unit: '/4',
      status: 'UNKNOWN',
      source: 'db',
      certified: true,
    });
    expect(toBillingIntegrityKpi({ orders: 3, withoutInvoice: 2 }, 30)).toEqual(
      {
        id: 'billing_integrity',
        label: 'Finance — commandes payées sans facture (30 j)',
        value: 2,
        unit: '/3',
        status: 'UNKNOWN',
        source: 'db',
        certified: true,
      },
    );
    expect(
      toGammeScoreAgeKpi(['2026-06-11T08:00:00+00:00', '2026-06-01'], NOW),
    ).toMatchObject({
      id: 'gamme_score_age_days',
      value: 194,
      unit: ' j',
      status: 'UNKNOWN',
      certified: true,
    });
    expect(toLastPriceBatchAgeKpi(['2026-12-15T12:00:00Z'], NOW)).toMatchObject(
      { id: 'last_price_batch_age_days', value: 7, unit: ' j' },
    );
    expect(
      toLegalPagesLastChangeKpi(['2026-11-22T12:00:00Z', null], NOW),
    ).toMatchObject({ id: 'legal_pages_last_change_days', value: 30 });
  });
});

// ─── Lectures du service ────────────────────────────────────────────────────

type ReadResult = {
  data: unknown[] | null;
  count: number | null;
  error: { code?: string; message: string } | null;
};

interface Query {
  table: string;
  select?: string;
  eq: [string, unknown][];
  is: [string, unknown][];
  gte: [string, unknown][];
  in?: [string, string[]];
  order?: [string, unknown];
  limit?: number;
}

const ok = (data: unknown[]): ReadResult => ({
  data,
  count: data.length,
  error: null,
});
/** Réponse d'une lecture triée, `limit(1)`, sans total demandé ; aucune ligne si la table est vide. */
const latestRow = (row?: Record<string, string | null>): ReadResult => ({
  data: row ? [row] : [],
  count: null,
  error: null,
});
const DENIED: ReadResult = {
  data: null,
  count: null,
  error: { code: '42501', message: 'permission denied' },
};

/**
 * Supabase simulé, en lecture seule : une chaîne thenable par `from()`, réponse
 * choisie par table. Une table non décrite répond vide. Aucune méthode
 * d'écriture n'existe : un appel à insert/update/delete lèverait.
 */
function fakeDb(
  tables: Record<string, ReadResult | ((q: Query) => ReadResult)>,
) {
  const queries: Query[] = [];
  const from = jest.fn((table: string) => {
    const q: Query = { table, eq: [], is: [], gte: [] };
    queries.push(q);
    const chain = {
      then: (resolve: (r: ReadResult) => unknown) => {
        const t = tables[table];
        return resolve(
          t === undefined ? ok([]) : typeof t === 'function' ? t(q) : t,
        );
      },
      select: (columns: string) => ((q.select = columns), chain),
      eq: (column: string, value: unknown) => (
        q.eq.push([column, value]),
        chain
      ),
      is: (column: string, value: unknown) => (
        q.is.push([column, value]),
        chain
      ),
      gte: (column: string, value: unknown) => (
        q.gte.push([column, value]),
        chain
      ),
      lt: () => chain,
      in: (column: string, values: string[]) => (
        (q.in = [column, values]),
        chain
      ),
      order: (column: string, options: unknown) => (
        (q.order = [column, options]),
        chain
      ),
      limit: (n: number) => ((q.limit = n), chain),
    };
    return chain;
  });
  return {
    from,
    queries,
    of: (t: string) => queries.filter((q) => q.table === t),
  };
}

function makeService(supabase: ReturnType<typeof fakeDb>) {
  const config = {
    get: (key: string) =>
      key === 'SUPABASE_URL' ? 'https://test.supabase.co' : 'placeholder',
    getOrThrow: () => 'placeholder',
  };
  const tracking = {
    evaluate: jest.fn(async (at: Date) =>
      unknownVerdict(trackingWindow(at), 'aucune donnée'),
    ),
  };
  const service = new (CommandCenterKpiService as unknown as new (
    c: unknown,
    t: unknown,
  ) => CommandCenterKpiService)(config, tracking);
  Object.defineProperty(service, 'supabase', {
    get: () => supabase,
    configurable: true,
  });
  jest
    .spyOn(
      (service as unknown as { logger: { warn: () => void } }).logger,
      'warn',
    )
    .mockImplementation();
  return service;
}

function byId(measures: LiveKpiMeasure[], id: string) {
  const found = measures.find((m) => m.kpi.id === id);
  if (!found) throw new Error(`KPI ${id} absent`);
  return found;
}

const order = (o: Record<string, unknown>) => ({
  ord_id: null,
  ord_ords_id: '1',
  ord_is_pay: '0',
  ord_date_pay: null,
  payment_confirmed: false,
  ord_cancel_date: null,
  ord_date_ship: null,
  ...o,
});

/** A1 payée non expédiée ; A2 payée expédiée ; A3 payée sans date de paiement ; A4 impayée ; A5 annulée après paiement. */
const ORDERS = [
  order({
    ord_id: 'A1',
    ord_is_pay: '1',
    ord_date_pay: '2026-12-10T12:00:00.000Z',
  }),
  order({
    ord_id: 'A2',
    ord_is_pay: '1',
    ord_date_pay: '2026-12-18 09:00:00+00',
    ord_date_ship: '2026-12-19T10:00:00.000Z',
  }),
  order({ ord_id: 'A3', ord_is_pay: '1' }),
  order({ ord_id: 'A4' }),
  order({
    ord_id: 'A5',
    ord_ords_id: '6',
    ord_is_pay: '1',
    ord_date_pay: '2026-12-01T12:00:00.000Z',
  }),
];

const NOMINAL = {
  [TABLES.xtr_order]: ok(ORDERS),
  [TABLES.xtr_order_line]: ok([
    { orl_spl_id: '12' },
    { orl_spl_id: null },
    { orl_spl_id: '0' },
    { orl_spl_id: ' ' },
  ]),
  [TABLES.xtr_invoice]: ok([{ inv_ord_id: 'A2' }]),
  // Tri fait en base : la source ne rend que la ligne la plus récente, sans total.
  price_import_batches: latestRow({
    completed_at: '2026-12-15T12:00:00+00:00',
    started_at: '2026-12-15T11:00:00+00:00',
  }),
  __quality_gamme_scores: latestRow({
    computed_at: '2026-06-11T08:00:00+00:00',
  }),
  ___legal_pages: latestRow({ updated_at: '2026-11-22T12:00:00+00:00' }),
};

const NEW_IDS = [
  'paid_lines_without_supplier',
  'paid_orders_unshipped',
  'delays_and_returns',
  'billing_integrity',
  'last_price_batch_age_days',
  'gamme_score_age_days',
  'legal_pages_last_change_days',
];

describe('CommandCenterKpiService — mesures de département', () => {
  it('ajoute les sept mesures après les quatre KPI existants, dans un ordre stable', async () => {
    const measures = await makeService(fakeDb(NOMINAL)).computeLiveKpis(
      'full',
      NOW,
    );
    expect(measures.map((m) => m.kpi.id)).toEqual([
      'payments_kept',
      'metric_reliability',
      'pages_generating_atc',
      'diagnostic_to_product',
      ...NEW_IDS,
    ]);
  });

  it('mode autre que full → aucune lecture', async () => {
    const supabase = fakeDb(NOMINAL);
    expect(await makeService(supabase).computeLiveKpis('light', NOW)).toEqual(
      [],
    );
    expect(supabase.from).not.toHaveBeenCalled();
  });

  it('lectures complètes → valeurs, sans seuil, plus bas = mieux, sans comparaison', async () => {
    const measures = await makeService(fakeDb(NOMINAL)).computeLiveKpis(
      'full',
      NOW,
    );
    expect(byId(measures, 'paid_lines_without_supplier').kpi).toMatchObject({
      value: 3,
      unit: '/4',
      status: 'UNKNOWN',
      certified: true,
    });
    expect(byId(measures, 'paid_orders_unshipped').kpi).toMatchObject({
      value: 2,
      unit: '/3',
    });
    // A1 payée le 10 : 12 jours ; A3 sans date de paiement : non certifié + constat.
    const age = byId(measures, 'delays_and_returns');
    expect(age.kpi).toMatchObject({ value: 12, unit: ' j', certified: false });
    expect(age.observed_cause).toContain('sans date de paiement lisible');
    expect(byId(measures, 'billing_integrity').kpi).toMatchObject({
      value: 2,
      unit: '/3',
    });
    expect(byId(measures, 'last_price_batch_age_days').kpi.value).toBe(7);
    expect(byId(measures, 'gamme_score_age_days').kpi.value).toBe(194);
    expect(byId(measures, 'legal_pages_last_change_days').kpi.value).toBe(30);
    for (const id of NEW_IDS) {
      const m = byId(measures, id);
      expect(m).toMatchObject({ better: 'lower', previous_value: null });
      expect(m.kpi.status).toBe('UNKNOWN');
      expect(m).not.toHaveProperty('read_failure');
      expect(m).not.toHaveProperty('sample_size');
    }
  });

  it('fenêtre : 30 jours pour les mesures sur commandes, aucune pour les âges', async () => {
    const measures = await makeService(fakeDb(NOMINAL)).computeLiveKpis(
      'full',
      NOW,
    );
    for (const id of NEW_IDS.slice(0, 4))
      expect(byId(measures, id).window_days).toBe(30);
    for (const id of NEW_IDS.slice(4))
      expect(byId(measures, id).window_days).toBe(0);
  });

  it('ne lit que des identifiants, des statuts et des dates', async () => {
    const supabase = fakeDb(NOMINAL);
    await makeService(supabase).computeLiveKpis('full', NOW);
    const [, , paid] = supabase.of(TABLES.xtr_order);
    expect(supabase.of(TABLES.xtr_order)).toHaveLength(3);
    expect(paid).toMatchObject({
      select:
        'ord_id, ord_ords_id, ord_is_pay, ord_date_pay, payment_confirmed, ord_cancel_date, ord_date_ship',
      gte: [['ord_date', SINCE]],
      limit: 1000,
    });
    expect(supabase.of(TABLES.xtr_order_line)).toEqual([
      expect.objectContaining({
        select: 'orl_spl_id',
        in: ['orl_ord_id', ['A1', 'A2', 'A3']],
        limit: 1000,
      }),
    ]);
    expect(supabase.of(TABLES.xtr_invoice)).toEqual([
      expect.objectContaining({
        select: 'inv_ord_id',
        in: ['inv_ord_id', ['A1', 'A2', 'A3']],
      }),
    ]);
    const latest = { ascending: false, nullsFirst: false };
    expect(supabase.of('price_import_batches')).toEqual([
      expect.objectContaining({
        select: 'completed_at, started_at',
        is: [['operation', null]],
        eq: [['status', 'COMMITTED']],
        order: ['started_at', latest],
        limit: 1,
      }),
    ]);
    expect(supabase.of('__quality_gamme_scores')).toEqual([
      expect.objectContaining({
        select: 'computed_at',
        order: ['computed_at', latest],
        limit: 1,
      }),
    ]);
    expect(supabase.of('___legal_pages')).toEqual([
      expect.objectContaining({
        select: 'updated_at',
        order: ['updated_at', latest],
        limit: 1,
      }),
    ]);
  });

  it('lecture des commandes refusée → 12, 15 et 17 sans mesure ; les âges restent lus', async () => {
    const supabase = fakeDb({ ...NOMINAL, [TABLES.xtr_order]: DENIED });
    const measures = await makeService(supabase).computeLiveKpis('full', NOW);
    for (const id of NEW_IDS.slice(0, 4)) {
      expect(byId(measures, id).kpi).toMatchObject(NO_MEASURE);
      expect(byId(measures, id).read_failure).toBe('access_denied');
    }
    expect(supabase.of(TABLES.xtr_order_line)).toHaveLength(0);
    expect(supabase.of(TABLES.xtr_invoice)).toHaveLength(0);
    expect(byId(measures, 'last_price_batch_age_days').kpi.value).toBe(7);
    expect(byId(measures, 'payments_kept').kpi).toMatchObject(NO_MEASURE);
  });

  it('lignes tronquées (count > lignes reçues) → 12 sans mesure, 17 reste mesurée', async () => {
    const measures = await makeService(
      fakeDb({
        ...NOMINAL,
        [TABLES.xtr_order_line]: {
          data: [{ orl_spl_id: null }],
          count: 2,
          error: null,
        },
      }),
    ).computeLiveKpis('full', NOW);
    const lines = byId(measures, 'paid_lines_without_supplier');
    expect(lines.kpi).toMatchObject(NO_MEASURE);
    expect(lines.read_failure).toBe('incomplete');
    expect(byId(measures, 'billing_integrity').kpi.value).toBe(2);
  });

  it('factures illisibles → 17 sans mesure, jamais « aucune facture »', async () => {
    const measures = await makeService(
      fakeDb({ ...NOMINAL, [TABLES.xtr_invoice]: DENIED }),
    ).computeLiveKpis('full', NOW);
    expect(byId(measures, 'billing_integrity').kpi).toMatchObject(NO_MEASURE);
    expect(byId(measures, 'billing_integrity').read_failure).toBe(
      'access_denied',
    );
    expect(byId(measures, 'paid_lines_without_supplier').kpi.value).toBe(3);
  });

  it('identifiant de commande hors format → 12 et 17 sans mesure, rien dans le filtre', async () => {
    const supabase = fakeDb({
      ...NOMINAL,
      [TABLES.xtr_order]: ok([
        ...ORDERS,
        order({
          ord_id: 'x","y',
          ord_is_pay: '1',
          ord_date_pay: '2026-12-20T12:00:00.000Z',
        }),
      ]),
    });
    const measures = await makeService(supabase).computeLiveKpis('full', NOW);
    for (const id of ['paid_lines_without_supplier', 'billing_integrity']) {
      expect(byId(measures, id).kpi).toMatchObject(NO_MEASURE);
      expect(byId(measures, id).read_failure).toBe('completeness_unverified');
    }
    expect(supabase.of(TABLES.xtr_order_line)).toHaveLength(0);
    expect(supabase.of(TABLES.xtr_invoice)).toHaveLength(0);
    // La logistique ne filtre pas par identifiant : elle reste mesurée.
    expect(byId(measures, 'paid_orders_unshipped').kpi.value).toBe(3);
  });

  it('aucune commande payée dans la fenêtre → zéro lu, sans lecture des lignes ni des factures', async () => {
    const supabase = fakeDb({
      ...NOMINAL,
      [TABLES.xtr_order]: ok([order({ ord_id: 'A4' })]),
    });
    const measures = await makeService(supabase).computeLiveKpis('full', NOW);
    expect(byId(measures, 'paid_lines_without_supplier').kpi).toMatchObject({
      value: 0,
      unit: '/0',
      certified: true,
    });
    expect(byId(measures, 'billing_integrity').kpi).toMatchObject({
      value: 0,
      unit: '/0',
    });
    expect(byId(measures, 'delays_and_returns').kpi).toMatchObject({
      value: 0,
      certified: true,
    });
    expect(supabase.of(TABLES.xtr_order_line)).toHaveLength(0);
    expect(supabase.of(TABLES.xtr_invoice)).toHaveLength(0);
  });

  it('plus de 100 commandes payées → lectures par lots de 100', async () => {
    const many = Array.from({ length: 150 }, (_, i) =>
      order({
        ord_id: `B${i}`,
        ord_is_pay: '1',
        ord_date_pay: '2026-12-20T12:00:00.000Z',
      }),
    );
    const supabase = fakeDb({
      ...NOMINAL,
      [TABLES.xtr_order]: ok(many),
      [TABLES.xtr_order_line]: (q) =>
        ok((q.in?.[1] ?? []).map(() => ({ orl_spl_id: '3' }))),
      [TABLES.xtr_invoice]: (q) =>
        ok((q.in?.[1] ?? []).slice(0, 10).map((id) => ({ inv_ord_id: id }))),
    });
    const measures = await makeService(supabase).computeLiveKpis('full', NOW);
    expect(
      supabase.of(TABLES.xtr_order_line).map((q) => q.in?.[1].length),
    ).toEqual([100, 50]);
    expect(
      supabase.of(TABLES.xtr_invoice).map((q) => q.in?.[1].length),
    ).toEqual([100, 50]);
    expect(byId(measures, 'paid_lines_without_supplier').kpi).toMatchObject({
      value: 0,
      unit: '/150',
    });
    expect(byId(measures, 'billing_integrity').kpi).toMatchObject({
      value: 130,
      unit: '/150',
    });
  });

  it('table des lots, des scores ou des pages légales vide ou refusée → pas de mesure', async () => {
    const measures = await makeService(
      fakeDb({
        ...NOMINAL,
        price_import_batches: latestRow(),
        __quality_gamme_scores: DENIED,
        ___legal_pages: latestRow({ updated_at: null }),
      }),
    ).computeLiveKpis('full', NOW);
    expect(byId(measures, 'last_price_batch_age_days').kpi).toMatchObject(
      NO_MEASURE,
    );
    expect(byId(measures, 'last_price_batch_age_days')).not.toHaveProperty(
      'read_failure',
    );
    expect(byId(measures, 'gamme_score_age_days').kpi).toMatchObject(
      NO_MEASURE,
    );
    expect(byId(measures, 'gamme_score_age_days').read_failure).toBe(
      'access_denied',
    );
    expect(byId(measures, 'legal_pages_last_change_days').kpi).toMatchObject(
      NO_MEASURE,
    );
  });

  it('lot de prix validé sans date de fin → date de début', async () => {
    const measures = await makeService(
      fakeDb({
        ...NOMINAL,
        price_import_batches: latestRow({
          completed_at: null,
          started_at: '2026-12-01T12:00:00+00:00',
        }),
      }),
    ).computeLiveKpis('full', NOW);
    expect(byId(measures, 'last_price_batch_age_days').kpi.value).toBe(21);
  });

  it('une lecture rejetée (exception) n’efface pas les autres mesures', async () => {
    const supabase = fakeDb({
      ...NOMINAL,
      ___legal_pages: () => {
        throw new Error('réseau');
      },
    });
    const measures = await makeService(supabase).computeLiveKpis('full', NOW);
    expect(byId(measures, 'legal_pages_last_change_days').kpi).toMatchObject(
      NO_MEASURE,
    );
    expect(byId(measures, 'legal_pages_last_change_days').read_failure).toBe(
      'read_failed',
    );
    expect(byId(measures, 'gamme_score_age_days').kpi.value).toBe(194);
  });
});
