/**
 * Page des constructeurs (/brands) et pages de marque : un seul H1 par page, une
 * image de partage. Le gabarit brands.tsx entoure toutes les routes brands.* : son
 * titre s'ajoutait au H1 de chacune.
 */
import { existsSync } from "node:fs";
import { resolve } from "node:path";
import { cleanup, render, screen } from "@testing-library/react";
import { createRoutesStub } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";

import BrandsLayout from "~/routes/brands";
import BrandPage from "~/routes/brands.$brandId";
import BrandTypesPage from "~/routes/brands.$brandId.models.$modelId.types";
import BrandsIndex, { meta as brandsMeta } from "~/routes/brands._index";
import { meta as constructeurMeta } from "~/routes/constructeurs.$brand[.]html";

// Absent de jsdom, lu par les carrousels.
vi.stubGlobal(
  "IntersectionObserver",
  class {
    observe() {}
    unobserve() {}
    disconnect() {}
  },
);

const brand = { marque_id: 140, marque_name: "RENAULT" };

const PAGES = [
  {
    url: "/brands",
    h1: "Marques Automobiles",
    route: {
      index: true as const,
      Component: BrandsIndex,
      loader: () => ({
        brands: [brand],
        total: 1,
        popularModels: [],
        brandLogos: [],
      }),
    },
  },
  {
    url: "/brands/140",
    h1: "RENAULT",
    route: {
      path: ":brandId",
      Component: BrandPage,
      loader: () => ({ brand, models: [], types: [] }),
    },
  },
  {
    url: "/brands/140/models/1/types",
    h1: "CLIO",
    route: {
      path: ":brandId/models/:modelId/types",
      Component: BrandTypesPage,
      loader: () => ({
        brand,
        model: { modele_id: 1, modele_name: "CLIO" },
        types: [],
        stats: { totalTypes: 0, fuelTypes: [], powerRange: { min: 0, max: 0 } },
      }),
    },
  },
];

afterEach(cleanup);

describe("un seul H1 par page", () => {
  it.each(PAGES)("$url", async ({ url, h1, route }) => {
    const Stub = createRoutesStub([
      {
        path: "/brands",
        Component: BrandsLayout,
        HydrateFallback: () => null,
        children: [route],
      },
    ]);
    render(<Stub initialEntries={[url]} />);
    // Le bandeau commun reste affiché, sans être un titre de niveau 1.
    await screen.findByText("Catalogue Marques Automobiles");
    const titles = screen.getAllByRole("heading", { level: 1 });
    expect(titles.map((title) => title.textContent)).toEqual([h1]);
  });
});

describe("image de partage", () => {
  const location = { pathname: "/constructeurs/renault-140.html" };
  it.each([
    ["/brands", brandsMeta, { total: 1 }],
    [
      "page de marque",
      constructeurMeta,
      {
        seo: { title: "t", description: "d", robots: "index, follow" },
        brand: { ...brand, marque_alias: "renault" },
      },
    ],
  ])("%s", (_name, meta, loaderData) => {
    const tags = (meta as unknown as (args: object) => object[])({
      loaderData,
      location,
      matches: [],
      params: {},
    }) as { property?: string; content?: string }[];
    const content = (property: string) =>
      tags.filter((tag) => tag.property === property).map((tag) => tag.content);
    expect(content("og:image")).toEqual([
      "https://www.automecanik.com/images/og/selection.webp",
    ]);
    expect(content("og:image:width")).toEqual(["1200"]);
    expect(content("og:image:height")).toEqual(["630"]);
    expect(
      existsSync(resolve(__dirname, "../../public/images/og/selection.webp")),
    ).toBe(true);
  });
});
