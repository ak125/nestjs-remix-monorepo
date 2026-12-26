/**
 * Mandat CG — bloc « Écrire au client » de la fiche commande
 * (`/commercial/orders/:orderId`).
 *
 * 1. Choisir un modèle, prérempli par le backend avec la commande ; le texte
 *    reste modifiable.
 * 2. « Voir l'aperçu » : le backend rend le mail final dans la mise en page
 *    commune, avec un jeton lié à ce texte. Toute modification du texte ou de
 *    la commande efface l'aperçu ; une réponse arrivée trop tard est ignorée.
 * 3. « Envoyer au client » : seulement après l'aperçu, d'un clic explicite.
 *    Le backend refuse un envoi sans jeton, ou différent de l'aperçu, et ne
 *    renvoie jamais deux fois le même aperçu.
 *
 * Routes (même origine, cookie de session, droit `canSendEmails`) :
 * - GET  /api/admin/orders/:id/customer-mail          modèles + historique
 * - POST /api/admin/orders/:id/customer-mail/preview  aperçu, rien n'est envoyé
 * - POST /api/admin/orders/:id/customer-mail          envoi + traces
 */
import { useCallback, useEffect, useRef, useState } from "react";

import { Button } from "~/components/ui/button";

interface CustomerMailTemplate {
  template: string;
  label: string;
  subject: string;
  body: string;
  /** Motif du blocage, ou null si le modèle est utilisable. */
  blockedReason: string | null;
}

interface CustomerMailHistoryEntry {
  msgId: string;
  sentAt: string | null;
  authorId: string | null;
  template: string | null;
  subject: string | null;
  delivery: string | null;
  content: string | null;
}

interface CustomerMailComposer {
  orderId: string;
  recipient: string | null;
  templates: CustomerMailTemplate[];
  /** Modèle à ouvrir après une annulation, choisi par le backend. */
  cancellationTemplate: string;
  history: CustomerMailHistoryEntry[] | null;
  historyError: string | null;
}

const PLACEHOLDER_MARK = "[À COMPLÉTER";

const DELIVERY_LABELS: Record<string, string> = {
  sent: "envoyé",
  "test-transport": "transport d'essai : rien n'est parti",
  unconfirmed: "résultat inconnu : à vérifier dans la boîte d'envoi",
};

