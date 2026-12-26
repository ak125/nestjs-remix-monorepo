import { useEffect, useState } from "react";
import { useRouteLoaderData } from "react-router";
import { logger } from "~/utils/logger";
import { type loader } from "../root";
import { type CartData } from "../schemas/cart.schemas";

export const useOptionalUser = () => {
  const data = useRouteLoaderData<typeof loader>("root");

  if (!data) {
    // Retourner null au lieu de lancer une erreur
    logger.warn("Root loader was not run - returning null user");
    return null;
  }
  return data.user;
};

/**
 * Règle de port de la France métropolitaine (forfait, seuil de gratuité), servie
 * par le backend dans le root loader. `null` si elle n'a pas pu être lue : le
 * composant n'affiche alors aucune promesse de seuil.
 */
export const useShippingPolicy = () => {
  const data = useRouteLoaderData<typeof loader>("root");
  return data?.shippingPolicy ?? null;
};

/**
 * Politique de retour (délai, frais, remboursement), servie par le backend dans
 * le root loader. `null` si elle n'a pas pu être lue : aucun délai n'est affiché.
 */
export const useReturnPolicy = () => {
  const data = useRouteLoaderData<typeof loader>("root");
  return data?.returnPolicy ?? null;
};

// Seulement les abonnés montés dans cet onglet. Ne conserver aucun panier
// au niveau du module, ni dans le stockage du navigateur.
const subscribers = new Set<(cart: CartData) => void>();

export function publishConfirmedCart(cart: CartData) {
  subscribers.forEach((receive) => receive(cart));
}

/** Le volet et les compteurs partagent la confirmation du POST avant
 * la revalidation du chargeur racine. Une ancienne promesse ne peut plus
 * écraser une confirmation ou le résultat de la navigation suivante. */
export const useRootCart = () => {
  const data = useRouteLoaderData<typeof loader>("root");
  const [resolvedCart, setResolvedCart] = useState<CartData | null>(null);

  useEffect(() => {
    let pending = true;
    const receive = (cart: CartData) => {
      pending = false;
      setResolvedCart(cart);
    };
    subscribers.add(receive);
    void Promise.resolve(data?.cart).then(
      (cart) => {
        if (pending) setResolvedCart(cart ?? null);
      },
      () => {
        if (pending) setResolvedCart(null);
      },
    );
    return () => {
      pending = false;
      subscribers.delete(receive);
    };
  }, [data?.cart]);

  return resolvedCart;
};
