/**
 * Récapitulatif de commande : un seul « Total TTC », en bas, celui que la commande a
 * enregistré et que le paiement utilise. Au-dessus, le détail qui y mène.
 * Valeurs fictives uniquement.
 */
import { cleanup, render, screen } from "@testing-library/react";
import { createRoutesStub, type LoaderFunctionArgs } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";

import OrderInvoice, {
  loader,
} from "~/routes/account_.orders.$orderId.invoice";
import { logger } from "~/utils/logger";

vi.mock("~/auth/unified.server", () => ({
  requireAuth: vi.fn(async () => ({ id: "client-a" })),
}));

const ADRESSE = {
  civility: null,
  lastName: "Essai",
  firstName: "Camille",
  address: "1 rue de l'Essai",
  zipCode: "00000",
  city: "Essai",
  country: "France",
};

/** Deux disques à 48,00 €, tels que l'API les rend : des textes. */
const COMMANDE = {
  ord_id: "1001",
  ord_parent: "0",
  ord_is_pay: "1",
  ord_date: "2026-12-18T09:00:00.000Z",
  ord_date_pay: "2026-12-18T09:05:00.000Z",
  ord_amount_ttc: "96.00",
  ord_shipping_fee_ttc: "0.00",
  ord_deposit_ttc: "0.00",
  ord_total_ttc: "96.00",
  billing_address: ADRESSE,
  delivery_address: ADRESSE,
  lines: [
    {
      orl_id: "1",
      orl_pg_name: "Disques de frein",
      orl_art_quantity: "2",
      orl_art_price_sell_unit_ttc: "48.00",
      orl_art_price_sell_ttc: "96.00",
    },
  ],
};

const SUPPLEMENT_IMPAYE = {
  ord_parent: "1000",
  ord_is_pay: "0",
  ord_amount_ttc: "18.40",
  ord_total_ttc: "18.40",
  lines: [
    {
      ...COMMANDE.lines[0],
      orl_art_quantity: "1",
      orl_art_price_sell_unit_ttc: "18.40",
      orl_art_price_sell_ttc: "18.40",
    },
  ],
};

const VENDEUR = { name: "Vendeur Essai", lines: [], capital: null };

const DOCUMENT = {
  kind: "invoice",
  title: "Facture",
  number: "F2026-000001",
  meta: [],
  seller: VENDEUR,
  parties: [],
  lines: [],
  totals: {
    ttc: "18,40 €",
    tvaLabel: "dont TVA 20 %",
    tva: "3,07 €",
    ht: "15,33 €",
  },
  settlement: { strong: "Essai.", text: null },
  notes: [],
};

/** Passe par le loader puis par la page, comme dans le navigateur. */
async function afficher(
  champs: Partial<typeof COMMANDE>,
  documents: unknown[] = [],
) {
  const appel = vi.fn(async (url: string, _init?: RequestInit) =>
    Response.json(
      url.endsWith("/invoice")
        ? { seller: VENDEUR, invoice: null, documents }
        : { success: true, data: { ...COMMANDE, ...champs } },
    ),
  );
  vi.stubGlobal("fetch", appel);
  const alerte = vi.spyOn(logger, "warn").mockImplementation(() => {});
  const donnees = await loader({
    request: new Request("http://localhost/account/orders/1001/invoice"),
    params: { orderId: "1001" },
    context: {},
  } as unknown as LoaderFunctionArgs);
  const Stub = createRoutesStub([
    { path: "/", Component: OrderInvoice, loader: () => donnees },
  ]);
  render(<Stub initialEntries={["/"]} />);
  await screen.findByRole("table");
  return { appel, alerte };
}

/** Montants affichés à côté d'un libellé, à chaque endroit où il figure. */
function montants(libelle: string) {
  return screen
    .queryAllByText(libelle, { selector: "dt" })
    .map((element) =>
      element.nextElementSibling?.textContent?.replace(/\s/g, " "),
    );
}

function centimes(montant: string | undefined) {
  return Number((montant ?? "0").replace(/\D/g, ""));
}

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
  vi.restoreAllMocks();
});

