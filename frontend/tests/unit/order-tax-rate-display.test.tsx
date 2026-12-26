/**
 * `ord_tva` contient un taux (20 ou 19,6), jamais un montant. Les deux fiches de
 * commande doivent l'écrire en pourcentage, et ne rien écrire s'il est absent.
 * `ord_amount_ttc` est un montant TTC : il ne s'appelle pas « HT ».
 *
 * Valeurs fictives : ni client, ni commande réels.
 */
import { cleanup, render, screen } from "@testing-library/react";
import { createRoutesStub } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";

import * as client from "~/routes/account_.orders.$orderId";
import * as admin from "~/routes/admin.orders.$orderId";

const { requireUser } = vi.hoisted(() => ({ requireUser: vi.fn() }));
vi.mock("~/auth/unified.server", async (original) => ({
  ...(await original<object>()),
  requireUser,
}));

const CLIENT = { id: "client-a", email: "client.a@example.test" };

function commande(valeurs: Record<string, unknown>) {
  return {
    ord_id: "1001",
    ord_cst_id: "client-a",
    ord_ords_id: "4",
    ord_is_pay: "1",
    ord_date: "2026-12-01T10:00:00Z",
    ord_amount_ht: null,
    ord_amount_ttc: "96.00",
    ord_shipping_fee_ttc: "10.00",
    ord_deposit_ttc: "0",
    ord_total_ttc: "106.00",
    ord_tva: null,
    lines: [],
    orderLines: [],
    ...valeurs,
  };
}

async function afficher(
  page: "client" | "admin",
  valeurs: Record<string, unknown>,
) {
  requireUser.mockResolvedValue({ id: "personnel", level: 9 });
  vi.stubGlobal(
    "fetch",
    vi.fn(async (url: string) =>
      String(url).endsWith("/auth/validate-session")
        ? Response.json({ valid: true, user: CLIENT })
        : Response.json({ success: true, data: commande(valeurs) }),
    ),
  );
  const route = page === "client" ? client : admin;
  const donnees = await route.loader({
    request: new Request("http://localhost/commande/1001", {
      headers: { Cookie: "session=essai" },
    }),
    params: { orderId: "1001" },
    context: {},
  } as never);
  const Stub = createRoutesStub([
    { path: "/", Component: route.default as never, loader: () => donnees },
  ]);
  render(<Stub initialEntries={["/"]} />);
  await screen.findAllByText("Total TTC");
  // Les montants français contiennent des espaces insécables.
  return (document.body.textContent ?? "").replace(/\s/g, " ");
}

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

describe.each(["client", "admin"] as const)("fiche commande, %s", (page) => {
  it.each([
    ["20", "TVA20 %"],
    ["19.6", "TVA19,6 %"],
  ])("taux %s : écrit en pourcentage, pas en euros", async (taux, attendu) => {
    const texte = await afficher(page, { ord_tva: taux });
    expect(texte).toContain(attendu);
    expect(texte).not.toMatch(/TVA\s*[\d,]+\s*€/);
    expect(texte).toContain("106,00 €");
  });

  it.each([[null], [""], ["0"]])(
    "taux absent (%j) : aucune ligne",
    async (taux) => {
      const texte = await afficher(page, { ord_tva: taux });
      expect(texte).not.toMatch(/TVA\s*\d/);
      expect(texte).not.toContain("NaN");
    },
  );
});

describe("fiche commande, client : libellé du sous-total", () => {
  it("montant TTC : « Sous-total », sans HT", async () => {
    const texte = await afficher("client", {});
    expect(texte).toContain("Sous-total96,00 €");
    expect(texte).not.toContain("Sous-total HT");
  });

  it("montant hors taxe enregistré : « Sous-total HT »", async () => {
    const texte = await afficher("client", { ord_amount_ht: "80.00" });
    expect(texte).toContain("Sous-total HT80,00 €");
  });
});
