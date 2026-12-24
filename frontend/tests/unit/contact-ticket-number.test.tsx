/**
 * Page Contact (/contact) — numéro de ticket affiché après envoi (mandat GY).
 *
 * POST /api/support/contact rend le ContactTicket à la racine ({ msg_id, ... }),
 * sans enveloppe `ticket` (backend/src/modules/support/controllers/contact.controller.ts).
 * La page lisait `result.ticket?.msg_id` et, faute de le trouver, affichait un
 * numéro fabriqué `TEMP-<horodatage>` qui ne correspondait à aucun ticket.
 * Ce test verrouille :
 *  - succès 2xx avec msg_id à la racine → le numéro affiché est ce msg_id ;
 *  - succès 2xx sans msg_id exploitable → erreur visible, aucun numéro ;
 *  - réponse 5xx → même erreur qu'avant (message du backend, statut 500) ;
 *  - la fiche client du ticket rendu ne part pas vers le navigateur.
 *
 * Identifiants fictifs : aucune donnée client.
 *
 * @see frontend/app/routes/contact.tsx
 */
import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { createRoutesStub, type ActionFunctionArgs } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";

import ContactPage, { action } from "~/routes/contact";

vi.mock("~/utils/logger", () => ({
  logger: { error: vi.fn(), warn: vi.fn(), log: vi.fn(), debug: vi.fn() },
}));

vi.mock("~/server/session.server", () => ({
  getSession: vi.fn(async () => ({ get: () => undefined })),
}));

const MSG_ID = "msg_0b7c4f9e-3d2a-4c61-9f8e-1a2b3c4d5e6f";
const ENDPOINT = "http://127.0.0.1:3000/api/support/contact";

const TICKET = {
  msg_id: MSG_ID,
  msg_cst_id: "cst-fictif",
  msg_date: "2026-12-10T23:08:22.287Z",
  msg_subject: "Question sur une commande",
  msg_content: "Contenu fictif",
  msg_open: "1",
  msg_close: "0",
  customer: {
    cst_name: "Fictif",
    cst_fname: "Client",
    cst_mail: "client@example.com",
    cst_phone: "0000000000",
  },
};

const FIELDS: Record<string, string> = {
  name: "Client Fictif",
  email: "client@example.com",
  category: "general",
  subject: "Question sur une commande",
  message: "Bonjour, ceci est un message de test.",
};

const context = {} as unknown as ActionFunctionArgs["context"];

function stubFetch(response: { status: number; body?: unknown; raw?: string }) {
  const calls: string[] = [];
  vi.stubGlobal(
    "fetch",
    vi.fn(async (input: RequestInfo | URL) => {
      calls.push(String(input));
      const payload =
        response.raw ??
        JSON.stringify(response.body === undefined ? {} : response.body);
      return new Response(payload, {
        status: response.status,
        headers: { "Content-Type": "application/json" },
      });
    }),
  );
  return calls;
}

function formRequest() {
  return new Request("http://localhost:3000/contact", {
    method: "POST",
    body: new URLSearchParams(FIELDS),
  });
}

type ActionResult = {
  success: boolean;
  error?: string;
  ticketNumber?: string;
  ticket?: unknown;
};

