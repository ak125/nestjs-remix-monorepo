/**
 * Anciennes adresses `/brands/*` : renvoi vers la page qui les remplace.
 *
 * - `/brands/{id}` → page constructeur `/constructeurs/{alias}-{id}.html` ;
 * - `/brands/{id}/models/{id}/types` → page du modèle et de ses motorisations.
 *
 * L'adresse demandée ne fournit que des identifiants : les alias de la
 * destination viennent de l'API interne, jamais d'un motif d'URL.
 */
import { data, redirect } from "react-router";
import { NO_STORE_CACHE_CONTROL } from "~/utils/cache-control";
import { getInternalApiUrlFromRequest } from "~/utils/internal-api.server";
import { logger } from "~/utils/logger";

/** Au-delà, la lecture est abandonnée et l'adresse répond 503 (jamais 404). */
const LOOKUP_TIMEOUT_MS = 8000;

type Resolution =
  | { status: "found"; location: string }
  | { status: "not_found" }
  | { status: "no_equivalent" };

interface BrandRow {
  marque_id: number;
  marque_alias?: string | null;
}

interface ModelRow {
  modele_id: number;
  modele_alias?: string | null;
}

interface ModelPage {
  model?: { id?: number };
  types?: unknown[];
}

async function readApi<T>(path: string, request: Request): Promise<T> {
  const response = await fetch(getInternalApiUrlFromRequest(path, request), {
    headers: { "Internal-Call": "true" },
    signal: AbortSignal.timeout(LOOKUP_TIMEOUT_MS),
  });
  if (!response.ok) throw new Error(`${path} a répondu ${response.status}`);
  return (await response.json()) as T;
}

/** Lève une erreur quand une lecture échoue : une panne n'est pas une absence. */
async function resolve(
  brandId: string,
  modelId: string | undefined,
  request: Request,
): Promise<Resolution> {
  const ids = modelId === undefined ? [brandId] : [brandId, modelId];
  if (!ids.every((id) => /^\d+$/.test(id))) return { status: "not_found" };

  const brands = await readApi<{ data?: BrandRow[] }>(
    "/api/vehicles/brands?limit=200",
    request,
  );
  if (!brands.data?.length) throw new Error("liste de marques vide");
  const brand = brands.data.find((row) => String(row.marque_id) === brandId);
  if (!brand) return { status: "not_found" };
  const brandAlias = brand.marque_alias;
  if (!brandAlias) throw new Error(`marque ${brandId} sans alias`);

  if (modelId === undefined) {
    return {
      status: "found",
      location: `/constructeurs/${brandAlias}-${brandId}.html`,
    };
  }

  const models = await readApi<{ data?: ModelRow[] }>(
    `/api/vehicles/brands/${brandId}/models?includeHistorical=true&limit=1000`,
    request,
  );
  const modelAlias = models.data?.find(
    (row) => String(row.modele_id) === modelId,
  )?.modele_alias;
  if (!modelAlias) return { status: "no_equivalent" };

  // Plusieurs modèles d'une marque peuvent partager un alias, et la page n'en
  // affiche qu'un, parfois sans aucune motorisation : elle n'est équivalente que
  // si elle montre des motorisations du modèle demandé.
  const { data: page } = await readApi<{ data?: ModelPage }>(
    `/api/brands/brand/${brandAlias}/model/${modelAlias}`,
    request,
  );
  if (String(page?.model?.id) !== modelId || !page?.types?.length) {
    return { status: "no_equivalent" };
  }
  return {
    status: "found",
    location: `/blog-pieces-auto/auto/${brandAlias}/${modelAlias}`,
  };
}

/** Renvoi permanent qui garde les paramètres de l'adresse demandée. */
export function permanentRedirect(location: string, request: Request) {
  return redirect(location + new URL(request.url).search, 301);
}

/**
 * Lève le renvoi 301 vers la page équivalente, un 404 si la marque n'existe pas
 * ou si un identifiant est mal formé, un 503 si l'API n'a pas pu répondre.
 * Ne rend la main que pour un modèle sans page à lui : la route le sert alors
 * comme avant.
 */
export async function redirectLegacyBrandPath(
  brandId: string,
  modelId: string | undefined,
  request: Request,
): Promise<void> {
  let resolution: Resolution;
  try {
    resolution = await resolve(brandId, modelId, request);
  } catch (error) {
    logger.error("[Brands] Destination illisible:", error);
    throw data(
      { message: "Service temporairement indisponible" },
      { status: 503, headers: { "Retry-After": "60" } },
    );
  }
  if (resolution.status === "found") {
    throw permanentRedirect(resolution.location, request);
  }
  if (resolution.status === "not_found") {
    throw data(
      { message: "Marque non trouvée" },
      { status: 404, headers: { "Cache-Control": NO_STORE_CACHE_CONTROL } },
    );
  }
}
