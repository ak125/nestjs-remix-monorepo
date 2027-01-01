import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
  within,
} from "@testing-library/react";
import { createRoutesStub } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import CheckoutPage from "~/routes/checkout";

/**
 * Barre du bas (téléphone) à l'étape de livraison : son bouton fait avancer le
 * client d'une étape. Champ obligatoire vide : le navigateur le signale lui-même.
 * Barre masquée (ordinateur) : la touche Entrée garde son effet d'avant.
 */
vi.mock("sonner", () => ({ toast: { error: vi.fn() } }));
vi.mock("~/utils/analytics", () => ({
  trackBeginCheckout: vi.fn(),
  trackAddPaymentInfo: vi.fn(),
}));
vi.mock("~/utils/logger", () => ({
  logger: { error: vi.fn(), warn: vi.fn(), log: vi.fn(), debug: vi.fn() },
}));

const COMPLETE_PROFILE = {
  firstName: "Jean",
  lastName: "Test",
  address: "1 rue de Paris",
  zipCode: "75002",
  city: "Paris",
  country: "France",
  phone: "0600000000",
};

const action = vi.fn();
const login = vi.fn();
const checkEmail = vi.fn();
let delivery: object | undefined;
let isBarShown = true;

beforeEach(() => {
  delivery = undefined;
  isBarShown = true;
  action.mockReset().mockResolvedValue({ ok: false, error: "fin du test" });
  login.mockReset().mockImplementation(
    async () =>
      new Response(JSON.stringify({ message: "Identifiants refusés" }), {
        status: 401,
      }),
  );
  checkEmail.mockReset().mockImplementation(async (email: string) => ({
    exists: email.startsWith("compte"),
  }));
  vi.stubGlobal(
    "fetch",
    vi.fn(async (url: string, init: RequestInit) => {
      if (url === "/auth/check-email")
        return new Response(
          JSON.stringify(await checkEmail(JSON.parse(String(init.body)).email)),
        );
      if (url === "/auth/login") return login(JSON.parse(String(init.body)));
      if (url === "/api/cart/shipping") {
        delivery = { zone: "france", destination: null, estimate: null };
        return new Response(JSON.stringify({ shipping: { zone: "france" } }));
      }
      return new Response(JSON.stringify({ features: [] }));
    }),
  );
  Element.prototype.scrollIntoView = vi.fn();
  // jsdom ne met rien en page : seule la barre décide ici si elle est affichée.
  vi.spyOn(Element.prototype, "getClientRects").mockImplementation(
    () => (isBarShown ? [{}] : []) as unknown as DOMRectList,
  );
});
afterEach(() => {
  cleanup();
  vi.restoreAllMocks();
  vi.unstubAllGlobals();
});

function renderCheckout(
  user: object | null = null,
  userProfile: object | null = null,
) {
  const Stub = createRoutesStub([
    {
      path: "/checkout",
      Component: CheckoutPage as never,
      action,
      loader: async () => {
        // Comme en vrai : la page se recharge après la réponse à l'envoi.
        await new Promise((resolve) => setTimeout(resolve, 20));
        return {
          user,
          userProfile,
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
              shipping_cost: 9.9,
              total_price: 64.28,
              delivery,
            },
          },
        };
      },
    },
  ]);
  render(<Stub initialEntries={["/checkout"]} />);
}
async function renderGuestCheckout() {
  renderCheckout();
  await screen.findByLabelText(/^Adresse email/);
}

const bar = () => within(screen.getByRole("toolbar")).getByRole("button");
const tapBar = () => fireEvent.click(bar());
const type = (label: RegExp, value: string) =>
  fireEvent.change(screen.getByLabelText(label), { target: { value } });
const fillAddress = () => {
  type(/^Prénom/, "Jean");
  type(/^Nom/, "Test");
  type(/^Adresse \*/, "1 rue de Paris");
  type(/^Téléphone/, "0600000000");
  type(/^Code postal/, "75002");
  type(/^Ville/, "Paris");
};
const password = () => screen.getByLabelText<HTMLInputElement>("Mot de passe");
const paiementTrigger = () =>
  screen.getByRole("button", { name: /Paiement sécurisé$/ });

