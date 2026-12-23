import { TABLES } from '@repo/database-types';
import { Injectable, Logger } from '@nestjs/common';
import { SupabaseBaseService } from '@database/services/supabase-base.service';
import { SupabaseRpcError } from '@security/rpc-gate/rpc-gate.errors';
import { RpcGateService } from '@security/rpc-gate/rpc-gate.service';
import {
  VehicleCacheService,
  CacheType,
  isCompleteVehiclePage,
} from '../core/vehicle-cache.service';
import { VehicleEnrichmentService } from '../core/vehicle-enrichment.service';
import {
  VehicleType,
  PaginationOptions,
  VehicleResponse,
} from '../../types/vehicle.types';
import {
  BELOW_CATALOG_FLOOR,
  emptyBelowCatalogFloor,
  isBelowCatalogFloor,
  isOfferedInCatalog,
  isVehicleOffered,
  readCatalogPage,
  vehicleBrandId,
  type ProductionPeriod,
} from '../../utils/production-period';

/**
 * 🔧 VEHICLE TYPES SERVICE - Service dédié à la gestion des types/motorisations
 *
 * Responsabilités :
 * - CRUD des types automobiles
 * - Recherche et filtrage par type
 * - Types par modèle/marque
 * - Enrichissement avec données moteur
 * - Cache optimisé pour les types
 */

export interface TypeSearchOptions extends PaginationOptions {
  modeleId?: number;
  marqueId?: number;
  year?: number;
  engineCode?: string;
  includeEngine?: boolean;
}

export interface TypeStats {
  totalTypes: number;
  activeTypes: number;
  typesWithEngine: number;
  byYear: Record<number, number>;
  topEngines: Array<{
    engineCode: string;
    count: number;
  }>;
}

@Injectable()
export class VehicleTypesService extends SupabaseBaseService {
  protected readonly logger = new Logger(VehicleTypesService.name);

  constructor(
    private readonly cacheService: VehicleCacheService,
    private readonly enrichmentService: VehicleEnrichmentService,
    rpcGate: RpcGateService,
  ) {
    super();
    this.rpcGate = rpcGate;
    this.logger.log('🔧 VehicleTypesService initialisé');
  }

  /**
   * 🔧 Obtenir tous les types avec pagination
   */
  async getTypes(
    options: TypeSearchOptions = {},
  ): Promise<VehicleResponse<VehicleType>> {
    if (isBelowCatalogFloor(options.year))
      return emptyBelowCatalogFloor(options.page, options.limit);
    const cacheKey = `all_types:${JSON.stringify(options)}`;

    return await this.cacheService.getOrSet(
      CacheType.TYPES,
      cacheKey,
      async () => {
        try {
          this.logger.debug('🔧 Récupération des types');

          const { search, year, includeEngine = true } = options;

          const result = await readCatalogPage<VehicleType & ProductionPeriod>(
            (from, to) => {
              let query = this.client
                .from(TABLES.auto_type)
                .select(
                  `
              *,
              auto_modele!inner(
                modele_id,
                modele_name,
                modele_year_from,
                modele_year_to,
                auto_marque!inner(
                  marque_id,
                  marque_name
                )
              )
            `,
                )
                .eq('type_display', 1)
                .range(from, to);

              // Filtres
              if (options.modeleId) {
                query = query.eq('auto_modele.modele_id', options.modeleId);
              }

              if (options.marqueId) {
                query = query.eq(
                  'auto_modele.auto_marque.marque_id',
                  options.marqueId,
                );
              }

              if (options.engineCode) {
                query = query.ilike(
                  'type_engine_code',
                  `%${options.engineCode}%`,
                );
              }

              if (search?.trim()) {
                query = query.ilike('type_name', `%${search}%`);
              }

              return query.order('type_name').order('type_id');
            },
            (type) => isVehicleOffered(type, year),
            options,
          );

          // Enrichissement si demandé
          return includeEngine
            ? {
                ...result,
                data: await this.enrichmentService.enrichVehicles(result.data),
              }
            : result;
        } catch (error) {
          this.logger.error('Erreur getTypes:', error);
          throw error;
        }
      },
    );
  }

