/**
 * Motorisations proposées pour une année (complément n° 18 au mandat DS, point 4).
 *
 * Invariants couverts :
 *   - bornes comprises, borne absente = période ouverte ;
 *   - filtre AVANT pagination : aucune motorisation valide perdue après la 50e ;
 *   - sans année : pagination RPC, ordre stable et total exact ;
 *   - une entrée de cache par année, jamais celle d'avant le filtre ;
 *   - même règle que la liste des modèles.
 *
 * Données : types de la Clio III (modèle 140004) relevés par l'API DEV le
 * 12 déc. 2026. Aucune base : `supabase.rpc` est un double.
 */
import { VehicleCacheService } from '../../src/modules/vehicles/services/core/vehicle-cache.service';
import { VehicleModelsService } from '../../src/modules/vehicles/services/data/vehicle-models.service';
import { VehicleTypesService } from '../../src/modules/vehicles/services/data/vehicle-types.service';
import { isProducedInYear } from '../../src/modules/vehicles/utils/production-period';

type Row = {
  type_id: string;
  type_display: string;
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
  type_display: '1',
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
    let count = rows.length;
    const builder: Record<string, unknown> = {
      then: (ok: (r: unknown) => unknown, ko: (e: unknown) => unknown) =>
        Promise.resolve({ data: rows, error: null, count }).then(ok, ko),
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
      count = rows.length;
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
    ['inconnu', 'inconnu', 2010, undefined],
    ['2010-02-29', null, 2010, undefined],
    ['2010-01', '2010-12-31', 2010, true],
    ['2011', '2010', 2010, undefined],
    ['0000', '0', 2010, true],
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
      ['limit', 1000],
      ['range', 0, 999],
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
      ['order', 'type_id'],
    ]);
  });

  it('cache : une clé par année, distincte des entrées d’avant le filtre', async () => {
    const { svc, keys } = types(CLIO_III);
    await svc.getTypesByModel(140004, { year: 2007 });
    await svc.getTypesByModel(140004, { year: 2010 });
    await svc.getTypesByModel(140004, {});
    expect(keys).toEqual([
      'types_by_model:140004:name-id-period-v2:{"year":2007}',
      'types_by_model:140004:name-id-period-v2:{"year":2010}',
      'types_by_model:140004:name-id-period-v2:{}',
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

  it('2010 : écarte le modèle si seule sa version masquée est de 2010', async () => {
    const { svc } = make(VehicleModelsService.prototype, {
      get_vehicle_api_brand_models: [
        { modele_id: 140046 },
        { modele_id: 140088 },
        { modele_id: 140004 },
        { modele_id: 12, modele_year_to: 2009 },
        { modele_id: 13, modele_year_from: 2011 },
      ],
      get_vehicle_api_types_by_models: [
        ...['140046', '140088', '140004'].map((id) => ({
          ...row(1, 'masqué', 2010, 2011),
          type_modele_id: id,
          type_display: '0',
          type_fuel: 'GPL',
        })),
        ...['140046', '140088', '140004'].map((id) => ({
          ...row(2, 'ancien', 2005, 2007),
          type_modele_id: id,
          type_fuel: 'Essence',
        })),
        ...['12', '13', '140004'].map((id) => ({
          ...row(3, 'visible', 2010, 2010),
          type_modele_id: id,
          type_fuel: 'Diesel',
        })),
      ],
    });
    const res = await svc.getModelsByBrand(140, { year: 2010 });
    expect(res).toMatchObject({
      total: 1,
      data: [
        {
          modele_id: 140004,
          motorisationsCount: 1,
          modele_fuel_types: ['Diesel'],
        },
      ],
    });
  });

  it('Clio III : le nombre annoncé est le nombre de versions proposées, selon l’année', async () => {
    const { svc } = make(VehicleModelsService.prototype, {
      get_vehicle_api_brand_models: [
        { modele_id: 140004, modele_year_from: 2005, modele_year_to: 2014 },
      ],
      get_vehicle_api_types_by_models: CLIO_III,
    });
    for (const year of [2005, 2007, 2010, 2014]) {
      const result = await svc.getModelsByBrand(140, { year });
      const versions = await types(CLIO_III).svc.getTypesByModel(140004, {
        year,
      });
      expect(result.data[0].motorisationsCount).toBe(versions.data.length);
    }
  });

  it('continue après mille lignes et signale une période incohérente', async () => {
    const { svc } = types([
      ...Array(1000).fill(row(1, 'ancien', 1990, 1999)),
      row(2, 'erreur', 2012, 2003),
      row(3, 'ok', 2008, null),
    ]);
    const result = await svc.getTypesByModel(140004, { year: 2010 });
    expect(ids(result)).toEqual([3]);
    expect(result).toMatchObject({ total: 1, incomplete: true });
  });
});

describe('Cache des listes du sélecteur', () => {
  function withCache<T extends object>(service: T) {
    const store = new Map<string, unknown>();
    const manager = {
      get: jest.fn(async (key: string) => store.get(key)),
      set: jest.fn(async (key: string, value: unknown) => {
        store.set(key, value);
      }),
    };
    Object.assign(service, {
      cacheService: new VehicleCacheService(
        manager as unknown as ConstructorParameters<
          typeof VehicleCacheService
        >[0],
      ),
    });
    return manager;
  }

  const model = {
    modele_id: 140004,
    modele_marque_id: 140,
    modele_name: 'Clio III',
  };
  const models = () =>
    make(VehicleModelsService.prototype, {
      get_vehicle_api_brand_models: [model],
      get_vehicle_api_types_by_models: CLIO_III,
    });

  it('réutilise une page complète sans confondre marque, année, page ou filtre', async () => {
    const { svc, chains } = models();
    const manager = withCache(svc);
    const opts = { year: 2010, page: 0, limit: 100 };
    const first = await svc.getModelsByBrand(140, opts);
    expect(first.data).toHaveLength(1);
    const reads = chains.length;
    expect(await svc.getModelsByBrand(140, opts)).toEqual(first);
    expect(chains).toHaveLength(reads);
    for (const change of [
      { year: 2007 },
      { page: 1 },
      { limit: 20 },
      { search: 'cli' },
      { includeAll: true },
    ]) {
      await svc.getModelsByBrand(140, { ...opts, ...change });
    }
    await svc.getModelsByBrand(141, opts);
    expect(new Set(manager.get.mock.calls.map(([key]) => key)).size).toBe(7);
  });

  it('relit après erreur, page tronquée ou vide et ne conserve que la réponse complète', async () => {
    const { svc } = models();
    const manager = withCache(svc);
    const rpc = jest.fn();
    Object.assign(svc, { callRpc: rpc });
    const prepare = () =>
      rpc
        .mockResolvedValueOnce({ data: [model] })
        .mockResolvedValueOnce({ data: CLIO_III });
    const run = () => svc.getModelsByBrand(140, { year: 2010 });
    rpc.mockRejectedValueOnce(new Error('indisponible'));
    await expect(run()).rejects.toThrow('indisponible');
    for (const reply of [
      { data: [model], count: 2 },
      { data: [], count: 0 },
      { data: [model, model], count: 2 },
    ]) {
      prepare().mockResolvedValueOnce(reply);
      await run();
      expect(manager.set).not.toHaveBeenCalled();
    }
    prepare().mockResolvedValueOnce({ data: [model], count: 1 });
    expect((await run()).data).toHaveLength(1);
    expect(manager.set).toHaveBeenCalledTimes(1);
  });

  it('conserve séparément la première page et le reste des modèles', async () => {
    const rows = Array.from({ length: 177 }, (_, i) => ({
      ...model,
      modele_id: 101 + i,
    }));
    const { svc, chains } = make(VehicleModelsService.prototype, {
      get_vehicle_api_brand_models: rows,
      get_vehicle_api_types_by_models: rows.map(({ modele_id }) => ({
        ...row(modele_id, 'v', 2005, 2012),
        type_modele_id: String(modele_id),
      })),
    });
    const manager = withCache(svc);
    const read = (page: number) =>
      svc.getModelsByBrand(140, { year: 2010, page, limit: 100 });
    const first = await read(0);
    const last = await read(1);
    const reads = chains.length;
    expect(first.data).toHaveLength(100);
    expect(last.data).toHaveLength(77);
    expect(await read(1)).toEqual(last);
    expect(await read(0)).toEqual(first);
    expect(chains).toHaveLength(reads);
    expect(manager.set).toHaveBeenCalledTimes(2);
  });

  it('écarte du cache les modèles issus de périodes incohérentes', async () => {
    const { svc } = make(VehicleModelsService.prototype, {
      get_vehicle_api_brand_models: [model],
      get_vehicle_api_types_by_models: [
        ...CLIO_III,
        row(99, 'invalide', 2013, 2010),
      ],
    });
    const manager = withCache(svc);
    const list = await svc.getModelsByBrand(140, { year: 2010 });
    expect(list.data).toHaveLength(1);
    expect(manager.set).not.toHaveBeenCalled();
  });

  it('ignore une ancienne page tronquée sans drapeau et conserve sa correction', async () => {
    const { svc, chains } = types(CLIO_III);
    const manager = withCache(svc);
    manager.get.mockResolvedValueOnce({
      success: true,
      data: [CLIO_III[0]],
      total: 2,
      page: 0,
      limit: 50,
    });
    const read = () => svc.getTypesByModel(140004, { year: 2010 });
    const corrected = await read();
    expect(corrected.data.length).toBeGreaterThan(1);
    const count = chains.length;
    expect(await read()).toEqual(corrected);
    expect(chains).toHaveLength(count);
    expect(manager.set).toHaveBeenCalledTimes(1);
  });

  it('ne mémorise pas une liste raccourcie à l’enrichissement', async () => {
    const { svc } = types(CLIO_III);
    const manager = withCache(svc);
    Object.assign(svc, {
      enrichmentService: {
        enrichVehicles: async (rows: Row[]) => rows.slice(0, 1),
      },
    });
    const response = await svc.getTypesByModel(140004, { year: 2010 });
    expect(response.total).toBeGreaterThan(response.data.length);
    expect(manager.set).not.toHaveBeenCalled();
  });

  it('ne garde pas une réponse partielle de motorisations', async () => {
    const { svc } = types([
      ...CLIO_III,
      { ...row(99, 'invalide', 2013, 2010) },
    ]);
    const manager = withCache(svc);
    manager.get.mockResolvedValueOnce({ incomplete: true, data: [] });
    const response = await svc.getTypesByModel(140004, { year: 2010 });
    expect(response.data.length).toBeGreaterThan(0);
    expect(response.incomplete).toBe(true);
    expect(manager.set).not.toHaveBeenCalled();
  });
});