describe("Barre du bas, étape de livraison, invité", () => {
  it("email saisi → l'adresse s'ouvre et reçoit le curseur", async () => {
    await renderGuestCheckout();
    type(/^Adresse email/, "client@example.com");
    tapBar();
    const firstName = await screen.findByLabelText(/^Prénom/);
    await waitFor(() => expect(document.activeElement).toBe(firstName));
    expect(action).not.toHaveBeenCalled();
  });

  it("adresse complète → le paiement s'ouvre, puis une seule commande part", async () => {
    let answer: (value: object) => void = () => {};
    action.mockImplementation(
      () => new Promise((resolve) => (answer = resolve)),
    );
    await renderGuestCheckout();
    type(/^Adresse email/, "client@example.com");
    tapBar();
    await screen.findByLabelText(/^Prénom/);
    fillAddress();
    expect(bar().textContent).toBe("Continuer la commande");
    tapBar();
    const terms = await screen.findByRole("checkbox");
    await waitFor(() => expect(document.activeElement).toBe(paiementTrigger()));
    await waitFor(() => expect(delivery).toBeDefined());
    fireEvent.click(terms);
    await waitFor(() => expect(bar().className).not.toContain("bg-cta/70"));
    expect(bar().textContent).toMatch(/^Payer 64,28/);
    expect(action).not.toHaveBeenCalled();

    tapBar();
    tapBar();
    await waitFor(() => expect(bar()).toHaveProperty("disabled", true));
    tapBar();
    expect(action).toHaveBeenCalledTimes(1);
    answer({ ok: false, error: "fin du test" });
    await waitFor(() => expect(bar()).toHaveProperty("disabled", false));
    expect(action).toHaveBeenCalledTimes(1);
  });
});

