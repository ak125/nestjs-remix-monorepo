/**
 * Anciennes adresses /brands : renvoi permanent vers la page équivalente.
 *
 * Contrat épinglé, avec les vrais loaders des routes emboîtées :
 *   - l'index, une marque et un modèle répondent 301 vers la page qui les
 *     remplace, en un seul saut, paramètres d'adresse conservés ;
 *   - l'alias vient de l'API, jamais de l'adresse demandée ;
 *   - marque inexistante ou identifiant mal formé : 404, jamais un renvoi ;
 *   - API en panne ou liste vide : 503, jamais un 404 ni un renvoi ;
 *   - modèle sans page à lui : la page garde son comportement, sans renvoi.
 */
import { createStaticHandler, type LoaderFunction } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import { loader as modelPageLoader } from "~/routes/blog-pieces-auto.auto.$marque.$modele";
import { loader as autoIndexLoader } from "~/routes/blog-pieces-auto.auto._index";
import * as brandsLayout from "~/routes/brands";
import { loader as brandLoader } from "~/routes/brands.$brandId";
import { loader as typesLoader } from "~/routes/brands.$brandId.models.$modelId.types";
import { loader as brandsIndexLoader } from "~/routes/brands._index";
import { loader as brandPageLoader } from "~/routes/constructeurs.$brand[.]html";

vi.mock("~/utils/logger", () => ({
  logger: { log: vi.fn(), error: vi.fn(), warn: vi.fn(), info: vi.fn() },
}));

type Answer = number | Error | Record<string, unknown>;

// Relevé sur l'API de DEV le 24 décembre 2026. Deux modèles Alfa Romeo portent
// l'alias « giulia » : la page n'affiche que le premier.
const API: Record<string, Answer> = {
  "/api/vehicles/brands": {
    success: true,
    data: [
      { marque_id: 13, marque_alias: "alfa-romeo", marque_name: "ALFA ROMEO" },
      { marque_id: 140, marque_alias: "renault", marque_name: "RENAULT" },
    ],
  },
  "/api/vehicles/brands/140/models": {
    success: true,
    data: [
      { modele_id: 140004, modele_alias: "clio-iii", modele_name: "CLIO III" },
    ],
  },
  "/api/vehicles/brands/13/models": {
    success: true,
    data: [
      { modele_id: 1, modele_alias: "giulia", modele_name: "GIULIA" },
      { modele_id: 2, modele_alias: "giulia", modele_name: "GIULIA" },
    ],
  },
  "/api/brands/brand/renault/model/clio-iii": {
    success: true,
    data: {
      model: { id: 140004, name: "CLIO III", alias: "clio-iii" },
      types: [{ id: 19051 }],
    },
  },
  "/api/brands/brand/alfa-romeo/model/giulia": {
    success: true,
    data: {
      model: { id: 1, name: "GIULIA", alias: "giulia" },
      types: [{ id: 1 }],
    },
  },
  "/api/brands/140/page-data-rpc": {
    success: true,
    data: {
      brand: {
        marque_id: 140,
        marque_alias: "renault",
        marque_name: "RENAULT",
        marque_display: 1,
      },
      seo: {},
      blog_content: {},
      popular_parts: [],
      popular_gammes: [],
      related_brands: [],
      popular_vehicles: [],
    },
  },
};

let calls: string[] = [];

function stubApi(overrides: Record<string, Answer> = {}) {
  const known = new Map(Object.entries({ ...API, ...overrides }));
  vi.stubGlobal(
    "fetch",
    vi.fn(async (input: string | URL | Request) => {
      const { pathname } = new URL(
        input instanceof Request ? input.url : String(input),
        "http://127.0.0.1",
      );
      calls.push(pathname);
      const answer = known.get(pathname) ?? 404;
      if (answer instanceof Error) throw answer;
      if (typeof answer === "number") {
        return new Response("{}", { status: answer });
      }
      return new Response(JSON.stringify(answer));
    }),
  );
}

beforeEach(() => {
  calls = [];
  stubApi();
});
afterEach(() => vi.unstubAllGlobals());

const asLoader = (loader: unknown) => loader as LoaderFunction;

// Mêmes emboîtements que les fichiers de routes : le loader d'une marque tourne
// aussi pour l'adresse d'un modèle.
const handler = createStaticHandler([
  {
    path: "/brands",
    children: [
      { index: true, loader: asLoader(brandsIndexLoader) },
      {
        path: ":brandId",
        loader: asLoader(brandLoader),
        children: [
          { path: "models/:modelId/types", loader: asLoader(typesLoader) },
        ],
      },
    ],
  },
  { path: "/constructeurs/:brand.html", loader: asLoader(brandPageLoader) },
  { path: "/blog-pieces-auto/auto", loader: asLoader(autoIndexLoader) },
  {
    path: "/blog-pieces-auto/auto/:marque/:modele",
    loader: asLoader(modelPageLoader),
  },
]);

