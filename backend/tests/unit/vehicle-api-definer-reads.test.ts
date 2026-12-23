/**
 * Lectures véhicules de l'API par fonctions SECURITY DEFINER (migration 20261026).
 *
 * Le backend PREPROD tourne en `anon` (ADR-028 option D) et la base a
 * `row_security=off` : un `.from()` sur auto_marque, auto_modele ou auto_type y
 * lève 42501. Les sept lectures de getBrands, getYearsByBrand, getModelsByBrand
 * et getTypesByModel passent donc par `callRpc`.
 *
 * Invariants couverts :
 *   - nom de fonction, arguments et contexte du gate (`source: 'api'`) ;
 *   - GET, `count: 'exact'` pour les résultats paginés des modèles et types ;
 *   - mêmes filtres, tri et pagination qu'avant, hors filtre déjà appliqué par
 *     la fonction (marque, modèle, type_display de getTypesByModel) ;
 *   - erreur PostgREST relevée telle quelle (même valeur qu'un `.from()`), refus
 *     du gate relevé tel quel, aucune requête après un refus ;
 *   - `callRpc` sans options : appel `rpc(nom, params)` inchangé ;
 *   - toute colonne de tri figure dans `select` : PostgREST trie le résultat
 *     d'une fonction après projection et répond sinon 42703 (mandat JV-3).
 *
 * Constructeur SupabaseBaseService contourné par Object.create ; `supabase.rpc`
 * rend un double qui enregistre la chaîne PostgREST appliquée.
 */

import { RpcBlockedError } from '@security/rpc-gate/rpc-gate.errors';
import { VehicleBrandsService } from '../../src/modules/vehicles/services/data/vehicle-brands.service';
import { VehicleModelsService } from '../../src/modules/vehicles/services/data/vehicle-models.service';
import { VehicleTypesService } from '../../src/modules/vehicles/services/data/vehicle-types.service';

type Step = [string, ...unknown[]];
type RpcResult = { data: unknown; error: unknown; count?: number | null };
type RpcCall = { name: string; args: unknown[]; chain: Step[] };

const API = { source: 'api', role: 'service_role' };

function makeSupabase(results: RpcResult[]) {
  const calls: RpcCall[] = [];
  const rpc = jest.fn((name: string, ...args: unknown[]) => {
    const call: RpcCall = { name, args, chain: [] };
    calls.push(call);
    const result = results[calls.length - 1] ?? { data: [], error: null };
    const builder: Record<string, unknown> = {
      then: (ok: (r: RpcResult) => unknown, ko: (e: unknown) => unknown) =>
        Promise.resolve(result).then(ok, ko),
    };
    for (const m of [
      'select',
      'eq',
      'not',
      'in',
      'or',
      'ilike',
      'limit',
      'range',
      'order',
    ]) {
      builder[m] = (...a: unknown[]) => {
        call.chain.push([m, ...a]);
        return builder;
      };
    }
    return builder;
  });
  return { rpc, calls };
}

function make<T>(
  proto: T,
  results: RpcResult[],
  decision: 'ALLOW' | 'BLOCK' = 'ALLOW',
) {
  const supabase = makeSupabase(results);
  const svc = Object.create(proto as object) as Record<string, unknown>;
  const logger = {
    error: jest.fn(),
    warn: jest.fn(),
    log: jest.fn(),
    debug: jest.fn(),
  };
  const rpcGate = {
    evaluate: jest.fn(() => ({ decision, reason: 'TEST' })),
    log: jest.fn(),
  };
  svc.logger = logger;
  svc.supabase = supabase;
  svc.rpcGate = rpcGate;
  svc.cacheService = {
    getOrSet: (_t: unknown, _k: string, fn: () => Promise<unknown>) => fn(),
  };
  svc.enrichmentService = {
    enrichVehicles: jest.fn(async (v: unknown[]) => v),
  };
  return { svc: svc as unknown as T, ...supabase, logger, rpcGate };
}

