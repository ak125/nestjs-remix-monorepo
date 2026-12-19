import {
  CheckCircle,
  XCircle,
  Clock,
  AlertTriangle,
  HelpCircle,
} from "lucide-react";
import { useEffect, useState } from "react";
import {
  type LoaderFunctionArgs,
  type MetaFunction,
  useLoaderData,
  Link,
  useRouteError,
  isRouteErrorResponse,
} from "react-router";

import { clearCartLocalStorage } from "~/components/cart/cart-utils";
import { ErrorGeneric } from "~/components/errors/ErrorGeneric";
import { Alert } from "~/components/ui/alert";
import { trackPurchase } from "~/utils/analytics";
import {
  classifyReferrer,
  emitFunnel,
  getFunnelSessionId,
} from "~/utils/funnel-beacon";
import { logger } from "~/utils/logger";
import { PageRole, createPageRoleMeta } from "~/utils/page-role.types";
import { processPaymentReturn } from "../services/payment.server";
import { formatPrice } from "../utils/orders";

export const handle = {
  hideGlobalFooter: true,
  pageRole: createPageRoleMeta(PageRole.RX_CHECKOUT, {
    clusterId: "checkout-return",
    canonicalEntity: "confirmation",
    funnelStage: "decision",
    conversionGoal: "purchase",
  }),
};

export const meta: MetaFunction = () => [
  { title: "Confirmation de paiement | AutoMecanik" },
  { name: "robots", content: "noindex, nofollow" },
  {
    tagName: "link",
    rel: "canonical",
    href: "https://www.automecanik.com/checkout-payment-return",
  },
];

// -- Types -------------------------------------------------------------------

interface PaymentResult {
  status: "SUCCESS" | "REFUSED" | "CANCELLED" | "PENDING" | "ERROR";
  transactionId: string;
  orderId: string;
  orderNumber?: string;
  amount: number;
  email?: string;
  date: string;
  errorMessage?: string;
  errorCode?: string;
}

// -- Loader ------------------------------------------------------------------

export async function loader({ request }: LoaderFunctionArgs) {
  const url = new URL(request.url);

  // --- Paybox return (params: Mt, Ref, Auto, Erreur, K) ---
  const isPaybox =
    url.searchParams.has("Erreur") || url.searchParams.has("Auto");

  if (isPaybox) {
    const erreur = url.searchParams.get("Erreur") || "";
    const auto = url.searchParams.get("Auto") || "";
    const ref = url.searchParams.get("Ref") || "";
    const mt = url.searchParams.get("Mt") || "0";
    // statusHint vient de notre PBX_EFFECTUE/REFUSE/ANNULE (ex: ?status=CANCELLED)
    const statusHint = url.searchParams.get("status");

    let derivedStatus: PaymentResult["status"];
    if (erreur === "00000") {
      derivedStatus = "SUCCESS";
    } else if (statusHint === "CANCELLED") {
      derivedStatus = "CANCELLED";
    } else {
      derivedStatus = "REFUSED";
    }

    logger.log("[PaymentReturn] Paybox return:", {
      erreur,
      auto,
      ref,
      status: derivedStatus,
    });

    // Clear server-side cart on successful payment (non-blocking)
    if (derivedStatus === "SUCCESS") {
      try {
        const backendUrl = process.env.BACKEND_URL || "http://localhost:3000";
        await fetch(`${backendUrl}/api/cart`, {
          method: "DELETE",
          headers: {
            Cookie: request.headers.get("Cookie") || "",
          },
        });
      } catch {
        // Non-blocking — cart cleanup also happens in IPN callback
      }
    }

    return {
      result: {
        status: derivedStatus,
        transactionId: auto,
        orderId: ref,
        amount: parseInt(mt, 10) / 100,
        date: new Date().toISOString(),
        errorCode: erreur !== "00000" ? erreur : undefined,
      } satisfies PaymentResult,
    };
  }

  // --- SystemPay / Cyberplus return ---
  const status =
    url.searchParams.get("status") || url.searchParams.get("vads_trans_status");
  const transactionId =
    url.searchParams.get("trans_id") ||
    url.searchParams.get("transaction_id") ||
    url.searchParams.get("vads_trans_id");

  if (!transactionId) {
    logger.warn("[PaymentReturn] Missing transactionId", {
      keys: Array.from(url.searchParams.keys()),
    });
    return {
      result: {
        status: "ERROR" as const,
        transactionId: "",
        orderId: "",
        amount: 0,
        date: new Date().toISOString(),
        errorMessage:
          "Transaction introuvable. Verifiez votre email de confirmation ou contactez le support.",
      } satisfies PaymentResult,
    };
  }

  try {
    const result = await processPaymentReturn({
      transactionId,
      status,
      params: Object.fromEntries(url.searchParams),
    });

    if (!result) {
      throw new Response("Transaction introuvable", { status: 404 });
    }

    logger.log("[PaymentReturn] Processed:", {
      transactionId,
      status: (result as PaymentResult).status,
    });

    return { result: result as PaymentResult };
  } catch (error) {
    if (error instanceof Response) {
      throw error;
    }
    logger.error("[PaymentReturn] Error:", error);
    throw new Response("Erreur lors du traitement du paiement", {
      status: 500,
    });
  }
}

