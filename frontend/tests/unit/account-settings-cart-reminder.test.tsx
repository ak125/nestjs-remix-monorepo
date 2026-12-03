/**
 * Paramètres du compte (/account/settings) — refus des rappels de panier
 * (mandat GC, complément 3 ; décision 226 du 29-11-2026).
 *
 * Choix distinct du consentement marketing, accepté tant que le client ne l'a
 * pas refusé. Ce test verrouille :
 *  - la page lit le choix via GET /api/users/profile/cart-reminder, avec le
 *    cookie de session ; un échec de lecture n'affiche aucune case ;
 *  - case cochée → PUT { enabled: true } (remise à NULL côté base) ; case
 *    absente → PUT { enabled: false } (date du refus) ;
 *  - un refus du backend est affiché, jamais transformé en succès ;
 *  - ce choix et le consentement marketing ne s'écrivent pas l'un l'autre.
 *
 * Identifiants fictifs : aucune donnée client.
 *
 * @see frontend/app/routes/account.settings.tsx
 * @see frontend/app/services/profile.server.ts (getCartReminder, updateCartReminder)
 * @see backend/src/modules/users/users-final.controller.ts (profile/cart-reminder)
 */
import { cleanup, render, screen } from "@testing-library/react";
import {
  createRoutesStub,
  type ActionFunctionArgs,
  type LoaderFunctionArgs,
} from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import AccountSettings, { action, loader } from "~/routes/account.settings";

vi.mock("~/utils/logger", () => ({
  logger: { error: vi.fn(), warn: vi.fn(), log: vi.fn(), debug: vi.fn() },
}));

vi.mock("~/auth/unified.server", () => ({
  requireUser: vi.fn(async () => ({ id: "u-1", email: "client@example.com" })),
}));

const COOKIE = "connect.sid=s%3Asession-de-test";
const ENDPOINT = "http://localhost:3000/api/users/profile/cart-reminder";
const CONSENT_ENDPOINT =
  "http://localhost:3000/api/users/profile/marketing-consent";
const LABEL = "Recevoir un rappel quand je laisse des articles dans mon panier";
const ACCEPTED = { enabled: true, optedOutAt: null };
const REFUSED = { enabled: false, optedOutAt: "2026-11-29T20:00:00.000Z" };
const SAVE_FAILED =
  "Votre choix n'a pas pu être enregistré. Réessayez dans quelques instants.";

const context = {} as unknown as ActionFunctionArgs["context"];

type Call = { url: string; method: string; headers: Headers; body?: string };
type Reply = { status: number; body?: unknown } | Error;

/** Réponses par adresse ; une adresse non prévue répond 404. */
function stubFetch(replies: Record<string, Reply>) {
  const calls: Call[] = [];
  vi.stubGlobal(
    "fetch",
    vi.fn(async (input: RequestInfo | URL, init?: RequestInit) => {
      const url = String(input);
      calls.push({
        url,
        method: init?.method ?? "GET",
        headers: new Headers(init?.headers),
        body: init?.body as string | undefined,
      });
      const reply = replies[url] ?? { status: 404 };
      if (reply instanceof Error) throw reply;
      return new Response(JSON.stringify(reply.body ?? {}), {
        status: reply.status,
        headers: { "Content-Type": "application/json" },
      });
    }),
  );
  return calls;
}

async function runLoader() {
  return loader({
    request: new Request("http://localhost:3000/account/settings", {
      headers: { Cookie: COOKIE },
    }),
    context,
    params: {},
  } as LoaderFunctionArgs);
}

async function runAction(fields: Record<string, string>) {
  const form = new FormData();
  for (const [k, v] of Object.entries(fields)) form.set(k, v);
  return action({
    request: new Request("http://localhost:3000/account/settings", {
      method: "POST",
      body: form,
      headers: { Cookie: COOKIE },
    }),
    context,
    params: {},
  } as ActionFunctionArgs);
}

// `data()` renvoie un objet { data, init } ; `redirect()` une Response.
function asData(result: unknown) {
  return result as {
    data: { success?: boolean; error?: string };
    init: { status: number };
  };
}

beforeEach(() => {
  vi.unstubAllGlobals();
});

afterEach(() => {
  vi.unstubAllGlobals();
  cleanup();
});

describe("loader — lecture du choix des rappels de panier", () => {
  it("lit GET /api/users/profile/cart-reminder avec le cookie", async () => {
    const calls = stubFetch({
      [ENDPOINT]: { status: 200, body: { success: true, data: REFUSED } },
    });

    const result = await runLoader();

    const reminderCalls = calls.filter((call) => call.url === ENDPOINT);
    expect(reminderCalls).toHaveLength(1);
    expect(reminderCalls[0].method).toBe("GET");
    expect(reminderCalls[0].headers.get("Cookie")).toBe(COOKIE);
    expect(result.cartReminder).toEqual(REFUSED);
  });

  it.each([
    ["une erreur backend", { status: 500, body: { message: "boom" } }],
    [
      "une réponse hors contrat",
      { status: 200, body: { success: true, data: { enabled: "yes" } } },
    ],
    ["un appel qui échoue", new Error("ECONNREFUSED")],
  ])("ne présente aucun état après %s", async (_label, reply) => {
    stubFetch({ [ENDPOINT]: reply as Reply });

    const result = await runLoader();

    expect(result.cartReminder).toBeNull();
  });

  it("un échec de cette lecture laisse le consentement marketing lisible", async () => {
    const consent = {
      granted: true,
      grantedAt: "2026-10-19T08:00:00.000Z",
      source: "register",
    };
    stubFetch({
      [ENDPOINT]: new Error("ECONNREFUSED"),
      [CONSENT_ENDPOINT]: {
        status: 200,
        body: { success: true, data: consent },
      },
    });

    const result = await runLoader();

    expect(result.cartReminder).toBeNull();
    expect(result.marketingConsent).toEqual(consent);
  });
});

