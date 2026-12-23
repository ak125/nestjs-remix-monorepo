// backend/src/modules/rm/services/__tests__/rm-builder-page-v2-cache.test.ts

process.env.SUPABASE_URL = process.env.SUPABASE_URL || 'http://localhost:54321';
process.env.SUPABASE_SERVICE_KEY =
  process.env.SUPABASE_SERVICE_KEY || 'test-service-key';
process.env.SUPABASE_SERVICE_ROLE_KEY =
  process.env.SUPABASE_SERVICE_ROLE_KEY || 'test-service-role-key';

import {
  RmBuilderService,
  PAGE_V2_CANONICAL_LIMIT,
} from '../rm-builder.service';
import type { CacheService } from '@cache/cache.service';
import { CACHE_STRATEGIES } from '../../../../config/cache-ttl.config';

/**
 * Contrat de cache de `getPageCompleteV2` (A2, 2026-09-02).
 *
 * Défaut corrigé : le cache n'était écrit que si `count > 0`, donc chaque
 * couple gamme×véhicule sans produit (la population soft-404) rejouait la
 * RPC `rm_get_page_complete_v2` (~280 ms) à chaque requête, pour toujours.
 *
 * Nouveau contrat, aligné sur `classifyPageV2Result` × `count` :
 *   - 'ok' et count > 0 → cache, TTL RM.PAGE_V2 (1 h)
 *   - 'ok' et count = 0 → cache, TTL RM.PAGE_V2_EMPTY (15 min) — forme réelle
 *                         d'un couple existant sans produit (RPC success:true)
 *   - 'empty'           → cache, TTL RM.PAGE_V2_EMPTY (15 min)
 *   - 'not_found' → jamais mis en cache
 *   - 'error'     → jamais mis en cache (mettre une erreur RPC en cache
 *                   comme « vide » = incident 2026-05-19)
 *   - limit ≠ canonique (200) → contourne le cache (lecture ET écriture) :
 *     `count`/`filters`/`minPrice` dépendent du limit, on ne tranche pas.
 */
const GENERATION = 7;
// Clé A3 : `{prefix}{keyVersion}:g{génération}:{gamme}:{véhicule}` — la
// génération vient de Redis `cache:gen:catalog` (bump à l'activation pricing).
const KEY = `rm:page-v2:v2:g${GENERATION}:402:100413`;

type CacheMock = {
  isOffline?: boolean;
  get: jest.Mock;
  set: jest.Mock;
  getGeneration: jest.Mock;
};

function buildService(cache: CacheMock) {
  const dummy = {} as never;
  const service = new RmBuilderService(
    cache as unknown as CacheService,
    dummy, // SeoTemplateService — branche SEO non exercée (pas de seo_raw)
    dummy, // RpcGateService — callRpc est mocké
    dummy, // SeoShadowObservatory
  );
  const callRpc = jest.fn();
  (service as any).callRpc = callRpc;
  return { service, callRpc };
}

const okResult = {
  success: true,
  products: [{ id: 1 }],
  count: 1,
  minPrice: 10,
  grouped_pieces: [],
  vehicleInfo: {},
  gamme: {},
  seo: {},
  oemRefs: [],
  crossSelling: [],
  filters: { brands: [], qualities: [], sides: [], price_range: {} },
  validation: {},
  duration_ms: 0,
};

const emptyResult = { ...okResult, success: false, products: [], count: 0 };

