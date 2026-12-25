import {
  Injectable,
  Logger,
  ServiceUnavailableException,
} from '@nestjs/common';
import { SupabaseBaseService } from '@database/services/supabase-base.service';
import {
  GammeDataTransformerService,
  type EquipementierRow,
} from './gamme-data-transformer.service';
import { CacheService } from '@cache/cache.service';
import { RpcGateService } from '@security/rpc-gate/rpc-gate.service';
import { DomainNotFoundException, ErrorCodes } from '@common/exceptions';
import {
  GammeRpcAggregatedDataSchema,
  OfferedBrandsSchema,
} from './gamme-rpc.schema';
import { HomepageRpcService } from '../../catalog/services/homepage-rpc.service';
import { R6_GUIDE_LINK_CACHE_SEGMENTS } from '../../seo/services/r6-guide-link-policy.service';
import { R4_CONSOLIDATION_CACHE_SUFFIXES } from '../../seo';

/** Champs de get_homepage_families lus pour les vignettes gamme. */
interface HomepageFamiliesShape {
  catalog?: {
    families?: Array<{
      gammes?: Array<{ pg_id: number | string; pg_img?: string | null }>;
    }>;
  };
}

interface SeoFragmentRow {
  sis_id: number;
  sis_content: string;
  [key: string]: unknown;
}

interface GammeRpcCacheData {
  aggregatedData: Record<string, unknown>;
  pageData: Record<string, unknown>;
  timings: {
    rpcTime?: number;
    totalTime: number;
    cacheHit: boolean;
    [key: string]: unknown;
  };
  [key: string]: unknown;
}

interface GammeRpcResult {
  data: Record<string, unknown> | null;
  error: { message: string } | null;
}

/**
 * 🚀 Service pour les appels RPC optimisés avec cache Redis
 *
 * STRATÉGIES D'OPTIMISATION:
 * 1. Cache Redis avec TTL 1h pour données gamme (statiques)
 * 2. Pattern "stale-while-revalidate" pour éviter les blocages
 * 3. Fallback sur cache expiré si RPC timeout
 * 4. Métriques de performance intégrées
 */
@Injectable()
export class GammeRpcService extends SupabaseBaseService {
  protected override readonly logger = new Logger(GammeRpcService.name);

  // TTL Cache: 1 heure pour données gamme (quasi-statiques)
  private readonly CACHE_TTL_SECONDS = 3600;
  // TTL Stale: 24h - données expirées mais utilisables en fallback
  private readonly STALE_TTL_SECONDS = 86400;
  // Timeout RPC avant fallback sur cache stale (réduit de 5s à 1.5s pour LCP)
  private readonly RPC_TIMEOUT_MS = 1500;
  // Attente maximale de la liste des marques lue à part (R1)
  private readonly BRANDS_WAIT_MS = 300;
  /** Lectures de marques en cours : une seule à la fois par gamme. */
  private readonly brandReads = new Map<
    number,
    Promise<EquipementierRow[] | null>
  >();

  constructor(
    private readonly transformer: GammeDataTransformerService,
    private readonly cacheService: CacheService,
    private readonly homepageRpcService: HomepageRpcService,
    rpcGate: RpcGateService,
  ) {
    super();
    this.rpcGate = rpcGate;
  }

  /**
   * 🔑 Génère la clé de cache pour une gamme
   */
  private getCacheKey(pgId: string): string {
    return `gamme:rpc:v2:${pgId}`;
  }

  /**
   * 🔑 Génère la clé de cache stale (fallback)
   */
  private getStaleCacheKey(pgId: string): string {
    return `gamme:rpc:v2:stale:${pgId}`;
  }

  /**
   * 🔑 Génère la clé du cache de réponse construite (2e couche, contrôleur RPC V2).
   * La réponse dépend du drapeau de consolidation R6 (liens guide, ADR-103 D5).
   */
  getResponseCacheKey(pgId: string, segment: string): string {
    return `gamme:resp:v2:${segment}:${pgId}`;
  }

  /** Clé des marques en vente lues à part, tant que la base ne les prépare pas. */
  private getBrandsCacheKey(pgId: number | string): string {
    return `gamme:brands:v1:${pgId}`;
  }

