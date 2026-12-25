/**
 * Mandat CG — annuler une commande n'envoie aucun mail : la fiche commerciale
 * et la liste admin le disent, et la fiche ouvre « Écrire au client ».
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
  toast: { promise: vi.fn(), error: vi.fn() },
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
const SERVER_MESSAGE = "Commande annulée. Aucun mail n'est parti.";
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

  it("annuler : message du serveur, puis « Écrire au client » ouvert, aucun envoi", async () => {
    fetchMock.mockImplementation(async (url: string) =>
      String(url).endsWith("/cancel")
        ? json({ success: true, message: SERVER_MESSAGE })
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
        loader: () => ({ order, paymentVoid: { status: "off" } }),
        action: action as never,
      },
    ]);
    render(<Stub initialEntries={[`/commercial/orders/${ID}`]} />);

    fireEvent.click(await screen.findByRole("button", { name: /^Annuler/ }));
    fireEvent.change(screen.getByPlaceholderText(/raison|motif/i), {
      target: { value: "essai" },
    });
    fireEvent.click(screen.getByRole("button", { name: "Confirmer" }));

    expect(await screen.findByText(SERVER_MESSAGE)).toBeTruthy();
    await waitFor(() =>
      expect(
        (screen.getByRole("combobox", { name: "Modèle" }) as HTMLSelectElement)
          .value,
      ).toBe("free"),
    );
    expect(
      fetchMock.mock.calls
        .filter(([, init]) => init?.method === "POST")
        .map(([url]) => url),
    ).toEqual([`http://127.0.0.1:3000/api/admin/orders/${ID}/cancel`]);
  });
});

describe("liste admin", () => {
  it("annuler : la fenêtre et la confirmation disent qu'aucun mail ne part", async () => {
    fetchMock.mockResolvedValue(json({ success: true }));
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
    expect(screen.getByText(/Aucun mail ne part/)).toBeTruthy();
    expect(screen.queryByText(/recevra un email avec cette raison/)).toBeNull();
    fireEvent.change(screen.getByPlaceholderText(/Rupture de stock/), {
      target: { value: "essai" },
    });
    fireEvent.click(
      screen.getByRole("button", { name: "Confirmer l'annulation" }),
    );
    const [, messages] = toast.promise.mock.calls[0];
    expect(messages.success()).toMatch(/^Commande annulée\. Aucun mail envoyé/);
  });
});