describe('VehicleBrandsService — lectures DEFINER', () => {
  it('getBrands par défaut : marques affichées, page 0, tri par nom', async () => {
    const rows = [{ marque_id: 1, marque_name: 'A' }];
    const { svc, calls, rpcGate } = make(VehicleBrandsService.prototype, [
      { data: rows, error: null },
    ]);
    const res = await svc.getBrands();
    expect(calls).toEqual([
      {
        name: 'get_vehicle_api_brands',
        args: [{}, { get: true }],
        chain: [
          ['select', '*'],
          ['eq', 'marque_display', 1],
          ['limit', 50],
          ['range', 0, 49],
          ['order', 'marque_name', { ascending: true }],
        ],
      },
    ]);
    expect(rpcGate.evaluate).toHaveBeenCalledWith(
      'get_vehicle_api_brands',
      API,
    );
    expect(res).toMatchObject({ data: rows, total: 0, page: 0, limit: 50 });
  });

  it('getBrands toutes, page 1, recherche : mêmes filtres que la lecture directe', async () => {
    const { svc, calls } = make(VehicleBrandsService.prototype, [
      { data: [], error: null },
    ]);
    await svc.getBrands({ includeAll: true, page: 1, limit: 3, search: 'b' });
    expect(calls[0].chain).toEqual([
      ['select', '*'],
      ['limit', 3],
      ['range', 3, 5],
      ['ilike', 'marque_name', '%b%'],
      ['order', 'marque_name', { ascending: true }],
    ]);
  });

  it('getYearsByBrand : modèles de la marque puis années des types affichés', async () => {
    const { svc, calls } = make(VehicleBrandsService.prototype, [
      { data: [{ modele_id: 501 }, { modele_id: 502 }], error: null },
      { data: [{ type_year_from: '2010', type_year_to: '2011' }], error: null },
    ]);
    await svc.getYearsByBrand(5);
    expect(calls).toEqual([
      {
        name: 'get_vehicle_api_brand_models',
        args: [{ p_marque_id: 5 }, { get: true }],
        chain: [['select', 'modele_id, modele_year_from, modele_year_to']],
      },
      {
        name: 'get_vehicle_api_types_by_models',
        args: [{ p_modele_ids: ['501', '502'] }, { get: true }],
        chain: [
          [
            'select',
            'type_id, type_modele_id, type_year_from, type_year_to, type_marque_id',
          ],
          ['eq', 'type_display', '1'],
          ['not', 'type_year_from', 'is', null],
          ['order', 'type_id'],
          ['range', 0, 999],
        ],
      },
    ]);
  });

  it('erreur PostgREST : la valeur relevée et journalisée est celle de PostgREST', async () => {
    const raw = { message: 'boom', code: '42501', details: null, hint: null };
    const { svc, logger } = make(VehicleBrandsService.prototype, [
      { data: null, error: raw },
    ]);
    await expect(svc.getBrands()).rejects.toBe(raw);
    expect(logger.error).toHaveBeenCalledWith('Erreur getBrands:', raw);
  });
});

