// SupabaseBaseService lit ces variables dans son constructeur ; en test, un stub
// minimal suffit (même canon que rm-soft404-tracker.service.test.ts).
process.env.SUPABASE_URL = process.env.SUPABASE_URL || 'http://localhost:54321';
process.env.SUPABASE_SERVICE_KEY =
  process.env.SUPABASE_SERVICE_KEY || 'test-service-key';
process.env.SUPABASE_SERVICE_ROLE_KEY =
  process.env.SUPABASE_SERVICE_ROLE_KEY || 'test-service-role-key';

import { SupabaseRpcError } from '@security/rpc-gate/rpc-gate.errors';
import type { RpcGateService } from '@security/rpc-gate/rpc-gate.service';
import type { VehicleCacheService } from '../core/vehicle-cache.service';
import { VehicleBrandsService } from './vehicle-brands.service';
import { VehicleModelsService } from './vehicle-models.service';

/** Cache transparent : exécute la lecture, comme un cache vide. */
const passThroughCache = () =>
  ({
    getOrSet: jest.fn((_type: unknown, _key: string, factory: () => unknown) =>
      factory(),
    ),
  }) as unknown as VehicleCacheService;

const noGate = undefined as unknown as RpcGateService;

/** Requête PostgREST factice : enregistre les appels du `refine`. */
function recordRefine(refine: (query: unknown) => unknown): string[] {
  const calls: string[] = [];
  const query: Record<string, (...args: unknown[]) => unknown> = {};
  for (const method of [
    'select',
    'in',
    'eq',
    'or',
    'range',
    'order',
    'limit',
  ]) {
    query[method] = (...args: unknown[]) => {
      calls.push(`${method}(${JSON.stringify(args).slice(1, -1)})`);
      return query;
    };
  }
  refine(query);
  return calls;
}

describe('VehicleModelsService.getModelsByBrand — page au-delà du total', () => {
  const rangeNotSatisfiable = new SupabaseRpcError({
    code: 'PGRST103',
    message: 'Requested range not satisfiable',
    details: 'An offset of 400 was requested, but there are only 188 rows.',
  });

  let service: VehicleModelsService;
  let callRpc: jest.Mock;

  /** Étapes 1 et 2 de la lecture : deux modèles, une motorisation chacun. */
  const mockBrandWithTwoModels = () =>
    callRpc
      .mockResolvedValueOnce({
        data: [{ modele_id: 140001 }, { modele_id: 140002 }],
        error: null,
      })
      .mockResolvedValueOnce({
        data: [
          {
            type_id: 1,
            type_modele_id: '140001',
            type_fuel: 'Diesel',
            type_year_from: '2005',
          },
          {
            type_id: 2,
            type_modele_id: '140002',
            type_fuel: 'Essence',
            type_year_from: '2005',
          },
        ],
        error: null,
      });

  beforeEach(() => {
    service = new VehicleModelsService(passThroughCache(), noGate);
    callRpc = jest.fn();
    (service as unknown as { callRpc: jest.Mock }).callRpc = callRpc;
  });

  it('rend une page vide et le vrai total au lieu de lever (500)', async () => {
    mockBrandWithTwoModels()
      .mockResolvedValueOnce({ data: null, error: rangeNotSatisfiable })
      .mockResolvedValueOnce({
        data: [{ modele_id: 140001, modele_name: 'CLIO' }],
        error: null,
        count: 188,
      });

    const result = await service.getModelsByBrand(140, {
      page: 2,
      limit: 200,
      search: 'clio',
    });

    expect(result).toEqual({
      success: true,
      data: [],
      total: 188,
      page: 2,
      limit: 200,
    });

    // La relecture du total est la requête de la page refusée, plage exceptée.
    const filters = [
      'in("modele_id",[140001,140002])',
      'eq("modele_display",1)',
      `or(${JSON.stringify(
        'modele_alias.ilike."%clio%",modele_name.ilike."%clio%"',
      )})`,
    ];
    expect(recordRefine(callRpc.mock.calls[2][3].refine)).toEqual([
      'select("*")',
      ...filters,
      'limit(200)',
      'range(400,599)',
      'order("modele_name")',
      'order("modele_id")',
    ]);
    expect(recordRefine(callRpc.mock.calls[3][3].refine)).toEqual([
      'select("*")',
      ...filters,
      'limit(1)',
      'range(0,0)',
      'order("modele_name")',
      'order("modele_id")',
    ]);
    expect(callRpc.mock.calls[3][3]).toMatchObject({
      get: true,
      count: 'exact',
    });
  });

  it('lève toute autre erreur de lecture de la page', async () => {
    const raw = { code: '57014', message: 'canceling statement' };
    mockBrandWithTwoModels().mockResolvedValueOnce({
      data: null,
      error: new SupabaseRpcError(raw),
    });

    await expect(service.getModelsByBrand(140, { page: 0 })).rejects.toBe(raw);
    expect(callRpc).toHaveBeenCalledTimes(3);
  });

  it('lève si la relecture du total échoue : pas de total inventé', async () => {
    const raw = { code: '57014', message: 'canceling statement' };
    mockBrandWithTwoModels()
      .mockResolvedValueOnce({ data: null, error: rangeNotSatisfiable })
      .mockResolvedValueOnce({ data: null, error: new SupabaseRpcError(raw) });

    await expect(service.getModelsByBrand(140, { page: 9 })).rejects.toBe(raw);
  });

  it('rend la page demandée quand elle existe, sans relecture', async () => {
    mockBrandWithTwoModels().mockResolvedValueOnce({
      data: [{ modele_id: 140001, modele_name: 'CLIO' }],
      error: null,
      count: 2,
    });

    const result = await service.getModelsByBrand(140, { page: 0, limit: 1 });

    expect(result.total).toBe(2);
    expect(result.data).toEqual([
      {
        modele_id: 140001,
        modele_name: 'CLIO',
        motorisationsCount: 1,
        modele_fuel_types: ['Diesel'],
      },
    ]);
    expect(callRpc).toHaveBeenCalledTimes(3);
  });
});