describe('RmBuilderService.getPageCompleteV2 — contrat de cache', () => {
  let cache: CacheMock;

  beforeEach(() => {
    cache = {
      get: jest.fn().mockResolvedValue(null),
      set: jest.fn(),
      getGeneration: jest.fn().mockResolvedValue(GENERATION),
    };
  });

  it('pendant la reconnexion, lit la RPC sans attendre Redis ni écrire une clé de secours', async () => {
    cache.isOffline = true;
    const { service, callRpc } = buildService(cache);
    callRpc.mockImplementation(async () => {
      cache.isOffline = false;
      return { data: { ...okResult }, error: null };
    });
    const params = { gamme_id: 402, vehicle_id: 100413 };
    expect((await service.getPageCompleteV2(params)).success).toBe(true);
    expect(cache.getGeneration).not.toHaveBeenCalled();
    expect(cache.get).not.toHaveBeenCalled();
    expect(cache.set).not.toHaveBeenCalled();
    await service.getPageCompleteV2(params);
    expect(cache.get).toHaveBeenCalledWith(KEY);
  });

  it('ne met pas de lecture en attente si la connexion tombe pendant la résolution de génération', async () => {
    const { service, callRpc } = buildService(cache);
    cache.getGeneration.mockImplementation(async () => {
      cache.isOffline = true;
      return 0;
    });
    callRpc.mockResolvedValue({ data: { ...okResult }, error: null });
    await service.getPageCompleteV2({ gamme_id: 402, vehicle_id: 100413 });
    expect(callRpc).toHaveBeenCalledTimes(1);
    expect(cache.get).not.toHaveBeenCalled();
    expect(cache.set).not.toHaveBeenCalled();
  });

  it('exporte le limit canonique = 200 (défaut du contrôleur et du loader R2)', () => {
    expect(PAGE_V2_CANONICAL_LIMIT).toBe(200);
  });

  it('lit la génération du périmètre catalog et compose la clé versionnée (A3)', async () => {
    const { service, callRpc } = buildService(cache);
    callRpc.mockResolvedValue({ data: okResult, error: null });

    await service.getPageCompleteV2({ gamme_id: 402, vehicle_id: 100413 });

    expect(cache.getGeneration).toHaveBeenCalledWith('catalog');
    expect(cache.get).toHaveBeenCalledWith(KEY);
    expect(cache.set).toHaveBeenCalledWith(
      KEY,
      expect.objectContaining({ count: 1 }),
      CACHE_STRATEGIES.RM.PAGE_V2.ttl,
    );
  });

  it('un bump de génération (7 → 8) change la clé lue et écrite (A3)', async () => {
    const { service, callRpc } = buildService(cache);
    callRpc.mockResolvedValue({ data: okResult, error: null });

    await service.getPageCompleteV2({ gamme_id: 402, vehicle_id: 100413 });
    cache.getGeneration.mockResolvedValue(GENERATION + 1);
    await service.getPageCompleteV2({ gamme_id: 402, vehicle_id: 100413 });

    expect(cache.get).toHaveBeenNthCalledWith(1, 'rm:page-v2:v2:g7:402:100413');
    expect(cache.get).toHaveBeenNthCalledWith(2, 'rm:page-v2:v2:g8:402:100413');
  });

  it('limit non canonique : ni lecture de génération ni accès Redis (A3)', async () => {
    const { service, callRpc } = buildService(cache);
    callRpc.mockResolvedValue({ data: okResult, error: null });

    await service.getPageCompleteV2({
      gamme_id: 402,
      vehicle_id: 100413,
      limit: 50,
    });

    expect(cache.getGeneration).not.toHaveBeenCalled();
    expect(cache.get).not.toHaveBeenCalled();
    expect(cache.set).not.toHaveBeenCalled();
  });

  it("met en cache un résultat 'ok' avec le TTL RM.PAGE_V2", async () => {
    const { service, callRpc } = buildService(cache);
    callRpc.mockResolvedValue({ data: okResult, error: null });

    await service.getPageCompleteV2({ gamme_id: 402, vehicle_id: 100413 });

    expect(cache.set).toHaveBeenCalledWith(
      KEY,
      expect.objectContaining({ success: true, count: 1 }),
      CACHE_STRATEGIES.RM.PAGE_V2.ttl,
    );
    expect(CACHE_STRATEGIES.RM.PAGE_V2.ttl).toBe(3600);
  });

  it("met en cache un résultat 'empty' (0 produit) avec le TTL court RM.PAGE_V2_EMPTY", async () => {
    const { service, callRpc } = buildService(cache);
    callRpc.mockResolvedValue({ data: emptyResult, error: null });

    await service.getPageCompleteV2({ gamme_id: 402, vehicle_id: 100413 });

    expect(cache.set).toHaveBeenCalledWith(
      KEY,
      expect.objectContaining({ success: false, count: 0 }),
      CACHE_STRATEGIES.RM.PAGE_V2_EMPTY.ttl,
    );
    expect(CACHE_STRATEGIES.RM.PAGE_V2_EMPTY.ttl).toBe(900);
  });

  it('un couple vide RÉEL (RPC: success true, count 0) prend le TTL court, pas 1 h', async () => {
    // Forme observée sur DEV:3000 pour 3859×11836 (soft-404 fixture #1) :
    // rm_get_page_complete_v2 ne rend `success:false` que sur INVALID_PARAMS /
    // *_NOT_FOUND / INTERNAL_ERROR (toujours avec `error`). Un couple existant
    // sans produit est donc `success:true, count:0` → classifyPageV2Result dit
    // 'ok'. Le TTL doit suivre le COUNT, pas le seul drapeau success.
    const { service, callRpc } = buildService(cache);
    callRpc.mockResolvedValue({
      data: { ...okResult, products: [], count: 0 },
      error: null,
    });

    await service.getPageCompleteV2({ gamme_id: 3859, vehicle_id: 11836 });

    expect(cache.set).toHaveBeenCalledWith(
      'rm:page-v2:v2:g7:3859:11836',
      expect.objectContaining({ success: true, count: 0 }),
      CACHE_STRATEGIES.RM.PAGE_V2_EMPTY.ttl,
    );
  });

  it("ne met JAMAIS en cache un résultat 'error' (échec RPC)", async () => {
    const { service, callRpc } = buildService(cache);
    callRpc.mockResolvedValue({
      data: null,
      error: { message: 'connection reset' },
    });

    const result = await service.getPageCompleteV2({
      gamme_id: 402,
      vehicle_id: 100413,
    });

    expect(result.success).toBe(false);
    expect(result.error?.code).toBe('RPC_ERROR');
    expect(cache.set).not.toHaveBeenCalled();
  });

  it("ne met JAMAIS en cache un résultat 'not_found' (VEHICLE_NOT_FOUND)", async () => {
    const { service, callRpc } = buildService(cache);
    callRpc.mockResolvedValue({
      data: {
        ...emptyResult,
        error: { code: 'VEHICLE_NOT_FOUND', message: 'nope' },
      },
      error: null,
    });

    await service.getPageCompleteV2({ gamme_id: 402, vehicle_id: 100413 });

    expect(cache.set).not.toHaveBeenCalled();
  });

  it("sert une entrée 'empty' depuis le cache sans rappeler la RPC", async () => {
    cache.get = jest
      .fn()
      .mockResolvedValue({ ...emptyResult, cacheHit: false });
    const { service, callRpc } = buildService(cache);

    const result = await service.getPageCompleteV2({
      gamme_id: 402,
      vehicle_id: 100413,
    });

    expect(callRpc).not.toHaveBeenCalled();
    expect(result.cacheHit).toBe(true);
    expect(result.success).toBe(false);
    expect(result.count).toBe(0);
  });

  it("sert une entrée 'ok' depuis le cache sans rappeler la RPC", async () => {
    cache.get = jest.fn().mockResolvedValue({ ...okResult, cacheHit: false });
    const { service, callRpc } = buildService(cache);

    const result = await service.getPageCompleteV2({
      gamme_id: 402,
      vehicle_id: 100413,
    });

    expect(callRpc).not.toHaveBeenCalled();
    expect(result.cacheHit).toBe(true);
    expect(result.count).toBe(1);
  });

  it('un limit non canonique contourne le cache en lecture ET en écriture', async () => {
    const { service, callRpc } = buildService(cache);
    callRpc.mockResolvedValue({ data: okResult, error: null });

    await service.getPageCompleteV2({
      gamme_id: 402,
      vehicle_id: 100413,
      limit: 50,
    });

    expect(cache.get).not.toHaveBeenCalled();
    expect(cache.set).not.toHaveBeenCalled();
    expect(callRpc).toHaveBeenCalledWith(
      'rm_get_page_complete_v2',
      { p_gamme_id: 402, p_vehicle_id: 100413, p_limit: 50 },
      { source: 'api' },
    );
  });

  it('le limit canonique explicite (200) utilise le cache comme le défaut', async () => {
    const { service, callRpc } = buildService(cache);
    callRpc.mockResolvedValue({ data: okResult, error: null });

    await service.getPageCompleteV2({
      gamme_id: 402,
      vehicle_id: 100413,
      limit: PAGE_V2_CANONICAL_LIMIT,
    });

    expect(cache.get).toHaveBeenCalledWith(KEY);
    expect(cache.set).toHaveBeenCalledTimes(1);
  });
});