  /** Clés Redis d'une gamme : données RPC, copie de secours, réponse par segment R6 (et drapeau R4), marques. */
  private cacheKeysOf(pgId: string): string[] {
    return [
      this.getCacheKey(pgId),
      this.getStaleCacheKey(pgId),
      ...R6_GUIDE_LINK_CACHE_SEGMENTS.flatMap((segment) =>
        R4_CONSOLIDATION_CACHE_SUFFIXES.map((suffix) =>
          this.getResponseCacheKey(pgId, `${segment}${suffix}`),
        ),
      ),
      this.getBrandsCacheKey(pgId),
    ];
  }

  /**
   * ⚡ Récupère les données avec cache intelligent
   * Pattern: Cache-first avec stale-while-revalidate
   */
  async getPageDataRpcV2(
    pgId: string,
  ): Promise<GammeRpcCacheData | { redirect: string }> {
    const pgIdNum = parseInt(pgId, 10);
    const startTime = performance.now();
    const cacheKey = this.getCacheKey(pgId);

    // Redirection spéciale
    if (pgIdNum === 3940) {
      return { redirect: '/pieces/corps-papillon-158.html' };
    }

    // 1. Vérifier le cache Redis d'abord
    const cached = await this.cacheService.get<GammeRpcCacheData>(cacheKey);
    if (cached) {
      const cacheTime = performance.now() - startTime;
      this.logger.debug(
        `🎯 CACHE HIT gamme ${pgIdNum} en ${cacheTime.toFixed(1)}ms`,
      );
      return {
        ...cached,
        timings: {
          ...cached.timings,
          cacheHit: true,
          cacheTime,
          totalTime: cacheTime,
        },
      };
    }

    // 2. Cache miss → Appel RPC avec timeout
    this.logger.debug(`❌ CACHE MISS gamme ${pgIdNum}, appel RPC...`);

    try {
      const result = await this.fetchRpcWithTimeout(pgId, startTime);

      // 3. Stocker en cache (async, non-bloquant)
      this.cacheResult(pgId, result).catch((err) =>
        this.logger.error(`Erreur cache gamme ${pgIdNum}:`, err),
      );

      return result;
    } catch (error) {
      // 4. Fallback sur cache stale si disponible
      return this.handleRpcError(pgId, error, startTime);
    }
  }

  /**
   * 🔄 Appel RPC avec timeout strict
   */
  private async fetchRpcWithTimeout(pgId: string, startTime: number) {
    const pgIdNum = parseInt(pgId, 10);

    // Créer une Promise avec timeout
    const timeoutPromise = new Promise((_, reject) => {
      setTimeout(() => reject(new Error('RPC_TIMEOUT')), this.RPC_TIMEOUT_MS);
    });

    // 🛡️ Utilisation du wrapper callRpc avec RPC Safety Gate
    // ADR-024 Phase 5a: bascule vers get_gamme_page_data_cached (cache-first
    // sur __gamme_page_cache, rebuild-on-miss). Identité de payload garantie
    // par construction (la fonction cached délègue à build_gamme_page_payload
    // qui wrappe l'ancienne RPC). Hot path: ~5ms (cache hit), cold path: même
    // qu'avant + UPSERT du cache pour le hit suivant.
    const rpcPromise = this.callRpc<Record<string, unknown>>(
      'get_gamme_page_data_cached',
      { p_pg_id: pgIdNum },
      { source: 'api' },
    );

    // Race entre RPC et timeout
    const { data: aggregatedData, error: rpcError } = (await Promise.race([
      rpcPromise,
      timeoutPromise,
    ])) as GammeRpcResult;

    if (rpcError) {
      throw rpcError;
    }

    const rpcTime = performance.now();
    this.logger.log(
      `✅ RPC gamme ${pgIdNum} en ${(rpcTime - startTime).toFixed(1)}ms`,
    );

    // Zod validation (logging-only — ne bloque jamais le flux)
    const zodResult = GammeRpcAggregatedDataSchema.safeParse(aggregatedData);
    if (!zodResult.success) {
      this.logger.warn(
        `Zod drift gamme ${pgIdNum}: ${zodResult.error.issues.length} issues`,
        {
          issues: zodResult.error.issues.slice(0, 5).map((i) => ({
            path: i.path.join('.'),
            message: i.message,
          })),
        },
      );
    }

    // Extraction page_info depuis le RPC
    const pageInfo = aggregatedData?.page_info;
    if (!pageInfo) {
      throw new DomainNotFoundException({
        code: ErrorCodes.CATALOG.GAMME_NOT_FOUND,
        message: 'Gamme non trouvée',
      });
    }

    // Gamme hors catalogue : pg_level=0 ou NULL + pas d'alias = inactive (4386 gammes)
    const pgLevel = (pageInfo as Record<string, unknown>).pg_level;
    const pgAlias = (pageInfo as Record<string, unknown>).pg_alias;
    if ((!pgLevel || pgLevel === '0') && (!pgAlias || pgAlias === '')) {
      throw new DomainNotFoundException({
        code: ErrorCodes.CATALOG.GAMME_NOT_FOUND,
        message: `Gamme ${pgId} hors catalogue`,
      });
    }

    return {
      aggregatedData,
      pageData: pageInfo as Record<string, unknown>,
      timings: {
        rpcTime: rpcTime - startTime,
        totalTime: performance.now() - startTime,
        cacheHit: false,
      },
    };
  }

