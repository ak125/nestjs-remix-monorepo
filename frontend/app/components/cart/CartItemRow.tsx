import { Info, Minus, Package, Plus, Trash2 } from "lucide-react";
import { useCallback, useEffect, useRef, useState } from "react";
import { useFetcher } from "react-router";
import {
  Tooltip,
  TooltipContent,
  TooltipProvider,
  TooltipTrigger,
} from "~/components/ui/tooltip";
import { type CartItem as CartItemType } from "~/schemas/cart.schemas";
import { trackRemoveFromCart } from "~/utils/analytics";
import { formatPrice, MAX_CART_QUANTITY } from "./cart-utils";

export function CartItemRow({
  item,
  draft,
  onDraftChange,
  locked,
}: {
  item: CartItemType;
  draft?: number;
  onDraftChange: (id: string, quantity?: number) => void;
  locked: boolean;
}) {
  const updateFetcher = useFetcher();
  const removeFetcher = useFetcher();
  const currentQuantity = draft ?? item.quantity;
  const [showConfirmDelete, setShowConfirmDelete] = useState(false);
  const debounceRef = useRef<ReturnType<typeof setTimeout> | null>(null);
  const isUpdating = updateFetcher.state !== "idle";
  const isRemoving = removeFetcher.state !== "idle";
  const pending = draft !== undefined || isUpdating;

  useEffect(() => {
    return () => {
      if (debounceRef.current) clearTimeout(debounceRef.current);
      onDraftChange(item.id);
    };
  }, [item.id, onDraftChange]);

  // Le loader revalidé fait foi, y compris après un refus.
  useEffect(() => {
    if (updateFetcher.state === "idle" && updateFetcher.data) {
      onDraftChange(item.id);
      window.dispatchEvent(new Event("cart:updated"));
    }
  }, [item.id, onDraftChange, updateFetcher.state, updateFetcher.data]);

  useEffect(() => {
    if (removeFetcher.state === "idle" && removeFetcher.data) {
      window.dispatchEvent(new Event("cart:updated"));
    }
  }, [removeFetcher.state, removeFetcher.data]);

  const handleQuantityChange = useCallback(
    (newQuantity: number) => {
      if (
        newQuantity < 1 ||
        newQuantity > MAX_CART_QUANTITY ||
        newQuantity === currentQuantity
      )
        return;

      // Debounce 300ms
      if (debounceRef.current) clearTimeout(debounceRef.current);
      if (newQuantity === item.quantity) {
        onDraftChange(item.id);
        return;
      }
      onDraftChange(item.id, newQuantity);
      debounceRef.current = setTimeout(() => {
        debounceRef.current = null;
        updateFetcher.submit(
          {
            intent: "update",
            productId: String(item.product_id),
            quantity: String(newQuantity),
          },
          { method: "post" },
        );
      }, 300);
    },
    [
      currentQuantity,
      item.id,
      item.quantity,
      item.product_id,
      onDraftChange,
      updateFetcher,
    ],
  );

  const handleRemove = useCallback(() => {
    // GA4: track remove_from_cart AVANT la suppression effective
    trackRemoveFromCart(
      {
        id: String(item.product_id),
        name: item.product_name || "",
        price: Number(item.price ?? 0),
      },
      currentQuantity,
    );
    removeFetcher.submit(
      {
        intent: "remove",
        productId: String(item.product_id),
      },
      { method: "post" },
    );
  }, [
    item.product_id,
    item.product_name,
    item.price,
    currentQuantity,
    removeFetcher,
  ]);

  // Price calculation: prefer explicit fields, fallback to price as unit
  const unitPrice = Number(item.unit_price ?? item.price ?? 0);
  const totalPrice = Number(item.total_price ?? unitPrice * currentQuantity);

  return (
    <div
      className={`bg-white rounded-xl border shadow-sm transition-all duration-300 overflow-hidden ${
        isUpdating || isRemoving
          ? "opacity-50 pointer-events-none"
          : "hover:shadow-md hover:border-slate-300"
      }`}
    >
      <div className="p-4 sm:p-5">
        <div className="flex items-start gap-3 mb-4">
          <div className="w-20 h-20 shrink-0 bg-slate-100 rounded-lg overflow-hidden">
            {item.product_image &&
            item.product_image !== "/images/categories/default.svg" ? (
              <img
                src={item.product_image}
                alt={item.product_name || "Produit"}
                className="w-full h-full object-contain p-1"
                loading="lazy"
              />
            ) : (
              <div className="w-full h-full flex items-center justify-center">
                <Package className="h-8 w-8 text-slate-300" />
              </div>
            )}
          </div>

          <div className="flex-1 min-w-0">
            <h3 className="font-bold text-slate-900 text-base sm:text-lg leading-tight truncate">
              {item.product_name || item.name || "Produit sans nom"}
            </h3>
            <p className="text-xs text-slate-500 mt-1">
              {item.product_brand &&
              item.product_brand !== "MARQUE INCONNUE" &&
              item.product_brand !== "Non spécifiée"
                ? `${item.product_brand} · `
                : ""}
              Réf. {item.product_sku || item.product_id}
            </p>
            <div className="flex flex-wrap items-center gap-2 mt-2">
              {" "}
              {item.has_consigne && (item.consigne_unit ?? 0) > 0 && (
                <TooltipProvider>
                  <Tooltip>
                    <TooltipTrigger asChild>
                      <span className="inline-flex items-center gap-1 px-2 py-1 rounded text-xs font-medium bg-amber-100 text-amber-700 border border-amber-200 cursor-help">
                        +{formatPrice(item.consigne_unit!)} consigne
                        <Info className="h-3 w-3" />
                      </span>
                    </TooltipTrigger>
                    <TooltipContent>
                      <p className="max-w-[200px] text-xs">
                        Consigne remboursée en entier si l'ancienne pièce nous
                        revient dans les 30 jours après la réception. Passé ce
                        délai, elle n'est pas remboursée.
                      </p>
                    </TooltipContent>
                  </Tooltip>
                </TooltipProvider>
              )}
            </div>
          </div>

          {!showConfirmDelete ? (
            <button
              onClick={() => setShowConfirmDelete(true)}
              disabled={locked || pending || isRemoving}
              className="min-h-[44px] min-w-[44px] flex items-center justify-center text-red-900 hover:text-red-500 hover:bg-red-50 rounded-lg transition-colors disabled:opacity-30"
              aria-label="Supprimer cet article"
            >
              <Trash2 className="h-5 w-5" />
            </button>
          ) : (
            <div className="flex items-center gap-2">
              <button
                onClick={() => setShowConfirmDelete(false)}
                className="px-3 py-2 min-h-[44px] text-sm bg-slate-100 hover:bg-slate-200 rounded-lg transition-colors"
              >
                Annuler
              </button>
              <button
                onClick={handleRemove}
                disabled={locked || pending || isRemoving}
                className="px-3 py-2 min-h-[44px] text-sm bg-red-500 hover:bg-red-600 text-white rounded-lg transition-colors disabled:opacity-50"
              >
                {isRemoving ? "..." : "Confirmer"}
              </button>
            </div>
          )}
        </div>

        <div className="flex items-center justify-between gap-4 pt-3 border-t border-slate-100">
          <div className="flex items-center gap-3">
            <span className="text-sm text-slate-500 hidden md:inline">
              Quantité :
            </span>
            <div className="flex items-center border rounded-lg overflow-hidden bg-slate-50">
              <button
                onClick={() => handleQuantityChange(currentQuantity - 1)}
                disabled={
                  locked || isUpdating || isRemoving || currentQuantity <= 1
                }
                className="min-h-[44px] min-w-[44px] flex items-center justify-center hover:bg-slate-200 disabled:opacity-30 disabled:cursor-not-allowed transition-colors"
                aria-label="Diminuer la quantité"
              >
                <Minus className="h-4 w-4 text-slate-600" />
              </button>
              <span className="px-4 py-2 font-bold text-lg bg-white min-w-[50px] text-center border-x">
                {currentQuantity}
              </span>
              <button
                onClick={() => handleQuantityChange(currentQuantity + 1)}
                disabled={
                  locked ||
                  isUpdating ||
                  isRemoving ||
                  currentQuantity >= MAX_CART_QUANTITY
                }
                className="min-h-[44px] min-w-[44px] flex items-center justify-center hover:bg-slate-200 disabled:opacity-30 disabled:cursor-not-allowed transition-colors"
                aria-label="Augmenter la quantité"
              >
                <Plus className="h-4 w-4 text-slate-600" />
              </button>
            </div>
          </div>

          <div className="text-right">
            <div className="text-2xl font-bold text-navy">
              {pending ? "…" : formatPrice(totalPrice)}
            </div>
            <div className="text-xs text-slate-500">
              {currentQuantity > 1
                ? `${currentQuantity} × ${formatPrice(unitPrice)}`
                : `Prix unitaire : ${formatPrice(unitPrice)}`}
            </div>
          </div>
        </div>

        {(pending || isRemoving) && (
          <div className="mt-3 flex items-center justify-center gap-2 text-cta text-sm">
            <div className="animate-spin w-4 h-4 border-2 border-cta border-t-transparent rounded-full"></div>
            <span>{pending ? "Mise à jour..." : "Suppression..."}</span>
          </div>
        )}

        {!pending &&
          (updateFetcher.data as { error?: string } | undefined)?.error && (
            <p
              role="alert"
              className="mt-2 text-sm text-red-600 bg-red-50 rounded px-3 py-1.5"
            >
              {(updateFetcher.data as { error: string }).error}
            </p>
          )}
      </div>
    </div>
  );
}
