import {
  ArrowRight,
  Info,
  Package,
  RotateCcw,
  Shield,
  ShoppingBag,
  Truck,
} from "lucide-react";
import { Link } from "react-router";
import { DeliveryRefusal } from "~/components/checkout/DeliveryRefusal";
import { Badge } from "~/components/ui/badge";
import {
  Tooltip,
  TooltipContent,
  TooltipProvider,
  TooltipTrigger,
} from "~/components/ui/tooltip";
import { useHydrated } from "~/hooks/useHydrated";
import { useReturnPolicy, useShippingPolicy } from "~/hooks/useRootData";
import { cn } from "~/lib/utils";
import { type CartSummary as CartSummaryType } from "~/schemas/cart.schemas";
import { returnWindowLabel } from "~/utils/return-policy-wording";
import {
  applicableFreeShippingScope,
  applicableFreeShippingThreshold,
  formatPrice,
} from "./cart-utils";

export function CheckoutLink({
  disabled,
  refused = false,
  className,
  children,
}: {
  disabled: boolean;
  /** Adresse non servie : le bouton reste visible, sans mener à la commande. */
  refused?: boolean;
  className: string;
  children: React.ReactNode;
}) {
  const ready = useHydrated();
  if (!ready || disabled)
    return (
      <button
        type="button"
        disabled
        className={className + " opacity-70 text-black font-bold"}
      >
        {ready ? "Mise à jour du panier…" : "Chargement du panier…"}
      </button>
    );
  if (refused)
    return (
      <button
        type="button"
        disabled
        className={cn(
          className,
          "cursor-not-allowed bg-slate-200 text-slate-600 shadow-none hover:bg-slate-200 hover:shadow-none",
        )}
      >
        {children}
      </button>
    );
  return (
    <Link to="/checkout" className={className}>
      {children}
    </Link>
  );
}