  /**
   * 🔧 Obtenir un type par ID
   */
  async getTypeById(
    typeId: number,
    includeEngine: boolean = true,
  ): Promise<VehicleType | null> {
    const cacheKey = `type_id:${typeId}:${includeEngine}`;

    return await this.cacheService.getOrSet(
      CacheType.TYPES,
      cacheKey,
      async () => {
        try {
          const { data, error } = await this.client
            .from(TABLES.auto_type)
            .select(
              `
              *,
              auto_modele!inner(
                modele_id,
                modele_name,
                auto_marque!inner(
                  marque_id,
                  marque_name
                )
              )
            `,
            )
            .eq('type_id', typeId)
            .eq('type_display', 1)
            .maybeSingle();

          if (error || !data) {
            this.logger.debug(`Type non trouvé: ${typeId}`);
            return null;
          }

          // Enrichissement si demandé
          if (includeEngine) {
            return await this.enrichmentService.enrichVehicle(data);
          }

          return data;
        } catch (error) {
          this.logger.error(`Erreur getTypeById ${typeId}:`, error);
          return null;
        }
      },
    );
  }

  /**
   * Parmi les marques des motorisations lues, celles à qui le modèle
   * n'appartient pas. `auto_modele` porte la marque du modèle : une marque qui
   * ne le compte pas parmi ses modèles est une autre marque.
   */
  private async readOtherBrands(
    modeleId: number,
    types: Array<{ type_marque_id?: unknown }>,
  ): Promise<Set<number>> {
    const brandIds = new Set<number>();
    for (const type of types) {
      const brandId = vehicleBrandId(type.type_marque_id);
      if (brandId !== undefined) brandIds.add(brandId);
    }
    const others = new Set<number>();
    await Promise.all(
      [...brandIds].map(async (brandId) => {
        const { data, error } = await this.callRpc<
          Array<{ modele_id: number }>
        >(
          'get_vehicle_api_brand_models',
          { p_marque_id: brandId },
          { source: 'api', role: 'service_role' },
          {
            get: true,
            refine: (rpc) => rpc.select('modele_id').eq('modele_id', modeleId),
          },
        );
        if (error) throw this.rpcFailure(error);
        if (!data) throw new Error('Lecture de la marque du modèle incomplète');
        if (!data.length) others.add(brandId);
      }),
    );
    return others;
  }

