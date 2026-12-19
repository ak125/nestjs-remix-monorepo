/**
 * Enhanced Vehicle API Service (v2)
 * - Unifié: utilisable côté Remix (client/loader) et côté Nest si besoin
 * - Typage via @repo/database-types
 * - Backend retourne { data, page, limit, total } ("success" optionnel) → mapping standardisé
 */

import {
  type VehicleBrand,
  type VehicleModel,
  type VehicleType,
  type PaginationOptions,
} from "@repo/database-types";
import { VEHICLE_CATALOG_MIN_YEAR } from "@repo/database-types/constants";

type VehicleResponse<T> = {
  data?: T;
  page?: number;
  limit?: number;
  total?: number;
  incomplete?: boolean;
  message?: string;
  success?: boolean;
};

// --- Helpers ---

const DEFAULT_HEADERS: HeadersInit = { "Content-Type": "application/json" };
const DEFAULT_TIMEOUT_MS = 15000;

function resolveBaseUrl(): string {
  // Côté browser, même origine
  if (typeof window !== "undefined") return window.location.origin;
  // Côté serveur (loaders Remix, scripts), utilisez une env si différent
  return process.env.API_BASE_URL || "http://localhost:3000";
}

async function httpJSON<T>(
  url: string,
  init?: RequestInit,
  timeoutMs: number = DEFAULT_TIMEOUT_MS,
): Promise<T> {
  const controller = new AbortController();
  const id = setTimeout(() => controller.abort(), timeoutMs);
  try {
    const res = await fetch(url, {
      headers: DEFAULT_HEADERS,
      signal: controller.signal,
      ...init,
    });
    if (!res.ok) {
      throw new Error(`HTTP ${res.status} ${res.statusText} for ${url}`);
    }
    return (await res.json()) as T;
  } finally {
    clearTimeout(id);
  }
}

// Une réponse mal formée ne prouve pas l’absence de véhicules.
function vehicleRows<T>(response: VehicleResponse<T[]>): T[] {
  if (
    (response?.success !== undefined && response.success !== true) ||
    !Array.isArray(response?.data)
  ) {
    throw new Error("Réponse véhicule invalide");
  }
  return response.data;
}

function positiveInteger(value: unknown): number {
  const number =
    typeof value === "string" && /^[0-9]+$/.test(value) ? Number(value) : value;
  if (
    typeof number !== "number" ||
    !Number.isSafeInteger(number) ||
    number < 1
  ) {
    throw new Error("Entier véhicule invalide");
  }
  return number;
}

// Même convention que VehicleModelsService.getModelsByBrand pour une borne ouverte.
function productionBound(value: unknown): number | undefined {
  if (value == null || value === 0) return undefined;
  const text = typeof value === "string" ? value.trim() : value;
  if (typeof text === "string" && /^0*$/.test(text)) return undefined;
  // Une année seule, ou une date ISO dont on retient l’année comme le serveur.
  if (typeof text === "string" || typeof text === "number") {
    const match = /^([1-9][0-9]{3})(?:-(0[1-9]|1[0-2])(?:-([0-9]{2}))?)?$/.exec(
      String(text),
    );
    if (match) {
      const year = Number(match[1]);
      if (!match[3]) return year;
      const lastDay = new Date(
        Date.UTC(year, Number(match[2]), 0),
      ).getUTCDate();
      if (Number(match[3]) >= 1 && Number(match[3]) <= lastDay) return year;
    }
  }
  throw new Error("Borne de production invalide");
}

function optionRow(row: unknown, level: "marque" | "modele" | "type") {
  if (!row || typeof row !== "object" || Array.isArray(row))
    throw new Error("Choix véhicule invalide");
  const value = row as Record<string, unknown>;
  positiveInteger(value[level + "_id"]);
  const name = value[level + "_name"];
  const alias = value[level + "_alias"];
  if (
    typeof name !== "string" ||
    !name.trim() ||
    (alias != null && typeof alias !== "string")
  ) {
    throw new Error("Libellé véhicule invalide");
  }
  return value;
}

function toSearchParams(
  opts?: Record<string, string | number | boolean | undefined>,
) {
  const sp = new URLSearchParams();
  if (!opts) return sp;
  for (const [k, v] of Object.entries(opts)) {
    if (v === undefined || v === null) continue;
    sp.append(k, String(v));
  }
  return sp;
}

// --- Mapping utilitaires (backend → types unifiés) ---

