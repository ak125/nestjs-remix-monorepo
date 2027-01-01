/**
 * ORDER_BILLING_ENABLED éteint : « Mes commandes » garde ses statuts, son
 * filtre et ses compteurs. Les valeurs attendues sont celles de main
 * a39037e2a3 : le premier cas y passe tel quel.
 */
import { cleanup, render, screen } from "@testing-library/react";
import { createRoutesStub } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";

import * as commandes from "~/routes/account.orders";

const CLIENT = {
  id: "client-a",
  email: "client.a@example.test",
  firstName: "Camille",
  lastName: "Essai",
};
const commande = (id: string, statut: string, plus = {}) => ({
  ord_id: id,
  ord_ords_id: statut,
  ord_total_ttc: "10.00",
  ord_date: "2026-12-01T10:00:00Z",
  ...plus,
});

async function afficher(corps: Record<string, unknown>) {
  vi.stubGlobal(
    "fetch",
    vi.fn(async (url: string) =>
      /validate-session/.test(url)
        ? Response.json({ valid: true, user: CLIENT })
        : Response.json({
            pagination: { currentPage: 1, totalPages: 1, totalCount: 2 },
            ...corps,
          }),
    ),
  );
  const donnees = await commandes.loader({
    request: new Request("http://localhost/account/orders", {
      headers: { Cookie: "connect.sid=session-a" },
    }),
    params: {},
    context: {},
  } as never);
  const Stub = createRoutesStub([
    { path: "/", Component: commandes.default, loader: () => donnees },
  ]);
  render(<Stub initialEntries={["/"]} />);
  const filtre = (await screen.findByLabelText("Statut")) as HTMLSelectElement;
  return {
    stats: donnees.stats,
    options: [...filtre.options].map((o) => [o.value, o.text]),
  };
}

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

describe("Mes commandes", () => {
  it("facturation éteinte : comme sur main", async () => {
    const { stats, options } = await afficher({
      data: [commande("1001", "4"), commande("1002", "6")],
    });
    expect(options).toEqual([
      ["all", "Tous les statuts"],
      ["1", "En attente"],
      ["2", "Confirmée"],
      ["3", "En préparation"],
      ["4", "Expédiée"],
      ["5", "En livraison"],
      ["6", "Livrée"],
      ["7", "Annulée"],
    ]);
    expect(stats).toMatchObject({ pendingOrders: 1, completedOrders: 1 });
  });

  it("facturation active : statuts 7 et 8 filtrés, « Livrée » comptée", async () => {
    const { stats, options } = await afficher({
      fulfilmentStatuses: true,
      data: [
        commande("1001", "7", { fulfilment: "shipped" }),
        commande("1002", "8", { fulfilment: "delivered" }),
        commande("1003", "6"),
      ],
    });
    expect(options).toEqual(
      expect.arrayContaining([
        ["7", "Expédiée"],
        ["8", "Livrée"],
        ["2", "Annulée"],
      ]),
    );
    expect(stats).toMatchObject({ completedOrders: 1 });
    expect(screen.getAllByText("Livrée").length).toBeGreaterThan(1);
  });
});