async function readError(res: Response): Promise<string> {
  if (res.status === 403) return "Droit manquant pour écrire au client.";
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

/** Mails partis seuls (OrderEmailListener) : ils n'ont pas de modèle ici. */
const AUTOMATIC_LABELS: Record<string, string> = {
  "auto-cancelled-unpaid": "Automatique — commande annulée, jamais payée",
  "auto-payment-voided": "Automatique — paiement annulé, jamais débité",
  "auto-payment-refunded": "Automatique — remboursement",
};

export function OrderCustomerMailPanel({
  orderId,
  cancelledAt,
  openAfterCancel = true,
}: {
  orderId: string;
  /** Change après chaque « Annuler la commande » réussi : relit le bloc. */
  cancelledAt?: number | null;
  /** Vrai si aucun mail n'est parti : ouvre aussi le modèle d'annulation. */
  openAfterCancel?: boolean;
}) {
  const base = `/api/admin/orders/${encodeURIComponent(orderId)}/customer-mail`;
  const sectionRef = useRef<HTMLElement>(null);
  const previewRef = useRef<HTMLButtonElement>(null);
  const [composer, setComposer] = useState<CustomerMailComposer | null>(null);
  const [template, setTemplate] = useState<string>("");
  const [subject, setSubject] = useState("");
  const [body, setBody] = useState("");
  const [preview, setPreview] = useState<{
    html: string;
    complete: boolean;
    previewToken: string | null;
  } | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [notice, setNotice] = useState<string | null>(null);

  // Commande affichée et version du texte : une réponse demandée pour une autre
  // commande ou un autre texte est ignorée à son arrivée.
  const currentBase = useRef(base);
  const textVersion = useRef(0);
  const sending = useRef(false);
  const openedFor = useRef<number | null>(null);

  const fill = useCallback((key: string, source: CustomerMailComposer) => {
    const t = source.templates.find((x) => x.template === key);
    textVersion.current += 1;
    setTemplate(t ? key : "");
    setSubject(t?.subject ?? "");
    setBody(t?.body ?? "");
    setPreview(null);
  }, []);

  const load = useCallback(async () => {
    const res = await fetch(base, { credentials: "same-origin" });
    const failure = res.ok ? null : await readError(res);
    const data = res.ok ? ((await res.json()) as CustomerMailComposer) : null;
    if (currentBase.current !== base) return null;
    if (failure) setError(failure);
    if (data) setComposer(data);
    return data;
  }, [base]);

  const refresh = useCallback(async () => {
    try {
      return await load();
    } catch {
      if (currentBase.current === base) {
        setError("Modèles et historique illisibles : rechargez la page.");
      }
      return null;
    }
  }, [load, base]);

  useEffect(() => {
    currentBase.current = base;
    textVersion.current += 1;
    sending.current = false;
    setComposer(null);
    setTemplate("");
    setSubject("");
    setBody("");
    setPreview(null);
    setBusy(false);
    setError(null);
    setNotice(null);
    void refresh();
  }, [base, refresh]);

  // Après « Annuler la commande » : le backend relit l'état du paiement et dit
  // quel modèle ouvrir ; sans preuve, le sort du paiement reste à préciser.
  // Le bouton, désactivé le temps de la requête, a perdu le focus : il lui est
  // rendu, « Envoyer au client » est à la tabulation suivante.
  useEffect(() => {
    if (preview && !busy && document.activeElement === document.body) {
      previewRef.current?.focus({ preventScroll: true });
    }
  }, [preview, busy]);

  useEffect(() => {
    if (!cancelledAt || openedFor.current === cancelledAt) return;
    openedFor.current = cancelledAt;
    void refresh().then((data) => {
      if (!data || !openAfterCancel) return;
      fill(data.cancellationTemplate, data);
      sectionRef.current?.scrollIntoView?.({ behavior: "smooth" });
    });
  }, [cancelledAt, openAfterCancel, refresh, fill]);

  function choose(key: string) {
    if (composer) fill(key, composer);
    setNotice(null);
    setError(null);
  }

  function edit(setter: (v: string) => void) {
    return (e: { target: { value: string } }) => {
      textVersion.current += 1;
      setter(e.target.value);
      setPreview(null); // l'aperçu ne vaut que pour le texte affiché
    };
  }

  async function post(path: string, payload: unknown) {
    const res = await fetch(path, {
      method: "POST",
      credentials: "same-origin",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(payload),
    });
    if (!res.ok) throw new Error(await readError(res));
    return res.json();
  }

  async function showPreview() {
    const version = textVersion.current;
    setBusy(true);
    setError(null);
    setNotice(null);
    try {
      const r = await post(`${base}/preview`, { template, subject, body });
      if (version !== textVersion.current) return; // aperçu d'un autre texte
      setPreview({
        html: String(r.html ?? ""),
        complete: Boolean(r.complete),
        previewToken:
          typeof r.previewToken === "string" ? r.previewToken : null,
      });
    } catch (e) {
      if (version === textVersion.current) {
        setError(e instanceof Error ? e.message : String(e));
      }
    } finally {
      if (currentBase.current === base) setBusy(false);
    }
  }

  async function send() {
    if (!preview?.previewToken || sending.current) return;
    sending.current = true;
    setBusy(true);
    setError(null);
    setNotice(null);
    try {
      const r = await post(base, {
        previewToken: preview.previewToken,
        template,
        subject,
        body,
      });
      if (currentBase.current !== base) return;
      if (r.status === "sent" || r.status === "test-transport") {
        const missingAudit =
          r.auditRecorded === false
            ? " Attention : le journal admin n'a pas été écrit."
            : "";
        setNotice(
          `Mail enregistré sur la commande (${DELIVERY_LABELS[r.status]}).${missingAudit}`,
        );
      } else if (r.status === "already-processed") {
        setNotice("Ce mail a déjà été traité : aucun second envoi.");
      } else {
        setError(
          "Résultat de l'envoi inconnu : vérifiez la boîte d'envoi de contact@automecanik.com avant d'écrire à nouveau. Aucun renvoi automatique.",
        );
      }
      textVersion.current += 1;
      setPreview(null);
      setTemplate("");
      setSubject("");
      setBody("");
      await refresh();
    } catch (e) {
      if (currentBase.current === base) {
        setError(e instanceof Error ? e.message : String(e));
      }
    } finally {
      if (currentBase.current === base) {
        sending.current = false;
        setBusy(false);
      }
    }
  }

  const hasPlaceholder =
    subject.includes(PLACEHOLDER_MARK) || body.includes(PLACEHOLDER_MARK);
  const labelOf = (key: string | null) =>
    composer?.templates.find((t) => t.template === key)?.label ??
    AUTOMATIC_LABELS[key ?? ""] ??
    key ??
    "—";

  return (
    <section
      ref={sectionRef}
      id="ecrire-au-client"
      aria-label="Écrire au client"
      className="space-y-4 rounded-lg border p-4"
    >
      <h2 className="text-lg font-semibold">Écrire au client</h2>

      {error && (
        <p role="alert" className="text-sm text-red-700">
          {error}
        </p>
      )}
      {notice && (
        <p role="status" className="text-sm text-green-700">
          {notice}
        </p>
      )}

      {composer && (
        <>
          <p className="text-sm text-muted-foreground">
            Destinataire :{" "}
            {composer.recipient ?? "aucune adresse mail sur ce client"} ·
            Expéditeur : Automecanik.com (contact@automecanik.com)
          </p>

          <label className="block text-sm font-medium">
            Modèle
            <select
              className="mt-1 w-full rounded-md border px-3 py-2 text-sm"
              value={template}
              onChange={(e) => choose(e.target.value)}
              disabled={busy}
            >
              <option value="">— Choisir un modèle —</option>
              {composer.templates.map((t) => (
                <option
                  key={t.template}
                  value={t.template}
                  disabled={Boolean(t.blockedReason)}
                >
                  {t.label}
                  {t.blockedReason ? ` (bloqué : ${t.blockedReason})` : ""}
                </option>
              ))}
            </select>
          </label>

          {template && (
            <>
              <label className="block text-sm font-medium">
                Objet
                <input
                  type="text"
                  className="mt-1 w-full rounded-md border px-3 py-2 text-sm"
                  value={subject}
                  onChange={edit(setSubject)}
                  disabled={busy}
                />
              </label>
              <label className="block text-sm font-medium">
                Texte
                <textarea
                  className="mt-1 w-full rounded-md border px-3 py-2 font-mono text-sm"
                  rows={16}
                  value={body}
                  onChange={edit(setBody)}
                  disabled={busy}
                />
              </label>
              {hasPlaceholder && (
                <p className="text-sm text-amber-700">
                  Complétez les passages « {PLACEHOLDER_MARK} … » : l'envoi est
                  refusé tant qu'il en reste.
                </p>
              )}
              <div className="flex flex-wrap gap-2">
                <Button
                  ref={previewRef}
                  type="button"
                  variant="outline"
                  onClick={() => void showPreview()}
                  disabled={busy || !subject.trim() || !body.trim()}
                >
                  Voir l'aperçu
                </Button>
                <Button
                  type="button"
                  onClick={() => void send()}
                  disabled={busy || !preview?.previewToken}
                >
                  Envoyer au client
                </Button>
              </div>
              {preview && (
                <iframe
                  title="Aperçu du mail"
                  sandbox=""
                  srcDoc={preview.html}
                  className="h-96 w-full rounded border"
                />
              )}
            </>
          )}

          <div>
            <h3 className="text-sm font-semibold">Mails envoyés</h3>
            {composer.historyError ? (
              <p role="alert" className="text-sm text-red-700">
                {composer.historyError}
              </p>
            ) : composer.history && composer.history.length > 0 ? (
              <ul aria-label="Mails envoyés" className="mt-2 space-y-2 text-sm">
                {composer.history.map((h) => (
                  <li key={h.msgId} className="rounded border p-2">
                    <p className="font-medium">{h.subject ?? "—"}</p>
                    <p className="text-muted-foreground">
                      {h.sentAt
                        ? new Date(h.sentAt).toLocaleString("fr-FR")
                        : "—"}{" "}
                      · {labelOf(h.template)} ·{" "}
                      {DELIVERY_LABELS[h.delivery ?? ""] ?? h.delivery ?? "—"}
                      {h.authorId ? ` · auteur ${h.authorId}` : ""}
                    </p>
                    {h.content && (
                      <details>
                        <summary className="cursor-pointer">Texte</summary>
                        <iframe
                          title={`Texte du mail ${h.msgId}`}
                          sandbox=""
                          srcDoc={h.content}
                          className="mt-1 h-48 w-full rounded border"
                        />
                      </details>
                    )}
                  </li>
                ))}
              </ul>
            ) : (
              <p className="text-sm text-muted-foreground">
                Aucun mail envoyé depuis cette fiche.
              </p>
            )}
          </div>
        </>
      )}
    </section>
  );
}
