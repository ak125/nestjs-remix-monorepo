import { cleanup, render } from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { afterEach, expect, it } from "vitest";
import GammeGuideCTA from "~/components/gamme/GammeGuideCTA";
import CatalogueSection from "~/components/pieces/CatalogueSection";

afterEach(cleanup);

const view = (intro?: string | null) =>
  render(
    <MemoryRouter>
      <CatalogueSection
        intro={intro}
        catalogueMameFamille={{
          title: "Filtration",
          items: [
            {
              name: "Filtre à huile",
              link: "/pieces/filtre-a-huile-7.html",
              image: "/piece.jpg",
              description: "",
              meta_description: "",
            },
          ],
        }}
      />
    </MemoryRouter>,
  ).container;

it.each([undefined, null, "", "  ", '{"a":1}', ' ["a"]'])(
  "ne dessine aucune bande sans texte lisible (%j)",
  (intro) => {
    const container = view(intro);
    expect(container.querySelector(".bg-gradient-to-r")).toBeNull();
    expect(container.querySelectorAll("a")).toHaveLength(1);
  },
);

it("garde la bande et son texte quand il existe", () => {
  const band = view("Complétez votre entretien.").querySelector(
    ".bg-gradient-to-r",
  );
  expect(band?.textContent).toBe("Complétez votre entretien.");
});

it("laisse voir le fond de la section derrière le lien vers les conseils", () => {
  const { container } = render(
    <MemoryRouter>
      <GammeGuideCTA gammeName="Filtre à air" href="/conseils" />
    </MemoryRouter>,
  );
  expect(container.querySelector(".bg-white")).toBeNull();
});
