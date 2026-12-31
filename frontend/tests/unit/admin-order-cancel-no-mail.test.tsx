/**
 * Annuler une commande : la fiche commerciale et la liste admin répètent ce que
 * le serveur dit du mail, n'en annoncent un que facturation allumée, et la fiche
 * n'ouvre « Écrire au client » que si aucun mail n'est parti (CG, NQ-2).
 * Données inventées.
 */
import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { createRoutesStub } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import OrdersRoute from "~/routes/admin.orders._index";
import CommercialOrderDetailPage, {
  action,
} from "~/routes/commercial.orders.$orderId";

const { toast } = vi.hoisted(() => ({
  toast: { promise: vi.fn(), error: vi.fn(), info: vi.fn() },
}));
vi.mock("sonner", () => ({ toast }));
vi.mock("~/auth/unified.server", () => ({
  getOptionalUser: async () => ({ id: "42", level: 7 }),
  requireUser: async () => ({ id: "42", level: 7 }),
}));
vi.mock("~/components/orders/OrdersTable", () => ({
  OrdersTable: ({ onCancel }: { onCancel: (id: string) => void }) => (
    <button type="button" onClick={() => onCancel("ORD-TEST-CG")}>
      Annuler la ligne
    </button>
  ),
}));
const ID = "ORD-TEST-CG";
const SERVER_MESSAGE = "Commande annulée. Aucun mail envoyé au client.";
const fetchMock = vi.fn();

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

beforeEach(() => {
  fetchMock.mockReset();
  toast.promise.mockReset();
  toast.info.mockReset();
  vi.stubGlobal("fetch", fetchMock);
});
afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

describe("fiche commerciale", () => {
  const order = {
    ord_id: ID,
    ord_is_pay: "1",
    ord_ords_id: "1",
    ord_total_ttc: "10.00",
    ord_date: "2026-11-17T10:30:00Z",
    customer: { cst_mail: "client@example.test" },
    lines: [],
  };

  async function open(reply: object, paymentVoid: object = { status: "off" }) {
    fetchMock.mockImplementation(async (url: string) =>
      String(url).endsWith("/cancel")
        ? json({ success: true, ...reply })
        : json({
            orderId: ID,
            recipient: "client@example.test",
            templates: [
              {
                template: "free",
                label: "Message libre",
                subject: "Votre commande",
                body: "Bonjour,",
                blockedReason: null,
              },
            ],
            cancellationTemplate: "free",
            history: [],
            historyError: null,
          }),
    );
    const Stub = createRoutesStub([
      {
        path: "/commercial/orders/:orderId",
        Component: CommercialOrderDetailPage,
        loader: () => ({ order, paymentVoid }),
        action: action as never,
      },
    ]);
    render(<Stub initialEntries={[`/commercial/orders/${ID}`]} />);
    fireEvent.click(await screen.findByRole("button", { name: /^Annuler/ }));
    fireEvent.change(screen.getByPlaceholderText(/raison|motif/i), {
      target: { value: "essai" },
    });
  }
  const confirm = () =>
    fireEvent.click(screen.getByRole("button", { name: "Confirmer" }));
  const template = () =>
    (screen.getByRole("combobox", { name: "Modèle" }) as HTMLSelectElement)
      .value;
  const posts = () =>
    fetchMock.mock.calls.filter(([, init]) => init?.method === "POST");

  it("annuler : message du serveur, puis « Écrire au client » ouvert, aucun envoi", async () => {
    await open({
      message: SERVER_MESSAGE,
      customerMail: { status: "not-sent", text: "" },
    });
    expect(screen.getByText(/^Aucun mail ne part/)).toBeTruthy();
    expect(
      screen.queryByText(/partira au client|le client (ne le )?lira/),
    ).toBeNull();
    confirm();
    expect(await screen.findByText(SERVER_MESSAGE)).toBeTruthy();
    // La page descend au panneau : le message la suit.
    await waitFor(() =>
      expect(toast.info).toHaveBeenCalledWith(
        SERVER_MESSAGE,
        expect.anything(),
      ),
    );
    await waitFor(() => expect(template()).toBe("free"));
    expect(posts().map(([url]) => url)).toEqual([
      `http://127.0.0.1:3000/api/admin/orders/${ID}/cancel`,
    ]);
    // Origine non choisie : transmise comme absente, jamais déduite.
    expect(JSON.parse(posts()[0][1].body)).toEqual({ reason: "essai" });
  });

  it.each([
    ["sent", "Commande annulée. Mail envoyé au client."],
    ["unconfirmed", "Commande annulée. Envoi du mail non confirmé."],
  ])(
    "facturation allumée, mail « %s » : origine transmise, panneau non ouvert",
    async (status, message) => {
      await open(
        { message, customerMail: { status, text: "" } },
        { status: "ok", voids: {} },
      );
      expect(
        screen.getByText("Sans ce choix, aucun mail ne partira au client."),
      ).toBeTruthy();
      fireEvent.click(screen.getByLabelText("De notre fait"));
      expect(
        screen.getByText(
          "Un mail d'annulation partira au client. Dans le mail, le client lira le motif.",
        ),
      ).toBeTruthy();
      confirm();
      expect(await screen.findByText(message)).toBeTruthy();
      await waitFor(() =>
        expect(toast.info).toHaveBeenCalledWith(message, expect.anything()),
      );
      expect(JSON.parse(posts()[0][1].body)).toEqual({
        reason: "essai",
        origin: "shop",
      });
      const reads = () =>
        fetchMock.mock.calls.filter(([u]) => /customer-mail/.test(String(u)));
      await waitFor(() => expect(reads().length).toBeGreaterThan(1));
      expect(template()).toBe("");
    },
  );
});

