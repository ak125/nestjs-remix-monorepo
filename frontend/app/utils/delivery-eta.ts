/**
 * Dates de livraison estimées : le serveur les calcule (`delivery.estimate` du
 * panier, source unique `backend/src/modules/cart/config/delivery-delay.config.ts`),
 * ce module ne fait que les écrire.
 */
import { type CartSummary } from "~/schemas/cart.schemas";

export type DeliveryEstimate = NonNullable<
  NonNullable<CartSummary["delivery"]>["estimate"]
>;

// Jour de calendrier « AAAA-MM-JJ », lu à minuit UTC : écrit en UTC, sinon un
// appareil à l'ouest de Greenwich afficherait la veille.
const DAY_FORMAT = new Intl.DateTimeFormat("fr-FR", {
  weekday: "long",
  day: "numeric",
  month: "long",
  timeZone: "UTC",
});

const formatDay = (day: string): string =>
  DAY_FORMAT.format(new Date(day)).replace(/ 1 /, " 1er ");

/** « du mardi 29 décembre au lundi 4 janvier ». */
export function formatDeliveryRange({ from, to }: DeliveryEstimate): string {
  return `du ${formatDay(from)} au ${formatDay(to)}`;
}
