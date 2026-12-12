import { Injectable, ServiceUnavailableException } from '@nestjs/common';
import { SupabaseBaseService } from '@database/services/supabase-base.service';

/**
 * 🎯 COMPATIBILITY SERVICE V2
 * @description Service pour vérifier la compatibilité pièce/véhicule
 * @version 2.0.0
 * @pack Pack Confiance V2 - Killer Feature: Compatibilité Instantanée
 *
 * Provides:
 * - Direct compatibility check via pieces_type_rel
 * - OEM cross-reference matching
 * - Confidence scoring
 *
 * Performance: < 50ms via optimized SQL
 */
@Injectable()
export class CompatibilityService extends SupabaseBaseService {
  constructor() {
    super();
  }

  /**
   * 🎯 Check if a product is compatible with a vehicle type
   *
   * @param productId - The piece ID (pk_piece_id)
   * @param typeId - The vehicle type ID (type_id)
   * @returns Compatibility result with confidence score
   */
  async checkCompatibility(
    productId: number,
    typeId: number,
  ): Promise<CompatibilityResult> {
    const startTime = Date.now();
    this.logger.log(
      `🔍 [COMPAT] Checking compatibility: piece=${productId}, type=${typeId}`,
    );

    try {
      // 1. Check direct relation in pieces_type_rel
      const { data: directMatch, error: directError } = await this.client
        .from('pieces_type_rel')
        .select('ptr_id, ptr_piece_id, ptr_type_id')
        .eq('ptr_piece_id', productId)
        .eq('ptr_type_id', typeId)
        .limit(1)
        .maybeSingle();

      if (directError) {
        this.logger.error(`❌ [COMPAT] DB error: ${directError.message}`);
        return this.createErrorResult(directError.message);
      }

      // 2. If direct match found, return compatible
      if (directMatch) {
        const duration = Date.now() - startTime;
        this.logger.log(`✅ [COMPAT] Direct match found in ${duration}ms`);

        // Get vehicle info for display
        const vehicleInfo = await this.getVehicleInfo(typeId);

        return {
          isCompatible: true,
          confidenceScore: 100,
          source: 'direct',
          vehicle: vehicleInfo,
          duration: `${duration}ms`,
        };
      }

      // 3. No direct match = not compatible
      const duration = Date.now() - startTime;
      this.logger.log(`❌ [COMPAT] No match found in ${duration}ms`);

      const vehicleInfo = await this.getVehicleInfo(typeId);

      return {
        isCompatible: false,
        confidenceScore: 100,
        source: 'direct',
        vehicle: vehicleInfo,
        duration: `${duration}ms`,
      };
    } catch (error: unknown) {
      const message = error instanceof Error ? error.message : String(error);
      this.logger.error(`❌ [COMPAT] Exception: ${message}`);
      return this.createErrorResult(message);
    }
  }

  /**
   * 🚗 Get vehicle info for display
   */
  private async getVehicleInfo(
    typeId: number,
  ): Promise<VehicleInfoResult | undefined> {
    try {
      // Migrated from legacy types_vehicule → auto_type + auto_modele + auto_marque
      const { data: t, error } = await this.client
        .from('auto_type')
        .select('type_id, type_name, type_modele_id, type_marque_id')
        .eq('type_id', typeId)
        .single();

      if (error || !t) return undefined;

      const { data: m } = await this.client
        .from('auto_modele')
        .select('modele_id, modele_name')
        .eq('modele_id', t.type_modele_id)
        .single();

      const { data: b } = await this.client
        .from('auto_marque')
        .select('marque_id, marque_name')
        .eq('marque_id', t.type_marque_id)
        .single();

      return {
        typeId: t.type_id,
        typeName: t.type_name,
        modelId: m?.modele_id || 0,
        modelName: m?.modele_name || '',
        brandId: b?.marque_id || 0,
        brandName: b?.marque_name || '',
      };
    } catch {
      return undefined;
    }
  }