describe("liste admin", () => {
  /** `billing` : réponse de la lecture « payment-void » du backend. */
  async function openWindow(reply: object, billing: () => Response) {
    fetchMock.mockImplementation(async (url: string) =>
      String(url).endsWith("/payment-void") ? billing() : json(reply),
    );
    const Stub = createRoutesStub([
      {
        path: "/admin/orders",
        Component: OrdersRoute,
        loader: () => ({
          orders: [],
          stats: {},
          filters: {},
          total: 0,
          currentPage: 1,
          totalPages: 1,
          permissions: {},
          user: { level: 7, email: "admin@example.test", role: {} },
        }),
      },
    ]);
    render(<Stub initialEntries={["/admin/orders"]} />);
    fireEvent.click(
      await screen.findByRole("button", { name: "Annuler la ligne" }),
    );
    fireEvent.change(screen.getByPlaceholderText(/Rupture de stock/), {
      target: { value: "essai" },
    });
  }
  /** Confirme, puis rend le message affiché pour la vraie réponse. */
  async function confirmed(): Promise<string> {
    fireEvent.click(
      screen.getByRole("button", { name: "Confirmer l'annulation" }),
    );
    const [work, messages] = toast.promise.mock.calls[0];
    return messages.success(await (typeof work === "function" ? work() : work));
  }
  const cancelBody = () =>
    JSON.parse(
      fetchMock.mock.calls.find(([u]) => String(u).endsWith("/cancel"))?.[1]
        .body,
    );

  it.each([
    ["éteinte", () => json({ enabled: false, paymentVoid: null })],
    ["refusée (403)", () => json({}, 403)],
    ["illisible (500)", () => json({}, 500)],
  ])(
    "facturation %s : ni la fenêtre ni la confirmation n'annoncent un mail",
    async (_label, billing) => {
      await openWindow({ success: true, message: SERVER_MESSAGE }, billing);
      await waitFor(() =>
        expect(
          fetchMock.mock.calls.some(([u]) => /payment-void$/.test(String(u))),
        ).toBe(true),
      );
      expect(screen.getByText(/^Aucun mail ne part/)).toBeTruthy();
      expect(
        screen.queryByText(/partira au client|le client (ne le )?lira/),
      ).toBeNull();
      expect(
        screen.queryByText(/recevra un email avec cette raison/),
      ).toBeNull();
      expect(await confirmed()).toBe(SERVER_MESSAGE);
      expect(cancelBody()).toEqual({ reason: "essai" });
    },
  );

  it("facturation allumée : mail annoncé une fois l'origine choisie", async () => {
    const message = "Commande annulée. Mail envoyé au client.";
    await openWindow({ success: true, message }, () =>
      json({ enabled: true, paymentVoid: null }),
    );
    expect(
      await screen.findByText(
        "Sans ce choix, aucun mail ne partira au client.",
      ),
    ).toBeTruthy();
    fireEvent.click(screen.getByLabelText("Demandée par le client"));
    expect(
      screen.getByText(
        "Un mail d'annulation partira au client. Le motif reste interne : le client ne le lira pas.",
      ),
    ).toBeTruthy();
    expect(await confirmed()).toBe(message);
    expect(cancelBody()).toEqual({ reason: "essai", origin: "customer" });
  });

  it("réponse sans message : l'envoi n'est pas affirmé", async () => {
    await openWindow({ success: true }, () => json({ enabled: false }));
    expect(await confirmed()).toBe(
      "Commande annulée. Envoi du mail non confirmé.",
    );
  });
});