  /**
   * 🔧 Obtenir les types par modèle
   */
  async getTypesByModel(
    modeleId: number,
    options: PaginationOptions & { includeEngine?: boolean } = {},
  ): Promise<VehicleResponse<VehicleType>> {
    if (isBelowCatalogFloor(options.year))
      return emptyBelowCatalogFloor(options.page, options.limit);
    const cacheKey = `types_by_model:${modeleId}:name-id-period-v2:${JSON.stringify(options)}`;

    return await this.cacheService.getOrSet<VehicleResponse<VehicleType>>(
      CacheType.TYPES,
      cacheKey,
      async () => {
        try {
          this.logger.debug(
            `🔧 Récupération des types pour modèle: ${modeleId}`,
          );

          const {
            page = 0,
            limit = 50,
            search,
            includeEngine = true,
          } = options;
          const offset = page * limit;
          const { year } = options;
          // Paginer la lecture brute indépendamment de la page demandée : ne
          // découper les résultats qu'après le filtre. Seule la consultation de
          // la liste complète, sans année, laisse la découpe à la base.
          const historical = year === undefined && options.includeHistorical;
          let start = historical ? offset : 0;
          const size = historical ? limit : 1000;
          const rows: VehicleType[] = [];
          let total = 0;
          let incomplete = false;
          let otherBrand = 0;
          // type_modele_id est de type TEXT dans la DB
          // Fonction SECURITY DEFINER (migration 20261026) et non `.from()` : le
          // backend PREPROD tourne en `anon` (ADR-028 option D) et la base a
          // `row_security=off`, donc une lecture directe d'une table sous RLS lève
          // 42501. La fonction applique type_modele_id et type_display = '1'.
          const readTypes = (from: number, length: number) =>
            this.callRpc<
              Array<
                VehicleType &
                  ProductionPeriod & { type_marque_id?: string | null }
              >
            >(
              'get_vehicle_api_model_types',
              { p_modele_id: modeleId.toString() },
              { source: 'api', role: 'service_role' },
              {
                get: true,
                count: 'exact',
                refine: (rpc) => {
                  let query = rpc
                    .select('*')
                    .limit(length)
                    .range(from, from + length - 1);

                  if (search?.trim()) {
                    query = query.ilike('type_name', `%${search}%`);
                  }

                  // Départager les homonymes à la frontière entre deux pages.
                  return query.order('type_name').order('type_id');
                },
              },
            );

          for (;;) {
            const { data, error, count } = await readTypes(start, size);
            if (error) {
              // Comme pour les modèles, une plage hors résultat devient une
              // page vide. Vérifier le total séparément avec les mêmes filtres.
              if (
                historical &&
                offset > 0 &&
                error instanceof SupabaseRpcError &&
                error.code === 'PGRST103'
              ) {
                const first = await readTypes(0, 1);
                if (first.error) throw this.rpcFailure(first.error);
                if (first.count != null && first.count <= offset) {
                  return {
                    success: true,
                    data: [],
                    page,
                    limit,
                    total: first.count,
                  };
                }
              }
              throw this.rpcFailure(error);
            }

            if (!data || count == null)
              throw new Error('Lecture des motorisations incomplète');
            if (historical) {
              total = count;
              rows.push(...data);
              break;
            }
            const otherBrands = await this.readOtherBrands(modeleId, data);
            for (const type of data) {
              const matches = isOfferedInCatalog(type, year);
              if (matches === undefined) incomplete = true;
              if (matches) {
                const brandId = vehicleBrandId(type.type_marque_id);
                if (brandId !== undefined && otherBrands.has(brandId)) {
                  otherBrand++;
                  continue;
                }
                if (total >= offset && total < offset + limit) rows.push(type);
                total++;
              }
            }
            start += data.length;
            if (start >= count) break;
            if (!data.length)
              throw new Error('Pagination des motorisations interrompue');
          }

          if (otherBrand)
            this.logger.log(
              `Motorisations du modèle ${modeleId} : ${otherBrand} d'une autre marque écartée(s)`,
            );

          let enrichedData = rows;
          if (includeEngine) {
            enrichedData =
              await this.enrichmentService.enrichVehicles(enrichedData);
          }

          return {
            success: true,
            data: enrichedData,
            total,
            ...(incomplete ? { incomplete: true } : {}),
            page,
            limit,
            ...(!total &&
            start &&
            !otherBrand &&
            year === undefined &&
            !historical
              ? BELOW_CATALOG_FLOOR
              : {}),
          };
        } catch (error) {
          this.logger.error(`Erreur getTypesByModel ${modeleId}:`, error);
          throw error;
        }
      },
      (page) => isCompleteVehiclePage(page, options),
    );
  }

  /**
   * 🔍 Rechercher des types
   */
  async searchTypes(
    query: string,
    options: TypeSearchOptions = {},
  ): Promise<VehicleResponse<VehicleType>> {
    if (!query?.trim()) {
      return await this.getTypes(options);
    }

    if (isBelowCatalogFloor(options.year))
      return emptyBelowCatalogFloor(options.page, options.limit);
    const cacheKey = `search_types:${query}:${JSON.stringify(options)}`;

    return await this.cacheService.getOrSet(
      CacheType.TYPES,
      cacheKey,
      async () => {
        try {
          this.logger.debug(`🔍 Recherche types: ${query}`);

          const { year, includeEngine = true } = options;

          const result = await readCatalogPage<VehicleType & ProductionPeriod>(
            (from, to) => {
              let dbQuery = this.client
                .from(TABLES.auto_type)
                .select(
                  `
              *,
              auto_modele!inner(
                modele_id,
                modele_name,
                modele_year_from,
                modele_year_to,
                auto_marque!inner(
                  marque_id,
                  marque_name
                )
              )
            `,
                )
                .eq('type_display', 1)
                .or(
                  `type_name.ilike.%${query}%,` +
                    `type_mine_code.ilike.%${query}%,` +
                    `type_cnit_code.ilike.%${query}%,` +
                    `type_engine_code.ilike.%${query}%`,
                )
                .range(from, to);

              // Filtres additionnels
              if (options.modeleId) {
                dbQuery = dbQuery.eq('auto_modele.modele_id', options.modeleId);
              }

              if (options.marqueId) {
                dbQuery = dbQuery.eq(
                  'auto_modele.auto_marque.marque_id',
                  options.marqueId,
                );
              }

              return dbQuery.order('type_name').order('type_id');
            },
            (type) => isVehicleOffered(type, year),
            options,
          );

          // Enrichissement si demandé
          return includeEngine
            ? {
                ...result,
                data: await this.enrichmentService.enrichVehicles(result.data),
              }
            : result;
        } catch (error) {
          this.logger.error(`Erreur searchTypes ${query}:`, error);
          throw error;
        }
      },
    );
  }