describe('RmBuilderService — migration du contrat de cache SEO R2', () => {
  it('ignore une ancienne entrée v1 potentiellement dégradée et régénère en v2', async () => {
    const degraded = {
      ...okResult,
      seo: { h1: '#Gamme# #VMarque#', description: 'fallback' },
    };
    const cache: CacheMock = {
      getGeneration: jest.fn().mockResolvedValue(GENERATION),
      get: jest.fn(async (key: string) =>
        key === `rm:page-v2:v1:g${GENERATION}:402:100413` ? degraded : null,
      ),
      set: jest.fn(),
    };
    const { service, callRpc } = buildService(cache);
    callRpc.mockResolvedValue({
      data: { ...okResult, seo: { h1: 'Plaquette de frein Renault Clio' } },
      error: null,
    });

    const result = await service.getPageCompleteV2({
      gamme_id: 402,
      vehicle_id: 100413,
    });

    expect(result.cacheHit).toBe(false);
    expect(result.seo.h1).toBe('Plaquette de frein Renault Clio');
    expect(callRpc).toHaveBeenCalledTimes(1);
    expect(cache.get).toHaveBeenCalledWith(KEY);
    expect(cache.set).toHaveBeenCalledWith(
      KEY,
      expect.objectContaining({ success: true }),
      CACHE_STRATEGIES.RM.PAGE_V2.ttl,
    );
    expect(CACHE_STRATEGIES.RM.PAGE_V2_EMPTY.keyVersion).toBe(
      CACHE_STRATEGIES.RM.PAGE_V2.keyVersion,
    );
  });
});

it('coalesces only concurrent offline canonical reads of the same vehicle and range', async () => {
  const cache = {
    isOffline: true,
    get: jest.fn(),
    set: jest.fn(),
    getGeneration: jest.fn(),
  };
  const { service, callRpc } = buildService(cache);
  callRpc.mockImplementation(async () => ({
    data: structuredClone(okResult),
    error: null,
  }));
  const read = (vehicle_id = 1, gamme_id = 7, limit = 200) =>
    service.getPageCompleteV2({ vehicle_id, gamme_id, limit });
  const [a, b] = await Promise.all([
    read(),
    read(),
    read(2),
    read(1, 8),
    read(1, 7, 10),
    read(1, 7, 10),
  ]);
  expect(callRpc).toHaveBeenCalledTimes(5);
  expect(a).toEqual(b);
  expect(a.products).not.toBe(b.products);
  callRpc.mockResolvedValueOnce({ data: null, error: { message: 'down' } });
  expect((await read()).success).toBe(false);
  expect((await read()).success).toBe(true);
  expect(callRpc).toHaveBeenCalledTimes(7);
  expect(cache.getGeneration).not.toHaveBeenCalled();
  expect(cache.set).not.toHaveBeenCalled();
});
