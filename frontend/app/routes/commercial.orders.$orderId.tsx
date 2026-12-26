/**
 * Page detail commande - Interface Commerciale
 * Reutilise la meme logique que admin.orders.$orderId
 * mais avec auth level >= 3 et navigation /commercial
 */

import {
  ArrowLeft,
  CheckCircle,
  Copy,
  CreditCard,
  Mail,
  MapPin,
  Phone,
  ShoppingCart,
  Truck,
  User,
  XCircle,
} from "lucide-react";
import { useEffect, useState } from "react";
import {
  type ActionFunctionArgs,
  type LoaderFunctionArgs,
  data,
  Link,
  useFetcher,
  useLoaderData,
} from "react-router";
import { toast } from "sonner";

import { OrderCustomerMailPanel } from "~/components/admin/OrderCustomerMailPanel";
import { OrderLineSupplierPanel } from "~/components/admin/OrderLineSupplierPanel";
import { SupplierOrderPreparationPanel } from "~/components/admin/SupplierOrderPreparationPanel";
import {
  OrderCancelOriginField,
  type CancelOrigin,
} from "~/components/orders/OrderCancelOriginField";
import {
  paymentVoidUnavailableText,
  readPaymentVoid,
  type PaymentVoidRead,
} from "~/components/orders/payment-void";
import { Badge } from "~/components/ui/badge";
import { Button } from "~/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "~/components/ui/card";
import { Separator } from "~/components/ui/separator";
import { logger } from "~/utils/logger";
import { getOptionalUser } from "../auth/unified.server";
import {
  formatDate,
  formatDateTime,
  formatPrice,
  getPaymentBadgeColor,
  getPaymentLabel,
  getPaymentMethodInfo,
  getStatusBadgeColor,
  getStatusLabel,
} from "../utils/orders.utils";

export const meta = () => [
  { title: "Detail Commande | Commercial" },
  { name: "robots", content: "noindex, nofollow" },
];

// Types
interface AddressSnapshot {
  firstName?: string;
  lastName?: string;
  address?: string;
  addressLine2?: string;
  city?: string;
  zipCode?: string;
  country?: string;
  phone?: string;
}

// LOADER
export const loader = async ({
  request,
  context,
  params,
}: LoaderFunctionArgs) => {
  const user = await getOptionalUser({ context });
  if (!user || !user.level || user.level < 3) {
    throw new Response("Acces refuse", { status: 403 });
  }

  const orderId = params.orderId;
  if (!orderId) throw new Response("ID manquant", { status: 400 });

  try {
    const cookie = request.headers.get("Cookie") || "";
    const res = await fetch(
      `http://127.0.0.1:3000/api/legacy-orders/${orderId}`,
      {
        headers: { Cookie: cookie },
      },
    );
    if (!res.ok) throw new Response("Commande introuvable", { status: 404 });

    const result = await res.json();
    if (!result.success || !result.data)
      throw new Response("Commande introuvable", { status: 404 });

    // Complément BM n° 2 : paiement annulé ou remboursé dans Paybox.
    let paymentVoid: PaymentVoidRead;
    try {
      paymentVoid = await readPaymentVoid(
        await fetch(
          `http://127.0.0.1:3000/api/admin/orders/${encodeURIComponent(orderId)}/billing/payment-void`,
          { headers: { Cookie: cookie } },
        ),
      );
    } catch (e) {
      logger.error("Lecture de l'état d'encaissement impossible:", e);
      paymentVoid = { status: "unavailable", httpStatus: null };
    }

    return { order: result.data, paymentVoid };
  } catch (error) {
    if (error instanceof Response) throw error;
    logger.error("Erreur chargement commande:", error);
    throw new Response("Erreur serveur", { status: 500 });
  }
};

