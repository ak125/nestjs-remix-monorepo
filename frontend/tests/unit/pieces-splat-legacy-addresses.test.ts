// @vitest-environment node
import {
  createRequestHandler,
  UNSAFE_decodeViaTurboStream as decodeViaTurboStream,
  UNSAFE_SingleFetchRedirectSymbol as SingleFetchRedirectSymbol,
  type ServerBuild,
} from "react-router";
import {
  describe,
  it,
  expect,
  vi,
  beforeAll,
  beforeEach,
  afterEach,
} from "vitest";

import * as splatRoute from "~/routes/pieces.$";
import { fetchRmPageV2 } from "~/services/api/rm-api.service";
import { ApiError } from "~/services/common/errors";
import { buildCacheHeaders } from "~/utils/cache-control";
import { piecesVehicleLoader } from "~/utils/pieces-vehicle.loader.server";
import routeConfig from "../../app/routes";

vi.mock("~/utils/logger", () => ({
  logger: {
    log: vi.fn(),
    error: vi.fn(),
    warn: vi.fn(),
    info: vi.fn(),
    debug: vi.fn(),
  },
}));
// Frontières réseau seulement : le découpage de l'adresse, la lecture de la
// correspondance, le mapping du Read Model et le constructeur d'adresse canonique
// restent réels.
vi.mock("~/services/api/rm-api.service", () => ({ fetchRmPageV2: vi.fn() }));
vi.mock("~/services/pieces/pieces-route.service", () => ({
  fetchBlogArticleWithRelated: vi.fn(() =>
    Promise.resolve({ article: null, relatedArticles: [] }),
  ),
  fetchSeoSwitches: vi.fn(() => Promise.resolve(null)),
}));
vi.mock("~/utils/fetch.utils", () => ({
  fetchJsonOrNull: vi.fn(() => Promise.resolve(null)),
}));
vi.mock("~/utils/pieces-loader.utils", async (importOriginal) => ({
  ...(await importOriginal<Record<string, unknown>>()),
  buildCataloguePromise: vi.fn(() => Promise.resolve(null)),
}));
vi.mock("~/utils/seo/catalog-gammes.server", () => ({
  loadCatalogGammeIds: vi.fn(() => Promise.resolve(null)),
}));

/**
 * Anciennes adresses sous /pieces/ servies par la route attrape-tout
 * `pieces.$.tsx` : fiches produit (plus de quatre segments), adresse de page
 * pièce + véhicule sans « .html » final, marque et numéro séparés par une barre.
 *
 * Les requêtes passent par le vrai `createRequestHandler`, avec les entrées de
 * route de la configuration réelle : la route R2 est montée à côté de
 * l'attrape-tout, ce qui permet de suivre chaque cible et de vérifier qu'elle
 * répond sans nouvelle redirection (un seul saut).
 */

const ORIGIN = "https://www.example.com";
const R2_FILE = "routes/pieces.$gamme.$marque.$modele.$type[.]html.tsx";
const SPLAT_FILE = "routes/pieces.$.tsx";

const R2_PATH =
  "/pieces/filtre-a-huile-7/renault-140/clio-iii-140004/1-5-dci-12345.html";
const R2_BASE = R2_PATH.replace(/\.html$/, "");
const GAMME_PATH = "/pieces/filtre-a-huile-7.html";
// Ancienne fiche produit : page pièce + véhicule, puis équipementier et référence.
const PRODUCT_SHEET = `${R2_BASE}/bosch-30/f026407.html`;
const VEHICULES_FORM =
  "/pieces/filtre-a-huile-7/vehicules/renault/types/clio-iii-1-5-dci-12345/equipementiers/bosch-f026407.html";
const SPLIT_BRAND =
  "/pieces/filtre-a-huile-7/renault/140/clio-iii-140004/1-5-dci-12345.html";

