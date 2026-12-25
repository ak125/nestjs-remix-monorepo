import { type VehicleBrand } from "@repo/database-types";
import { parseVehicleBrands } from "~/services/api/enhanced-vehicle.api";
import { getInternalApiUrl } from "~/utils/internal-api.server";
import { logger } from "~/utils/logger";

// Liste publique uniquement, commune à l’accueil et aux pages de pièces.
const TTL_MS = 60_000;
const BUDGET_MS = 300;
let cache: { brands: VehicleBrand[]; expires: number } | undefined;
let pending: Promise<VehicleBrand[]> | undefined;

async function loadBrands(): Promise<VehicleBrand[]> {
  try {
    const response = await fetch(getInternalApiUrl("/api/vehicles/brands"), {
      signal: AbortSignal.timeout(BUDGET_MS),
    });
    if (!response.ok) throw new Error("HTTP " + response.status);
    const brands = parseVehicleBrands(await response.json());
    if (!brands.length) throw new Error("Liste de marques vide");
    cache = { brands, expires: Date.now() + TTL_MS };
    return brands;
  } catch (error) {
    // Le sélecteur reprend la requête dans le navigateur et propose un nouvel essai.
    logger.warn(
      "[VehicleSelector] Marques indisponibles au rendu serveur",
      error,
    );
    return [];
  }
}

export function getSelectorBrands(): Promise<VehicleBrand[]> {
  if (cache && Date.now() < cache.expires) return Promise.resolve(cache.brands);
  pending ??= loadBrands().finally(() => {
    pending = undefined;
  });
  return pending;
}