describe("Barre du bas, compte existant", () => {
  const recognise = async (email: string) => {
    type(/^Adresse email/, email);
    tapBar();
    await screen.findByLabelText("Mot de passe");
  };

  it("le mot de passe reçoit le curseur ; vide, rien ne part", async () => {
    await renderGuestCheckout();
    await recognise("compte-a@example.com");
    await waitFor(() => expect(document.activeElement).toBe(password()));
    bar().focus();
    tapBar();
    expect(document.activeElement).toBe(password());
    expect(login).not.toHaveBeenCalled();
  });

  it("connexion refusée → erreur annoncée, liée au champ, curseur dessus", async () => {
    await renderGuestCheckout();
    await recognise("compte-a@example.com");
    fireEvent.change(password(), { target: { value: "secret-a" } });
    tapBar();
    const error = await screen.findByRole("alert");
    expect(error.textContent).toBe("Identifiants refusés");
    expect(password().getAttribute("aria-describedby")).toBe(error.id);
    expect(password().getAttribute("aria-invalid")).toBe("true");
    await waitFor(() => expect(document.activeElement).toBe(password()));
    expect(login).toHaveBeenCalledTimes(1);
  });

  it("connexion réussie → page de commande rechargée, aucune commande", async () => {
    const location = { href: "" };
    login.mockImplementation(
      async () => new Response(JSON.stringify({ success: true })),
    );
    await renderGuestCheckout();
    await recognise("compte-a@example.com");
    fireEvent.change(password(), { target: { value: "secret-a" } });
    vi.stubGlobal("location", location);
    tapBar();
    await waitFor(() => expect(location.href).toBe("/checkout"));
    expect(login).toHaveBeenCalledWith({
      email: "compte-a@example.com",
      password: "secret-a",
    });
    expect(action).not.toHaveBeenCalled();
  });

  it.each([
    [
      "Utiliser un autre email",
      () =>
        fireEvent.click(
          screen.getByRole("button", { name: "Utiliser un autre email" }),
        ),
    ],
    ["email retapé", () => {}],
  ])(
    "changement de compte (%s) → le mot de passe du premier ne part jamais",
    async (_, leave) => {
      await renderGuestCheckout();
      await recognise("compte-a@example.com");
      fireEvent.change(password(), { target: { value: "secret-a" } });
      tapBar();
      await screen.findByText("Identifiants refusés");
      leave();
      await recognise("compte-b@example.com");
      expect(password().value).toBe("");
      expect(screen.queryByText("Identifiants refusés")).toBeNull();
      // Champ vide : aucune des trois voies n'envoie quoi que ce soit.
      for (const send of [
        tapBar,
        () =>
          fireEvent.click(screen.getByRole("button", { name: "Se connecter" })),
        () => fireEvent.keyDown(password(), { key: "Enter" }),
      ]) {
        bar().focus();
        send();
        expect(document.activeElement).toBe(password());
        expect(login).toHaveBeenCalledTimes(1);
      }
      fireEvent.change(password(), { target: { value: "secret-b" } });
      tapBar();
      expect(login).toHaveBeenCalledTimes(2);
      expect(login).toHaveBeenLastCalledWith({
        email: "compte-b@example.com",
        password: "secret-b",
      });
      await screen.findByText("Identifiants refusés");
    },
  );

  it("vérification ou connexion d'une adresse remplacée → réponse ignorée", async () => {
    const answers: Record<string, (value: { exists: boolean }) => void> = {};
    checkEmail.mockImplementation(
      (email: string) => new Promise((resolve) => (answers[email] = resolve)),
    );
    let refuse: (value: Response) => void = () => {};
    login.mockImplementation(
      () => new Promise((resolve) => (refuse = resolve)),
    );
    await renderGuestCheckout();
    type(/^Adresse email/, "compte-a@example.com");
    tapBar();
    type(/^Adresse email/, "compte-b@example.com");
    answers["compte-a@example.com"]({ exists: true });
    await new Promise((resolve) => setTimeout(resolve, 50));
    expect(screen.queryByLabelText("Mot de passe")).toBeNull();

    tapBar();
    answers["compte-b@example.com"]({ exists: true });
    await screen.findByLabelText("Mot de passe");
    fireEvent.change(password(), { target: { value: "secret-b" } });
    tapBar();
    type(/^Adresse email/, "compte-c@example.com");
    refuse(
      new Response(JSON.stringify({ message: "Identifiants refusés" }), {
        status: 401,
      }),
    );
    tapBar();
    answers["compte-c@example.com"]({ exists: true });
    await screen.findByLabelText("Mot de passe");
    expect(screen.queryByText("Identifiants refusés")).toBeNull();
  });
});

describe("Client connecté", () => {
  const USER = { id: "1", email: "client@example.com" };

  it("adresse enregistrée complète → le paiement est ouvert dès l'arrivée", async () => {
    renderCheckout(USER, COMPLETE_PROFILE);
    await screen.findByRole("checkbox");
    expect(bar().textContent).toMatch(/^Payer 64,28/);
  });

  it("adresse à compléter → la barre ouvre le paiement une fois remplie", async () => {
    renderCheckout(USER, { ...COMPLETE_PROFILE, city: "" });
    type(/^Ville/, (await screen.findByLabelText(/^Ville/)) && "Paris");
    tapBar();
    await screen.findByRole("checkbox");
    expect(action).not.toHaveBeenCalled();
  });

  it("ordinateur, barre masquée → Entrée n'ouvre pas le paiement", async () => {
    isBarShown = false;
    renderCheckout(USER, { ...COMPLETE_PROFILE, city: "" });
    const city = await screen.findByLabelText<HTMLInputElement>(/^Ville/);
    type(/^Ville/, "Paris");
    city.focus();
    // Entrée dans un champ : le navigateur active le bouton d'envoi, même masqué.
    tapBar();
    await new Promise((resolve) => setTimeout(resolve, 500));
    expect(document.activeElement).toBe(city);
    expect(screen.queryByRole("checkbox")).toBeNull();
    expect(action).not.toHaveBeenCalled();
  });
});
