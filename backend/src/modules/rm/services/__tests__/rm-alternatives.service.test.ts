// backend/src/modules/rm/services/__tests__/rm-alternatives.service.test.ts

// SupabaseBaseService check les env vars dans son constructor. En test on
// court-circuite avec un stub minimal (canon, cf. rm-builder-seo-shadow.test.ts).
process.env.SUPABASE_URL = process.env.SUPABASE_URL || 'http://localhost:54321';
process.env.SUPABASE_SERVICE_KEY =
  process.env.SUPABASE_SERVICE_KEY || 'test-service-key';
process.env.SUPABASE_SERVICE_ROLE_KEY =
  process.env.SUPABASE_SERVICE_ROLE_KEY || 'test-service-role-key';

import { ServiceUnavailableException } from '@nestjs/common';
import { RmController } from '../../controllers/rm.controller';
import { RmAlternativesService } from '../rm-alternatives.service';
import type { CacheService } from '@cache/cache.service';
import { CACHE_STRATEGIES } from '../../../../config/cache-ttl.config';

/**
 * Pattern test : instanciation directe + mock `callRpc` (méthode héritée).
 * Service refactor canon : 1 appel RPC `get_soft_404_alternatives`, le
 * ranking vit dans Postgres SECURITY DEFINER (bypass RLS, ADR-076).
 *
 * Contrat de cache (A2, 2026-09-02) :
 *   - clé `alt:v5:g{génération}:{type_id}:{pg_id}` — SANS `limit`
 *     (cardinalité = type×pg) ; génération = jeton Redis `cache:gen:catalog`
 *     (A3), bumpé à l'activation pricing → invalidation O(1)
 *   - la RPC est toujours appelée au `limit` canonique maximal (24) ; la
 *     réponse est tranchée côté application au `limit` demandé
 *   - le cache stocke le payload RPC brut ; etag recalculé sur la tranche
 *   - TTL succès = CACHE_STRATEGIES.RM.ALTERNATIVES (24 h), erreur = 30 s
 */
const GENERATION = 7;
const KEY = `alt:v5:g${GENERATION}:11836:3859`;
const CANONICAL_LIMIT = 24;

type CacheMock = { get: jest.Mock; set: jest.Mock; getGeneration: jest.Mock };

const vehicle = (id: number) => ({
  type_id: String(id),
  type_name: `type ${id}`,
  modele_id: 1,
  marque_id: 1,
  tier: 1,
});
const gamme = (id: number) => ({
  pg_id: id,
  pg_name: `gamme ${id}`,
  piece_count: 1,
  tier: 1,
});
const model = (id: number) => ({ modele_id: id, modele_name: `m${id}` });

// Payload "plein" tel que la RPC le rend au limit canonique : 6 véhicules,
// 8 gammes, 4 modèles (bornes internes LEAST(6,p_limit) / LEAST(8,p_limit) / 4).
const fullPayload = {
  alternativeVehicles: [1, 2, 3, 4, 5, 6].map(vehicle),
  alternativeGammes: [1, 2, 3, 4, 5, 6, 7, 8].map(gamme),
  relatedModels: [1, 2, 3, 4].map(model),
};