// -- Component ---------------------------------------------------------------

export default function PaymentReturnPage() {
  const { result } = useLoaderData<typeof loader>();

  // GA4: track purchase once per transaction (sessionStorage guard)
  useEffect(() => {
    const txId = result?.transactionId || result?.orderId;
    if (result?.status === "SUCCESS" && txId) {
      const key = `purchase_tracked_${txId}`;
      if (!sessionStorage.getItem(key)) {
        trackPurchase(txId, result.amount);
        // Commerce-Loop V1 étape 4-B — funnel R2 order_placed (mirror GA4
        // purchase sur __seo_event_log : canal résilient indépendant de GA4 —
        // protège la mesure même si GA4 conversions = 0 reste cassé côté GTM).
        // item_count = 1 par défaut : PaymentResult (interface ligne 51) ne
        // contient ni totalQuantity ni items[], le loader Paybox transmet
        // seulement status/transactionId/orderId/amount. À enrichir si un
        // futur loader expose la quantité totale (follow-up).
        // order_id = ord_id (`Ref` Paybox = PBX_CMD), jamais le n° d'autorisation
        // (`Auto`) : c'est la clé de jointure du verdict tracking-integrity-verdict.v1
        // et de l'index unique `uq_seo_event_log_r2_order_placed_order_id`, qui
        // dédoublonne cet événement avec celui de l'émetteur serveur. Sans ord_id,
        // aucun événement : la commande non couverte reste visible au verdict.
        if (result.orderId) {
          emitFunnel({
            event_type: "r2_order_placed",
            payload: {
              session_id: getFunnelSessionId() || null,
              order_id: result.orderId,
              item_count: 1,
              revenue_cents:
                typeof result.amount === "number" &&
                Number.isFinite(result.amount)
                  ? Math.round(result.amount * 100)
                  : null,
              referrer: classifyReferrer(),
            },
          });
        }
        sessionStorage.setItem(key, "1");
      }
    }
  }, [result]);

  // Paiement réussi : le panier est devenu une commande payée, sa sauvegarde
  // locale ne doit plus être proposée à la restauration sur la page panier.
  useEffect(() => {
    if (result?.status === "SUCCESS") {
      clearCartLocalStorage();
    }
  }, [result?.status]);

  return (
    <div className="min-h-screen bg-gray-50">
      <div className="py-12 px-page">
        <div className="max-w-md mx-auto bg-white rounded-2xl shadow-lg overflow-hidden">
          {result.status === "SUCCESS" && <SuccessView result={result} />}
          {result.status === "REFUSED" && <RefusedView result={result} />}
          {result.status === "CANCELLED" && <CancelledView result={result} />}
          {result.status === "PENDING" && <PendingView result={result} />}
          {result.status === "ERROR" && <ErrorView result={result} />}
          {!["SUCCESS", "REFUSED", "CANCELLED", "PENDING", "ERROR"].includes(
            result.status,
          ) && <UnknownView />}
        </div>
      </div>

      {/* Mini footer transactionnel */}
      <footer className="mt-12 border-t border-slate-200 bg-white py-4">
        <div className="mx-auto max-w-7xl px-page flex flex-col sm:flex-row items-center justify-between gap-2 text-xs text-slate-500">
          <span>&copy; {new Date().getFullYear()} AutoMecanik</span>
          <div className="flex gap-4">
            <a href="/legal/cgv" className="hover:text-slate-700">
              CGV
            </a>
            <a href="/legal/privacy" className="hover:text-slate-700">
              Confidentialite
            </a>
            <a href="/contact" className="hover:text-slate-700">
              Contact
            </a>
          </div>
        </div>
      </footer>
    </div>
  );
}