const VEHICLE = {
  typeId: 12345,
  typeName: "1.5 dCi",
  typeAlias: "1-5-dci",
  modeleId: 140004,
  modeleName: "Clio III",
  modeleAlias: "clio-iii",
  marqueId: 140,
  marqueName: "Renault",
  marqueAlias: "renault",
};
const GAMME = { pg_id: 7, pg_name: "Filtre à huile", pg_alias: "filtre-a-huile" };

const servedPage = (vehicleInfo: Record<string, unknown> = VEHICLE) => ({
  success: true,
  count: 1,
  minPrice: 10,
  duration_ms: 1,
  cacheHit: true,
  vehicleInfo,
  gamme: GAMME,
  products: [
    {
      piece_id: 1,
      piece_name: "Filtre",
      piece_reference: "F026407",
      price_ttc: 10,
      pm_id: 30,
      pm_name: "Bosch",
      quality: "OE",
      stock_status: "IN_STOCK",
    },
  ],
  grouped_pieces: [],
  oemRefs: [],
  crossSelling: [],
  filters: null,
  validation: { valid: true, dataQuality: { quality: 100 } },
  seo: { title: "t", h1: "h", description: "d", content: "" },
});
const emptyPage = {
  success: true,
  count: 0,
  products: [],
  validation: { valid: false },
  vehicleInfo: VEHICLE,
  gamme: GAMME,
};

type RouteEntry = {
  id?: string;
  path?: string;
  file: string;
  children?: RouteEntry[];
};

function findRouteEntry(entries: RouteEntry[], file: string): RouteEntry {
  for (const entry of entries) {
    if (entry.file === file) return entry;
    if (entry.children) {
      const found = findRouteEntry(entry.children, file);
      if (found.file === file) return found;
    }
  }
  return { file: "" };
}

let handleRequest: ReturnType<typeof createRequestHandler>;

beforeAll(async () => {
  const entries = (await routeConfig) as unknown as RouteEntry[];
  const r2 = findRouteEntry(entries, R2_FILE);
  const splat = findRouteEntry(entries, SPLAT_FILE);
  expect(r2.path).toBeTruthy();
  expect(splat.path).toBe("pieces/*");
  const r2Id = r2.id ?? "";
  const splatId = splat.id ?? "";
  const routeFlags = {
    hasAction: false,
    hasClientAction: false,
    hasClientLoader: false,
    hasClientMiddleware: false,
    hasErrorBoundary: true,
    hasLoader: true,
  };
  const build = {
    entry: {
      module: {
        default: (_request: Request, status: number, headers: Headers) =>
          new Response("<!doctype html>", { status, headers }),
      },
    },
    routes: {
      root: { id: "root", path: "", module: { default: () => null } },
      [r2Id]: {
        id: r2Id,
        parentId: "root",
        path: r2.path,
        module: {
          loader: piecesVehicleLoader,
          default: () => null,
          ErrorBoundary: () => null,
          headers: buildCacheHeaders(
            "public, max-age=60, s-maxage=86400, stale-while-revalidate=3600",
          ),
        },
      },
      [splatId]: {
        id: splatId,
        parentId: "root",
        path: splat.path,
        module: {
          loader: splatRoute.loader,
          headers: splatRoute.headers,
          default: () => null,
          ErrorBoundary: () => null,
        },
      },
    },
    assets: {
      entry: { module: "/entry.client.js", imports: [] },
      routes: {
        root: {
          id: "root",
          path: "",
          module: "/root.js",
          ...routeFlags,
          hasLoader: false,
        },
        [r2Id]: {
          id: r2Id,
          parentId: "root",
          path: r2.path,
          module: "/r2.js",
          ...routeFlags,
        },
        [splatId]: {
          id: splatId,
          parentId: "root",
          path: splat.path,
          module: "/splat.js",
          ...routeFlags,
        },
      },
      url: "/manifest.js",
      version: "test",
    },
    publicPath: "/",
    assetsBuildDirectory: "build/client",
    future: {},
    ssr: true,
    isSpaMode: false,
    prerender: [],
    routeDiscovery: { mode: "initial", manifestPath: "/__manifest" },
  } as unknown as ServerBuild;
  handleRequest = createRequestHandler(build, "test");
});

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status });

