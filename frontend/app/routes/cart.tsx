/**
 * CART PAGE - Route principale du panier
 *
 * - useFetcher pour update/remove/clear (via api.cart action)
 * - Types CartItem/CartSummary depuis ~/types/cart
 * - Per-item fetchers (pas de global isProcessing)
 * - Debounce 300ms sur quantite +/-
 * - Inline confirmation pour vider le panier
 */

import {
  ArrowRight,
  Car,
  ChevronLeft,
  ShoppingBag,
  Trash2,
} from "lucide-react";
import { useCallback, useEffect, useRef, useState } from "react";
import {
  type ActionFunctionArgs,
  type LoaderFunctionArgs,
  type MetaFunction,
  data,
  Link,
  isRouteErrorResponse,
  useFetcher,
  useFetchers,
  useLoaderData,
  useRevalidator,
  useRouteError,
} from "react-router";
import {
  buildRestoreAddItemBody,
  type CartBackupItem,
  formatPrice,
  saveCartToLocalStorage,
  loadCartFromLocalStorage,
  clearCartLocalStorage,
} from "~/components/cart/cart-utils";
import {
  CartCrossSell,
  type CrossSellGamme,
} from "~/components/cart/CartCrossSell";
import { CartItemRow } from "~/components/cart/CartItemRow";
import {
  CartSummaryBlock,
  CheckoutLink,
} from "~/components/cart/CartSummaryBlock";
import { EmptyCart } from "~/components/cart/EmptyCart";
import { FreeShippingProgress } from "~/components/cart/FreeShippingProgress";
import { CheckoutStepper } from "~/components/checkout/CheckoutStepper";
import { ErrorGeneric } from "~/components/errors/ErrorGeneric";
import Container from "~/components/layout/Container";
import {
  MobileBottomBar,
  MobileBottomBarSpacer,
} from "~/components/layout/MobileBottomBar";
import { Button } from "~/components/ui/button";
import { useHydrated } from "~/hooks/useHydrated";
import {
  cartActionSchema,
  type CartItem as CartItemType,
  type CartSummary as CartSummaryType,
} from "~/schemas/cart.schemas";
import { trackViewCart } from "~/utils/analytics";
import { serverObservabilityContext } from "~/utils/load-context";
import { logger } from "~/utils/logger";
import { reportLoaderError } from "~/utils/observability.server";
import { PageRole, createPageRoleMeta } from "~/utils/page-role.types";
import {
  getVehicleFromCookie,
  formatVehicleName,
  getVehicleBreadcrumbData,
  type VehicleCookie,
} from "~/utils/vehicle-cookie";
import {
  cartPageHeaders,
  clearCart,
  getCart,
  removeFromCart,
  resolveCartVehicle,
  updateQuantity,
} from "../services/cart.server";

export const headers = cartPageHeaders;

export const handle = {
  hideGlobalFooter: true,
  pageRole: createPageRoleMeta(PageRole.RX_CHECKOUT, {
    clusterId: "cart",
    canonicalEntity: "panier",
    funnelStage: "decision",
    conversionGoal: "purchase",
  }),
};

export const meta: MetaFunction = () => [
  { title: "Mon panier | AutoMecanik" },
  { name: "robots", content: "noindex, nofollow" },
  {
    tagName: "link",
    rel: "canonical",
    href: "https://www.automecanik.com/cart",
  },
];

