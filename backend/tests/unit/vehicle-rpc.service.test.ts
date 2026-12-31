/**
 * VehicleRpcService Unit Tests — ADR-016 Phase 2
 *
 * Tests the single-path cache-first architecture :
 *   - Redis L1 (1h TTL) devant la DB
 *   - DB cache (__vehicle_page_cache) via get_vehicle_page_data_cached RPC
 *   - Timeout unique 2000ms (couvre le rebuild on-miss)
 *   - Plus de stale fallback, plus de timeout adaptatif, plus de flag
 *
 * @see backend/src/modules/vehicles/services/vehicle-rpc.service.ts
 */
import { Test, TestingModule } from '@nestjs/testing';
import { VehicleRpcService } from '../../src/modules/vehicles/services/vehicle-rpc.service';
import { CacheService } from '@cache/cache.service';
import { RpcGateService } from '@security/rpc-gate/rpc-gate.service';
import { ConfigService } from '@nestjs/config';
import { DomainNotFoundException } from '@common/exceptions';

describe('VehicleRpcService', () => {
  let service: VehicleRpcService;

  const mockCacheService = {
    get: jest.fn(),
    set: jest.fn().mockResolvedValue(undefined),
    del: jest.fn().mockResolvedValue(undefined),
  };

  const mockRpcGate = {
    check: jest.fn().mockReturnValue({ allowed: true }),
  };

  const mockConfigService = {
    get: jest.fn((_key: string, defaultValue?: any) => defaultValue),
  };

  const mockShadowObservatory = {
    observe: jest.fn(),
  };

  beforeEach(async () => {
    jest.clearAllMocks();

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        VehicleRpcService,
        { provide: CacheService, useValue: mockCacheService },
        { provide: RpcGateService, useValue: mockRpcGate },
        { provide: ConfigService, useValue: mockConfigService },
        {
          provide: (
            await import('../../src/modules/seo-shadow-observatory/seo-shadow-observatory.service')
          ).SeoShadowObservatory,
          useValue: mockShadowObservatory,
        },
      ],
    }).compile();

    service = module.get<VehicleRpcService>(VehicleRpcService);
  });

  // ═══════════════════════════════════════════════════════════════
  // TEST 1: Cache key v2 (ADR-016 Phase 2)
  // ═══════════════════════════════════════════════════════════════
  it('should generate correct cache key v2 for vehicle type', () => {
    const cacheKey = service['getCacheKey'](33302);
    expect(cacheKey).toBe('vehicle:rpc:v2:33302');
  });

  // ═══════════════════════════════════════════════════════════════
  // TEST 2: Cache hit returns cached data without calling RPC
  // ═══════════════════════════════════════════════════════════════
  it('should return Redis L1 cached data on hit without calling RPC', async () => {
    const cachedData = {
      vehicle: { type_id: 33302, type_name: 'Clio III Diesel' },
      gammes: [{ pg_id: 402, pg_name: 'Plaquettes de frein' }],
      success: true,
    };

    mockCacheService.get.mockResolvedValueOnce(cachedData);

    const rpcSpy = jest.spyOn(service as any, 'callRpc');

    const result = await service.getVehiclePageDataOptimized(33302);

    expect(result.vehicle).toEqual(cachedData.vehicle);
    expect(result._cache.hit).toBe(true);
    expect(mockCacheService.get).toHaveBeenCalledWith('vehicle:rpc:v2:33302');
    expect(rpcSpy).not.toHaveBeenCalled();
  });

  // ═══════════════════════════════════════════════════════════════
  // TEST 3: Cache miss routes to get_vehicle_page_data_cached
  // ═══════════════════════════════════════════════════════════════
  it('should call get_vehicle_page_data_cached RPC on L1 miss', async () => {
    mockCacheService.get.mockResolvedValueOnce(null);

    const rpcData = {
      vehicle: { type_id: 33302, type_name: 'Clio III Diesel' },
      gammes: [],
      success: true,
    };

    const rpcSpy = jest
      .spyOn(service as any, 'callRpc')
      .mockResolvedValueOnce({ data: rpcData, error: null });

    const result = await service.getVehiclePageDataOptimized(33302);

    expect(result.vehicle).toEqual(rpcData.vehicle);
    expect(result._performance.cacheHit).toBe(false);
    expect(rpcSpy).toHaveBeenCalledWith(
      'get_vehicle_page_data_cached',
      { p_type_id: 33302 },
      { source: 'api' },
    );
  });

  // ═══════════════════════════════════════════════════════════════
  // TEST 4: Vehicle not found throws DomainNotFoundException
  // ═══════════════════════════════════════════════════════════════
  it('should throw DomainNotFoundException when vehicle not found in RPC', async () => {
    mockCacheService.get.mockResolvedValueOnce(null);

    jest.spyOn(service as any, 'callRpc').mockResolvedValueOnce({
      data: { vehicle: null, success: false },
      error: null,
    });

    await expect(service.getVehiclePageDataOptimized(99999)).rejects.toThrow(
      DomainNotFoundException,
    );
  });

  // ═══════════════════════════════════════════════════════════════
  // TEST 5: TTL/timeout constants match ADR-016 Phase 2 targets
  // ═══════════════════════════════════════════════════════════════
  it('should expose single-path timeout constants', () => {
    // Redis L1 TTL: 1 heure (TecDoc sync quotidien)
    expect(service['CACHE_TTL_SECONDS']).toBe(3600);
    // Timeout unique RPC: 2s (cache hit <10ms, rebuild on-miss ~4s)
    expect(service['RPC_TIMEOUT_MS']).toBe(2000);
    // Overlay R8: 500ms (SEO bonus non-bloquant)
    expect(service['R8_TIMEOUT_MS']).toBe(500);
    // Les constantes adaptatives ont été supprimées (ADR-016 Phase 2)
    expect(service['RPC_COLD_TIMEOUT_MS']).toBeUndefined();
    expect(service['STALE_TTL_SECONDS']).toBeUndefined();
  });

  // ═══════════════════════════════════════════════════════════════
  // TEST 6: Redis L1 is populated after successful RPC
  // ═══════════════════════════════════════════════════════════════
  it('should persist result to Redis L1 after successful RPC', async () => {
    mockCacheService.get.mockResolvedValueOnce(null);

    const rpcData = { vehicle: { type_id: 33302 }, success: true };
    jest
      .spyOn(service as any, 'callRpc')
      .mockResolvedValueOnce({ data: rpcData, error: null });

    await service.getVehiclePageDataOptimized(33302);

    // Attente micro pour laisser la promesse non-bloquante .set() s'exécuter
    await new Promise((resolve) => setImmediate(resolve));

    expect(mockCacheService.set).toHaveBeenCalled();
    const call = mockCacheService.set.mock.calls[0];
    expect(call[0]).toBe('vehicle:rpc:v2:33302');
    expect(call[2]).toBe(3600); // TTL 1h
  });

  // ═══════════════════════════════════════════════════════════════
  // TEST 7: RPC error propagates (no stale fallback anymore)
  // ═══════════════════════════════════════════════════════════════
  it('should propagate RPC error (no stale fallback in Phase 2)', async () => {
    mockCacheService.get.mockResolvedValue(null);

    jest
      .spyOn(service as any, 'callRpc')
      .mockRejectedValueOnce(new Error('DB_DOWN'));

    await expect(service.getVehiclePageDataOptimized(33302)).rejects.toThrow(
      'DB_DOWN',
    );
  });

  // ═══════════════════════════════════════════════════════════════
  // getR8Content — repli observable : erreur ≠ aucune ligne
  // ═══════════════════════════════════════════════════════════════
  describe('getR8Content — repli observable', () => {
    interface PostgrestLikeError {
      code: string;
      message: string;
      details: string | null;
      hint: string | null;
    }

    /**
     * Faux client PostgREST en mémoire : chaque filtre renvoie le builder,
     * `maybeSingle()` résout comme postgrest-js (jamais de rejet) avec la
     * première ligne restante ou l'erreur fournie. `pending` = requête qui ne
     * répond jamais (cas timeout).
     */
    const usePostgrest = (opts: {
      rows?: Array<Record<string, unknown>>;
      error?: PostgrestLikeError;
      pending?: boolean;
    }) => {
      const builder = {
        select: () => builder,
        eq: () => builder,
        in: () => builder,
        filter: () => builder,
        order: () => builder,
        limit: () => builder,
        maybeSingle: () =>
          opts.pending
            ? new Promise(() => undefined)
            : Promise.resolve(
                opts.error
                  ? { data: null, error: opts.error }
                  : { data: opts.rows?.[0] ?? null, error: null },
              ),
      };
      const from = jest.fn().mockReturnValue(builder);
      Object.defineProperty(service, 'client', { get: () => ({ from }) });
      return from;
    };

    const spyLogger = () => ({
      warn: jest.spyOn(service['logger'], 'warn').mockImplementation(),
      error: jest.spyOn(service['logger'], 'error').mockImplementation(),
      log: jest.spyOn(service['logger'], 'log').mockImplementation(),
    });

    it('aucune ligne : renvoie null sans aucun log', async () => {
      const from = usePostgrest({ rows: [] });
      const logger = spyLogger();

      await expect(service.getR8Content(19053)).resolves.toBeNull();

      expect(from).toHaveBeenCalledWith('__seo_r8_pages');
      expect(logger.warn).not.toHaveBeenCalled();
      expect(logger.error).not.toHaveBeenCalled();
      expect(logger.log).not.toHaveBeenCalled();
    });

    it.each([
      {
        code: '42501',
        message: 'permission denied for table __seo_r8_pages',
        details: null,
        hint: null,
      },
      {
        code: '42703',
        message: 'column __seo_r8_pages.diversity_score does not exist',
        details: null,
        hint: null,
      },
    ])(
      'erreur PostgREST $code : renvoie null ET journalise code, message, typeId',
      async (pgError) => {
        usePostgrest({ error: pgError });
        const logger = spyLogger();

        await expect(service.getR8Content(19053)).resolves.toBeNull();

        expect(logger.warn).toHaveBeenCalledTimes(1);
        const line = String(logger.warn.mock.calls[0][0]);
        expect(line).toContain('R8 overlay error');
        expect(line).toContain('19053');
        expect(line).toContain(`code=${pgError.code}`);
        expect(line).toContain(pgError.message);
        expect(line).not.toContain('timeout');
      },
    );

    it('erreur réseau sans code (postgrest-js code vide) : journalisée avec code=?', async () => {
      usePostgrest({
        error: {
          code: '',
          message: 'TypeError: fetch failed',
          details: null,
          hint: null,
        },
      });
      const logger = spyLogger();

      await expect(service.getR8Content(33302)).resolves.toBeNull();

      expect(logger.warn).toHaveBeenCalledTimes(1);
      const line = String(logger.warn.mock.calls[0][0]);
      expect(line).toContain('code=?');
      expect(line).toContain('TypeError: fetch failed');
      expect(line).toContain('33302');
    });

    it('timeout : conserve son warn dédié, sans le journaliser comme erreur', async () => {
      jest.useFakeTimers();
      try {
        usePostgrest({ pending: true });
        const logger = spyLogger();

        const pending = service.getR8Content(19053);
        jest.advanceTimersByTime(500);

        await expect(pending).resolves.toBeNull();
        expect(logger.warn).toHaveBeenCalledTimes(1);
        const line = String(logger.warn.mock.calls[0][0]);
        expect(line).toContain('R8 overlay timeout');
        expect(line).not.toContain('R8 overlay error');
      } finally {
        jest.useRealTimers();
      }
    });
  });

  // ═══════════════════════════════════════════════════════════════
  // TEST 8: invalidateCache removes L1 Redis entry
  // ═══════════════════════════════════════════════════════════════
  it('should invalidate Redis L1 cache for a type_id', async () => {
    await service.invalidateCache(33302);
    expect(mockCacheService.del).toHaveBeenCalledWith('vehicle:rpc:v2:33302');
  });
  describe('getR8Content', () => {
    interface R8Row {
      type_id: string;
      seo_decision: string;
      diversity_score: number;
      h1: string;
      meta_title: string;
      meta_description: string;
      rendered_json: Record<string, unknown>;
    }

    const block = {
      id: 'b1',
      type: 'vehicle_identity',
      title: 'Identité',
      renderedText: 'texte',
      specificityWeight: 0.7,
    };

    const row = (over: Partial<R8Row>): R8Row => ({
      type_id: '19053',
      seo_decision: 'INDEX',
      diversity_score: 80,
      h1: 'h1',
      meta_title: 'meta title',
      meta_description: 'meta description',
      rendered_json: { blocks: [block] },
      ...over,
    });

    /**
     * Faux client PostgREST sur des lignes en mémoire : n'honore que les
     * opérateurs utilisés par getR8Content, et échoue sur tout autre filtre.
     * `rendered_json->blocks not.is null` suit la sémantique SQL : la clé
     * `blocks` absente donne SQL NULL, donc la ligne est exclue.
     */
    const useRows = (rows: R8Row[]) => {
      let current = [...rows];
      const builder = {
        select: () => builder,
        eq: (col: keyof R8Row, val: unknown) => {
          current = current.filter((r) => r[col] === val);
          return builder;
        },
        in: (col: keyof R8Row, vals: unknown[]) => {
          current = current.filter((r) => vals.includes(r[col]));
          return builder;
        },
        filter: (col: string, op: string, val: unknown) => {
          if (
            col !== 'rendered_json->blocks' ||
            op !== 'not.is' ||
            val !== null
          ) {
            throw new Error(`filtre non simulé : ${col} ${op} ${String(val)}`);
          }
          current = current.filter((r) => 'blocks' in r.rendered_json);
          return builder;
        },
        order: (col: keyof R8Row, opts: { ascending: boolean }) => {
          current.sort((a, b) =>
            opts.ascending
              ? Number(a[col]) - Number(b[col])
              : Number(b[col]) - Number(a[col]),
          );
          return builder;
        },
        limit: (n: number) => {
          current = current.slice(0, n);
          return builder;
        },
        maybeSingle: () =>
          Promise.resolve({ data: current[0] ?? null, error: null }),
      };
      const from = jest.fn().mockReturnValue(builder);
      Object.defineProperty(service, 'client', { get: () => ({ from }) });
      return from;
    };

    it('ne sert pas une ligne REVIEW_REQUIRED, même avec des blocs (cas 19053 : INDEX sans blocs + REVIEW avec blocs)', async () => {
      const from = useRows([
        row({
          seo_decision: 'INDEX',
          diversity_score: 88,
          rendered_json: { sections: [] },
        }),
        row({ seo_decision: 'REVIEW_REQUIRED', diversity_score: 58.38 }),
      ]);

      await expect(service.getR8Content(19053)).resolves.toBeNull();
      expect(from).toHaveBeenCalledWith('__seo_r8_pages');
    });

    it('sert la ligne INDEX avec blocs de plus forte diversité', async () => {
      useRows([
        row({
          seo_decision: 'REVIEW_REQUIRED',
          diversity_score: 95,
          meta_title: 'review',
        }),
        row({
          seo_decision: 'INDEX',
          diversity_score: 72,
          meta_title: 'index faible',
        }),
        row({
          seo_decision: 'INDEX',
          diversity_score: 81,
          meta_title: 'index fort',
        }),
      ]);

      await expect(service.getR8Content(19053)).resolves.toEqual({
        h1: 'h1',
        metaTitle: 'index fort',
        metaDescription: 'meta description',
        blocks: [block],
        seoDecision: 'INDEX',
        diversityScore: 81,
      });
    });

    it('ne sert pas une ligne INDEX sans blocs', async () => {
      useRows([
        row({
          seo_decision: 'INDEX',
          rendered_json: { sections: [], categoryRanking: [] },
        }),
      ]);

      await expect(service.getR8Content(19053)).resolves.toBeNull();
    });
  });

  // ═══════════════════════════════════════════════════════════════
  // resolveRemappedTypeId — ancien numéro TecDoc (>= 100000) → nouveau véhicule
  // ═══════════════════════════════════════════════════════════════
  describe('resolveRemappedTypeId', () => {
    const remapRow = {
      new_id: 12345,
      type_alias: '1-5-dci',
      type_name: '1.5 dCi',
      modele_alias: 'clio-iii',
      modele_id: 140004,
      marque_alias: 'renault',
      marque_id: 140,
    };

    it('rend le nouveau véhicule complet depuis la seule RPC et le met en cache 24 h', async () => {
      mockCacheService.get.mockResolvedValueOnce(null);
      const rpcSpy = jest
        .spyOn(service as any, 'callRpc')
        .mockResolvedValueOnce({ data: [remapRow], error: null });

      const result = await service.resolveRemappedTypeId(123456);

      expect(result).toEqual({
        newId: 12345,
        canonicalUrl:
          '/constructeurs/renault-140/clio-iii-140004/1-5-dci-12345.html',
        marqueAlias: 'renault',
        marqueId: 140,
        modeleAlias: 'clio-iii',
        modeleId: 140004,
        typeAlias: '1-5-dci',
        typeName: '1.5 dCi',
      });
      expect(rpcSpy).toHaveBeenCalledTimes(1);
      expect(rpcSpy).toHaveBeenCalledWith(
        'resolve_type_id_remap',
        { p_old_id: 123456 },
        { source: 'api' },
      );
      expect(mockCacheService.set).toHaveBeenCalledWith(
        'remap:type:v2:123456',
        result,
        86400,
      );
    });

    it("garde l'alias brut de la base : canonicalUrl seul applique le repli sur le nom", async () => {
      mockCacheService.get.mockResolvedValueOnce(null);
      jest.spyOn(service as any, 'callRpc').mockResolvedValueOnce({
        data: [{ ...remapRow, type_alias: null }],
        error: null,
      });

      const result = await service.resolveRemappedTypeId(123456);

      expect(result).toMatchObject({
        typeAlias: null,
        typeName: '1.5 dCi',
        canonicalUrl:
          '/constructeurs/renault-140/clio-iii-140004/1-5-dci-12345.html',
      });
    });

    it("une erreur de la RPC est levée : jamais « pas de correspondance », rien en cache", async () => {
      mockCacheService.get.mockResolvedValueOnce(null);
      const rpcError = new Error('statement timeout');
      jest
        .spyOn(service as any, 'callRpc')
        .mockResolvedValueOnce({ data: null, error: rpcError });

      await expect(service.resolveRemappedTypeId(123456)).rejects.toBe(
        rpcError,
      );
      expect(mockCacheService.set).not.toHaveBeenCalled();
    });

    it('aucune ligne : null, sans mise en cache', async () => {
      mockCacheService.get.mockResolvedValueOnce(null);
      jest
        .spyOn(service as any, 'callRpc')
        .mockResolvedValueOnce({ data: [], error: null });

      await expect(service.resolveRemappedTypeId(123456)).resolves.toBeNull();
      expect(mockCacheService.set).not.toHaveBeenCalled();
    });

    it('numéro < 100000 : null sans lecture du cache ni de la base', async () => {
      const rpcSpy = jest.spyOn(service as any, 'callRpc');

      await expect(service.resolveRemappedTypeId(99999)).resolves.toBeNull();
      expect(mockCacheService.get).not.toHaveBeenCalled();
      expect(rpcSpy).not.toHaveBeenCalled();
    });

    it('cache présent : rendu tel quel, sans appel de la RPC', async () => {
      const cached = {
        newId: 12345,
        canonicalUrl:
          '/constructeurs/renault-140/clio-iii-140004/1-5-dci-12345.html',
        marqueAlias: 'renault',
        marqueId: 140,
        modeleAlias: 'clio-iii',
        modeleId: 140004,
        typeAlias: '1-5-dci',
        typeName: '1.5 dCi',
      };
      mockCacheService.get.mockResolvedValueOnce(cached);
      const rpcSpy = jest.spyOn(service as any, 'callRpc');

      await expect(service.resolveRemappedTypeId(123456)).resolves.toEqual(
        cached,
      );
      expect(mockCacheService.get).toHaveBeenCalledWith('remap:type:v2:123456');
      expect(rpcSpy).not.toHaveBeenCalled();
    });
  });
});