// ACTION
export const action = async ({
  request,
  context,
  params,
}: ActionFunctionArgs) => {
  const user = await getOptionalUser({ context });
  if (!user || !user.level || user.level < 3) {
    return data({ error: "Acces refuse" }, { status: 403 });
  }

  const orderId = params.orderId;
  const formData = await request.formData();
  const intent = formData.get("intent") as string;
  const cookie = request.headers.get("Cookie") || "";

  try {
    let apiUrl = "";
    let method = "POST";
    let body: string | undefined;

    switch (intent) {
      case "markPaid":
        apiUrl = `http://127.0.0.1:3000/api/admin/orders/${orderId}/confirm-payment`;
        break;
      case "ship":
        apiUrl = `http://127.0.0.1:3000/api/admin/orders/${orderId}/ship`;
        body = JSON.stringify({
          trackingNumber: formData.get("trackingNumber"),
        });
        break;
      case "cancel":
        apiUrl = `http://127.0.0.1:3000/api/admin/orders/${orderId}/cancel`;
        body = JSON.stringify({
          reason: formData.get("reason"),
          origin: formData.get("origin") || undefined,
        });
        break;
      case "deliver":
        apiUrl = `http://127.0.0.1:3000/api/admin/orders/${orderId}/deliver`;
        break;
      default:
        return data({ error: "Action inconnue" }, { status: 400 });
    }

    const headers: Record<string, string> = { Cookie: cookie };
    if (body) headers["Content-Type"] = "application/json";

    const res = await fetch(apiUrl, { method, headers, body });
    if (!res.ok) {
      const err = await res.json().catch(() => ({ message: "Erreur" }));
      return data({ error: err.message || "Erreur" }, { status: 500 });
    }

    const payload = await res.json().catch(() => null);
    return {
      success: true,
      cancelledOrderId: intent === "cancel" ? orderId : null,
      noMailSent: payload?.customerMail?.status === "not-sent",
      message:
        typeof payload?.message === "string"
          ? payload.message
          : `Action "${intent}" executee`,
    };
  } catch {
    return data({ error: "Erreur serveur" }, { status: 500 });
  }
};

// Helpers
function AddressBlock({
  addr,
  title,
}: {
  addr?: AddressSnapshot;
  title: string;
}) {
  if (!addr) return null;
  const name = [addr.firstName, addr.lastName].filter(Boolean).join(" ");
  const line2 = [addr.zipCode, addr.city].filter(Boolean).join(" ");
  return (
    <div>
      <h4 className="text-sm font-medium text-muted-foreground mb-2">
        {title}
      </h4>
      <div className="space-y-1 text-sm">
        {name && <p className="font-medium">{name}</p>}
        {addr.address && <p>{addr.address}</p>}
        {addr.addressLine2 && <p>{addr.addressLine2}</p>}
        {line2 && <p>{line2}</p>}
        {addr.phone && (
          <p className="flex items-center gap-1.5 text-muted-foreground mt-2">
            <Phone className="w-3.5 h-3.5" />
            {addr.phone}
          </p>
        )}
      </div>
    </div>
  );
}

