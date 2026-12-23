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
 * Mandat IC, complément 1 — page de commande : le total suit la zone de l'adresse,
 * et aucun paiement ne part tant que le port affiché ne vaut pas pour elle.
 */
const toastError = vi.hoisted(() => vi.fn());
vi.mock("sonner", () => ({ toast: { error: toastError } }));
vi.mock("~/utils/analytics", () => ({
  trackBeginCheckout: vi.fn(),
  trackAddPaymentInfo: vi.fn(),
}));
vi.mock("~/utils/logger", () => ({
  logger: { error: vi.fn(), warn: vi.fn(), log: vi.fn(), debug: vi.fn() },
}));

const action = vi.fn();
const postShipping = vi.fn();
let delivery: object | undefined;

beforeEach(() => {
  delivery = undefined;
  toastError.mockReset();
  action.mockReset().mockResolvedValue({ ok: false, error: "fin du test" });
  postShipping.mockReset().mockImplementation(async (init: RequestInit) => {
    expect(JSON.parse(String(init.body))).toEqual({
      postalCode: "97400",
      country: "France",
    });
    delivery = {
      zone: "domtom1",
      destination: "à La Réunion",
      free_from_subtotal: null,
    };
    return new Response(JSON.stringify({ shipping: { zone: "domtom1" } }));
  });
  vi.stubGlobal(
    "fetch",
    vi.fn(async (url: string, init: RequestInit) =>
      url === "/api/cart/shipping"
        ? postShipping(init)
        : new Response(JSON.stringify({ features: [] })),
    ),
  );
  Element.prototype.scrollIntoView = vi.fn();
});
afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

/** Client connecté à La Réunion, adresse complète : la page ouvre le paiement. */
function renderCheckout(
  profile: { zipCode?: string; city?: string; country?: string } = {},
) {
  const Stub = createRoutesStub([
    {
      path: "/checkout",
      Component: CheckoutPage as never,
      action,
      loader: () => ({
        user: { id: "1", email: "client@example.com" },
        userProfile: {
          firstName: "Jean",
          lastName: "Test",
          address: "1 rue de Paris",
          zipCode: "97400",
          city: "Saint-Denis",
          country: "France",
          phone: "0262000000",
          ...profile,
        },
        vehicle: null,
        paymentMethods: [
          {
            id: "cyberplus",
            name: "Carte",
            description: "",
            enabled: true,
            isDefault: true,
          },
        ],
        cart: {
          items: [{ id: "1", product_id: "42", quantity: 1, price: 54.38 }],
          summary: {
            total_items: 1,
            subtotal: 54.38,
            tax_amount: 0,
            consigne_total: 0,
            currency: "EUR",
            shipping_cost: delivery ? 28.6 : 9.9,
            total_price: delivery ? 82.98 : 64.28,
            delivery,
          },
        },
      }),
    },
  ]);
  return render(<Stub initialEntries={["/checkout"]} />);
}

const pay = async () => {
  fireEvent.click(await screen.findByRole("checkbox"));
  fireEvent.submit(document.querySelector("#checkout-form")!);
};

describe("Commande livrée hors métropole", () => {
  it("affiche le total de la zone avant d'accepter le paiement", async () => {
    renderCheckout();
    await pay();
    expect(toastError).toHaveBeenCalledWith(
      expect.stringContaining("Calcul des frais de port en cours"),
    );
    expect(action).not.toHaveBeenCalled();

    await waitFor(() =>
      expect(document.body.textContent).toMatch(/Payer 82,98/),
    );
    expect(document.body.textContent).not.toMatch(/64,28/);
    // Aucun délai sourcé pour les DOM-TOM : pas de date de métropole.
    expect(document.body.textContent).toContain("Expédié sous 24-48h");
    expect(document.body.textContent).not.toMatch(/Livraison estim/);
    fireEvent.submit(document.querySelector("#checkout-form")!);
    await waitFor(() => expect(action).toHaveBeenCalledTimes(1));
  });

  it("port non calculé → message, aucun paiement, nouvel essai possible", async () => {
    postShipping.mockResolvedValueOnce(new Response("", { status: 500 }));
    renderCheckout();
    const retry = await screen.findByRole("button", { name: "Réessayer" });
    await pay();
    expect(action).not.toHaveBeenCalled();

    fireEvent.click(retry);
    await waitFor(() =>
      expect(document.body.textContent).toMatch(/Payer 82,98/),
    );
    expect(screen.queryByRole("alert")).toBeNull();
  });
});

