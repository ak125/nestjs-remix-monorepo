/**
 * /commercial/returns : réclamations réelles des clients, en lecture seule.
 *
 * Trois états distincts : liste, aucune demande, demandes illisibles. Une
 * erreur ne s'affiche jamais comme « aucune demande ». Identités fictives.
 */
import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { createRoutesStub } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import * as route from "~/routes/commercial.returns._index";

const { getOptionalUser, requireUser, warn } = vi.hoisted(() => ({
  getOptionalUser: vi.fn(),
  requireUser: vi.fn(),
  warn: vi.fn(),
}));
vi.mock("~/auth/unified.server", () => ({ getOptionalUser, requireUser }));
vi.mock("~/utils/logger", () => ({
  logger: { warn, error: vi.fn(), log: vi.fn(), debug: vi.fn() },
}));

const COOKIE = "connect.sid=s%3Asession-de-test";
const EMPTY_TEXT = "Aucune réclamation";
const UNREADABLE_TEXT = "Réclamations illisibles";

function claim(overrides: Record<string, unknown> = {}) {
  return {
    id: "CLM-1",
    customerId: "c1",
    customerName: "Camille Exemple",
    customerEmail: "camille@example.test",
    customerPhone: "01 00 00 00 00",
    orderId: "900001",
    type: "wrong_product",
    priority: "normal",
    status: "open",
    title: "Disques au mauvais diamètre",
    description: "Les disques livrés ne sont pas ceux commandés.",
    expectedResolution: "Renvoyer les disques et être remboursé.",
    assignedTo: "staff-7",
    timeline: [{ id: "t1", description: "note interne" }],
    createdAt: "2026-12-20T23:30:00.000Z",
    updatedAt: "2026-12-21T10:00:00.000Z",
    ...overrides,
  };
}

const CLAIMS = [
  claim(),
  claim({
    id: "CLM-2",
    orderId: undefined,
    customerName: "Dominique Exemple",
    type: "billing_issue",
    status: "pending_customer",
    title: "Adresse absente de la facture",
  }),
  claim({
    id: "CLM-3",
    type: "delivery_issue",
    status: "resolved",
    title: "Colis non reçu",
  }),
  claim({ id: "CLM-4", type: "other", status: "rejected", title: "Question" }),
];

function stubFetch(respond: () => Response | Promise<Response>) {
  const fetchMock = vi.fn(
    async (_input: RequestInfo | URL, _init?: RequestInit) => respond(),
  );
  vi.stubGlobal("fetch", fetchMock);
  return fetchMock;
}

function load() {
  return (route.loader as (args: unknown) => Promise<unknown>)({
    request: new Request("https://www.example.test/commercial/returns", {
      headers: { Cookie: COOKIE },
    }),
    context: {},
    params: {},
  });
}

async function renderPage(respond: () => Response | Promise<Response>) {
  stubFetch(respond);
  const loaded = await load();
  const Stub = createRoutesStub([
    {
      path: "/commercial/returns",
      Component: route.default,
      loader: () => loaded as Record<string, unknown>,
    },
  ]);
  const view = render(<Stub initialEntries={["/commercial/returns"]} />);
  await screen.findByRole("heading", { level: 1 });
  return view;
}

const rows = () => screen.queryAllByTestId("claim-row");
const counter = (label: string) =>
  screen.getByText(label, { selector: "dt" }).parentElement?.querySelector("dd")
    ?.textContent;

beforeEach(() => {
  warn.mockReset();
  const staff = { level: 3 };
  getOptionalUser.mockReset().mockResolvedValue(staff);
  requireUser.mockReset().mockResolvedValue(staff);
  vi.stubEnv("NODE_ENV", "production");
  vi.stubEnv("API_URL", undefined);
  vi.stubEnv("INTERNAL_API_BASE_URL", undefined);
  vi.stubEnv("PORT", undefined);
});

afterEach(() => {
  cleanup();
  vi.unstubAllEnvs();
  vi.unstubAllGlobals();
});

describe("accès", () => {
  it("visiteur non connecté : renvoyé vers /login, aucune lecture", async () => {
    const fetchMock = stubFetch(() => Response.json(CLAIMS));
    requireUser.mockRejectedValue(
      new Response(null, { status: 302, headers: { Location: "/login" } }),
    );

    const refused = await load().catch((thrown: unknown) => thrown);
    expect(refused).toBeInstanceOf(Response);
    expect((refused as Response).headers.get("Location")).toBe("/login");
    expect(fetchMock).not.toHaveBeenCalled();
  });

  it.each([undefined, 1, 2])(
    "compte de niveau %s : refusé, aucune lecture",
    async (level) => {
      const fetchMock = stubFetch(() => Response.json(CLAIMS));
      requireUser.mockResolvedValue({ level });

      const refused = await load().catch((thrown: unknown) => thrown);
      expect(refused).toBeInstanceOf(Response);
      expect((refused as Response).headers.get("Location")).toBe(
        "/unauthorized",
      );
      expect(fetchMock).not.toHaveBeenCalled();
    },
  );
});