// PAGE
export default function CommercialOrderDetailPage() {
  const { order, paymentVoid } = useLoaderData<typeof loader>();
  const fetcher = useFetcher<{
    success?: boolean;
    cancelledOrderId?: string | null;
    noMailSent?: boolean;
    message?: string;
    error?: string;
  }>();
  const [trackingInput, setTrackingInput] = useState("");
  const [cancelReason, setCancelReason] = useState("");
  const [showShipForm, setShowShipForm] = useState(false);
  const [showCancelForm, setShowCancelForm] = useState(false);

  const [cancelOrigin, setCancelOrigin] = useState<CancelOrigin>("");

  // Après une annulation, la fiche ouvre « Écrire au client » sur un texte à
  // relire, sauf si un mail est parti ou a pu partir.
  const [cancelled, setCancelled] = useState<{
    orderId: string;
    at: number;
    noMailSent: boolean;
  } | null>(null);
  useEffect(() => {
    if (fetcher.data?.success && fetcher.data.cancelledOrderId) {
      setCancelled({
        orderId: fetcher.data.cancelledOrderId,
        at: Date.now(),
        noMailSent: fetcher.data.noMailSent === true,
      });
      // Le message en haut de fiche est hors écran : la page descend jusqu'à
      // « Écrire au client », et sur mobile les actions sont en bas.
      toast.info(fetcher.data.message, {
        id: `annulation-${fetcher.data.cancelledOrderId}`,
        duration: 15_000,
      });
    }
  }, [fetcher.data]);

  const isSubmitting = fetcher.state !== "idle";
  const customer = order.customer;
  const customerName = customer
    ? `${customer.cst_fname || ""} ${customer.cst_name || ""}`.trim() ||
      "Client inconnu"
    : "Client inconnu";
  const postback = order.postback;
  const isPaid = order.ord_is_pay === "1";
  const isCancelled = order.ord_ords_id === "2";
  const voided = paymentVoid.status === "ok" ? paymentVoid.mark : null;

  const handleCopy = (text: string) => {
    navigator.clipboard.writeText(text);
    toast.success("Copie");
  };

  const handleAction = (intent: string, extraData?: Record<string, string>) => {
    fetcher.submit({ intent, ...extraData }, { method: "post" });
  };

  return (
    <div className="min-h-screen">
      <div className="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 py-6">
        {/* Back */}
        <Link
          to="/commercial/orders"
          className="inline-flex items-center gap-1.5 text-sm text-muted-foreground hover:text-foreground mb-4"
        >
          <ArrowLeft className="w-4 h-4" />
          Retour aux commandes
        </Link>

        {/* Header */}
        <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4 mb-6">
          <div>
            <div className="flex items-center gap-3">
              <h1 className="text-2xl font-bold">{order.ord_id}</h1>
              <button
                onClick={() => handleCopy(order.ord_id)}
                className="p-1 rounded hover:bg-muted"
              >
                <Copy className="w-4 h-4 text-muted-foreground" />
              </button>
            </div>
            <p className="text-sm text-muted-foreground mt-1">
              {formatDateTime(order.ord_date)}
            </p>
          </div>
          <div className="flex items-center gap-2 flex-wrap">
            <Badge className={getStatusBadgeColor(order.ord_ords_id)}>
              {getStatusLabel(order.ord_ords_id)}
            </Badge>
            <Badge className={getPaymentBadgeColor(order.ord_is_pay)}>
              {getPaymentLabel(order.ord_is_pay)}
            </Badge>
            {voided && (
              <Badge
                data-testid="payment-void-badge"
                className="bg-red-100 text-red-800 border-red-300"
              >
                {voided.label}
              </Badge>
            )}
            {postback?.status === "completed" && (
              <Badge className="bg-emerald-100 text-emerald-800 border-emerald-200">
                Paybox OK
              </Badge>
            )}
          </div>
        </div>

        {paymentVoid.status === "unavailable" && (
          <div
            role="alert"
            className="mb-4 p-3 bg-amber-50 text-amber-900 rounded-lg text-sm"
          >
            {paymentVoidUnavailableText(paymentVoid.httpStatus)}
          </div>
        )}

        {/* Feedback */}
        {fetcher.data?.error && (
          <div className="mb-4 p-3 bg-destructive/10 text-destructive rounded-lg text-sm">
            {fetcher.data.error}
          </div>
        )}
        {fetcher.data?.success && (
          <div className="mb-4 p-3 bg-green-50 text-green-800 rounded-lg text-sm">
            {fetcher.data.message}
          </div>
        )}

        <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
          {/* LEFT */}
          <div className="lg:col-span-2 space-y-6">
            {/* Lignes */}
            <Card>
              <CardHeader className="pb-3">
                <CardTitle className="flex items-center gap-2 text-base">
                  <ShoppingCart className="w-5 h-5" />
                  Produits ({order.orderLines?.length || 0})
                </CardTitle>
              </CardHeader>
              <CardContent>
                {order.orderLines && order.orderLines.length > 0 ? (
                  <div className="overflow-x-auto">
                    <table className="w-full text-sm">
                      <thead>
                        <tr className="border-b text-left text-muted-foreground">
                          <th className="pb-2 pr-4 font-medium">Produit</th>
                          <th className="pb-2 pr-4 font-medium">Ref</th>
                          <th className="pb-2 pr-4 font-medium">Marque</th>
                          <th className="pb-2 pr-4 text-center font-medium">
                            Qte
                          </th>
                          <th className="pb-2 pr-4 text-right font-medium">
                            Prix unit.
                          </th>
                          <th className="pb-2 text-right font-medium">Total</th>
                        </tr>
                      </thead>
                      <tbody>
                        {order.orderLines.map((line: any) => (
                          <tr
                            key={line.orl_id}
                            className="border-b last:border-0"
                          >
                            <td className="py-3 pr-4 font-medium">
                              {line.orl_pg_name || "—"}
                            </td>
                            <td className="py-3 pr-4">
                              <code className="text-xs bg-muted px-1.5 py-0.5 rounded">
                                {line.orl_art_ref || "—"}
                              </code>
                            </td>
                            <td className="py-3 pr-4 text-muted-foreground">
                              {line.orl_pm_name || "—"}
                            </td>
                            <td className="py-3 pr-4 text-center font-medium">
                              {line.orl_art_quantity || 1}
                            </td>
                            <td className="py-3 pr-4 text-right text-muted-foreground">
                              {formatPrice(line.orl_art_price_sell_unit_ttc)}
                            </td>
                            <td className="py-3 text-right font-semibold">
                              {formatPrice(line.orl_art_price_sell_ttc)}
                            </td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                ) : (
                  <p className="text-muted-foreground text-sm py-4">
                    Aucune ligne
                  </p>
                )}

                {/* Décision 50 + mandat BK : fournisseur par ligne, commande
                    fournisseur préparée en mode essai (jamais envoyée) */}
                {order.orderLines && order.orderLines.length > 0 && (
                  <div className="mt-4 space-y-2">
                    <p className="text-sm font-medium">Fournisseur par ligne</p>
                    {order.orderLines.map((line: any) => (
                      <div key={`spl-${line.orl_id}`}>
                        <OrderLineSupplierPanel
                          orderId={String(order.ord_id)}
                          lineId={String(line.orl_id)}
                          label={
                            [line.orl_pm_name, line.orl_art_ref]
                              .filter(Boolean)
                              .join(" ") || String(line.orl_id)
                          }
                        />
                        <SupplierOrderPreparationPanel
                          orderId={String(order.ord_id)}
                          lineId={String(line.orl_id)}
                        />
                      </div>
                    ))}
                  </div>
                )}
                <Separator className="my-4" />
                <div className="space-y-2 max-w-xs ml-auto">
                  {order.ord_shipping_fee_ttc &&
                    parseFloat(order.ord_shipping_fee_ttc) > 0 && (
                      <div className="flex justify-between text-sm">
                        <span className="text-muted-foreground">
                          Frais de port
                        </span>
                        <span>{formatPrice(order.ord_shipping_fee_ttc)}</span>
                      </div>
                    )}
                  <Separator />
                  <div className="flex justify-between font-semibold text-base">
                    <span>Total TTC</span>
                    <span className="text-primary">
                      {formatPrice(order.ord_total_ttc)}
                    </span>
                  </div>
                </div>
              </CardContent>
            </Card>

            <OrderCustomerMailPanel
              orderId={order.ord_id}
              cancelledAt={
                cancelled && cancelled.orderId === order.ord_id
                  ? cancelled.at
                  : null
              }
              openAfterCancel={cancelled?.noMailSent === true}
            />

            {/* Adresses */}
            {(order.ord_billing_snapshot || order.ord_shipping_snapshot) && (
              <Card>
                <CardHeader className="pb-3">
                  <CardTitle className="flex items-center gap-2 text-base">
                    <MapPin className="w-5 h-5" />
                    Adresses
                  </CardTitle>
                </CardHeader>
                <CardContent>
                  <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <AddressBlock
                      addr={order.ord_billing_snapshot}
                      title="Facturation"
                    />
                    <AddressBlock
                      addr={order.ord_shipping_snapshot}
                      title="Livraison"
                    />
                  </div>
                </CardContent>
              </Card>
            )}
          </div>

          {/* RIGHT */}
          <div className="space-y-6">
            {/* Actions */}
            <Card>
              <CardHeader className="pb-3">
                <CardTitle className="text-base">Actions</CardTitle>
              </CardHeader>
              <CardContent className="space-y-3">
                {!isPaid && (
                  <Button
                    className="w-full justify-start"
                    variant="outline"
                    onClick={() => {
                      if (confirm("Marquer payee ?")) handleAction("markPaid");
                    }}
                    disabled={isSubmitting}
                  >
                    <CreditCard className="w-4 h-4 mr-2" />
                    Marquer payee
                  </Button>
                )}
                {voided ? (
                  <div className="space-y-1">
                    <Button
                      className="w-full justify-start"
                      variant="outline"
                      disabled
                      title={voided.label}
                    >
                      <Truck className="w-4 h-4 mr-2" />
                      Expedier
                    </Button>
                    <p
                      data-testid="ship-disabled-reason"
                      className="text-xs text-red-700"
                    >
                      {voided.label} : expédition et facture désactivées.
                    </p>
                  </div>
                ) : !showShipForm ? (
                  <Button
                    className="w-full justify-start"
                    variant="outline"
                    onClick={() => setShowShipForm(true)}
                    disabled={isSubmitting || isCancelled}
                  >
                    <Truck className="w-4 h-4 mr-2" />
                    Expedier
                  </Button>
                ) : (
                  <div className="space-y-2 p-3 bg-muted/50 rounded-lg">
                    <input
                      type="text"
                      placeholder="Numero de suivi..."
                      value={trackingInput}
                      onChange={(e) => setTrackingInput(e.target.value)}
                      className="w-full px-3 py-2 border rounded-md text-sm"
                    />
                    <div className="flex gap-2">
                      <Button
                        size="sm"
                        onClick={() => {
                          if (!trackingInput.trim()) {
                            toast.error("Numero requis");
                            return;
                          }
                          handleAction("ship", {
                            trackingNumber: trackingInput.trim(),
                          });
                          setShowShipForm(false);
                          setTrackingInput("");
                        }}
                        disabled={isSubmitting}
                      >
                        Confirmer
                      </Button>
                      <Button
                        size="sm"
                        variant="outline"
                        onClick={() => {
                          setShowShipForm(false);
                          setTrackingInput("");
                        }}
                      >
                        Annuler
                      </Button>
                    </div>
                  </div>
                )}
                <Button
                  className="w-full justify-start"
                  variant="outline"
                  onClick={() => {
                    if (confirm("Marquer livree ?")) handleAction("deliver");
                  }}
                  disabled={isSubmitting || isCancelled}
                >
                  <CheckCircle className="w-4 h-4 mr-2" />
                  Marquer livree
                </Button>
                <Separator />
                {!showCancelForm ? (
                  <Button
                    className="w-full justify-start text-destructive hover:text-destructive"
                    variant="outline"
                    onClick={() => setShowCancelForm(true)}
                    disabled={isSubmitting || isCancelled}
                  >
                    <XCircle className="w-4 h-4 mr-2" />
                    Annuler la commande
                  </Button>
                ) : (
                  <div className="space-y-2 p-3 bg-destructive/5 rounded-lg">
                    <textarea
                      placeholder="Raison..."
                      value={cancelReason}
                      onChange={(e) => setCancelReason(e.target.value)}
                      rows={3}
                      className="w-full px-3 py-2 border rounded-md text-sm resize-none"
                    />
                    <OrderCancelOriginField
                      value={cancelOrigin}
                      onChange={setCancelOrigin}
                      mailActive={paymentVoid.status === "ok"}
                    />
                    <div className="flex gap-2">
                      <Button
                        size="sm"
                        variant="destructive"
                        onClick={() => {
                          if (!cancelReason.trim()) {
                            toast.error("Raison requise");
                            return;
                          }
                          handleAction("cancel", {
                            reason: cancelReason.trim(),
                            origin: cancelOrigin,
                          });
                          setShowCancelForm(false);
                          setCancelReason("");
                          setCancelOrigin("");
                        }}
                        disabled={isSubmitting}
                      >
                        Confirmer
                      </Button>
                      <Button
                        size="sm"
                        variant="outline"
                        onClick={() => {
                          setShowCancelForm(false);
                          setCancelReason("");
                          setCancelOrigin("");
                        }}
                      >
                        Annuler
                      </Button>
                    </div>
                  </div>
                )}
              </CardContent>
            </Card>

            {/* Client */}
            <Card>
              <CardHeader className="pb-3">
                <CardTitle className="flex items-center gap-2 text-base">
                  <User className="w-5 h-5" />
                  Client
                </CardTitle>
              </CardHeader>
              <CardContent className="space-y-3">
                <p className="font-medium">{customerName}</p>
                {customer?.cst_mail && (
                  <a
                    href={`mailto:${customer.cst_mail}`}
                    className="text-sm text-blue-600 hover:underline flex items-center gap-1.5"
                  >
                    <Mail className="w-3.5 h-3.5" />
                    {customer.cst_mail}
                  </a>
                )}
                {(customer?.cst_tel || customer?.cst_gsm) && (
                  <p className="text-sm text-muted-foreground flex items-center gap-1.5">
                    <Phone className="w-3.5 h-3.5" />
                    {customer.cst_tel || customer.cst_gsm}
                  </p>
                )}
              </CardContent>
            </Card>

            {/* Paiement */}
            <Card>
              <CardHeader className="pb-3">
                <CardTitle className="flex items-center gap-2 text-base">
                  <CreditCard className="w-5 h-5" />
                  Paiement
                </CardTitle>
              </CardHeader>
              <CardContent className="space-y-2 text-sm">
                <div className="flex justify-between">
                  <span className="text-muted-foreground">Statut</span>
                  <Badge className={getPaymentBadgeColor(order.ord_is_pay)}>
                    {getPaymentLabel(order.ord_is_pay)}
                  </Badge>
                </div>
                {order.ord_date_pay && (
                  <div className="flex justify-between">
                    <span className="text-muted-foreground">Date</span>
                    <span>{formatDateTime(order.ord_date_pay)}</span>
                  </div>
                )}
                {postback && (
                  <>
                    <Separator className="my-2" />
                    <div className="flex justify-between">
                      <span className="text-muted-foreground">Gateway</span>
                      <Badge
                        className={
                          postback.status === "completed"
                            ? "bg-emerald-100 text-emerald-800"
                            : "bg-yellow-100 text-yellow-800"
                        }
                      >
                        {postback.status || "—"}
                      </Badge>
                    </div>
                    {postback.transactionid && (
                      <div className="flex justify-between items-center">
                        <span className="text-muted-foreground">
                          Transaction
                        </span>
                        <code className="text-xs bg-muted px-1.5 py-0.5 rounded">
                          {postback.transactionid}
                        </code>
                      </div>
                    )}
                    {postback.paymentmethod &&
                      (() => {
                        const pm = getPaymentMethodInfo(postback.paymentmethod);
                        return (
                          <div className="flex justify-between items-center">
                            <span className="text-muted-foreground">
                              Methode
                            </span>
                            <span
                              className={`text-xs px-2 py-0.5 rounded-full border font-medium ${pm.color}`}
                            >
                              {pm.label}
                            </span>
                          </div>
                        );
                      })()}
                  </>
                )}
                {!postback && isPaid && (
                  <p className="text-xs text-amber-600 bg-amber-50 p-2 rounded mt-2">
                    Paiement confirme manuellement
                  </p>
                )}
              </CardContent>
            </Card>

            {/* Expedition */}
            {order.ord_tracking && (
              <Card>
                <CardHeader className="pb-3">
                  <CardTitle className="flex items-center gap-2 text-base">
                    <Truck className="w-5 h-5" />
                    Expedition
                  </CardTitle>
                </CardHeader>
                <CardContent className="space-y-2 text-sm">
                  <div className="flex justify-between items-center">
                    <span className="text-muted-foreground">Suivi</span>
                    <code className="text-xs bg-muted px-1.5 py-0.5 rounded">
                      {order.ord_tracking}
                    </code>
                  </div>
                  {order.ord_date_ship && (
                    <div className="flex justify-between">
                      <span className="text-muted-foreground">Date</span>
                      <span>{formatDate(order.ord_date_ship)}</span>
                    </div>
                  )}
                </CardContent>
              </Card>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
