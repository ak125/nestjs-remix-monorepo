/**
 * 🛒 CART SERVER SERVICE - Service Remix pour gestion du panier
 *
 * Service serveur qui encapsule les appels API backend
 * Compatible avec l'architecture existante RemixApiService
 */

import { type RouterContextProvider } from "react-router";
import {
  buildCacheHeaders,
  NO_STORE_CACHE_CONTROL,
} from "~/utils/cache-control";
import { logger } from "~/utils/logger";
import { type VehicleCookie } from "~/utils/vehicle-cookie";
import {
  cartSummarySchema,
  type CartItem,
  type CartSummary,
  type CartData,
} from "../schemas/cart.schemas";

// Re-export des types pour compatibilité
export type { CartItem, CartSummary, CartData } from "../schemas/cart.schemas";

// Le panier et la commande dépendent du véhicule choisi, même sans session.
// Éviter qu'une visite suivante réutilise une page liée à un ancien choix.
export const cartPageHeaders = buildCacheHeaders(
  `private, ${NO_STORE_CACHE_CONTROL}`,
);

/**
 * Le cookie décrit la dernière recherche, pas les pièces déjà ajoutées.
 * Une motorisation commune à toutes les lignes est nécessaire pour cibler
 * les suggestions. Son libellé ne peut venir que d'une sélection concordante.
 */
export function resolveCartVehicle(
  cart: CartData,
  selected: VehicleCookie | null,
) {
  if (cart.items.length === 0) {
    return {
      vehicle: cart.summary.total_items === 0 ? selected : null,
      crossSellTypeId: null,
    };
  }
  const typeId = cart.items[0]?.type_id;
  if (
    !typeId ||
    !Number.isSafeInteger(typeId) ||
    typeId < 1 ||
    !cart.items.every((item) => item.type_id === typeId)
  ) {
    return { vehicle: null, crossSellTypeId: null };
  }
  return {
    vehicle: selected?.type_id === typeId ? selected : null,
    crossSellTypeId: typeId,
  };
}

// Interface pour l'ancienne compatibilité avec les totaux
export interface Cart {
  cart_id: string;
  user_id?: string;
  items: CartItem[];
  totals: CartSummary;
  metadata: {
    promo_code?: string;
    shipping_address?: Record<string, unknown>;
    [key: string]: unknown;
  };
}

/**
 * 🎯 Interface pour les actions du panier
 */
export interface CartActionResult {
  success: boolean;
  error?: string;
  message?: string;
  cart?: Cart;
}

/**
 * 📦 Service principal - utilise l'architecture existante RemixApiService
 */
class CartServerService {
  /**
   * Obtenir le panier complet
   */
  async getCart(
    request: Request,
    context?: Readonly<RouterContextProvider>,
  ): Promise<CartData> {
    const backendUrl = process.env.BACKEND_URL || "http://localhost:3000";
    const cookie = request.headers.get("Cookie") || "";

    // ⚠️ Pas de fallback silencieux (CLAUDE.md « No silent fallback »).
    // Un échec backend ne doit JAMAIS retourner un panier factice. GET idempotent
    // → on retente UNE fois sur erreur transitoire (réseau ou 429/502/503/504,
    // ex. fenêtre de redémarrage), puis on PROPAGE l'erreur → le loader (cart.tsx)
    // rend l'état « Erreur de chargement » (+ bouton Réessayer). Un panier vide =
    // réponse 200 du backend (OptionalAuthGuard couvre l'invité) → géré ci-dessous.
    const TRANSIENT_STATUS = new Set([429, 502, 503, 504]);
    const MAX_ATTEMPTS = 2; // 1 retry borné
    let lastError: unknown;

    for (let attempt = 1; attempt <= MAX_ATTEMPTS; attempt++) {
      let response: Response;
      try {
        response = await fetch(`${backendUrl}/api/cart`, {
          method: "GET",
          headers: {
            Cookie: cookie,
            "Content-Type": "application/json",
            "User-Agent": "RemixCartService/1.0",
          },
        });
      } catch (error) {
        lastError = error;
        if (attempt < MAX_ATTEMPTS) {
          await this.delay(200);
          continue;
        }
        logger.error("[CartServer] Échec réseau vers /api/cart:", error);
        throw new Error(
          `Cart backend unreachable: ${
            error instanceof Error ? error.message : String(error)
          }`,
        );
      }

      if (response.ok) {
        let backendData: unknown;
        try {
          backendData = await response.json();
        } catch (error) {
          logger.error("[CartServer] /api/cart JSON illisible:", error);
          throw new Error(
            `Cart backend returned invalid JSON (${response.status})`,
          );
        }
        if (
          !backendData ||
          typeof backendData !== "object" ||
          Array.isArray(backendData)
        ) {
          logger.error(
            "[CartServer] /api/cart a renvoyé un corps non-objet:",
            backendData,
          );
          throw new Error("Cart backend returned a non-object body");
        }
        return this.normalizeBackendData(backendData as Record<string, any>);
      }

      if (TRANSIENT_STATUS.has(response.status) && attempt < MAX_ATTEMPTS) {
        lastError = new Error(`transient ${response.status}`);
        await this.delay(200);
        continue;
      }

      logger.error(
        `[CartServer] /api/cart a répondu ${response.status} ${response.statusText}`,
      );
      throw new Error(`Cart backend responded ${response.status}`);
    }

    // Inatteignable (chaque branche retourne ou jette) — garde de type.
    throw new Error(
      `Cart backend failed after ${MAX_ATTEMPTS} attempts: ${
        lastError instanceof Error ? lastError.message : String(lastError)
      }`,
    );
  }

