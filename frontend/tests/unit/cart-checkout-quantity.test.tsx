import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { renderToString } from "react-dom/server";
import { createRoutesStub } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";
import { CheckoutOrderSummary } from "~/components/checkout/CheckoutOrderSummary";
import CartPage from "~/routes/cart";
import CheckoutPage from "~/routes/checkout";
import { formatVehicleName, type VehicleCookie } from "~/utils/vehicle-cookie";

vi.mock("~/utils/analytics", () => ({
  trackViewCart: vi.fn(),
  trackBeginCheckout: vi.fn(),
  trackAddPaymentInfo: vi.fn(),
}));
vi.mock(import("~/services/cart.server"), async (importOriginal) => ({
  ...(await importOriginal()),
  clearCart: vi.fn(),
  getCart: vi.fn(),
  removeFromCart: vi.fn(),
  updateQuantity: vi.fn(),
}));

const vehicle: VehicleCookie = {
  marque_id: 1,
  marque_name: "RENAULT",
  marque_alias: "renault",
  modele_id: 2,
  modele_name: "CLIO III",
  modele_alias: "clio-iii",
  type_id: 3,
  type_name: "1.5 dCi",
  type_alias: "1-5-dci",
  selected_at: "2026-12-15",
};
function cart(quantity: number) {
  const amount = 10 * quantity;
  return {
    items: [
      {
        id: "line",
        product_id: "101",
        product_name: "Filtre fictif",
        price: 10,
        unit_price: 10,
        total_price: amount,
        quantity,
      },
    ],
    summary: {
      total_items: quantity,
      subtotal: amount,
      total_price: amount,
      shipping_cost: 0,
      tax_amount: 0,
      consigne_total: 0,
      currency: "EUR",
    },
  };
}
afterEach(() => {
  cleanup();
  localStorage.clear();
});
const REFUS =
  "Nous livrons en France métropolitaine, en Corse et à Monaco. Nous ne livrons pas à cette adresse.";

/** Panier d'une ligne, livré à l'adresse donnée. */
function renderCartFor(delivery?: object) {
  const base = cart(1);
  const Stub = createRoutesStub([
    {
      path: "/cart",
      Component: CartPage,
      HydrateFallback: () => null,
      loader: () => ({
        cart: { ...base, summary: { ...base.summary, delivery } },
        vehicle: null,
        crossSellGammes: [],
        success: true,
        error: null,
      }),
    },
  ]);
  return render(<Stub initialEntries={["/cart"]} />);
}

describe("Livraison refusée au panier (question 186)", () => {
  it.each([
    ["La Réunion", "domtom1", "à La Réunion"],
    ["étranger", "france", null],
  ])(
    "%s → aucun accès pour continuer, seul « Changer d'adresse » reste",
    async (_cas, zone, destination) => {
      const { container } = renderCartFor({
        zone,
        destination,
        free_from_subtotal: null,
        refusal: REFUS,
      });
      const suite = await screen.findByRole("button", {
        name: "Continuer vers la livraison",
      });
      expect(suite).toHaveProperty("disabled", true);
      // Le motif et le lien touchent le bouton inactif.
      const motif = suite.previousElementSibling!;
      expect(motif.getAttribute("role")).toBe("alert");
      expect(motif.textContent).toContain(REFUS);
      expect(motif.querySelector('a[href="/checkout"]')?.textContent).toBe(
        "Changer d'adresse",
      );

      const barre = screen.getByRole("toolbar");
      expect(barre.querySelector("button")).toHaveProperty("disabled", true);
      expect(barre.textContent).toContain("Livraison indisponible");
      expect(barre.textContent).toMatch(/Sous-total\D*10,00/);
      expect(barre.textContent).toContain("Changer d'adresse");

      const liens = [...container.querySelectorAll('a[href="/checkout"]')];
      expect(liens.map((lien) => lien.textContent)).toEqual([
        "Changer d'adresse",
        "Changer d'adresse",
      ]);
      expect(container.textContent).not.toContain("Total TTC");
    },
  );

  it.each([
    ["aucune adresse", undefined],
    [
      "Corse",
      {
        zone: "corse",
        destination: "en Corse",
        free_from_subtotal: null,
        refusal: null,
      },
    ],
  ])("%s → les deux accès restent ouverts", async (_cas, delivery) => {
    const { container } = renderCartFor(delivery);
    await screen.findByRole("link", { name: "Continuer vers la livraison" });
    expect(screen.getByRole("toolbar").textContent).toMatch(
      /1 article · 10,00/,
    );
    expect(container.textContent).toContain("Total TTC");
    expect(screen.queryByRole("alert")).toBeNull();
  });
});

