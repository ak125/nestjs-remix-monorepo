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
import {
  BillingDocumentSheet,
  type Seller,
  type SheetLine,
  type SheetRow,
} from "~/components/account/BillingDocumentSheet";
import { ErrorGeneric } from "~/components/errors/ErrorGeneric";
import { Alert } from "~/components/ui/alert";
import { Button } from "~/components/ui/button";
import { formatPrice } from "~/utils/format";
import { getInternalApiUrlFromRequest } from "~/utils/internal-api.server";
import { logger } from "~/utils/logger";
import { createNoIndexMeta } from "~/utils/meta-helpers";
import { getProxyHeaders } from "~/utils/proxy-headers.server";
import { requireAuth } from "../auth/unified.server";

export const meta: MetaFunction<typeof loader> = ({ loaderData }) =>
  createNoIndexMeta(
    loaderData?.document
      ? `${loaderData.document.title} ${loaderData.document.number}`
      : "Récapitulatif de commande",
  );

/** Facture ou avoir émis, prêt à afficher (`buildDocumentView`, backend). */
export interface BillingDocument {
  kind: "invoice" | "credit_note";
  title: string;
  number: string;
  meta: SheetRow[];
  seller: Seller;
  parties: Array<{ title: string; lines: string[] }>;
  lines: SheetLine[];
  totals: { ttc: string; tvaLabel: string; tva: string; ht: string };
  settlement: { strong: string; text: string | null };
  notes: string[];
}

interface CustomerDocuments {
  seller: Seller | null;
  documents: BillingDocument[];
  /** Vrai si le backend n'a pas répondu : ce n'est pas « aucune facture ». */
  unavailable: boolean;
}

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
  id: string;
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

/** Facture et avoirs de la commande ; le backend vérifie le propriétaire. */
async function loadDocuments(
  orderId: string,
  request: Request,
  headers: HeadersInit,
): Promise<CustomerDocuments> {
  try {
    const response = await fetch(
      getInternalApiUrlFromRequest(
        `/api/orders/${encodeURIComponent(orderId)}/invoice`,
        request,
      ),
      { headers },
    );
    if (response.ok) {
      const body = await response.json();
      return {
        seller: body.seller ?? null,
        documents: body.documents ?? [],
        unavailable: false,
      };
    }
    logger.error(
      `Documents de la commande ${orderId} : réponse ${response.status}`,
    );
  } catch (error) {
    logger.error(`Documents de la commande ${orderId} :`, error);
  }
  return { seller: null, documents: [], unavailable: true };
}