  /**
   * 💾 Stocke le résultat en cache (double cache: frais + stale)
   */
  private async cacheResult(
    pgId: string,
    result: Record<string, unknown>,
  ): Promise<void> {
    const cacheKey = this.getCacheKey(pgId);
    const staleCacheKey = this.getStaleCacheKey(pgId);

    // Cache frais (1h)
    await this.cacheService.set(cacheKey, result, this.CACHE_TTL_SECONDS);

    // Cache stale (24h) pour fallback
    await this.cacheService.set(staleCacheKey, result, this.STALE_TTL_SECONDS);

    this.logger.debug(
      `💾 Cache stocké pour gamme ${pgId} (TTL: ${this.CACHE_TTL_SECONDS}s)`,
    );
  }

  /**
   * ⚠️ Gestion erreur RPC avec fallback sur cache stale
   */
  private async handleRpcError(
    pgId: string,
    error: Error | { message?: string },
    startTime: number,
  ) {
    const pgIdNum = parseInt(pgId, 10);
    const staleCacheKey = this.getStaleCacheKey(pgId);

    this.logger.warn(`⚠️ RPC gamme ${pgIdNum} failed: ${error.message}`);

    // Tenter le cache stale
    const staleData =
      await this.cacheService.get<GammeRpcCacheData>(staleCacheKey);

    if (staleData) {
      this.logger.log(`📦 STALE CACHE utilisé pour gamme ${pgIdNum}`);
      return {
        ...staleData,
        timings: {
          ...staleData.timings,
          staleCache: true,
          totalTime: performance.now() - startTime,
        },
        _stale: true,
        _staleReason: error.message,
      };
    }

    // Pas de cache disponible → propager l'erreur
    throw error;
  }

  /**
   * 🔄 Préchauffe le cache pour les gammes populaires
   * Optimisé: Exécution en parallèle par batches de 10 (100x plus rapide)
   */
  async warmCache(
    pgIds: string[],
  ): Promise<{ success: number; failed: number }> {
    let success = 0;
    let failed = 0;
    const BATCH_SIZE = 10; // Limite de concurrence pour ne pas surcharger Supabase

    this.logger.log(
      `🔥 Warm cache pour ${pgIds.length} gammes (batches de ${BATCH_SIZE})...`,
    );

    // Diviser en batches
    for (let i = 0; i < pgIds.length; i += BATCH_SIZE) {
      const batch = pgIds.slice(i, i + BATCH_SIZE);

      // Exécuter le batch en parallèle avec Promise.allSettled
      const results = await Promise.allSettled(
        batch.map((pgId) => this.getPageDataRpcV2(pgId)),
      );

      // Compter succès/échecs
      results.forEach((result, index) => {
        if (result.status === 'fulfilled') {
          success++;
        } else {
          this.logger.error(`❌ Warm cache failed pour gamme ${batch[index]}`);
          failed++;
        }
      });
    }

    this.logger.log(
      `✅ Warm cache terminé: ${success} succès, ${failed} échecs`,
    );
    return { success, failed };
  }