  /**
   * 🔍 Search vehicle by CNIT code
   *
   * @param cnit - The CNIT code from the vehicle registration card
   * @returns Vehicle info if found
   */
  async searchVehicleByCnit(cnit: string): Promise<VehicleSearchResult> {
    const startTime = Date.now();
    const cleanCnit = cnit.replace(/\s/g, '').toUpperCase();
    this.logger.log(`🔍 [CNIT] Searching for CNIT: ${cleanCnit}`);

    try {
      // Migrated from legacy types_vehicule → auto_type_number_code + auto_type
      const { data: cnitRow, error: cnitError } = await this.client
        .from('auto_type_number_code')
        .select('tnc_type_id, tnc_cnit')
        .eq('tnc_cnit', cleanCnit)
        .limit(1)
        .maybeSingle();

      if (cnitError) {
        this.logger.error(`❌ [CNIT] DB error: ${cnitError.message}`);
        return { found: false, error: cnitError.message };
      }

      if (!cnitRow) {
        const duration = Date.now() - startTime;
        this.logger.log(`⚠️ [CNIT] Not found in ${duration}ms`);
        return { found: false };
      }

      const vehicleInfo = await this.getVehicleInfo(
        Number(cnitRow.tnc_type_id),
      );
      const duration = Date.now() - startTime;

      if (!vehicleInfo) {
        this.logger.log(
          `⚠️ [CNIT] Type ${cnitRow.tnc_type_id} not found in ${duration}ms`,
        );
        return { found: false };
      }

      this.logger.log(
        `✅ [CNIT] Found: ${vehicleInfo.brandName} ${vehicleInfo.modelName} in ${duration}ms`,
      );

      return {
        found: true,
        vehicle: {
          ...vehicleInfo,
          cnit: cnitRow.tnc_cnit,
        },
      };
    } catch (error: unknown) {
      const errMsg = error instanceof Error ? error.message : String(error);
      this.logger.error(`❌ [CNIT] Exception: ${errMsg}`);
      return { found: false, error: errMsg };
    }
  }

  /**
   * 🔍 Motorisations rattachées à un numéro de Type Mine (ou CNIT)
   *
   * Un même numéro désigne souvent plusieurs motorisations (ex. BR2N06 :
   * 1.5 dCi 86 ch et 106 ch) : elles sont toutes rendues, aucune n'est choisie
   * ici. Une lecture en échec lève une 503, jamais une liste vide.
   *
   * @param typeMine - Numéro relevé sur le certificat d'immatriculation
   */
  async searchVehicleByTypeMine(
    typeMine: string,
  ): Promise<TypeMineSearchResult> {
    const code = typeMine.replace(/\s/g, '').toUpperCase();

    // Les numéros sont dans `tnc_cnit` ; `tnc_code` porte le pays.
    const rows = await this.readForTypeMine(
      'auto_type_number_code',
      this.client
        .from('auto_type_number_code')
        .select('tnc_type_id')
        .eq('tnc_cnit', code),
    );
    const typeIds = distinct(rows.map((row) => row.tnc_type_id));
    if (typeIds.length === 0) {
      return { found: false, vehicles: [], unlisted: 0 };
    }

    const types = await this.readForTypeMine(
      'auto_type',
      this.client
        .from('auto_type')
        .select(
          'type_id, type_alias, type_name, type_modele_id, type_marque_id, type_power_ps, type_fuel, type_year_from, type_year_to',
        )
        .in('type_id', typeIds)
        .eq('type_display', '1'),
    );
    const [models, brands] =
      types.length === 0
        ? [[], []]
        : await Promise.all([
            this.readForTypeMine(
              'auto_modele',
              this.client
                .from('auto_modele')
                .select('modele_id, modele_alias, modele_name')
                .in('modele_id', distinct(types.map((t) => t.type_modele_id))),
            ),
            this.readForTypeMine(
              'auto_marque',
              this.client
                .from('auto_marque')
                .select('marque_id, marque_alias, marque_name')
                .in('marque_id', distinct(types.map((t) => t.type_marque_id))),
            ),
          ]);
    const modelById = new Map(models.map((m) => [String(m.modele_id), m]));
    const brandById = new Map(brands.map((b) => [String(b.marque_id), b]));

    const vehicles = types
      .flatMap((type): TypeMineVehicle[] => {
        const model = modelById.get(String(type.type_modele_id));
        const brand = brandById.get(String(type.type_marque_id));
        if (!model || !brand) return [];
        return [
          {
            typeId: Number(type.type_id),
            typeName: type.type_name,
            typeAlias: type.type_alias || null,
            powerPs: toPositiveInt(type.type_power_ps),
            fuel: type.type_fuel || null,
            yearFrom: toPositiveInt(type.type_year_from),
            yearTo: toPositiveInt(type.type_year_to),
            modelId: Number(model.modele_id),
            modelName: model.modele_name,
            modelAlias: model.modele_alias || null,
            brandId: Number(brand.marque_id),
            brandName: brand.marque_name,
            brandAlias: brand.marque_alias || null,
          },
        ];
      })
      .sort(
        (a, b) =>
          a.brandName.localeCompare(b.brandName) ||
          a.modelName.localeCompare(b.modelName) ||
          a.typeName.localeCompare(b.typeName) ||
          (a.powerPs ?? 0) - (b.powerPs ?? 0) ||
          a.typeId - b.typeId,
      );

    return {
      found: vehicles.length > 0,
      vehicles,
      // Le numéro les désigne, mais le catalogue ne les affiche pas : à dire au
      // client, sinon la seule motorisation affichée passerait pour la sienne.
      unlisted: typeIds.length - vehicles.length,
    };
  }

