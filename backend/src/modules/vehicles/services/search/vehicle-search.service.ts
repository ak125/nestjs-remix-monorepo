import { TABLES } from '@repo/database-types';
import { Injectable, Logger } from '@nestjs/common';
import { SupabaseBaseService } from '@database/services/supabase-base.service';
import { VehicleCacheService, CacheType } from '../core/vehicle-cache.service';
import { VehicleEnrichmentService } from '../core/vehicle-enrichment.service';
import { PaginationOptions, VehicleResponse } from '../../types/vehicle.types';
import { ilikeContains } from '@common/utils/postgrest-filter.util';
import {
  emptyBelowCatalogFloor,
  isBelowCatalogFloor,
  isModelInCatalog,
  isOfferedInCatalog,
  isVehicleOffered,
  readCatalogPage,
} from '../../utils/production-period';

/**
 * 🔍 VEHICLE SEARCH SERVICE - Service de recherche avancée pour véhicules
 *
 * Responsabilités :
 * - Recherche par code (Mine, CNIT, etc.)
 * - Recherche textuelle avancée
 * - Recherche multi-critères
 * - Gestion de la pagination
 * - Cache des résultats de recherche
 */

export interface SearchCriteria {
  query?: string;
  marque?: string;
  modele?: string;
  annee?: number;
  type?: string;
  engineCode?: string;
}

export interface AdvancedSearchOptions extends PaginationOptions {
  searchIn?: string[]; // ['marque', 'modele', 'type']
  exactMatch?: boolean;
  includeEngine?: boolean;
}

@Injectable()
export class VehicleSearchService extends SupabaseBaseService {
  protected readonly logger = new Logger(VehicleSearchService.name);

  constructor(
    private readonly cacheService: VehicleCacheService,
    private readonly enrichmentService: VehicleEnrichmentService,
  ) {
    super();
    this.logger.log('🔍 VehicleSearchService initialisé');
  }

  /**
   * 🔍 Recherche par code (Mine, CNIT, etc.)
   */
  async searchByCode(
    code: string,
    options: PaginationOptions = {},
  ): Promise<VehicleResponse<any>> {
    if (!code?.trim()) {
      return {
        success: true,
        data: [],
        total: 0,
        page: 0,
        limit: options.limit || 50,
      };
    }

    if (isBelowCatalogFloor(options.year))
      return emptyBelowCatalogFloor(options.page, options.limit);
    const cacheKey = `code:${code}:${JSON.stringify(options)}`;

    return await this.cacheService.getOrSet(
      CacheType.SEARCH,
      cacheKey,
      async () => {
        try {
          this.logger.debug(`🔍 Recherche par code: ${code}`);

          const result = await readCatalogPage(
            (from, to) => {
              // Recherche dans auto_type avec jointures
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

              // Recherche flexible par code
              query = query.or(
                `type_mine_code.ilike.${ilikeContains(code)},` +
                  `type_cnit_code.ilike.${ilikeContains(code)},` +
                  `type_name.ilike.${ilikeContains(code)}`,
              );

              return query.order('type_name').order('type_id');
            },
            (type) => isVehicleOffered(type, options.year),
            options,
          );

          return {
            ...result,
            data: await this.enrichmentService.enrichVehicles(result.data),
          };
        } catch (error) {
          this.logger.error(`Erreur searchByCode ${code}:`, error);
          throw error;
        }
      },
    );
  }

  /**
   * 🔍 Recherche textuelle avancée
   */
  async searchAdvanced(
    criteria: SearchCriteria,
    options: AdvancedSearchOptions = {},
  ): Promise<VehicleResponse<any>> {
    const { query } = criteria;
    if (!query?.trim()) {
      return {
        success: true,
        data: [],
        total: 0,
        page: 0,
        limit: options.limit || 50,
      };
    }

    const year = criteria.annee ?? options.year;
    if (isBelowCatalogFloor(year))
      return emptyBelowCatalogFloor(options.page, options.limit);
    const cacheKey = this.cacheService.generateSearchKey({
      ...criteria,
      ...options,
    });

    return await this.cacheService.getOrSet(
      CacheType.SEARCH,
      cacheKey,
      async () => {
        try {
          this.logger.debug(`🔍 Recherche avancée: ${query}`);

          const { searchIn = ['marque', 'modele', 'type'] } = options;

          const result = await readCatalogPage(
            (from, to) => {
              // Construction de la requête avec jointures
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
                .range(from, to);

              // Construction des conditions de recherche
              const searchConditions: string[] = [];

              if (searchIn.includes('marque')) {
                searchConditions.push(
                  `auto_modele.auto_marque.marque_name.ilike.${ilikeContains(query)}`,
                );
              }

              if (searchIn.includes('modele')) {
                searchConditions.push(
                  `auto_modele.modele_name.ilike.${ilikeContains(query)}`,
                );
              }

              if (searchIn.includes('type')) {
                searchConditions.push(
                  `type_name.ilike.${ilikeContains(query)}`,
                );
              }

              // Ajout de critères spécifiques
              if (criteria.marque) {
                dbQuery = dbQuery.eq(
                  'auto_modele.auto_marque.marque_name',
                  criteria.marque,
                );
              }

              if (criteria.modele) {
                dbQuery = dbQuery.eq(
                  'auto_modele.modele_name',
                  criteria.modele,
                );
              }

              if (criteria.engineCode) {
                dbQuery = dbQuery.ilike(
                  'type_engine_code',
                  `%${criteria.engineCode}%`,
                );
              }

              // Application des conditions de recherche
              if (searchConditions.length > 0) {
                dbQuery = dbQuery.or(searchConditions.join(','));
              }

              return dbQuery
                .order(
                  'auto_modele.auto_marque.marque_name, auto_modele.modele_name, type_name',
                )
                .order('type_id');
            },
            (type) => isVehicleOffered(type, year),
            { ...options, year },
          );

          // Enrichissement si demandé
          return options.includeEngine === false
            ? result
            : {
                ...result,
                data: await this.enrichmentService.enrichVehicles(result.data),
              };
        } catch (error) {
          this.logger.error('Erreur searchAdvanced:', error);
          throw error;
        }
      },
    );
  }