type Backend = {
  /** GET /api/vehicles/types/:id/resolve-remap */
  remap?: () => Response | Promise<Response>;
  /** GET /api/catalog/gammes/by-alias/:alias */
  gamme?: (alias: string) => Response | Promise<Response>;
};

/** Simule le backend ; rend la liste des adresses appelées. */
function stubBackend({ remap, gamme }: Backend = {}) {
  const backend = vi.fn(async (input: RequestInfo | URL) => {
    const url = String(input);
    if (url.includes("/resolve-remap")) {
      return remap ? remap() : json({ found: false });
    }
    const byAlias = /\/api\/catalog\/gammes\/by-alias\/([^/?]+)/.exec(url);
    if (byAlias) {
      return gamme
        ? gamme(decodeURIComponent(byAlias[1]))
        : json({ success: false, data: null });
    }
    // L'API de migration que la route interroge pour les formes hors lot
    // n'existe pas.
    if (url.includes("/api/vehicles/migration/")) return json({}, 404);
    return json({
      success: true,
      alternativeGammes: [],
      alternativeVehicles: [],
      relatedModels: [],
    });
  });
  vi.stubGlobal("fetch", backend);
  return () => backend.mock.calls.map(([input]) => String(input));
}

const gammeFound = (alias: string) =>
  json({ success: true, data: { id: GAMME.pg_id, name: GAMME.pg_name, alias } });

/** Catalogue : « gamme:type » → page servie ; absent → page-v2 404. */
function stubCatalogue(pages: Record<string, unknown>) {
  vi.mocked(fetchRmPageV2).mockImplementation((async (
    gammeId: number,
    vehicleId: number,
  ) => {
    const page = pages[`${gammeId}:${vehicleId}`];
    if (page instanceof Error) throw page;
    if (page) return page;
    throw new ApiError("RM Page V2 API failed: 404", 404);
  }) as never);
}

beforeEach(() => {
  vi.stubEnv("INTERNAL_API_KEY", "");
  vi.stubEnv("SEO_R2_SELLABLE_NOINDEX_ENABLED", "false");
  vi.mocked(fetchRmPageV2).mockReset();
  stubCatalogue({ "7:12345": servedPage() });
  stubBackend();
});

afterEach(() => {
  vi.unstubAllGlobals();
  vi.unstubAllEnvs();
});

const get = (pathAndQuery: string) =>
  handleRequest(new Request(`${ORIGIN}${pathAndQuery}`));

/** 301 vers une adresse du site ; la cible répond 200 sans nouvelle redirection. */
async function expectSingleHop(res: Response, target: string) {
  expect(res.status).toBe(301);
  expect(res.headers.get("Location")).toBe(`${ORIGIN}${target}`);
  const next = await get(target);
  expect(next.status).toBe(200);
  expect(next.headers.get("Location")).toBeNull();
}

function expectUnavailable(res: Response) {
  expect(res.status).toBe(503);
  expect(res.headers.get("Location")).toBeNull();
  expect(res.headers.get("Retry-After")).toBe("300");
  expect(res.headers.get("Cache-Control")).toBe("no-store, must-revalidate");
}

function expectGone(res: Response) {
  expect(res.status).toBe(410);
  expect(res.headers.get("Location")).toBeNull();
  expect(res.headers.get("X-Robots-Tag")).toBe("noindex, follow");
}

function expectNotFound(res: Response) {
  expect(res.status).toBe(404);
  expect(res.headers.get("Location")).toBeNull();
  expect(res.headers.get("X-Robots-Tag")).toBe("noindex, follow");
}