describe('VehicleModelsService — lectures DEFINER', () => {
  it('getModelsByBrand : 3 lectures, comptage exact sur la requête principale', async () => {
    const { svc, calls } = make(VehicleModelsService.prototype, [
      { data: [{ modele_id: 101 }, { modele_id: 102 }], error: null },
      {
        data: [
          {
            type_id: 1,
            type_modele_id: '101',
            type_display: '1',
            type_year_from: '2008',
            type_year_to: '2012',
            type_fuel: 'Diesel',
          },
          {
            type_id: 2,
            type_modele_id: '102',
            type_year_from: '1990',
            type_year_to: '1995',
            type_fuel: 'Essence',
          },
        ],
        error: null,
      },
      { data: [{ modele_id: 101, modele_name: 'X' }], error: null, count: 1 },
    ]);
    const res = await svc.getModelsByBrand(1, { search: 'gi', year: 2010 });
    expect(calls.map((c) => [c.name, c.args])).toEqual([
      ['get_vehicle_api_brand_models', [{ p_marque_id: 1 }, { get: true }]],
      [
        'get_vehicle_api_types_by_models',
        [{ p_modele_ids: ['101', '102'] }, { get: true }],
      ],
      [
        'get_vehicle_api_brand_models',
        [{ p_marque_id: 1 }, { get: true, count: 'exact' }],
      ],
    ]);
    expect(calls[1].chain).toEqual([
      [
        'select',
        'type_id, type_modele_id, type_year_from, type_year_to, type_fuel, type_display, type_marque_id',
      ],
      ['order', 'type_id'],
      ['range', 0, 999],
    ]);
    expect(calls[2].chain).toEqual([
      ['select', '*'],
      ['in', 'modele_id', [101]],
      ['eq', 'modele_display', 1],
      ['or', 'modele_alias.ilike."%gi%",modele_name.ilike."%gi%"'],
      ['limit', 50],
      ['range', 0, 49],
      ['order', 'modele_name'],
      ['order', 'modele_id'],
    ]);
    expect(res).toMatchObject({
      total: 1,
      data: [
        {
          modele_id: 101,
          motorisationsCount: 1,
          modele_fuel_types: ['Diesel'],
        },
      ],
    });
  });

  it('refus du gate : RpcBlockedError relevée telle quelle, aucune requête', async () => {
    const { svc, rpc } = make(VehicleModelsService.prototype, [], 'BLOCK');
    await expect(svc.getModelsByBrand(1)).rejects.toBeInstanceOf(
      RpcBlockedError,
    );
    expect(rpc).not.toHaveBeenCalled();
  });
});

describe('VehicleTypesService — lecture DEFINER', () => {
  it('consultation complète hors limites : renvoie le total et une page vide', async () => {
    const { svc, calls } = make(VehicleTypesService.prototype, [
      {
        data: null,
        error: { code: 'PGRST103', message: 'Range not satisfiable' },
      },
      { data: [{ type_id: 7 }], error: null, count: 1 },
    ]);
    await expect(
      svc.getTypesByModel(601, { page: 1, includeHistorical: true }),
    ).resolves.toMatchObject({
      data: [],
      total: 1,
      page: 1,
    });
    expect(calls[1].chain).toContainEqual(['range', 0, 0]);
  });
  it('ne transforme pas une lecture incomplète en absence de version', async () => {
    const { svc } = make(VehicleTypesService.prototype, [
      { data: [], error: null, count: 1 },
    ]);
    await expect(svc.getTypesByModel(601, { year: 2010 })).rejects.toThrow(
      /interrompue/,
    );
  });
  it('getTypesByModel : modèle et type_display portés par la fonction', async () => {
    const { svc, calls } = make(VehicleTypesService.prototype, [
      {
        data: [{ type_id: 7, type_year_from: '2008' }],
        error: null,
        count: 1,
      },
    ]);
    const res = await svc.getTypesByModel(601, {
      search: '320',
      includeEngine: false,
    });
    expect(calls).toEqual([
      {
        name: 'get_vehicle_api_model_types',
        args: [{ p_modele_id: '601' }, { get: true, count: 'exact' }],
        chain: [
          ['select', '*'],
          ['limit', 1000],
          ['range', 0, 999],
          ['ilike', 'type_name', '%320%'],
          ['order', 'type_name'],
          ['order', 'type_id'],
        ],
      },
    ]);
    expect(res).toMatchObject({ data: [{ type_id: 7 }], total: 1 });
  });
});

