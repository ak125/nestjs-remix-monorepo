import {
  Controller,
  Get,
  Param,
  Post,
  Body,
  Injectable,
  Logger,
  HttpException,
  ServiceUnavailableException,
  UseGuards,
} from '@nestjs/common';
import { AuthenticatedGuard } from '@auth/authenticated.guard';
import { IsAdminGuard } from '@auth/is-admin.guard';
import { GammeResponseBuilderService } from './services';
import { GammeRpcService } from './services/gamme-rpc.service';
import { CacheService } from '@cache/cache.service';
import { R6GuideLinkPolicyService } from '../seo/services/r6-guide-link-policy.service';
import { R4ConsolidationPolicyService } from '../seo';
import { R1ProjectionDecisionService } from './services/r1-projection-decision.service';

/** Réponse construite d'une page gamme, telle qu'elle est mise en cache. */
type GammePageResponse = Awaited<
  ReturnType<GammeResponseBuilderService['buildRpcV2Response']>
>;

interface SupabaseRpcError {
  message?: string;
  details?: string;
  hint?: string;
  code?: string;
}

/**
 * 🚀 GAMME REST CONTROLLER RPC V2 - VERSION ULTRA-OPTIMISÉE
 *
 * 1 SEULE requête PostgreSQL RPC au lieu de 15+
 * Performance : ~75ms (au lieu de 680ms)
 * Gain : 9x plus rapide
 *
 * ⚡ OPTIMISATIONS CACHE:
 * - Cache Redis 1h sur données gamme
 * - Stale-while-revalidate pattern
 * - Fallback sur cache expiré si timeout
 */
@Injectable()
@Controller('api/gamme-rest')
export class GammeRestRpcV2Controller {
  private readonly logger = new Logger(GammeRestRpcV2Controller.name);

  // 🚀 LCP V9: Cache TTL for fully-built response (after JS processing)
  private readonly RESPONSE_CACHE_TTL = 3600; // 1h

  constructor(
    private readonly responseBuilder: GammeResponseBuilderService,
    private readonly rpcService: GammeRpcService,
    private readonly cacheService: CacheService,
    private readonly guideLinkPolicy: R6GuideLinkPolicyService,
    private readonly r4Consolidation: R4ConsolidationPolicyService,
    private readonly r1Projection: R1ProjectionDecisionService,
  ) {}

  /**
   * ⚡ RPC V2 - PostgreSQL Function ultra-optimisée
   * Endpoint: GET /api/gamme-rest/:pgId/page-data-rpc-v2
   */
  @Get(':pgId/page-data-rpc-v2')
  async getPageDataRpcV2(@Param('pgId') pgId: string) {
    const pgIdNum = parseInt(pgId, 10);
    this.logger.log(`Tentative RPC V2 pour gamme ${pgIdNum}...`);

    try {
      // 🚀 LCP V9: Check response cache (skips ~300-500ms builder processing)
      const cacheKey = this.rpcService.getResponseCacheKey(
        pgId,
        // Segment R6, suffixé drapeau R4 allumé (mandat ER) : clé inchangée sinon.
        // Suffixé encore quand la lecture R1 de la projection est ouverte (mandat KR).
        this.r1Projection.cacheKeySegment(
          this.r4Consolidation.cacheKeySegment(
            this.guideLinkPolicy.cacheKeySegment(),
          ),
        ),
      );
      const cached = await this.cacheService.get<GammePageResponse>(cacheKey);
      if (cached) {
        this.logger.log(`RPC V2 RESPONSE CACHE HIT pour gamme ${pgIdNum}`);
        return {
          ...cached,
          performance: { ...cached.performance, responseCacheHit: true },
        };
      }

      const result = await this.responseBuilder.buildRpcV2Response(pgId);

      // Cache the fully-built response — sauf liens de gamme non vérifiés
      // (repli de la résolution) : la requête suivante les résout à nouveau.
      if (result.performance?.gamme_links_degraded !== 1) {
        this.cacheService
          .set(cacheKey, result, this.RESPONSE_CACHE_TTL)
          .catch(() => {});
      }

      const cacheInfo = '🔄 RPC';
      this.logger.log(
        `RPC V2 SUCCESS ${cacheInfo} pour gamme ${pgIdNum} en ${result.performance?.total_time_ms?.toFixed(0) || 'N/A'}ms`,
      );
      return result;
    } catch (error) {
      // Propager les HttpExceptions (404, 422, etc.) — NestJS les sérialise correctement
      if (error instanceof HttpException) {
        throw error;
      }

      // Erreurs transient (timeout, connection) → HTTP 503
      const rpcError = error as SupabaseRpcError;
      this.logger.error(
        `Erreur dans getPageDataRpcV2: ${JSON.stringify({
          message: rpcError.message,
          details: rpcError.details,
          hint: rpcError.hint,
          code: rpcError.code,
        })}`,
      );
      throw new ServiceUnavailableException({
        message: 'Service temporairement indisponible',
        code: rpcError.code,
        retryable:
          rpcError.code === 'ETIMEDOUT' || rpcError.code === 'ECONNRESET',
      });
    }
  }

  /**
   * 🔥 Warm Cache - Précharge les gammes populaires
   * Endpoint: POST /api/gamme-rest/cache/warm
   *
   * Admin uniquement. Le préchauffage du démarrage n'appelle pas cette
   * route : il passe par `GammeCacheWarmingService`, dans le processus.
   */
  @Post('cache/warm')
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  async warmCache(@Body() body: { pgIds?: string[] }) {
    const pgIds =
      body.pgIds?.length > 0
        ? body.pgIds
        : await this.rpcService.getCatalogPgIds();

    if (!pgIds.length) {
      return {
        status: 200,
        message: 'Aucune gamme à réchauffer',
        success: 0,
        failed: 0,
        total: 0,
      };
    }

    this.logger.log(`Warm cache pour ${pgIds.length} gammes...`);
    const result = await this.rpcService.warmCache(pgIds);

    return {
      status: 200,
      message: `Warm cache terminé`,
      success: result.success,
      failed: result.failed,
      total: pgIds.length,
    };
  }

  /**
   * 🗑️ Invalide le cache d'une gamme
   * Endpoint: POST /api/gamme-rest/:pgId/cache/invalidate
   *
   * Admin uniquement : la route était ouverte à toute requête anonyme
   * (aucun appelant légitime non authentifié). Clés effacées en un seul DEL :
   * `gamme:rpc:v2:<pgId>`, `gamme:rpc:v2:stale:<pgId>` et
   * `gamme:resp:v2:<r6c0|r6c1>:<pgId>`.
   * Redis indisponible → 503 : aucune réponse de succès sans purge confirmée.
   */
  @Post(':pgId/cache/invalidate')
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  async invalidateCache(@Param('pgId') pgId: string) {
    try {
      await this.rpcService.invalidateCache(pgId);
    } catch (error) {
      this.logger.error(
        `Invalidation du cache gamme ${pgId} échouée: ${error}`,
      );
      throw new ServiceUnavailableException(
        'Cache indisponible : invalidation non confirmée',
      );
    }

    return {
      status: 200,
      message: `Cache invalidé pour gamme ${pgId}`,
    };
  }
}
