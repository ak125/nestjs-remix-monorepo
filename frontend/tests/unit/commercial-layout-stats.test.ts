/**
 * Menu de l'espace commercial : lecture des chiffres (/api/dashboard/stats).
 *
 * En production `API_URL` n'est pas définie : l'adresse doit venir de
 * `getInternalApiUrl`. Des chiffres illisibles ne deviennent jamais des zéros :
 * le bloc reste absent et l'échec est journalisé sans contenu de réponse.
 */
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { loader } from "~/routes/commercial";

const { getOptionalUser, warn } = vi.hoisted(() => ({
  getOptionalUser: vi.fn(),
  warn: vi.fn(),
}));
vi.mock("~/auth/unified.server", () => ({ getOptionalUser }));
vi.mock("~/utils/logger", () => ({
  logger: { warn, error: vi.fn(), log: vi.fn(), debug: vi.fn() },
}));

const COOKIE = "connect.sid=s%3Asession-de-test";
const STATS = {
  success: true,
  totalOrders: 20,
  completedOrders: 12,
  pendingOrders: 8,
  totalRevenue: 42000,
};

function stubFetch(respond: () => Response | Promise<Response>) {
  const fetchMock = vi.fn(
    async (_input: RequestInfo | URL, _init?: RequestInit) => respond(),
  );
  vi.stubGlobal("fetch", fetchMock);
  return fetchMock;
}

async function loadStats() {
  const result = await (loader as (args: unknown) => Promise<unknown>)({
    request: new Request("https://www.example.test/commercial", {
      headers: { Cookie: COOKIE },
    }),
    context: {},
    params: {},
  });
  return (result as { stats: unknown }).stats;
}

beforeEach(() => {
  warn.mockReset();
  getOptionalUser.mockReset().mockResolvedValue({ level: 5 });
  vi.stubEnv("NODE_ENV", "production");
  vi.stubEnv("API_URL", undefined);
  vi.stubEnv("INTERNAL_API_BASE_URL", undefined);
  vi.stubEnv("PORT", undefined);
});

afterEach(() => {
  vi.unstubAllEnvs();
  vi.unstubAllGlobals();
});

describe("menu commercial : chiffres en production sans API_URL", () => {
  it("lit l'API interne avec le cookie de la session", async () => {
    const fetchMock = stubFetch(() => Response.json(STATS));

    expect(await loadStats()).toMatchObject({ totalOrders: 20 });
    const [url, init] = fetchMock.mock.calls[0];
    expect(String(url)).toBe("http://127.0.0.1:3000/api/dashboard/stats");
    expect(new Headers(init?.headers).get("Cookie")).toBe(COOKIE);
    expect(warn).not.toHaveBeenCalled();
  });

  it("zéro commande lue sans erreur est un vrai chiffre", async () => {
    stubFetch(() =>
      Response.json({
        success: true,
        totalOrders: 0,
        completedOrders: 0,
        pendingOrders: 0,
        totalRevenue: 0,
      }),
    );

    expect(await loadStats()).toMatchObject({ totalOrders: 0 });
    expect(warn).not.toHaveBeenCalled();
  });

  it.each<[string, () => Response | Promise<Response>]>([
    [
      "success false",
      () =>
        Response.json({
          ...STATS,
          totalOrders: 0,
          completedOrders: 0,
          pendingOrders: 0,
          totalRevenue: 0,
          success: false,
          error: "client@example.test",
        }),
    ],
    ["chiffres absents", () => Response.json({ success: true })],
    [
      "refus",
      () => Response.json({ message: "client@example.test" }, { status: 403 }),
    ],
    [
      "erreur serveur",
      () => Response.json({ message: "client@example.test" }, { status: 500 }),
    ],
    ["réponse illisible", () => new Response("client@example.test")],
    ["API injoignable", () => Promise.reject(new Error("client@example.test"))],
  ])("%s : aucun chiffre, échec journalisé", async (_name, respond) => {
    stubFetch(respond);

    expect(await loadStats()).toBeNull();
    expect(warn).toHaveBeenCalledTimes(1);
    expect(JSON.stringify(warn.mock.calls)).not.toContain("example.test");
  });
});
