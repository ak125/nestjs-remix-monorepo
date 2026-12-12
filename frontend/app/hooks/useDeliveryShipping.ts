import { startTransition, useCallback, useEffect, useState } from "react";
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
 * relecture du panier) : rien n'est calculé ici. `ready` signifie que cette
 * adresse a été envoyée et que le panier relu porte la zone répondue ; le
 * paiement n'est proposé que dans cet état.
 */
export function useDeliveryShipping(
  address: { zipCode: string; country: string },
  delivery: CartSummary["delivery"],
): {
  status: "incomplete" | "pending" | "ready" | "error";
  retry: () => void;
} {
  const { revalidate } = useRevalidator();
  // Réponse du dernier envoi ; `zone` nulle = envoi en échec.
  const [answer, setAnswer] = useState<{
    key: string;
    zone: string | null;
  } | null>(null);

  const zipCode = address.zipCode.trim();
  const country = address.country.trim();
  const key = `${zipCode}|${country}`;
  const isComplete =
    shippingAddressSchema.shape.zipCode.safeParse(zipCode).success;
  const isAnswered = answer?.key === key;

  useEffect(() => {
    if (!isComplete || isAnswered) return;

    const controller = new AbortController();
    const timer = setTimeout(async () => {
      let zone: string | null = null;
      try {
        const response = await fetch("/api/cart/shipping", {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({ postalCode: zipCode, country }),
          signal: controller.signal,
        });
        if (!response.ok) throw new Error(`HTTP ${response.status}`);
        zone = (await response.json()).shipping.zone;
        await revalidate();
      } catch (error) {
        if (controller.signal.aborted) return;
        logger.error("[Checkout] Port non calculé pour l'adresse:", error);
      }
      if (controller.signal.aborted) return;
      // Transition : appliquée avec le panier relu, pas avant lui.
      startTransition(() => setAnswer({ key, zone }));
    }, TYPING_DELAY_MS);

    return () => {
      clearTimeout(timer);
      controller.abort();
    };
  }, [isComplete, isAnswered, key, zipCode, country, revalidate]);

  const retry = useCallback(() => setAnswer(null), []);

  if (!isComplete) return { status: "incomplete", retry };
  if (!isAnswered) return { status: "pending", retry };
  const isServed = answer.zone !== null && answer.zone === delivery?.zone;
  return { status: isServed ? "ready" : "error", retry };
}