export function parseVehicleBrands(
  response: VehicleResponse<unknown[]>,
): VehicleBrand[] {
  return vehicleRows(response).map((row) => mapBrand(optionRow(row, "marque")));
}

function mapBrand(raw: any): VehicleBrand {
  return {
    marque_id: Number(raw.marque_id),
    marque_name: String(raw.marque_name),
    marque_alias: String(
      raw.marque_alias ?? raw.marque_name?.toLowerCase().replace(/\s+/g, "-"),
    ),
    marque_display: Number(raw.marque_display ?? 1),
    marque_relfollow: Number(raw.marque_relfollow ?? 1),
    marque_sitemap: Number(raw.marque_sitemap ?? 1),
    is_featured: raw.is_featured ?? raw.marque_top === 1,
    marque_logo: raw.marque_logo,
    marque_country: raw.marque_country,
    products_count: raw.products_count,
  } as VehicleBrand;
}

function mapModel(raw: any): VehicleModel {
  return {
    modele_id: Number(raw.modele_id),
    modele_marque_id: Number(raw.modele_marque_id ?? raw.brand_id),
    modele_name: String(raw.modele_name),
    modele_alias: String(
      raw.modele_alias ?? raw.modele_name?.toLowerCase().replace(/\s+/g, "-"),
    ),
    modele_ful_name: raw.modele_ful_name,
    modele_display: Number(raw.modele_display ?? 1),
    year_from: raw.modele_year_from ? Number(raw.modele_year_from) : undefined,
    year_to: raw.modele_year_to ? Number(raw.modele_year_to) : undefined,
  } as VehicleModel;
}

// Champ facultatif. Une puissance illisible ne doit pas écarter la motorisation.
function selectorPower(value: unknown): number | undefined {
  const text = typeof value === "string" ? value.trim() : value;
  const power =
    typeof text === "string" && /^[0-9]+(?:\.0+)?$/.test(text)
      ? Number(text)
      : text;
  return typeof power === "number" && Number.isSafeInteger(power) && power > 0
    ? power
    : undefined;
}

function mapType(raw: any): VehicleType {
  return {
    type_id: Number(raw.type_id),
    type_name: String(raw.type_name),
    modele_id: Number(raw.type_modele_id ?? raw.modele_id),
    type_alias: String(
      raw.type_alias ?? raw.type_name?.toLowerCase().replace(/\s+/g, "-"),
    ),
    type_fuel: raw.type_fuel,
    type_power_ps: raw.type_power_ps ? Number(raw.type_power_ps) : undefined,
    type_liter: raw.type_liter ? Number(raw.type_liter) : undefined,
    type_engine: raw.type_engine,
    year_from: raw.type_year_from ? Number(raw.type_year_from) : undefined,
    year_to: raw.type_year_to ? Number(raw.type_year_to) : undefined,
  } as VehicleType;
}

// --- Service ---

class EnhancedVehicleApiService {
  private readonly baseUrl: string;
  private readonly apiPrefix = "/api/vehicles";

  constructor() {
    this.baseUrl = resolveBaseUrl();
  }

  // -------- Brands --------

  async getBrands(
    options?: PaginationOptions & {
      search?: string;
      onlyFavorites?: boolean;
      onlyActive?: boolean;
      includeAll?: boolean;
    },
  ): Promise<VehicleBrand[]> {
    const params = toSearchParams({
      page: options?.page,
      limit: options?.limit,
      search: options?.search,
      onlyFavorites: options?.onlyFavorites,
      onlyActive: options?.onlyActive,
      includeAll: options?.includeAll,
    });
    const url = `${this.baseUrl}${this.apiPrefix}/brands${params.toString() ? `?${params}` : ""}`;
    const res = await httpJSON<VehicleResponse<unknown[]>>(url);
    return parseVehicleBrands(res);
  }

  async getFeaturedBrands(): Promise<VehicleBrand[]> {
    const url = `${this.baseUrl}${this.apiPrefix}/brands/featured`;
    const res = await httpJSON<VehicleResponse<any[]>>(url);
    const rows = Array.isArray(res.data) ? res.data : [];
    return rows.map(mapBrand);
  }

  // -------- Models --------