// -- Status views ------------------------------------------------------------

/**
 * Lien de nouvelle tentative de paiement pour CETTE commande.
 * Le tunnel pose le jeton de reprise dans sessionStorage (`pendingOrder`, voir
 * `checkout.tsx`) : quand il correspond à la commande, le lien mène à
 * `/checkout/resume`, qui relance son paiement. Sans jeton pour cette commande
 * (autre onglet, autre appareil), repli sur le lien d'origine. L'expiration du
 * jeton est jugée par le backend, pas ici.
 */
function useRetryPaymentHref(orderId: string): string {
  const [href, setHref] = useState(`/checkout-payment?orderId=${orderId}`);
  useEffect(() => {
    try {
      const raw = sessionStorage.getItem("pendingOrder");
      if (!raw) return;
      const pending = JSON.parse(raw) as {
        orderId?: unknown;
        resumeToken?: unknown;
      };
      if (
        orderId &&
        typeof pending?.resumeToken === "string" &&
        pending.resumeToken &&
        String(pending.orderId) === String(orderId)
      ) {
        setHref(
          `/checkout/resume?token=${encodeURIComponent(pending.resumeToken)}`,
        );
      }
    } catch {
      /* sessionStorage indisponible ou illisible : le lien de repli reste */
    }
  }, [orderId]);
  return href;
}

function SuccessView({ result }: { result: PaymentResult }) {
  return (
    <div className="p-8 text-center">
      <div className="mx-auto flex items-center justify-center h-16 w-16 rounded-full bg-success/15 mb-6">
        <CheckCircle className="h-8 w-8 text-green-600" />
      </div>

      <h1 className="text-2xl font-bold text-gray-900 mb-4">
        Paiement reussi !
      </h1>

      <p className="text-gray-600 mb-6">
        Votre commande #{result.orderNumber || result.orderId} a ete confirmee.
      </p>

      <div className="bg-gray-50 rounded-lg p-4 mb-6">
        <div className="space-y-2 text-sm">
          <div className="flex justify-between">
            <span className="text-gray-500">Montant paye :</span>
            <span className="font-semibold">{formatPrice(result.amount)}</span>
          </div>
          <div className="flex justify-between">
            <span className="text-gray-500">Transaction :</span>
            <span className="font-mono text-xs">{result.transactionId}</span>
          </div>
          <div className="flex justify-between">
            <span className="text-gray-500">Date :</span>
            <span>{new Date(result.date).toLocaleString("fr-FR")}</span>
          </div>
        </div>
      </div>

      {/* Prochaines etapes */}
      <div className="bg-blue-50 border border-blue-100 rounded-lg p-4 mb-6">
        <h3 className="text-sm font-semibold text-blue-900 mb-2">
          Prochaines etapes
        </h3>
        <ol className="text-sm text-blue-700 space-y-1 text-left list-decimal list-inside">
          <li>Confirmation envoyee par email</li>
          <li>Preparation de votre commande</li>
          <li>Expedition sous 24-48h</li>
        </ol>
      </div>

      {result.email && (
        <Alert className="rounded-lg p-4 mb-6" variant="info">
          <p className="text-sm text-blue-800">
            Un email de confirmation vous a ete envoye a l&apos;adresse{" "}
            <strong>{result.email}</strong>.
          </p>
        </Alert>
      )}

      <div className="space-y-3">
        <Link
          to={`/account/orders/${result.orderId}`}
          className="w-full inline-flex justify-center items-center px-4 py-3 border border-transparent text-sm font-medium rounded-lg text-white bg-primary hover:bg-primary/90 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
        >
          Voir ma commande
        </Link>
        <Link
          to="/products"
          className="w-full inline-flex justify-center items-center px-4 py-3 border border-gray-300 text-sm font-medium rounded-lg text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
        >
          Continuer mes achats
        </Link>
      </div>
    </div>
  );
}