export const loader = async ({ request, context }: LoaderFunctionArgs) => {
  try {
    // Paralléliser getCart + vehicle cookie (indépendants)
    const [cartData, vehicle] = await Promise.all([
      getCart(request),
      getVehicleFromCookie(request.headers.get("Cookie")),
    ]);

    // Shadow validation Zod (log sans bloquer)
    const { cartSchema } = await import("~/schemas/cart.schemas");
    const validation = cartSchema.safeParse(cartData);
    if (!validation.success) {
      logger.warn(
        "[Cart Loader] Validation Zod echouee:",
        validation.error.flatten(),
      );
    }

    const { vehicle: effectiveVehicle, crossSellTypeId } = resolveCartVehicle(
      cartData,
      vehicle,
    );

    // Cross-sell : fetch non-bloquant (ne retarde pas le rendu si lent)
    let crossSellGammes: CrossSellGamme[] = [];
    const firstPgId = cartData.items.find((i) => i.pg_id)?.pg_id;
    if (crossSellTypeId && firstPgId) {
      try {
        const backendUrl = process.env.BACKEND_URL || "http://localhost:3000";
        const res = await fetch(
          `${backendUrl}/api/cross-selling/v5/${crossSellTypeId}/${firstPgId}`,
          {
            headers: { "User-Agent": "RemixCartLoader/1.0" },
            signal: AbortSignal.timeout(2000), // Timeout 2s — cross-sell is nice-to-have
          },
        );
        if (res.ok) {
          const data = (await res.json()) as {
            data?: { cross_gammes?: CrossSellGamme[] };
          };
          crossSellGammes = (data.data?.cross_gammes ?? []).slice(0, 4);
        }
      } catch {
        // Cross-sell failure is non-critical
      }
    }

    return {
      cart: cartData,
      vehicle: effectiveVehicle,
      crossSellGammes,
      success: true,
      error: null,
    };
  } catch (err) {
    // Observabilité : un getCart en échec est rattrapé ici (dégradation
    // gracieuse) → invisible pour Sentry sans remontée explicite.
    reportLoaderError(
      context.get(serverObservabilityContext) ?? undefined,
      "cart_load_failed",
      err,
      {
        method: request.method,
        pathname: new URL(request.url).pathname,
      },
    );
    return {
      cart: {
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
      },
      vehicle: null,
      crossSellGammes: [] as CrossSellGamme[],
      success: false,
      error: "Erreur lors du chargement du panier",
    };
  }
};

export async function action({ request }: ActionFunctionArgs) {
  const formData = await request.formData();
  const parsed = cartActionSchema.safeParse(Object.fromEntries(formData));

  if (!parsed.success) {
    return data(
      {
        success: false,
        error: "Donnees invalides",
        issues: parsed.error.flatten(),
      },
      { status: 400 },
    );
  }

  const input = parsed.data;

  try {
    switch (input.intent) {
      case "update":
        return await updateQuantity(request, input.productId, input.quantity);
      case "remove":
        return await removeFromCart(request, input.productId);
      case "clear":
        return await clearCart(request);
    }
  } catch (error) {
    logger.error("[Cart Action] Erreur:", error);
    return data(
      { success: false, error: "Erreur serveur panier" },
      { status: 500 },
    );
  }
}

