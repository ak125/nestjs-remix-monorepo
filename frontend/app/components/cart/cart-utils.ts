/**
 * Cart shared utilities — constants, formatters, localStorage backup
 */

import { safeLocalStorage } from "~/utils/safe-storage";

export const MAX_CART_QUANTITY = 99;

/**
 * Montant d'un seuil ou d'un forfait de port, collé au symbole : 150 → « 150€ »,
 * 9.9 → « 9,90€ ». La valeur vient de `useShippingPolicy()` (servie par le
 * backend) : aucun seuil ni forfait n'est écrit dans le frontend.
 */
export function formatShippingAmount(amount: number): string {
  const text = Number.isInteger(amount)
    ? String(amount)
    : amount.toFixed(2).replace(".", ",");
  return `${text}\u20ac`;
}

/**
 * Seuil de gratuité à afficher pour un panier, ou `null` s'il n'y a aucune
 * promesse à faire. Adresse connue : le seuil de sa zone, `null` en Corse et en
 * DOM-TOM (port au poids, jamais offert). Aucune adresse connue (`undefined`) :
 * le seuil de la métropole servi par le backend.
 */
export function applicableFreeShippingThreshold(
  zoneThreshold: number | null | undefined,
  shippingPolicy: { freeShippingThresholdTTC: number } | null,
): number | null {
  if (zoneThreshold !== undefined) return zoneThreshold;
  return shippingPolicy?.freeShippingThresholdTTC ?? null;
}

/**
 * Périmètre à écrire à côté d'une promesse de port offert, ou `null`. Adresse
 * connue : le seuil est celui de sa zone, « en France métropolitaine, hors
 * Corse » serait superflu, et faux à Monaco. Aucune adresse connue : périmètre servi.
 */
export function applicableFreeShippingScope(
  zoneThreshold: number | null | undefined,
  shippingPolicy: { freeShippingScope: string } | null,
): string | null {
  if (zoneThreshold !== undefined) return null;
  return shippingPolicy?.freeShippingScope ?? null;
}

/**
 * Progression vers le port offert, en pourcentage entier arrondi vers le bas :
 * à 149,99 € le port n'est pas offert, « 100% » serait faux. Calcul en centimes.
 */
export function freeShippingPercent(
  subtotal: number,
  threshold: number,
): number {
  const percent = Math.floor(
    (Math.round(subtotal * 100) * 100) / Math.round(threshold * 100),
  );
  return Math.min(100, Math.max(0, percent));
}

export function formatPrice(price: number): string {
  return new Intl.NumberFormat("fr-FR", {
    style: "currency",
    currency: "EUR",
  }).format(price);
}

// -- localStorage cart backup --

const CART_BACKUP_KEY = "automecanik_cart_backup";

export interface CartBackupItem {
  product_id: number;
  quantity: number;
  product_name?: string;
  price?: number;
  // Contexte d'ajout rejoué à la restauration (même contrat que POST /api/cart/items)
  type_id?: number;
  website_url?: string; // F1 attribution → orl_website_url
}

/**
 * Corps de POST /api/cart/items pour rejouer une ligne sauvegardée.
 * Le prix n'est jamais renvoyé : le serveur fait autorité (F5).
 */
export function buildRestoreAddItemBody(item: CartBackupItem) {
  return {
    product_id: item.product_id,
    quantity: item.quantity,
    ...(item.type_id && { type_id: item.type_id }),
    ...(item.website_url && { website_url: item.website_url }),
  };
}

// safeLocalStorage couvre SSR, stockage bloqué et quota plein (Sentry 181aeb23).
export function saveCartToLocalStorage(items: CartBackupItem[]): void {
  if (items.length === 0) {
    safeLocalStorage.removeItem(CART_BACKUP_KEY);
    return;
  }
  safeLocalStorage.setItem(
    CART_BACKUP_KEY,
    JSON.stringify({ items, savedAt: Date.now() }),
  );
}

export function loadCartFromLocalStorage(): CartBackupItem[] | null {
  const raw = safeLocalStorage.getItem(CART_BACKUP_KEY);
  if (!raw) return null;
  try {
    const parsed = JSON.parse(raw);
    // Expire after 7 days
    if (Date.now() - parsed.savedAt > 7 * 24 * 60 * 60 * 1000) {
      safeLocalStorage.removeItem(CART_BACKUP_KEY);
      return null;
    }
    return parsed.items || null;
  } catch {
    return null;
  }
}

export function clearCartLocalStorage(): void {
  safeLocalStorage.removeItem(CART_BACKUP_KEY);
}
