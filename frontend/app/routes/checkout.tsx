/**
 * CHECKOUT PAGE — One-page accordion (Livraison + Paiement)
 * Fusionne l'ancien checkout.tsx + checkout-payment.tsx
 * Flow: /cart → /checkout → Paybox (2 etapes au lieu de 4)
 */

import { useCallback, useEffect, useRef, useState } from "react";
import {
  redirect,
  type ActionFunctionArgs,
  type LoaderFunctionArgs,
  type MetaFunction,
  data,
  Form,
  useLoaderData,
  useNavigation,
  useActionData,
  useSubmit,
  Link,
  useRouteError,
  isRouteErrorResponse,
} from "react-router";
import { toast } from "sonner";

import { GoogleSignInButton } from "~/components/auth/GoogleSignInButton";
import { CartVehicleBanner } from "~/components/cart/CartVehicleBanner";
import {
  CheckoutLivraisonSection,
  type CheckoutLivraisonHandle,
  type ShippingAddress,
} from "~/components/checkout/CheckoutLivraisonSection";
import { CheckoutOrderSummary } from "~/components/checkout/CheckoutOrderSummary";
import { CheckoutPaiementSection } from "~/components/checkout/CheckoutPaiementSection";
import { CheckoutStepper } from "~/components/checkout/CheckoutStepper";
import { ErrorGeneric } from "~/components/errors/ErrorGeneric";
import {
  MobileBottomBar,
  MobileBottomBarSpacer,
} from "~/components/layout/MobileBottomBar";
import {
  Accordion,
  AccordionItem,
  AccordionTrigger,
  AccordionContent,
} from "~/components/ui/accordion";
import { Button } from "~/components/ui/button";
import { PublicBreadcrumb } from "~/components/ui/PublicBreadcrumb";
import { Spinner } from "~/components/ui/spinner";
import { useDeliveryShipping } from "~/hooks/useDeliveryShipping";
import { useHydrated } from "~/hooks/useHydrated";
import { useReturnPolicy } from "~/hooks/useRootData";
import {
  type CartItem as CartItemType,
  type CartSummary as CartSummaryType,
} from "~/schemas/cart.schemas";
import {
  isUsableZipCode,
  restoreLeadingZero,
  toCountryChoice,
  type CheckoutActionError,
  type CheckoutFieldErrors,
  type CheckoutUserProfile,
  parseCheckoutFormData,
  validateCheckoutClient,
} from "~/schemas/checkout.schemas";
import {
  buildOrderLines,
  buildPayboxRedirectUrl,
  createCheckoutOrder,
} from "~/services/order.server";
import { getUserProfile } from "~/services/profile.server";
import { type PaymentMethod } from "~/types/payment";
import { trackBeginCheckout, trackAddPaymentInfo } from "~/utils/analytics";
import { serverObservabilityContext } from "~/utils/load-context";
import { logger } from "~/utils/logger";
import { reportLoaderError } from "~/utils/observability.server";
import { PageRole, createPageRoleMeta } from "~/utils/page-role.types";
import { returnWindowLabel } from "~/utils/return-policy-wording";
import { safeLocalStorage } from "~/utils/safe-storage";
import { scrollBehavior } from "~/utils/scroll-behavior";
import {
  formatVehicleName,
  getVehicleFromCookie,
  type VehicleCookie,
} from "~/utils/vehicle-cookie";
import { getOptionalUser } from "../auth/unified.server";
import {
  cartPageHeaders,
  getCart,
  resolveCartVehicle,
} from "../services/cart.server";
import { getAvailablePaymentMethods } from "../services/payment.server";

export const headers = cartPageHeaders;

const SHIPPING_ERROR_MESSAGE =
  "Les frais de port n'ont pas pu être calculés pour cette adresse. Réessayez avant de payer.";

export const handle = {
  hideGlobalFooter: true,
  pageRole: createPageRoleMeta(PageRole.RX_CHECKOUT, {
    clusterId: "checkout",
    canonicalEntity: "finalisation",
    funnelStage: "decision",
    conversionGoal: "purchase",
  }),
};

export const meta: MetaFunction = () => [
  { title: "Finalisation de commande | AutoMecanik" },
  { name: "robots", content: "noindex, nofollow" },
  {
    tagName: "link",
    rel: "canonical",
    href: "https://www.automecanik.com/checkout",
  },
];

// -- Loader ------------------------------------------------------------------

export const loader = async ({ request, context }: LoaderFunctionArgs) => {
  const user = await getOptionalUser({ context });
  const userId = user?.id || null;
  const vehicle = await getVehicleFromCookie(request.headers.get("Cookie"));

  logger.log("[Checkout] Loader - User:", userId || "guest");

  try {
    const cart = await getCart(request, context);

    if (!cart || !cart.items) {
      return {
        cart: null,
        error: "Erreur de structure du panier. Veuillez recharger.",
      };
    }

    const itemsCount = Array.isArray(cart.items) ? cart.items.length : 0;
    const totalItems = cart?.summary?.total_items || 0;

    if (itemsCount === 0 && totalItems === 0) {
      return redirect("/cart");
    }

    // Profil utilisateur (adresse pre-remplie)
    const userProfile: CheckoutUserProfile | null = user
      ? await getUserProfile(request)
      : null;

    // Payment methods (merged from checkout-payment)
    const paymentMethods = await getAvailablePaymentMethods();

    const googleClientId = process.env.VITE_GOOGLE_CLIENT_ID || "";

    return {
      cart,
      user,
      userProfile,
      paymentMethods,
      vehicle: resolveCartVehicle(cart, vehicle).vehicle,
      googleClientId,
    };
  } catch (error) {
    logger.error("[Checkout] Erreur chargement:", error);
    reportLoaderError(
      context.get(serverObservabilityContext) ?? undefined,
      "checkout_cart_load_failed",
      error,
      { method: request.method, pathname: new URL(request.url).pathname },
    );
    return {
      cart: null,
      error: "Erreur lors du chargement du panier. Veuillez réessayer.",
    };
  }
};

