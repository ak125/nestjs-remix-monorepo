import { cleanup, render, screen } from "@testing-library/react";
import { createRoutesStub } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import * as commande from "~/routes/account_.orders.$orderId";
import * as facture from "~/routes/account_.orders.$orderId.invoice";
import { logger } from "~/utils/logger";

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

const VENDEUR = {
  name: "AUTO PIÈCES EQUIPEMENTS",
  lines: ["SASU", "184 avenue Aristide Briand"],
  capital: null,
};

/** Document tel que le rend `buildDocumentView` (backend). */
const documentEmis = (avoir = false) => ({
  kind: avoir ? "credit_note" : "invoice",
  title: avoir ? "Avoir" : "Facture",
  number: avoir ? "F2026-000002" : "F2026-000001",
  meta: [{ label: "Numéro", value: avoir ? "F2026-000002" : "F2026-000001" }],
  seller: VENDEUR,
  parties: [
    { title: "Facturé à", lines: ["Camille Essai", "1 rue du Test"] },
    { title: "Livré à", lines: ["Camille Essai", "2 rue du Colis"] },
  ],
  lines: [
    {
      label: "Plaquettes de frein",
      detail: "Marque Exemple, réf. PF-0002",
      tax: "Prix unitaire HT 33,25 €, TVA 20 %",
      quantity: avoir ? "-1" : "1",
      unitTtc: "39,90 €",
      totalTtc: avoir ? "-39,90 €" : "39,90 €",
    },
  ],
  totals: avoir
    ? {
        ttc: "-39,90 €",
        tvaLabel: "dont TVA 20 %",
        tva: "-6,65 €",
        ht: "-33,25 €",
      }
    : {
        ttc: "39,90 €",
        tvaLabel: "dont TVA 20 %",
        tva: "6,65 €",
        ht: "33,25 €",
      },
  settlement: { strong: avoir ? "39,90 € remboursés." : "Payée.", text: null },
  notes: ["Escompte : néant."],
});

/** Réponse de GET /api/orders/:id/invoice, sans facture par défaut. */
let documents: { status: number; corps: unknown };
beforeEach(() => {
  documents = {
    status: 200,
    corps: { seller: VENDEUR, invoice: null, documents: [] },
  };
});

function api(status: number, corps: unknown, connecte = true) {
  const appel = vi.fn(async (url: string, _init?: RequestInit) => {
    if (url.endsWith("/auth/validate-session"))
      return Response.json({
        valid: connecte,
        user: connecte ? CLIENT : null,
      });
    if (url.endsWith("/invoice"))
      return Response.json(documents.corps, { status: documents.status });
    return Response.json(corps, { status });
  });
  vi.stubGlobal("fetch", appel);
  return appel;
}

const charger = (recherche = "") =>
  facture.loader({
    request: new Request(
      `http://localhost/account/orders/1001/invoice${recherche}`,
      { headers: { Cookie: "connect.sid=session-a" } },
    ),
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

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
  vi.restoreAllMocks();
});

async function afficher(donnees: Awaited<ReturnType<typeof charger>>) {
  const Stub = createRoutesStub([
    { path: "/", Component: facture.default, loader: () => donnees },
  ]);
  render(<Stub initialEntries={["/"]} />);
  await screen.findByRole("table");
}
const titre = () => screen.getByRole("heading", { level: 1 }).textContent;
const titreOnglet = (loaderData: unknown) =>
  (facture.meta({ loaderData } as never) as Array<{ title?: string }>)[0].title;

