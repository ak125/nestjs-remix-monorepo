import { cleanup, render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { afterEach, describe, expect, it } from "vitest";

import { FAQ_DATA } from "~/components/home/constants";
import Footer from "~/components/home/Footer";
import CatalogueSection from "~/components/pieces/CatalogueSection";
import { buildHeroProps } from "~/utils/r1-builders";
import { sanitizeForR1Router, toShippingDelay } from "~/utils/r1-copy-gate";
import { SHIPPING_DELAY } from "~/utils/shipping-delay";

afterEach(cleanup);

/**
 * Décision du 12 déc. 2026 (mandat DS, complément 20) : les pièces sont expédiées, pas
 * livrées, sous 24-48h. Le libellé exact est « Expédié sous 24-48h ». Les descriptions
 * des cartes viennent de la base : la mention est remplacée au rendu, le reste est inchangé.
 */
const DELAI = "Expédié sous 24-48h";
const TEXTE =
  "Filtre à air : sélectionnez votre véhicule pour voir uniquement les références 100% compatibles.";
const LIVRAISON = /livraison[^.·]*24/i;

describe("délai d'expédition", () => {
  it("libellé exact, commun au site", () => {
    expect(SHIPPING_DELAY).toBe(DELAI);
  });

  it.each([
    [`${TEXTE} Livraison 24-48h.`, `${TEXTE} ${DELAI}.`],
    [`${TEXTE} Livraison 24–48 h`, `${TEXTE} ${DELAI}`],
    ["Livraison en 24/48h.", `${DELAI}.`],
    ["Livraison rapide 24h/48h", DELAI],
    ["En stock, livraison 24-48h.", "En stock, expédié sous 24-48h."],
    [
      "Expédié avant 15h, avec livraison sous 24 à 48h en France.",
      "Expédié avant 15h, expédié sous 24-48h en France.",
    ],
    // Déjà juste, ou autre sens : rien ne change.
    [`${TEXTE} ${DELAI}.`, `${TEXTE} ${DELAI}.`],
    [TEXTE, TEXTE],
    ["Livraison gratuite dès 150 €.", "Livraison gratuite dès 150 €."],
  ])("R1 : « %s » → « %s »", (entree, attendu) => {
    expect(toShippingDelay(entree)).toBe(attendu);
    expect(sanitizeForR1Router(entree)).toBe(attendu);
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

  it("R1 : la carte et l'infobulle du lien portent le délai d'expédition", () => {
    const { container } = rendre("R1");
    expect(container.innerHTML).not.toMatch(LIVRAISON);
    expect(screen.getByText(`${TEXTE} ${DELAI}.`)).toBeTruthy();
    const lien = screen.getByRole("link");
    expect(lien.getAttribute("title")).toContain(DELAI);
    expect(lien.getAttribute("href")).toBe("/pieces/filtre-a-air-8.html");
  });

  it("autres pages : texte de la base inchangé", () => {
    const { container } = rendre();
    expect(container.innerHTML).toMatch(/Livraison 24-48h/);
  });

  it("badges par défaut du haut de page R1", () => {
    expect(buildHeroProps({}).badges).toContain(DELAI);
  });

  it("pied de page : libellé en mobile et en bureau, plus de délai de livraison", () => {
    const { container } = render(
      <MemoryRouter>
        <Footer />
      </MemoryRouter>,
    );
    expect(
      container.textContent?.split(`Paiement sécurisé · ${DELAI}`),
    ).toHaveLength(3);
    expect(container.textContent).not.toMatch(LIVRAISON);
  });

  it("FAQ de secours de l'accueil : délai d'expédition seulement", () => {
    const texte = FAQ_DATA.map((f) => f.a).join(" ");
    expect(texte).toContain(DELAI);
    expect(texte).not.toMatch(LIVRAISON);
  });
});