  async getModels(
    brandId: number,
    options?: {
      year?: number;
      includeAll?: boolean;
    } & Partial<PaginationOptions> & {
        search?: string;
      },
  ): Promise<VehicleModel[]> {
    // Sans pagination explicite, le sélecteur attend tous les modèles de l'année.
    const allPages =
      options?.year !== undefined &&
      options.page === undefined &&
      options.limit === undefined;
    const limit = allPages ? 100 : options?.limit;
    let page = allPages ? 0 : options?.page;
    let total: number | undefined;
    const models = new Map<number, VehicleModel>();
    for (;;) {
      const params = toSearchParams({
        year: options?.year,
        page,
        limit,
        search: options?.search,
        includeAll: options?.includeAll,
      });
      const url = `${this.baseUrl}${this.apiPrefix}/brands/${brandId}/models${params.toString() ? `?${params}` : ""}`;
      const res = await httpJSON<VehicleResponse<unknown[]>>(url);

      const rows = vehicleRows(res);
      for (const row of rows) {
        const value = optionRow(row, "modele");
        if (
          positiveInteger(value.modele_marque_id ?? value.brand_id) !== brandId
        )
          throw new Error("Choix hors sélection");
        const model = mapModel(value);
        if (models.has(model.modele_id)) throw new Error("Modèle dupliqué");
        models.set(model.modele_id, model);
      }
      if (!allPages || page === undefined || limit === undefined) break;
      if (
        (res.page !== undefined && res.page !== page) ||
        (res.limit !== undefined && res.limit !== limit) ||
        (total !== undefined && res.total !== total) ||
        rows.length > limit
      )
        throw new Error("Pagination des modèles incohérente");
      total = res.total;
      if (total === undefined && rows.length < limit) break;
      if (
        total === undefined ||
        !Number.isSafeInteger(total) ||
        total < models.size
      )
        throw new Error("Total des modèles invalide");
      if (models.size === total) break;
      if (rows.length < limit) throw new Error("Liste des modèles incomplète");
      page++;
    }
    return Array.from(models.values());
  }

  async searchModels(brandId: number, query: string): Promise<VehicleModel[]> {
    const params = toSearchParams({ brandId, q: query });
    const url = `${this.baseUrl}${this.apiPrefix}/models/search?${params}`;
    const res = await httpJSON<VehicleResponse<any[]>>(url);
    const rows = Array.isArray(res.data) ? res.data : [];
    return rows.map(mapModel);
  }

  // -------- Types --------

  async getTypes(
    modelId: number,
    options?: {
      page?: number;
      limit?: number;
      search?: string;
      fuel?: string;
      year?: number;
    },
    onIncomplete?: () => void,
  ): Promise<VehicleType[]> {
    // Le sélecteur demande la liste entière, filtrée ou toutes années confondues.
    const year = options?.year;
    const allPages =
      options?.page === undefined && options?.limit === undefined;
    const limit = options?.limit ?? (allPages ? 100 : 50);
    let page = options?.page ?? 0;
    const result: VehicleType[] = [];
    let incomplete = false;
    const seen = new Set<number>();
    for (;;) {
      const params = toSearchParams({ ...options, page, limit });
      const url = `${this.baseUrl}${this.apiPrefix}/models/${modelId}/types?${params}`;
      const response = await httpJSON<VehicleResponse<unknown[]>>(url);
      const rows = vehicleRows(response);
      if (response.incomplete === true) incomplete = true;
      for (const row of rows) {
        const value = optionRow(row, "type");
        if (
          positiveInteger(value.type_modele_id ?? value.modele_id) !== modelId
        )
          throw new Error("Choix hors sélection");
        const type = mapType({
          ...value,
          type_power_ps: selectorPower(value.type_power_ps),
        });
        if (seen.has(type.type_id)) throw new Error("Motorisation dupliquée");
        seen.add(type.type_id);
        // Garder le contrôle local pendant la transition entre versions du serveur.
        try {
          type.year_from = productionBound(value.type_year_from);
          type.year_to = productionBound(value.type_year_to);
        } catch {
          incomplete = true;
          continue;
        }
        const from = type.year_from ?? 0;
        const to = type.year_to ?? 9999;
        if (from > to) {
          incomplete = true;
          continue;
        }
        if (year !== undefined && (year < from || year > to)) continue;
        result.push(type);
      }
      // Les anciens serveurs renvoient total=0 même avec des résultats.
      const total = response.total;
      const counted = total !== undefined && total > 0;
      if (allPages && counted && seen.size < total && rows.length < limit)
        throw new Error("Pagination des motorisations incomplète");
      if (!allPages || rows.length < limit || (counted && seen.size >= total)) {
        if (incomplete) {
          // Une réponse partielle ne peut pas être assimilée à une liste vide.
          if (!result.length || !onIncomplete)
            throw new Error("Dates de production invalides");
          onIncomplete();
        }
        return result;
      }
      // Borne défensive si le serveur ne termine jamais la pagination.
      if (page >= 99)
        throw new Error("Pagination des motorisations incomplète");
      page++;
    }
  }