  /**
   * 🗑️ Invalide le cache d'une gamme : ses 4 clés en un seul DEL.
   * Lève si Redis est indisponible : l'appelant n'annonce pas une purge non faite.
   */
  async invalidateCache(pgId: string): Promise<void> {
    await this.cacheService.delStrict(this.cacheKeysOf(pgId));

    this.logger.log(`🗑️ Cache invalidé pour gamme ${pgId}`);
  }

  /**
   * Récupère les pg_ids actifs depuis catalog_gamme
   */
  async getCatalogPgIds(): Promise<string[]> {
    const { data, error } = await this.supabase
      .from('catalog_gamme')
      .select('mc_pg_id');

    if (error || !data?.length) {
      this.logger.warn(
        `⚠️ getCatalogPgIds: ${error?.message || 'no gammes found'}`,
      );
      return [];
    }

    return [...new Set(data.map((g) => String(g.mc_pg_id)))];
  }

  /**
   * R1 : marques en vente à afficher. Celles préparées en base avec la gamme
   * (`offered_brands`) d'abord ; à défaut une lecture à part, que la page
   * n'attend pas plus de 300 ms. La lecture en retard continue et remplit le
   * cache pour l'appel suivant.
   * null = pas de liste cette fois (jamais mis en cache), [] = aucune marque.
   */
  async getPageBrands(
    pgId: number,
    productName: string,
    prepared?: unknown,
  ): Promise<EquipementierRow[] | null> {
    const ready = OfferedBrandsSchema.safeParse(prepared);
    if (ready.success) return ready.data;
    if (prepared !== undefined) {
      this.logger.warn(`R1 marques préparées illisibles pg=${pgId}`);
    }

    let timer: NodeJS.Timeout | undefined;
    const late = new Promise<null>((resolve) => {
      timer = setTimeout(() => {
        this.logger.warn(
          `R1 marques pg=${pgId} : pas de liste après ${this.BRANDS_WAIT_MS} ms, page servie sans elle`,
        );
        resolve(null);
      }, this.BRANDS_WAIT_MS);
    });
    try {
      return await Promise.race([this.readBrands(pgId, productName), late]);
    } finally {
      clearTimeout(timer);
    }
  }

  /** Cache, sinon lecture directe partagée entre les appels simultanés. */
  private async readBrands(
    pgId: number,
    productName: string,
  ): Promise<EquipementierRow[] | null> {
    const running = this.brandReads.get(pgId);
    if (running) return running;

    const read = (async () => {
      const key = this.getBrandsCacheKey(pgId);
      const cached = OfferedBrandsSchema.safeParse(
        await this.cacheService.get(key),
      );
      if (cached.success) return cached.data;

      const brands = await this.getOfferedBrands(pgId, productName);
      if (brands) {
        this.cacheService
          .set(key, brands, this.CACHE_TTL_SECONDS)
          .catch((err) =>
            this.logger.error(`Erreur cache marques ${pgId}:`, err),
          );
      }
      return brands;
    })().finally(() => this.brandReads.delete(pgId));
    this.brandReads.set(pgId, read);
    return read;
  }

  /** Lecture directe : une seule pièce témoin par marque, sans transmettre les offres.
   * null = lecture indisponible ou tronquée, [] = aucun résultat confirmé. */
  async getOfferedBrands(pgId: number, productName: string) {
    try {
      const { data, error, count } = await this.supabase
        .from('pieces_marque')
        .select(
          'pm_id,pm_name,pm_logo,pieces!inner(piece_id,pieces_price!inner(),pieces_relation_type!inner())',
          { count: 'exact' },
        )
        .eq('pm_display', '1')
        .eq('pieces.piece_pg_id', pgId)
        .eq('pieces.piece_display', true)
        .eq('pieces.piece_fil_name', productName)
        .eq('pieces.pieces_relation_type.rtp_pg_id', pgId)
        .in('pieces.pieces_price.pri_dispo', ['1', '2', '3'])
        .gt('pieces.pieces_price.pri_vente_ttc_n', 0)
        .limit(1, { referencedTable: 'pieces' })
        .order('pm_name')
        .abortSignal(AbortSignal.timeout(3000));

      if (error || !data || count !== data.length) {
        throw new Error(error?.code || 'incomplete');
      }
      return data
        .map(({ pm_id, pm_name, pm_logo }) => ({
          pm_id: String(pm_id),
          pm_name: String(pm_name ?? '').trim(),
          pm_logo: pm_logo ?? undefined,
        }))
        .filter((row) => row.pm_name);
    } catch (error) {
      this.logger.warn(
        `R1 marques indisponibles pg=${pgId} (${error instanceof Error ? error.message : 'unknown'})`,
      );
      return null;
    }
  }

