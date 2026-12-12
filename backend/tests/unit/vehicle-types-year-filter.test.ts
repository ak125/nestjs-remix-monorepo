/**
 * Motorisations proposées pour une année (complément n° 18 au mandat DS, point 4).
 *
 * Invariants couverts :
 *   - bornes comprises, borne absente = période ouverte ;
 *   - filtre AVANT pagination : aucune motorisation valide perdue après la 50e ;
 *   - sans année : même appel et même réponse qu'avant (voir aussi
 *     vehicle-api-definer-reads.test.ts, non modifié) ;
 *   - une entrée de cache par année, jamais celle d'avant le filtre ;
 *   - même règle que la liste des modèles.
 *
 * Données : types de la Clio III (modèle 140004) relevés par l'API DEV le
 * 12 déc. 2026. Aucune base : `supabase.rpc` est un double.
 */
import { VehicleModelsService } from '../../src/modules/vehicles/services/data/vehicle-models.service';
import { VehicleTypesService } from '../../src/modules/vehicles/services/data/vehicle-types.service';
import { isProducedInYear } from '../../src/modules/vehicles/utils/production-period';

type Row = {
  type_id: string;
  type_name: string;
  type_modele_id?: string;
  type_year_from: string | null;
  type_year_to: string | null;
};
type Step = [string, ...unknown[]];

const row = (
  type_id: number,
  type_name: string,
  from: number | null,
  to: number | null,
): Row => ({
  type_id: String(type_id),
  type_name,
  type_modele_id: '140004',
  type_year_from: from === null ? null : String(from),
  type_year_to: to === null ? null : String(to),
});

const CLIO_III: Row[] = [
  row(19045, '1.2 16V', 2005, 2014),
  row(19047, '1.2 16V', 2005, 2014),
  row(27329, '1.2 16V', 2006, 2010),
  row(23045, '1.2 16V (Phase 1)', 2007, 2014),
  row(11056, '1.2 16V (Phase 2)', 2010, 2014),
  row(19050, '1.4 16V', 2005, 2012),
  row(34746, '1.5 dCi', 2010, 2014),
  row(19051, '1.5 dCi', 2005, 2012),
  row(19052, '1.5 dCi', 2005, 2012),
  row(19053, '1.5 dCi', 2005, 2014),
  row(26627, '1.5 dCi', 2005, 2012),
  row(34744, '1.5 dCi', 2010, 2014),
  row(19048, '1.6 16V', 2005, 2007),
  row(19049, '1.6 16V', 2005, 2014),
  row(31207, '1.6 16V GT', 2009, 2014),
  row(22674, '2.0 16V', 2006, 2014),
  row(19355, '2.0 16V Sport (Phase 1)', 2006, 2012),
  row(31527, '2.0 16V Sport (Phase 2)', 2008, 2014),
];

/** Double : applique `range` comme PostgREST, pour prouver l'ordre filtre/coupe. */
function make<T>(proto: T, byRpc: Record<string, unknown[]>) {
  const chains: Step[][] = [];
  const keys: string[] = [];
  const rpc = jest.fn((name: string) => {
    const chain: Step[] = [];
    chains.push(chain);
    let rows = byRpc[name] ?? [];
    const builder: Record<string, unknown> = {
      then: (ok: (r: unknown) => unknown, ko: (e: unknown) => unknown) =>
        Promise.resolve({ data: rows, error: null, count: null }).then(ok, ko),
    };
    for (const m of ['select', 'eq', 'or', 'ilike', 'limit', 'order']) {
      builder[m] = (...a: unknown[]) => {
        chain.push([m, ...a]);
        return builder;
      };
    }
    builder.in = (column: string, ids: unknown[]) => {
      chain.push(['in', column, ids]);
      rows = rows.filter((r) =>
        ids.includes((r as Record<string, unknown>)[column]),
      );
      return builder;
    };
    builder.range = (from: number, to: number) => {
      chain.push(['range', from, to]);
      rows = rows.slice(from, to + 1);
      return builder;
    };
    return builder;
  });
  const svc = Object.create(proto as object) as Record<string, unknown>;
  svc.logger = {
    error: jest.fn(),
    warn: jest.fn(),
    log: jest.fn(),
    debug: jest.fn(),
  };
  svc.supabase = { rpc };
  svc.rpcGate = {
    evaluate: () => ({ decision: 'ALLOW', reason: 'TEST' }),
    log: jest.fn(),
  };
  svc.cacheService = {
    getOrSet: (_t: unknown, key: string, fn: () => Promise<unknown>) => {
      keys.push(key);
      return fn();
    },
  };
  svc.enrichmentService = { enrichVehicles: async (v: unknown[]) => v };
  return { svc: svc as unknown as T, chains, keys };
}

const types = (rows: Row[]) =>
  make(VehicleTypesService.prototype, { get_vehicle_api_model_types: rows });
const ids = (res: { data: unknown[] }) =>
  res.data.map((t) => Number((t as Row).type_id));

