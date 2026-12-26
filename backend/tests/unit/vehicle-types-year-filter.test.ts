/**
 * Motorisations proposées pour une année (complément n° 18 au mandat DS, point 4).
 *
 * Invariants couverts :
 *   - bornes comprises, borne absente = période ouverte ;
 *   - filtre AVANT pagination : aucune motorisation valide perdue après la 50e ;
 *   - sans année : plancher du catalogue, puis total exact ; la liste de
 *     consultation (`includeHistorical`) garde la pagination RPC ;
 *   - une entrée de cache par année, jamais celle d'avant le filtre ;
 *   - même règle que la liste des modèles ;
 *   - plancher janvier 2000 (décision 324) avant tri, compte et pagination,
 *     dans les listes, les recherches, Type Mine et le cache (mandat JV).
 *
 * Données : types de la Clio III (modèle 140004) relevés par l'API DEV le
 * 12 déc. 2026. Aucune base : `supabase.rpc` est un double.
 */
import { VEHICLE_CATALOG_MIN_YEAR } from '@repo/database-types';
import {
  VEHICLE_CHOICES_CACHE_SCOPE,
  VehicleCacheService,
} from '../../src/modules/vehicles/services/core/vehicle-cache.service';
import { VehicleBrandsService } from '../../src/modules/vehicles/services/data/vehicle-brands.service';
import { VehicleModelsService } from '../../src/modules/vehicles/services/data/vehicle-models.service';
import { VehicleTypesService } from '../../src/modules/vehicles/services/data/vehicle-types.service';
import { VehicleMineService } from '../../src/modules/vehicles/services/search/vehicle-mine.service';
import { VehicleSearchService } from '../../src/modules/vehicles/services/search/vehicle-search.service';
import { VehiclesService } from '../../src/modules/vehicles/vehicles.service';
import { VehicleFormsCacheInterceptor } from '../../src/modules/vehicles/vehicles-forms-simple.controller';
import {
  catalogYears,
  isModelInCatalog,
  isOfferedInCatalog,
  isProducedInYear,
  isVehicleOffered,
} from '../../src/modules/vehicles/utils/production-period';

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
    for (const m of [
      'select',
      'eq',
      'neq',
      'not',
      'or',
      'ilike',
      'limit',
      'order',
    ]) {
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
  // Lectures directes `.from(table)` : même double, rangé sous le nom de la table.
  svc.supabase = { rpc, from: rpc };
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

  it.each([
    // Choix commercial : tout lire, appliquer le plancher, puis découper.
    [false, 1000, 999],
    // Consultation : la liste complète laisse la découpe à la base.
    [true, 100, 99],
  ])(
    'sans année (includeHistorical=%s) : 18 motorisations, lecture de %i lignes',
    async (includeHistorical, size, last) => {
      const { svc, chains } = types(CLIO_III);
      const res = await svc.getTypesByModel(140004, {
        limit: 100,
        includeHistorical,
      });
      expect(ids(res)).toHaveLength(18);
      expect(chains[0]).toEqual([
        ['select', '*'],
        ['limit', size],
        ['range', 0, last],
        ['order', 'type_name'],
        ['order', 'type_id'],
      ]);
    },
  );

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

/**
 * Plancher janvier 2000 (décision 324). Témoins du rapport JF, en données
 * synthétiques : Clio II 9040, Jumpy 13181, Jumpy 5554.
 */
describe('Plancher du catalogue', () => {
  const CLIO_II_9040 = row(9040, '1.2', 1998, 2010);
  const JUMPY_13181 = row(13181, '2.0 HDi', 1998, 2003);
  const JUMPY_5554 = row(5554, '1.9 TD', 1995, 1998);
  const TEMOINS = [CLIO_II_9040, JUMPY_13181, JUMPY_5554];
  const currentYear = new Date().getFullYear();
  const range = (from: number, to: number) =>
    Array.from({ length: to - from + 1 }, (_, i) => to - i);
  const REFUS = {
    success: true,
    data: [],
    total: 0,
    code: 'YEAR_BELOW_CATALOG_FLOOR',
    message: "Catalogue à partir de l'année 2000",
  };

  describe('règle', () => {
    it.each<[string, Row, number | undefined, boolean | undefined]>([
      ['année 1999 refusée', row(1, 'a', 1995, 2010), 1999, false],
      ['année 2000 incluse', row(1, 'a', 1995, 2010), 2000, true],
      ['année 2026', row(1, 'a', 2016, null), 2026, true],
      ['1998–2003 refusé pour 1999', row(1, 'a', 1998, 2003), 1999, false],
      ['1998–2003 proposé pour 2000', row(1, 'a', 1998, 2003), 2000, true],
      ['1998–2003 proposé pour 2001', row(1, 'a', 1998, 2003), 2001, true],
      ['1998–2003 proposé pour 2002', row(1, 'a', 1998, 2003), 2002, true],
      ['1998–2003 proposé pour 2003', row(1, 'a', 1998, 2003), 2003, true],
      ['1998–2003 refusé pour 2004', row(1, 'a', 1998, 2003), 2004, false],
      [
        '1998–2003 proposé sans année',
        row(1, 'a', 1998, 2003),
        undefined,
        true,
      ],
      ['fini en 1999, sans année', row(1, 'a', 1990, 1999), undefined, false],
      ['fini en 1999, pour 2000', row(1, 'a', 1990, 1999), 2000, false],
      ['période illisible', row(1, 'a', 2012, 2003), undefined, undefined],
    ])('%s', (_cas, type, year, expected) => {
      expect(isOfferedInCatalog(type, year)).toBe(expected);
    });

    it('type fini en 1999 : aucune année proposée', () => {
      expect(catalogYears(row(1, 'a', 1990, 1999))).toEqual([]);
    });

    // Une fin absente n'établit pas que la production continue (V5.1).
    it('période à prouver : début avant 2000 et fin absente, non proposé comme « depuis 2000 » sans décision', () => {
      for (const from of [1985, 1999, null]) {
        const type = row(1, 'à prouver', from, null);
        for (const year of [undefined, 2000, 2010, 2026])
          expect(isOfferedInCatalog(type, year)).toBe(false);
        expect(catalogYears(type)).toEqual([]);
      }
      expect(isOfferedInCatalog(row(1, 'a', 2000, null), 2000)).toBe(true);
    });

    it('fin en 2000 : le dernier mois connu est respecté, janvier compris', () => {
      for (const to of ['2000', '2000-01', '2000-12', '2000-01-31']) {
        const type = { type_year_from: '1996', type_year_to: to };
        expect(isOfferedInCatalog(type, 2000)).toBe(true);
        expect(catalogYears(type)).toEqual([2000]);
      }
      expect(
        catalogYears({ type_year_from: '1996', type_year_to: '1999-12' }),
      ).toEqual([]);
    });

    it('conflit de parent : modèle arrêté avant 2000, version postérieure isolée', () => {
      const model = { modele_year_from: 1990, modele_year_to: 1998 };
      const type = row(1, 'a', 2004, 2008);
      expect(isModelInCatalog(model)).toBe(false);
      expect(isVehicleOffered({ ...type, auto_modele: model })).toBe(false);
      expect(catalogYears(type, model)).toEqual([]);
      // Un modèle sans fin n'est pas exclu : la motorisation porte la preuve.
      expect(
        isVehicleOffered({ ...type, auto_modele: { modele_year_from: 1990 } }),
      ).toBe(true);
    });

    it.each([
      ['Clio II 9040', CLIO_II_9040, range(2000, 2010)],
      ['Jumpy 13181', JUMPY_13181, range(2000, 2003)],
      ['Jumpy 5554', JUMPY_5554, []],
    ])('témoin %s : années proposées', (_nom, type, years) => {
      expect(catalogYears(type)).toEqual(years);
    });
  });

  it.each([{}, { includeAll: true }])(
    'motorisations %j : 5554 exclu, total et pages calculés après le plancher',
    async (extra) => {
      const anciens = Array.from({ length: 1200 }, (_, i) =>
        row(20000 + i, 'ancien', 1990, 1999),
      );
      const { svc } = types([...anciens, ...TEMOINS]);
      const all = await svc.getTypesByModel(1, extra);
      expect(ids(all)).toEqual([9040, 13181]);
      expect(all).toMatchObject({ total: 2 });
      expect(all.code).toBeUndefined();
      const second = await svc.getTypesByModel(1, {
        ...extra,
        limit: 1,
        page: 1,
      });
      expect(ids(second)).toEqual([13181]);
      expect(second).toMatchObject({ total: 2, page: 1, limit: 1 });
    },
  );

  it('consultation historique : la liste complète reste lisible sans année', async () => {
    const { svc } = types(TEMOINS);
    const res = await svc.getTypesByModel(1, { includeHistorical: true });
    expect(ids(res)).toEqual([9040, 13181, 5554]);
    expect(res).toMatchObject({ total: 3 });
  });

  it('modèle entièrement antérieur : vide qualifié, jamais la liste brute', async () => {
    const res = await types([JUMPY_5554]).svc.getTypesByModel(1, {});
    expect(res).toMatchObject(REFUS);
  });

  describe('modèles et années d’une marque', () => {
    const PARENTS = [
      { modele_id: 1, modele_year_from: 1998, modele_year_to: 2012 },
      { modele_id: 2, modele_year_from: 1995, modele_year_to: 2006 },
      { modele_id: 3, modele_year_from: 1990, modele_year_to: 1998 },
    ];
    const rpcs = {
      get_vehicle_api_brand_models: PARENTS,
      get_vehicle_api_types_by_models: [
        { ...CLIO_II_9040, type_modele_id: '1' },
        { ...JUMPY_5554, type_modele_id: '2' },
        // Conflit de parent : version de 2015 sous un modèle arrêté en 1998.
        { ...row(99, 'conflit', 2015, 2016), type_modele_id: '3' },
      ],
    };

    it.each([{}, { includeAll: true }])(
      'modèles %j : seuls ceux qui ont une version proposable',
      async (extra) => {
        const { svc } = make(VehicleModelsService.prototype, rpcs);
        const res = await svc.getModelsByBrand(1, extra);
        expect(res.data.map((m) => m.modele_id)).toEqual([1]);
        expect(res.total).toBe(1);
      },
    );

    it('consultation historique : tous les modèles restent lisibles', async () => {
      const { svc } = make(VehicleModelsService.prototype, rpcs);
      const res = await svc.getModelsByBrand(1, { includeHistorical: true });
      expect(res.total).toBe(3);
    });

    it('années : croise modèle et version, total exact avant découpe', async () => {
      const { svc } = make(VehicleBrandsService.prototype, rpcs);
      const all = await svc.getYearsByBrand(1, { limit: 100 });
      expect(all.data.map((y) => y.year)).toEqual(range(2000, 2010));
      const page = await svc.getYearsByBrand(1, { limit: 4, page: 1 });
      expect(page.data.map((y) => y.year)).toEqual([2006, 2005, 2004, 2003]);
      expect(page).toMatchObject({ total: 11, page: 1, limit: 4 });
    });

    it('chaque année proposée a au moins une motorisation de sa période', async () => {
      const years = await make(
        VehicleBrandsService.prototype,
        rpcs,
      ).svc.getYearsByBrand(1, { limit: 100 });
      for (const { year } of years.data) {
        const models = await make(
          VehicleModelsService.prototype,
          rpcs,
        ).svc.getModelsByBrand(1, { year });
        expect(models.data.length).toBeGreaterThan(0);
      }
    });

    it('marque entièrement antérieure : vide qualifié', async () => {
      const old = {
        get_vehicle_api_brand_models: [PARENTS[1]],
        get_vehicle_api_types_by_models: [
          { ...JUMPY_5554, type_modele_id: '2' },
        ],
      };
      expect(
        await make(VehicleBrandsService.prototype, old).svc.getYearsByBrand(1),
      ).toMatchObject(REFUS);
      expect(
        await make(VehicleModelsService.prototype, old).svc.getModelsByBrand(1),
      ).toMatchObject(REFUS);
    });
  });

  describe('recherches directes et Type Mine', () => {
    const withModel = (type: Row, from = 1994, to = 2012) => ({
      ...type,
      auto_modele: { modele_year_from: from, modele_year_to: to },
    });
    const rows = [
      ...TEMOINS.map((type) => withModel(type)),
      withModel(row(99, 'conflit', 2015, 2016), 1990, 1998),
    ];
    const tables = {
      auto_type: rows,
      auto_modele: [
        { modele_id: 1, modele_name: 'A', modele_year_to: 1998 },
        { modele_id: 2, modele_name: 'B', modele_year_to: 2006 },
      ],
    };
    const mine = () => make(VehicleMineService.prototype, tables);
    const search = () => make(VehicleSearchService.prototype, tables);
    const typesOf = () => make(VehicleTypesService.prototype, tables);

    const LECTURES: Array<
      [
        string,
        (options: { year?: number; limit?: number; page?: number }) => {
          chains: Step[][];
          res: Promise<{ data: unknown[]; total: number }>;
        },
      ]
    > = [
      [
        'searchByMineCode',
        (o) => run(mine(), (s) => s.searchByMineCode('X', o)),
      ],
      [
        'searchByMineType',
        (o) => run(mine(), (s) => s.searchByMineType('X', o)),
      ],
      ['getMinesByModel', (o) => run(mine(), (s) => s.getMinesByModel(1, o))],
      ['getMineVariants', (o) => run(mine(), (s) => s.getMineVariants('X', o))],
      ['searchByCnit', (o) => run(search(), (s) => s.searchByCnit('X', o))],
      ['searchByCode', (o) => run(search(), (s) => s.searchByCode('X', o))],
      ['getTypes', (o) => run(typesOf(), (s) => s.getTypes(o))],
      ['searchTypes', (o) => run(typesOf(), (s) => s.searchTypes('X', o))],
    ];
    function run<T>(
      { svc, chains }: { svc: T; chains: Step[][] },
      call: (svc: T) => Promise<{ data: unknown[]; total: number }>,
    ) {
      return { chains, res: call(svc) };
    }

    it.each(LECTURES)(
      '%s : plancher avant compte et page, 1999 vide qualifié sans lecture',
      async (_nom, call) => {
        const all = await call({}).res;
        expect(ids(all)).toEqual([9040, 13181]);
        expect(all.total).toBe(2);
        const page = await call({ limit: 1, page: 1 }).res;
        expect(ids(page)).toEqual([13181]);
        expect(page.total).toBe(2);
        expect(ids(await call({ year: 2005 }).res)).toEqual([9040]);
        const refused = call({ year: 1999 });
        expect(await refused.res).toMatchObject(REFUS);
        expect(refused.chains).toHaveLength(0);
      },
    );

    it('modèles : liste, recherche et suggestions sans modèle arrêté avant 2000', async () => {
      const { svc } = make(VehicleModelsService.prototype, tables);
      for (const res of [await svc.getModels(), await svc.searchModels('x')]) {
        expect(res.data).toMatchObject([{ modele_id: 2 }]);
        expect(res.total).toBe(1);
      }
      expect(await svc.getModelSuggestions('xy')).toEqual(['B']);
      expect(await svc.getModels({ year: 1999 })).toMatchObject(REFUS);
      expect(await svc.searchModels('x', { year: 1999 })).toMatchObject(REFUS);
    });

    it('recherche des formulaires : modèles filtrés, 1999 sans lecture', async () => {
      const { svc, chains } = make(VehiclesService.prototype, {
        ...tables,
        auto_marque: [],
      });
      const res = await svc.searchAdvanced('x', 20);
      expect(res.models).toMatchObject([{ modele_id: 2 }]);
      expect(res.total).toBe(1);
      const reads = chains.length;
      expect(await svc.searchAdvanced('x', 20, 1999)).toMatchObject({
        models: [],
        total: 0,
        code: REFUS.code,
        message: REFUS.message,
      });
      expect(chains).toHaveLength(reads);
    });
  });

  it('1999 demandé : vide qualifié sans lecture, jamais une liste sans année', async () => {
    const options = { year: 1999, includeAll: true, includeHistorical: true };
    const t = types(TEMOINS);
    const m = make(VehicleModelsService.prototype, {});
    const b = make(VehicleBrandsService.prototype, {});
    expect(await t.svc.getTypesByModel(1, options)).toMatchObject(REFUS);
    expect(await m.svc.getModelsByBrand(1, options)).toMatchObject(REFUS);
    expect(await b.svc.getYearsByBrand(1, options)).toMatchObject(REFUS);
    for (const { chains, keys } of [t, m, b]) {
      expect(chains).toHaveLength(0);
      expect(keys).toHaveLength(0);
    }
  });

  it('cache : une réponse d’avant le plancher n’est pas resservie', async () => {
    const { svc } = types(TEMOINS);
    const stale = { success: true, data: [JUMPY_5554], total: 1 };
    const store = new Map<string, unknown>([
      ['vehicles:types:types_by_model:1:name-id-period-v2:{}', stale],
    ]);
    const manager = {
      get: jest.fn(async (key: string) => store.get(key)),
      set: jest.fn(async (key: string, value: unknown) => {
        store.set(key, value);
      }),
    };
    Object.assign(svc, {
      cacheService: new VehicleCacheService(
        manager as unknown as ConstructorParameters<
          typeof VehicleCacheService
        >[0],
      ),
    });
    expect(ids(await svc.getTypesByModel(1, {}))).toEqual([9040, 13181]);
    expect(manager.get).toHaveBeenCalledWith(
      `${VEHICLE_CHOICES_CACHE_SCOPE}types:types_by_model:1:name-id-period-v2:{}`,
    );
    expect(VEHICLE_CHOICES_CACHE_SCOPE).toContain(
      String(VEHICLE_CATALOG_MIN_YEAR),
    );
  });

  it('cache des formulaires : clé distincte de l’URL seule d’avant le plancher', () => {
    const url = '/api/vehicles/forms/years?typeId=5554';
    const interceptor = Object.create(
      VehicleFormsCacheInterceptor.prototype,
    ) as Record<string, unknown> & { trackBy(context: unknown): unknown };
    interceptor.httpAdapterHost = {
      httpAdapter: {
        getRequestMethod: () => 'GET',
        getRequestUrl: () => url,
      },
    };
    interceptor.reflector = { get: () => undefined };
    interceptor.allowedMethods = ['GET'];
    const request = { method: 'GET' };
    expect(
      interceptor.trackBy({
        getHandler: () => undefined,
        getClass: () => undefined,
        getArgByIndex: () => request,
        switchToHttp: () => ({ getRequest: () => request }),
      }),
    ).toBe(`${VEHICLE_CHOICES_CACHE_SCOPE}forms:${url}`);
  });

  it('années antérieures au catalogue absentes jusqu’à l’année courante', () => {
    const years = catalogYears(row(1, 'a', 2000, null));
    expect(years[0]).toBe(currentYear);
    expect(years.at(-1)).toBe(VEHICLE_CATALOG_MIN_YEAR);
  });
});