describe('VehicleModelsService — texte de recherche cité dans les filtres .or()', () => {
  // Une virgule ou une parenthèse non citée coupe la valeur : PostgREST lit
  // alors une condition de plus (ici « id > 0 ») ou rejette le filtre.
  const hostile = 'clio,id.gt.0)';
  const quoted = '"%clio,id.gt.0)%"';

  let service: VehicleModelsService;

  beforeEach(() => {
    service = new VehicleModelsService(passThroughCache(), noGate);
  });

  it('getModelsByBrand passe le texte saisi entre guillemets', async () => {
    const callRpc = jest
      .fn()
      .mockResolvedValueOnce({ data: [{ modele_id: 140001 }], error: null })
      .mockResolvedValueOnce({
        data: [
          {
            type_id: 1,
            type_modele_id: '140001',
            type_fuel: 'Diesel',
            type_year_from: '2005',
          },
        ],
        error: null,
      })
      .mockResolvedValueOnce({ data: [], error: null, count: 0 });
    (service as unknown as { callRpc: jest.Mock }).callRpc = callRpc;

    await service.getModelsByBrand(140, { page: 0, search: hostile });

    expect(recordRefine(callRpc.mock.calls[2][3].refine)).toContain(
      `or(${JSON.stringify(
        `modele_alias.ilike.${quoted},modele_name.ilike.${quoted}`,
      )})`,
    );
  });

  it('searchModels passe le texte saisi entre guillemets', async () => {
    const or = jest.fn();
    const query: Record<string, jest.Mock> = {};
    for (const method of ['from', 'select', 'eq', 'range', 'order']) {
      query[method] = jest.fn(() => query);
    }
    query.or = or.mockImplementation(() => query);
    // Deux tris successifs, puis la réponse : la requête est elle-même attendue.
    const thenable = Object.assign(
      Promise.resolve({ data: [], error: null }),
      query,
    );
    query.order.mockImplementation(() => thenable);
    thenable.order = query.order;
    Object.defineProperty(service, 'client', { value: query });

    await service.searchModels(hostile);

    expect(or).toHaveBeenCalledWith(
      `modele_name.ilike.${quoted},modele_alias.ilike.${quoted}`,
    );
  });
});

describe('VehicleBrandsService.getBrandByAlias — panne ≠ introuvable', () => {
  let service: VehicleBrandsService;
  let cache: VehicleCacheService;
  let callRpc: jest.Mock;

  beforeEach(() => {
    cache = passThroughCache();
    service = new VehicleBrandsService(cache, noGate);
    callRpc = jest.fn();
    (service as unknown as { callRpc: jest.Mock }).callRpc = callRpc;
  });

  it('rend la marque trouvée, lue par la fonction de lecture gouvernée', async () => {
    const brand = { marque_id: 140, marque_alias: 'renault' };
    callRpc.mockResolvedValue({ data: [brand], error: null });

    await expect(service.getBrandByAlias('Renault')).resolves.toBe(brand);

    const [rpcName, params, , read] = callRpc.mock.calls[0];
    expect(rpcName).toBe('get_vehicle_api_brands');
    expect(params).toEqual({});
    expect(read.get).toBe(true);
    expect(recordRefine(read.refine)).toEqual([
      'select("*")',
      'eq("marque_alias","renault")',
      'eq("marque_display",1)',
      'limit(2)',
    ]);
  });

  it('rend null quand aucune marque affichée ne porte cet alias', async () => {
    callRpc.mockResolvedValue({ data: [], error: null });

    await expect(service.getBrandByAlias('inconnue')).resolves.toBeNull();
  });

  it('rend null quand plusieurs marques portent cet alias', async () => {
    callRpc.mockResolvedValue({
      data: [{ marque_id: 1 }, { marque_id: 2 }],
      error: null,
    });

    await expect(service.getBrandByAlias('doublon')).resolves.toBeNull();
  });

  it('lève une erreur de lecture au lieu de la rendre comme une absence', async () => {
    const denied = { code: '42501', message: 'permission denied' };
    callRpc.mockResolvedValue({
      data: null,
      error: new SupabaseRpcError(denied),
    });

    await expect(service.getBrandByAlias('renault')).rejects.toBe(denied);
  });

  it('laisse remonter une exception du client', async () => {
    const down = new Error('fetch failed');
    callRpc.mockRejectedValue(down);

    await expect(service.getBrandByAlias('renault')).rejects.toBe(down);
  });

  it('ne lit pas la base pour un alias vide', async () => {
    await expect(service.getBrandByAlias('  ')).resolves.toBeNull();
    expect(cache.getOrSet).not.toHaveBeenCalled();
    expect(callRpc).not.toHaveBeenCalled();
  });
});
