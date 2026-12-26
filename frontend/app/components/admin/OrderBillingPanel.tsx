/**
 * Mandat BM — panneau « Encaissement et facture » de la fiche commande admin.
 *
 * PRÊT À BRANCHER, NON BRANCHÉ : à poser dans
 * `frontend/app/routes/commercial.orders.$orderId.tsx` (hors périmètre du
 * mandat) par `<OrderBillingPanel orderId={order.ord_id} />`.
 *
 * Il appelle directement les routes admin (même origine, cookie de session) :
 * - GET  /api/admin/orders/:id/billing                 état (canMarkPaid)
 * - POST /api/admin/orders/:id/billing/reduction       moins cher (canMarkPaid)
 * - POST /api/admin/orders/:id/billing/supplement      plus cher (canCreateOrders)
 * - POST /api/admin/orders/:id/billing/capture-state   saisie Verifone (canMarkPaid)
 * - POST /api/admin/orders/:id/billing/issue-invoice   nouvelle tentative (canShip)
 * - GET  /api/admin/orders/:id/billing/invoice.pdf     PDF
 * - POST /api/admin/orders/:id/billing/credit-notes    avoir (canRefund)
 * - GET  /api/admin/orders/:id/billing/credit-notes/F….pdf   PDF de l'avoir
 *
 * Toutes les règles sont dans OrderBillingService ; le panneau n'en recopie
 * aucune et affiche les refus du backend tels quels. Drapeau
 * ORDER_BILLING_ENABLED éteint ⇒ 403 ⇒ message « facturation non activée ».
 * Aucun encaissement ni remboursement n'est déclenché d'ici : l'état saisi est
 * celui lu par Marwane dans le back-office Verifone.
 */
import {
  useCallback,
  useEffect,
  useRef,
  useState,
  type FormEvent,
} from "react";

import {
  CANCEL_ORIGINS,
  REASON_NOTICE,
  type CancelOrigin,
} from "~/components/orders/OrderCancelOriginField";
import { Button } from "~/components/ui/button";

export interface OrderBilling {
  orderId: string;
  paid: boolean;
  shippedAt: string | null;
  totalTtc: string;
  expectedCaptureTtc: string;
  capture: {
    ocs_state: string;
    ocs_captured_amount_cents: number | null;
    ocs_source: string;
    ocs_checked_at?: string | null;
  } | null;
  /** Complément BM n° 2 : paiement annulé ou remboursé ⇒ ne pas expédier. */
  paymentVoid: { state: string; label: string } | null;
  adjustments: Array<{
    opa_kind: "reduction" | "supplement";
    opa_amount_ttc_cents: number;
    opa_reason: string;
    opa_supplement_ord_id?: string | null;
  }>;
  supplements: Array<{
    orderId: string;
    totalTtc: string;
    paid: boolean;
    cancelled: boolean;
  }>;
  invoice: {
    number: string;
    date: string | null;
    totalTtc: string;
    /** Ce qu'aucun avoir ne couvre encore. */
    remainingTtc: string;
    lines: Array<{
      id: string;
      label: string;
      unitTtc: string;
      remainingQuantity: number;
    }>;
  } | null;
  creditNotes: Array<{
    number: string;
    date: string | null;
    totalTtc: string;
    reason: string;
  }>;
}

const STATES: Array<[string, string]> = [
  ["authorized", "Autorisée, non encaissée"],
  ["captured", "Encaissée"],
  ["cancelled", "Annulée chez Verifone"],
  ["refunded", "Remboursée"],
];

/** Moyen lu dans Verifone : le site ne distingue pas carte et PayPal. */
const MEANS: Array<[string, string]> = [
  ["", "Non relevé (la facture ne le dira pas)"],
  ["card", "Carte bancaire"],
  ["paypal", "PayPal"],
];
const REFUND_MEANS: Array<[string, string]> = [
  ["card", "Sur la carte bancaire"],
  ["paypal", "Sur le compte PayPal"],
  ["transfer", "Par virement"],
];

