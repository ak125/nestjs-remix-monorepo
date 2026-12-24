import { useState } from "react";
import {
  type LoaderFunctionArgs,
  type MetaFunction,
  useLoaderData,
  Link,
  useRouteError,
  isRouteErrorResponse,
} from "react-router";
import { toast } from "sonner";
import { ErrorGeneric } from "~/components/errors/ErrorGeneric";
import { Alert } from "~/components/ui/alert";
import { Button } from "~/components/ui/button";
import { SITE_CONFIG } from "~/config/site";
import { formatPrice } from "~/utils/format";
import { getInternalApiUrlFromRequest } from "~/utils/internal-api.server";
import { logger } from "~/utils/logger";
import { createNoIndexMeta } from "~/utils/meta-helpers";
import { getProxyHeaders } from "~/utils/proxy-headers.server";
import { requireAuth } from "../auth/unified.server";

export const meta: MetaFunction = () => createNoIndexMeta("Facture");

// Types
interface InvoiceAddress {
  civility: string | null;
  lastName: string | null;
  firstName: string | null;
  address: string | null;
  zipCode: string | null;
  city: string | null;
  country: string | null;
}

interface InvoiceOrderLine {
  id: number;
  productName: string;
  unitPriceTTC: number;
  quantity: number;
  totalPriceTTC: number;
}

interface InvoiceOrder {
  id: number;
  orderId: string; // ORD_PARENT/A
  date: string;
  datePay?: string;
  // Montants enregistrés dans la commande, jamais recalculés ici.
  amountTTC: number;
  shippingFeeTTC: number;
  depositTTC: number;
  totalTTC: number; // le montant que le paiement utilise
  hasAmountDetail: boolean; // false si le détail ne donne pas le total
  isPaid: boolean;
  isSupplementOrder: boolean; // true si ORD_PARENT != 0
  parentOrderId?: string;

  // Addresses
  billingAddress: InvoiceAddress | null;
  deliveryAddress: InvoiceAddress | null;

  // Lines
  lines: InvoiceOrderLine[];
}

export async function loader({ request, params }: LoaderFunctionArgs) {
  const user = await requireAuth(request);
  const orderId = params.orderId;

  if (!orderId) {
    throw new Response("Order ID manquant", { status: 400 });
  }

  // Le backend vérifie que la commande appartient au client connecté.
  const response = await fetch(
    getInternalApiUrlFromRequest(
      `/api/orders/${encodeURIComponent(orderId)}?view=invoice`,
      request,
    ),
    {
      headers: {
        Accept: "application/json",
        Cookie: request.headers.get("Cookie") || "",
        ...getProxyHeaders(request),
      },
    },
  );

  if (response.status === 404) {
    throw new Response("Commande non trouvée", { status: 404 });
  }
  if (!response.ok) {
    throw new Response("Erreur lors de la récupération de la commande", {
      status: 500,
    });
  }

  const { data: orderData } = await response.json();

  const amountTTC = parseFloat(orderData.ord_amount_ttc || 0);
  const shippingFeeTTC = parseFloat(orderData.ord_shipping_fee_ttc || 0);
  const depositTTC = parseFloat(orderData.ord_deposit_ttc || 0);
  const totalTTC = parseFloat(orderData.ord_total_ttc || 0);

  // Quelques commandes de 2025 portent un détail qui ne donne pas leur total :
  // la facture montre alors le seul total enregistré, pas une addition fausse.
  const hasAmountDetail =
    Math.round((amountTTC + shippingFeeTTC + depositTTC) * 100) ===
    Math.round(totalTTC * 100);
  if (!hasAmountDetail) {
    logger.warn(
      `Facture : articles, port et consignes ne donnent pas le total enregistré de la commande ${orderData.ord_id}`,
    );
  }

  // Mapper les données
  const invoice: InvoiceOrder = {
    id: orderData.ord_id,
    orderId:
      orderData.ord_parent && orderData.ord_parent !== "0"
        ? `${orderData.ord_id}/A`
        : `${orderData.ord_id}/A`,
    date: orderData.ord_date,
    datePay: orderData.ord_date_pay,
    amountTTC,
    shippingFeeTTC,
    depositTTC,
    totalTTC,
    hasAmountDetail,
    // `ord_is_pay` est une colonne texte ('1' / '0').
    isPaid:
      orderData.ord_is_pay === "1" ||
      orderData.ord_is_pay === 1 ||
      orderData.ord_is_pay === true,
    isSupplementOrder: orderData.ord_parent && orderData.ord_parent !== "0",
    parentOrderId:
      orderData.ord_parent && orderData.ord_parent !== "0"
        ? orderData.ord_parent
        : undefined,

    billingAddress: orderData.billing_address,
    deliveryAddress: orderData.delivery_address,

    lines: (orderData.lines ?? []).map((line: any) => ({
      id: line.orl_id,
      productName: line.orl_pg_name,
      unitPriceTTC: parseFloat(line.orl_art_price_sell_unit_ttc || 0),
      quantity: parseInt(line.orl_art_quantity || 0),
      totalPriceTTC: parseFloat(line.orl_art_price_sell_ttc || 0),
    })),
  };

  return { invoice, user };
}

