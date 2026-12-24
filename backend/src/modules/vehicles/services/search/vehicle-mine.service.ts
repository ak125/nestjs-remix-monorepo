import { Injectable, Logger } from '@nestjs/common';
import { TABLES } from '@repo/database-types';
import { SupabaseBaseService } from '@database/services/supabase-base.service';
import { VehicleCacheService, CacheType } from '../core/vehicle-cache.service';
import { VehicleEnrichmentService } from '../core/vehicle-enrichment.service';
import { PaginationOptions, VehicleResponse } from '../../types/vehicle.types';
import { ilikeContains } from '@common/utils/postgrest-filter.util';
import {
  emptyBelowCatalogFloor,
  isBelowCatalogFloor,
  isVehicleOffered,
  readCatalogPage,
} from '../../utils/production-period';

/**
 * ⛏️ VEHICLE MINE SERVICE - Service dédié aux recherches par codes Mine
 *
 * Responsabilités :
 * - Recherche par code mine exact
 * - Recherche par type mine
 * - Obtention des codes mine par modèle
 * - Gestion des variantes mine
 * - Cache spécialisé pour les codes mine
 */

export interface MineSearchOptions extends PaginationOptions {
  exactMatch?: boolean;
  includeVariants?: boolean;
  sortBy?: 'code' | 'name' | 'date';
}

export interface MineInfo {
  mine_code: string;
  type_id: string;
  type_name: string;
  modele_name: string;
  marque_name: string;
  variants?: number;
}

@Injectable()
export class VehicleMineService extends SupabaseBaseService {
  protected readonly logger = new Logger(VehicleMineService.name);

  constructor(
    private readonly cacheService: VehicleCacheService,
    private readonly enrichmentService: VehicleEnrichmentService,
  ) {
    super();
    this.logger.log('⛏️ VehicleMineService initialisé');
  }

