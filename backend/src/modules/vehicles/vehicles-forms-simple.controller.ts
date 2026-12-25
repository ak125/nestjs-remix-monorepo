import {
  Controller,
  Get,
  Query,
  Logger,
  UseInterceptors,
  type ExecutionContext,
} from '@nestjs/common';
import { VEHICLE_CATALOG_MIN_YEAR } from '@repo/database-types';
import { VehiclesService } from './vehicles.service';
import { VehicleSearchService } from './services/search/vehicle-search.service';
import { VehicleTypesService } from './services/data/vehicle-types.service';
import { CacheInterceptor } from '@nestjs/cache-manager';
import { getErrorMessage, getErrorStack } from '@common/utils/error.utils';
import { StrictZodQueryValidationPipe } from '../../common/pipes/strict-zod-query-validation.pipe';
import {
  VehicleYearQuerySchema,
  type VehicleYearQueryDto,
} from './dto/vehicles-query.schema';
import { VEHICLE_CHOICES_CACHE_SCOPE } from './services/core/vehicle-cache.service';
import {
  BELOW_CATALOG_FLOOR,
  catalogYears,
  emptyBelowCatalogFloor,
  isBelowCatalogFloor,
  isOfferedInCatalog,
  type ProductionPeriod,
} from './utils/production-period';

const vehicleYearPipe = new StrictZodQueryValidationPipe(
  VehicleYearQuerySchema,
);

/** Même portée que le cache véhicule : une réponse d'avant le plancher est ignorée. */
export class VehicleFormsCacheInterceptor extends CacheInterceptor {
  protected trackBy(context: ExecutionContext): string | undefined {
    const url = super.trackBy(context);
    return typeof url === 'string'
      ? `${VEHICLE_CHOICES_CACHE_SCOPE}forms:${url}`
      : undefined;
  }
}

/**
 * 🚗 CONTROLLER VEHICLES FORMS - Version optimisée
 *
 * Controller pour les formulaires basé sur le service principal
 * Endpoints compatibles avec les anciens _form.get.car.*.php
 *
 * ✨ Nouvelles fonctionnalités:
 * - Logging détaillé avec métriques
 * - Mise en cache intelligente
 * - Gestion d'erreurs améliorée
 * - Monitoring des performances
 */
@Controller('api/vehicles/forms')
@UseInterceptors(VehicleFormsCacheInterceptor)
export class VehiclesFormsController {
  private readonly logger = new Logger(VehiclesFormsController.name);

  constructor(
    private readonly vehiclesService: VehiclesService,
    private readonly vehicleSearchService: VehicleSearchService,
    private readonly vehicleTypesService: VehicleTypesService,
  ) {}

  /**
   * GET /api/vehicles/forms/models
   * Tous les modèles avec marques
   */
  @Get('models')
  async getAllModels(
    @Query() query: Record<string, string>,
    @Query(vehicleYearPipe) { year }: VehicleYearQueryDto = {},
  ) {
    if (isBelowCatalogFloor(year)) return emptyBelowCatalogFloor();
    const startTime = Date.now();
    this.logger.log(
      `🔍 GET /models - search: ${query.search || 'none'}, limit: ${query.limit || 'default'}`,
    );

    try {
      // Use VehiclesService.searchAdvanced for now (different signature than VehicleSearchService)
      const result = await this.vehiclesService.searchAdvanced(
        query.search || '',
        1000,
        year,
      );

      const responseTime = Date.now() - startTime;
      this.logger.log(
        `✅ Models retrieved: ${result.models?.length || 0} items in ${responseTime}ms`,
      );

      return result.models;
    } catch (error) {
      const responseTime = Date.now() - startTime;
      this.logger.error(
        `❌ Error in getAllModels: ${getErrorMessage(error)} (${responseTime}ms)`,
        getErrorStack(error),
      );
      throw error;
    }
  }

  /**
   * GET /api/vehicles/forms/types
   * Tous les types avec modèles et marques
   */
  @Get('types')
  async getAllTypes(
    @Query() query: Record<string, string>,
    @Query(vehicleYearPipe) { year }: VehicleYearQueryDto = {},
  ) {
    if (isBelowCatalogFloor(year)) return emptyBelowCatalogFloor();
    const startTime = Date.now();
    this.logger.log(
      `🔍 GET /types - modelId: ${query.modelId || 'none'}, search: ${query.search || 'none'}`,
    );

    try {
      // Si modelId est fourni, utiliser l'endpoint spécifique
      if (query.modelId) {
        const result = await this.vehicleTypesService.getTypesByModel(
          parseInt(query.modelId, 10),
          {
            search: query.search,
            limit: parseInt(query.limit) || 200,
            page: parseInt(query.page) || 0,
            includeEngine: true,
            year,
          },
        );
        // Modèle entièrement antérieur au plancher : dire pourquoi c'est vide.
        if (result.code) return result;

        // Adapter le format pour correspondre à celui attendu par le TypeSelector
        const formattedTypes = result.data.map((type) => ({
          type_id: type.id,
          type_name: type.name,
          type_year_from: type.yearFrom,
          type_year_to: type.yearTo,
          type_engine_description: type.engine,
          type_power_ps: type.power ? parseInt(type.power) : undefined,
          type_power_kw: type.powerKw ? parseInt(type.powerKw) : undefined,
        }));

        const responseTime = Date.now() - startTime;
        this.logger.log(
          `✅ Types by model retrieved: ${formattedTypes.length} items in ${responseTime}ms`,
        );
        return formattedTypes;
      }

      // Sinon, récupérer tous les types via VehiclesService (same signature)
      const result = await this.vehiclesService.searchAdvanced(
        query.search || '',
        2000,
        year,
      );

      const responseTime = Date.now() - startTime;
      this.logger.log(
        `✅ All types retrieved: ${result.types?.length || 0} items in ${responseTime}ms`,
      );
      return result.types;
    } catch (error) {
      const responseTime = Date.now() - startTime;
      this.logger.error(
        `❌ Error in getAllTypes: ${getErrorMessage(error)} (${responseTime}ms)`,
        getErrorStack(error),
      );
      throw error;
    }
  }

