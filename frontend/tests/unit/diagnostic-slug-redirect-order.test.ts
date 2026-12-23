import { beforeEach, describe, expect, it, vi } from "vitest";

import { loader } from "~/routes/diagnostic-auto.$slug";
import { logger } from "~/utils/logger";

// vi.mock is hoisted by Vitest's transformer (runs before imports at runtime),
// safe to declare after the import for ESLint's `import/first` rule.
vi.mock("~/utils/logger", () => ({
  logger: { error: vi.fn(), warn: vi.fn(), info: vi.fn() },
}));

/**
 * Ordre des redirections R5 : la cible en base (get_r5_redirect_target) passe
 * avant la normalisation du slug. Cinq fiches ont un slug terminé par un tiret
 * (« bruit- »…) ; normalisées d'abord, elles partaient vers
 * /diagnostic-auto/bruit, qui n'existe pas (404).
 *
 * L'API est simulée avec les réponses relevées en PROD le 2026-12-12.
 */
const TARGETS: Record<string, string> = {
  "bruit-": "/diagnostic-auto",
  "voyant-": "/diagnostic-auto",
  "bruit-volant-moteur": "/diagnostic-auto",
  "bruit-alternateur":
    "/blog-pieces-auto/conseils/alternateur#diagnostic-rapide",
};

const REDIRECT_PREFIX = "/api/seo/diagnostic/redirect/";
const fetchMock = vi.fn();

/** Slugs demandés à l'endpoint de cible, décodés comme le fait le backend. */
function lookedUpSlugs(): string[] {
  return fetchMock.mock.calls
    .map(([input]) => new URL(String(input)).pathname)
    .filter((path) => path.startsWith(REDIRECT_PREFIX))
    .map((path) => decodeURIComponent(path.slice(REDIRECT_PREFIX.length)));
}

async function run(slug: string): Promise<{
  status: number;
  location: string | null;
}> {
  let result: unknown;
  try {
    result = await loader({
      request: new Request(
        `https://www.automecanik.com/diagnostic-auto/${encodeURIComponent(slug)}`,
      ),
      params: { slug },
      context: {},
    } as never);
  } catch (thrown) {
    result = thrown;
  }
  if (!(result instanceof Response)) {
    throw new Error("le loader n'a pas rendu de Response");
  }
  return { status: result.status, location: result.headers.get("Location") };
}

beforeEach(() => {
  vi.clearAllMocks();
  fetchMock.mockReset();
  fetchMock.mockImplementation(async (input: RequestInfo | URL) => {
    const { pathname } = new URL(String(input));
    if (!pathname.startsWith(REDIRECT_PREFIX)) {
      return new Response("{}", { status: 404 });
    }
    const slug = decodeURIComponent(pathname.slice(REDIRECT_PREFIX.length));
    return Response.json({ redirect_to: TARGETS[slug] ?? null });
  });
  vi.stubGlobal("fetch", fetchMock);
});

describe("diagnostic-auto/:slug — la cible en base passe avant la normalisation", () => {
  it.each(["bruit-", "voyant-"])(
    "« %s » mène à /diagnostic-auto en une seule 301",
    async (slug) => {
      expect(await run(slug)).toEqual({
        status: 301,
        location: "/diagnostic-auto",
      });
      expect(lookedUpSlugs()).toEqual([slug]);
    },
  );

  it.each([
    ["slug-inconnu-", "/diagnostic-auto/slug-inconnu"],
    ["Bruit-Alternateur", "/diagnostic-auto/bruit-alternateur"],
    ["bruit démarreur", "/diagnostic-auto/bruit-demarreur"],
    ["bruit/../x?y#z", "/diagnostic-auto/bruitxyz"],
  ])(
    "« %s », mal formé et sans cible, garde la 301 de normalisation",
    async (slug, location) => {
      expect(await run(slug)).toEqual({ status: 301, location });
    },
  );

  it("demande la cible du slug reçu, encodé, sans changer d'endpoint", async () => {
    await run("bruit/../x?y#z");
    expect(lookedUpSlugs()).toEqual(["bruit/../x?y#z"]);
  });

  it.each([
    ["panne réseau", async () => Promise.reject(new Error("ECONNREFUSED"))],
    ["HTTP 500", async () => new Response("", { status: 500 })],
    ["corps illisible", async () => new Response("<html>")],
  ])(
    "cible indisponible (%s) : normalisation conservée et panne journalisée",
    async (_cas, reply) => {
      fetchMock.mockImplementation(reply);
      expect(await run("bruit-")).toEqual({
        status: 301,
        location: "/diagnostic-auto/bruit",
      });
      expect(logger.warn).toHaveBeenCalledTimes(1);
    },
  );
});

describe("diagnostic-auto/:slug — slugs bien formés inchangés", () => {
  it.each([
    [
      "bruit-alternateur",
      "/blog-pieces-auto/conseils/alternateur#diagnostic-rapide",
    ],
    ["bruit-volant-moteur", "/diagnostic-auto"],
  ])("« %s » garde sa cible %s", async (slug, location) => {
    expect(await run(slug)).toEqual({ status: 301, location });
  });

  it("slug inconnu sans cible : 404", async () => {
    expect(await run("bruit")).toEqual({ status: 404, location: null });
  });
});
