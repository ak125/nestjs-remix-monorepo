/**
 * Mandat CG — OrderCustomerMailPanel (« Écrire au client »).
 *
 * Verrouille : modèle prérempli puis modifiable, aperçu obligatoire avant
 * envoi, toute modification efface l'aperçu, passage « À COMPLÉTER » ⇒
 * envoi bloqué, envoi = une seule requête avec la clé de l'aperçu,
 * historique affiché, erreur d'historique non masquée, ouverture sur le
 * modèle d'annulation à la demande de la fiche.
 *
 * Données inventées uniquement.
 */
import {
  act,
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import { OrderCustomerMailPanel } from "~/components/admin/OrderCustomerMailPanel";

const ID = "ORD-TEST-CG";
const BASE = `/api/admin/orders/${ID}/customer-mail`;
const TOKEN = "jeton-du-serveur";
const PREVIEW = {
  subject: "s",
  html: "<p>aperçu</p>",
  complete: true,
  recipient: "client@example.test",
  previewToken: TOKEN,
};

const composer = (over: Record<string, unknown> = {}) => ({
  orderId: ID,
  recipient: "client@example.test",
  templates: [
    {
      template: "cancel-payment-voided",
      label: "Annulation : paiement annulé avant encaissement",
      subject: `Votre commande ${ID} est annulée`,
      body: "Bonjour,\n\nVotre paiement a été annulé avant encaissement.",
      blockedReason: null as string | null,
    },
    {
      template: "free",
      label: "Message libre",
      subject: `Votre commande ${ID}`,
      body: "Bonjour,\n\n[À COMPLÉTER : votre message]",
      blockedReason: null as string | null,
    },
  ],
  cancellationTemplate: "free",
  history: [] as unknown[] | null,
  historyError: null as string | null,
  ...over,
});

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

const fetchMock = vi.fn();

beforeEach(() => {
  fetchMock.mockReset();
  vi.stubGlobal("fetch", fetchMock);
});
afterEach(() => {
  cleanup();
  vi.restoreAllMocks();
  vi.unstubAllGlobals();
});

function postsTo(url: string) {
  return fetchMock.mock.calls.filter(
    ([u, init]) => u === url && init?.method === "POST",
  );
}

async function openTemplate(key: string) {
  await screen.findByText(/Destinataire/);
  fireEvent.change(screen.getByRole("combobox", { name: "Modèle" }), {
    target: { value: key },
  });
}

describe("OrderCustomerMailPanel (mandat CG)", () => {
  it("prérempli, aperçu puis envoi : une requête avec le jeton du serveur", async () => {
    fetchMock.mockImplementation(async (url: string, init?: RequestInit) => {
      if (url === BASE && !init?.method) return json(composer());
      if (url === `${BASE}/preview`) return json(PREVIEW);
      if (url === BASE && init?.method === "POST")
        return json({
          status: "test-transport",
          msgId: "cg_x",
          auditRecorded: true,
        });
      throw new Error(`inattendu ${url}`);
    });
    render(<OrderCustomerMailPanel orderId={ID} />);
    expect(await screen.findByText(/client@example\.test/)).toBeTruthy();

    await openTemplate("cancel-payment-voided");
    const objet = screen.getByRole("textbox", { name: "Objet" });
    const texte = screen.getByRole("textbox", { name: "Texte" });
    expect((objet as HTMLInputElement).value).toBe(
      `Votre commande ${ID} est annulée`,
    );
    fireEvent.change(texte, { target: { value: "Bonjour,\n\nTexte relu." } });

    const envoyer = screen.getByRole("button", { name: "Envoyer au client" });
    expect((envoyer as HTMLButtonElement).disabled).toBe(true);

    const voir = screen.getByRole("button", { name: "Voir l'aperçu" });
    fireEvent.click(voir);
    expect(document.activeElement).toBe(document.body);
    expect(await screen.findByTitle("Aperçu du mail")).toBeTruthy();
    // Au clavier : le focus revient au bouton, l'envoi est juste après.
    await waitFor(() => expect(document.activeElement).toBe(voir));
    expect(JSON.parse(postsTo(`${BASE}/preview`)[0][1].body)).toEqual({
      template: "cancel-payment-voided",
      subject: `Votre commande ${ID} est annulée`,
      body: "Bonjour,\n\nTexte relu.",
    });
    expect((envoyer as HTMLButtonElement).disabled).toBe(false);

    fireEvent.click(envoyer);
    fireEvent.click(envoyer);
    expect(
      await screen.findByText(/transport d'essai : rien n'est parti/),
    ).toBeTruthy();
    const sends = postsTo(BASE);
    expect(sends).toHaveLength(1);
    expect(JSON.parse(sends[0][1].body)).toEqual({
      previewToken: TOKEN,
      template: "cancel-payment-voided",
      subject: `Votre commande ${ID} est annulée`,
      body: "Bonjour,\n\nTexte relu.",
    });
  });

  it("modifier le texte après l'aperçu efface l'aperçu et rebloque l'envoi", async () => {
    fetchMock.mockImplementation(async (url: string) => {
      if (url === `${BASE}/preview`) return json(PREVIEW);
      return json(composer());
    });
    render(<OrderCustomerMailPanel orderId={ID} />);
    await openTemplate("cancel-payment-voided");
    fireEvent.click(screen.getByRole("button", { name: "Voir l'aperçu" }));
    await screen.findByTitle("Aperçu du mail");

    fireEvent.change(screen.getByRole("textbox", { name: "Texte" }), {
      target: { value: "Bonjour,\n\nAutre texte." },
    });
    expect(screen.queryByTitle("Aperçu du mail")).toBeNull();
    expect(
      (
        screen.getByRole("button", {
          name: "Envoyer au client",
        }) as HTMLButtonElement
      ).disabled,
    ).toBe(true);
  });

  it("passage « À COMPLÉTER » : avertissement, envoi impossible", async () => {
    fetchMock.mockImplementation(async (url: string) => {
      if (url === `${BASE}/preview`)
        return json({ ...PREVIEW, complete: false, previewToken: null });
      return json(composer());
    });
    render(<OrderCustomerMailPanel orderId={ID} />);
    await openTemplate("free");
    expect(
      screen.getByText(/l'envoi\s+est refusé tant qu'il en reste/),
    ).toBeTruthy();
    fireEvent.click(screen.getByRole("button", { name: "Voir l'aperçu" }));
    await screen.findByTitle("Aperçu du mail");
    expect(
      (
        screen.getByRole("button", {
          name: "Envoyer au client",
        }) as HTMLButtonElement
      ).disabled,
    ).toBe(true);
  });

  it("refus du backend affiché tel quel ; 403 ⇒ droit manquant", async () => {
    fetchMock.mockImplementation(async (url: string) => {
      if (url === `${BASE}/preview`)
        return json({ message: "Objet trop court" }, 400);
      return json(composer());
    });
    render(<OrderCustomerMailPanel orderId={ID} />);
    await openTemplate("cancel-payment-voided");
    fireEvent.click(screen.getByRole("button", { name: "Voir l'aperçu" }));
    expect((await screen.findByRole("alert")).textContent).toBe(
      "Objet trop court",
    );

    cleanup();
    fetchMock.mockReset();
    fetchMock.mockResolvedValue(json({ message: "Forbidden" }, 403));
    render(<OrderCustomerMailPanel orderId={ID} />);
    expect((await screen.findByRole("alert")).textContent).toBe(
      "Droit manquant pour écrire au client.",
    );
  });

  it("historique affiché ; erreur d'historique non masquée", async () => {
    fetchMock.mockResolvedValueOnce(
      json(
        composer({
          history: [
            {
              msgId: "cg_1",
              sentAt: "2026-11-18T14:00:00Z",
              authorId: "42",
              template: "cancel-payment-voided",
              subject: `Votre commande ${ID} est annulée`,
              delivery: "test-transport",
              content: "<p>texte</p>",
            },
          ],
        }),
      ),
    );
    render(<OrderCustomerMailPanel orderId={ID} />);
    const list = await screen.findByRole("list", { name: "Mails envoyés" });
    expect(list.textContent).toContain(`Votre commande ${ID} est annulée`);
    expect(list.textContent).toContain(
      "Annulation : paiement annulé avant encaissement",
    );
    expect(list.textContent).toContain("transport d'essai");
    expect(list.textContent).toContain("auteur 42");

    cleanup();
    fetchMock.mockResolvedValueOnce(
      json(composer({ history: null, historyError: "Historique illisible" })),
    );
    render(<OrderCustomerMailPanel orderId={ID} />);
    expect((await screen.findByRole("alert")).textContent).toBe(
      "Historique illisible",
    );
  });

  const button = (name: string) =>
    screen.getByRole("button", { name }) as HTMLButtonElement;

  it("modèle bloqué : motif affiché, choix impossible", async () => {
    const c = composer();
    c.templates[0].blockedReason = "Aucune annulation de paiement enregistrée";
    fetchMock.mockResolvedValue(json(c));
    render(<OrderCustomerMailPanel orderId={ID} />);
    const option = (await screen.findByRole("option", {
      name: /bloqué : Aucune annulation de paiement enregistrée/,
    })) as HTMLOptionElement;
    expect(option.disabled).toBe(true);
  });

  it("client sans adresse : aperçu possible, envoi impossible", async () => {
    fetchMock.mockImplementation(async (url: string) =>
      url === `${BASE}/preview`
        ? json({ ...PREVIEW, recipient: null, previewToken: null })
        : json(composer({ recipient: null })),
    );
    render(<OrderCustomerMailPanel orderId={ID} />);
    await screen.findByText(/aucune adresse mail sur ce client/);
    await openTemplate("cancel-payment-voided");
    fireEvent.click(button("Voir l'aperçu"));
    await screen.findByTitle("Aperçu du mail");
    expect(button("Envoyer au client").disabled).toBe(true);
  });

  it("résultat inconnu : alerte, jamais annoncé comme envoyé", async () => {
    fetchMock.mockImplementation(async (url: string, init?: RequestInit) => {
      if (url === `${BASE}/preview`) return json(PREVIEW);
      return init?.method === "POST"
        ? json({ status: "unconfirmed", msgId: "cg_x" })
        : json(composer());
    });
    render(<OrderCustomerMailPanel orderId={ID} />);
    await openTemplate("cancel-payment-voided");
    fireEvent.click(button("Voir l'aperçu"));
    await screen.findByTitle("Aperçu du mail");
    fireEvent.click(button("Envoyer au client"));
    expect((await screen.findByRole("alert")).textContent).toMatch(
      /Résultat de l'envoi inconnu/,
    );
    expect(screen.queryByRole("status")).toBeNull();
    expect(postsTo(BASE)).toHaveLength(1);
  });

  it("changement de commande : aperçu effacé, réponse tardive ignorée", async () => {
    const OTHER = "ORD-TEST-CG-2";
    let answer: (r: Response) => void = () => {};
    fetchMock.mockImplementation(async (url: string) => {
      if (url === `${BASE}/preview`)
        return new Promise<Response>((resolve) => (answer = resolve));
      return json(
        composer(
          url.includes(OTHER)
            ? { orderId: OTHER, recipient: "second@example.test" }
            : {},
        ),
      );
    });
    const { rerender } = render(<OrderCustomerMailPanel orderId={ID} />);
    await openTemplate("cancel-payment-voided");
    fireEvent.click(button("Voir l'aperçu"));
    rerender(<OrderCustomerMailPanel orderId={OTHER} />);
    await screen.findByText(/second@example\.test/);
    await act(async () => answer(json(PREVIEW)));
    expect(screen.queryByTitle("Aperçu du mail")).toBeNull();
    await openTemplate("cancel-payment-voided");
    expect(screen.queryByTitle("Aperçu du mail")).toBeNull();
    expect(button("Envoyer au client").disabled).toBe(true);
  });

  it("texte remplacé pendant l'aperçu : la réponse tardive est ignorée", async () => {
    let answer: (r: Response) => void = () => {};
    fetchMock.mockImplementation(async (url: string) =>
      url === `${BASE}/preview`
        ? new Promise<Response>((resolve) => (answer = resolve))
        : json(composer()),
    );
    const { rerender } = render(<OrderCustomerMailPanel orderId={ID} />);
    await openTemplate("cancel-payment-voided");
    fireEvent.click(button("Voir l'aperçu"));
    // Une annulation remplit le bloc avec un autre texte pendant l'attente.
    rerender(<OrderCustomerMailPanel orderId={ID} cancelledAt={1} />);
    await waitFor(() =>
      expect(
        (screen.getByRole("combobox", { name: "Modèle" }) as HTMLSelectElement)
          .value,
      ).toBe("free"),
    );
    await act(async () => answer(json(PREVIEW)));
    expect(screen.queryByTitle("Aperçu du mail")).toBeNull();
  });

  it("après annulation, mail parti ou envoi incertain : rien ne s'ouvre", async () => {
    fetchMock.mockImplementation(async () =>
      json(composer({ cancellationTemplate: "cancel-payment-voided" })),
    );
    const { rerender } = render(<OrderCustomerMailPanel orderId={ID} />);
    await screen.findByText(/Destinataire/);
    rerender(
      <OrderCustomerMailPanel
        orderId={ID}
        cancelledAt={1}
        openAfterCancel={false}
      />,
    );
    await waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(2));
    expect(
      (screen.getByRole("combobox", { name: "Modèle" }) as HTMLSelectElement)
        .value,
    ).toBe("");
  });

  it("après annulation : modèle choisi par le backend, relu, ouvert une fois", async () => {
    fetchMock.mockImplementation(async () =>
      json(composer({ cancellationTemplate: "cancel-payment-voided" })),
    );
    const { rerender } = render(<OrderCustomerMailPanel orderId={ID} />);
    await screen.findByText(/Destinataire/);
    const select = () =>
      screen.getByRole("combobox", { name: "Modèle" }) as HTMLSelectElement;
    expect(select().value).toBe("");
    rerender(<OrderCustomerMailPanel orderId={ID} cancelledAt={1} />);
    await waitFor(() => expect(select().value).toBe("cancel-payment-voided"));
    expect(fetchMock).toHaveBeenCalledTimes(2);
    expect(postsTo(BASE)).toHaveLength(0);
    fireEvent.change(select(), { target: { value: "free" } });
    rerender(<OrderCustomerMailPanel orderId={ID} cancelledAt={1} />);
    expect(select().value).toBe("free");
  });
});