describe("ancienne fiche produit → page pièce + véhicule", () => {
  it("quatre premiers segments = page servie → 301 en un saut vers cette page", async () => {
    const calls = stubBackend();
    await expectSingleHop(await get(PRODUCT_SHEET), R2_PATH);
    expect(fetchRmPageV2).toHaveBeenCalledWith(7, 12345, 200);
    // Numéro actuel : la correspondance des anciens numéros n'est pas lue.
    expect(calls().filter((url) => url.includes("/resolve-remap"))).toEqual([]);
  });

  it("un seul segment après la page (équipementier seul) → même cible", async () => {
    await expectSingleHop(await get(`${R2_BASE}/bosch-30.html`), R2_PATH);
  });

  it("modèle ou alias périmés dans l'adresse → canonique exact, sans saut intermédiaire", async () => {
    await expectSingleHop(
      await get(
        "/pieces/filtre-huile-7/renault-140/clio-140001/ancien-alias-12345/bosch-30/f026407.html",
      ),
      R2_PATH,
    );
  });

  it("ancien numéro de motorisation avec correspondance → canonique du nouveau véhicule", async () => {
    const calls = stubBackend({
      remap: () =>
        json({
          found: true,
          newId: 12345,
          canonicalUrl:
            "/constructeurs/renault-140/clio-iii-140004/1-5-dci-12345.html",
          marqueAlias: "renault",
          marqueId: 140,
          modeleAlias: "clio-iii",
          modeleId: 140004,
          typeAlias: "1-5-dci",
          typeName: "1.5 dCi",
        }),
    });
    await expectSingleHop(
      await get(
        "/pieces/filtre-a-huile-7/renault-140/clio-iii-140004/1-5-dci-123456/bosch-30/f026407.html",
      ),
      R2_PATH,
    );
    expect(
      calls().filter((url) => url.includes("/resolve-remap")),
    ).toEqual([
      expect.stringMatching(/\/api\/vehicles\/types\/123456\/resolve-remap$/),
    ]);
    expect(fetchRmPageV2).toHaveBeenCalledTimes(2); // la lecture, puis la page suivie
    expect(fetchRmPageV2).not.toHaveBeenCalledWith(7, 123456, 200);
  });

  it("paramètres conservés, ancien paramètre r retiré", async () => {
    const res = await get(`${PRODUCT_SHEET}?utm_source=a%20b&r=1&gclid=g`);
    expect(res.status).toBe(301);
    expect(res.headers.get("Location")).toBe(
      `${ORIGIN}${R2_PATH}?utm_source=a+b&gclid=g`,
    );
  });

  it("navigation client (single-fetch) → même redirection 301", async () => {
    const res = await get(`${PRODUCT_SHEET}.data`);
    expect(res.status).toBe(202);
    const decoded = await decodeViaTurboStream(
      res.body as ReadableStream<Uint8Array>,
      globalThis as never,
    );
    const payload = decoded.value as Record<string | symbol, unknown>;
    expect(payload[SingleFetchRedirectSymbol]).toMatchObject({
      redirect: `${ORIGIN}${R2_PATH}`,
      status: 301,
    });
  });

  it("forme /vehicules/…/types/…/equipementiers/… : gamme et motorisation lues sans ambiguïté", async () => {
    await expectSingleHop(await get(VEHICULES_FORM), R2_PATH);
    expect(fetchRmPageV2).toHaveBeenCalledWith(7, 12345, 200);
  });
});

