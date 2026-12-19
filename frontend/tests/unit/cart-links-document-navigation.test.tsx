/** Liens vers /cart : navigation document, pas navigation React Router.
 *
 * Incident du 13 déc. 2026 (mandat JB, lot B) : après un rechargement
 * « manifest version mismatch » sur une page encore servie avec l'ancien
 * manifeste, React Router ne peut plus découvrir la route /cart côté client ;
 * le clic sur « Voir mon panier » n'ouvrait rien. Un lien vers /cart doit donc
 * laisser le navigateur demander le document : React Router ne doit ni
 * intercepter le clic ni naviguer lui-même. Valeurs fictives uniquement. */

import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { createRoutesStub, MemoryRouter, useLocation } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import { CartIcon } from "~/components/cart/CartIcon";
import { CheckoutOrderSummary } from "~/components/checkout/CheckoutOrderSummary";
import { CartSidebarSimple } from "~/components/navbar/CartSidebarSimple";
import { PublicBreadcrumb } from "~/components/ui/PublicBreadcrumb";
import CheckoutPage from "~/routes/checkout";
import PaymentReturnPage from "~/routes/checkout-payment-return";

const cart = {
  items: [
    {
      id: "line",
      product_id: "101",
      product_name: "Filtre fictif",
      price: 10,
      unit_price: 10,
      total_price: 10,
      quantity: 1,
    },
  ],
  summary: {
    total_items: 1,
    subtotal: 10,
    total_price: 10,
    shipping_cost: 0,
    tax_amount: 0,
    consigne_total: 0,
    currency: "EUR",
  },
};

vi.mock(import("~/hooks/useRootData"), async (importOriginal) => ({
  ...(await importOriginal()),
  useRootCart: () => cart as never,
}));
vi.mock("~/utils/analytics", () => ({
  trackViewCart: vi.fn(),
  trackBeginCheckout: vi.fn(),
  trackAddPaymentInfo: vi.fn(),
  trackPurchase: vi.fn(),
}));
vi.mock("~/utils/funnel-beacon", () => ({
  emitFunnel: vi.fn(),
  getFunnelSessionId: () => "sid-test",
  classifyReferrer: () => "direct",
}));
vi.mock(import("~/services/cart.server"), async (importOriginal) => ({
  ...(await importOriginal()),
  clearCart: vi.fn(),
  getCart: vi.fn(),
}));
vi.mock("~/services/payment.server", () => ({
  processPaymentReturn: vi.fn(),
}));

/** Clique le lien et dit si le navigateur garde la main (clic non intercepté). */
function browserNavigates(link: Element): boolean {
  let intercepted: boolean | undefined;
  const probe = (event: MouseEvent) => {
    intercepted = event.defaultPrevented;
    event.preventDefault(); // jsdom ne sait pas charger un document
  };
  document.addEventListener("click", probe);
  fireEvent.click(link);
  document.removeEventListener("click", probe);
  return intercepted === false;
}

function cartLinks(container: HTMLElement): Element[] {
  return [...container.querySelectorAll('a[href="/cart"]')];
}

function Path() {
  return <output data-testid="path">{useLocation().pathname}</output>;
}

function stub(
  path: string,
  Component: React.ComponentType,
  data: Record<string, unknown>,
) {
  const Stub = createRoutesStub([
    { id: "page", path, Component, loader: () => data },
  ]);
  return render(
    <Stub
      initialEntries={[path]}
      hydrationData={{ loaderData: { page: data } }}
    />,
  );
}

describe("liens vers /cart : le navigateur demande le document", () => {
  beforeEach(() => {
    sessionStorage.clear();
    // jsdom n'implémente pas <dialog>.showModal()/close().
    const proto = HTMLDialogElement.prototype as unknown as Record<
      string,
      unknown
    >;
    proto.showModal = function (this: HTMLDialogElement) {
      this.setAttribute("open", "");
    };
    proto.close = function (this: HTMLDialogElement) {
      this.removeAttribute("open");
      this.dispatchEvent(new Event("close"));
    };
  });
  afterEach(cleanup);

  it("icône panier de l'en-tête", () => {
    const { container } = render(
      <MemoryRouter initialEntries={["/pieces/fictif"]}>
        <CartIcon />
        <Path />
      </MemoryRouter>,
    );
    const links = cartLinks(container);
    expect(links).toHaveLength(1);
    expect(browserNavigates(links[0])).toBe(true);
    expect(screen.getByTestId("path").textContent).toBe("/pieces/fictif");
  });

  it("« Voir mon panier » du tiroir : document demandé, tiroir fermé", () => {
    const onClose = vi.fn();
    const { container } = render(
      <MemoryRouter initialEntries={["/pieces/fictif"]}>
        <CartSidebarSimple isOpen onClose={onClose} />
        <Path />
      </MemoryRouter>,
    );
    const link = screen.getByText(/Voir mon panier/).closest("a");
    expect(link?.getAttribute("href")).toBe("/cart");
    expect(cartLinks(container)).toHaveLength(1);
    expect(browserNavigates(link as Element)).toBe(true);
    expect(onClose).toHaveBeenCalledTimes(1);
    expect(screen.getByTestId("path").textContent).toBe("/pieces/fictif");
  });

  it("récapitulatif de commande : retour au panier", () => {
    const { container } = render(
      <MemoryRouter initialEntries={["/checkout"]}>
        <CheckoutOrderSummary cart={cart} total={10} vehicle={null} />
      </MemoryRouter>,
    );
    const links = cartLinks(container);
    expect(links).toHaveLength(1);
    expect(browserNavigates(links[0])).toBe(true);
  });

  it("page de commande : fil d'Ariane et récapitulatif", () => {
    const { container } = stub("/checkout", CheckoutPage, {
      cart,
      vehicle: null,
      success: true,
      error: null,
      paymentMethods: [],
    });
    const links = cartLinks(container);
    expect(links.length).toBeGreaterThanOrEqual(2);
    for (const link of links) expect(browserNavigates(link)).toBe(true);
  });

  it("page de commande en erreur : « Retour au panier »", () => {
    const { container } = stub("/checkout", CheckoutPage, {
      cart: null,
      error: "Panier indisponible (fictif)",
    });
    const links = cartLinks(container);
    expect(links).toHaveLength(1);
    expect(links[0].textContent).toContain("Retour au panier");
    expect(browserNavigates(links[0])).toBe(true);
  });

  it("retour de paiement annulé : « Modifier mon panier »", async () => {
    stub("/checkout-payment-return", PaymentReturnPage, {
      result: {
        status: "CANCELLED",
        transactionId: "AUTH-FICTIF-1",
        orderId: "ORD-FICTIF-1",
        amount: 49.9,
        date: "2026-10-04T00:00:00.000Z",
      },
    });
    const link = await screen.findByRole("link", {
      name: "Modifier mon panier",
    });
    expect(link.getAttribute("href")).toBe("/cart");
    expect(browserNavigates(link)).toBe(true);
  });

  it("fil d'Ariane : navigation document seulement sur demande", () => {
    const { container } = render(
      <MemoryRouter initialEntries={["/checkout"]}>
        <PublicBreadcrumb
          items={[
            { label: "Compte", href: "/account" },
            { label: "Panier", href: "/cart", reloadDocument: true },
            { label: "Commande" },
          ]}
        />
      </MemoryRouter>,
    );
    const account = container.querySelector('a[href="/account"]');
    expect(browserNavigates(account as Element)).toBe(false);
    expect(browserNavigates(cartLinks(container)[0])).toBe(true);
  });
});