describe("Adresse non servie (question 73)", () => {
  const REFUS =
    "Nous ne livrons pas cette adresse en ligne. Contactez-nous au 01 48 47 96 27 ou par le formulaire.";

  beforeEach(() => {
    postShipping.mockImplementation(async (init: RequestInit) => {
      const { country } = JSON.parse(String(init.body));
      const refusal = country === "France" ? null : REFUS;
      delivery = {
        zone: "france",
        destination: null,
        free_from_subtotal: null,
        refusal,
      };
      return new Response(
        JSON.stringify({ shipping: { zone: "france", refusal } }),
      );
    });
  });

  it("adresse belge enregistrée → motif affiché, aucun paiement possible", async () => {
    renderCheckout({ zipCode: "1000", country: "BELGIQUE" });
    expect((await screen.findByRole("alert")).textContent).toContain(REFUS);
    expect(document.body.textContent).toContain("Indisponible");
    expect(document.body.textContent).not.toMatch(/Offerte|Livraison estim/);
    // Barre du bas (mobile) : plus de montant à payer.
    expect(
      screen.getByRole("button", { name: "Livraison indisponible" }),
    ).toHaveProperty("disabled", true);

    await pay();
    expect(toastError).toHaveBeenLastCalledWith(REFUS);
    expect(action).not.toHaveBeenCalled();
  });

  it("« Autre pays » choisi → refus immédiat ; retour en France → levé", async () => {
    renderCheckout({ zipCode: "600", country: "France" });
    // Code incomplet : l'adresse s'ouvre, le paiement non.
    const pays = await screen.findByLabelText<HTMLSelectElement>(/^Pays/);
    expect(pays.selectedOptions[0].textContent).toBe("France métropolitaine");
    fireEvent.click(
      screen.getByRole("button", { name: "Continuer vers le paiement" }),
    );
    expect(document.body.textContent).toContain(
      "Code postal invalide : 5 chiffres attendus.",
    );
    expect(postShipping).not.toHaveBeenCalled();

    fireEvent.change(pays, { target: { value: "Autre pays" } });
    expect((await screen.findByRole("alert")).textContent).toContain(REFUS);
    expect(
      screen.getByRole("button", { name: "Continuer vers le paiement" }),
    ).toHaveProperty("disabled", true);

    fireEvent.change(pays, { target: { value: "France" } });
    fireEvent.change(screen.getByLabelText(/^Code postal/), {
      target: { value: "06000" },
    });
    await waitFor(() => expect(screen.queryByRole("alert")).toBeNull());
  });
});

describe("Zéro initial perdu sur une fiche (mandat LS-5)", () => {
  const codePostal = () =>
    screen.findByLabelText<HTMLInputElement>(/^Code postal/);

  it("fiche « 6000 », France → 06000 montré au client, qui confirme", async () => {
    renderCheckout({ zipCode: "6000", city: "Nice", country: "France" });
    expect((await codePostal()).value).toBe("06000");
    expect(document.body.textContent).toContain(
      "Zéro ajouté au code enregistré (6000)",
    );
    // Pas de saut au paiement : l'adresse reste ouverte.
    screen.getByRole("button", { name: "Continuer vers le paiement" });
  });

  it("saisie « 7500 » puis sortie du champ → inchangée", async () => {
    renderCheckout({ zipCode: "6000", city: "Nice", country: "France" });
    const champ = await codePostal();
    fireEvent.change(champ, { target: { value: "7500" } });
    fireEvent.blur(champ);
    expect(champ.value).toBe("7500");
    expect(document.body.textContent).not.toContain("Zéro ajouté");
    fireEvent.change(champ, { target: { value: "75001" } });
    expect(champ.value).toBe("75001");
  });

  it("fiche belge « 1000 » → aucun zéro ajouté", async () => {
    renderCheckout({ zipCode: "1000", country: "BELGIQUE" });
    await screen.findByRole("alert");
    expect(document.body.textContent).not.toContain("01000");
  });
});
