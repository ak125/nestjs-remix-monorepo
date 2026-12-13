/**
 * Sellable offer on an R2 page — backend mirror of the rule the R2 page
 * applies to the products it displays (`isSellable`,
 * frontend/app/utils/stock.utils.ts) : a finite price above zero and, when a
 * stock status is given, a status of the sellable list.
 *
 * It reads the output of the R2 read model (`price_ttc`, `stock_status`), so
 * `estVendable` (backend/src/database/services/vendable.ts), which reads raw
 * `pieces_price` rows, does not apply here. This file defines no price or
 * stock rule : if the frontend rule changes, this mirror and its parity table
 * (r2-sellable-offer.test.ts) change with it.
 */
const SELLABLE_STOCK_STATUS: ReadonlySet<string> = new Set([
  'IN_STOCK',
  'LOW_STOCK',
  'PREORDER',
  'En stock',
  'available',
  'Sur commande',
]);

export interface R2OfferFields {
  readonly price_ttc?: number;
  readonly stock_status?: string;
}

export function isSellableOffer(price?: number, stockStatus?: string): boolean {
  if (typeof price !== 'number' || !Number.isFinite(price) || price <= 0) {
    return false;
  }
  if (!stockStatus) return true;
  return SELLABLE_STOCK_STATUS.has(stockStatus);
}

export function hasSellableOffer(
  products: ReadonlyArray<R2OfferFields> | null | undefined,
): boolean {
  return (products ?? []).some((p) =>
    isSellableOffer(p.price_ttc, p.stock_status),
  );
}