  /** Lecture de la recherche Type Mine : une erreur devient une 503. */
  private async readForTypeMine<T>(
    table: string,
    query: PromiseLike<{
      data: T[] | null;
      error: { message: string } | null;
    }>,
  ): Promise<T[]> {
    let cause: string;
    try {
      const { data, error } = await query;
      if (!error && data) return data;
      cause = error?.message ?? 'réponse sans données';
    } catch (error: unknown) {
      cause = error instanceof Error ? error.message : String(error);
    }
    this.logger.error(`❌ [MINE] Lecture ${table} en échec : ${cause}`);
    throw new ServiceUnavailableException(
      'Recherche par Type Mine momentanément indisponible',
    );
  }

  /**
   * 📊 Get compatibility stats for a product
   *
   * @param productId - The piece ID
   * @returns Count of compatible vehicles
   */
  async getCompatibilityStats(productId: number): Promise<CompatibilityStats> {
    try {
      const { count, error } = await this.client
        .from('pieces_type_rel')
        .select('*', { count: 'exact', head: true })
        .eq('ptr_piece_id', productId);

      if (error) {
        return { compatibleVehiclesCount: 0, error: error.message };
      }

      return {
        compatibleVehiclesCount: count || 0,
      };
    } catch (error: unknown) {
      const message = error instanceof Error ? error.message : String(error);
      return { compatibleVehiclesCount: 0, error: message };
    }
  }

  /**
   * Create error result
   */
  private createErrorResult(errorMessage: string): CompatibilityResult {
    return {
      isCompatible: false,
      confidenceScore: 0,
      source: 'error',
      error: errorMessage,
    };
  }
}

// ============================================================================
// Types
// ============================================================================

export interface CompatibilityResult {
  isCompatible: boolean;
  confidenceScore: number;
  source: 'direct' | 'oem_match' | 'cross_reference' | 'inferred' | 'error';
  vehicle?: VehicleInfoResult;
  duration?: string;
  error?: string;
}

export interface VehicleInfoResult {
  typeId: number;
  typeName: string;
  modelId?: number;
  modelName?: string;
  brandId?: number;
  brandName?: string;
  cnit?: string;
}

export interface VehicleSearchResult {
  found: boolean;
  vehicle?: VehicleInfoResult;
  error?: string;
}

export interface TypeMineVehicle {
  typeId: number;
  typeName: string;
  typeAlias: string | null;
  powerPs: number | null;
  fuel: string | null;
  yearFrom: number | null;
  yearTo: number | null;
  modelId: number;
  modelName: string;
  modelAlias: string | null;
  brandId: number;
  brandName: string;
  brandAlias: string | null;
}

export interface TypeMineSearchResult {
  found: boolean;
  /** Toutes les motorisations du numéro présentes au catalogue. */
  vehicles: TypeMineVehicle[];
  /** Motorisations du même numéro absentes du catalogue. */
  unlisted: number;
}

export interface CompatibilityStats {
  compatibleVehiclesCount: number;
  error?: string;
}

// ============================================================================
// Helpers
// ============================================================================

function distinct<T>(values: T[]): T[] {
  return [...new Set(values)];
}

/** Colonnes TEXT : vide, « 0 » ou illisible = inconnu. */
function toPositiveInt(value: string | number | null): number | null {
  const parsed = Number.parseInt(String(value ?? ''), 10);
  return parsed > 0 ? parsed : null;
}