  /**
   * 🔍 Recherche par CNIT
   */
  async searchByCnit(
    cnitCode: string,
    options: PaginationOptions = {},
  ): Promise<VehicleResponse<any>> {
    if (!cnitCode?.trim()) {
      return {
        success: true,
        data: [],
        total: 0,
        page: 0,
        limit: options.limit || 50,
      };
    }

    if (isBelowCatalogFloor(options.year))
      return emptyBelowCatalogFloor(options.page, options.limit);
    const cacheKey = `cnit:${cnitCode}:${JSON.stringify(options)}`;

    return await this.cacheService.getOrSet(
      CacheType.SEARCH,
      cacheKey,
      async () => {
        try {
          this.logger.debug(`🔍 Recherche par CNIT: ${cnitCode}`);

          const result = await readCatalogPage(
            (from, to) =>
              this.client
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
                .ilike('type_cnit_code', `%${cnitCode}%`)
                .range(from, to)
                .order('type_name')
                .order('type_id'),
            (type) => isVehicleOffered(type, options.year),
            options,
          );

          return {
            ...result,
            data: await this.enrichmentService.enrichVehicles(result.data),
          };
        } catch (error) {
          this.logger.error(`Erreur searchByCnit ${cnitCode}:`, error);
          throw error;
        }
      },
    );
  }

  /**
   * 🔍 Recherche multi-critères avec filtres
   */
  async searchWithFilters(
    filters: SearchCriteria & PaginationOptions,
  ): Promise<VehicleResponse<any>> {
    const year = filters.annee ?? filters.year;
    if (isBelowCatalogFloor(year))
      return emptyBelowCatalogFloor(filters.page, filters.limit);
    const cacheKey = this.cacheService.generateSearchKey(filters);

    return await this.cacheService.getOrSet(
      CacheType.SEARCH,
      cacheKey,
      async () => {
        try {
          this.logger.debug('🔍 Recherche avec filtres:', filters);

          const result = await readCatalogPage(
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

              // Application des filtres
              if (filters.marque) {
                query = query.eq(
                  'auto_modele.auto_marque.marque_name',
                  filters.marque,
                );
              }

              if (filters.modele) {
                query = query.eq('auto_modele.modele_name', filters.modele);
              }

              if (filters.type) {
                query = query.ilike('type_name', `%${filters.type}%`);
              }

              if (filters.engineCode) {
                query = query.ilike(
                  'type_engine_code',
                  `%${filters.engineCode}%`,
                );
              }

              if (filters.query) {
                query = query.or(
                  `auto_modele.auto_marque.marque_name.ilike.${ilikeContains(filters.query)},` +
                    `auto_modele.modele_name.ilike.${ilikeContains(filters.query)},` +
                    `type_name.ilike.${ilikeContains(filters.query)}`,
                );
              }

              return query
                .order(
                  'auto_modele.auto_marque.marque_name, auto_modele.modele_name, type_name',
                )
                .order('type_id');
            },
            (type) => isVehicleOffered(type, year),
            { ...filters, year },
          );

          return {
            ...result,
            data: await this.enrichmentService.enrichVehicles(result.data),
          };
        } catch (error) {
          this.logger.error('Erreur searchWithFilters:', error);
          throw error;
        }
      },
    );
  }

  /**
   * 🔍 Suggestions de recherche (autocomplete)
   */
  async getSuggestions(
    query: string,
    type: 'marque' | 'modele' | 'type' = 'marque',
    limit: number = 10,
  ): Promise<string[]> {
    if (!query?.trim()) return [];

    const cacheKey = `suggestions:${type}:${query}:${limit}`;

    return await this.cacheService.getOrSet(
      CacheType.SEARCH,
      cacheKey,
      async () => {
        try {
          let suggestions: string[] = [];

          switch (type) {
            case 'marque':
              const { data: marques } = await this.client
                .from(TABLES.auto_marque)
                .select('marque_name')
                .eq('marque_display', 1)
                .ilike('marque_name', `%${query}%`)
                .limit(limit)
                .order('marque_name');

              suggestions = marques?.map((m) => m.marque_name) || [];
              break;

            case 'modele':
              const { data: modeles } = await readCatalogPage(
                (from, to) =>
                  this.client
                    .from(TABLES.auto_modele)
                    .select('modele_name, modele_year_from, modele_year_to')
                    .eq('modele_display', 1)
                    .ilike('modele_name', `%${query}%`)
                    .range(from, to)
                    .order('modele_name')
                    .order('modele_id'),
                (modele) => isModelInCatalog(modele),
                { limit },
              );

              suggestions = modeles.map((m) => m.modele_name);
              break;

            case 'type':
              const { data: types } = await readCatalogPage(
                (from, to) =>
                  this.client
                    .from(TABLES.auto_type)
                    .select('type_name, type_year_from, type_year_to')
                    .eq('type_display', 1)
                    .ilike('type_name', `%${query}%`)
                    .range(from, to)
                    .order('type_name')
                    .order('type_id'),
                (type) => isOfferedInCatalog(type),
                { limit },
              );

              suggestions = types.map((t) => t.type_name);
              break;
          }

          return suggestions;
        } catch (error) {
          this.logger.error(`Erreur suggestions ${type}:`, error);
          return [];
        }
      },
    );
  }
}