  /**
   * 📊 Obtenir les statistiques des types
   */
  async getTypeStats(): Promise<TypeStats> {
    const cacheKey = 'type_stats:global';

    return await this.cacheService.getOrSet(
      CacheType.TYPES,
      cacheKey,
      async () => {
        try {
          this.logger.debug('📊 Calcul des statistiques types');

          // Total des types
          const { count: totalTypes } = await this.client
            .from(TABLES.auto_type)
            .select('type_id', { count: 'exact' });

          // Types actifs
          const { count: activeTypes } = await this.client
            .from(TABLES.auto_type)
            .select('type_id', { count: 'exact' })
            .eq('type_display', 1);

          // Types avec moteur
          const { count: typesWithEngine } = await this.client
            .from(TABLES.auto_type)
            .select('type_id', { count: 'exact' })
            .eq('type_display', 1)
            .not('type_engine_code', 'is', null);

          // Par année
          const { data: yearData } = await this.client
            .from(TABLES.auto_type)
            .select('type_year')
            .eq('type_display', 1)
            .not('type_year', 'is', null);

          const byYear: Record<number, number> = {};
          yearData?.forEach((item) => {
            if (item.type_year) {
              byYear[item.type_year] = (byYear[item.type_year] || 0) + 1;
            }
          });

          // Top moteurs
          const topEngines = await this.getTopEngines();

          return {
            totalTypes: totalTypes || 0,
            activeTypes: activeTypes || 0,
            typesWithEngine: typesWithEngine || 0,
            byYear,
            topEngines,
          };
        } catch (error) {
          this.logger.error('Erreur getTypeStats:', error);
          return {
            totalTypes: 0,
            activeTypes: 0,
            typesWithEngine: 0,
            byYear: {},
            topEngines: [],
          };
        }
      },
    );
  }

  /**
   * 🏆 Obtenir le top des moteurs
   */
  private async getTopEngines(limit: number = 10): Promise<
    Array<{
      engineCode: string;
      count: number;
    }>
  > {
    try {
      const { data } = await this.client
        .from(TABLES.auto_type)
        .select('type_engine_code')
        .eq('type_display', 1)
        .not('type_engine_code', 'is', null);

      // Compter les occurrences
      const engineCounts = new Map<string, number>();
      data?.forEach((item) => {
        if (item.type_engine_code) {
          const code = item.type_engine_code;
          engineCounts.set(code, (engineCounts.get(code) || 0) + 1);
        }
      });

      return Array.from(engineCounts.entries())
        .map(([engineCode, count]) => ({ engineCode, count }))
        .sort((a, b) => b.count - a.count)
        .slice(0, limit);
    } catch (error) {
      this.logger.error('Erreur getTopEngines:', error);
      return [];
    }
  }

  /**
   * 🔧 Obtenir tous les types d'un modèle (pour sélecteurs)
   */
  async getTypesForSelect(modeleId: number): Promise<
    Array<{
      id: number;
      name: string;
      year?: number;
      engineCode?: string;
    }>
  > {
    const cacheKey = `types_select:${modeleId}`;

    return await this.cacheService.getOrSet(
      CacheType.TYPES,
      cacheKey,
      async () => {
        try {
          const { data, error } = await this.client
            .from(TABLES.auto_type)
            .select('type_id, type_name, type_year, type_engine_code')
            .eq('type_modele_id', modeleId)
            .eq('type_display', 1)
            .order('type_name');

          if (error) {
            this.logger.error('Erreur getTypesForSelect:', error);
            return [];
          }

          return (data || []).map((type) => ({
            id: type.type_id,
            name: type.type_name,
            year: type.type_year,
            engineCode: type.type_engine_code,
          }));
        } catch (error) {
          this.logger.error('Erreur getTypesForSelect:', error);
          return [];
        }
      },
    );
  }

  /**
   * 🔄 Vérifier si un type existe
   */
  async typeExists(typeId: number): Promise<boolean> {
    try {
      const type = await this.getTypeById(typeId, false);
      return type !== null;
    } catch (error) {
      this.logger.error(`Erreur typeExists ${typeId}:`, error);
      return false;
    }
  }