describe("Du panier à la commande", () => {
  it.each([true, false])(
    "bloque les deux accès dès le premier clic jusqu'au retour serveur (succès %s)",
    async (success) => {
      let quantity = 1;
      let done!: () => void;
      const gate = new Promise<void>((resolve) => {
        done = resolve;
      });
      const submit = vi.fn();
      const Stub = createRoutesStub([
        {
          path: "/cart",
          Component: CartPage,
          HydrateFallback: () => null,
          loader: () => ({
            cart: cart(quantity),
            vehicle: { ...vehicle, type_power_ps: 86 },
            crossSellGammes: [],
            success: true,
            error: null,
          }),
          action: async ({ request }) => {
            const value = Number((await request.formData()).get("quantity"));
            submit(value);
            await gate;
            if (!success)
              return { success: false, error: "Modification refusée" };
            quantity = value;
            return { success: true };
          },
        },
      ]);
      const { container } = render(<Stub initialEntries={["/cart"]} />);
      const plus = await screen.findByLabelText("Augmenter la quantité");
      const links = () => container.querySelectorAll('a[href="/checkout"]');
      await waitFor(() => expect(links()).toHaveLength(2));
      fireEvent.click(plus);
      expect(links()).toHaveLength(0);
      fireEvent.click(screen.getByLabelText("Diminuer la quantité"));
      expect(links()).toHaveLength(2);
      fireEvent.click(plus);
      fireEvent.click(plus);
      try {
        expect(links()).toHaveLength(0);
        expect(
          container.querySelectorAll("button:disabled").length,
        ).toBeGreaterThanOrEqual(4);
        expect(
          screen.getByText("Vider le panier").closest("button")?.disabled,
        ).toBe(true);
        expect(screen.getByLabelText("Supprimer cet article")).toHaveProperty(
          "disabled",
          true,
        );
        expect(screen.getByText(/3 ×/).parentElement?.textContent).not.toMatch(
          /^10,00/,
        );
        await waitFor(() => expect(submit).toHaveBeenCalledWith(3));
        expect(submit).toHaveBeenCalledTimes(1);
        expect(links()).toHaveLength(0);
      } finally {
        done();
      }
      await waitFor(() => expect(links()).toHaveLength(2));
      expect(plus.parentElement?.textContent).toBe(success ? "3" : "1");
      if (!success)
        expect(screen.getByText("Modification refusée")).toBeTruthy();
      expect(screen.getByText(/1.5 dCi · 86 ch/)).toBeTruthy();
    },
  );
  it("affiche les exemplaires et conserve la motorisation sans inventer de puissance", () => {
    expect(formatVehicleName(vehicle)).toBe("RENAULT CLIO III 1.5 dCi");
    const data = cart(2);
    // Routeur de données : le récapitulatif lit les politiques du root loader.
    const Stub = createRoutesStub([
      {
        path: "/",
        Component: () => (
          <CheckoutOrderSummary
            cart={data}
            total={20}
            vehicle={{ ...vehicle, type_power_ps: 86 }}
          />
        ),
      },
    ]);
    render(<Stub />);
    expect(screen.getAllByText(/2 articles/)).toHaveLength(2);
    expect(screen.queryByText(/1 article/)).toBeNull();
    expect(screen.getByText(/1.5 dCi · 86 ch/)).toBeTruthy();
  });
});

// Avant l’arrivée du JavaScript, le HTML doit empêcher les actions sans gestionnaire.
function page(path: "/cart" | "/checkout") {
  const data = {
    cart: cart(2),
    vehicle,
    crossSellGammes: [],
    success: true,
    error: null,
    paymentMethods: [],
  };
  const Stub = createRoutesStub([
    {
      id: "page",
      path,
      Component: path === "/cart" ? CartPage : CheckoutPage,
      loader: () => data,
    },
  ]);
  return (
    <Stub
      initialEntries={[path]}
      hydrationData={{ loaderData: { page: data } }}
    />
  );
}
function html(path: "/cart" | "/checkout") {
  return new DOMParser().parseFromString(
    renderToString(page(path)),
    "text/html",
  );
}
it("panier avant React : affiche les prix et neutralise les actions de modification", () => {
  const doc = html("/cart");
  expect(doc.body.textContent).toContain("20,00");
  for (const label of [
    "Augmenter la quantité",
    "Diminuer la quantité",
    "Supprimer cet article",
  ]) {
    expect(
      doc
        .querySelector('button[aria-label="' + label + '"]')
        ?.matches(":disabled"),
    ).toBe(true);
  }
  expect(
    [...doc.querySelectorAll("button")]
      .find((b) => b.textContent?.includes("Vider le panier"))
      ?.matches(":disabled"),
  ).toBe(true);
  expect(doc.querySelector('a[href="/checkout"]')).toBeNull();
  expect(doc.body.textContent).toContain("Chargement du panier");
});
it("commande avant React : prévient la saisie perdue et la soumission native", () => {
  const doc = html("/checkout");
  expect(doc.querySelector("h1")?.textContent).toContain(
    "Finalisez votre commande",
  );
  expect(
    doc.querySelector('button[form="checkout-form"]')?.matches(":disabled"),
  ).toBe(true);
  expect(
    doc.querySelectorAll('#checkout-form input:not([type="hidden"])').length,
  ).toBeGreaterThan(0);
  for (const control of doc.querySelectorAll(
    '#checkout-form input:not([type="hidden"]), #checkout-form button, #checkout-form select, #checkout-form textarea',
  )) {
    expect(control.matches(":disabled")).toBe(true);
  }
  expect(doc.body.textContent).toContain("Chargement de la commande");
});
it("rend la saisie et la validation accessibles après le chargement", async () => {
  const { container } = render(page("/checkout"));
  await screen.findByText(/Complétez vos coordonnées/);
  expect(
    container
      .querySelector('button[form="checkout-form"]')
      ?.matches(":enabled"),
  ).toBe(true);
  expect(
    container
      .querySelector('#checkout-form input:not([type="hidden"])')
      ?.matches(":disabled"),
  ).toBe(false);
});