  /**
   * GET /api/vehicles/forms/search
   * Recherche complète
   */
  @Get('search')
  async searchVehicles(
    @Query() query: Record<string, string>,
    @Query(vehicleYearPipe) { year }: VehicleYearQueryDto = {},
  ) {
    // Use VehiclesService.searchAdvanced for now (different signature than VehicleSearchService)
    return this.vehiclesService.searchAdvanced(
      query.q || query.search || '',
      100,
      year,
    );
  }

  /**
   * GET /api/vehicles/forms/years
   * Années disponibles pour un type
   */
  @Get('years')
  async getAllYears(
    @Query() query: Record<string, string>,
    @Query(vehicleYearPipe) { year }: VehicleYearQueryDto = {},
  ) {
    const toYears = (years: number[]) => ({
      years: years.map((y) => ({ year: y, count: 1, available: true })),
      totalYears: years.length,
    });
    if (isBelowCatalogFloor(year))
      return { ...toYears([]), ...BELOW_CATALOG_FLOOR };

    // Si typeId est fourni, récupérer directement le type pour ses années
    if (query.typeId) {
      const specificType = await this.vehicleTypesService.getTypeById(
        parseInt(query.typeId, 10),
      );

      if (specificType) {
        // Le service rend la ligne de la base : ses dates sont `type_year_*`.
        const period = specificType as unknown as ProductionPeriod;

        return {
          ...toYears(catalogYears(period)),
          typeId: query.typeId,
          ...(isOfferedInCatalog(period) === false ? BELOW_CATALOG_FLOOR : {}),
        };
      }
    }

    // Sinon, retourner une plage d'années génériques
    return toYears(catalogYears({ type_year_from: VEHICLE_CATALOG_MIN_YEAR }));
  }

  /**
   * GET /api/vehicles/forms/stats
   * Statistiques des véhicules avec monitoring avancé
   */
  @Get('stats')
  async getStats() {
    const startTime = Date.now();
    this.logger.log('📊 GET /stats - Fetching vehicle statistics');

    try {
      const stats = await this.vehiclesService.getVehicleStats();
      const responseTime = Date.now() - startTime;

      this.logger.log(
        `✅ Stats retrieved: ${JSON.stringify({
          brands: stats.totalBrands,
          models: stats.totalModels,
          types: stats.totalTypes,
          products: stats.totalProducts,
          responseTime: `${responseTime}ms`,
        })}`,
      );

      return {
        ...stats,
        performance: {
          responseTime,
          timestamp: new Date().toISOString(),
        },
      };
    } catch (error) {
      const responseTime = Date.now() - startTime;
      this.logger.error(
        `❌ Error in getStats: ${getErrorMessage(error)} (${responseTime}ms)`,
        getErrorStack(error),
      );

      return {
        totalBrands: 0,
        totalModels: 0,
        totalTypes: 0,
        totalProducts: 0,
        error: 'Erreur lors du chargement des statistiques',
        performance: {
          responseTime,
          timestamp: new Date().toISOString(),
          hasError: true,
        },
      };
    }
  }

  /**
   * GET /api/vehicles/forms/compatible-products
   * Recherche de produits compatibles
   */
  @Get('compatible-products')
  async getCompatibleProducts(@Query() query: Record<string, string>) {
    try {
      const { modelId, typeId, year } = query;

      if (!modelId && !typeId && !year) {
        return {
          products: [],
          total: 0,
          message: 'Aucun critère de recherche fourni',
        };
      }

      // Pour le moment, retournons des données simulées
      // En production, ceci ferait appel à votre service de produits
      const mockProducts = [
        {
          id: '1',
          name: 'Filtre à huile premium',
          reference: 'FO-2024-001',
          price: 24.99,
          brand: 'AutoParts Pro',
          category: 'Filtration',
          description:
            'Filtre à huile haute performance pour moteurs essence et diesel',
        },
        {
          id: '2',
          name: 'Plaquettes de frein avant',
          reference: 'BR-2024-045',
          price: 89.99,
          brand: 'SafeBrake',
          category: 'Freinage',
          description: 'Plaquettes de frein céramiques longue durée',
        },
        {
          id: '3',
          name: "Bougies d'allumage (x4)",
          reference: 'SP-2024-123',
          price: 45.99,
          brand: 'IgnitionMax',
          category: 'Allumage',
          description: 'Jeu de 4 bougies iridium haute performance',
        },
      ];

      return {
        products: mockProducts,
        total: mockProducts.length,
        searchCriteria: {
          modelId,
          typeId,
          year,
        },
      };
    } catch (error) {
      this.logger.error(`Erreur dans getCompatibleProducts: ${error}`);
      return {
        products: [],
        total: 0,
        error: 'Erreur lors de la recherche de produits',
      };
    }
  }
}
