/**
 * Les liens internes visent la page de destination, sans passer par une
 * ancienne adresse /brands renvoyée en 301.
 */
import { cleanup, render, screen } from "@testing-library/react";
import { createRoutesStub } from "react-router";
import { afterEach, beforeEach, expect, it, vi } from "vitest";

import { BrandLogosCarousel } from "~/components/manufacturers/BrandLogosCarousel";
import AutoIndex, {
  loader as autoIndexLoader,
} from "~/routes/blog-pieces-auto.auto._index";
import BrandPage from "~/routes/brands.$brandId";

beforeEach(() => {
  // Absent de jsdom, lu par les carrousels.
  vi.stubGlobal(
    "IntersectionObserver",
    class {
      observe() {}
      unobserve() {}
      disconnect() {}
    },
  );
});
afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

const hrefs = () =>
  screen.getAllByRole("link").map((link) => link.getAttribute("href"));

it("carrousel des marques : le lien vers toutes les marques", async () => {
  const Stub = createRoutesStub([
    { path: "/", Component: () => <BrandLogosCarousel brands={[]} /> },
    {
      path: "/plein",
      Component: () => (
        <BrandLogosCarousel
          brands={[
            {
              id: 140,
              alias: "renault",
              name: "RENAULT",
              name_meta: "RENAULT",
              name_title: "RENAULT",
              logo_url: null,
              url: "/constructeurs/renault-140.html",
              is_active: true,
            },
          ]}
        />
      ),
    },
  ]);
  render(<Stub initialEntries={["/plein"]} />);
  const link = await screen.findByRole("link", {
    name: /voir toutes les marques/i,
  });
  expect(link.getAttribute("href")).toBe("/blog-pieces-auto/auto");
});

it("index des marques : un modèle populaire ouvre la page de sa marque", async () => {
  vi.stubGlobal(
    "fetch",
    vi.fn(async (input: string) => {
      const models = [
        {
          modele_id: 140004,
          modele_name: "CLIO III",
          modele_alias: "clio-iii",
          marque_name: "RENAULT",
          marque_id: 140,
          marque_alias: "renault",
        },
        { modele_id: 2, modele_name: "SANS MARQUE", modele_alias: "sans" },
      ];
      return Response.json({
        success: true,
        data: input.includes("popular-models") ? models : [],
      });
    }),
  );
  const Stub = createRoutesStub([
    {
      path: "/blog-pieces-auto/auto",
      Component: AutoIndex,
      loader: autoIndexLoader as never,
      HydrateFallback: () => null,
    },
  ]);
  render(<Stub initialEntries={["/blog-pieces-auto/auto"]} />);
  await screen.findAllByText(/CLIO III/);
  expect(hrefs()).toContain("/constructeurs/renault-140.html");
  expect(hrefs().filter((href) => href?.startsWith("/brands"))).toEqual([]);
  expect(screen.queryByText(/SANS MARQUE/)).toBeNull();
});

it("page gardée pour un modèle sans équivalent : le fil d'Ariane", async () => {
  const Stub = createRoutesStub([
    {
      path: "/brands/:brandId/*",
      Component: BrandPage,
      HydrateFallback: () => null,
      loader: () => ({
        brand: { marque_id: 13, marque_name: "ALFA ROMEO" },
        models: [],
        types: [],
      }),
    },
  ]);
  render(<Stub initialEntries={["/brands/13/models/2/types"]} />);
  await screen.findAllByText(/ALFA ROMEO/);
  expect(hrefs()).toContain("/blog-pieces-auto/auto");
  expect(hrefs()).not.toContain("/brands");
});