export function CartSummaryBlock({
  summary,
  isUpdating,
}: {
  summary: CartSummaryType;
  isUpdating: boolean;
}) {
  const total =
    summary.total_price ||
    summary.subtotal +
      (summary.consigne_total || 0) +
      summary.tax_amount +
      summary.shipping_cost -
      (summary.discount_amount || 0);
  const shippingPolicy = useShippingPolicy();
  const returnPolicy = useReturnPolicy();
  // Seuil de la zone livrée si elle est connue (`null` en Corse et en DOM-TOM :
  // port jamais offert), sinon celui de la métropole.
  const freeShippingThreshold = applicableFreeShippingThreshold(
    summary.delivery?.free_from_subtotal,
    shippingPolicy,
  );
  const freeShippingScope = applicableFreeShippingScope(
    summary.delivery?.free_from_subtotal,
    shippingPolicy,
  );
  const destination = summary.delivery?.destination;
  const refusal = summary.delivery?.refusal;
  const isEligibleFreeShipping =
    freeShippingThreshold !== null && summary.subtotal >= freeShippingThreshold;
  const isLite =
    summary.total_items <= 3 &&
    !(summary.consigne_total > 0) &&
    !(summary.discount_amount && summary.discount_amount > 0);

  return (
    <div
      className={`grid grid-cols-1 bg-white border-2 border-slate-200 rounded-2xl shadow-xl overflow-hidden transition-all ${
        isUpdating ? "opacity-50 scale-[0.98]" : "hover:shadow-2xl"
      }`}
    >
      <div className="bg-navy text-white px-4 sm:px-6 py-3 sm:py-4">
        <h2 className="text-lg sm:text-xl font-bold flex items-center gap-2">
          <Package className="h-5 w-5" />R{"\u00e9"}sum{"\u00e9"} de la commande
          {isUpdating && (
            <div className="animate-spin w-3 h-3 border-2 border-current border-t-transparent rounded-full ml-auto"></div>
          )}
        </h2>
      </div>

      {isUpdating && (
        <p
          role="status"
          className="col-start-1 row-start-2 flex items-center justify-center px-4 text-center text-sm font-medium text-slate-700"
        >
          Actualisation du total et des frais de livraison…
        </p>
      )}
      <div
        aria-busy={isUpdating}
        className={`col-start-1 row-start-2 p-4 sm:p-6 space-y-3 ${isUpdating ? "invisible" : ""}`}
      >
        {!isLite && (
          <div className="flex justify-between items-center p-3 bg-slate-50 rounded-xl border border-slate-200">
            <span className="font-semibold text-slate-700 flex items-center gap-2">
              <ShoppingBag className="h-4 w-4 text-navy" />
              Articles
            </span>
            <Badge variant="info" size="sm" className="text-sm px-3 py-0.5">
              {summary.total_items}
            </Badge>
          </div>
        )}

        <div className="flex justify-between items-center py-3 border-b border-slate-100">
          <span className="text-slate-600">Sous-total produits</span>
          <span className="font-semibold text-lg">
            {formatPrice(summary.subtotal)}
          </span>
        </div>

        {(summary.consigne_total ?? 0) > 0 && (
          <div className="flex justify-between items-center p-3 bg-amber-50 rounded-xl border-2 border-amber-200">
            <span className="text-amber-800 font-medium flex items-center gap-2">
              <span className="text-xl">&#9851;</span>
              Consignes
              <span className="text-xs bg-amber-200 text-amber-700 px-2 py-0.5 rounded-full">
                remboursables
              </span>
              <TooltipProvider>
                <Tooltip>
                  <TooltipTrigger asChild>
                    <Info className="h-3.5 w-3.5 text-amber-500 cursor-help" />
                  </TooltipTrigger>
                  <TooltipContent>
                    <p className="max-w-[220px] text-xs">
                      Rembours{"\u00e9"}e apr{"\u00e8"}s retour de l'ancienne pi
                      {"\u00e8"}ce usag{"\u00e9"}e.
                    </p>
                  </TooltipContent>
                </Tooltip>
              </TooltipProvider>
            </span>
            <span className="font-bold text-amber-700">
              +{formatPrice(summary.consigne_total)}
            </span>
          </div>
        )}

        <div className="flex justify-between items-center py-3 border-b border-slate-100">
          <span className="text-slate-600 flex items-center gap-2">
            <Truck className="h-4 w-4 shrink-0" />
            <span>
              Livraison{destination && ` ${destination}`}
              {destination && !refusal && (
                <Link
                  to="/checkout"
                  className="flex min-h-11 items-center text-xs text-slate-500 underline underline-offset-2 hover:text-slate-700 sm:min-h-0"
                >
                  Changer d'adresse
                </Link>
              )}
            </span>
          </span>
          {refusal ? (
            <span className="text-sm font-medium text-slate-600">
              Indisponible
            </span>
          ) : isEligibleFreeShipping ? (
            <span className="text-right">
              <span className="font-bold text-green-600">OFFERTE</span>
              {freeShippingScope && (
                <span className="block text-xs text-slate-500">
                  {freeShippingScope}
                </span>
              )}
            </span>
          ) : summary.shipping_cost > 0 ? (
            <span className="font-medium">
              {formatPrice(summary.shipping_cost)}
            </span>
          ) : freeShippingThreshold !== null ? (
            <span className="text-right text-sm text-slate-400 italic">
              Offerte d{"\u00e8"}s {formatPrice(freeShippingThreshold)}{" "}
              {freeShippingScope}
            </span>
          ) : (
            <span className="text-sm text-slate-400 italic">
              Calcul{"\u00e9"}e avant le paiement
            </span>
          )}
        </div>

        {summary.tax_amount > 0 && (
          <div className="flex justify-between py-3 border-b border-slate-100">
            <span className="text-slate-600">TVA incluse</span>
            <span className="font-medium">
              {formatPrice(summary.tax_amount)}
            </span>
          </div>
        )}

        {(summary.discount_amount ?? 0) > 0 && (
          <div className="flex justify-between items-center p-3 bg-green-50 rounded-xl border-2 border-green-200">
            <span className="text-green-700 font-medium flex items-center gap-2">
              <span className="text-xl">&#127873;</span>
              Remise appliqu{"\u00e9"}e
            </span>
            <span className="font-bold text-green-700">
              -{formatPrice(summary.discount_amount!)}
            </span>
          </div>
        )}

        <div className="mt-4 pt-4 border-t-2 border-slate-200">
          <div className="flex justify-between items-center p-5 bg-cta rounded-xl shadow-lg">
            <span className="font-bold text-lg text-black">
              {refusal ? "Sous-total" : "Total TTC"}
            </span>
            <span className="font-extrabold text-3xl text-black">
              {formatPrice(total)}
            </span>
          </div>
        </div>
      </div>
      <div className="px-4 sm:px-6 pb-4 sm:pb-6 space-y-3">
        {refusal && (
          <DeliveryRefusal message={refusal}>
            <Link
              to="/checkout"
              className="flex min-h-11 items-center text-base font-bold underline underline-offset-2"
            >
              Changer d'adresse
            </Link>
          </DeliveryRefusal>
        )}
        <CheckoutLink
          disabled={isUpdating}
          refused={!!refusal}
          className="w-full py-4 px-6 bg-cta hover:bg-cta-hover rounded-xl shadow-lg hover:shadow-xl transition-all duration-300 flex items-center justify-center gap-3"
        >
          <span className={`${refusal ? "" : "text-black "}font-bold text-lg`}>
            Continuer vers la livraison
          </span>
          {!refusal && <ArrowRight className="h-5 w-5 text-black" />}
        </CheckoutLink>

        <div className="grid grid-cols-3 gap-3 pt-2 text-center text-xs text-slate-500">
          <div className="flex flex-col items-center gap-1">
            <Shield className="h-4 w-4" />
            <span>
              Paiement s{"\u00e9"}curis{"\u00e9"}
            </span>
          </div>
          <div className="flex flex-col items-center gap-1">
            <Truck className="h-4 w-4" />
            <span>Exp{"\u00e9"}dition 24-48h</span>
          </div>
          {returnPolicy && (
            <div className="flex flex-col items-center gap-1">
              <RotateCcw className="h-4 w-4" />
              <span>{returnWindowLabel(returnPolicy)}</span>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
