import { startTransition, useCallback, useEffect, useState } from "react";
import { useRevalidator } from "react-router";
import { type CartSummary } from "~/schemas/cart.schemas";
import { OTHER_COUNTRY, isUsableZipCode } from "~/schemas/checkout.schemas";
import { logger } from "~/utils/logger";

/** Laisse finir la saisie du code postal avant d'interroger le panier. */
const TYPING_DELAY_MS = 300;

/**
 * Port du panier pour l'adresse saisie dans le tunnel.
 *
 * Le backend décide de la zone et du montant (`POST /api/cart/shipping`, puis
 * relecture du panier) : rien n'est calculé ici. `ready` signifie que cette
 * adresse a été envoyée et que le panier relu porte la zone répondue ; le
 * paiement n'est proposé que dans cet état. `refused` : le serveur ne livre pas
 * cette adresse, `refusal` est le texte à afficher. `unconfirmed` : le code
 * postal est proposé par le site, rien n'est envoyé avant l'accord du client.
 */
export function useDeliveryShipping(
  address: { zipCode: string; country: string },
  delivery: CartSummary["delivery"],
  isUnconfirmed = false,
): {
  status:
    | "unconfirmed"
    | "incomplete"
    | "pending"
    | "ready"
    | "error"
    | "refused";
  refusal: string | null;
  retry: () => void;
} {
  const { revalidate } = useRevalidator();
  // Réponse du dernier envoi ; `zone` nulle = envoi en échec.
  const [answer, setAnswer] = useState<{
    key: string;
    zone: string | null;
    refusal: string | null;
  } | null>(null);

  const zipCode = address.zipCode.trim();
  const country = address.country.trim();
  const key = `${zipCode}|${country}`;
  // « Autre pays » suffit : le serveur refuse sans attendre le code postal.
  const isComplete =
    !isUnconfirmed &&
    (country === OTHER_COUNTRY || isUsableZipCode(zipCode, country));
  const isAnswered = answer?.key === key;

  useEffect(() => {
    if (!isComplete || isAnswered) return;

    const controller = new AbortController();
    const timer = setTimeout(async () => {
      let zone: string | null = null;
      let refusal: string | null = null;
      try {
        const response = await fetch("/api/cart/shipping", {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({ postalCode: zipCode, country }),
          signal: controller.signal,
        });
        if (!response.ok) throw new Error(`HTTP ${response.status}`);
        const { shipping } = await response.json();
        zone = shipping.zone;
        refusal = shipping.refusal ?? null;
        await revalidate();
      } catch (error) {
        if (controller.signal.aborted) return;
        logger.error("[Checkout] Port non calculé pour l'adresse:", error);
      }
      if (controller.signal.aborted) return;
      // Transition : appliquée avec le panier relu, pas avant lui.
      startTransition(() => setAnswer({ key, zone, refusal }));
    }, TYPING_DELAY_MS);

    return () => {
      clearTimeout(timer);
      controller.abort();
    };
  }, [isComplete, isAnswered, key, zipCode, country, revalidate]);

  const retry = useCallback(() => setAnswer(null), []);

  const refusal = isComplete && isAnswered ? answer.refusal : null;
  if (isUnconfirmed) return { status: "unconfirmed", refusal, retry };
  if (!isComplete) return { status: "incomplete", refusal, retry };
  if (!isAnswered) return { status: "pending", refusal, retry };
  if (refusal) return { status: "refused", refusal, retry };
  const isServed = answer.zone !== null && answer.zone === delivery?.zone;
  return { status: isServed ? "ready" : "error", refusal, retry };
}