function RefusedView({ result }: { result: PaymentResult }) {
  const retryHref = useRetryPaymentHref(result.orderId);
  return (
    <div className="p-8 text-center">
      <div className="mx-auto flex items-center justify-center h-16 w-16 rounded-full bg-destructive/15 mb-6">
        <XCircle className="h-8 w-8 text-red-600" />
      </div>

      <h1 className="text-2xl font-bold text-gray-900 mb-4">Paiement refuse</h1>

      <p className="text-gray-600 mb-6">
        Votre paiement n&apos;a pas pu etre traite.
      </p>

      <div className="bg-destructive/5 border border-red-200 rounded-lg p-4 mb-6">
        <div className="space-y-2 text-sm">
          <div className="flex justify-between">
            <span className="text-gray-500">Raison :</span>
            <span className="text-red-800 font-medium">
              {result.errorMessage || "Paiement refuse par votre banque"}
            </span>
          </div>
          {result.errorCode && (
            <div className="flex justify-between">
              <span className="text-gray-500">Code :</span>
              <span className="font-mono text-xs">{result.errorCode}</span>
            </div>
          )}
        </div>
      </div>

      <Alert className="rounded-lg p-4 mb-6" variant="warning">
        <h3 className="font-medium text-yellow-800 mb-2">Que faire ?</h3>
        <ul className="text-sm text-yellow-700 space-y-1 text-left">
          <li>&bull; Verifiez que votre carte est valide et non expiree</li>
          <li>&bull; Assurez-vous d&apos;avoir suffisamment de fonds</li>
          <li>&bull; Contactez votre banque si le probleme persiste</li>
          <li>&bull; Essayez une autre methode de paiement</li>
        </ul>
      </Alert>

      <div className="space-y-3">
        <Link
          to={retryHref}
          className="w-full inline-flex justify-center items-center px-4 py-3 border border-transparent text-sm font-medium rounded-lg text-white bg-primary hover:bg-primary/90 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
        >
          Reessayer le paiement
        </Link>
        <Link
          to="/contact"
          className="w-full inline-flex justify-center items-center px-4 py-3 border border-gray-300 text-sm font-medium rounded-lg text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
        >
          Contacter le support
        </Link>
      </div>
    </div>
  );
}

function CancelledView({ result }: { result: PaymentResult }) {
  const retryHref = useRetryPaymentHref(result.orderId);
  return (
    <div className="p-8 text-center">
      <div className="mx-auto flex items-center justify-center h-16 w-16 rounded-full bg-warning/15 mb-6">
        <AlertTriangle className="h-8 w-8 text-yellow-600" />
      </div>

      <h1 className="text-2xl font-bold text-gray-900 mb-4">Paiement annule</h1>

      <p className="text-gray-600 mb-6">Vous avez annule le paiement.</p>

      <Alert intent="warning">
        <p>
          Votre commande #{result.orderNumber || result.orderId} est toujours en
          attente de paiement. Elle sera automatiquement annulee si elle
          n&apos;est pas payee.
        </p>
      </Alert>

      <div className="space-y-3 mt-6">
        <Link
          to={retryHref}
          className="w-full inline-flex justify-center items-center px-4 py-3 border border-transparent text-sm font-medium rounded-lg text-white bg-primary hover:bg-primary/90 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
        >
          Reprendre le paiement
        </Link>
        <Link
          to="/cart"
          // Navigation document : voir CartSidebarSimple.
          reloadDocument
          className="w-full inline-flex justify-center items-center px-4 py-3 border border-gray-300 text-sm font-medium rounded-lg text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
        >
          Modifier mon panier
        </Link>
      </div>
    </div>
  );
}

