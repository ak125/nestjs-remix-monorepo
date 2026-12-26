import type { PiecePriceDataService } from '../../../database/services/piece-price-data.service';
import type { RmPageCompleteV2Response, RmStockStatus } from '../rm.types';

export type PageV2Outcome = 'ok' | 'empty' | 'not_found' | 'error';

/**
 * Stable RPC error codes that mean the vehicle/gamme deterministically does not exist —
 * a permanent state, not a transient failure. These map to 404, never 503.
 */
const NOT_FOUND_CODES = new Set(['VEHICLE_NOT_FOUND', 'GAMME_NOT_FOUND']);

/**
 * Decide HTTP semantics for an rm_get_page_complete_v2 result.
 *
 * The data layer distinguishes a genuine RPC/infra failure (sets `result.error`)
 * from a valid request that simply has no products (`success:false`, no `error`).
 * The controller maps:
 *   - 'ok'        → 200 (data present)
 *   - 'empty'     → 200 with the empty payload; the Remix loader renders a soft-404
 *                   (200 + noindex + alternatives) instead of a hard error.
 *   - 'not_found' → 404: the vehicle/gamme deterministically does not exist. A permanent
 *                   condition, so never 503 (which would make crawlers retry a 5xx forever).
 *   - 'error'     → 503 so crawlers retry, never a false 404/500 on real (transient) failures.
 */
export function classifyPageV2Result(result: {
  success?: boolean;
  error?: unknown;
}): PageV2Outcome {
  if (result.success) return 'ok';
  if (!result.error) return 'empty';

  const code =
    typeof result.error === 'object' && result.error !== null
      ? (result.error as { code?: unknown }).code
      : undefined;
  if (typeof code === 'string' && NOT_FOUND_CODES.has(code)) {
    return 'not_found';
  }
  return 'error';
}

/** Projection en sortie uniquement. Ne jamais modifier le résultat partagé de la RPC. */
export async function withSellablePrices(
  page: RmPageCompleteV2Response,
  prices: Pick<PiecePriceDataService, 'findSellablePrices'>,
): Promise<RmPageCompleteV2Response> {
  const groups = page.grouped_pieces ?? [];
  const ids = new Set(page.products.map((p) => p.piece_id));
  for (const group of groups) {
    for (const piece of group.pieces) ids.add(piece.id);
  }
  if (!ids.size) return page;
  const rows = await prices.findSellablePrices([...ids]);
  const amounts: number[] = [];
  // Zéro est le marqueur « indisponible » du catalogue. Ne jamais réactiver
  // une pièce exclue de la vente ni reprendre le prix arrondi en secours.
  function ttc(id: number, previous: number, stock: RmStockStatus) {
    const value = Number(rows.get(id)?.pri_vente_ttc_n);
    if (
      !(previous > 0) ||
      stock === 'OUT_OF_STOCK' ||
      !Number.isFinite(value) ||
      value <= 0
    )
      return 0;
    amounts.push(value);
    return value;
  }
  const products = page.products.map((p) => ({
    ...p,
    price_ttc: ttc(p.piece_id, p.price_ttc, p.stock_status),
  }));
  const grouped_pieces = groups.map((group) => ({
    ...group,
    pieces: group.pieces.map((p) => {
      const price =
        p.dispo === false ? 0 : ttc(p.id, p.prix_ttc, p.stock_status);
      return { ...p, prix_ttc: price, prix_unitaire: price, dispo: price > 0 };
    }),
  }));
  const min = amounts.length ? Math.min(...amounts) : null;
  const max = amounts.length ? Math.max(...amounts) : null;
  return {
    ...page,
    products,
    grouped_pieces,
    minPrice: min,
    filters: { ...page.filters, price_range: { min, max } },
  };
}
