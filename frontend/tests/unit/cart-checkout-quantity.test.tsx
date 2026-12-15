import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { createRoutesStub, MemoryRouter } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";
import { CheckoutOrderSummary } from "~/components/checkout/CheckoutOrderSummary";
import CartPage from "~/routes/cart";
import { formatVehicleName, type VehicleCookie } from "~/utils/vehicle-cookie";

vi.mock("~/utils/analytics", () => ({ trackViewCart: vi.fn() }));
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
      expect(links()).toHaveLength(2);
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
    render(
      <MemoryRouter>
        <CheckoutOrderSummary
          cart={data}
          total={20}
          vehicle={{ ...vehicle, type_power_ps: 86 }}
        />
      </MemoryRouter>,
    );
    expect(screen.getAllByText(/2 articles/)).toHaveLength(2);
    expect(screen.queryByText(/1 article/)).toBeNull();
    expect(screen.getByText(/1.5 dCi · 86 ch/)).toBeTruthy();
  });
});