function PendingView({ result }: { result: PaymentResult }) {
  return (
    <div className="p-8 text-center">
      <div className="mx-auto flex items-center justify-center h-16 w-16 rounded-full bg-primary/15 mb-6">
        <Clock className="h-8 w-8 text-blue-600" />
      </div>

      <h1 className="text-2xl font-bold text-gray-900 mb-4">
        Paiement en attente
      </h1>

      <p className="text-gray-600 mb-6">
        Votre paiement est en cours de traitement.
      </p>

      <Alert className="rounded-lg p-4 mb-6" variant="info">
        <div className="space-y-2 text-sm text-blue-800">
          <p>
            Transaction :{" "}
            <span className="font-mono">{result.transactionId}</span>
          </p>
          <p>
            Nous attendons la confirmation de votre banque. Cela peut prendre
            quelques minutes.
          </p>
          <p>Vous recevrez un email des que le paiement sera confirme.</p>
        </div>
      </Alert>

      <div className="space-y-3">
        <Link
          to={`/account/orders/${result.orderId}`}
          className="w-full inline-flex justify-center items-center px-4 py-3 border border-transparent text-sm font-medium rounded-lg text-white bg-primary hover:bg-primary/90 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
        >
          Suivre ma commande
        </Link>
        <Link
          to="/"
          className="w-full inline-flex justify-center items-center px-4 py-3 border border-gray-300 text-sm font-medium rounded-lg text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
        >
          Retour a l&apos;accueil
        </Link>
      </div>
    </div>
  );
}

function ErrorView({ result }: { result: PaymentResult }) {
  return (
    <div className="p-8 text-center">
      <div className="mx-auto flex items-center justify-center h-16 w-16 rounded-full bg-destructive/15 mb-6">
        <AlertTriangle className="h-8 w-8 text-red-600" />
      </div>

      <h1 className="text-2xl font-bold text-gray-900 mb-4">
        Transaction introuvable
      </h1>

      <p className="text-gray-600 mb-6">
        {result.errorMessage ||
          "Impossible de retrouver votre transaction. Verifiez votre email de confirmation ou contactez le support."}
      </p>

      <div className="space-y-3">
        <Link
          to="/contact"
          className="w-full inline-flex justify-center items-center px-4 py-3 border border-transparent text-sm font-medium rounded-lg text-white bg-primary hover:bg-primary/90 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
        >
          Contacter le support
        </Link>
        <Link
          to="/"
          className="w-full inline-flex justify-center items-center px-4 py-3 border border-gray-300 text-sm font-medium rounded-lg text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
        >
          Retour a l&apos;accueil
        </Link>
      </div>
    </div>
  );
}

function UnknownView() {
  return (
    <div className="p-8 text-center">
      <div className="mx-auto flex items-center justify-center h-16 w-16 rounded-full bg-gray-100 mb-6">
        <HelpCircle className="h-8 w-8 text-gray-500" />
      </div>

      <h1 className="text-2xl font-bold text-gray-900 mb-4">
        Statut de paiement inconnu
      </h1>

      <p className="text-gray-600 mb-6">
        Le statut de votre paiement n&apos;a pas pu etre determine. Veuillez
        verifier votre email de confirmation ou contacter notre support.
      </p>

      <div className="space-y-3">
        <Link
          to="/contact"
          className="w-full inline-flex justify-center items-center px-4 py-3 border border-transparent text-sm font-medium rounded-lg text-white bg-primary hover:bg-primary/90 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
        >
          Contacter le support
        </Link>
        <Link
          to="/"
          className="w-full inline-flex justify-center items-center px-4 py-3 border border-gray-300 text-sm font-medium rounded-lg text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
        >
          Retour a l&apos;accueil
        </Link>
      </div>
    </div>
  );
}

// -- Error Boundary ----------------------------------------------------------

export function ErrorBoundary() {
  const error = useRouteError();

  if (isRouteErrorResponse(error)) {
    return <ErrorGeneric status={error.status} message={error.data?.message} />;
  }

  return <ErrorGeneric />;
}