describe('Contrat de colonnes PostgREST des lectures DEFINER', () => {
  type Row = Record<string, string | number | null>;
  const PAGE_MAX = 1000;

  /**
   * Double qui exécute la chaîne : filtre, tri, coupe, projection. Il refuse,
   * comme PostgREST, un tri sur une colonne absente de `select`, et rend les
   * lignes non départagées dans un ordre différent à chaque appel.
   */
  function makeStrict<T>(
    proto: T,
    tables: Record<string, Row[]>,
    failure?: { name: string; from: number; error: unknown },
  ) {
    const built = make(proto, []);
    const pages: Row[][] = [];
    let turn = 0;
    const rpc = jest.fn((name: string) => {
      const chain: Step[] = [];
      const args = (method: string) =>
        chain.filter(([m]) => m === method).map(([, ...a]) => a);
      const run = () => {
        const select = String(args('select')[0]?.[0] ?? '*');
        const columns = select.split(',').map((c) => c.trim());
        const sorts = args('order').map(([c]) => String(c));
        const missing = sorts.find(
          (c) => select !== '*' && !columns.includes(c),
        );
        if (missing)
          return {
            data: null,
            error: {
              code: '42703',
              message: `column record.${missing} does not exist`,
              details: null,
              hint: null,
            },
          };
        const [from, to] = (args('range')[0] ?? [0, PAGE_MAX - 1]) as number[];
        if (failure?.name === name && failure.from === from)
          return { data: null, error: failure.error };
        let rows = (tables[name] ?? []).filter(
          (r) =>
            args('eq').every(
              ([c, v]) => String(r[c as string]) === String(v),
            ) &&
            args('not').every(([c]) => r[c as string] !== null) &&
            args('in').every(([c, v]) =>
              (v as unknown[]).map(String).includes(String(r[c as string])),
            ),
        );
        const count = rows.length;
        const shift = count ? (turn++ * 617) % count : 0;
        rows = [...rows.slice(shift), ...rows.slice(0, shift)].sort((a, b) => {
          for (const c of sorts) {
            const [x, y] = [String(a[c]), String(b[c])];
            if (x !== y) return x < y ? -1 : 1;
          }
          return 0;
        });
        const page = rows.slice(from, Math.min(to + 1, from + PAGE_MAX));
        if (name === 'get_vehicle_api_types_by_models') pages.push(page);
        const data = page.map((r) =>
          select === '*'
            ? r
            : Object.fromEntries(columns.map((c) => [c, r[c] ?? null])),
        );
        return { data, error: null, count };
      };
      const builder: Record<string, unknown> = {
        then: (ok: (r: unknown) => unknown, ko: (e: unknown) => unknown) =>
          Promise.resolve().then(run).then(ok, ko),
      };
      for (const m of ['select', 'eq', 'not', 'in', 'limit', 'range', 'order'])
        builder[m] = (...a: unknown[]) => {
          chain.push([m, ...a]);
          return builder;
        };
      return builder;
    });
    (built.svc as unknown as { supabase: unknown }).supabase = { rpc };
    return { svc: built.svc, logger: built.logger, rpc, pages };
  }

  const type = (
    id: number,
    from: number,
    to: number,
    extra: Row = {},
  ): Row => ({
    type_id: String(id),
    type_name: 'même nom',
    type_modele_id: '501',
    type_display: '1',
    type_fuel: 'Diesel',
    type_year_from: String(from),
    type_year_to: String(to),
    ...extra,
  });
  const MODEL: Row = {
    modele_id: 501,
    modele_name: 'M',
    modele_display: 1,
    modele_year_from: 1990,
    modele_year_to: 2026,
  };
  const tables = (types: Row[]) => ({
    get_vehicle_api_brands: [
      { marque_id: 5, marque_name: 'A', marque_display: 1 },
    ],
    get_vehicle_api_brand_models: [MODEL],
    get_vehicle_api_types_by_models: types,
    get_vehicle_api_model_types: types,
  });
  const years = (from: number, to: number) =>
    Array.from({ length: to - from + 1 }, (_, i) => to - i);
  // 2 400 versions de même période, et trois versions seules à couvrir leur
  // année, placées par `type_id` dans chacune des trois pages.
  const MANY = [
    ...Array.from({ length: 2400 }, (_, i) => type(10001 + i * 2, 2005, 2006)),
    type(10002, 2001, 2001),
    type(12400, 2012, 2012),
    type(14700, 2020, 2020),
  ];

  it('chaque lecture du sélecteur trie sur des colonnes demandées', async () => {
    const data = tables([type(1, 2008, 2010), type(2, 2008, 2010)]);
    const brands = makeStrict(VehicleBrandsService.prototype, data).svc;
    const models = makeStrict(VehicleModelsService.prototype, data).svc;
    const types = makeStrict(VehicleTypesService.prototype, data).svc;
    expect((await brands.getBrands()).data).toHaveLength(1);
    expect((await brands.getYearsByBrand(5)).data.map((y) => y.year)).toEqual([
      2010, 2009, 2008,
    ]);
    for (const options of [{}, { year: 2009 }, { includeHistorical: true }]) {
      expect((await models.getModelsByBrand(5, options)).data).toHaveLength(1);
      expect((await types.getTypesByModel(501, options)).data).toHaveLength(2);
    }
  });

  it('années : plus de mille versions ex aequo, chaque page lue une fois sans perte ni doublon', async () => {
    const { svc, pages } = makeStrict(
      VehicleBrandsService.prototype,
      tables(MANY),
    );
    const res = await svc.getYearsByBrand(5);
    expect(pages.map((p) => p.length)).toEqual([1000, 1000, 403]);
    const read = pages.flat().map((r) => r.type_id);
    expect(new Set(read).size).toBe(MANY.length);
    expect(res.data.map((y) => y.year)).toEqual([2020, 2012, 2006, 2005, 2001]);
    expect(res.total).toBe(5);
  });

  it('années : exactement mille versions, la page suivante vide termine la lecture', async () => {
    const { svc, pages } = makeStrict(
      VehicleBrandsService.prototype,
      tables(MANY.slice(0, 1000)),
    );
    const res = await svc.getYearsByBrand(5);
    expect(pages.map((p) => p.length)).toEqual([1000, 0]);
    expect(res.data.map((y) => y.year)).toEqual([2006, 2005]);
  });

  it('années : versions masquées ou sans début écartées, plancher 2000 tenu', async () => {
    const { svc } = makeStrict(
      VehicleBrandsService.prototype,
      tables([
        type(1, 1997, 2002),
        type(2, 1992, 1999),
        type(3, 2015, 2016, { type_display: '0' }),
        type(4, 2018, 2019, { type_year_from: null }),
      ]),
    );
    const res = await svc.getYearsByBrand(5);
    expect(res.data.map((y) => y.year)).toEqual(years(2000, 2002));
  });

  it('années : un échec à la deuxième page remonte, sans liste partielle', async () => {
    const error = { code: '57014', message: 'canceling statement' };
    const { svc, logger, pages } = makeStrict(
      VehicleBrandsService.prototype,
      tables(MANY),
      { name: 'get_vehicle_api_types_by_models', from: 1000, error },
    );
    await expect(svc.getYearsByBrand(5)).rejects.toBe(error);
    expect(pages).toHaveLength(1);
    expect(logger.error).toHaveBeenCalledWith(
      'Erreur getYearsByBrand (types):',
      error,
    );
  });
});

describe('SupabaseBaseService.callRpc sans options', () => {
  it('appelle rpc(nom, params) avec deux arguments, comme avant', async () => {
    const { svc, rpc } = make(VehicleTypesService.prototype, [
      { data: { ok: true }, error: null },
    ]);
    const callRpc = (
      svc as unknown as {
        callRpc: (n: string, p: Record<string, unknown>) => Promise<RpcResult>;
      }
    ).callRpc.bind(svc);
    const res = await callRpc('une_fonction', { a: 1 });
    expect(rpc.mock.calls).toEqual([['une_fonction', { a: 1 }]]);
    expect(res).toEqual({ data: { ok: true }, error: null, count: undefined });
  });
});
