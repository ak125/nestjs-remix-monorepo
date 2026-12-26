import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { createRoutesStub } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import CheckoutPage from "~/routes/checkout";

/**
 * Mandat LS-13 — la saisie de l'invité reste en mémoire tant que la page est
 * ouverte : rien n'est écrit dans le navigateur, et l'ancienne clé est effacée.
 */
vi.mock("sonner", () => ({ toast: { error: vi.fn() } }));
vi.mock("~/utils/analytics", () => ({
  trackBeginCheckout: vi.fn(),
  trackAddPaymentInfo: vi.fn(),
}));
vi.mock("~/utils/logger", () => ({
  logger: { error: vi.fn(), warn: vi.fn(), log: vi.fn(), debug: vi.fn() },
}));

const LEGACY_KEY = "automecanik_checkout";
const EMAIL = "invite@example.com";
const ADDRESS = {
  firstName: "Camille",
  lastName: "Durand",
  address: "12 rue des Essais",
  phone: "0600000000",
  zipCode: "20200",
  city: "Bastia",
};

beforeEach(() => {
  localStorage.clear();
  sessionStorage.clear();
  vi.stubGlobal(
    "fetch",
    vi.fn(
      async (url: string) =>
        new Response(
          JSON.stringify(
            url === "/auth/check-email"
              ? { exists: false }
              : url === "/api/cart/shipping"
                ? { shipping: { zone: "corse" } }
                : { features: [] },
          ),
        ),
    ),
  );
  Element.prototype.scrollIntoView = vi.fn();
});
afterEach(() => {
  cleanup();
  vi.restoreAllMocks();
  vi.unstubAllGlobals();
});

function renderGuestCheckout() {
  const Stub = createRoutesStub([
    {
      path: "/checkout",
      Component: CheckoutPage as never,
      loader: () => ({
        user: null,
        vehicle: null,
        paymentMethods: [],
        cart: {
          items: [{ id: "1", product_id: "42", quantity: 1, price: 54.38 }],
          summary: {
            total_items: 1,
            subtotal: 54.38,
            tax_amount: 0,
            consigne_total: 0,
            currency: "EUR",
            shipping_cost: 12.3,
            total_price: 66.68,
            delivery: {
              zone: "corse",
              destination: "en Corse",
              free_from_subtotal: null,
            },
          },
        },
      }),
    },
  ]);
  return render(<Stub initialEntries={["/checkout"]} />);
}

const field = (id: string) =>
  document.querySelector<HTMLInputElement>(`input#${id}`)!;

async function fillGuestForm() {
  await waitFor(() => expect(field("guestEmail")).not.toBeNull());
  fireEvent.change(field("guestEmail"), { target: { value: EMAIL } });
  fireEvent.click(screen.getByRole("button", { name: "Continuer" }));
  await waitFor(() => expect(field("address")).not.toBeNull());
  for (const [id, value] of Object.entries(ADDRESS)) {
    fireEvent.change(field(id), { target: { value } });
  }
}

const expectFormKept = () => {
  expect(field("guestEmail").value).toBe(EMAIL);
  for (const [id, value] of Object.entries(ADDRESS)) {
    expect(field(id).value).toBe(value);
  }
};

describe("Saisie de l'invité dans le tunnel (mandat LS-13)", () => {
  it("rien de personnel dans le navigateur, ancienne clé effacée sans être relue", async () => {
    localStorage.setItem(
      LEGACY_KEY,
      JSON.stringify({
        guestEmail: "ancien@example.com",
        shippingAddress: { address: "1 rue Ancienne", zipCode: "75001" },
      }),
    );
    const setItem = vi.spyOn(Storage.prototype, "setItem");
    renderGuestCheckout();
    await waitFor(() => expect(field("guestEmail")).not.toBeNull());
    expect(field("guestEmail").value).toBe("");
    expect(localStorage.getItem(LEGACY_KEY)).toBeNull();

    await fillGuestForm();
    // Port demandé pour cette adresse : tous les effets de la saisie ont joué.
    await waitFor(() =>
      expect(fetch).toHaveBeenCalledWith(
        "/api/cart/shipping",
        expect.anything(),
      ),
    );
    expectFormKept();

    const written = JSON.stringify([
      setItem.mock.calls,
      { ...localStorage },
      { ...sessionStorage },
      document.cookie,
    ]);
    for (const value of [EMAIL, ...Object.values(ADDRESS)]) {
      expect(written).not.toContain(value);
    }
    expect(localStorage.getItem(LEGACY_KEY)).toBeNull();
  });

  it("stockage du navigateur indisponible → la page s'ouvre et garde la saisie", async () => {
    vi.spyOn(window, "localStorage", "get").mockImplementation(() => {
      throw new DOMException("bloqué", "SecurityError");
    });
    renderGuestCheckout();
    await fillGuestForm();
    expectFormKept();
  });
});

describe("Invité livré outre-mer (question 186)", () => {
  const REFUS =
    "Nous livrons en France métropolitaine, en Corse et à Monaco. Nous ne livrons pas à cette adresse.";

  it("code postal de La Réunion saisi → motif affiché, étape bloquée", async () => {
    vi.stubGlobal(
      "fetch",
      vi.fn(async (url: string, init?: RequestInit) => {
        if (url === "/auth/check-email")
          return new Response(JSON.stringify({ exists: false }));
        if (url !== "/api/cart/shipping")
          return new Response(JSON.stringify({ features: [] }));
        const refused = JSON.parse(String(init?.body)).postalCode === "97400";
        return new Response(
          JSON.stringify({
            shipping: refused
              ? { zone: "domtom1", refusal: REFUS }
              : { zone: "corse", refusal: null },
          }),
        );
      }),
    );
    renderGuestCheckout();
    await fillGuestForm();
    expect(screen.queryByRole("alert")).toBeNull();

    fireEvent.change(field("zipCode"), { target: { value: "97400" } });
    expect((await screen.findByRole("alert")).textContent).toContain(REFUS);
    expect(
      screen.getByRole("button", { name: "Continuer vers le paiement" }),
    ).toHaveProperty("disabled", true);

    fireEvent.change(field("zipCode"), { target: { value: "20200" } });
    await waitFor(() => expect(screen.queryByRole("alert")).toBeNull());
  });
});