describe("ancienne fiche produit sans page pièce + véhicule servie → gamme, sinon 410", () => {
  it.each([
    ["combinaison absente du catalogue (page-v2 404)", {}],
    ["véhicule sans pièce pour cette gamme", { "7:12345": emptyPage }],
    [
      "véhicule absent du résultat (la page répondrait 404)",
      { "7:12345": { ...servedPage(), vehicleInfo: null } },
    ],
  ])("%s → 301 vers la page de la gamme", async (_label, pages) => {
    stubCatalogue(pages);
    const calls = stubBackend({ gamme: gammeFound });
    const res = await get(PRODUCT_SHEET);
    expect(res.status).toBe(301);
    expect(res.headers.get("Location")).toBe(`${ORIGIN}${GAMME_PATH}`);
    expect(
      calls().filter((url) => url.includes("/by-alias/")),
    ).toEqual([
      expect.stringMatching(/\/api\/catalog\/gammes\/by-alias\/filtre-a-huile$/),
    ]);
  });

  it("forme /vehicules/ sans page servie → page de la gamme", async () => {
    stubCatalogue({});
    stubBackend({ gamme: gammeFound });
    const res = await get(VEHICULES_FORM);
    expect(res.status).toBe(301);
    expect(res.headers.get("Location")).toBe(`${ORIGIN}${GAMME_PATH}`);
  });

  it("véhicule illisible mais gamme lisible → page de la gamme, sans lecture du catalogue véhicule", async () => {
    stubBackend({ gamme: gammeFound });
    const res = await get(
      "/pieces/filtre-a-huile-7/renault/clio-iii/1-5-dci/bosch/f026407.html",
    );
    expect(res.status).toBe(301);
    expect(res.headers.get("Location")).toBe(`${ORIGIN}${GAMME_PATH}`);
    expect(fetchRmPageV2).not.toHaveBeenCalled();
  });

  it.each([
    ["gamme inconnue", () => json({ success: false, data: null })],
    [
      "alias porté par une autre gamme",
      () => json({ success: true, data: { id: 99, name: "x", alias: "filtre-a-huile" } }),
    ],
    ["refus de l'API (4xx)", () => json({}, 400)],
  ])("%s → 410 noindex, jamais l'accueil", async (_label, gamme) => {
    stubCatalogue({});
    stubBackend({ gamme });
    expectGone(await get(PRODUCT_SHEET));
  });

  it("cible gamme : paramètres conservés, r retiré", async () => {
    stubCatalogue({});
    stubBackend({ gamme: gammeFound });
    const res = await get(`${PRODUCT_SHEET}?gclid=g&r=1`);
    expect(res.headers.get("Location")).toBe(
      `${ORIGIN}${GAMME_PATH}?gclid=g`,
    );
  });
});

describe("panne de résolution → 503 non mis en cache, jamais 301, 404 ni 410", () => {
  it.each([500, 502, 503, 429, 408])(
    "catalogue en erreur %i",
    async (status) => {
      stubCatalogue({
        "7:12345": new ApiError(`RM Page V2 API failed: ${status}`, status),
      });
      expectUnavailable(await get(PRODUCT_SHEET));
      expectUnavailable(await get(VEHICULES_FORM));
      expectUnavailable(await get(R2_BASE));
      expectUnavailable(await get(SPLIT_BRAND));
    },
  );

  it("catalogue injoignable", async () => {
    stubCatalogue({ "7:12345": new TypeError("fetch failed") });
    expectUnavailable(await get(PRODUCT_SHEET));
  });

  it.each([
    ["succès non confirmé", { ...servedPage(), success: false }],
    ["compte et liste incohérents", { ...servedPage(), products: [] }],
    [
      "segment d'adresse inutilisable",
      servedPage({ ...VEHICLE, marqueAlias: "", marqueName: "" }),
    ],
  ])("résultat du catalogue inexploitable : %s", async (_label, page) => {
    stubCatalogue({ "7:12345": page });
    expectUnavailable(await get(PRODUCT_SHEET));
  });

  it.each([500, 503, 429])("correspondance en erreur %i", async (status) => {
    stubBackend({ remap: () => json({}, status) });
    expectUnavailable(
      await get(
        "/pieces/filtre-a-huile-7/renault-140/clio-iii-140004/1-5-dci-123456/bosch-30/f026407.html",
      ),
    );
    expect(fetchRmPageV2).not.toHaveBeenCalled();
  });

  it.each([500, 503, 429])("lecture de la gamme en erreur %i", async (status) => {
    stubCatalogue({});
    stubBackend({ gamme: () => json({}, status) });
    expectUnavailable(await get(PRODUCT_SHEET));
  });
});