export default function CartPage() {
  const ready = useHydrated();
  const { cart, vehicle, crossSellGammes, success, error } =
    useLoaderData<typeof loader>();
  const clearFetcher = useFetcher();
  const fetchers = useFetchers();
  const revalidator = useRevalidator();
  const [showClearConfirm, setShowClearConfirm] = useState(false);

  const isClearPending = clearFetcher.state !== "idle";
  // Les fetchers ne sont visibles qu'après les 300 ms de regroupement des clics.
  const [drafts, setDrafts] = useState<Record<string, number>>({});
  const onDraftChange = useCallback((id: string, quantity?: number) => {
    setDrafts((previous) => {
      if (previous[id] === quantity) return previous;
      const next = { ...previous };
      if (quantity === undefined) delete next[id];
      else next[id] = quantity;
      return next;
    });
  }, []);
  const isAnyMutating =
    Object.keys(drafts).length > 0 ||
    fetchers.some((f) => f.state !== "idle" && f.formData?.get("intent"));

  // GA4: track view_cart once on mount
  useEffect(() => {
    if (cart?.items?.length) {
      const validItems = cart.items.filter(
        (item): item is NonNullable<typeof item> => item !== null,
      );
      if (validItems.length > 0) {
        trackViewCart(validItems as any[], cart.summary?.subtotal || 0);
      }
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // localStorage backup: save cart items whenever they change.
  // La sauvegarde n'est effacée que si le panier a été vidé sur cette page :
  // un panier vide à l'arrivée (session perdue) ou un chargement en erreur
  // doit au contraire la conserver, pour que la restauration soit proposée.
  const hadItemsRef = useRef(false);
  useEffect(() => {
    if (cart?.items?.length) {
      hadItemsRef.current = true;
      // eslint-disable-next-line @typescript-eslint/no-explicit-any -- Remix Jsonify adds null to array type
      saveCartToLocalStorage(cart.items.filter(Boolean) as any);
    } else if (hadItemsRef.current && success && !error) {
      clearCartLocalStorage();
    }
  }, [cart?.items, success, error]);

  // Sync navbar after clear cart completes
  useEffect(() => {
    if (clearFetcher.state === "idle" && clearFetcher.data) {
      window.dispatchEvent(new Event("cart:updated"));
      setShowClearConfirm(false);
    }
  }, [clearFetcher.state, clearFetcher.data]);

  const handleClearCart = () => {
    clearFetcher.submit({ intent: "clear" }, { method: "post" });
  };

  // Restore cart from localStorage if session is empty
  const [backupItems, setBackupItems] = useState<CartBackupItem[] | null>(null);
  const [isRestoring, setIsRestoring] = useState(false);

  useEffect(() => {
    if (!cart.items || cart.items.length === 0) {
      const backup = loadCartFromLocalStorage();
      if (backup && backup.length > 0) {
        setBackupItems(backup);
      }
    }
  }, [cart.items]);

  // Défini avant les retours conditionnels pour être réutilisable depuis la
  // branche erreur ET la branche panier-vide (restauration localStorage).
  const handleRestoreCart = async () => {
    if (!backupItems) return;
    setIsRestoring(true);
    try {
      for (const item of backupItems) {
        await fetch("/api/cart/items", {
          method: "POST",
          credentials: "include",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify(buildRestoreAddItemBody(item)),
        });
      }
      clearCartLocalStorage();
      window.location.reload();
    } catch {
      setIsRestoring(false);
    }
  };

  if (!success || error) {
    const isRetrying = revalidator.state !== "idle";
    return (
      <div className="min-h-[100dvh] bg-slate-50 py-8">
        <Container>
          {backupItems && backupItems.length > 0 && (
            <div className="mb-6 rounded-xl border border-blue-200 bg-blue-50 p-4">
              <p className="text-sm text-blue-800 mb-2">
                Votre panier précédent (sauvegarde locale) contenait{" "}
                {backupItems.length} article{backupItems.length > 1 ? "s" : ""}.
                Vous pouvez le restaurer.
              </p>
              <Button
                variant="blue"
                size="sm"
                disabled={isRestoring}
                onClick={handleRestoreCart}
              >
                {isRestoring ? "Restauration..." : "Restaurer mon panier"}
              </Button>
            </div>
          )}
          <div className="text-center py-12">
            <div className="text-6xl mb-4">&#9888;</div>
            <h2 className="text-xl font-semibold mb-2">Erreur de chargement</h2>
            <p className="text-slate-600 mb-6">
              {error || "Une erreur est survenue"}
            </p>
            <div className="flex items-center justify-center gap-3">
              {/* Erreur souvent transitoire (blip backend) : retenter recharge
                  le loader sans perdre la page. */}
              <Button
                className="px-6 py-3 rounded-lg"
                variant="blue"
                onClick={() => revalidator.revalidate()}
                disabled={!ready || isRetrying}
              >
                {isRetrying ? "Nouvelle tentative…" : "Réessayer"}
              </Button>
              <Button
                className="px-6 py-3 rounded-lg"
                variant="outline"
                asChild
              >
                <Link to="/">Retour à l'accueil</Link>
              </Button>
            </div>
          </div>
        </Container>
      </div>
    );
  }

  if (!cart.items || cart.items.length === 0) {
    return (
      <div className="min-h-[100dvh] bg-slate-50 py-8">
        <Container>
          {backupItems && backupItems.length > 0 && (
            <div className="mb-6 rounded-xl border border-blue-200 bg-blue-50 p-4">
              <p className="text-sm text-blue-800 mb-2">
                Votre panier precedent contenait {backupItems.length} article
                {backupItems.length > 1 ? "s" : ""}. Voulez-vous le restaurer ?
              </p>
              <div className="flex gap-3">
                <Button
                  variant="blue"
                  size="sm"
                  disabled={isRestoring}
                  onClick={handleRestoreCart}
                >
                  {isRestoring ? "Restauration..." : "Restaurer mon panier"}
                </Button>
                <Button
                  variant="outline"
                  size="sm"
                  onClick={() => {
                    clearCartLocalStorage();
                    setBackupItems(null);
                  }}
                >
                  Non merci
                </Button>
              </div>
            </div>
          )}
          <EmptyCart vehicle={vehicle as VehicleCookie | null} />
        </Container>
      </div>
    );
  }

  const isRefused = !!(cart.summary as CartSummaryType).delivery?.refusal;

  return (
    <div className="min-h-[100dvh] bg-gradient-to-b from-slate-50 to-slate-100 py-4 sm:py-6">
      <Container>
        <CheckoutStepper current="cart" />

        <div className="flex flex-col sm:flex-row sm:justify-between sm:items-center gap-4 mb-6">
          <div className="flex items-center gap-3">
            <div className="bg-cta p-3 rounded-xl">
              <ShoppingBag className="h-6 w-6 text-white" />
            </div>
            <div>
              <h1 className="text-xl sm:text-2xl font-bold text-slate-900">
                Mon panier
              </h1>
              <p role="status" className="text-slate-600">
                {!ready ? (
                  "Chargement du panier…"
                ) : isAnyMutating ? (
                  "Mise à jour du panier…"
                ) : (
                  <>
                    {cart.items.length} référence
                    {cart.items.length > 1 ? "s" : ""} ·{" "}
                    {cart.summary.total_items} unité
                    {cart.summary.total_items > 1 ? "s" : ""}{" "}
                    {cart.summary.total_items > 1
                      ? "prêtes à être commandées"
                      : "prête à être commandée"}
                  </>
                )}
              </p>
            </div>
          </div>
        </div>

        <div className="grid grid-cols-1 gap-8 lg:grid-cols-[minmax(0,1fr)_360px]">
          <div className="space-y-4">
            <div className={isAnyMutating ? "invisible" : undefined}>
              <FreeShippingProgress
                subtotal={cart.summary.subtotal}
                zoneThreshold={
                  (cart.summary as CartSummaryType).delivery?.free_from_subtotal
                }
              />
            </div>

            {cart.items.map((item) => (
              <CartItemRow
                key={item.id}
                item={item as CartItemType}
                draft={drafts[item.id]}
                onDraftChange={onDraftChange}
                locked={!ready || isClearPending}
              />
            ))}

            <div className="flex flex-col sm:flex-row sm:flex-wrap sm:items-center sm:justify-between gap-4 mt-6 pt-4 border-t border-slate-200">
              <div className="flex min-w-0 flex-col sm:flex-row sm:flex-wrap gap-2">
                <Button variant="outline" asChild className="gap-2">
                  <Link to="/">
                    <ChevronLeft className="h-4 w-4" />
                    Continuer mes achats
                  </Link>
                </Button>
                {vehicle && (
                  <Button
                    variant="ghost"
                    asChild
                    className="h-auto min-h-11 whitespace-normal gap-2 text-center text-slate-500"
                  >
                    <Link
                      to={
                        getVehicleBreadcrumbData(vehicle as VehicleCookie).href
                      }
                    >
                      <Car className="h-4 w-4" />
                      <span>
                        Autres pièces pour{" "}
                        {formatVehicleName(vehicle as VehicleCookie)}
                      </span>
                    </Link>
                  </Button>
                )}
              </div>

              {!showClearConfirm ? (
                <button
                  type="button"
                  onClick={() => setShowClearConfirm(true)}
                  disabled={!ready || isAnyMutating}
                  className="inline-flex items-center gap-1.5 min-h-[44px] text-slate-500 hover:text-red-600 text-sm transition-colors disabled:opacity-50"
                >
                  <Trash2 className="h-4 w-4" />
                  <span className="underline-offset-2 hover:underline">
                    Vider le panier
                  </span>
                </button>
              ) : (
                <div className="flex flex-wrap items-center gap-3 bg-red-50 border border-red-200 rounded-lg px-4 py-2">
                  <span className="text-sm text-red-700">
                    Supprimer {cart.summary.total_items} article
                    {cart.summary.total_items > 1 ? "s" : ""} ?
                  </span>
                  <button
                    onClick={() => setShowClearConfirm(false)}
                    disabled={isAnyMutating}
                    className="px-3 py-2 min-h-[44px] text-sm bg-white border border-slate-300 hover:bg-slate-50 rounded transition-colors"
                  >
                    Annuler
                  </button>
                  <button
                    onClick={handleClearCart}
                    disabled={isAnyMutating}
                    className="px-3 py-2 min-h-[44px] text-sm bg-red-500 hover:bg-red-600 text-white rounded transition-colors disabled:opacity-50"
                  >
                    {isClearPending ? "Vidage..." : "Confirmer"}
                  </button>
                </div>
              )}
            </div>

            <CartCrossSell
              gammes={crossSellGammes as CrossSellGamme[]}
              vehicle={vehicle as VehicleCookie | null}
            />
          </div>

          <div>
            <div className="lg:sticky lg:top-24">
              <CartSummaryBlock
                summary={cart.summary as CartSummaryType}
                isUpdating={isAnyMutating}
              />
            </div>
          </div>
        </div>

        {/* Livraison refusée : la barre du bas a une ligne de plus. */}
        <MobileBottomBarSpacer className={isRefused ? "mb-14" : undefined} />
      </Container>

      <MobileBottomBar>
        {isRefused ? (
          <div className="flex-1 space-y-1">
            {/* Le lien à gauche : la bulle de discussion couvre le coin droit. */}
            <div className="flex items-center gap-4 text-sm">
              <Link
                to="/checkout"
                className="flex min-h-11 items-center font-bold text-red-700 underline underline-offset-2"
              >
                Changer d'adresse
              </Link>
              <span className={isAnyMutating ? "invisible" : undefined}>
                Sous-total{" "}
                <strong>
                  {formatPrice(
                    cart.summary.total_price || cart.summary.subtotal,
                  )}
                </strong>
              </span>
            </div>
            <CheckoutLink
              refused
              disabled={isAnyMutating}
              className="w-full py-3 px-4 rounded-xl flex items-center justify-center font-bold touch-target"
            >
              Livraison indisponible
            </CheckoutLink>
          </div>
        ) : (
          <CheckoutLink
            disabled={isAnyMutating}
            className="flex-1 py-3 px-4 bg-cta hover:bg-cta-hover rounded-xl flex items-center justify-center gap-2 touch-target"
          >
            <span className="text-black font-bold">
              {cart.summary.total_items} article
              {cart.summary.total_items > 1 ? "s" : ""} &middot;{" "}
              {formatPrice(cart.summary.total_price || cart.summary.subtotal)}
            </span>
            <ArrowRight className="h-5 w-5 text-black" />
          </CheckoutLink>
        )}
      </MobileBottomBar>

      {/* Mini footer transactionnel (le mega footer est masqué via hideGlobalFooter) */}
      <div className="border-t border-slate-100 bg-slate-50/50 py-3 text-center text-[11px] text-slate-400">
        <Container>
          <div className="flex flex-wrap items-center justify-center gap-x-3 gap-y-1">
            <Link
              to="/legal/cgv"
              className="hover:text-slate-700 hover:underline"
            >
              CGV
            </Link>
            <span>&middot;</span>
            <Link
              to="/legal/privacy"
              className="hover:text-slate-700 hover:underline"
            >
              Confidentialité
            </Link>
            <span>&middot;</span>
            <Link
              to="/mentions-legales"
              className="hover:text-slate-700 hover:underline"
            >
              Mentions légales
            </Link>
            <span>&middot;</span>
            <Link
              to="/contact"
              className="hover:text-slate-700 hover:underline"
            >
              Contact
            </Link>
          </div>
        </Container>
      </div>
    </div>
  );
}

export function ErrorBoundary() {
  const error = useRouteError();

  if (isRouteErrorResponse(error)) {
    return <ErrorGeneric status={error.status} message={error.data?.message} />;
  }

  return <ErrorGeneric />;
}
