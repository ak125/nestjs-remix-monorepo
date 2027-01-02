import type { PiecePriceDataService } from '../../../database/services/piece-price-data.service';
import type {
  RmPageCompleteV2Response,
  RmProductV2,
  RmStockStatus,
} from '../rm.types';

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

/**
 * Famille d'accessoires vendus avec la pièce (« Accessoires de plaquette »,
 * « Accessoires mâchoire de frein »). Lit le nom de la famille, pas
 * `is_accessory` : ce marquage de la RPC compare le premier mot de la famille à
 * celui de la gamme et prend aussi de vraies pièces pour des accessoires
 * (« Kit de roulements de roue » dans la gamme « Roulement de roue »).
 */
export function isAccessoryFamily(family: string | null | undefined): boolean {
  return /^accessoires?(?![\p{L}])/iu.test((family ?? '').trim());
}

/**
 * Prix « dès » de la gamme, hors familles d'accessoires : l'article le moins
 * cher d'une page plaquettes est souvent un jeu de ressorts.
 * `null` si aucune vraie pièce n'a de prix : la page n'annonce alors aucun prix.
 */
export function mainPartMinPrice(
  products: ReadonlyArray<Pick<RmProductV2, 'price_ttc' | 'filtre_gamme'>>,
): number | null {
  const prices = products
    .filter((p) => p.price_ttc > 0 && !isAccessoryFamily(p.filtre_gamme))
    .map((p) => p.price_ttc);
  return prices.length ? Math.min(...prices) : null;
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
  const mainAmounts: number[] = [];
  // Zéro est le marqueur « indisponible » du catalogue. Ne jamais réactiver
  // une pièce exclue de la vente ni reprendre le prix arrondi en secours.
  function ttc(
    id: number,
    previous: number,
    stock: RmStockStatus,
    accessory: boolean,
  ) {
    const value = Number(rows.get(id)?.pri_vente_ttc_n);
    if (
      !(previous > 0) ||
      stock === 'OUT_OF_STOCK' ||
      !Number.isFinite(value) ||
      value <= 0
    )
      return 0;
    amounts.push(value);
    if (!accessory) mainAmounts.push(value);
    return value;
  }
  const products = page.products.map((p) => {
    const accessory = isAccessoryFamily(p.filtre_gamme);
    return {
      ...p,
      price_ttc: ttc(p.piece_id, p.price_ttc, p.stock_status, accessory),
      accessory_family: accessory,
    };
  });
  const grouped_pieces = groups.map((group) => {
    const accessory = isAccessoryFamily(group.filtre_gamme);
    return {
      ...group,
      pieces: group.pieces.map((p) => {
        const price =
          p.dispo === false
            ? 0
            : ttc(p.id, p.prix_ttc, p.stock_status, accessory);
        return {
          ...p,
          prix_ttc: price,
          prix_unitaire: price,
          dispo: price > 0,
        };
      }),
    };
  });
  const min = amounts.length ? Math.min(...amounts) : null;
  const max = amounts.length ? Math.max(...amounts) : null;
  return {
    ...page,
    products,
    grouped_pieces,
    // Prix « dès » : vraies pièces seulement. Le filtre garde toutes les bornes.
    minPrice: mainAmounts.length ? Math.min(...mainAmounts) : null,
    filters: { ...page.filters, price_range: { min, max } },
  };
}