  /**
   * Récupère les logos équipementiers (pieces_marque.pm_logo) pour une liste de
   * noms de marques. Le fallback `top_brands` (gamme_stats) n'expose pas le logo ;
   * cette lookup bornée (≤ quelques marques, sur cache-miss page uniquement) permet
   * de l'enrichir avant buildEquipementierLogoUrl (qui gère le DEFAULT_LOGO si null).
   * @returns Map clé = UPPER(pm_name), valeur = pm_logo (filename) | null
   */
  async getEquipementierLogos(
    brandNames: string[],
  ): Promise<Map<string, string | null>> {
    const map = new Map<string, string | null>();
    const names = [...new Set(brandNames.filter((n): n is string => !!n))];
    if (names.length === 0) return map;

    const { data, error } = await this.supabase
      .from('pieces_marque')
      .select('pm_name, pm_logo')
      .in('pm_name', names);

    if (error) {
      this.logger.warn(`⚠️ getEquipementierLogos: ${error.message}`);
      return map;
    }

    for (const row of data ?? []) {
      if (row.pm_name) {
        map.set(String(row.pm_name).toUpperCase(), row.pm_logo ?? null);
      }
    }
    return map;
  }

  /**
   * Récupère les vignettes (pieces_gamme.pg_img) des gammes du catalogue famille.
   * La RPC n'expose que pg_pic (image hero), dont le nom ne correspond pas
   * toujours à un objet du dossier catalogue/ (filtre-habitacle.webp → 400) ;
   * pg_img est la vignette lue par les cartes gamme de la home. Lecture via
   * get_homepage_families (DEFINER, cache Redis homepage) : pieces_gamme n'est
   * pas lisible en anon (PREPROD READ_ONLY). Gamme absente → pas d'entrée.
   * @returns Map clé = pg_id, valeur = pg_img (filename) | null
   */
  async getGammeThumbnails(
    pgIds: number[],
  ): Promise<Map<number, string | null>> {
    const map = new Map<number, string | null>();
    const ids = new Set(pgIds.filter((id) => Number.isInteger(id)));
    if (ids.size === 0) return map;

    let families: HomepageFamiliesShape;
    try {
      families =
        (await this.homepageRpcService.getHomepageFamilies()) as HomepageFamiliesShape;
    } catch (error) {
      this.logger.warn(
        `⚠️ getGammeThumbnails: ${error instanceof Error ? error.message : String(error)}`,
      );
      return map;
    }

    for (const family of families?.catalog?.families ?? []) {
      for (const gamme of family.gammes ?? []) {
        const pgId = Number(gamme.pg_id);
        if (ids.has(pgId)) map.set(pgId, gamme.pg_img ?? null);
      }
    }
    return map;
  }

  /**
   * Récupère les codes CNIT / Type Mine pour une liste de type_ids
   * Utilisé par le response builder pour la section "Fiche technique"
   */
  async getTechnicalCodesByTypeIds(typeIds: number[]): Promise<
    Array<{
      tnc_type_id: string;
      tnc_code: string | null;
      tnc_cnit: string | null;
    }>
  > {
    if (typeIds.length === 0) return [];

    const { data, error } = await this.supabase
      .from('auto_type_number_code')
      .select('tnc_type_id, tnc_code, tnc_cnit')
      .in(
        'tnc_type_id',
        typeIds.map((id) => String(id)),
      )
      .or('tnc_code.neq.,tnc_cnit.neq.');

    if (error) {
      this.logger.warn(`⚠️ CNIT lookup failed: ${error.message}`);
      return [];
    }

    return data || [];
  }

