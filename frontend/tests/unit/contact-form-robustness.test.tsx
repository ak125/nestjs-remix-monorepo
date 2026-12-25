/**
 * Page Contact (/contact) — robustesse du formulaire.
 *
 *  - le champ `website`, non présenté au visiteur (même champ que le formulaire
 *    d'inscription), est transmis au backend, qui décide ;
 *  - l'appel au backend relaie les en-têtes de proxy de la requête d'origine
 *    (`getProxyHeaders`) et le cookie de session ;
 *  - une réponse 429 du backend donne un message clair, avec le téléphone et
 *    l'adresse de contact déjà affichés sur la page ;
 *  - le nom est contrôlé avant l'appel au backend, et une saisie refusée par le
 *    backend (400) reste une erreur de saisie.
 *
 * Identités fictives ; les visiteurs sont désignés par des libellés.
 *
 * @see frontend/app/routes/contact.tsx
 */
import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { createRoutesStub, type ActionFunctionArgs } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";

import ContactPage, { action } from "~/routes/contact";
import { logger } from "~/utils/logger";

vi.mock("~/utils/logger", () => ({
  logger: { error: vi.fn(), warn: vi.fn(), log: vi.fn(), debug: vi.fn() },
}));

vi.mock("~/server/session.server", () => ({
  getSession: vi.fn(async () => ({ get: () => undefined })),
}));

const MSG_ID = "msg_0b7c4f9e-3d2a-4c61-9f8e-1a2b3c4d5e6f";

const FIELDS: Record<string, string> = {
  name: "Client Fictif",
  email: "client@example.com",
  category: "general",
  subject: "Question sur une commande",
  message: "Bonjour, ceci est un message de test.",
};

const SUPPORT = {
  phone: "01 00 00 00 00",
  email: "contact@example.test",
  address: "",
  workingHours: "",
};

const context = {} as unknown as ActionFunctionArgs["context"];

type Call = { url: string; headers: Headers; body: Record<string, unknown> };

function stubFetch(response: { status: number; body?: unknown }) {
  const calls: Call[] = [];
  vi.stubGlobal(
    "fetch",
    vi.fn(async (input: RequestInfo | URL, init?: RequestInit) => {
      calls.push({
        url: String(input),
        headers: new Headers(init?.headers),
        body: JSON.parse(String(init?.body ?? "{}")),
      });
      return new Response(JSON.stringify(response.body ?? {}), {
        status: response.status,
        headers: { "Content-Type": "application/json" },
      });
    }),
  );
  return calls;
}

type ActionResult = {
  success: boolean;
  fieldErrors?: Record<string, string>;
  error?: string;
  rateLimited?: boolean;
  ticketNumber?: string;
};

async function runAction(
  fields: Record<string, string> = FIELDS,
  headers: Record<string, string> = {},
): Promise<{ status: number; body: ActionResult }> {
  const request = new Request("http://localhost:3000/contact", {
    method: "POST",
    headers,
    body: new URLSearchParams(fields),
  });
  const result = (await action({
    request,
    context,
    params: {},
  } as ActionFunctionArgs)) as unknown;
  if (
    result &&
    typeof result === "object" &&
    "init" in result &&
    "data" in result
  ) {
    const wrapped = result as { data: ActionResult; init: ResponseInit | null };
    return { status: wrapped.init?.status ?? 200, body: wrapped.data };
  }
  return { status: 200, body: result as ActionResult };
}

function renderPage() {
  const Stub = createRoutesStub([
    {
      path: "/contact",
      Component: ContactPage,
      loader: () => ({ isAuthenticated: false, supportConfig: SUPPORT }),
      action: (args: ActionFunctionArgs) => action(args),
    },
  ]);
  render(<Stub initialEntries={["/contact"]} />);
}

async function fillAndSubmit(fields: Record<string, string> = FIELDS) {
  await screen.findByLabelText(/Nom/);
  for (const [id, value] of Object.entries(fields)) {
    fireEvent.change(document.getElementById(id) as HTMLElement, {
      target: { value },
    });
  }
  fireEvent.submit(document.querySelector("form") as HTMLFormElement);
}

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
  vi.clearAllMocks();
});

describe("contact — champ website", () => {
  it("le formulaire porte le champ, hors du parcours du visiteur", async () => {
    renderPage();
    await screen.findByLabelText(/Nom/);

    const field = document.querySelector(
      'form input[name="website"]',
    ) as HTMLInputElement | null;

    expect(field).not.toBeNull();
    expect(field?.type).toBe("text");
    expect(field?.tabIndex).toBe(-1);
    expect(field?.getAttribute("aria-hidden")).toBe("true");
    expect(field?.getAttribute("autocomplete")).toBe("off");
  });

  it("sa valeur est transmise au backend, qui décide", async () => {
    const calls = stubFetch({ status: 201, body: { msg_id: MSG_ID } });

    const { body } = await runAction({
      ...FIELDS,
      website: "https://example.test",
    });

    expect(calls).toHaveLength(1);
    expect(calls[0].body.website).toBe("https://example.test");
    expect(body).toEqual({ success: true, ticketNumber: MSG_ID });
  });

  it("champ vide : rien de plus dans la demande", async () => {
    const calls = stubFetch({ status: 201, body: { msg_id: MSG_ID } });

    await runAction();

    expect(calls[0].body.website ?? "").toBe("");
  });
});