async function visit(address: string) {
  const result = await handler.query(
    new Request(new URL(address, "https://www.automecanik.com")),
  );
  if (result instanceof Response) {
    return { status: result.status, location: result.headers.get("Location") };
  }
  return { status: result.statusCode, location: null };
}

const EQUIVALENTS = [
  ["l'index", "/brands", "/blog-pieces-auto/auto"],
  ["une marque", "/brands/140", "/constructeurs/renault-140.html"],
  [
    "une marque, barre finale",
    "/brands/140/",
    "/constructeurs/renault-140.html",
  ],
  [
    "un modèle",
    "/brands/140/models/140004/types",
    "/blog-pieces-auto/auto/renault/clio-iii",
  ],
] as const;

describe("adresse avec une page équivalente", () => {
  it.each(EQUIVALENTS)("%s : 301 vers la page", async (_, from, to) => {
    expect(await visit(from)).toEqual({ status: 301, location: to });
  });

  it.each(EQUIVALENTS)("%s : paramètres conservés", async (_, from, to) => {
    const search = "?utm_source=lettre&gclid=a%26b";
    expect(await visit(from + search)).toEqual({
      status: 301,
      location: to + search,
    });
  });

  it.each(EQUIVALENTS)("%s : un seul saut", async (_, from) => {
    const { location } = await visit(from);
    expect(await visit(location!)).toEqual({ status: 200, location: null });
  });
});

describe("adresse qui ne désigne aucune marque", () => {
  it.each([
    ["marque inexistante", "/brands/999999"],
    [
      "marque inexistante, avec un modèle réel",
      "/brands/999999/models/140004/types",
    ],
  ])("%s : 404", async (_, from) => {
    expect(await visit(from)).toEqual({ status: 404, location: null });
  });

  it.each([
    "/brands/abc",
    "/brands/renault",
    "/brands/types",
    "/brands/0140",
    "/brands/-140",
    "/brands/140.5",
    "/brands/140abc",
    "/brands/%2F%2Fexemple.test",
    "/brands/abc/models/140004/types",
    "/brands/140/models/abc/types",
  ])("identifiant mal formé, %s : 404", async (from) => {
    expect(await visit(from)).toEqual({ status: 404, location: null });
  });

  it("identifiant qui n'est pas un nombre : aucune lecture", async () => {
    await visit("/brands/abc");
    expect(calls).toEqual([]);
  });

  it("l'erreur porte noindex et ne se met pas en cache", async () => {
    const { headers } = brandsLayout as unknown as {
      headers?: (args: unknown) => Record<string, string>;
    };
    expect(
      headers?.({ errorHeaders: new Headers(), loaderHeaders: new Headers() }),
    ).toMatchObject({
      "Cache-Control": expect.stringContaining("no-store"),
      "X-Robots-Tag": "noindex, follow",
    });
  });
});

describe("données illisibles : 503, ni 404 ni renvoi", () => {
  const BRANDS = "/api/vehicles/brands";
  it.each<[string, string, Record<string, Answer>]>([
    ["marques en panne", "/brands/140", { [BRANDS]: 500 }],
    ["marques injoignables", "/brands/140", { [BRANDS]: new Error("réseau") }],
    ["liste vide", "/brands/140", { [BRANDS]: { success: true, data: [] } }],
    [
      "marque sans alias",
      "/brands/140",
      { [BRANDS]: { data: [{ marque_id: 140, marque_name: "RENAULT" }] } },
    ],
    [
      "modèles en panne",
      "/brands/140/models/140004/types",
      { "/api/vehicles/brands/140/models": 500 },
    ],
    [
      "page du modèle en panne",
      "/brands/140/models/140004/types",
      { "/api/brands/brand/renault/model/clio-iii": 500 },
    ],
  ])("%s", async (_, from, overrides) => {
    stubApi(overrides);
    expect(await visit(from)).toEqual({ status: 503, location: null });
  });
});

describe("modèle sans page à lui : pas de renvoi", () => {
  it.each<[string, string, Record<string, Answer>]>([
    ["alias partagé, page d'un autre modèle", "/brands/13/models/2/types", {}],
    ["modèle absent de la marque", "/brands/140/models/2/types", {}],
    [
      "page du modèle introuvable",
      "/brands/140/models/140004/types",
      { "/api/brands/brand/renault/model/clio-iii": { success: false } },
    ],
    [
      "page du modèle sans motorisation",
      "/brands/140/models/140004/types",
      {
        "/api/brands/brand/renault/model/clio-iii": {
          success: true,
          data: { model: { id: 140004 }, types: [] },
        },
      },
    ],
  ])("%s", async (_, from, overrides) => {
    stubApi(overrides);
    expect(await visit(from)).toEqual({ status: 200, location: null });
  });

  it("le premier modèle de l'alias partagé est bien renvoyé", async () => {
    expect(await visit("/brands/13/models/1/types")).toEqual({
      status: 301,
      location: "/blog-pieces-auto/auto/alfa-romeo/giulia",
    });
  });
});
