/**
 * Pièces populaires d'un véhicule absentes de ses familles de catalogue.
 *
 * Le RPC de la page véhicule ne dit pas si une gamme a une offre. La règle est donc
 * celle de la page de pièces elle-même : mêmes produits (page-v2), même décompte
 * vendable, même directive robots. Une gamme sans offre ou hors index n'est pas liée.
 */
import {
  type CatalogFamily,
  type PopularPart,
} from "~/components/vehicle/r8/r8.types";
import { fetchRmPageV2 } from "~/services/api/rm-api.service";
import { ApiError } from "~/services/common/errors";
import { logger } from "~/utils/logger";
import { loadCatalogGammeIds } from "~/utils/seo/catalog-gammes.server";
import {
  countSellableProducts,
  readR2SellableGateConfig,
  resolveR2Robots,
} from "~/utils/seo/r2-indexability";

const CHECK_TIMEOUT_MS = 1500;

async function hasIndexedOffer(gammeId: number, typeId: number) {
  let timer: ReturnType<typeof setTimeout> | undefined;
  try {
    const page = await Promise.race([
      fetchRmPageV2(gammeId, typeId),
      new Promise<never>((_, reject) => {
        timer = setTimeout(
          () => reject(new Error("délai dépassé")),
          CHECK_TIMEOUT_MS,
        );
      }),
    ]);
    const sellableCount = countSellableProducts(page.products);
    if (sellableCount === 0) return false;
    const { enabled, minSellable } = readR2SellableGateConfig();
    const robots = resolveR2Robots({
      sellableGateEnabled: enabled,
      isCatalogGamme: enabled
        ? ((await loadCatalogGammeIds())?.has(gammeId) ?? false)
        : false,
      sellableCount,
      minSellable,
      count: page.count || page.products?.length || 0,
      dataQuality: page.validation?.dataQuality?.quality ?? 0,
    });
    return robots === "index, follow";
  } catch (error) {
    // 404 = gamme absente pour ce véhicule : réponse normale. Le reste est une panne.
    if (!(error instanceof ApiError && error.status === 404)) {
      logger.warn(
        `[R8_OFFER_CHECK_FAILED] gamme=${gammeId} type=${typeId}: ${
          error instanceof Error ? error.message : String(error)
        }`,
      );
    }
    return false;
  } finally {
    clearTimeout(timer);
  }
}

/** Ajoute « Autres pièces » aux familles, seulement pour les gammes réellement proposées. */
export async function withOfferedPopularParts(
  families: CatalogFamily[],
  popularParts: PopularPart[],
  typeId: number,
): Promise<CatalogFamily[]> {
  const known = new Set(
    families.flatMap((f) => f.gammes.map((g) => Number(g.pg_id))),
  );
  const missing = popularParts.filter((p) => !known.has(Number(p.cgc_pg_id)));
  const offered = await Promise.all(
    missing.map((p) => hasIndexedOffer(Number(p.cgc_pg_id), typeId)),
  );
  const gammes = missing
    .filter((_, i) => offered[i])
    .map((p) => ({
      pg_id: p.cgc_pg_id,
      pg_alias: p.pg_alias,
      pg_name: p.pg_name,
      pg_img: p.pg_img || undefined,
    }));
  if (!gammes.length) return families;
  return [
    ...families,
    {
      mf_id: 0,
      mf_name: "Autres pièces",
      mf_description: "",
      mf_pic: "",
      gammes,
    },
  ];
}
