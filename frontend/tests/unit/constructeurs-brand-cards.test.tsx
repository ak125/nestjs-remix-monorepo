// @vitest-environment node
import { createElement } from "react";
import { renderToString } from "react-dom/server";
import {
  createStaticHandler,
  createStaticRouter,
  StaticRouterProvider,
} from "react-router";
import { afterEach, beforeEach, expect, it, vi } from "vitest";
import * as page from "~/routes/blog-pieces-auto.constructeurs._index";

/** Chaque marque de l'API sort avec son nom et un lien, ou ne sort pas. */
const brand = (id: number, name: unknown, alias: unknown) => ({
  marque_id: id,
  marque_name: name,
  marque_alias: alias,
  marque_logo: null,
});
const BRANDS = [
  brand(1, "ALFA ROMEO", "alfa-romeo"),
  brand(2, "AUDI", "audi"),
  brand(3, "MERCEDES", "mercedes-benz"),
];

const serve = (data: unknown[]) =>
  vi.stubGlobal(
    "fetch",
    vi.fn(async () => Response.json({ success: true, data, total: 0 })),
  );

async function visit(search = "") {
  const handler = createStaticHandler([
    { path: "*", Component: page.default, loader: page.loader as never },
  ]);
  const context = await handler.query(
    new Request(`http://localhost/blog-pieces-auto/constructeurs${search}`),
  );
  if (context instanceof Response) throw new Error("réponse inattendue");
  const html = renderToString(
    createElement(StaticRouterProvider, {
      router: createStaticRouter(handler.dataRoutes, context),
      context,
      hydrate: false,
    }),
  ).replace(/<!-- -->/g, "");
  const cards = [
    ...html.matchAll(
      /href="(\/blog-pieces-auto\/(?:auto|constructeurs)\/(?!concepts)[^"]+)"[^>]*>([\s\S]*?)<\/a>/g,
    ),
  ].map(([, href, body]) => ({
    href,
    name: /<h3[^>]*>([^<]*)</.exec(body)?.[1],
    body,
  }));
  return { html, cards };
}

const warn = vi.spyOn(console, "warn").mockImplementation(() => undefined);
beforeEach(() => warn.mockClear());
afterEach(() => vi.unstubAllGlobals());

it("chaque marque a son nom et mène à sa page", async () => {
  serve(BRANDS);
  const { html, cards } = await visit();
  expect(cards.map(({ href, name }) => [name, href])).toEqual([
    ["ALFA ROMEO", "/blog-pieces-auto/auto/alfa-romeo"],
    ["AUDI", "/blog-pieces-auto/auto/audi"],
    ["MERCEDES", "/blog-pieces-auto/auto/mercedes-benz"],
  ]);
  expect(html).not.toContain("undefined");
});

it("aucun nombre de modèles ni de vues sans donnée", async () => {
  serve(BRANDS);
  const { cards } = await visit();
  expect(cards).toHaveLength(3);
  for (const { body } of cards) {
    expect(body.replace(/<[^>]+>/g, " ")).not.toMatch(/\d/);
  }
});

it.each([
  ["sans nom", brand(9, null, "sans-nom")],
  ["nom vide", brand(9, " ", "sans-nom")],
  ["sans alias", brand(9, "SANS ALIAS", null)],
])("marque %s : non affichée et journalisée", async (_, broken) => {
  serve([...BRANDS, broken]);
  const { html, cards } = await visit();
  expect(cards).toHaveLength(3);
  expect(html).toContain("3 constructeurs");
  expect(warn).toHaveBeenCalledWith(expect.stringContaining("id 9"));
});

it("filtre par lettre : les marques de l'API, pas les fiches de repli", async () => {
  serve(BRANDS);
  const { cards } = await visit("?letter=A");
  expect(cards.map((c) => c.name)).toEqual(["ALFA ROMEO", "AUDI"]);
  expect(warn).not.toHaveBeenCalled();
});

it("filtre par marque", async () => {
  serve(BRANDS);
  const { cards } = await visit("?brand=MERCEDES");
  expect(cards.map((c) => c.name)).toEqual(["MERCEDES"]);
});