export async function loader({ request, params }: LoaderFunctionArgs) {
  const user = await requireAuth(request);
  const orderId = params.orderId;

  if (!orderId) {
    throw new Response("Order ID manquant", { status: 400 });
  }

  const headers = {
    Accept: "application/json",
    Cookie: request.headers.get("Cookie") || "",
    ...getProxyHeaders(request),
  };
  // Le backend vérifie que la commande appartient au client connecté.
  const response = await fetch(
    getInternalApiUrlFromRequest(
      `/api/orders/${encodeURIComponent(orderId)}?view=invoice`,
      request,
    ),
    { headers },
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
  // la page montre alors le seul total enregistré, pas une addition fausse.
  const hasAmountDetail =
    Math.round((amountTTC + shippingFeeTTC + depositTTC) * 100) ===
    Math.round(totalTTC * 100);
  if (!hasAmountDetail) {
    logger.warn(
      `Récapitulatif : articles, port et consignes ne donnent pas le total enregistré de la commande ${orderData.ord_id}`,
    );
  }

  // Mapper les données
  const invoice: InvoiceOrder = {
    id: orderData.ord_id,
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

  const { seller, documents, unavailable } = await loadDocuments(
    orderId,
    request,
    headers,
  );
  const asked = new URL(request.url).searchParams.get("document");
  const document =
    documents.find((d) => d.number === asked) ?? documents[0] ?? null;

  return { invoice, user, seller, documents, document, unavailable };
}

function addressLines(address: InvoiceAddress | null): string[] {
  if (!address) return ["Adresse non enregistrée"];
  return [
    [address.civility, address.firstName, address.lastName],
    [address.address],
    [address.zipCode, address.city],
    [address.country],
  ]
    .map((parts) => parts.filter(Boolean).join(" "))
    .filter(Boolean);
}

const frDate = (value: string) => new Date(value).toLocaleDateString("fr-FR");

/** Facture ou avoir émis : la même vue que le PDF. */
function IssuedDocument({ document }: { document: BillingDocument }) {
  const { totals } = document;
  return (
    <BillingDocumentSheet
      {...document}
      totalTtc={totals.ttc}
      after={[
        { label: totals.tvaLabel, value: totals.tva },
        { label: "Total HT", value: totals.ht },
      ]}
    />
  );
}

/**
 * Commande sans facture émise. Le mot « Facture » n'y figure pas : il est
 * réservé à un document qui porte un vrai numéro.
 */
function OrderSummary({
  invoice,
  seller,
}: {
  invoice: InvoiceOrder;
  seller: Seller | null;
}) {
  const title = invoice.isSupplementOrder
    ? invoice.isPaid
      ? "Supplément payé"
      : "Supplément à payer"
    : invoice.isPaid
      ? "Commande payée"
      : "Bon de commande";
  const meta = [
    { label: "Commande", value: String(invoice.id) },
    ...(invoice.parentOrderId
      ? [{ label: "Commande d'origine", value: String(invoice.parentOrderId) }]
      : []),
    { label: "Date de commande", value: frDate(invoice.date) },
    ...(invoice.isPaid && invoice.datePay
      ? [{ label: "Date de paiement", value: frDate(invoice.datePay) }]
      : []),
  ];
  return (
    <BillingDocumentSheet
      title={title}
      meta={meta}
      seller={seller}
      parties={[
        {
          title: "Adresse de facturation",
          lines: addressLines(invoice.billingAddress),
        },
        {
          title: "Adresse de livraison",
          lines: addressLines(invoice.deliveryAddress),
        },
      ]}
      lines={invoice.lines.map((line) => ({
        label: line.productName,
        quantity: String(line.quantity),
        unitTtc: formatPrice(line.unitPriceTTC),
        totalTtc: formatPrice(line.totalPriceTTC),
      }))}
      before={
        invoice.hasAmountDetail
          ? [
              {
                label: "Sous-total articles",
                value: formatPrice(invoice.amountTTC),
              },
              {
                label: "Frais de port",
                value: formatPrice(invoice.shippingFeeTTC),
              },
              ...(invoice.depositTTC > 0
                ? [
                    {
                      label: "Consignes",
                      value: formatPrice(invoice.depositTTC),
                    },
                  ]
                : []),
            ]
          : []
      }
      totalTtc={formatPrice(invoice.totalTTC)}
    />
  );
}

export default function OrderInvoice() {
  const { invoice, seller, documents, document, unavailable } =
    useLoaderData<typeof loader>();
  const [paymentMethod, setPaymentMethod] = useState<"PAYBOX" | "PAYPAL">(
    "PAYBOX",
  );
  const pdfHref =
    document &&
    `/api/orders/${encodeURIComponent(invoice.id)}/${
      document.kind === "invoice"
        ? "invoice"
        : `credit-notes/${document.number}`
    }.pdf`;

  return (
    <div className="container-fluid invoice-page bg-white">
      <div className="mx-auto max-w-4xl space-y-8 px-4 py-8 sm:p-8">
        {documents.length > 1 && (
          <nav aria-label="Documents de la commande" className="no-print">
            <ul className="flex flex-wrap gap-2 text-sm">
              {documents.map((d) => (
                <li key={d.number}>
                  <Link
                    to={`?document=${d.number}`}
                    aria-current={
                      d.number === document?.number ? "page" : undefined
                    }
                    className="inline-flex min-h-11 items-center rounded-lg border border-border px-4 aria-[current=page]:bg-muted aria-[current=page]:font-semibold"
                  >
                    {d.title} {d.number}
                  </Link>
                </li>
              ))}
            </ul>
          </nav>
        )}

        {document ? (
          <IssuedDocument document={document} />
        ) : (
          <OrderSummary invoice={invoice} seller={seller} />
        )}

        {unavailable && (
          <Alert intent="warning">
            <p>
              Les documents comptables de cette commande sont momentanément
              indisponibles. Réessayez dans quelques minutes.
            </p>
          </Alert>
        )}

        {/* Section paiement (uniquement pour suppléments non payés) */}
        {invoice.isSupplementOrder && !invoice.isPaid && (
          <div className="no-print space-y-6">
            <fieldset className="grid gap-4 sm:grid-cols-2">
              <legend className="mb-3 font-semibold">Moyen de paiement</legend>
              {(
                [
                  ["PAYBOX", "Carte bancaire"],
                  ["PAYPAL", "PayPal"],
                ] as const
              ).map(([value, label]) => (
                <label
                  key={value}
                  className="flex min-h-11 cursor-pointer items-center gap-3 rounded-lg border border-border p-4 has-[:checked]:border-primary"
                >
                  <input
                    type="radio"
                    name="paymethod"
                    value={value}
                    checked={paymentMethod === value}
                    onChange={() => setPaymentMethod(value)}
                    className="h-4 w-4"
                  />
                  {label}
                </label>
              ))}
            </fieldset>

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

        {/* Message si déjà payé ; une facture porte déjà son règlement */}
        {!document && invoice.isPaid && (
          <Alert intent="success">
            <p>
              {invoice.datePay
                ? `✓ Cette commande a été payée le ${frDate(invoice.datePay)}`
                : "✓ Cette commande a été payée"}
            </p>
          </Alert>
        )}

        {/* Boutons d'action */}
        <div className="no-print flex flex-col justify-center gap-3 sm:flex-row">
          {pdfHref && document && (
            <Button asChild>
              <a href={pdfHref} download>
                {document.kind === "invoice"
                  ? "Télécharger la facture (PDF)"
                  : "Télécharger l'avoir (PDF)"}
              </a>
            </Button>
          )}
          <Button variant="outline" onClick={() => window.print()}>
            Imprimer
          </Button>
          <Button asChild variant="outline">
            <Link to={`/account/orders/${invoice.id}`}>
              Retour à la commande
            </Link>
          </Button>
        </div>
      </div>

      {/* Impression : la feuille seule. Le bandeau, le pied de page et les
          éléments flottants viennent de la racine du site, hors de cette route :
          tout ce qui ne contient pas la page est masqué. */}
      <style>{`
        @page {
          size: A4;
          margin: 12mm;
        }
        @media print {
          .no-print,
          body *:not(.invoice-page, .invoice-page *, :has(.invoice-page)) {
            display: none !important;
          }
          body,
          body :has(.invoice-page) {
            background: white !important;
            min-height: 0 !important;
          }
          .invoice-page {
            max-width: 100% !important;
            padding: 0 !important;
          }
          .invoice-page > div {
            max-width: none !important;
            padding: 0 !important;
          }
          .invoice-page tr,
          .invoice-page dl {
            break-inside: avoid;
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