function AddressLines({ address }: { address: InvoiceAddress | null }) {
  if (!address) return <p>Adresse non enregistrée</p>;

  return (
    <>
      <p>
        {address.civility} {address.lastName} {address.firstName}
      </p>
      <p>{address.address}</p>
      <p>
        {address.zipCode} {address.city}, {address.country}
      </p>
    </>
  );
}

export default function OrderInvoice() {
  const { invoice } = useLoaderData<typeof loader>();
  const [paymentMethod, setPaymentMethod] = useState<"PAYBOX" | "PAYPAL">(
    "PAYBOX",
  );

  return (
    <div className="container-fluid invoice-page bg-white">
      <div className="max-w-5xl mx-auto p-8">
        {/* En-tête avec logo et informations commande */}
        <div className="grid grid-cols-12 gap-6 mb-8">
          <div className="col-span-12 md:col-span-3">
            <div className="border p-4 rounded">
              <img
                src="/assets/img/automecanik.png"
                alt="AutoMecanik"
                className="w-full h-auto"
              />
            </div>
          </div>

          <div className="col-span-12 md:col-span-4">{/* Espace vide */}</div>

          <div className="col-span-12 md:col-span-5">
            <div className="border border-gray-300 rounded-lg p-4 space-y-2">
              {/* Titre selon le type et statut */}
              <div className="flex justify-between">
                <span className="font-semibold">
                  {invoice.isPaid
                    ? "Facture n°"
                    : invoice.isSupplementOrder
                      ? "Supplément n°"
                      : "Bon de commande n°"}
                </span>
                <span>{invoice.orderId}</span>
              </div>

              {/* Date de commande */}
              <div className="flex justify-between">
                <span className="font-semibold">Date</span>
                <span>
                  {new Date(invoice.date).toLocaleDateString("fr-FR")}
                </span>
              </div>

              {/* Date de paiement si payé */}
              {invoice.isPaid && invoice.datePay && (
                <div className="flex justify-between">
                  <span className="font-semibold">Date de paiement</span>
                  <span>
                    {new Date(invoice.datePay).toLocaleDateString("fr-FR")}
                  </span>
                </div>
              )}

              {/* Référence commande parent si supplément */}
              {invoice.isSupplementOrder && invoice.parentOrderId && (
                <div className="flex justify-between">
                  <span className="font-semibold">Commande parente n°</span>
                  <span>{invoice.parentOrderId}/A</span>
                </div>
              )}
            </div>
          </div>
        </div>

        {/* Adresses facturation et livraison */}
        <div className="grid grid-cols-2 gap-6 mb-6">
          <div className="border border-gray-200 rounded p-4">
            <h3 className="font-semibold mb-2 underline">Facturée à :</h3>
            <AddressLines address={invoice.billingAddress} />
          </div>

          <div className="border border-gray-200 rounded p-4">
            <h3 className="font-semibold mb-2 underline">Livrée à :</h3>
            <AddressLines address={invoice.deliveryAddress} />
          </div>
        </div>

        {/* Tableau des produits */}
        <div className="border border-gray-300 rounded-lg overflow-hidden mb-6">
          <div className="grid grid-cols-12 bg-gray-100 border-b border-gray-300 font-semibold p-3 text-center">
            <div className="col-span-5">Désignation</div>
            <div className="col-span-3">PU TTC</div>
            <div className="col-span-1">QTE</div>
            <div className="col-span-3">PT TTC</div>
          </div>

          {invoice.lines.map((line) => (
            <div
              key={line.id}
              className="grid grid-cols-12 border-b border-gray-200 p-3 text-sm"
            >
              <div className="col-span-5">{line.productName}</div>
              <div className="col-span-3 text-right">
                {formatPrice(line.unitPriceTTC)}
              </div>
              <div className="col-span-1 text-center">{line.quantity}</div>
              <div className="col-span-3 text-right font-semibold">
                {formatPrice(line.totalPriceTTC)}
              </div>
            </div>
          ))}

          {/* Détail des montants, puis le seul Total TTC de la page */}
          <div className="bg-gray-50 p-3">
            <dl className="ml-auto w-full space-y-1 sm:w-72">
              {invoice.hasAmountDetail && (
                <>
                  <div className="flex justify-between text-sm">
                    <dt>Sous-total articles</dt>
                    <dd>{formatPrice(invoice.amountTTC)}</dd>
                  </div>
                  <div className="flex justify-between text-sm">
                    <dt>Frais de port</dt>
                    <dd>{formatPrice(invoice.shippingFeeTTC)}</dd>
                  </div>
                  {invoice.depositTTC > 0 && (
                    <div className="flex justify-between text-sm">
                      <dt>Consignes</dt>
                      <dd>{formatPrice(invoice.depositTTC)}</dd>
                    </div>
                  )}
                </>
              )}
              <div
                className={`flex items-center justify-between ${
                  invoice.hasAmountDetail ? "border-t border-gray-300 pt-2" : ""
                }`}
              >
                <dt className="font-semibold">Total TTC</dt>
                <dd className="text-lg font-bold">
                  {formatPrice(invoice.totalTTC)}
                </dd>
              </div>
            </dl>
          </div>
        </div>

        {/* Section paiement (uniquement pour suppléments non payés) */}
        {invoice.isSupplementOrder && !invoice.isPaid && (
          <div className="space-y-6">
            <div className="grid grid-cols-2 gap-6">
              <div className="border border-gray-300 rounded-lg p-6 text-center hover:border-blue-500 transition-colors">
                <img
                  src="/assets/img/pay-paybox.jpg"
                  alt="Paybox"
                  className="w-full max-w-xs mx-auto mb-3"
                />
                <p className="mb-3">Carte bancaire</p>
                <input
                  type="radio"
                  name="paymethod"
                  value="PAYBOX"
                  checked={paymentMethod === "PAYBOX"}
                  onChange={(e) => setPaymentMethod(e.target.value as "PAYBOX")}
                  className="w-4 h-4"
                />
              </div>

              <div className="border border-gray-300 rounded-lg p-6 text-center hover:border-blue-500 transition-colors">
                <img
                  src="/assets/img/pay-paypal.jpg"
                  alt="PayPal"
                  className="w-full max-w-xs mx-auto mb-3"
                />
                <p className="mb-3">PayPal</p>
                <input
                  type="radio"
                  name="paymethod"
                  value="PAYPAL"
                  checked={paymentMethod === "PAYPAL"}
                  onChange={(e) => setPaymentMethod(e.target.value as "PAYPAL")}
                  className="w-4 h-4"
                />
              </div>
            </div>

            <div className="border border-primary bg-primary/10 rounded-lg p-4">
              <p className="text-sm">
                En cliquant sur le bouton « Payer maintenant », vous acceptez de
                vous conformer aux{" "}
                <a
                  href="/conditions-generales-de-vente.html"
                  target="_blank"
                  className="text-blue-600 underline hover:text-blue-800"
                >
                  Conditions générales de vente
                </a>{" "}
                que vous reconnaissez avoir lues, comprises et acceptées dans
                leur intégralité.
              </p>
            </div>

            <div className="text-center">
              <form
                method="post"
                action="/api/payments/proceed-supplement"
                onSubmit={async (e) => {
                  e.preventDefault();

                  try {
                    const response = await fetch(
                      "/api/payments/proceed-supplement",
                      {
                        method: "POST",
                        credentials: "include",
                        headers: {
                          "Content-Type": "application/json",
                        },
                        body: JSON.stringify({
                          orderId: invoice.id,
                          paymentMethod: paymentMethod,
                        }),
                      },
                    );

                    if (response.ok) {
                      const result = await response.json();
                      // Rediriger vers la passerelle de paiement
                      if (result.data?.redirectUrl) {
                        toast.loading("Redirection vers le paiement...", {
                          duration: 2000,
                        });
                        window.location.href = result.data.redirectUrl;
                      }
                    } else {
                      toast.error("Erreur d'initialisation du paiement", {
                        description: "Veuillez réessayer plus tard",
                        duration: 4000,
                      });
                    }
                  } catch (error) {
                    // Propager les Response HTTP (404, etc.) telles quelles
                    if (error instanceof Response) {
                      throw error;
                    }
                    logger.error("Payment error:", error);
                    toast.error("Erreur de paiement", {
                      description:
                        "Une erreur est survenue lors de l'initialisation",
                      duration: 4000,
                    });
                  }
                }}
              >
                <Button
                  className="font-bold py-3 px-8 rounded-lg text-lg"
                  variant="green"
                  type="submit"
                >
                  Payer maintenant
                </Button>
              </form>
            </div>
          </div>
        )}

        {/* Message si déjà payé */}
        {invoice.isPaid && (
          <Alert intent="success">
            <p>
              ✓ Cette commande a été payée le{" "}
              {invoice.datePay
                ? new Date(invoice.datePay).toLocaleDateString("fr-FR")
                : "N/A"}
            </p>
          </Alert>
        )}

        {/* Pied de page */}
        <div className="border-t border-gray-300 pt-6 mt-8 text-center text-sm text-gray-600">
          <p className="mb-1">AUTO PIECES EQUIPEMENTS</p>
          <p className="mb-1">
            184 AVENUE ARISTIDE BRIAND 93320 LES PAVILLONS SOUS BOIS
          </p>
          <p className="mb-1">
            TEL {SITE_CONFIG.contact.phone.display} SASU au capital de 10000
            euro
          </p>
          <p className="mb-1">
            RCS Bobigny siret 82049999400010 N° tva FR58820499994 CODE APE4531Z
          </p>
          <p>WWW.AUTOMECANIK.COM</p>
        </div>

        {/* Boutons d'action */}
        <div className="flex gap-4 justify-center mt-8">
          <Link
            to={`/account/orders/${invoice.id}`}
            className="bg-gray-600 hover:bg-gray-700 text-white py-2 px-6 rounded transition-colors"
          >
            ← Retour à la commande
          </Link>

          <button
            onClick={() => window.print()}
            className="bg-primary hover:bg-primary/90 text-primary-foreground py-2 px-6 rounded transition-colors"
          >
            🖨️ Imprimer
          </button>
        </div>
      </div>

      {/* Styles pour l'impression */}
      <style>{`
        @media print {
          .no-print {
            display: none !important;
          }
          body {
            background: white !important;
          }
          .invoice-page {
            max-width: 100% !important;
            padding: 0 !important;
          }
        }
      `}</style>
    </div>
  );
}

// ============================================================
// ERROR BOUNDARY - Gestion des erreurs HTTP
// ============================================================
export function ErrorBoundary() {
  const error = useRouteError();

  if (isRouteErrorResponse(error)) {
    return <ErrorGeneric status={error.status} message={error.data?.message} />;
  }

  return <ErrorGeneric />;
}