describe("adresse de page pièce + véhicule mal écrite", () => {
  it("« .html » final oublié → 301 en un saut vers la page", async () => {
    await expectSingleHop(await get(R2_BASE), R2_PATH);
  });

  it("marque et numéro séparés par une barre → 301 en un saut vers la page", async () => {
    await expectSingleHop(await get(SPLIT_BRAND), R2_PATH);
  });

  it("alias périmé et « .html » oublié → canonique exact en un saut", async () => {
    await expectSingleHop(
      await get(
        "/pieces/filtre-a-huile-7/renault-140/clio-iii-140004/ancien-alias-12345",
      ),
      R2_PATH,
    );
  });

  it("paramètres conservés, r retiré", async () => {
    const res = await get(`${R2_BASE}?gclid=g&r=1`);
    expect(res.headers.get("Location")).toBe(
      `${ORIGIN}${R2_PATH}?gclid=g`,
    );
  });

  it.each([R2_BASE, SPLIT_BRAND])(
    "page non servie → réponse actuelle inchangée (404 noindex) : %s",
    async (path) => {
      stubCatalogue({});
      const calls = stubBackend({ gamme: gammeFound });
      expectNotFound(await get(path));
      // Pas de repli sur la gamme pour une adresse de page mal écrite.
      expect(calls().filter((url) => url.includes("/by-alias/"))).toEqual([]);
    },
  );
});

describe("formes hors lot : réponse inchangée, aucune lecture ajoutée", () => {
  it.each([
    ["trois segments sans .html", "/pieces/filtre-a-huile-7/renault-140/clio-iii-140004"],
    ["quatre segments sans numéro", "/pieces/filtre-a-huile/renault/clio-iii/1-5-dci"],
    [
      "quatre segments, motorisation « type-N »",
      "/pieces/filtre-a-huile-7/renault-140/clio-iii-140004/type-123456",
    ],
    [
      "quatre segments, numéro répété",
      "/pieces/filtre-a-huile-7/renault-140/clio-iii-140004/123456-123456",
    ],
    ["fiche produit sans .html", `${R2_BASE}/bosch-30/f026407`],
    ["deux segments finissant par un numéro", "/pieces/filtre-a-huile-7/renault-140.html"],
    ["cinq segments sans numéro de gamme", "/pieces/filtre/renault/clio/dci/bosch-30.html"],
  ])("%s → 404 noindex", async (_label, path) => {
    const calls = stubBackend({ gamme: gammeFound });
    expectNotFound(await get(path));
    expect(fetchRmPageV2).not.toHaveBeenCalled();
    expect(
      calls().filter(
        (url) => url.includes("/resolve-remap") || url.includes("/by-alias/"),
      ),
    ).toEqual([]);
  });

  it("deux segments en .html sans numéro → réponse existante (accueil), sans lecture ajoutée", async () => {
    const calls = stubBackend({ gamme: gammeFound });
    const res = await get("/pieces/filtre-a-huile/renault.html");
    expect(res.status).toBe(301);
    expect(res.headers.get("Location")).toBe("/");
    expect(fetchRmPageV2).not.toHaveBeenCalled();
    expect(
      calls().filter(
        (url) => url.includes("/resolve-remap") || url.includes("/by-alias/"),
      ),
    ).toEqual([]);
  });
});

describe("aucune boucle, aucune cible hors du site", () => {
  it("des alias de catalogue inattendus ne font pas sortir du site", async () => {
    stubCatalogue({
      "7:12345": servedPage({ ...VEHICLE, marqueAlias: "/evil.example" }),
    });
    const res = await get(PRODUCT_SHEET);
    const location = res.headers.get("Location");
    if (location) expect(new URL(location, ORIGIN).origin).toBe(ORIGIN);
    else expectUnavailable(res);
  });

  it("la page de gamme ciblée n'est pas une forme que cette route redirige", async () => {
    stubCatalogue({});
    stubBackend({ gamme: gammeFound });
    const res = await get(PRODUCT_SHEET);
    expect(res.headers.get("Location")).toBe(`${ORIGIN}${GAMME_PATH}`);
    // Sans la route gamme dans ce montage, l'adresse retombe sur l'attrape-tout :
    // même là, aucune redirection n'est émise.
    const next = await get(GAMME_PATH);
    expect(next.headers.get("Location")).toBeNull();
  });
});