  /**
   * Obtient des fragments SEO par type_id avec meilleure distribution
   */
  getSeoFragmentsByTypeId(
    typeId: number,
    seoFragments1: SeoFragmentRow[],
    seoFragments2: SeoFragmentRow[],
  ): { fragment1: string; fragment2: string } {
    // Hash pour meilleure distribution des fragments (évite répétitions avec typeId consécutifs)
    const hashTypeId = (id: number): number => {
      let hash = id;
      hash = ((hash >> 16) ^ hash) * 0x45d9f3b;
      hash = ((hash >> 16) ^ hash) * 0x45d9f3b;
      hash = (hash >> 16) ^ hash;
      return Math.abs(hash);
    };

    const hash = hashTypeId(typeId);
    const fragment1 =
      seoFragments1.length > 0
        ? seoFragments1[hash % seoFragments1.length]?.sis_content || ''
        : '';
    const fragment2 =
      seoFragments2.length > 0
        ? seoFragments2[(hash + 1) % seoFragments2.length]?.sis_content || ''
        : '';
    return { fragment1, fragment2 };
  }

  // ========================================================================
  // ADR-024 — R1 Gamme Page DB cache (table __gamme_page_cache)
  // Phase 1 scaffolding — methods are not yet called by the controller.
  // They will be wired in Phase 5 cleanup. Parity with VehicleRpcService.
  // ========================================================================

  async rebuildDbCache(pgId: number): Promise<boolean> {
    const { data, error } = await this.callRpc<boolean>(
      'rebuild_gamme_page_cache',
      { p_pg_id: pgId },
      { source: 'api' },
    );
    if (error) throw error;
    await this.purgeAfterDbWrite([pgId], 'reconstruction');
    return Boolean(data);
  }

  async markDbCacheStale(
    pgIds: number[],
    reason: string,
  ): Promise<{ marked: number }> {
    if (!pgIds.length) return { marked: 0 };
    const { error, count } = await this.client
      .from('__gamme_page_cache')
      .update({ stale: true, stale_reason: reason }, { count: 'exact' })
      .in('pg_id', pgIds);
    if (error) throw error;
    await this.purgeAfterDbWrite(pgIds, 'marquage stale');
    return { marked: count ?? pgIds.length };
  }

  /**
   * Purge Redis après une écriture en base déjà validée : les 4 clés de chaque
   * gamme en un seul DEL. Un échec ne l'annule pas : il est signalé comme état
   * partiel (503), jamais comme succès ; les deux écritures se rejouent sans risque.
   */
  private async purgeAfterDbWrite(
    pgIds: number[],
    write: string,
  ): Promise<void> {
    const ids = pgIds.map(String);
    try {
      await this.cacheService.delStrict(
        ids.flatMap((id) => this.cacheKeysOf(id)),
      );
    } catch (error) {
      this.logger.error(
        `Purge du cache non confirmée après ${write} des gammes ${ids.join(',')}: ${error}`,
      );
      throw new ServiceUnavailableException(
        'Écriture en base appliquée, purge du cache non confirmée : opération rejouable',
      );
    }
    this.logger.log(`🗑️ Cache invalidé pour gammes ${ids.join(',')}`);
  }

  async getDbCacheStats(): Promise<{
    total: number;
    stale: number;
    oldest_built_at: string | null;
    newest_built_at: string | null;
  }> {
    const [{ count: total }, { count: stale }, { data: oldestRaw }] =
      await Promise.all([
        this.client
          .from('__gamme_page_cache')
          .select('*', { count: 'exact', head: true }),
        this.client
          .from('__gamme_page_cache')
          .select('*', { count: 'exact', head: true })
          .eq('stale', true),
        this.client
          .from('__gamme_page_cache')
          .select('built_at')
          .order('built_at', { ascending: true })
          .limit(1),
      ]);
    const { data: newestRaw } = await this.client
      .from('__gamme_page_cache')
      .select('built_at')
      .order('built_at', { ascending: false })
      .limit(1);
    return {
      total: total ?? 0,
      stale: stale ?? 0,
      oldest_built_at: oldestRaw?.[0]?.built_at ?? null,
      newest_built_at: newestRaw?.[0]?.built_at ?? null,
    };
  }
}