describe("récapitulatif de commande — total", () => {
  it.each([
    ["sans port ni consigne", "0.00", "0.00", "96.00", "96,00 €"],
    ["avec port", "10.00", "0.00", "106.00", "106,00 €"],
    ["avec consigne", "0.00", "30.00", "126.00", "126,00 €"],
    ["avec port et consigne", "10.00", "30.00", "136.00", "136,00 €"],
  ])(
    "%s : le détail mène à un seul Total TTC",
    async (_, port, consigne, total, affiche) => {
      const { alerte } = await afficher({
        ord_shipping_fee_ttc: port,
        ord_deposit_ttc: consigne,
        ord_total_ttc: total,
      });

      expect(montants("Total TTC")).toEqual([affiche]);
      expect(montants("Sous-total articles")).toEqual(["96,00 €"]);
      expect(montants("Frais de port")).toEqual([
        port === "0.00" ? "0,00 €" : "10,00 €",
      ]);
      expect(montants("Consignes")).toEqual(
        consigne === "0.00" ? [] : ["30,00 €"],
      );
      expect(
        centimes(montants("Sous-total articles")[0]) +
          centimes(montants("Frais de port")[0]) +
          centimes(montants("Consignes")[0]),
      ).toBe(centimes(montants("Total TTC")[0]));
      expect(alerte).not.toHaveBeenCalled();
    },
  );

  it("n'annonce pas un port offert quand il vaut 0", async () => {
    await afficher({});
    expect(document.body.textContent).not.toMatch(/offert|gratuit/i);
  });

  it("écrit tous les montants au format français", async () => {
    await afficher({});
    expect(document.body.textContent).toContain("48,00");
    expect(document.body.textContent).not.toMatch(/\d\.\d{2}\s*€/);
  });

  // Ce que rend GET /api/orders/:id/invoice pour un supplément impayé : éteinte,
  // le vendeur seul ; allumée, les documents émis de la commande. Aucun n'existe
  // avant paiement, mais la page ne doit pas compter dessus.
  it.each([
    ["éteinte", []],
    ["allumée, sans document", []],
    ["allumée, avec un document", [DOCUMENT]],
  ])(
    "supplément impayé, facturation %s : montant dû, aucun moyen de payer ici",
    async (_, documents) => {
      const { appel } = await afficher(SUPPLEMENT_IMPAYE, documents);
      if (documents.length === 0) {
        expect(screen.getByRole("heading", { level: 1 }).textContent).toBe(
          "Supplément à payer",
        );
        expect(montants("Commande")).toEqual(["1001"]);
        expect(montants("Commande d'origine")).toEqual(["1000"]);
        expect(montants("Sous-total articles")).toEqual(["18,40 €"]);
        expect(montants("Frais de port")).toEqual(["0,00 €"]);
      }
      expect(montants("Total TTC")).toEqual(["18,40 €"]);

      expect(screen.queryAllByRole("radio")).toEqual([]);
      expect(screen.queryAllByRole("checkbox")).toEqual([]);
      expect(document.querySelector("form, input, fieldset")).toBeNull();
      expect(screen.queryByRole("button", { name: /payer/i })).toBeNull();
      expect(document.body.textContent).not.toMatch(
        /moyen de paiement|paypal|carte bancaire|conditions générales/i,
      );
      expect(appel.mock.calls.map(([url]) => url)).not.toContainEqual(
        expect.stringContaining("/api/payments"),
      );
    },
  );

  it("écart enregistré : le seul Total TTC, et un avertissement sans donnée client", async () => {
    const { alerte } = await afficher({
      ord_shipping_fee_ttc: "10.00",
      ord_deposit_ttc: "30.00",
      ord_total_ttc: "120.00",
    });
    expect(montants("Total TTC")).toEqual(["120,00 €"]);
    for (const libelle of ["Sous-total articles", "Frais de port", "Consignes"])
      expect(montants(libelle)).toEqual([]);

    expect(alerte).toHaveBeenCalledTimes(1);
    const message = alerte.mock.calls[0].map(String).join(" ");
    expect(message).toContain("1001");
    expect(message).not.toMatch(/client-a|Essai|Camille|00000/);
  });
});