describe("facture du client", () => {
  it("lit la commande par l'API, avec la session du client", async () => {
    const appel = api(200, { success: true, data: COMMANDE });
    const { invoice } = await charger();

    expect(lectures(appel).map(([url]) => url)).toEqual([
      expect.stringMatching(/\/api\/orders\/1001\?view=invoice$/),
      expect.stringMatching(/\/api\/orders\/1001\/invoice$/),
    ]);
    for (const [, init] of lectures(appel)) {
      expect(init?.headers).toMatchObject({ Cookie: "connect.sid=session-a" });
      expect(init?.headers).not.toHaveProperty("apikey");
    }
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
    expect(titre()).toBe("Commande payée");
  });

  it("commande payée sans facture : le mot n'apparaît nulle part", async () => {
    api(200, { success: true, data: COMMANDE });
    const donnees = await charger();
    await afficher(donnees);
    expect(titre()).toBe("Commande payée");
    expect(document.body.textContent).not.toMatch(/factures?\b/i);
    expect(document.body.textContent).not.toMatch(/SIRET|capital|TEL/i);
    expect(document.body.textContent).toContain("AUTO PIÈCES EQUIPEMENTS");
    expect(screen.queryByRole("link", { name: /PDF/ })).toBeNull();
    expect(titreOnglet(donnees)).toMatch(/^Récapitulatif de commande/);
    // Pas de deux-points après les titres d'adresse.
    expect(document.body.textContent).not.toMatch(/livraison\s*:/);
  });

  it("commande impayée : bon de commande", async () => {
    api(200, { success: true, data: { ...COMMANDE, ord_is_pay: "0" } });
    await afficher(await charger());
    expect(titre()).toBe("Bon de commande");
    expect(document.body.textContent).not.toMatch(/factures?\b/i);
  });

  it("facture émise : numéro, prix HT unitaire, totaux et PDF", async () => {
    documents.corps = { seller: VENDEUR, documents: [documentEmis()] };
    api(200, { success: true, data: COMMANDE });
    const donnees = await charger();
    await afficher(donnees);
    expect(titre()).toBe("Facture");
    expect(titreOnglet(donnees)).toMatch(/^Facture F2026-000001/);
    const texte = document.body.textContent ?? "";
    for (const attendu of [
      "F2026-000001",
      "Prix unitaire HT 33,25 €",
      "Total TTC39,90 €",
      "dont TVA 20 %6,65 €",
      "Total HT33,25 €",
      "Escompte : néant.",
      "2 rue du Colis",
    ])
      expect(texte).toContain(attendu);
    expect(
      screen
        .getByRole("link", { name: /facture \(PDF\)/ })
        .getAttribute("href"),
    ).toBe("/api/orders/1001/invoice.pdf");
    expect(screen.queryByRole("navigation")).toBeNull();
  });

  it.each([
    ["facture", ""],
    ["avoir", "?document=F2026-000002"],
  ])(
    "%s : la commande modifiée ensuite ne change pas la page",
    async (_, recherche) => {
      documents.corps = {
        seller: VENDEUR,
        documents: [documentEmis(), documentEmis(true)],
      };
      api(200, { success: true, data: COMMANDE });
      await afficher(await charger(recherche));
      const emis = document.body.textContent;
      cleanup();

      const ailleurs = {
        ...ADRESSE,
        lastName: "Autre",
        address: "9 rue Changée",
        city: "Lyon",
      };
      api(200, {
        success: true,
        data: {
          ...COMMANDE,
          ord_is_pay: "0",
          ord_ords_id: "2",
          ord_date: "2026-12-20T10:00:00Z",
          ord_date_pay: "2026-12-21T10:00:00Z",
          ord_date_ship: "2026-12-22T10:00:00Z",
          ord_total_ttc: "2.00",
          billing_address: ailleurs,
          delivery_address: ailleurs,
          lines: [{ ...COMMANDE.lines[0], orl_pg_name: "Autre pièce" }],
        },
      });
      await afficher(await charger(recherche));
      expect(document.body.textContent).toBe(emis);
    },
  );

  it("avoir : choisi par son numéro, un inconnu rend la facture", async () => {
    documents.corps = {
      seller: VENDEUR,
      documents: [documentEmis(), documentEmis(true)],
    };
    api(200, { success: true, data: COMMANDE });
    expect((await charger()).document?.number).toBe("F2026-000001");
    expect((await charger("?document=F2099-000009")).document?.number).toBe(
      "F2026-000001",
    );
    await afficher(await charger("?document=F2026-000002"));
    expect(titre()).toBe("Avoir");
    expect(document.body.textContent).toContain("-39,90 €");
    expect(
      screen.getByRole("link", { name: /avoir \(PDF\)/ }).getAttribute("href"),
    ).toBe("/api/orders/1001/credit-notes/F2026-000002.pdf");
    expect(
      screen
        .getByRole("link", { name: "Avoir F2026-000002" })
        .getAttribute("aria-current"),
    ).toBe("page");
  });

  it("documents en erreur : la commande s'affiche, l'indisponibilité aussi", async () => {
    vi.spyOn(logger, "error").mockImplementation(() => {});
    documents = { status: 500, corps: {} };
    api(200, { success: true, data: COMMANDE });
    await afficher(await charger());
    expect(titre()).toBe("Commande payée");
    expect(document.body.textContent).toMatch(/momentanément indisponibles/);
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
    expect(await screen.findByText("Commande payée")).toBeTruthy();
    expect(screen.queryByText(/Passée le/)).toBeNull();
  });
});