  /**
   * ⛏️ Recherche par code mine exact
   */
  async searchByMineCode(
    mineCode: string,
    options: MineSearchOptions = {},
  ): Promise<VehicleResponse<any>> {
    if (!mineCode?.trim()) {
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
    const cacheKey = `mine_code:${mineCode}:${JSON.stringify(options)}`;

    return await this.cacheService.getOrSet(
      CacheType.MINE,
      cacheKey,
      async () => {
        try {
          this.logger.debug(`⛏️ Recherche par code mine: ${mineCode}`);

          const { exactMatch = false, year } = options;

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

              if (exactMatch) {
                query = query.eq('type_mine_code', mineCode);
              } else {
                query = query.ilike('type_mine_code', `%${mineCode}%`);
              }

              return query.order('type_mine_code').order('type_id');
            },
            (type) => isVehicleOffered(type, year),
            options,
          );

          return {
            ...result,
            data: await this.enrichmentService.enrichVehicles(result.data),
          };
        } catch (error) {
          this.logger.error(`Erreur searchByMineCode ${mineCode}:`, error);
          throw error;
        }
      },
    );
  }

  /**
   * ⛏️ Recherche par type mine avec patterns
   */
  async searchByMineType(
    minePattern: string,
    options: MineSearchOptions = {},
  ): Promise<VehicleResponse<any>> {
    if (!minePattern?.trim()) {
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
    const cacheKey = `mine_type:${minePattern}:${JSON.stringify(options)}`;

    return await this.cacheService.getOrSet(
      CacheType.MINE,
      cacheKey,
      async () => {
        try {
          this.logger.debug(`⛏️ Recherche par type mine: ${minePattern}`);

          const { sortBy = 'code', year } = options;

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
                .or(
                  `type_mine_code.ilike.${ilikeContains(minePattern)},` +
                    `type_name.ilike.${ilikeContains(minePattern)}`,
                )
                .range(from, to)
                .order(this.getSortColumn(sortBy))
                .order('type_id'),
            (type) => isVehicleOffered(type, year),
            options,
          );

          return {
            ...result,
            data: await this.enrichmentService.enrichVehicles(result.data),
          };
        } catch (error) {
          this.logger.error(`Erreur searchByMineType ${minePattern}:`, error);
          throw error;
        }
      },
    );
  }

  /**
   * ⛏️ Obtenir tous les codes mine d'un modèle
   */
  async getMinesByModel(
    modeleId: number,
    options: PaginationOptions = {},
  ): Promise<VehicleResponse<any>> {
    if (isBelowCatalogFloor(options.year))
      return emptyBelowCatalogFloor(options.page, options.limit);
    const cacheKey = `mines_by_model:${modeleId}:${JSON.stringify(options)}`;

    return await this.cacheService.getOrSet(
      CacheType.MINE,
      cacheKey,
      async () => {
        try {
          this.logger.debug(
            `⛏️ Récupération des codes mine pour modèle: ${modeleId}`,
          );

          const result = await readCatalogPage(
            (from, to) =>
              this.client
                .from(TABLES.auto_type)
                .select(
                  `
              type_id,
              type_name,
              type_mine_code,
              type_cnit_code,
              type_engine_code,
              type_year_from,
              type_year_to,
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
                .eq('auto_modele.modele_id', modeleId)
                .eq('type_display', 1)
                .not('type_mine_code', 'is', null)
                .range(from, to)
                .order('type_mine_code')
                .order('type_id'),
            (type) => isVehicleOffered(type, options.year),
            options,
          );

          return {
            ...result,
            data: await this.enrichmentService.enrichVehicles(result.data),
          };
        } catch (error) {
          this.logger.error(`Erreur getMinesByModel ${modeleId}:`, error);
          throw error;
        }
      },
    );
  }

  /**
   * ⛏️ Obtenir les informations d'un code mine spécifique
   */
  async getMineInfo(mineCode: string): Promise<MineInfo | null> {
    if (!mineCode?.trim()) return null;

    const cacheKey = `mine_info:${mineCode}`;

    return await this.cacheService.getOrSet(
      CacheType.MINE,
      cacheKey,
      async () => {
        try {
          const { data, error } = await this.client
            .from(TABLES.auto_type)
            .select(
              `
              type_mine_code,
              type_id,
              type_name,
              type_year_from,
              type_year_to,
              auto_modele!inner(
                modele_name,
                modele_year_from,
                modele_year_to,
                auto_marque!inner(
                  marque_name
                )
              )
            `,
            )
            .eq('type_mine_code', mineCode)
            .eq('type_display', 1)
            .single();

          if (error || !data || !isVehicleOffered(data)) {
            this.logger.debug(`Code mine non trouvé: ${mineCode}`);
            return null;
          }

          const autoModele = data.auto_modele as {
            modele_name?: string;
            auto_marque?: { marque_name?: string };
          } | null;
          return {
            mine_code: data.type_mine_code,
            type_id: data.type_id,
            type_name: data.type_name,
            modele_name: autoModele?.modele_name || 'Unknown',
            marque_name: autoModele?.auto_marque?.marque_name || 'Unknown',
          };
        } catch (error) {
          this.logger.error(`Erreur getMineInfo ${mineCode}:`, error);
          return null;
        }
      },
    );
  }

  /**
   * ⛏️ Obtenir les variantes d'un code mine
   */
  async getMineVariants(
    baseMineCode: string,
    options: PaginationOptions = {},
  ): Promise<VehicleResponse<any>> {
    if (isBelowCatalogFloor(options.year))
      return emptyBelowCatalogFloor(options.page, options.limit);
    const cacheKey = `mine_variants:${baseMineCode}:${JSON.stringify(options)}`;

    return await this.cacheService.getOrSet(
      CacheType.MINE,
      cacheKey,
      async () => {
        try {
          this.logger.debug(`⛏️ Recherche des variantes pour: ${baseMineCode}`);

          const { page = 0, limit = 20, year } = options;

          // Recherche des codes mine similaires (avec préfixe commun)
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
                .ilike('type_mine_code', `${baseMineCode}%`)
                .neq('type_mine_code', baseMineCode) // Exclure le code exact
                .range(from, to)
                .order('type_mine_code')
                .order('type_id'),
            (type) => isVehicleOffered(type, year),
            { page, limit, year },
          );

          return {
            ...result,
            data: await this.enrichmentService.enrichVehicles(result.data),
          };
        } catch (error) {
          this.logger.error(`Erreur getMineVariants ${baseMineCode}:`, error);
          throw error;
        }
      },
    );
  }

  /**
   * ⛏️ Statistiques des codes mine
   */
  async getMineStats(): Promise<{
    totalMines: number;
    byMarque: Record<string, number>;
    withEngine: number;
    withoutEngine: number;
  }> {
    const cacheKey = 'mine_stats:global';

    return await this.cacheService.getOrSet(
      CacheType.MINE,
      cacheKey,
      async () => {
        try {
          // Total des codes mine
          const { count: totalMines } = await this.client
            .from(TABLES.auto_type)
            .select('type_id', { count: 'exact' })
            .eq('type_display', 1)
            .not('type_mine_code', 'is', null);

          // Par marque
          const { data: byMarqueData } = await this.client
            .from(TABLES.auto_type)
            .select(
              `
              auto_modele!inner(
                auto_marque!inner(marque_name)
              )
            `,
            )
            .eq('type_display', 1)
            .not('type_mine_code', 'is', null);

          const byMarque: Record<string, number> = {};
          byMarqueData?.forEach((item) => {
            const autoModele = item.auto_modele as {
              auto_marque?: { marque_name?: string };
            } | null;
            const marque = autoModele?.auto_marque?.marque_name || 'Unknown';
            byMarque[marque] = (byMarque[marque] || 0) + 1;
          });

          // Avec/sans moteur
          const { count: withEngine } = await this.client
            .from(TABLES.auto_type)
            .select('type_id', { count: 'exact' })
            .eq('type_display', 1)
            .not('type_mine_code', 'is', null)
            .not('type_engine_code', 'is', null);

          return {
            totalMines: totalMines || 0,
            byMarque,
            withEngine: withEngine || 0,
            withoutEngine: (totalMines || 0) - (withEngine || 0),
          };
        } catch (error) {
          this.logger.error('Erreur getMineStats:', error);
          return {
            totalMines: 0,
            byMarque: {},
            withEngine: 0,
            withoutEngine: 0,
          };
        }
      },
    );
  }

  /**
   * 🔧 Utilitaire pour le tri
   */
  private getSortColumn(sortBy: string): string {
    switch (sortBy) {
      case 'code':
        return 'type_mine_code';
      case 'name':
        return 'type_name';
      case 'date':
        return 'created_at';
      default:
        return 'type_mine_code';
    }
  }

  /**
   * ⛏️ Validation d'un code mine
   */
  async validateMineCode(mineCode: string): Promise<{
    isValid: boolean;
    exists: boolean;
    suggestions?: string[];
  }> {
    if (!mineCode?.trim()) {
      return { isValid: false, exists: false };
    }

    try {
      // Vérifier l'existence
      const mineInfo = await this.getMineInfo(mineCode);
      const exists = mineInfo !== null;

      // Format basique de validation (peut être amélioré)
      const isValid = /^[A-Z0-9]{3,10}$/.test(mineCode.toUpperCase());

      // Suggestions si pas trouvé
      let suggestions: string[] = [];
      if (!exists && mineCode.length >= 3) {
        const { data } = await this.searchByMineType(mineCode, { limit: 5 });
        suggestions = data
          .map((item) => item.type_mine_code)
          .filter((code, index, arr) => arr.indexOf(code) === index)
          .slice(0, 5);
      }

      return {
        isValid,
        exists,
        suggestions: suggestions.length > 0 ? suggestions : undefined,
      };
    } catch (error) {
      this.logger.error(`Erreur validateMineCode ${mineCode}:`, error);
      return { isValid: false, exists: false };
    }
  }
}
