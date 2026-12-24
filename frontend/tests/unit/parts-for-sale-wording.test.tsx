/**
 * Taille du catalogue affichée : « Plus de 300 000 pièces en vente »
 * (décision de Marwane du 24/12/2026, question 145), écrite une seule fois dans
 * SITE_CONFIG.catalog et lue par le pied de page, l'accueil et le glossaire.
 */
import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { cleanup, render, screen } from "@testing-library/react";
import { type ComponentType } from "react";
import { createRoutesStub } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";

import Footer from "~/components/home/Footer";
import WhyAutomecanikSection from "~/components/home/WhyAutomecanikSection";
import { SITE_CONFIG } from "~/config/site";
import ReferenceIndexPage from "~/routes/reference-auto._index";
import { buildHeroProps } from "~/utils/r1-builders";

vi.mock("~/hooks/useRootData", () => ({
  useReturnPolicy: () => null,
}));

// Absent de jsdom, lu par <Reveal>.
vi.stubGlobal(
  "IntersectionObserver",
  class {
    observe() {}
    unobserve() {}
    disconnect() {}
  },
);

const APP = join(__dirname, "../../app");
const WORDING = "Plus de 300 000 pièces en vente";
const OLD_FIGURE =
  /(?<!\d)[45]00(?:\s|&nbsp;|&#160;|[.,])*000(?!\d)|\b[45]00\s?k\b/i;

/** Texte affiché, espaces insécables et retours à la ligne réduits. */
const flat = (text: string | null) => (text ?? "").replace(/\s+/g, " ").trim();

const renderPage = async (Component: ComponentType) => {
  const Stub = createRoutesStub([
    {
      path: "/",
      Component,
      loader: () => ({ references: [], total: 0 }),
      HydrateFallback: () => null,
    },
  ]);
  const { container } = render(<Stub />);
  await screen.findAllByRole("heading");
  return flat(container.textContent);
};

afterEach(cleanup);

describe("taille du catalogue affichée", () => {
  it("est écrite dans SITE_CONFIG", () => {
    expect(flat(SITE_CONFIG.catalog.partsForSale)).toBe(WORDING);
  });

  it.each([
    ["pied de page", Footer, `${WORDING} pour toutes les marques et modèles.`],
    ["accueil", WhyAutomecanikSection, WORDING],
    [
      "glossaire",
      ReferenceIndexPage,
      `${WORDING} : trouvez celles qui sont compatibles avec votre véhicule.`,
    ],
  ])("%s", async (_name, Component, expected) => {
    const text = await renderPage(Component);
    expect(text).toContain(expected);
    expect(text).not.toMatch(OLD_FIGURE);
    expect(text).not.toMatch(/\d\s?000\+? références/);
  });

  it("bandeau des pages gamme", () => {
    expect(buildHeroProps({}).badges.map(flat)).toContain("300 000+ pièces");
  });

  it("frontend/app n'écrit plus 400 000 ni 500 000 nulle part", () => {
    const found = readdirSync(APP, { recursive: true, withFileTypes: true })
      .filter((entry) => entry.isFile() && /\.tsx?$/.test(entry.name))
      .map((entry) => join(entry.parentPath, entry.name))
      .filter((file) => OLD_FIGURE.test(readFileSync(file, "utf8")));
    expect(found).toEqual([]);
  });
});