  // -------- Search / VIN --------

  async searchVehicles(
    query: string,
    options?: { type?: "brand" | "model" | "type" | "all"; limit?: number },
  ): Promise<{
    brands: VehicleBrand[];
    models: VehicleModel[];
    types: VehicleType[];
  }> {
    const params = toSearchParams({
      query,
      type: options?.type,
      limit: options?.limit,
    });
    const url = `${this.baseUrl}${this.apiPrefix}/search?${params}`;
    const res = await httpJSON<{
      success?: boolean;
      data?: { brands?: any[]; models?: any[]; types?: any[] };
    }>(url);
    const data = res.data ?? {};
    return {
      brands: (data.brands ?? []).map(mapBrand),
      models: (data.models ?? []).map(mapModel),
      types: (data.types ?? []).map(mapType),
    };
  }

  async searchByVin(vin: string): Promise<VehicleType | null> {
    const url = `${this.baseUrl}${this.apiPrefix}/vin/${encodeURIComponent(vin)}`;
    const res = await httpJSON<VehicleResponse<any | null>>(url);
    return res.data ? mapType(res.data) : null;
  }

  // -------- Years / Stats --------

  async getYearsByBrand(brandId: number): Promise<number[]> {
    const url = `${this.baseUrl}${this.apiPrefix}/brands/${brandId}/years`;
    const res = await httpJSON<VehicleResponse<unknown[]>>(url);
    // Même plancher que le serveur ; VehiclesQuerySchema s'arrête à 2100.
    const rows = vehicleRows(res);
    const years = rows
      .map((row) =>
        positiveInteger(
          row && typeof row === "object" && "year" in row ? row.year : row,
        ),
      )
      .filter((year) => year >= VEHICLE_CATALOG_MIN_YEAR && year <= 2100);
    if (rows.length && !years.length)
      throw new Error("Années véhicule invalides");
    return years;
  }

  async getStats(): Promise<{
    totalBrands: number;
    totalModels: number;
    totalTypes: number;
    featuredBrands: number;
  }> {
    const url = `${this.baseUrl}${this.apiPrefix}/stats`;
    const res = await httpJSON<
      VehicleResponse<{
        totalBrands: number;
        totalModels: number;
        totalTypes: number;
        featuredBrands: number;
      }>
    >(url);
    return (
      res.data ?? {
        totalBrands: 0,
        totalModels: 0,
        totalTypes: 0,
        featuredBrands: 0,
      }
    );
  }

  // -------- Utils --------

  generateVehicleUrl(vehicle: {
    brand: VehicleBrand;
    model: VehicleModel;
    type: VehicleType;
  }): string {
    const brandSlug =
      vehicle.brand.marque_alias ||
      vehicle.brand.marque_name.toLowerCase().replace(/\s+/g, "-");
    const modelSlug = vehicle.model.modele_name
      .toLowerCase()
      .replace(/\s+/g, "-");
    const typeSlug = vehicle.type.type_name.toLowerCase().replace(/\s+/g, "-");
    return `/vehicules/${brandSlug}/${modelSlug}/${typeSlug}`;
  }

  isValidBrand(obj: unknown): obj is VehicleBrand {
    return (
      !!obj &&
      typeof obj === "object" &&
      "marque_id" in obj &&
      "marque_name" in obj &&
      "marque_display" in obj
    );
  }
  isValidModel(obj: unknown): obj is VehicleModel {
    return (
      !!obj &&
      typeof obj === "object" &&
      "modele_id" in obj &&
      "modele_name" in obj &&
      "modele_marque_id" in obj
    );
  }
  isValidType(obj: unknown): obj is VehicleType {
    return (
      !!obj &&
      typeof obj === "object" &&
      "type_id" in obj &&
      "type_name" in obj &&
      "modele_id" in obj
    );
  }
}

export const enhancedVehicleApi = new EnhancedVehicleApiService();
// Re-export vehicle types from database-types
export type {
  VehicleBrand,
  VehicleModel,
  VehicleType,
} from "@repo/database-types";