describe('RmAlternativesService (RPC canon)', () => {
  let service: RmAlternativesService;
  let cacheMock: CacheMock;
  let callRpcMock: jest.Mock;

  beforeEach(() => {
    cacheMock = {
      get: jest.fn(),
      set: jest.fn(),
      getGeneration: jest.fn().mockResolvedValue(GENERATION),
    };
    service = new RmAlternativesService(cacheMock as unknown as CacheService);
    callRpcMock = jest.fn();
    // Mock la méthode héritée callRpc
    (service as any).callRpc = callRpcMock;
  });

  describe('génération de cache (A3)', () => {
    it('joins while a successful payload is still being published to Redis', async () => {
      cacheMock.get.mockResolvedValue(null);
      callRpcMock.mockResolvedValue({ data: fullPayload, error: null });
      let publish!: () => void;
      cacheMock.set.mockImplementation(
        () =>
          new Promise<void>((resolve) => {
            publish = resolve;
          }),
      );
      const first = service.compute(11836, 3859, 12);
      await new Promise(setImmediate);
      const second = service.compute(11836, 3859, 3);
      await new Promise(setImmediate);
      expect(callRpcMock).toHaveBeenCalledTimes(1);
      publish();
      const results = await Promise.all([first, second]);
      expect(results.map((r) => r.alternativeVehicles.length)).toEqual([6, 3]);
    });
    it('shares a cold computation across concurrent limits until cache publication', async () => {
      cacheMock.get.mockResolvedValue(null);
      let release!: (value: unknown) => void;
      callRpcMock.mockImplementation(
        () =>
          new Promise((resolve) => {
            release = resolve;
          }),
      );
      const requests = [2, 3, 12, 24].map((limit) =>
        service.compute(11836, 3859, limit),
      );
      await new Promise(setImmediate);
      expect(callRpcMock).toHaveBeenCalledTimes(1);
      release({ data: fullPayload, error: null });
      const responses = await Promise.all(requests);
      expect(responses.map((r) => r.alternativeVehicles.length)).toEqual([
        2, 3, 6, 6,
      ]);
      expect(responses[0].etag).not.toEqual(responses[1].etag);
      expect(cacheMock.set).toHaveBeenCalledTimes(1);
    });

    it('releases failed work so a later request can recover', async () => {
      cacheMock.get.mockResolvedValue(null);
      callRpcMock.mockRejectedValueOnce(new Error('transport down'));
      const requests = [2, 12].map((limit) =>
        service.compute(11836, 3859, limit),
      );
      const outcomes = await Promise.allSettled(requests);
      expect(outcomes.every((r) => r.status === 'rejected')).toBe(true);
      expect(callRpcMock).toHaveBeenCalledTimes(1);
      callRpcMock.mockResolvedValue({ data: fullPayload, error: null });
      expect((await service.compute(11836, 3859, 12)).success).toBe(true);
      expect(callRpcMock).toHaveBeenCalledTimes(2);
    });

    it('does not join different generations or catalogue pairs', async () => {
      cacheMock.get.mockResolvedValue(null);
      const releases: Array<(value: unknown) => void> = [];
      callRpcMock.mockImplementation(
        () => new Promise((resolve) => releases.push(resolve)),
      );
      const first = service.compute(11836, 3859, 12);
      await new Promise(setImmediate);
      cacheMock.getGeneration.mockResolvedValue(GENERATION + 1);
      const next = service.compute(11836, 3859, 12);
      const other = service.compute(11836, 402, 12);
      await new Promise(setImmediate);
      expect(callRpcMock).toHaveBeenCalledTimes(3);
      releases.forEach((resolve) =>
        resolve({ data: fullPayload, error: null }),
      );
      await Promise.all([first, next, other]);
      expect(cacheMock.set.mock.calls.map(([key]) => key).sort()).toEqual([
        'alt:v5:g7:11836:3859',
        'alt:v5:g8:11836:3859',
        'alt:v5:g8:11836:402',
      ]);
    });

    it('lit la génération du périmètre catalog avant de composer la clé', async () => {
      cacheMock.get.mockResolvedValue(null);
      callRpcMock.mockResolvedValue({ data: fullPayload, error: null });

      await service.compute(11836, 3859, 12);

      expect(cacheMock.getGeneration).toHaveBeenCalledWith('catalog');
      expect(cacheMock.get).toHaveBeenCalledWith(KEY);
    });

    it('un bump (7 → 8) change la clé : les entrées g7 deviennent inatteignables sans KEYS', async () => {
      cacheMock.get.mockResolvedValue(null);
      callRpcMock.mockResolvedValue({ data: fullPayload, error: null });

      await service.compute(11836, 3859, 12);
      cacheMock.getGeneration.mockResolvedValue(GENERATION + 1);
      await service.compute(11836, 3859, 12);

      expect(cacheMock.get).toHaveBeenNthCalledWith(1, 'alt:v5:g7:11836:3859');
      expect(cacheMock.get).toHaveBeenNthCalledWith(2, 'alt:v5:g8:11836:3859');
    });
  });

  describe('compute() — clé et limit canonique', () => {
    it('la clé de cache ne contient pas le limit (cardinalité type×pg)', async () => {
      cacheMock.get!.mockResolvedValue(null);
      callRpcMock.mockResolvedValue({ data: fullPayload, error: null });

      await service.compute(11836, 3859, 3);
      await service.compute(11836, 3859, 12);

      expect(cacheMock.get).toHaveBeenNthCalledWith(1, KEY);
      expect(cacheMock.get).toHaveBeenNthCalledWith(2, KEY);
    });

    it('appelle la RPC au limit canonique (24), quel que soit le limit demandé', async () => {
      cacheMock.get!.mockResolvedValue(null);
      callRpcMock.mockResolvedValue({ data: fullPayload, error: null });

      await service.compute(11836, 3859, 3);

      expect(callRpcMock).toHaveBeenCalledWith(
        'get_soft_404_alternatives',
        { p_type_id: 11836, p_pg_id: 3859, p_limit: CANONICAL_LIMIT },
        { source: 'api' },
      );
    });

    it('écrit le payload RPC brut dans le cache avec le TTL RM.ALTERNATIVES', async () => {
      cacheMock.get!.mockResolvedValue(null);
      callRpcMock.mockResolvedValue({ data: fullPayload, error: null });

      await service.compute(11836, 3859, 12);

      expect(cacheMock.set).toHaveBeenCalledWith(
        KEY,
        JSON.stringify(fullPayload),
        CACHE_STRATEGIES.RM.ALTERNATIVES.ttl,
      );
      expect(CACHE_STRATEGIES.RM.ALTERNATIVES.ttl).toBe(86400);
    });
  });

  describe('compute() — tranche au limit demandé', () => {
    it('tranche vehicles et gammes au limit demandé, relatedModels inchangé', async () => {
      cacheMock.get!.mockResolvedValue(null);
      callRpcMock.mockResolvedValue({ data: fullPayload, error: null });

      const result = await service.compute(11836, 3859, 3);

      expect(result.alternativeVehicles).toHaveLength(3);
      expect(result.alternativeGammes).toHaveLength(3);
      expect(result.relatedModels).toHaveLength(4);
      expect((result.alternativeVehicles[0] as any).type_id).toBe('1');
      expect((result.alternativeVehicles[2] as any).type_id).toBe('3');
    });

    it('un limit ≥ aux bornes internes (6/8) rend le payload complet', async () => {
      cacheMock.get!.mockResolvedValue(null);
      callRpcMock.mockResolvedValue({ data: fullPayload, error: null });

      const result = await service.compute(11836, 3859, 12);

      expect(result.alternativeVehicles).toHaveLength(6);
      expect(result.alternativeGammes).toHaveLength(8);
      expect(result.relatedModels).toHaveLength(4);
    });

    it('sert une tranche correcte depuis une entrée de cache brute (cache hit)', async () => {
      cacheMock.get!.mockResolvedValue(JSON.stringify(fullPayload));

      const result = await service.compute(11836, 3859, 2);

      expect(callRpcMock).not.toHaveBeenCalled();
      expect(result.success).toBe(true);
      expect(result.version).toBe('v2');
      expect(result.alternativeVehicles).toHaveLength(2);
      expect(result.alternativeGammes).toHaveLength(2);
      expect(result.relatedModels).toHaveLength(4);
    });

    it("l'etag est calculé sur la tranche : deux limits ≠ deux etags, même entrée", async () => {
      cacheMock.get!.mockResolvedValue(JSON.stringify(fullPayload));

      const r3 = await service.compute(11836, 3859, 3);
      const r12 = await service.compute(11836, 3859, 12);
      const r12bis = await service.compute(11836, 3859, 12);

      expect(r3.etag).toMatch(/^sha256-[0-9a-f]{64}$/);
      expect(r3.etag).not.toEqual(r12.etag);
      expect(r12.etag).toEqual(r12bis.etag);
    });
  });

  describe('compute() — chemin erreur', () => {
    it('RPC error reste indisponible au premier appel et depuis le cache court', async () => {
      cacheMock.get!.mockResolvedValue(null);
      callRpcMock.mockResolvedValue({
        data: null,
        error: { message: 'permission denied', name: 'SupabaseRpcError' },
      });

      await expect(service.compute(11836, 3859, 12)).rejects.toBeInstanceOf(
        ServiceUnavailableException,
      );
      expect(cacheMock.set).toHaveBeenCalledWith(KEY, expect.any(String), 30);
      cacheMock.get.mockResolvedValue(cacheMock.set.mock.calls[0][1]);
      await expect(service.compute(11836, 3859, 12)).rejects.toBeInstanceOf(
        ServiceUnavailableException,
      );
      expect(callRpcMock).toHaveBeenCalledTimes(1);
      // After expiry the same request recovers from the real RPC result.
      cacheMock.get.mockResolvedValue(null);
      callRpcMock.mockResolvedValue({ data: fullPayload, error: null });
      expect(
        (await service.compute(11836, 3859, 12)).alternativeGammes,
      ).toHaveLength(8);
    });

    it('auth failure (Invalid API key) is logged at ERROR not WARN', async () => {
      cacheMock.get!.mockResolvedValue(null);
      callRpcMock.mockResolvedValue({
        data: null,
        error: { message: 'Invalid API key', name: 'SupabaseRpcError' },
      });
      const errorSpy = jest
        .spyOn((service as any).logger, 'error')
        .mockImplementation(() => {});
      const warnSpy = jest
        .spyOn((service as any).logger, 'warn')
        .mockImplementation(() => {});

      await expect(service.compute(11836, 3859, 12)).rejects.toBeInstanceOf(
        ServiceUnavailableException,
      );

      expect(errorSpy).toHaveBeenCalledTimes(1);
      expect(warnSpy).not.toHaveBeenCalled();
      expect(errorSpy.mock.calls[0][0]).toMatch(/Invalid API key/);
    });

    it.each([
      null,
      {},
      { alternativeVehicles: [], alternativeGammes: null, relatedModels: [] },
    ])(
      'payload RPC invalide %# : jamais stocké comme succès 24h',
      async (data) => {
        callRpcMock.mockResolvedValue({ data, error: null });
        await expect(service.compute(11836, 3859, 12)).rejects.toBeInstanceOf(
          ServiceUnavailableException,
        );
        expect(cacheMock.set).toHaveBeenCalledWith(KEY, expect.any(String), 30);
      },
    );

    it('le contrôleur propage une indisponibilité sans divulguer la cause interne', async () => {
      callRpcMock.mockRejectedValue(new Error('internal-rpc-secret-detail'));
      const controller = new RmController(
        {} as never,
        service,
        {} as never,
        {} as never,
      );
      await expect(
        controller.getAlternatives(3859, 11836, 12),
      ).rejects.toMatchObject({
        status: 503,
        message: 'Alternatives temporairement indisponibles',
      });
    });

    it('un vrai résultat vide reste un succès, y compris depuis le cache', async () => {
      const empty = {
        alternativeVehicles: [],
        alternativeGammes: [],
        relatedModels: [],
      };
      callRpcMock.mockResolvedValue({ data: empty, error: null });
      const controller = new RmController(
        {} as never,
        service,
        {} as never,
        {} as never,
      );
      expect(await controller.getAlternatives(3859, 11836, 12)).toMatchObject({
        success: true,
        ...empty,
      });
      cacheMock.get.mockResolvedValue(cacheMock.set.mock.calls[0][1]);
      expect(await controller.getAlternatives(3859, 11836, 12)).toMatchObject({
        success: true,
        ...empty,
      });
      expect(callRpcMock).toHaveBeenCalledTimes(1);
    });

    it('une entrée de cache illisible est ignorée et recalculée', async () => {
      cacheMock.get!.mockResolvedValue('{not-json');
      callRpcMock.mockResolvedValue({ data: fullPayload, error: null });
      jest.spyOn((service as any).logger, 'warn').mockImplementation(() => {});

      const result = await service.compute(11836, 3859, 12);

      expect(callRpcMock).toHaveBeenCalledTimes(1);
      expect(result.alternativeVehicles).toHaveLength(6);
    });
  });

  describe('compute() — propagation', () => {
    it('propage le payload RPC (vehicles/gammes/relatedModels)', async () => {
      cacheMock.get!.mockResolvedValue(null);
      callRpcMock.mockResolvedValue({
        data: {
          alternativeVehicles: [
            {
              type_id: '11838',
              type_name: '530 d',
              modele_id: 33053,
              marque_id: 33,
              tier: 1,
            },
          ],
          alternativeGammes: [
            {
              pg_id: 3860,
              pg_name: 'Disques arrière',
              piece_count: 42,
              tier: 3,
            },
          ],
          relatedModels: [],
        },
        error: null,
      });

      const result = await service.compute(11836, 3859, 12);

      expect(result.alternativeVehicles).toHaveLength(1);
      expect((result.alternativeVehicles[0] as any).tier).toBe(1);
      expect(result.alternativeGammes).toHaveLength(1);
    });

    it('produit un etag sha256-stable pour une même tranche (cache miss)', async () => {
      cacheMock.get!.mockResolvedValue(null);
      callRpcMock.mockResolvedValue({ data: fullPayload, error: null });

      const r1 = await service.compute(11836, 3859, 12);
      const r2 = await service.compute(11836, 3859, 12);

      expect(r1.etag).toMatch(/^sha256-[0-9a-f]{64}$/);
      expect(r1.etag).toEqual(r2.etag);
    });
  });

  describe('canonicalize()', () => {
    it('produit un JSON canonical (clés triées) avant hashing', () => {
      const a = service.canonicalize({ b: 1, a: 2 });
      const b = service.canonicalize({ a: 2, b: 1 });
      expect(a).toEqual(b);
    });

    it('handles arrays, objects, primitives, null', () => {
      expect(service.canonicalize(null)).toBe('null');
      expect(service.canonicalize(42)).toBe('42');
      expect(service.canonicalize('x')).toBe('"x"');
      expect(service.canonicalize([3, 1, 2])).toBe('[3,1,2]');
      expect(service.canonicalize({ z: 0, a: { b: 1 } })).toBe(
        '{"a":{"b":1},"z":0}',
      );
    });
  });
});