describe("contact — en-têtes relayés au backend", () => {
  it("relaie les en-têtes de proxy et le cookie de la requête d'origine", async () => {
    const calls = stubFetch({ status: 201, body: { msg_id: MSG_ID } });

    await runAction(FIELDS, {
      "X-Real-IP": "visiteur-a",
      "X-Forwarded-For": "visiteur-a",
      "X-Forwarded-Proto": "https",
      Cookie: "connect.sid=fictif",
    });

    expect(calls[0].headers.get("X-Real-IP")).toBe("visiteur-a");
    expect(calls[0].headers.get("X-Forwarded-For")).toBe("visiteur-a");
    expect(calls[0].headers.get("X-Forwarded-Proto")).toBe("https");
    expect(calls[0].headers.get("Cookie")).toBe("connect.sid=fictif");
    expect(calls[0].headers.get("Content-Type")).toBe("application/json");
  });

  it("ne relaie que les en-têtes de proxy prévus", async () => {
    const calls = stubFetch({ status: 201, body: { msg_id: MSG_ID } });

    await runAction(FIELDS, {
      "X-Real-IP": "visiteur-a",
      "Cf-Connecting-Ip": "visiteur-b",
    });

    expect(calls[0].headers.get("X-Real-IP")).toBe("visiteur-a");
    expect(calls[0].headers.get("Cf-Connecting-Ip")).toBeNull();
  });
});

describe("contact — trop de demandes (429)", () => {
  const TOO_MANY = {
    status: 429,
    body: { statusCode: 429, message: "ThrottlerException: Too Many Requests" },
  };

  it("l'action rend 429 et un message clair, pas le message technique", async () => {
    stubFetch(TOO_MANY);

    const { status, body } = await runAction();

    expect(status).toBe(429);
    expect(body.success).toBe(false);
    expect(body.rateLimited).toBe(true);
    expect(body.ticketNumber).toBeUndefined();
    expect(body.error).toMatch(/Trop de demandes/);
    expect(body.error).not.toMatch(/Throttler|Too Many/);
  });

  it("la page affiche le message avec le téléphone et l'adresse de contact", async () => {
    stubFetch(TOO_MANY);
    renderPage();
    await fillAndSubmit();

    const message = await screen.findByText(/Trop de demandes/);
    const alert = message.closest('[role="alert"]');

    expect(alert).not.toBeNull();
    expect(alert?.textContent).toContain(SUPPORT.phone);
    expect(alert?.textContent).toContain(SUPPORT.email);
    expect(screen.queryByText("Message envoyé avec succès !")).toBeNull();
  });

  it("une autre erreur garde son message, sans mention de limite", async () => {
    stubFetch({ status: 503, body: { message: "Service indisponible" } });

    const { status, body } = await runAction();

    expect(status).toBe(500);
    expect(body).toEqual({ success: false, error: "Service indisponible" });
  });
});

describe("contact — contrôle du nom", () => {
  const SITE = "Indiquez votre nom, sans adresse de site.";

  it.each([
    ["adresse avec protocole", "Camille https://example.test/page", SITE],
    ["protocole en majuscules", "HTTP://EXAMPLE.TEST", SITE],
    ["adresse en www.", "Camille www.example.test", SITE],
    ["WWW. en majuscules", "WWW.EXAMPLE.TEST", SITE],
    [
      "retour à la ligne",
      "Camille\nExemple",
      "Le nom doit tenir sur une seule ligne.",
    ],
    [
      "101 caractères",
      "a".repeat(101),
      "Le nom doit contenir au plus 100 caractères.",
    ],
  ])(
    "refusé (%s) : 400 sous le champ, backend non appelé",
    async (_l, name, message) => {
      const calls = stubFetch({ status: 201, body: { msg_id: MSG_ID } });

      const { status, body } = await runAction({ ...FIELDS, name });

      expect(status).toBe(400);
      expect(body).toEqual({ success: false, fieldErrors: { name: message } });
      expect(calls).toHaveLength(0);
    },
  );

  it.each([
    ["société au nom de domaine", { name: "pieces-auto.fr" }],
    ["100 caractères", { name: "a".repeat(100) }],
    [
      "lien dans le message",
      { message: "Cette pièce : https://www.example.test/piece" },
    ],
  ])("accepté (%s)", async (_l, fields) => {
    const calls = stubFetch({ status: 201, body: { msg_id: MSG_ID } });

    const { body } = await runAction({ ...FIELDS, ...fields });

    expect(calls).toHaveLength(1);
    expect(body).toEqual({ success: true, ticketNumber: MSG_ID });
  });

  it("la page affiche le message sous le champ nom", async () => {
    stubFetch({ status: 201, body: { msg_id: MSG_ID } });
    renderPage();
    await fillAndSubmit({ ...FIELDS, name: "Camille www.example.test" });

    const message = await screen.findByText(SITE);

    expect(message.parentElement?.querySelector("#name")).not.toBeNull();
    expect(screen.queryByText("Message envoyé avec succès !")).toBeNull();
  });
});

describe("contact — saisie refusée par le backend (400)", () => {
  it("l'action rend 400 et le message du backend, pas une panne", async () => {
    stubFetch({
      status: 400,
      body: { statusCode: 400, message: "Numéro de téléphone invalide" },
    });

    const { status, body } = await runAction();

    expect(status).toBe(400);
    expect(body).toEqual({
      success: false,
      error: "Numéro de téléphone invalide",
    });
    expect(logger.error).not.toHaveBeenCalled();
  });
});