  /**
   * 📅 Obtenir les années disponibles pour un modèle
   */
  async getYearsByModel(modeleId: number): Promise<number[]> {
    const cacheKey = `years_by_model:${modeleId}`;

    return await this.cacheService.getOrSet(
      CacheType.TYPES,
      cacheKey,
      async () => {
        try {
          const { data, error } = await this.client
            .from(TABLES.auto_type)
            .select('type_year')
            .eq('type_modele_id', modeleId)
            .eq('type_display', 1)
            .not('type_year', 'is', null)
            .order('type_year', { ascending: false });

          if (error) {
            this.logger.error('Erreur getYearsByModel:', error);
            return [];
          }

          // Supprimer les doublons et trier
          const years = [
            ...new Set(
              data?.map((item) => item.type_year).filter(Boolean) || [],
            ),
          ];
          return years.sort((a, b) => b - a);
        } catch (error) {
          this.logger.error(`Erreur getYearsByModel ${modeleId}:`, error);
          return [];
        }
      },
    );
  }

  /**
   * 🔧 Obtenir les codes moteur disponibles pour un modèle
   */
  async getEngineCodesByModel(modeleId: number): Promise<string[]> {
    const cacheKey = `engine_codes_by_model:${modeleId}`;

    return await this.cacheService.getOrSet(
      CacheType.TYPES,
      cacheKey,
      async () => {
        try {
          const { data, error } = await this.client
            .from(TABLES.auto_type)
            .select('type_engine_code')
            .eq('type_modele_id', modeleId)
            .eq('type_display', 1)
            .not('type_engine_code', 'is', null)
            .order('type_engine_code');

          if (error) {
            this.logger.error('Erreur getEngineCodesByModel:', error);
            return [];
          }

          // Supprimer les doublons
          const engines = [
            ...new Set(
              data?.map((item) => item.type_engine_code).filter(Boolean) || [],
            ),
          ];
          return engines.sort();
        } catch (error) {
          this.logger.error(`Erreur getEngineCodesByModel ${modeleId}:`, error);
          return [];
        }
      },
    );
  }

  /**
   * 🔍 Obtenir les suggestions de types (autocomplete)
   */
  async getTypeSuggestions(
    query: string,
    modeleId?: number,
    limit: number = 10,
  ): Promise<string[]> {
    if (!query?.trim()) return [];

    const cacheKey = `type_suggestions:${query}:${modeleId || 'all'}:${limit}`;

    return await this.cacheService.getOrSet(
      CacheType.TYPES,
      cacheKey,
      async () => {
        try {
          let dbQuery = this.client
            .from(TABLES.auto_type)
            .select('type_name')
            .eq('type_display', 1)
            .ilike('type_name', `%${query}%`)
            .limit(limit)
            .order('type_name');

          if (modeleId) {
            dbQuery = dbQuery.eq('type_modele_id', modeleId);
          }

          const { data } = await dbQuery;

          return data?.map((t) => t.type_name) || [];
        } catch (error) {
          this.logger.error(`Erreur getTypeSuggestions ${query}:`, error);
          return [];
        }
      },
    );
  }

  /**
   * 📋 Obtenir le résumé d'un type avec enrichissement
   */
  async getTypeSummary(typeId: number): Promise<{
    type: VehicleType;
    enriched: boolean;
    relatedTypes: VehicleType[];
  } | null> {
    const cacheKey = `type_summary:${typeId}`;

    return await this.cacheService.getOrSet(
      CacheType.TYPES,
      cacheKey,
      async () => {
        try {
          // Type principal avec enrichissement
          const type = await this.getTypeById(typeId, true);
          if (!type) return null;

          // Types similaires du même modèle
          const { data: relatedData } = await this.client
            .from(TABLES.auto_type)
            .select(
              `
              *,
              auto_modele!inner(
                modele_id,
                modele_name,
                auto_marque!inner(
                  marque_id,
                  marque_name
                )
              )
            `,
            )
            .eq(
              'type_modele_id',
              ((type as any).auto_modele as any)?.modele_id ||
                (type as any).type_modele_id,
            )
            .eq('type_display', 1)
            .neq('type_id', typeId)
            .limit(5)
            .order('type_name');

          const relatedTypes = await this.enrichmentService.enrichVehicles(
            relatedData || [],
          );

          return {
            type,
            enriched: !!(type as any).engineDetails?.enriched,
            relatedTypes,
          };
        } catch (error) {
          this.logger.error(`Erreur getTypeSummary ${typeId}:`, error);
          return null;
        }
      },
    );
  }
}
