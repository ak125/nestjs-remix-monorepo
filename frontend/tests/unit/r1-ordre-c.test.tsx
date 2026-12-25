import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { cleanup, render, screen, within } from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";
import GammeDiagnosticCTA from "~/components/gamme/GammeDiagnosticCTA";
import GammeErrors from "~/components/gamme/GammeErrors";
import GammeHero from "~/components/gamme/GammeHero";
import GammeQuickNav from "~/components/gamme/GammeQuickNav";
import { extractEditorialBlocks } from "~/utils/editorial-parser";
import { buildR1Breadcrumbs } from "~/utils/r1-builders";

vi.mock("~/components/vehicle/VehicleSelector", () => ({
  default: () => <div data-testid="selecteur" />,
}));
vi.mock("~/components/layout", () => ({
  Reveal: ({ children }: { children: React.ReactNode }) => children,
  Section: ({ children }: { children: React.ReactNode }) => children,
}));
afterEach(cleanup);

const route = readFileSync(
  resolve(process.cwd(), "app/routes/pieces.$slug.tsx"),
  "utf8",
);
/** Position d'un repère de la page dans le code, et erreur s'il manque ou se répète. */
const place = (repere: string) => {
  expect(route.split(repere), repere).toHaveLength(2);
  return route.indexOf(repere);
};
/** Fonds possibles d'une section : un seul, ou [avec FAQ, sans FAQ]. */
const fonds = (id: string) => {
  const balise = route.slice(place(`id="${id}"`)).split(/\n\s*>|">/)[0];
  return balise.match(/\bbg-(?:white|slate-50)\b/g);
};
const labels = () =>
  screen.getAllByRole("button").map((b) => b.textContent?.trim());

describe("Ordre C de la page R1", () => {
  it("place le diagnostic en haut et les cartes par motorisation après la FAQ", () => {
    const reperes = [
      "<GammeHero",
      "<GammeDiagnosticCTA />",
      "</GammeHero>",
      "<GammeQuickNav",
      'id="bien-choisir"',
      'id="qualite-prix"',
      "<GammeFaq",
      'id="reference"',
      "<MotorisationsSection",
      'id="aller-plus-loin"',
    ];
    const positions = reperes.map(place);
    expect(positions).toEqual([...positions].sort((a, b) => a - b));
  });

  it("alterne les fonds, avec ou sans FAQ", () => {
    expect(fonds("bien-choisir")).toEqual(["bg-white"]);
    expect(fonds("qualite-prix")).toEqual(["bg-slate-50"]);
    // Les sections suivantes s'inversent quand la FAQ ou le bloc « marques »
    // manque ; le rendu est vérifié dans r1-bloc-marques.test.tsx.
    expect(fonds("reference")).toEqual(["bg-slate-50", "bg-white"]);
    expect(fonds("aller-plus-loin")).toEqual(["bg-white", "bg-slate-50"]);
  });

  it.each([
    [
      true,
      true,
      ["Bien choisir", "Prix & Marques", "FAQ", "Véhicule", "Voir aussi"],
    ],
    [false, true, ["Prix & Marques", "FAQ", "Véhicule", "Voir aussi"]],
    [true, false, ["Bien choisir", "Prix & Marques", "Véhicule", "Voir aussi"]],
  ])(
    "suit cet ordre dans la navigation (conseils %s, FAQ %s)",
    (hasChoice, hasFaq, attendu) => {
      render(
        <GammeQuickNav
          hasChoice={hasChoice}
          hasFaq={hasFaq}
          offerLabel="Prix & Marques"
        />,
      );
      expect(labels()).toEqual(attendu);
    },
  );

  it("rend le focus visible et masque les icônes aux lecteurs d'écran", () => {
    render(<GammeQuickNav offerLabel="Prix & Marques" />);
    for (const button of screen.getAllByRole("button")) {
      expect(button.className).toContain("focus-visible:ring-2");
      expect(button.querySelector("svg")?.getAttribute("aria-hidden")).toBe(
        "true",
      );
    }
  });
});

describe("Textes écrits dans la page R1", () => {
  it("affiche l'usure et la périodicité dans « Bien choisir », avant les critères", () => {
    const reperes = [
      'id="bien-choisir"',
      "{data.roleNote}</p>",
      "checks.length > 0 && (",
    ].map(place);
    expect(reperes).toEqual([...reperes].sort((a, b) => a - b));
  });

  it("écrit « pièce » avec son accent dans les textes de repli", () => {
    expect(route).not.toMatch(/\|\| "piece"/i);
    expect(buildR1Breadcrumbs("")[2].label).toBe("Pièce");
  });

  it("ne renvoie plus le fil d'Ariane vers /pieces, qui répond 404", () => {
    expect(buildR1Breadcrumbs("Turbo")[1].href).toBe("/#catalogue");
  });
});

describe("Diagnostic près du sélecteur", () => {
  const renderHero = () =>
    render(
      <MemoryRouter>
        <GammeHero
          gammeName="Filtre à huile"
          pgPic="/img/filtre.webp"
          breadcrumbs={[]}
          kpis={{ motorisationsCount: 0, modelsCount: 0, equipCount: 0 }}
        >
          <GammeDiagnosticCTA />
        </GammeHero>
      </MemoryRouter>,
    );

  it("précède le sélecteur sans entrer dans son groupe", () => {
    renderHero();
    const groupe = screen.getByRole("group", {
      name: "Sélection du véhicule",
    });
    const lien = screen.getByRole("link", { name: "Lancer le diagnostic" });
    expect(within(groupe).getAllByTestId("selecteur").length).toBeGreaterThan(
      0,
    );
    expect(groupe.contains(lien)).toBe(false);
    expect(
      groupe.compareDocumentPosition(lien) & Node.DOCUMENT_POSITION_PRECEDING,
    ).toBeTruthy();
    expect(lien.getAttribute("href")).toBe("/diagnostic-auto");
  });

  it("oriente sans promettre d'identifier la pièce", () => {
    const { container } = render(
      <MemoryRouter>
        <GammeDiagnosticCTA />
      </MemoryRouter>,
    );
    expect(
      screen.getByRole("heading", { level: 2, name: "Comprendre un symptôme" }),
    ).toBeTruthy();
    expect(container.textContent).not.toMatch(/identifie|pièces à remplacer/i);
    expect(container.textContent).toContain("avant l’achat");
  });
});

describe("Erreurs à éviter", () => {
  it("porte un titre de niveau 3 sous la section", () => {
    render(<GammeErrors />);
    expect(
      screen.getByRole("heading", { level: 3, name: "Erreurs à éviter" }),
    ).toBeTruthy();
    expect(route).toMatch(
      /<GammeErrors[^>]*editorial=\{editorialBlocks\.errorsSection\}/,
    );
    expect(route).not.toMatch(/<GammeErrors[^>]*h2Override/);
  });

  it("n'a pas d'exemple de puissance", () => {
    const { container } = render(<GammeErrors />);
    expect(container.textContent).not.toMatch(/\d+\s?ch\b/);
  });
});

describe("Conseils R1 sans motorisation précise", () => {
  it("écarte l'exemple entier et garde le reste du bloc", () => {
    const { referenceSection } = extractEditorialBlocks(
      '<h2>Référence compatible</h2><ul><li>Plusieurs montages selon la motorisation (1.5 dCi, 1.6 HDI, 1.2 PureTech…)</li><li>Comparer la référence</li></ul><p><a href="/aide">Guide</a></p>',
    );
    expect(referenceSection[0]).not.toMatch(/dCi|montages/);
    expect(referenceSection[0]).toContain("Comparer la référence");
    expect(referenceSection[0]).toContain('href="/aide"');
  });

  it.each([
    "Norme ISO 4548-12 et huile VW 502.00",
    "Le type dépend de la motorisation et de l'année",
    "Épaisseur de 1.5 mm",
    "Moteur essence ou diesel",
  ])("conserve « %s »", (texte) => {
    expect(
      extractEditorialBlocks(`<h2>Types de filtre</h2><p>${texte}</p>`)
        .chooseSection[0],
    ).toContain(texte);
  });
});