// -- Action ------------------------------------------------------------------

export async function action({ request, context }: ActionFunctionArgs) {
  logger.log("[Checkout] Action Start");

  try {
    // 1. Parse + validate with Zod (single schema, structured errors)
    const formData = await request.formData();
    const parsed = parseCheckoutFormData(formData);

    if (!parsed.success) {
      const labelMap: Record<string, string> = {
        civility: "Civilité",
        firstName: "Prénom",
        lastName: "Nom",
        address: "Adresse",
        zipCode: "Code postal",
        city: "Ville",
        country: "Pays",
        phone: "Téléphone",
        guestEmail: "Email",
        paymentMethod: "Méthode de paiement",
        acceptTerms: "Conditions générales",
      };
      const errors = parsed.fieldErrors ?? {};
      const details = Object.entries(errors)
        .map(([k, msgs]) => `${labelMap[k] || k} : ${(msgs as string[])[0]}`)
        .join(" | ");
      logger.warn("[Checkout] Validation failed:", details);
      return data(
        {
          ok: false,
          error: details || "Veuillez corriger les informations du formulaire.",
          code: "VALIDATION_ERROR",
          fieldErrors: parsed.fieldErrors,
        } satisfies CheckoutActionError,
        { status: 400 },
      );
    }

    const {
      guestEmail,
      firstName,
      lastName,
      address,
      zipCode,
      city,
      civility,
      country,
      phone,
      paymentMethod,
    } = parsed.data;

    const isGuest = !!guestEmail;

    // 2. Client connecte sans adresse complete → completer avec le profil
    let finalFirstName = firstName;
    let finalLastName = lastName;
    let finalAddress = address;
    let finalZipCode = zipCode;
    let finalCity = city;

    if (!isGuest && !address) {
      const profile = await getUserProfile(request);
      if (profile) {
        finalFirstName = finalFirstName || profile.firstName;
        finalLastName = finalLastName || profile.lastName;
        finalAddress = profile.address;
        finalZipCode = finalZipCode || profile.zipCode;
        finalCity = finalCity || profile.city;
      }
    }

    // 3. Recuperer le panier via service
    const cartData = await getCart(request);

    if (!cartData.items || cartData.items.length === 0) {
      return data(
        {
          ok: false,
          error: "Votre panier est vide.",
          code: "EMPTY_CART",
        } satisfies CheckoutActionError,
        { status: 400 },
      );
    }

    // 4. Transformer les items en lignes de commande
    const orderLines = buildOrderLines(cartData.items);

    // 5. Creer la commande via service
    const addressData = {
      civility,
      firstName: finalFirstName,
      lastName: finalLastName,
      address: finalAddress,
      phone: phone || "",
      zipCode: finalZipCode,
      city: finalCity,
      country,
    };

    const idempotencyKey = formData.get("idempotencyKey") as string | null;
    const gaClientId = formData.get("gaClientId") as string | null;

    const orderResult = await createCheckoutOrder(request, {
      customerId: cartData.metadata?.user_id || undefined,
      guestEmail: isGuest ? guestEmail : undefined,
      orderLines,
      billingAddress: addressData,
      shippingAddress: addressData,
      customerNote: "",
      shippingMethod: "standard",
      paymentMethod,
      idempotencyKey: idempotencyKey || undefined,
      gaClientId: gaClientId || undefined,
    });

    logger.log("[Checkout] Order result:", {
      success: orderResult.success,
      orderId: orderResult.success ? orderResult.orderId : undefined,
      error: !orderResult.success ? orderResult.error : undefined,
      status: !orderResult.success ? orderResult.status : undefined,
    });

    if (!orderResult.success) {
      // Handle redirect (auth required, or orderId fallback)
      if (orderResult.redirect) {
        return redirect(orderResult.redirect);
      }
      // Handle email conflict
      if (orderResult.emailConflict) {
        return data(
          {
            ok: false,
            error: orderResult.error,
            code: "EMAIL_CONFLICT",
            emailConflict: true,
            conflictEmail: orderResult.conflictEmail,
          } satisfies CheckoutActionError,
          { status: orderResult.status },
        );
      }
      return data(
        {
          ok: false,
          error: orderResult.error,
          code: "ORDER_CREATION_FAILED",
        } satisfies CheckoutActionError,
        { status: orderResult.status },
      );
    }

    const { orderId } = orderResult;

    // 6. Details Paybox lus depuis la reponse du POST de creation — PAS de
    // GET /api/orders/:id ici : un invite n'a pas de session authentifiee
    // (INC tunnel paiement 2026-05→07 : ce GET repondait 404 et bloquait le
    // client avant Paybox).
    if (orderResult.isPaid) {
      return redirect(`/account/orders/${orderId}`);
    }

    if (orderResult.totalTTC <= 0) {
      logger.error(
        "[Checkout] Montant invalide dans la reponse de creation:",
        orderId,
      );
      return data(
        {
          ok: false,
          error: "Montant de commande invalide.",
          code: "ORDER_CREATION_FAILED",
        } satisfies CheckoutActionError,
        { status: 400 },
      );
    }

    const customerEmail = orderResult.customerEmail || guestEmail || "";
    if (!customerEmail) {
      return data(
        {
          ok: false,
          error: "Email client manquant sur la commande.",
          code: "ORDER_CREATION_FAILED",
        } satisfies CheckoutActionError,
        { status: 400 },
      );
    }

    logger.log("[Checkout] Order created, building Paybox redirect:", {
      orderId,
      totalTTC: orderResult.totalTTC,
    });

    // 7. Build Paybox redirect URL
    const redirectUrl = buildPayboxRedirectUrl(
      orderId,
      orderResult.totalTTC,
      customerEmail,
    );

    const resumeToken = orderResult.success
      ? orderResult.resumeToken
      : undefined;
    return { ok: true, redirectUrl, orderId, resumeToken };
  } catch (error) {
    logger.error("[Checkout] Action error:", error);
    return data(
      {
        ok: false,
        error: error instanceof Error ? error.message : "Erreur inconnue",
        code: "UNKNOWN_ERROR",
      } satisfies CheckoutActionError,
      { status: 500 },
    );
  }
}

