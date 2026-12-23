import { render, screen } from "@testing-library/react";
import { createRoutesStub } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";

import * as commande from "~/routes/account_.orders.$orderId";
import * as facture from "~/routes/account_.orders.$orderId.invoice";

// Valeurs fictives : ni nom, ni adresse, ni commande réels.
const CLIENT = {
  id: "client-a",
  email: "client.a@example.test",
  firstName: "Camille",
  lastName: "Essai",
};

const ADRESSE = {
  civility: null,
  lastName: "Essai",
  firstName: "Camille",
  address: "1 rue du Test",
  zipCode: "75000",
  city: "Paris",
  country: "France",
};

const COMMANDE = {
  ord_id: "1001",
  ord_parent: "0",
  ord_is_pay: "1",
  ord_date: "2026-12-01T10:00:00Z",
  ord_date_pay: "2026-12-02T10:00:00Z",
  ord_total_ttc: "61.19",
  billing_address: ADRESSE,
  delivery_address: null,
  lines: [
    {
      orl_id: "1",
      orl_pg_name: "Plaquettes de frein",
      orl_art_quantity: "2",
      orl_art_price_sell_unit_ttc: "25.00",
      orl_art_price_sell_ttc: "50.00",
    },
  ],
};

function api(status: number, corps: unknown, connecte = true) {
  const appel = vi.fn(async (url: string, _init?: RequestInit) => {
    if (url.endsWith("/auth/validate-session"))
      return Response.json({
        valid: connecte,
        user: connecte ? CLIENT : null,
      });
    return Response.json(corps, { status });
  });
  vi.stubGlobal("fetch", appel);
  return appel;
}

const charger = () =>
  facture.loader({
    request: new Request("http://localhost/account/orders/1001/invoice", {
      headers: { Cookie: "connect.sid=session-a" },
    }),
    params: { orderId: "1001" },
    context: {},
  } as never);
const echec = () =>
  charger().then(
    () => undefined,
    (erreur: Response) => erreur,
  );
// Appels autres que les deux vérifications de session.
const lectures = (appel: ReturnType<typeof api>) =>
  appel.mock.calls.filter(
    ([url]) => !/\/(auth\/validate-session|api\/users\/profile)$/.test(url),
  );

afterEach(() => vi.unstubAllGlobals());

describe("facture du client", () => {
  it("lit la commande par l'API, avec la session du client", async () => {
    const appel = api(200, { success: true, data: COMMANDE });
    const { invoice } = await charger();

    expect(lectures(appel)).toHaveLength(1);
    const [url, init] = lectures(appel)[0];
    expect(url).toMatch(/\/api\/orders\/1001\?view=invoice$/);
    expect(init?.headers).toMatchObject({ Cookie: "connect.sid=session-a" });
    expect(init?.headers).not.toHaveProperty("apikey");
    expect(invoice).toMatchObject({
      totalTTC: 61.19,
      isPaid: true,
      datePay: COMMANDE.ord_date_pay,
      billingAddress: ADRESSE,
      deliveryAddress: null,
      lines: [{ unitPriceTTC: 25, quantity: 2, totalPriceTTC: 50 }],
    });
  });

  it.each([404, 500])(
    "API en %i : même refus, sans autre lecture",
    async (status) => {
      const appel = api(status, { message: "refus" });
      expect((await echec())?.status).toBe(status);
      expect(lectures(appel)).toHaveLength(1);
    },
  );

  it("renvoie un visiteur vers la connexion sans lire la commande", async () => {
    const appel = api(200, { success: true, data: COMMANDE }, false);
    const reponse = await echec();
    expect(reponse?.status).toBe(302);
    expect(reponse?.headers.get("Location")).toContain("/login");
    expect(lectures(appel)).toHaveLength(0);
  });

  it("affiche les adresses, et dit quand l'une manque", async () => {
    api(200, { success: true, data: COMMANDE });
    const donnees = await charger();
    const Stub = createRoutesStub([
      {
        path: "/account/orders/:orderId/invoice",
        Component: facture.default,
        loader: () => donnees,
      },
    ]);
    render(<Stub initialEntries={["/account/orders/1001/invoice"]} />);
    expect(await screen.findByText("1 rue du Test")).toBeTruthy();
    expect(screen.getByText("Adresse non enregistrée")).toBeTruthy();
    expect(screen.getByText("Facture n°")).toBeTruthy();
  });

  it("s'affiche à la place du détail de la commande", async () => {
    api(200, { success: true, data: COMMANDE });
    const donnees = await charger();
    const Stub = createRoutesStub([
      {
        path: "/account/orders/:orderId",
        Component: commande.default,
        loader: () => ({
          user: CLIENT,
          order: { id: "1001", orderNumber: "1001", status: 1, lines: [] },
        }),
        children: [
          {
            path: "invoice",
            Component: facture.default,
            loader: () => donnees,
          },
        ],
      },
    ]);
    render(<Stub initialEntries={["/account/orders/1001/invoice"]} />);
    expect(await screen.findByText("Facture n°")).toBeTruthy();
    expect(screen.queryByText(/Passée le/)).toBeNull();
  });
});