describe("lecture de l'API", () => {
  it("transmet le cookie et ne livre que les champs affichés", async () => {
    const fetchMock = stubFetch(() => Response.json(CLAIMS));
    const loaded = JSON.stringify(await load());

    const [url, init] = fetchMock.mock.calls[0];
    expect(String(url)).toBe("http://127.0.0.1:3000/api/support/claims");
    expect(new Headers(init?.headers).get("Cookie")).toBe(COOKIE);
    expect(init?.method ?? "GET").toBe("GET");
    expect(loaded).toContain("Camille Exemple");
    for (const hidden of ["01 00 00 00 00", "note interne", "staff-7"])
      expect(loaded).not.toContain(hidden);
  });
});

describe("liste", () => {
  it("affiche les demandes, leur nature, et des compteurs calculés", async () => {
    await renderPage(() => Response.json(CLAIMS));

    expect(rows()).toHaveLength(4);
    const first = rows()[0].textContent;
    for (const text of [
      "Disques au mauvais diamètre",
      "Mauvais produit reçu",
      "Ouverte",
      "Renvoyer les disques et être remboursé.",
      "21/12/2026", // 23:30 UTC, lu à l'heure de Paris
    ])
      expect(first).toContain(text);
    expect(
      screen.getAllByRole("link").map((link) => link.getAttribute("href"))[0],
    ).toBe("/commercial/orders/900001");
    expect(counter("Total")).toBe("4");
    expect(counter("Ouvertes")).toBe("1");
    expect(counter("En cours")).toBe("1");
    expect(counter("Terminées")).toBe("2");
    expect(screen.queryByText(EMPTY_TEXT)).toBeNull();
    expect(screen.queryByText(UNREADABLE_TEXT)).toBeNull();
  });

  it("recherche et filtres agissent sur la liste, pas sur les compteurs", async () => {
    await renderPage(() => Response.json(CLAIMS));

    fireEvent.change(screen.getByLabelText("Rechercher"), {
      target: { value: "DOMINIQUE" },
    });
    expect(rows()).toHaveLength(1);
    expect(counter("Total")).toBe("4");

    fireEvent.change(screen.getByLabelText("Rechercher"), {
      target: { value: "" },
    });
    fireEvent.change(screen.getByLabelText("Statut"), {
      target: { value: "resolved" },
    });
    expect(rows()).toHaveLength(1);
    fireEvent.change(screen.getByLabelText("Type"), {
      target: { value: "billing_issue" },
    });
    expect(rows()).toHaveLength(0);
    // Un filtre sans résultat n'est pas une absence de demande.
    expect(screen.getByText(/ne correspond/)).toBeTruthy();
    expect(screen.queryByText(EMPTY_TEXT)).toBeNull();
  });

  it("signale une liste coupée au plafond de lecture", async () => {
    const many = Array.from({ length: 1000 }, (_, i) =>
      claim({ id: `CLM-${i}` }),
    );
    stubFetch(() => Response.json(many));
    expect(await load()).toMatchObject({ capped: true });
  });
});

describe("aucune demande", () => {
  it("le dit, sans compteur ni message d'erreur", async () => {
    await renderPage(() => Response.json([]));

    expect(screen.getByText(EMPTY_TEXT)).toBeTruthy();
    // L'API signale ses pannes : l'absence de demande se dit sans réserve.
    expect(document.body.textContent).not.toMatch(/panne|administrateur/i);
    expect(screen.queryByRole("alert")).toBeNull();
    expect(screen.queryByText("Total")).toBeNull();
    expect(warn).not.toHaveBeenCalled();
  });
});

describe("demandes illisibles", () => {
  it.each<[string, () => Response | Promise<Response>, RegExp]>([
    [
      "droit manquant",
      () => Response.json({ message: "camille@example.test" }, { status: 403 }),
      /droit/,
    ],
    [
      "erreur serveur",
      () => Response.json({ message: "camille@example.test" }, { status: 500 }),
      /n'a pas répondu correctement/,
    ],
    [
      "réponse qui n'est pas une liste",
      () => Response.json({ success: false, data: [] }),
      /n'a pas répondu correctement/,
    ],
    [
      "réponse illisible",
      () => new Response("camille@example.test"),
      /n'a pas répondu correctement/,
    ],
    [
      "API injoignable",
      () => Promise.reject(new Error("camille@example.test")),
      /n'a pas répondu correctement/,
    ],
  ])("%s : jamais « aucune demande »", async (_name, respond, message) => {
    await renderPage(respond);

    const alert = screen.getByRole("alert");
    expect(alert.textContent).toContain(UNREADABLE_TEXT);
    expect(alert.textContent).toMatch(message);
    expect(screen.queryByText(EMPTY_TEXT)).toBeNull();
    expect(screen.queryByText("Total")).toBeNull();
    expect(warn).toHaveBeenCalledTimes(1);
    expect(JSON.stringify(warn.mock.calls)).not.toContain("example.test");
  });
});

describe("anciennes données d'exemple et fausses actions", () => {
  it.each<[string, () => Response]>([
    ["liste", () => Response.json(CLAIMS)],
    ["aucune demande", () => Response.json([])],
    ["erreur", () => Response.json({}, { status: 500 })],
  ])("absentes de l'état « %s »", async (_name, respond) => {
    const { container } = await renderPage(respond);

    expect(container.textContent).not.toMatch(
      /RET-2025|CMD-9|2[.,]1\s*%|Export|Créer retour|étiquette|Taux/i,
    );
    expect(container.innerHTML).not.toContain("/commercial/returns/");
    expect(container.querySelector("form")).toBeNull();
    expect(route).not.toHaveProperty("action");
  });
});
