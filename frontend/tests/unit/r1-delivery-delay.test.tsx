import { cleanup, render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { afterEach, describe, expect, it } from "vitest";

import CatalogueSection from "~/components/pieces/CatalogueSection";
import { sanitizeForR1Router, stripDeliveryDelay } from "~/utils/r1-copy-gate";

afterEach(cleanup);

/**
 * Décision du 12 déc. 2026 (mandat DS, complément 18) : « Livraison 24-48h » n'est plus
 * affiché sur R1 tant que le délai réel n'est pas prouvé. Les descriptions des cartes
 * viennent de la base : la mention est retirée au rendu, le reste du texte est inchangé.
 */
const TEXTE =
  "Filtre à air : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles.";

describe("délai de livraison sur R1", () => {
  it.each([
    [`${TEXTE} Livraison 24-48h.`, TEXTE],
    [`${TEXTE} Livraison 24–48 h`, TEXTE],
    [TEXTE, TEXTE],
    // Autre sens : rien n'est retiré.
    ["Livraison gratuite dès 150 €.", "Livraison gratuite dès 150 €."],
  ])("« %s » → « %s »", (entree, attendu) => {
    expect(stripDeliveryDelay(entree)).toBe(attendu);
    expect(sanitizeForR1Router(entree)).toBe(attendu);
  });

  it("un texte réduit à la mention ne laisse pas de description vide", () => {
    expect(sanitizeForR1Router("Livraison 24-48h.")).toBeNull();
  });

  const rendre = (variant?: "R1") =>
    render(
      <MemoryRouter>
        <CatalogueSection
          variant={variant}
          catalogueMameFamille={{
            title: "Filtration",
            items: [
              {
                name: "Filtre à air",
                link: "/pieces/filtre-a-air-8.html",
                image: "/i.webp",
                description: `${TEXTE} Livraison 24-48h.`,
                meta_description: `${TEXTE} Livraison 24-48h.`,
              },
            ],
          }}
        />
      </MemoryRouter>,
    );

  it("R1 : ni la carte ni l'infobulle du lien ne portent le délai, le lien reste", () => {
    const { container } = rendre("R1");
    expect(container.innerHTML).not.toMatch(/24\s*[-–]\s*48/);
    expect(screen.getByText(TEXTE)).toBeTruthy();
    expect(screen.getByRole("link").getAttribute("href")).toBe(
      "/pieces/filtre-a-air-8.html",
    );
  });

  it("autres pages : texte inchangé", () => {
    const { container } = rendre();
    expect(container.innerHTML).toMatch(/Livraison 24-48h/);
  });
});