  /** Petit délai pour le backoff du retry (GET idempotent uniquement). */
  private delay(ms: number): Promise<void> {
    return new Promise((resolve) => setTimeout(resolve, ms));
  }

  /**
   * Ajouter un article au panier
   */
  async addItem(
    request: Request,
    productId: string,
    quantity: number = 1,
  ): Promise<CartActionResult> {
    try {
      logger.log(`[CartServer] Ajout article ${productId} x${quantity}`);

      const backendUrl = process.env.BACKEND_URL || "http://localhost:3000";
      const cookie = request.headers.get("Cookie") || "";

      const response = await fetch(`${backendUrl}/api/cart/items`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Cookie: cookie,
          "User-Agent": "RemixCartService/1.0",
        },
        body: JSON.stringify({
          product_id: parseInt(productId, 10),
          quantity,
        }),
      });

      if (!response.ok) {
        const errorData = await response.json().catch(() => ({}));
        return {
          success: false,
          error:
            (errorData as Record<string, string>).message ||
            `Erreur HTTP ${response.status}`,
        };
      }

      const result = await response.json();
      return {
        success: true,
        message:
          (result as Record<string, string>).message ||
          `Article ${productId} ajouté`,
      };
    } catch (error) {
      logger.error("[CartServer] Erreur addItem:", error);
      return {
        success: false,
        error: "Erreur lors de l'ajout au panier",
      };
    }
  }

  /**
   * Mettre a jour la quantite d'un article
   */
  async updateQuantity(
    request: Request,
    itemId: string,
    quantity: number,
  ): Promise<CartActionResult> {
    try {
      logger.log(`[CartServer] Mise a jour quantite ${itemId}: ${quantity}`);

      if (quantity <= 0) {
        return await this.removeFromCart(request, itemId);
      }

      const backendUrl = process.env.BACKEND_URL || "http://localhost:3000";
      const cookie = request.headers.get("Cookie") || "";

      const response = await fetch(`${backendUrl}/api/cart/items`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Cookie: cookie,
          "User-Agent": "RemixCartService/1.0",
        },
        body: JSON.stringify({
          product_id: parseInt(itemId, 10),
          quantity,
          replace: true,
        }),
      });

      if (!response.ok) {
        const errorData = await response.json().catch(() => ({}));
        return {
          success: false,
          error:
            (errorData as Record<string, string>).message ||
            `Erreur HTTP ${response.status}`,
        };
      }

      const result = await response.json();
      return {
        success: true,
        message:
          (result as Record<string, string>).message ||
          `Quantité mise à jour pour l'article ${itemId}`,
      };
    } catch (error) {
      logger.error("[CartServer] Erreur updateQuantity:", error);
      return {
        success: false,
        error: "Erreur lors de la mise à jour",
      };
    }
  }

  /**
   * Supprimer un article du panier
   */
  async removeFromCart(
    request: Request,
    itemId: string,
  ): Promise<CartActionResult> {
    try {
      logger.log(`[CartServer] Suppression article ${itemId}`);

      const backendUrl = process.env.BACKEND_URL || "http://localhost:3000";
      const cookie = request.headers.get("Cookie") || "";

      const response = await fetch(`${backendUrl}/api/cart/items/${itemId}`, {
        method: "DELETE",
        headers: {
          "Content-Type": "application/json",
          Cookie: cookie,
          "User-Agent": "RemixCartService/1.0",
        },
      });

      if (!response.ok) {
        const errorData = await response.json().catch(() => ({}));
        return {
          success: false,
          error:
            (errorData as Record<string, string>).message ||
            `Erreur HTTP ${response.status}`,
        };
      }

      const result = await response.json();
      return {
        success: true,
        message:
          (result as Record<string, string>).message ||
          `Article ${itemId} supprimé`,
      };
    } catch (error) {
      logger.error("[CartServer] Erreur removeFromCart:", error);
      return {
        success: false,
        error: "Erreur lors de la suppression",
      };
    }
  }

  /**
   * Vider le panier
   */
  async clearCart(request: Request): Promise<CartActionResult> {
    try {
      logger.log("[CartServer] Vidage du panier");

      const backendUrl = process.env.BACKEND_URL || "http://localhost:3000";
      const cookie = request.headers.get("Cookie") || "";

      const response = await fetch(`${backendUrl}/api/cart`, {
        method: "DELETE",
        headers: {
          "Content-Type": "application/json",
          Cookie: cookie,
          "User-Agent": "RemixCartService/1.0",
        },
      });

      if (!response.ok) {
        const errorData = await response.json().catch(() => ({}));
        return {
          success: false,
          error: errorData.message || `Erreur HTTP ${response.status}`,
        };
      }

      const result = await response.json();
      logger.log("✅ [CartServer] Panier vidé:", result);

      return {
        success: true,
        message: result.message || "Panier vidé avec succès",
        cart: {
          cart_id: "empty-cart",
          items: [],
          totals: {
            total_items: 0,
            total_price: 0,
            subtotal: 0,
            tax_amount: 0,
            shipping_cost: 0,
            consigne_total: 0,
            currency: "EUR",
          },
          metadata: {},
        },
      };
    } catch (error) {
      logger.error("❌ [CartServer] Erreur clearCart:", error);
      return {
        success: false,
        error:
          error instanceof Error
            ? error.message
            : "Erreur lors du vidage du panier",
      };
    }
  }

  /**
   * ✅ Valider le panier
   */
  async validateCart(
    request: Request,
    context?: Readonly<RouterContextProvider>,
  ): Promise<CartActionResult> {
    try {
      const cart = await this.getCart(request, context);

      // Validation basique
      if (!cart.items.length) {
        return {
          success: false,
          error: "Le panier est vide",
        };
      }

      // Vérification du stock
      for (const item of cart.items) {
        if (item.stock_available && item.quantity > item.stock_available) {
          return {
            success: false,
            error: `Stock insuffisant pour ${item.product_name}`,
          };
        }
      }

      if (cart.summary.total_price <= 0) {
        return {
          success: false,
          error: "Total invalide",
        };
      }

      return {
        success: true,
        message: "Panier valide",
        cart: await this.getCartAsLegacyFormat(request, context),
      };
    } catch (error) {
      logger.error("❌ [CartServer] Erreur validateCart:", error);
      return {
        success: false,
        error: "Erreur lors de la validation",
      };
    }
  }

  /**
   * 🔄 Normaliser les données de panier depuis le backend
   */
  private normalizeBackendData(backendData: Record<string, any>): CartData {
    // Le backend renvoie un format comme {"cart_id":"R7QW...","user_id":"usr_...","items":[],"totals":{...},"metadata":{...}}
    const items = backendData.items as Record<string, any>[] | undefined;
    const totals = backendData.totals as Record<string, any> | undefined;
    const metadata = backendData.metadata as Record<string, any> | undefined;

    return {
      items: (items || []).map((item) => ({
        id: item.id || item.cart_item_id || `item-${Date.now()}`,
        user_id: backendData.user_id || item.user_id || "unknown",
        product_id: item.product_id || `prod-${item.id}`,
        quantity: item.quantity || 1,
        price: item.price || item.unit_price || 0,
        unit_price: item.unit_price || item.price || 0,
        total_price:
          item.total_price ||
          item.quantity * (item.price || item.unit_price || 0),
        created_at: item.created_at || new Date().toISOString(),
        updated_at: item.updated_at || new Date().toISOString(),
        product_name:
          item.product_name || item.name || `Produit ${item.product_id}`,
        product_sku: item.product_sku || item.sku,
        product_ref: item.product_ref || item.product_sku || item.sku,
        product_brand: item.product_brand || null, // 🔧 AJOUT: Mapper la marque depuis le backend
        product_image:
          item.product_image ||
          item.image_url ||
          "/images/categories/default.svg",
        stock_available: item.stock_available || 999,
        weight: item.weight || 0,
        options: item.options || {},
        // ✅ PHASE 4: Mapper les consignes depuis le backend
        consigne_unit: item.consigne_unit || 0,
        has_consigne: item.has_consigne || false,
        consigne_total: item.consigne_total || 0,
        // Gamme ID pour cross-sell
        pg_id: item.pg_id || undefined,
        // Vehicle type_id pour cross-sell contextuel
        type_id: item.type_id || undefined,
        // Attribution F1 : page d'ajout → buildOrderLines → orl_website_url
        website_url: item.website_url || undefined,
      })),
      summary: {
        total_items: (totals?.total_items as number) || 0,
        total_price:
          (totals?.total as number) || (totals?.total_price as number) || 0, // ✅ Backend envoie "total" pas "total_price"
        subtotal: (totals?.subtotal as number) || 0,
        tax_amount:
          (totals?.tax as number) || (totals?.tax_amount as number) || 0,
        shipping_cost:
          (totals?.shipping as number) ||
          (totals?.shipping_cost as number) ||
          0,
        discount_amount:
          (totals?.discount as number) ||
          (totals?.discount_amount as number) ||
          0,
        consigne_total: (totals?.consigne_total as number) || 0,
        currency: "EUR",
        // Le backend envoie `null` tant qu'aucune adresse n'est connue.
        delivery: cartSummarySchema.shape.delivery.parse(
          backendData.delivery ?? undefined,
        ),
      },
      metadata: {
        // L’API renvoie null pour un invité, le contrat frontend omet son identifiant.
        user_id: (backendData.user_id ?? undefined) as string | undefined,
        session_id: backendData.cart_id as string | undefined,
        last_updated: new Date().toISOString(),
        ...metadata,
      },
    };
  }

  /**
   * 🔄 Normaliser les données de panier (méthode legacy)
   */
  private normalizeCartData(rawCart: any): CartData {
    return {
      items: rawCart.items || [],
      summary: {
        total_items:
          rawCart.totals?.total_items || rawCart.summary?.total_items || 0,
        total_price:
          rawCart.totals?.total ||
          rawCart.totals?.total_price ||
          rawCart.summary?.total_price ||
          0, // ✅ Backend envoie totals.total
        subtotal: rawCart.totals?.subtotal || rawCart.summary?.subtotal || 0,
        tax_amount:
          rawCart.totals?.tax ||
          rawCart.totals?.tax_amount ||
          rawCart.summary?.tax_amount ||
          0,
        shipping_cost:
          rawCart.totals?.shipping ||
          rawCart.totals?.shipping_cost ||
          rawCart.summary?.shipping_cost ||
          0,
        discount_amount:
          rawCart.totals?.discount ||
          rawCart.totals?.discount_amount ||
          rawCart.summary?.discount_amount ||
          0,
        consigne_total:
          rawCart.totals?.consigne_total ||
          rawCart.summary?.consigne_total ||
          0,
        currency:
          rawCart.totals?.currency || rawCart.summary?.currency || "EUR",
      },
      metadata: rawCart.metadata || {},
    };
  }

  /**
   * 🔄 Convertir vers le format legacy pour compatibilité
   */
  private async getCartAsLegacyFormat(
    request: Request,
    context?: Readonly<RouterContextProvider>,
  ): Promise<Cart> {
    const cartData = await this.getCart(request, context);

    return {
      cart_id: cartData.metadata?.session_id || "default-cart",
      user_id: cartData.metadata?.user_id,
      items: cartData.items,
      totals: cartData.summary,
      metadata: cartData.metadata || {},
    };
  }

  /**
   * 📭 Panier vide
   */
  private getEmptyCart(): CartData {
    return {
      items: [],
      summary: {
        total_items: 0,
        total_price: 0,
        subtotal: 0,
        tax_amount: 0,
        shipping_cost: 0,
        consigne_total: 0,
        currency: "EUR",
      },
      metadata: {
        last_updated: new Date().toISOString(),
      },
    };
  }
}

/**
 * 🌟 Instance unique du service
 */
export const cartServerService = new CartServerService();

/**
 * 🎯 Fonctions utilitaires pour l'export
 */
export const getCart = (
  request: Request,
  context?: Readonly<RouterContextProvider>,
) => cartServerService.getCart(request, context);

export const addItem = (
  request: Request,
  productId: string,
  quantity: number = 1,
) => cartServerService.addItem(request, productId, quantity);

export const updateQuantity = (
  request: Request,
  itemId: string,
  quantity: number,
) => cartServerService.updateQuantity(request, itemId, quantity);

export const removeFromCart = (request: Request, itemId: string) =>
  cartServerService.removeFromCart(request, itemId);

export const clearCart = (request: Request) =>
  cartServerService.clearCart(request);

export const validateCart = (
  request: Request,
  context?: Readonly<RouterContextProvider>,
) => cartServerService.validateCart(request, context);

/**
 * 🚀 Service par défaut
 */
export default cartServerService;