const euros = (text: string | number) =>
  `${Number(text).toFixed(2).replace(".", ",")} €`;
const eurosFromCents = (cents: number) => euros(cents / 100);

async function readError(res: Response): Promise<string> {
  if (res.status === 403) {
    return "Facturation non activée ou droit manquant.";
  }
  try {
    const body = await res.json();
    const m = body?.message;
    if (typeof m === "string") return m;
    if (Array.isArray(m)) {
      return m.map((i) => (typeof i === "string" ? i : i?.message)).join(" ; ");
    }
  } catch {
    /* corps illisible : statut seul */
  }
  return `Erreur ${res.status}`;
}

export function OrderBillingPanel({ orderId }: { orderId: string }) {
  const base = `/api/admin/orders/${encodeURIComponent(orderId)}/billing`;
  const [billing, setBilling] = useState<OrderBilling | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [notice, setNotice] = useState<string | null>(null);
  const noticeRef = useRef<HTMLParagraphElement>(null);
  const [busy, setBusy] = useState(false);
  const [captureState, setCaptureState] = useState("captured");
  const [cancelOrigin, setCancelOrigin] = useState<CancelOrigin>("");
  // Une clé par avoir demandé, gardée tant qu'il n'est pas confirmé : renvoyer
  // le formulaire après une coupure rend le même avoir, jamais un second.
  const [creditKey, setCreditKey] = useState(() => crypto.randomUUID());

  const load = useCallback(async () => {
    const res = await fetch(base, { credentials: "same-origin" });
    if (!res.ok) {
      setError(await readError(res));
      return;
    }
    setBilling((await res.json()) as OrderBilling);
  }, [base]);

  useEffect(() => {
    void load();
  }, [load]);

  // Sur mobile, le formulaire est un écran plus bas que ce message, qui dit si
  // le mail est parti : il est amené à l'écran.
  useEffect(() => {
    if (notice) noticeRef.current?.scrollIntoView?.({ block: "center" });
  }, [notice]);

  async function post(path: string, body: unknown, done: (r: any) => string) {
    setBusy(true);
    setError(null);
    setNotice(null);
    try {
      const res = await fetch(`${base}/${path}`, {
        method: "POST",
        credentials: "same-origin",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(body),
      });
      if (!res.ok) {
        setError(await readError(res));
        return;
      }
      setNotice(done(await res.json()));
      if (path === "credit-notes") setCreditKey(crypto.randomUUID());
      await load();
    } catch {
      setError(
        "Réponse non reçue : la demande a pu être enregistrée. Rechargez la page avant de recommencer.",
      );
    } finally {
      setBusy(false);
    }
  }

  function fields(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    return Object.fromEntries(new FormData(e.currentTarget)) as Record<
      string,
      string
    >;
  }

  // Paiement annulé ou remboursé : facture, réduction et supplément fermés,
  // motif affiché. La saisie de l'état reste ouverte pour le corriger.
  const voided = billing?.paymentVoid ?? null;
  const locked = busy || voided !== null;

  const invoiceIssue = (r: any): string => {
    const inv = r?.invoice ?? r;
    if (inv?.issued) {
      return `Facture ${inv.invoiceNumber} émise (mail : ${inv.mail}).`;
    }
    return inv?.reason ? `Facture en attente : ${inv.reason}` : "Enregistré.";
  };

  return (
    <section
      aria-label="Encaissement et facture"
      className="space-y-4 rounded-lg border p-4"
    >
      <h2 className="text-lg font-semibold">Encaissement et facture</h2>

      {error && (
        <p role="alert" className="text-sm text-red-700">
          {error}
        </p>
      )}
      {notice && (
        <p ref={noticeRef} role="status" className="text-sm text-green-700">
          {notice}
        </p>
      )}

      {billing && (
        <>
          {voided && (
            <p
              role="alert"
              data-testid="payment-void"
              className="rounded border border-red-300 bg-red-50 p-2 text-sm font-semibold text-red-800"
            >
              {voided.label} : expédition, facture, réduction et supplément
              désactivés.
            </p>
          )}
          <dl className="grid grid-cols-2 gap-x-4 gap-y-1 text-sm">
            <dt>Total payé</dt>
            <dd>{euros(billing.totalTtc)}</dd>
            <dt>Montant à encaisser</dt>
            <dd data-testid="expected-capture">
              {euros(billing.expectedCaptureTtc)}
            </dd>
            <dt>État Verifone (saisi)</dt>
            <dd data-testid="capture-state">
              {billing.capture
                ? `${STATES.find(([k]) => k === billing.capture!.ocs_state)?.[1] ?? billing.capture.ocs_state}${
                    billing.capture.ocs_captured_amount_cents != null
                      ? ` — ${eurosFromCents(billing.capture.ocs_captured_amount_cents)}`
                      : ""
                  }`
                : "Non renseigné"}
            </dd>
            <dt>Expédition</dt>
            <dd>
              {billing.shippedAt
                ? new Date(billing.shippedAt).toLocaleDateString("fr-FR")
                : "Non expédiée"}
            </dd>
          </dl>

          {billing.adjustments.length > 0 && (
            <ul aria-label="Ajustements" className="list-disc pl-5 text-sm">
              {billing.adjustments.map((a, i) => (
                <li key={i}>
                  {a.opa_kind === "reduction" ? "Réduction" : "Supplément"}{" "}
                  {eurosFromCents(a.opa_amount_ttc_cents)} — {a.opa_reason}
                  {a.opa_supplement_ord_id
                    ? ` (commande ${a.opa_supplement_ord_id})`
                    : ""}
                </li>
              ))}
            </ul>
          )}

          {billing.supplements.length > 0 && (
            <ul aria-label="Suppléments" className="text-sm">
              {billing.supplements.map((s) => (
                <li key={s.orderId}>
                  {s.orderId} : {euros(s.totalTtc)} —{" "}
                  {s.cancelled
                    ? "annulé"
                    : s.paid
                      ? "payé"
                      : "en attente du client"}
                </li>
              ))}
            </ul>
          )}

          {billing.invoice ? (
            <p className="text-sm">
              Facture <strong>{billing.invoice.number}</strong> (
              {euros(billing.invoice.totalTtc)}) —{" "}
              <a className="underline" href={`${base}/invoice.pdf`} download>
                PDF
              </a>
            </p>
          ) : (
            <p className="text-sm text-muted-foreground">
              Facture : émise automatiquement une fois la commande expédiée et
              l'encaissement confirmé.
            </p>
          )}

          {!billing.invoice && (
            <div className="grid gap-4 md:grid-cols-3">
              <form
                aria-label="Moins cher"
                className="space-y-2"
                onSubmit={(e) => {
                  const f = fields(e);
                  void post(
                    "reduction",
                    { amountTtc: f.amountTtc, reason: f.reason },
                    (r) =>
                      `Réduction enregistrée : encaisser ${euros(r.amountToCaptureTtc)} dans Verifone.`,
                  );
                }}
              >
                <h3 className="font-medium">Moins cher</h3>
                <input
                  name="amountTtc"
                  aria-label="Réduction TTC (€)"
                  required
                  className="w-full rounded border px-2 py-1"
                />
                <input
                  name="reason"
                  aria-label="Motif de la réduction"
                  required
                  minLength={3}
                  maxLength={500}
                  className="w-full rounded border px-2 py-1"
                />
                <Button
                  type="submit"
                  size="sm"
                  disabled={locked}
                  title={voided?.label}
                >
                  Enregistrer la réduction
                </Button>
              </form>

              <form
                aria-label="Plus cher"
                className="space-y-2"
                onSubmit={(e) => {
                  const f = fields(e);
                  void post(
                    "supplement",
                    { amountTtc: f.amountTtc, reason: f.reason },
                    (r) =>
                      `Supplément ${r.supplementOrderId} créé, lien envoyé au client (mail : ${r.mail}).`,
                  );
                }}
              >
                <h3 className="font-medium">Plus cher</h3>
                <input
                  name="amountTtc"
                  aria-label="Supplément TTC (€)"
                  required
                  className="w-full rounded border px-2 py-1"
                />
                <input
                  name="reason"
                  aria-label="Motif du supplément"
                  required
                  minLength={3}
                  maxLength={500}
                  className="w-full rounded border px-2 py-1"
                />
                <Button
                  type="submit"
                  size="sm"
                  disabled={locked}
                  title={voided?.label}
                >
                  Envoyer le lien de supplément
                </Button>
              </form>

              <form
                aria-label="État Verifone"
                className="space-y-2"
                onSubmit={(e) => {
                  const f = fields(e);
                  void post(
                    "capture-state",
                    f.state === "captured"
                      ? {
                          state: f.state,
                          capturedAmountTtc: f.capturedAmountTtc,
                          ...(f.paymentMeans
                            ? { paymentMeans: f.paymentMeans }
                            : {}),
                        }
                      : {
                          state: f.state,
                          ...(f.state === "refunded" && f.refundedAmountTtc
                            ? { refundedAmountTtc: f.refundedAmountTtc }
                            : {}),
                          ...(f.origin && f.state !== "authorized"
                            ? { origin: f.origin }
                            : {}),
                          ...(f.reason && f.state !== "authorized"
                            ? { reason: f.reason }
                            : {}),
                        },
                    // Le backend dit ce qu'est devenu le mail au client.
                    (r) =>
                      r.customerMail
                        ? `État enregistré. ${r.customerMail.text}`
                        : invoiceIssue(r),
                  );
                }}
              >
                <h3 className="font-medium">État Verifone lu</h3>
                <select
                  name="state"
                  aria-label="État Verifone"
                  className="w-full rounded border px-2 py-1"
                  value={captureState}
                  onChange={(e) => setCaptureState(e.target.value)}
                >
                  {STATES.map(([k, l]) => (
                    <option key={k} value={k}>
                      {l}
                    </option>
                  ))}
                </select>
                <input
                  name="capturedAmountTtc"
                  aria-label="Montant encaissé TTC (€)"
                  className="w-full rounded border px-2 py-1"
                />
                <select
                  name="paymentMeans"
                  aria-label="Moyen de paiement"
                  className="w-full rounded border px-2 py-1"
                  defaultValue=""
                >
                  {MEANS.map(([k, l]) => (
                    <option key={k} value={k}>
                      {l}
                    </option>
                  ))}
                </select>
                <input
                  name="refundedAmountTtc"
                  aria-label="Montant remboursé TTC (€)"
                  placeholder="Montant remboursé, si « Remboursée »"
                  className="w-full rounded border px-2 py-1"
                />
                <select
                  name="origin"
                  aria-label="Origine de l'annulation"
                  className="w-full rounded border px-2 py-1"
                  value={cancelOrigin}
                  onChange={(e) =>
                    setCancelOrigin(e.target.value as CancelOrigin)
                  }
                >
                  <option value="">
                    Origine de l'annulation (sans choix, aucun mail au client)
                  </option>
                  {CANCEL_ORIGINS.map(([k, l]) => (
                    <option key={k} value={k}>
                      {l}
                    </option>
                  ))}
                </select>
                <input
                  name="reason"
                  aria-label="Motif de l'annulation"
                  placeholder="Motif (facultatif)"
                  maxLength={200}
                  className="w-full rounded border px-2 py-1"
                />
                {cancelOrigin &&
                  (captureState === "cancelled" ||
                    captureState === "refunded") && (
                    <p className="text-sm text-muted-foreground">
                      {REASON_NOTICE[cancelOrigin]}
                    </p>
                  )}
                <Button type="submit" size="sm" disabled={busy}>
                  Enregistrer l'état
                </Button>
              </form>
            </div>
          )}

          {billing.creditNotes.length > 0 && (
            <ul aria-label="Avoirs" className="text-sm">
              {billing.creditNotes.map((c) => (
                <li key={c.number}>
                  Avoir <strong>{c.number}</strong> ({euros(c.totalTtc)}) —{" "}
                  {c.reason} —{" "}
                  <a
                    className="underline"
                    href={`${base}/credit-notes/${c.number}.pdf`}
                    download
                  >
                    PDF
                  </a>
                </li>
              ))}
            </ul>
          )}

          {billing.invoice && Number(billing.invoice.remainingTtc) > 0 && (
            <form
              aria-label="Avoir"
              className="space-y-2"
              onSubmit={(e) => {
                const f = fields(e);
                const lines = billing
                  .invoice!.lines.map((l) => ({
                    lineId: l.id,
                    quantity: Number(f[l.id] || 0),
                  }))
                  .filter((l) => l.quantity > 0);
                void post(
                  "credit-notes",
                  {
                    idempotencyKey: creditKey,
                    lines: f.scope === "all" ? "all" : lines,
                    reason: f.reason,
                    refundedOn: f.refundedOn,
                    refundMeans: f.refundMeans,
                  },
                  (r) => `Avoir ${r.number} émis : ${euros(r.totalTtc)}.`,
                );
              }}
            >
              <h3 className="font-medium">Émettre un avoir</h3>
              <p className="text-sm text-muted-foreground">
                Reste sur la facture : {euros(billing.invoice.remainingTtc)}. Le
                remboursement se fait à part, avant l'avoir. Un avoir émis ne se
                modifie pas.
              </p>
              <select
                name="scope"
                aria-label="Étendue de l'avoir"
                className="w-full rounded border px-2 py-1"
                defaultValue="lines"
              >
                <option value="lines">Partiel : quantités ci-dessous</option>
                <option value="all">Total : tout ce qui reste</option>
              </select>
              {billing.invoice.lines
                .filter((l) => l.remainingQuantity > 0)
                .map((l) => (
                  <label
                    key={l.id}
                    className="flex items-center justify-between gap-4 text-sm"
                  >
                    <span>
                      {l.label} ({euros(l.unitTtc)})
                    </span>
                    <input
                      type="number"
                      name={l.id}
                      min={0}
                      max={l.remainingQuantity}
                      defaultValue={0}
                      className="w-20 rounded border px-2 py-1"
                    />
                  </label>
                ))}
              <input
                name="reason"
                aria-label="Motif de l'avoir"
                placeholder="Motif, écrit sur l'avoir"
                required
                minLength={3}
                maxLength={200}
                className="w-full rounded border px-2 py-1"
              />
              <input
                type="date"
                name="refundedOn"
                aria-label="Date du remboursement"
                required
                className="w-full rounded border px-2 py-1"
              />
              <select
                name="refundMeans"
                aria-label="Moyen du remboursement"
                className="w-full rounded border px-2 py-1"
                defaultValue="card"
              >
                {REFUND_MEANS.map(([k, l]) => (
                  <option key={k} value={k}>
                    {l}
                  </option>
                ))}
              </select>
              <Button type="submit" size="sm" disabled={busy}>
                Émettre l'avoir
              </Button>
            </form>
          )}

          {!billing.invoice && billing.shippedAt && (
            <Button
              type="button"
              size="sm"
              variant="outline"
              disabled={locked}
              title={voided?.label}
              onClick={() => void post("issue-invoice", {}, invoiceIssue)}
            >
              Réessayer l'émission de la facture
            </Button>
          )}
        </>
      )}
    </section>
  );
}
