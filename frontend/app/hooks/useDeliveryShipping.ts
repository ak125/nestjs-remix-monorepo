import { useCallback, useEffect, useState } from "react";
import { useRevalidator } from "react-router";
import { type CartSummary } from "~/schemas/cart.schemas";
import { shippingAddressSchema } from "~/schemas/checkout.schemas";
import { logger } from "~/utils/logger";

/** Laisse finir la saisie du code postal avant d'interroger le panier. */
const TYPING_DELAY_MS = 300;

/**
 * Port du panier pour l'adresse saisie dans le tunnel.
 *
 * Le backend décide de la zone et du montant (`POST /api/cart/shipping`, puis
 * relecture du panier) : rien n'est calculé ici. `ready` signifie que le total
 * affiché vaut pour CETTE adresse ; le paiement n'est proposé que dans cet état.
 */
export function useDeliveryShipping(
  address: { zipCode: string; country: string },
  delivery: CartSummary["delivery"],
): {
  status: "incomplete" | "pending" | "ready" | "error";
  retry: () => void;
} {
  const { revalidate } = useRevalidator();
  const [failedKey, setFailedKey] = useState<string | null>(null);

  const zipCode = address.zipCode.trim();
  const country = address.country.trim();
  const isComplete =
    shippingAddressSchema.shape.zipCode.safeParse(zipCode).success;
  const isServed =
    delivery?.postal_code === zipCode && delivery.country === country;
  const pendingKey = isComplete && !isServed ? `${zipCode}|${country}` : null;
  const hasFailed = pendingKey !== null && failedKey === pendingKey;

  useEffect(() => {
    if (pendingKey === null) {
      setFailedKey(null);
      return;
    }
    if (hasFailed) return;

    const controller = new AbortController();
    const timer = setTimeout(async () => {
      try {
        const response = await fetch("/api/cart/shipping", {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({ postalCode: zipCode, country }),
          signal: controller.signal,
        });
        if (!response.ok) throw new Error(`HTTP ${response.status}`);
        await revalidate();
      } catch (error) {
        if (controller.signal.aborted) return;
        logger.error("[Checkout] Port non calculé pour l'adresse:", error);
      }
      // Sans effet si le panier relu porte bien cette adresse (`isServed`).
      if (!controller.signal.aborted) setFailedKey(pendingKey);
    }, TYPING_DELAY_MS);

    return () => {
      clearTimeout(timer);
      controller.abort();
    };
  }, [pendingKey, hasFailed, zipCode, country, revalidate]);

  const retry = useCallback(() => setFailedKey(null), []);

  const status = !isComplete
    ? "incomplete"
    : isServed
      ? "ready"
      : hasFailed
        ? "error"
        : "pending";
  return { status, retry };
}