describe("action — enregistrement du choix des rappels", () => {
  it("case cochée : PUT { enabled: true } avec le cookie", async () => {
    const calls = stubFetch({
      [ENDPOINT]: { status: 200, body: { success: true, data: ACCEPTED } },
    });

    const result = await runAction({
      _action: "updateCartReminder",
      cartReminder: "on",
    });

    expect(calls).toHaveLength(1);
    expect(calls[0].method).toBe("PUT");
    expect(calls[0].url).toBe(ENDPOINT);
    expect(calls[0].headers.get("Cookie")).toBe(COOKIE);
    expect(JSON.parse(calls[0].body ?? "")).toEqual({ enabled: true });
    expect(result).toEqual({
      success: true,
      message: "C'est noté : vous acceptez les rappels de panier.",
    });
  });

  it("case décochée (absente du formulaire) : PUT { enabled: false }", async () => {
    const calls = stubFetch({
      [ENDPOINT]: { status: 200, body: { success: true, data: REFUSED } },
    });

    const result = await runAction({ _action: "updateCartReminder" });

    expect(calls).toHaveLength(1);
    expect(JSON.parse(calls[0].body ?? "")).toEqual({ enabled: false });
    expect(result).toEqual({
      success: true,
      message: "C'est noté : vous ne recevrez plus de rappel de panier.",
    });
  });

  it("n'écrit pas le consentement marketing", async () => {
    const calls = stubFetch({
      [ENDPOINT]: { status: 200, body: { success: true, data: REFUSED } },
    });

    await runAction({ _action: "updateCartReminder", marketingConsent: "on" });

    expect(calls.map((call) => call.url)).toEqual([ENDPOINT]);
  });

  it("le consentement marketing n'écrit pas ce choix", async () => {
    const calls = stubFetch({
      [CONSENT_ENDPOINT]: {
        status: 200,
        body: {
          success: true,
          data: { granted: false, grantedAt: null, source: null },
        },
      },
    });

    await runAction({ _action: "updateMarketingConsent", cartReminder: "on" });

    expect(calls.map((call) => call.url)).toEqual([CONSENT_ENDPOINT]);
  });

  it.each([
    ["une erreur backend", { status: 500, body: { message: "boom" } }],
    [
      "une réponse hors contrat",
      { status: 200, body: { success: true, data: null } },
    ],
    ["un appel qui échoue", new Error("ECONNREFUSED")],
  ])("affiche une erreur après %s, jamais un succès", async (_l, reply) => {
    stubFetch({ [ENDPOINT]: reply as Reply });

    const result = asData(await runAction({ _action: "updateCartReminder" }));

    expect(result.init.status).toBe(500);
    expect(result.data.success).toBe(false);
    expect(result.data.error).toBe(SAVE_FAILED);
  });

  it("session expirée côté backend : renvoie vers /login", async () => {
    stubFetch({ [ENDPOINT]: { status: 401 } });

    const result = await runAction({ _action: "updateCartReminder" });

    expect(result).toBeInstanceOf(Response);
    expect((result as Response).headers.get("Location")).toBe("/login");
  });
});

function renderPage(cartReminder: unknown) {
  const Stub = createRoutesStub([
    {
      path: "/account/settings",
      Component: AccountSettings,
      HydrateFallback: () => null,
      loader: () => ({
        user: { id: "u-1" },
        marketingConsent: null,
        cartReminder,
      }),
    },
  ]);
  return render(<Stub initialEntries={["/account/settings"]} />);
}

describe("page — case des rappels de panier", () => {
  it("cochée tant qu'aucun refus n'est enregistré", async () => {
    renderPage(ACCEPTED);

    const box = (await screen.findByLabelText(LABEL)) as HTMLInputElement;
    expect(box.checked).toBe(true);
    expect(box.name).toBe("cartReminder");
    expect(screen.queryByText(/Rappels refusés le/)).toBeNull();
  });

  it("décochée après un refus, avec sa date", async () => {
    renderPage(REFUSED);

    const box = (await screen.findByLabelText(LABEL)) as HTMLInputElement;
    expect(box.checked).toBe(false);
    expect(screen.getByText(/Rappels refusés le/)).toBeTruthy();
  });

  it("n'affiche aucune case quand le choix n'a pas pu être lu", async () => {
    renderPage(null);

    expect(
      await screen.findByText(
        /Votre choix pour les rappels de panier n'a pas pu être chargé/,
      ),
    ).toBeTruthy();
    expect(screen.queryByLabelText(LABEL)).toBeNull();
  });
});