/** `data(...)` enveloppe le corps ; un objet simple est rendu tel quel. */
async function runAction(): Promise<{ status: number; body: ActionResult }> {
  const result = (await action({
    request: formRequest(),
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

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
  vi.clearAllMocks();
});

describe("contact action — numéro de ticket", () => {
  it("succès avec msg_id à la racine : le numéro est le msg_id rendu", async () => {
    const calls = stubFetch({ status: 201, body: TICKET });

    const { status, body } = await runAction();

    expect(calls).toEqual([ENDPOINT]);
    expect(status).toBe(200);
    expect(body.success).toBe(true);
    expect(body.ticketNumber).toBe(MSG_ID);
    expect(body.ticketNumber).not.toMatch(/^TEMP-/);
  });

  it("la fiche client du ticket rendu n'est pas transmise au navigateur", async () => {
    stubFetch({ status: 201, body: TICKET });

    const { body } = await runAction();

    expect(body).toEqual({ success: true, ticketNumber: MSG_ID });
    expect(JSON.stringify(body)).not.toContain("client@example.com");
  });

  it.each([
    ["corps sans msg_id", { body: { ticket: { msg_id: MSG_ID } } }],
    ["msg_id vide", { body: { ...TICKET, msg_id: "  " } }],
    ["msg_id non textuel", { body: { ...TICKET, msg_id: 42 } }],
    ["corps vide", { body: null }],
    ["corps non JSON", { raw: "<html>ok</html>" }],
  ])("2xx avec %s : erreur, aucun numéro", async (_label, response) => {
    stubFetch({ status: 201, ...response });

    const { status, body } = await runAction();

    expect(status).toBe(500);
    expect(body.success).toBe(false);
    expect(body.ticketNumber).toBeUndefined();
    expect(body.error).toMatch(/aucun numéro de ticket/);
  });

  it("réponse 5xx : message du backend, statut 500, comme avant", async () => {
    stubFetch({
      status: 500,
      body: { message: "Impossible de créer le ticket" },
    });

    const { status, body } = await runAction();

    expect(status).toBe(500);
    expect(body).toEqual({
      success: false,
      error: "Impossible de créer le ticket",
    });
  });

  it("réponse non 2xx sans message : statut HTTP repris, comme avant", async () => {
    stubFetch({ status: 503, raw: "indisponible" });

    const { status, body } = await runAction();

    expect(status).toBe(500);
    expect(body).toEqual({ success: false, error: "Erreur HTTP: 503" });
  });
});

describe("page Contact — affichage après envoi", () => {
  function renderAndSubmit() {
    const Stub = createRoutesStub([
      {
        path: "/contact",
        Component: ContactPage,
        loader: () => ({
          isAuthenticated: false,
          supportConfig: {
            phone: "",
            email: "",
            address: "",
            workingHours: "",
          },
        }),
        action: (args: ActionFunctionArgs) => action(args),
      },
    ]);
    render(<Stub initialEntries={["/contact"]} />);
    return async () => {
      await screen.findByLabelText(/Nom/);
      for (const [id, value] of Object.entries(FIELDS)) {
        fireEvent.change(document.getElementById(id) as HTMLElement, {
          target: { value },
        });
      }
      const form = document.querySelector("form") as HTMLFormElement;
      fireEvent.submit(form);
    };
  }

  it("affiche le msg_id rendu par le backend comme numéro de ticket", async () => {
    stubFetch({ status: 201, body: TICKET });
    await renderAndSubmit()();

    expect(
      await screen.findByText("Message envoyé avec succès !"),
    ).toBeTruthy();
    expect(screen.getByText(MSG_ID)).toBeTruthy();
    expect(screen.queryByText(/TEMP-/)).toBeNull();
  });

  it("n'annonce aucun délai de réponse chiffré, avant ni après l'envoi", async () => {
    const delay = /Temps de réponse|\d\s?-\s?\d\s?h/;
    stubFetch({ status: 201, body: TICKET });
    const submit = renderAndSubmit();

    await screen.findByText("Support disponible");
    expect(document.body.textContent).not.toMatch(delay);

    await submit();
    await screen.findByText("Message envoyé avec succès !");
    expect(screen.getByText(/dans les plus brefs délais/)).toBeTruthy();
    expect(document.body.textContent).not.toMatch(delay);
  });

  it("2xx sans msg_id : erreur visible, pas de page de succès", async () => {
    stubFetch({ status: 201, body: {} });
    await renderAndSubmit()();

    expect(await screen.findByText(/aucun numéro de ticket/)).toBeTruthy();
    expect(screen.queryByText("Message envoyé avec succès !")).toBeNull();
    expect(screen.queryByText(/TEMP-/)).toBeNull();
  });
});