describe('isProducedInYear', () => {
  it.each([
    ['2005', '2007', 2004, false],
    ['2005', '2007', 2005, true],
    ['2005', '2007', 2007, true],
    ['2005', '2007', 2008, false],
    ['2016', null, 2015, false],
    ['2016', null, 2026, true],
    ['2016', '', 2026, true],
    [null, '1998', 1990, true],
    [null, '1998', 1999, false],
    [undefined, undefined, 2010, true],
    ['inconnu', 'inconnu', 2010, true],
  ])('%s → %s, année %i : %s', (from, to, year, expected) => {
    expect(
      isProducedInYear({ type_year_from: from, type_year_to: to }, year),
    ).toBe(expected);
  });
});

describe('getTypesByModel avec une année', () => {
  it('Clio III 2010 : 17 motorisations, sans le 19048 arrêté en 2007', async () => {
    const res = await types(CLIO_III).svc.getTypesByModel(140004, {
      year: 2010,
    });
    expect(ids(res)).toHaveLength(17);
    expect(ids(res)).not.toContain(19048);
    expect(ids(res)).toEqual(
      expect.arrayContaining([26627, 19051, 34744, 19052, 34746, 19053]),
    );
    expect(res.total).toBe(17);
  });

  it.each([
    [2004, false],
    [2005, true],
    [2006, true],
    [2007, true],
    [2008, false],
  ])('19048 (2005-2007) en %i : %s', async (year, present) => {
    const res = await types(CLIO_III).svc.getTypesByModel(140004, { year });
    expect(ids(res).includes(19048)).toBe(present);
  });

  it('filtre avant de paginer : les valides après la 50e ligne sont rendus', async () => {
    const rows = Array.from({ length: 59 }, (_, i) =>
      i < 45
        ? row(i + 1, 'ancien', 1990, 1999)
        : row(i + 1, 'neuf', 2010, null),
    );
    const { svc, chains } = types(rows);
    const all = await svc.getTypesByModel(1, { year: 2012 });
    expect(ids(all)).toEqual([
      46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59,
    ]);
    const p0 = await svc.getTypesByModel(1, { year: 2012, limit: 10 });
    const p1 = await svc.getTypesByModel(1, { year: 2012, limit: 10, page: 1 });
    const p2 = await svc.getTypesByModel(1, { year: 2012, limit: 10, page: 2 });
    expect([...ids(p0), ...ids(p1)]).toEqual(ids(all));
    expect(p1).toMatchObject({ total: 14, page: 1, limit: 10 });
    expect(p2).toMatchObject({ success: true, data: [], total: 14 });
    expect(chains[0]).toEqual([
      ['select', '*'],
      ['order', 'type_name'],
      ['order', 'type_id'],
    ]);
  });

  it('année sans production : liste vide, pas une erreur', async () => {
    const res = await types(CLIO_III).svc.getTypesByModel(140004, {
      year: 1980,
    });
    expect(res).toMatchObject({ success: true, data: [], total: 0 });
  });

  it('sans année : 18 motorisations, découpe laissée à la base', async () => {
    const { svc, chains } = types(CLIO_III);
    const res = await svc.getTypesByModel(140004, { limit: 100 });
    expect(ids(res)).toHaveLength(18);
    expect(chains[0]).toEqual([
      ['select', '*'],
      ['limit', 100],
      ['range', 0, 99],
      ['order', 'type_name'],
    ]);
  });

  it('cache : une clé par année, distincte des entrées d’avant le filtre', async () => {
    const { svc, keys } = types(CLIO_III);
    await svc.getTypesByModel(140004, { year: 2007 });
    await svc.getTypesByModel(140004, { year: 2010 });
    await svc.getTypesByModel(140004, {});
    expect(keys).toEqual([
      'types_by_model_year:140004:{"year":2007}',
      'types_by_model_year:140004:{"year":2010}',
      'types_by_model:140004:{}',
    ]);
  });
});

describe('même règle pour les modèles et les motorisations', () => {
  const SANS_FIN: Row[] = [
    { ...row(1, 'a', 2016, null), type_modele_id: '200' },
    { ...row(2, 'b', null, 1998), type_modele_id: '300' },
  ];

  it.each([1998, 2004, 2005, 2007, 2014, 2015, 2026])(
    '%i : modèle proposé ⇔ au moins une motorisation',
    async (year) => {
      const all = [...CLIO_III, ...SANS_FIN];
      const { svc } = make(VehicleModelsService.prototype, {
        get_vehicle_api_brand_models: [140004, 200, 300].map((modele_id) => ({
          modele_id,
        })),
        get_vehicle_api_types_by_models: all,
      });
      const models = (await svc.getModelsByBrand(140, { year })).data.map((m) =>
        String(m.modele_id),
      );
      for (const modelId of ['140004', '200', '300']) {
        const res = await types(
          all.filter((t) => t.type_modele_id === modelId),
        ).svc.getTypesByModel(Number(modelId), { year });
        expect(models.includes(modelId)).toBe(res.data.length > 0);
      }
    },
  );
});
