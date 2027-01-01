import { cleanup, fireEvent, render, waitFor } from "@testing-library/react";
import { type ReactElement } from "react";
import { createMemoryRouter, RouterProvider } from "react-router";
import { afterEach, beforeAll, describe, expect, it, vi } from "vitest";

import { CartItemRow } from "~/components/cart/CartItemRow";
import { CheckoutOrderSummary } from "~/components/checkout/CheckoutOrderSummary";
import { type CartItem, type CartSummary } from "~/schemas/cart.schemas";

/**
 * Mandat ND — au panier et au paiement, la consigne dit la même chose que les
 * CGV et la page « Garantie et retours » : rendue en entier sous 30 jours après
 * la réception, perdue ensuite.
 */
vi.mock("~/hooks/useRootData", () => ({
  useShippingPolicy: () => null,
  useReturnPolicy: () => null,
  useRootCart: () => null,
}));

const TEXTE =
  "Consigne remboursée en entier si l'ancienne pièce nous revient dans les 30 jours après la réception. Passé ce délai, elle n'est pas remboursée.";

const piece = (consigne: number): CartItem => ({
  id: "1",
  product_id: "100001",
  quantity: 1,
  price: 120,
  unit_price: 120,
  total_price: 120,
  product_name: "Alternateur",
  consigne_unit: consigne,
  consigne_total: consigne,
  has_consigne: consigne > 0,
});

const resume = (consigne: number): CartSummary => ({
  total_items: 1,
  subtotal: 120,
  tax_amount: 0,
  consigne_total: consigne,
  shipping_cost: 0,
  total_price: 120 + consigne,
  currency: "EUR",
});

const afficher = (ui: ReactElement) =>
  render(
    <RouterProvider
      router={createMemoryRouter([{ path: "/", element: ui }])}
    />,
  );

const texte = (root: Element) =>
  (root.textContent ?? "").replace(/\s+/g, " ").trim();

beforeAll(() => {
  // Bulle d'aide : mesure absente de jsdom.
  vi.stubGlobal(
    "ResizeObserver",
    class {
      observe() {}
      unobserve() {}
      disconnect() {}
    },
  );
});

afterEach(cleanup);

describe("texte de la consigne", () => {
  it("au panier : bulle d'aide de la pièce consignée", async () => {
    const { container } = afficher(
      <CartItemRow item={piece(35)} onDraftChange={() => {}} locked={false} />,
    );
    const etiquette = [...container.querySelectorAll("span")].find((s) =>
      /35,00\s€ consigne/.test(s.textContent ?? ""),
    );
    expect(etiquette).toBeTruthy();
    fireEvent.focus(etiquette!);
    await waitFor(() => expect(texte(document.body)).toContain(TEXTE));
    expect(texte(document.body)).not.toMatch(/restitution/);
  });

  it("au panier : rien pour une pièce sans consigne", () => {
    const { container } = afficher(
      <CartItemRow item={piece(0)} onDraftChange={() => {}} locked={false} />,
    );
    expect(texte(container)).not.toMatch(/consigne/i);
  });

  it("au paiement : encadré du résumé de commande", () => {
    const { container } = afficher(
      <CheckoutOrderSummary
        cart={{ items: [piece(35)], summary: resume(35) }}
        total={155}
      />,
    );
    expect(texte(container)).toContain(TEXTE);
    expect(texte(container)).not.toMatch(/pièces usagées/);
  });

  it("au paiement : rien pour une pièce sans consigne", () => {
    const { container } = afficher(
      <CheckoutOrderSummary
        cart={{ items: [piece(0)], summary: resume(0) }}
        total={120}
      />,
    );
    expect(texte(container)).not.toMatch(/consigne/i);
  });
});