// -- Component ---------------------------------------------------------------

function formatPrice(price: number): string {
  return new Intl.NumberFormat("fr-FR", {
    style: "currency",
    currency: "EUR",
  }).format(price);
}

/** Clé où l'ancien tunnel gardait la saisie de l'invité : effacée à l'ouverture. */
const LEGACY_CHECKOUT_KEY = "automecanik_checkout";

export default function CheckoutPage() {
  const ready = useHydrated();
  const data = useLoaderData<typeof loader>();
  const returnPolicy = useReturnPolicy();
  const { cart, user, userProfile, paymentMethods, vehicle, googleClientId } =
    data as {
      cart: { items: CartItemType[]; summary: CartSummaryType } | null;
      user?: {
        id: string;
        email: string;
        firstName?: string;
        lastName?: string;
      };
      userProfile?: CheckoutUserProfile;
      paymentMethods?: PaymentMethod[];
      vehicle?: VehicleCookie | null;
      googleClientId?: string;
    };
  const loaderError = "error" in data ? (data as any).error : undefined;
  const actionData = useActionData<typeof action>();
  const navigation = useNavigation();
  const isSubmitting = navigation.state === "submitting";
  const submit = useSubmit();

  // Refs for smooth scroll (point 2)
  const paiementRef = useRef<HTMLDivElement>(null);
  const paiementTriggerRef = useRef<HTMLButtonElement>(null);
  const livraisonRef = useRef<CheckoutLivraisonHandle>(null);
  const barButtonRef = useRef<HTMLButtonElement>(null);
  // Double-submit guard — ref synchrone (pas de délai React state)
  const submitGuardRef = useRef(false);
  const [isRedirecting, setIsRedirecting] = useState(false);
  const isLocked = isSubmitting || isRedirecting || submitGuardRef.current;
  // Idempotency key — genere une fois au render, envoye avec le form pour eviter les commandes dupliquees
  const [idempotencyKey] = useState(
    () => `ik-${Date.now()}-${Math.random().toString(36).slice(2, 8)}`,
  );

  // Auto-detect if connected user has complete address → skip livraison
  const hasCompleteAddress = !!(
    userProfile &&
    userProfile.firstName?.trim() &&
    userProfile.lastName?.trim() &&
    userProfile.address?.trim() &&
    userProfile.zipCode?.trim() &&
    userProfile.city?.trim() &&
    userProfile.country?.trim() &&
    // « 6000 » pour Nice : le client voit « 06000 » et le confirme avant de payer.
    isUsableZipCode(userProfile.zipCode, userProfile.country)
  );
  const shouldAutoSkip = !!user && hasCompleteAddress;

  // Accordion state — start on paiement if auto-skip (point 1)
  const [activeSection, setActiveSection] = useState<string>(
    shouldAutoSkip ? "paiement" : "livraison",
  );
  const [addressValidated, setAddressValidated] = useState(shouldAutoSkip);

  // Saisie de l'invité : en mémoire tant que la page est ouverte, jamais stockée.
  const [guestEmail, setGuestEmail] = useState("");

  const [shippingAddress, setShippingAddress] = useState<ShippingAddress>({
    civility: "M.",
    firstName: userProfile?.firstName || user?.firstName || "",
    lastName: userProfile?.lastName || user?.lastName || "",
    address: userProfile?.address || "",
    zipCode: userProfile?.zipCode
      ? restoreLeadingZero(userProfile.zipCode, userProfile.country)
      : "",
    city: userProfile?.city || "",
    phone: userProfile?.phone || "",
    country: toCountryChoice(userProfile?.country),
  });

  // Code complété par le site (« 1000 » → « 01000 »), à confirmer par le client :
  // une fiche belge enregistrée en France donnerait le port d'une autre commune.
  const [proposedZipCode, setProposedZipCode] = useState(
    shippingAddress.zipCode !== userProfile?.zipCode && userProfile?.zipCode
      ? shippingAddress.zipCode
      : null,
  );
  const deliveryShipping = useDeliveryShipping(
    shippingAddress,
    cart?.summary.delivery,
    shippingAddress.zipCode === proposedZipCode,
  );
  const isAddressUnconfirmed = deliveryShipping.status === "unconfirmed";
  // Refus répondu pour l'adresse à l'écran, ou refus du panier tant que le serveur
  // n'a pas répondu pour elle : l'étape de livraison reste ouverte, sans paiement.
  const isDeliveryRefused =
    !!deliveryShipping.refusal ||
    (!isAddressUnconfirmed &&
      deliveryShipping.status !== "ready" &&
      !!cart?.summary.delivery?.refusal);
  const isAddressAccepted = addressValidated && !isDeliveryRefused;
  const openSection = isDeliveryRefused ? "livraison" : activeSection;

  const handleShippingAddressChange = (updated: ShippingAddress) => {
    // Adresse refusée puis corrigée : le client la valide avant le paiement.
    if (isDeliveryRefused) {
      setAddressValidated(false);
      setActiveSection("livraison");
    }
    // Un code tapé par le client est le sien, même identique au code proposé.
    if (updated.zipCode !== shippingAddress.zipCode) setProposedZipCode(null);
    setShippingAddress(updated);
  };

  // Payment
  const [acceptedTerms, setAcceptedTerms] = useState(false);
  const [clientErrors, setClientErrors] = useState<CheckoutFieldErrors | null>(
    null,
  );
  const [selectedPaymentMethod, setSelectedPaymentMethod] = useState<string>(
    paymentMethods?.find((m) => m.isDefault)?.id ||
      paymentMethods?.[0]?.id ||
      "cyberplus",
  );

  useEffect(() => {
    safeLocalStorage.removeItem(LEGACY_CHECKOUT_KEY);
  }, []);

  // Redirect state: idle → processing → slow → retry
  const [redirectPhase, setRedirectPhase] = useState<
    "idle" | "processing" | "slow" | "retry"
  >("idle");

  // Redirect to Paybox when action returns ok + redirectUrl
  useEffect(() => {
    if (
      actionData &&
      "ok" in actionData &&
      actionData.ok === true &&
      "redirectUrl" in actionData
    ) {
      setIsRedirecting(true);
      setRedirectPhase("processing");

      // Store pending order for resume capability
      const orderId = (actionData as Record<string, unknown>).orderId as string;
      const resumeToken = (actionData as Record<string, unknown>)
        .resumeToken as string;
      if (orderId) {
        try {
          sessionStorage.setItem(
            "pendingOrder",
            JSON.stringify({
              orderId,
              resumeToken,
              createdAt: Date.now(),
            }),
          );
        } catch {
          /* sessionStorage may be unavailable */
        }
      }

      // Progressive timeout states
      const slowTimer = setTimeout(() => setRedirectPhase("slow"), 8000);
      const retryTimer = setTimeout(() => setRedirectPhase("retry"), 20000);

      window.location.href = actionData.redirectUrl as string;

      return () => {
        clearTimeout(slowTimer);
        clearTimeout(retryTimer);
      };
    }
    if (
      actionData &&
      "ok" in actionData &&
      actionData.ok === false &&
      "error" in actionData
    ) {
      setIsRedirecting(false);
      setRedirectPhase("idle");
      submitGuardRef.current = false;
      // EMAIL_CONFLICT: switch to livraison for inline login (no toast needed)
      if ("code" in actionData && actionData.code === "EMAIL_CONFLICT") {
        setActiveSection("livraison");
        setAddressValidated(false);
      } else {
        toast.error(actionData.error as string);
      }
    }
  }, [actionData]);

  // On mount: check for pending order in sessionStorage
  useEffect(() => {
    try {
      const pending = sessionStorage.getItem("pendingOrder");
      if (pending) {
        const { orderId, resumeToken, createdAt } = JSON.parse(pending);
        const ageMs = Date.now() - createdAt;
        if (ageMs < 2 * 60 * 60 * 1000 && orderId) {
          // < 2h: show pending order banner
          setPendingOrderInfo({ orderId, resumeToken });
        } else {
          sessionStorage.removeItem("pendingOrder");
        }
      }
    } catch {
      /* ignore */
    }
  }, []);
  const [pendingOrderInfo, setPendingOrderInfo] = useState<{
    orderId: string;
    resumeToken?: string;
  } | null>(null);

  // GA4: track begin checkout
  useEffect(() => {
    if (cart?.items?.length) {
      trackBeginCheckout(cart.items, cart.summary?.total_price || 0);
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // (point 4) Handle orderId in query param (backward compat from old checkout-payment)
  useEffect(() => {
    const params = new URLSearchParams(window.location.search);
    const orderId = params.get("orderId");
    if (orderId) {
      // Old flow had orderId — the order already exists, user is returning
      // Clean the URL without reload
      window.history.replaceState({}, "", "/checkout");
    }
  }, []);

  // Accordion guard
  const handleAccordionChange = (value: string) => {
    if (value === "paiement" && !isAddressAccepted) return;
    setActiveSection(value);
  };

  // (point 2) Smooth scroll to paiement section
  const scrollToPaiement = useCallback(() => {
    setTimeout(() => {
      paiementRef.current?.scrollIntoView({
        behavior: scrollBehavior(),
        block: "start",
      });
      // Le bouton pressé a disparu ou reste en bas : le clavier repart du titre.
      paiementTriggerRef.current?.focus({ preventScroll: true });
    }, 350); // Wait for accordion animation
  }, []);

  // Livraison validated → open paiement + scroll (points 1, 2)
  // Note: trackAddPaymentInfo is called in a separate effect below (after total is computed)
  const handleLivraisonValidated = useCallback(() => {
    setProposedZipCode(null);
    setAddressValidated(true);
    setActiveSection("paiement");
    scrollToPaiement();
  }, [scrollToPaiement]);

  // Scroll to first field in error
  const scrollToFirstError = useCallback(
    (errors: CheckoutFieldErrors) => {
      const livFields = [
        "guestEmail",
        "firstName",
        "lastName",
        "address",
        "zipCode",
        "city",
        "phone",
      ];
      const firstField = [...livFields, "paymentMethod", "acceptTerms"].find(
        (f) => errors[f as keyof CheckoutFieldErrors],
      );
      if (!firstField) return;
      // If error is in livraison and we're on paiement, switch accordion
      if (livFields.includes(firstField) && activeSection !== "livraison") {
        setActiveSection("livraison");
      }
      setTimeout(() => {
        const el = document.querySelector(`[name="${firstField}"]`);
        el?.scrollIntoView({ behavior: scrollBehavior(), block: "center" });
        (el as HTMLInputElement)?.focus();
      }, 350);
    },
    [activeSection],
  );

  // Form submit — client-side Zod validation before server submit
  const handleCheckoutSubmit = (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    if (isLocked || submitGuardRef.current) return;
    // Adresse non servie : le motif d'abord, les autres champs n'y changent rien.
    if (deliveryShipping.refusal) {
      toast.error(deliveryShipping.refusal);
      return;
    }
    // Livraison ouverte et barre du bas affichée (téléphone) : les champs du paiement
    // ne sont pas à l'écran, une erreur y serait invisible. La barre fait avancer
    // l'étape. Masquée sur ordinateur, elle ne change rien à la touche Entrée.
    if (
      openSection === "livraison" &&
      barButtonRef.current?.getClientRects().length
    ) {
      if (!isAddressUnconfirmed) livraisonRef.current?.advance();
      return;
    }
    submitGuardRef.current = true;

    // Client-side validation (same Zod schema as server)
    const data = {
      guestEmail: guestEmail || "",
      civility: shippingAddress.civility,
      firstName: shippingAddress.firstName,
      lastName: shippingAddress.lastName,
      address: shippingAddress.address,
      zipCode: shippingAddress.zipCode,
      city: shippingAddress.city,
      country: shippingAddress.country,
      phone: shippingAddress.phone || "",
      paymentMethod: selectedPaymentMethod,
      acceptTerms: acceptedTerms ? "on" : "",
    };

    const errors = validateCheckoutClient(data);
    if (errors) {
      setClientErrors(errors);
      scrollToFirstError(errors);
      submitGuardRef.current = false;
      return;
    }

    // Jamais de paiement d'un port qui n'a pas été affiché pour cette adresse.
    if (deliveryShipping.status !== "ready") {
      toast.error(
        deliveryShipping.status === "error"
          ? SHIPPING_ERROR_MESSAGE
          : "Calcul des frais de port en cours, veuillez patienter un instant.",
      );
      submitGuardRef.current = false;
      return;
    }

    setClientErrors(null);
    const fd = new FormData();
    if (guestEmail) fd.set("guestEmail", guestEmail);
    fd.set("firstName", shippingAddress.firstName);
    fd.set("lastName", shippingAddress.lastName);
    fd.set("address", shippingAddress.address);
    fd.set("zipCode", shippingAddress.zipCode);
    fd.set("city", shippingAddress.city);
    fd.set("civility", shippingAddress.civility);
    fd.set("country", shippingAddress.country);
    fd.set("paymentMethod", selectedPaymentMethod);
    fd.set("phone", shippingAddress.phone);
    fd.set("acceptTerms", "on");
    fd.set("idempotencyKey", idempotencyKey);
    // GA4 client_id pour Measurement Protocol purchase côté serveur
    try {
      const gaCookie = document.cookie
        .split("; ")
        .find((c) => c.startsWith("_ga="));
      if (gaCookie) fd.set("gaClientId", gaCookie.split("=")[1]);
    } catch {
      /* ignore */
    }
    submit(fd, { method: "post" });
  };

  // Error states — read from typed action response
  const actionError =
    actionData && "ok" in actionData && actionData.ok === false
      ? (actionData as CheckoutActionError)
      : undefined;
  const error = loaderError || actionError?.error;

  // Field-level errors: client-side first, server fallback
  const fieldErrors: CheckoutFieldErrors | undefined =
    clientErrors ?? actionError?.fieldErrors ?? undefined;

  const vehicleLabel = vehicle ? formatVehicleName(vehicle) : null;
  const total = cart
    ? (cart.summary.total_price ??
      cart.summary.subtotal +
        (cart.summary.tax_amount || 0) +
        (cart.summary.shipping_cost || 0) +
        (cart.summary.consigne_total || 0) -
        (cart.summary.discount_amount || 0))
    : 0;

  const canSubmitOrder =
    isAddressAccepted &&
    deliveryShipping.status === "ready" &&
    acceptedTerms &&
    (cart?.items?.length ?? 0) > 0 &&
    total > 0 &&
    !isLocked &&
    !!selectedPaymentMethod;

  useEffect(() => {
    if (error && actionError?.code !== "EMAIL_CONFLICT") {
      toast.error(error as string, { duration: 5000 });
    }
  }, [error, actionError?.code]);

  // Track payment info when paiement section opens
  useEffect(() => {
    if (addressValidated && deliveryShipping.status === "ready" && total > 0) {
      trackAddPaymentInfo(total, "card");
    }
  }, [addressValidated, deliveryShipping.status, total]);

  // Empty cart state
  if (!cart || loaderError) {
    return (
      <div className="min-h-screen bg-gray-50 py-8">
        <div className="mx-auto max-w-2xl px-4 text-center">
          <div className="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded-xl">
            <p>{loaderError || "Erreur lors du chargement"}</p>
          </div>
          <div className="mt-6 flex flex-col sm:flex-row items-center justify-center gap-3">
            {/* Navigation document : voir CartSidebarSimple. */}
            <Link
              to="/cart"
              reloadDocument
              className="text-cta hover:underline text-sm"
            >
              &larr; Retour au panier
            </Link>
            <Link
              to="/#catalogue"
              className="inline-flex items-center gap-2 px-5 py-3 bg-cta hover:bg-cta-hover text-black font-semibold rounded-xl transition-colors"
            >
              Trouver des pièces
            </Link>
          </div>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-blue-50/30 to-slate-50">
      {/* Banner: commande en attente de paiement */}
      {pendingOrderInfo && !isRedirecting && (
        <div className="mx-auto max-w-6xl px-page pt-4">
          <div className="bg-amber-50 border border-amber-200 rounded-lg p-4 flex items-center justify-between">
            <div>
              <p className="text-sm font-medium text-amber-800">
                Commande en attente de paiement : {pendingOrderInfo.orderId}
              </p>
              <p className="text-xs text-amber-600 mt-1">
                Vous pouvez reprendre le paiement ou passer une nouvelle
                commande.
              </p>
            </div>
            <div className="flex gap-2">
              {pendingOrderInfo.resumeToken && (
                <a
                  href={`/checkout/resume?token=${pendingOrderInfo.resumeToken}`}
                  className="px-3 py-2 bg-amber-600 text-white text-sm rounded-lg hover:bg-amber-700 transition-colors"
                >
                  Reprendre le paiement
                </a>
              )}
              <button
                type="button"
                onClick={() => {
                  sessionStorage.removeItem("pendingOrder");
                  setPendingOrderInfo(null);
                }}
                className="px-3 py-2 bg-white text-amber-700 text-sm border border-amber-300 rounded-lg hover:bg-amber-50 transition-colors"
              >
                Nouvelle commande
              </button>
            </div>
          </div>
        </div>
      )}
      <Form
        method="post"
        id="checkout-form"
        onSubmit={handleCheckoutSubmit}
        className="mx-auto w-full max-w-6xl px-page py-8"
      >
        <input type="hidden" name="idempotencyKey" value={idempotencyKey} />
        {/* Header */}
        <div className="mb-8">
          <PublicBreadcrumb
            items={[
              { label: "Panier", href: "/cart", reloadDocument: true },
              { label: "Commande" },
            ]}
            className="hidden sm:block"
          />
          <CheckoutStepper
            current={isDeliveryRefused ? "shipping" : "checkout"}
            isBlocked={isDeliveryRefused}
          />

          <h1 className="text-2xl sm:text-3xl font-bold text-slate-900 tracking-tight">
            Finalisez votre commande
          </h1>
          {vehicle && (
            <p className="text-sm font-medium text-slate-700 mt-2 flex flex-wrap items-center gap-2">
              Commande pour votre{" "}
              <span className="font-semibold">{vehicleLabel}</span>
              <span className="inline-flex items-center gap-1 text-xs text-emerald-600 font-medium">
                <svg
                  className="h-3.5 w-3.5"
                  fill="none"
                  stroke="currentColor"
                  viewBox="0 0 24 24"
                >
                  <path
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    strokeWidth={2}
                    d="M5 13l4 4L19 7"
                  />
                </svg>
                Sélection par véhicule
              </span>
            </p>
          )}
          <p role="status" className="text-slate-600 mt-1">
            {ready
              ? "Complétez vos coordonnées pour accéder au paiement sécurisé."
              : "Chargement de la commande…"}
          </p>

          {/* Reassurance badges */}
          <div className="flex flex-wrap items-center gap-x-5 gap-y-2 text-xs text-slate-500 mt-3">
            <span className="flex items-center gap-1.5">
              <svg
                className="h-4 w-4 text-blue-600"
                fill="none"
                stroke="currentColor"
                viewBox="0 0 24 24"
              >
                <path
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  strokeWidth={2}
                  d="M13 16V6a1 1 0 00-1-1H4a1 1 0 00-1 1v10a1 1 0 001 1h1m8-1a1 1 0 01-1 1H9m4-1V8a1 1 0 011-1h2.586a1 1 0 01.707.293l3.414 3.414a1 1 0 01.293.707V16a1 1 0 01-1 1h-1m-6-1a1 1 0 001 1h1M5 17a2 2 0 104 0m-4 0a2 2 0 114 0m6 0a2 2 0 104 0m-4 0a2 2 0 114 0"
                />
              </svg>
              Expédié sous 24-48h
            </span>
            <span className="flex items-center gap-1.5">
              <svg
                className="h-4 w-4 text-green-600"
                fill="none"
                stroke="currentColor"
                viewBox="0 0 24 24"
              >
                <path
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  strokeWidth={2}
                  d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z"
                />
              </svg>
              Paiement sécurisé
            </span>
            {returnPolicy && (
              <span className="flex items-center gap-1.5">
                <svg
                  className="h-4 w-4 text-orange-500"
                  fill="none"
                  stroke="currentColor"
                  viewBox="0 0 24 24"
                >
                  <path
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    strokeWidth={2}
                    d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"
                  />
                </svg>
                {returnWindowLabel(returnPolicy)}
              </span>
            )}
            <span className="flex items-center gap-1.5">
              <svg
                className="h-4 w-4 text-slate-500"
                fill="none"
                stroke="currentColor"
                viewBox="0 0 24 24"
              >
                <path
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  strokeWidth={2}
                  d="M3 5a2 2 0 012-2h3.28a1 1 0 01.948.684l1.498 4.493a1 1 0 01-.502 1.21l-2.257 1.13a11.042 11.042 0 005.516 5.516l1.13-2.257a1 1 0 011.21-.502l4.493 1.498a1 1 0 01.684.949V19a2 2 0 01-2 2h-1C9.716 21 3 14.284 3 6V5z"
                />
              </svg>
              Support expert
            </span>
          </div>
        </div>

        {/* Error banner (EMAIL_CONFLICT handled inline in livraison section) */}
        {error && actionError?.code !== "EMAIL_CONFLICT" && (
          <div className="mb-6 rounded-xl border border-red-200 bg-red-50 p-4 shadow-sm">
            <div className="flex items-start gap-3">
              <svg
                className="h-5 w-5 shrink-0 text-red-600"
                fill="none"
                stroke="currentColor"
                viewBox="0 0 24 24"
              >
                <path
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  strokeWidth={2}
                  d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"
                />
              </svg>
              <p className="text-sm text-red-700">{error}</p>
            </div>
          </div>
        )}

        <fieldset
          disabled={!ready}
          aria-busy={!ready}
          className="m-0 min-w-0 border-0 p-0 grid grid-cols-1 lg:grid-cols-3 gap-8"
        >
          {/* Left column: Accordion */}
          <div className="lg:col-span-2">
            {/* Vehicle context banner */}
            <CartVehicleBanner vehicle={vehicle || null} />

            {deliveryShipping.status === "error" && (
              <div
                role="alert"
                className="mb-4 flex flex-col gap-3 rounded-xl border border-red-200 bg-red-50 p-4 text-sm text-red-700 sm:flex-row sm:items-center sm:justify-between"
              >
                <p>{SHIPPING_ERROR_MESSAGE}</p>
                <Button
                  type="button"
                  variant="outline"
                  onClick={deliveryShipping.retry}
                >
                  Réessayer
                </Button>
              </div>
            )}

            <Accordion
              type="single"
              value={openSection}
              onValueChange={handleAccordionChange}
              className="space-y-4"
            >
              {/* Section 1: Livraison */}
              <AccordionItem
                value="livraison"
                className="bg-white rounded-2xl shadow-sm border border-slate-200 overflow-hidden"
              >
                <AccordionTrigger className="px-6 py-5 hover:no-underline">
                  <div className="flex items-center gap-3">
                    <div
                      className={`flex items-center justify-center w-8 h-8 rounded-full text-sm font-bold transition-all duration-500 ${
                        isAddressAccepted
                          ? "bg-emerald-500 text-white scale-110"
                          : "bg-blue-600 text-white"
                      }`}
                    >
                      {isAddressAccepted ? (
                        <svg
                          className="w-4 h-4 animate-checkmark"
                          fill="none"
                          stroke="currentColor"
                          viewBox="0 0 24 24"
                        >
                          <path
                            strokeLinecap="round"
                            strokeLinejoin="round"
                            strokeWidth={2.5}
                            d="M5 13l4 4L19 7"
                          />
                        </svg>
                      ) : (
                        "1"
                      )}
                    </div>
                    <div className="text-left">
                      <h2 className="text-lg font-semibold text-slate-900">
                        Coordonnées et livraison
                      </h2>
                      {isAddressAccepted && openSection !== "livraison" ? (
                        <p className="text-sm text-slate-500 animate-fadeIn">
                          {shippingAddress.firstName} {shippingAddress.lastName}{" "}
                          &mdash; {shippingAddress.zipCode}{" "}
                          {shippingAddress.city}
                          <span className="ml-2 text-blue-600 text-xs font-medium">
                            Modifier
                          </span>
                        </p>
                      ) : user && openSection !== "livraison" ? (
                        <p className="text-xs mt-0.5">
                          {hasCompleteAddress ? (
                            <span className="text-emerald-600 flex items-center gap-1">
                              <svg
                                className="h-3 w-3"
                                fill="none"
                                stroke="currentColor"
                                viewBox="0 0 24 24"
                              >
                                <path
                                  strokeLinecap="round"
                                  strokeLinejoin="round"
                                  strokeWidth={2}
                                  d="M5 13l4 4L19 7"
                                />
                              </svg>
                              Adresse enregistrée
                            </span>
                          ) : (
                            <span className="text-amber-600 flex items-center gap-1">
                              <svg
                                className="h-3 w-3"
                                fill="none"
                                stroke="currentColor"
                                viewBox="0 0 24 24"
                              >
                                <path
                                  strokeLinecap="round"
                                  strokeLinejoin="round"
                                  strokeWidth={2}
                                  d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L4.082 16.5c-.77.833.192 2.5 1.732 2.5z"
                                />
                              </svg>
                              Coordonnées à compléter
                            </span>
                          )}
                        </p>
                      ) : null}
                    </div>
                  </div>
                </AccordionTrigger>
                <AccordionContent className="px-6 pb-6">
                  {/* Google Sign-In pour les guests */}
                  {!user && googleClientId && (
                    <div className="mb-6">
                      <p className="text-sm text-slate-600 mb-3 text-center">
                        Gagnez du temps en vous connectant
                      </p>
                      <GoogleSignInButton
                        clientId={googleClientId}
                        text="continue_with"
                        redirectTo="/checkout"
                        onError={(err) => toast.error(err)}
                      />
                      <div className="relative my-5">
                        <div className="absolute inset-0 flex items-center">
                          <div className="w-full border-t border-slate-200" />
                        </div>
                        <div className="relative flex justify-center text-xs">
                          <span className="bg-white px-3 text-slate-400">
                            ou continuer en tant qu&apos;invité
                          </span>
                        </div>
                      </div>
                    </div>
                  )}
                  <CheckoutLivraisonSection
                    ref={livraisonRef}
                    user={user || null}
                    userProfile={userProfile || null}
                    shippingAddress={shippingAddress}
                    onShippingAddressChange={handleShippingAddressChange}
                    isZipCodeUnconfirmed={isAddressUnconfirmed}
                    guestEmail={guestEmail}
                    onGuestEmailChange={setGuestEmail}
                    onValidated={handleLivraisonValidated}
                    fieldErrors={fieldErrors}
                    emailConflict={actionError?.code === "EMAIL_CONFLICT"}
                    deliveryRefusal={deliveryShipping.refusal}
                  />
                </AccordionContent>
              </AccordionItem>

              {/* Section 2: Paiement */}
              <div ref={paiementRef}>
                <AccordionItem
                  value="paiement"
                  disabled={!isAddressAccepted}
                  className={`bg-white rounded-2xl shadow-sm border overflow-hidden transition-all duration-300 ${
                    isAddressAccepted
                      ? "border-slate-200"
                      : "border-slate-100 opacity-50 cursor-not-allowed"
                  }`}
                >
                  <AccordionTrigger
                    ref={paiementTriggerRef}
                    className={`px-6 py-5 hover:no-underline ${!isAddressAccepted ? "pointer-events-none" : ""}`}
                  >
                    <div className="flex items-center gap-3">
                      <div
                        className={`flex items-center justify-center w-8 h-8 rounded-full text-sm font-bold transition-all duration-300 ${
                          isAddressAccepted
                            ? "bg-blue-600 text-white"
                            : "bg-slate-200 text-white"
                        }`}
                      >
                        2
                      </div>
                      <h2 className="text-lg font-semibold text-slate-900">
                        Paiement sécurisé
                      </h2>
                    </div>
                  </AccordionTrigger>
                  <AccordionContent className="px-6 pb-6">
                    {!isDeliveryRefused && (
                      <CheckoutPaiementSection
                        paymentMethods={paymentMethods || []}
                        selectedPaymentMethod={selectedPaymentMethod}
                        onPaymentMethodChange={setSelectedPaymentMethod}
                        acceptedTerms={acceptedTerms}
                        onAcceptedTermsChange={setAcceptedTerms}
                        isProcessing={isLocked}
                        canSubmit={canSubmitOrder}
                        totalTTC={total}
                        itemCount={cart.summary.total_items}
                        fieldErrors={fieldErrors}
                        vehicleLabel={vehicleLabel}
                      />
                    )}
                  </AccordionContent>
                </AccordionItem>
              </div>
            </Accordion>
          </div>

          {/* Right column: Order summary sidebar */}
          <div className="lg:col-span-1">
            <CheckoutOrderSummary
              cart={cart}
              total={total}
              vehicle={vehicle}
              isShippingPending={deliveryShipping.status === "pending"}
              isAddressUnconfirmed={isAddressUnconfirmed}
              deliveryEstimate={
                deliveryShipping.status === "ready"
                  ? cart.summary.delivery?.estimate
                  : null
              }
            />
          </div>
        </fieldset>
      </Form>

      {/* Redirecting overlay with progressive states */}
      {isRedirecting && (
        <div className="fixed inset-0 z-50 bg-white/80 backdrop-blur-xs flex flex-col items-center justify-center">
          <div className="flex flex-col items-center gap-4 max-w-sm text-center px-4">
            {redirectPhase !== "retry" && (
              <svg
                className="animate-spin h-10 w-10 text-cta"
                fill="none"
                viewBox="0 0 24 24"
              >
                <circle
                  className="opacity-25"
                  cx="12"
                  cy="12"
                  r="10"
                  stroke="currentColor"
                  strokeWidth="4"
                />
                <path
                  className="opacity-75"
                  fill="currentColor"
                  d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"
                />
              </svg>
            )}
            <p className="text-lg font-semibold text-slate-900">
              {redirectPhase === "processing" &&
                "Votre commande est créée. Redirection vers le paiement sécurisé..."}
              {redirectPhase === "slow" &&
                "La redirection prend plus de temps que prévu. Merci de patienter..."}
              {redirectPhase === "retry" && "La redirection n'a pas abouti."}
            </p>
            {redirectPhase === "retry" && pendingOrderInfo?.resumeToken && (
              <div className="flex flex-col gap-2 w-full mt-2">
                <a
                  href={`/checkout/resume?token=${pendingOrderInfo.resumeToken}`}
                  className="inline-flex items-center justify-center gap-2 px-4 py-3 bg-cta text-black rounded-lg font-medium hover:bg-cta/90 transition-colors"
                >
                  Reprendre le paiement
                </a>
                <a
                  href={`/checkout/resume?token=${pendingOrderInfo.resumeToken}&check=1`}
                  className="inline-flex items-center justify-center gap-2 px-4 py-3 bg-white text-slate-700 border rounded-lg font-medium hover:bg-slate-50 transition-colors"
                >
                  Vérifier l&apos;état de la commande
                </a>
              </div>
            )}
            {redirectPhase !== "retry" && (
              <p className="text-sm text-slate-500">Ne fermez pas cette page</p>
            )}
          </div>
        </div>
      )}

      {/* Mobile Bottom Bar (point 6 — progress indicator) */}
      <MobileBottomBarSpacer />
      <MobileBottomBar>
        <div className="flex-1">
          {/* Progress dots */}
          <div className="flex items-center justify-center gap-1.5 mb-2">
            <div
              className={`h-1.5 rounded-full transition-all duration-300 ${
                openSection === "livraison"
                  ? "w-6 bg-blue-600"
                  : "w-1.5 bg-emerald-500"
              }`}
            />
            <div
              className={`h-1.5 rounded-full transition-all duration-300 ${
                openSection === "paiement"
                  ? "w-6 bg-blue-600"
                  : isAddressAccepted
                    ? "w-1.5 bg-slate-300"
                    : "w-1.5 bg-slate-200"
              }`}
            />
          </div>
          <Button
            ref={barButtonRef}
            type="submit"
            form="checkout-form"
            disabled={
              !ready || isLocked || isAddressUnconfirmed || isDeliveryRefused
            }
            size="lg"
            className={`w-full rounded-xl font-bold touch-target ${canSubmitOrder ? "bg-cta hover:bg-cta-hover text-black" : "bg-cta/70 text-black"}`}
          >
            {!ready ? (
              <span>Chargement de la commande…</span>
            ) : isLocked ? (
              <>
                <Spinner className="h-5 w-5" />
                <span>{isRedirecting ? "Redirection..." : "En cours..."}</span>
              </>
            ) : isDeliveryRefused ? (
              <span>Livraison indisponible</span>
            ) : isAddressUnconfirmed ? (
              <span>Adresse à confirmer</span>
            ) : openSection === "livraison" ? (
              <span>Continuer la commande</span>
            ) : (
              <span>Payer {formatPrice(total)}</span>
            )}
          </Button>
        </div>
      </MobileBottomBar>

      {/* Mini footer */}
      <footer className="border-t border-gray-200 bg-white py-4 text-center text-xs text-gray-500">
        <div className="mx-auto max-w-6xl px-4 flex flex-wrap items-center justify-center gap-x-3 gap-y-1">
          <Link to="/legal/cgv" className="hover:text-gray-700 hover:underline">
            CGV
          </Link>
          <span>&middot;</span>
          <Link
            to="/legal/privacy"
            className="hover:text-gray-700 hover:underline"
          >
            Confidentialité
          </Link>
          <span>&middot;</span>
          <Link
            to="/mentions-legales"
            className="hover:text-gray-700 hover:underline"
          >
            Mentions légales
          </Link>
          <span>&middot;</span>
          <Link to="/contact" className="hover:text-gray-700 hover:underline">
            Contact
          </Link>
        </div>
      </footer>
    </div>
  );
}

// -- Error Boundary ----------------------------------------------------------

export function ErrorBoundary() {
  const error = useRouteError();

  if (isRouteErrorResponse(error)) {
    if (error.status === 404) {
      return (
        <ErrorGeneric status={error.status} message={error.data?.message} />
      );
    }
    return (
      <ErrorGeneric
        status={error.status}
        message="Erreur lors du traitement de votre commande. Votre panier est conservé."
        details={error.data?.message || error.statusText}
      />
    );
  }

  return (
    <ErrorGeneric
      status={500}
      message="Erreur lors du traitement de votre commande. Votre panier est conservé."
      details={error instanceof Error ? error.message : String(error)}
      showStackTrace={process.env.NODE_ENV !== "production"}
      stack={error instanceof Error ? error.stack : undefined}
    />
  );
}
