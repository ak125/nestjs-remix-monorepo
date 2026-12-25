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
      postalCode: "20200",
      country: "France",
    });
    delivery = {
      zone: "corse",
      destination: "en Corse",
      free_from_subtotal: null,
      estimate: { from: "2026-12-31", to: "2027-01-06" },
    };
    return new Response(JSON.stringify({ shipping: { zone: "corse" } }));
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

/** Client connecté en Corse, adresse complète : la page ouvre le paiement. */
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
          zipCode: "20200",
          city: "Bastia",
          country: "France",
          phone: "0400000000",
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
            shipping_cost: delivery ? 12.3 : 9.9,
            total_price: delivery ? 66.68 : 64.28,
            delivery,
          },
        },
      }),
    },
  ]);
  return render(<Stub initialEntries={["/checkout"]} />);
}

/** Étapes cochées en vert, en haut de page et sur la section de livraison. */
const etapesVertes = () =>
  document.querySelectorAll(
    'nav[aria-label="Étapes de la commande"] .bg-emerald-500, h3 .bg-emerald-500',
  ).length;

const pay = async () => {
  fireEvent.click(await screen.findByRole("checkbox"));
  fireEvent.submit(document.querySelector("#checkout-form")!);
};

describe("Commande livrée en Corse", () => {
  it("affiche le total de la zone avant d'accepter le paiement", async () => {
    renderCheckout();
    await pay();
    expect(toastError).toHaveBeenCalledWith(
      expect.stringContaining("Calcul des frais de port en cours"),
    );
    expect(action).not.toHaveBeenCalled();

    await waitFor(() =>
      expect(document.body.textContent).toMatch(/Payer 66,68/),
    );
    expect(etapesVertes()).toBeGreaterThan(0);
    expect(document.body.textContent).not.toMatch(/64,28/);
    // Dates de la Corse, calculées par le serveur.
    expect(document.body.textContent).toContain("Expédié sous 24-48h");
    expect(document.body.textContent).toContain(
      "Livraison estimée du jeudi 31 décembre au mercredi 6 janvier",
    );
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
      expect(document.body.textContent).toMatch(/Payer 66,68/),
    );
    expect(screen.queryByRole("alert")).toBeNull();
  });
});

