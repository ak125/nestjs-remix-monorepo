/**
 * Diagnostic → /contact avec le diagnostic d'origine (mandat IC, objet B).
 *
 * L'escalade humaine annonçait /devis-humain, en 404. Elle mène à /contact
 * (mandat GE, F02) et le conseiller doit retrouver le diagnostic : le lien de
 * session part dans `source_page`, champ déjà enregistré avec la demande.
 *
 * Identifiants fictifs : aucune donnée client.
 */
import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { createRoutesStub, type ActionFunctionArgs } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";

import { ActionCard } from "~/components/diagnostic-wizard/results/ActionCard";
import { HumanEscalationCard } from "~/components/diagnostic-wizard/results/HumanEscalationCard";
import {
  diagnosticContactState,
  readContactSource,
} from "~/components/diagnostic-wizard/results/v1a-handoff-client";
import ContactPage, { action } from "~/routes/contact";

vi.mock("~/utils/logger", () => ({
  logger: { error: vi.fn(), warn: vi.fn(), log: vi.fn(), debug: vi.fn() },
}));
vi.mock("~/server/session.server", () => ({
  getSession: vi.fn(async () => ({ get: () => undefined })),
}));

const SESSION = "0b7c4f9e-3d2a-4c61-9f8e-1a2b3c4d5e6f";
const SOURCE = `/diagnostic-auto?session=${SESSION}`;
const JOINED = /Le lien vers votre diagnostic sera joint/;

const FIELDS: Record<string, string> = {
  name: "Client Fictif",
  email: "client@example.com",
  category: "technical",
  subject: "Bruit au freinage",
  message: "Bonjour, ceci est un message de test.",
};

function stubContactApi(status: number) {
  const bodies: Array<{ source_page?: string | null }> = [];
  vi.stubGlobal(
    "fetch",
    vi.fn(async (input: RequestInfo | URL, init?: RequestInit) => {
      if (String(input).endsWith("/api/support/contact")) {
        bodies.push(JSON.parse(String(init?.body)));
      }
      return new Response(
        JSON.stringify(status < 300 ? { msg_id: "msg-fictif" } : {}),
        { status },
      );
    }),
  );
  return bodies;
}

function renderFrom(origin: React.ReactElement | null) {
  const Stub = createRoutesStub([
    { path: "/diagnostic-auto", Component: () => origin },
    {
      path: "/contact",
      Component: ContactPage,
      loader: () => ({
        isAuthenticated: false,
        supportConfig: { phone: "", email: "", address: "", workingHours: "" },
      }),
      action: (args: ActionFunctionArgs) => action(args),
    },
  ]);
  render(<Stub initialEntries={[origin ? "/diagnostic-auto" : "/contact"]} />);
}

const sourceField = () =>
  document.querySelector<HTMLInputElement>('input[name="source_page"]')?.value;

async function submitForm() {
  await screen.findByLabelText(/Nom/);
  for (const [id, value] of Object.entries(FIELDS)) {
    fireEvent.change(document.getElementById(id) as HTMLElement, {
      target: { value },
    });
  }
  fireEvent.submit(document.querySelector("form") as HTMLFormElement);
}

const escalation = (sessionId: string | null) => (
  <HumanEscalationCard
    escalation={{
      available: true,
      priority_boost: false,
      target: "/contact",
      reason_codes: [],
    }}
    sessionId={sessionId}
  />
);

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

describe("contact ouvert depuis un diagnostic", () => {
  it.each([
    ["escalade humaine", "Contacter", escalation(SESSION)],
    [
      "action « Parler à un humain »",
      "Aller",
      <ActionCard
        key="action"
        action={{
          type: "human_resolution",
          priority: 1,
          target: "/contact",
          label_key: "human_resolution",
          confidence: 0.7,
          rationale_codes: [],
          target_role: "human",
        }}
        sessionId={SESSION}
      />,
    ],
  ])(
    "%s : la demande enregistrée porte le lien de session",
    async (_l, name, card) => {
      const bodies = stubContactApi(201);
      renderFrom(card);
      const link = screen.getByRole("link", { name });
      expect(link.getAttribute("href")).toBe("/contact");
      fireEvent.click(link);

      expect(await screen.findByText(JOINED)).toBeTruthy();
      await submitForm();
      expect(
        await screen.findByText("Message envoyé avec succès !"),
      ).toBeTruthy();
      expect(bodies.map((b) => b.source_page)).toEqual([SOURCE]);
    },
  );

  it("le lien de session reste joint après un premier envoi refusé", async () => {
    const bodies = stubContactApi(503);
    renderFrom(escalation(SESSION));
    fireEvent.click(screen.getByRole("link", { name: "Contacter" }));
    await submitForm();
    expect(await screen.findByText(/Erreur HTTP: 503/)).toBeTruthy();
    expect(sourceField()).toBe(SOURCE);
    expect(bodies).toHaveLength(1);
  });

  it("sans session enregistrée : origine diagnostic, rien d'annoncé comme joint", async () => {
    stubContactApi(201);
    renderFrom(escalation(null));
    fireEvent.click(screen.getByRole("link", { name: "Contacter" }));
    await screen.findByLabelText(/Nom/);
    // Le champ est renseigné par un effet au montage : attendre sa valeur.
    await waitFor(() => expect(sourceField()).toBe("/diagnostic-auto"));
    expect(screen.queryByText(JOINED)).toBeNull();
  });

  it("arrivée directe sur /contact : champ vide, comme avant", async () => {
    stubContactApi(201);
    renderFrom(null);
    await screen.findByLabelText(/Nom/);
    expect(sourceField()).toBe("");
    expect(screen.queryByText(JOINED)).toBeNull();
  });
});

describe("état de navigation", () => {
  it("n'est joint qu'à un lien vers /contact", () => {
    expect(
      diagnosticContactState("/pieces/filtre-a-huile-7.html", SESSION),
    ).toBeUndefined();
    expect(diagnosticContactState("/contact", SESSION)).toEqual({
      contactSource: SOURCE,
    });
  });

  it.each([
    null,
    undefined,
    "texte",
    {},
    { contactSource: 4 },
    { contactSource: "https://example.com/" },
    { contactSource: "/diagnostic-autre" },
  ])("ignore un état étranger : %j", (state) =>
    expect(readContactSource(state)).toBeNull(),
  );
});