describe("Adresse non servie (questions 73 et 186)", () => {
  const REFUS =
    "Nous livrons en France métropolitaine, en Corse et à Monaco. Nous ne livrons pas à cette adresse.";

  beforeEach(() => {
    postShipping.mockImplementation(async (init: RequestInit) => {
      const { country, postalCode } = JSON.parse(String(init.body));
      const refusal =
        country === "France" && !postalCode.startsWith("97") ? null : REFUS;
      delivery = {
        zone: "france",
        destination: null,
        free_from_subtotal: null,
        refusal,
        estimate: refusal ? null : { from: "2026-12-29", to: "2027-01-04" },
      };
      return new Response(
        JSON.stringify({ shipping: { zone: "france", refusal } }),
      );
    });
  });

  /** Sous le refus : adresse ouverte, rien de validé, rien à payer. */
  const expectAdresseOuverteSansPaiement = () => {
    expect(etapesVertes()).toBe(0);
    expect(document.querySelectorAll("[name=paymentMethod]")).toHaveLength(0);
    expect(screen.queryByRole("button", { name: /Payer/ })).toBeNull();
    expect(screen.getByLabelText(/^Code postal/)).toHaveProperty(
      "disabled",
      false,
    );
    expect(
      screen.getByRole("button", { name: "Continuer vers le paiement" }),
    ).toHaveProperty("disabled", true);
    // Barre du bas (mobile) : plus de montant à payer.
    expect(
      screen.getByRole("button", { name: "Livraison indisponible" }),
    ).toHaveProperty("disabled", true);
  };

  it.each([
    ["BELGIQUE", "1000"],
    ["France", "97400"],
    ["LA REUNION", "97400"],
    ["Guadeloupe", "97110"],
  ])(
    "compte, adresse enregistrée %s %s → étape de livraison ouverte, aucun paiement",
    async (country, zipCode) => {
      renderCheckout({ zipCode, city: "Saint-Denis", country });
      expect((await screen.findByRole("alert")).textContent).toContain(REFUS);
      expect(document.body.textContent).toContain("Indisponible");
      expect(document.body.textContent).not.toMatch(/Offerte|Livraison estim/);
      expectAdresseOuverteSansPaiement();

      // Écran contourné (formulaire envoyé quand même) : rien ne part.
      fireEvent.submit(document.querySelector("#checkout-form")!);
      expect(toastError).toHaveBeenLastCalledWith(REFUS);
      expect(action).not.toHaveBeenCalled();

      // Le client choisit la métropole : il n'est bloqué nulle part.
      const code = screen.getByLabelText(/^Code postal/);
      fireEvent.change(screen.getByLabelText(/^Pays/), {
        target: { value: "France" },
      });
      fireEvent.change(code, { target: { value: "7" } });
      expect(document.body.contains(code)).toBe(true);
      expect(screen.queryByRole("button", { name: /Payer/ })).toBeNull();
      fireEvent.change(code, { target: { value: "75002" } });
      await waitFor(() => expect(screen.queryByRole("alert")).toBeNull());
      const suite = screen.getByRole("button", {
        name: "Continuer vers le paiement",
      });
      expect(suite).toHaveProperty("disabled", false);
      fireEvent.click(suite);
      await waitFor(() =>
        expect(
          screen.getAllByRole("button", { name: /Payer/ }).length,
        ).toBeGreaterThan(0),
      );
      expect(etapesVertes()).toBeGreaterThan(0);
      await pay();
      await waitFor(() => expect(action).toHaveBeenCalledTimes(1));
    },
  );

  it("panier déjà refusé → l'étape de paiement ne s'ouvre à aucun moment", async () => {
    delivery = {
      zone: "domtom1",
      destination: "à La Réunion",
      free_from_subtotal: null,
      refusal: REFUS,
    };
    renderCheckout({ zipCode: "97400", city: "Saint-Denis" });
    await screen.findByText("Finalisez votre commande");
    // Avant même la réponse du serveur pour cette adresse.
    expect(postShipping).not.toHaveBeenCalled();
    expect(etapesVertes()).toBe(0);
    expect(document.querySelectorAll("[name=paymentMethod]")).toHaveLength(0);
    expect(screen.queryByRole("button", { name: /Payer/ })).toBeNull();
    await screen.findByRole("alert");
    expectAdresseOuverteSansPaiement();
  });

  it("liste des pays : aucun territoire d'outre-mer proposé", async () => {
    renderCheckout({ zipCode: "600", country: "France" });
    const pays = await screen.findByLabelText<HTMLSelectElement>(/^Pays/);
    expect([...pays.options].map((option) => option.value)).toEqual([
      "France",
      "Corse",
      "Monaco",
      "Autre pays",
    ]);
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

  it("code proposé → ni port ni panier avant la confirmation du client", async () => {
    const envois: unknown[] = [];
    postShipping.mockImplementation(async (init: RequestInit) => {
      envois.push(JSON.parse(String(init.body)));
      delivery = { zone: "france", free_from_subtotal: 150 };
      return new Response(JSON.stringify({ shipping: { zone: "france" } }));
    });
    // Fiche belge enregistrée à tort en France : 01000 est une autre commune.
    renderCheckout({ zipCode: "1000", city: "Bruxelles", country: "France" });
    expect((await codePostal()).value).toBe("01000");

    // Au-delà du délai de saisie (300 ms), rien n'est parti au serveur.
    await new Promise((resolve) => setTimeout(resolve, 600));
    expect(envois).toEqual([]);
    expect(document.body.textContent).toContain("À calculer");
    expect(document.body.textContent).toMatch(/Total hors livraison54,38/);
    expect(document.body.textContent).not.toMatch(/9,90|64,28|Payer/);
    fireEvent.submit(document.querySelector("#checkout-form")!);
    expect(action).not.toHaveBeenCalled();

    fireEvent.click(
      screen.getByRole("button", { name: "Continuer vers le paiement" }),
    );
    await waitFor(() =>
      expect(envois).toEqual([{ postalCode: "01000", country: "France" }]),
    );
    await waitFor(() =>
      expect(document.body.textContent).toMatch(/Payer 66,68/),
    );
    expect(document.body.textContent).not.toContain("À calculer");
  });

  it("code proposé puis remplacé par le client → port de sa saisie", async () => {
    const envois: unknown[] = [];
    postShipping.mockImplementation(async (init: RequestInit) => {
      envois.push(JSON.parse(String(init.body)));
      return new Response(JSON.stringify({ shipping: { zone: "france" } }));
    });
    renderCheckout({ zipCode: "1000", city: "Lyon", country: "France" });
    fireEvent.change(await codePostal(), { target: { value: "69001" } });
    await waitFor(() =>
      expect(envois).toEqual([{ postalCode: "69001", country: "France" }]),
    );
  });

  describe("recherche de la ville (mandat LS-7)", () => {
    const villes: string[] = [];
    beforeEach(() => {
      villes.length = 0;
      vi.stubGlobal(
        "fetch",
        vi.fn(async (url: string) => {
          if (url === "/api/cart/shipping")
            return new Response(
              JSON.stringify({ shipping: { zone: "france" } }),
            );
          villes.push(new URL(url).searchParams.get("postcode") ?? "");
          return new Response(
            JSON.stringify({
              features: [{ properties: { city: "Commune trouvée" } }],
            }),
          );
        }),
      );
    });
    const ville = () => screen.getByLabelText<HTMLInputElement>(/^Ville/);

    it("code proposé non confirmé, fiche sans ville → aucun appel, ville vide", async () => {
      renderCheckout({ zipCode: "1000", city: "", country: "France" });
      expect((await codePostal()).value).toBe("01000");
      await new Promise((resolve) => setTimeout(resolve, 600));
      expect(villes).toEqual([]);
      expect(ville().value).toBe("");
    });

    it("code proposé puis confirmé → recherche de la ville avec ce code", async () => {
      renderCheckout({ zipCode: "1000", city: "Péronnas", country: "France" });
      await codePostal();
      expect(villes).toEqual([]);
      fireEvent.click(
        screen.getByRole("button", { name: "Continuer vers le paiement" }),
      );
      fireEvent.click(await screen.findByRole("button", { name: /Modifier/ }));
      await waitFor(() => expect(villes).toContain("01000"));
      expect(ville().value).toBe("Péronnas");
    });

    it("code saisi par le client, même identique au code proposé → ville trouvée", async () => {
      renderCheckout({ zipCode: "1000", city: "", country: "France" });
      const champ = await codePostal();
      fireEvent.change(champ, { target: { value: "0100" } });
      expect(villes).toEqual([]);
      fireEvent.change(champ, { target: { value: "01000" } });
      await waitFor(() => expect(ville().value).toBe("Commune trouvée"));
      expect(villes).toEqual(["01000"]);
      expect(document.body.textContent).not.toContain("À calculer");
    });

    it("fiche à cinq chiffres sans ville → recherche dès l'ouverture", async () => {
      renderCheckout({ zipCode: "69001", city: "", country: "France" });
      await codePostal();
      await waitFor(() => expect(ville().value).toBe("Commune trouvée"));
      expect(villes).toEqual(["69001"]);
    });
  });

  it("fiche belge « 1000 » → aucun zéro ajouté", async () => {
    renderCheckout({ zipCode: "1000", country: "BELGIQUE" });
    await screen.findByRole("alert");
    expect(document.body.textContent).not.toContain("01000");
  });
});
