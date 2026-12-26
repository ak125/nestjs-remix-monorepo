import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { afterEach, describe, expect, it } from "vitest";
import EquipementiersSection from "~/components/pieces/EquipementiersSection";

afterEach(() => {
  cleanup();
});

/**
 * Régression — la section équipementiers des pages gamme (R1) fabriquait des
 * liens `/pieces-{marque}.html` (ex. /pieces-monroe.html). Aucune page ne
 * correspond à ce motif : le catch-all le classe « ancien lien équipementier »
 * (PR #133), et le payload backend ne porte aucune URL. Chaque page gamme
 * envoyait donc jusqu'à 6 liens internes vers des pages inexistantes
 * (constaté en PROD le 2026-10-10 sur /pieces/amortisseur-854.html).
 */
describe("EquipementiersSection — aucune URL inventée", () => {
  const renderSection = () =>
    render(
      <MemoryRouter>
        <EquipementiersSection
          equipementiers={{
            title: "Équipementiers",
            items: [
              {
                pm_id: 0,
                pm_name: "MONROE",
                pm_logo: "/logos/monroe.webp",
                title: "MONROE",
                image: "",
                description: "120 références disponibles",
              },
              {
                pm_id: 1,
                pm_name: "MANN-FILTER",
                pm_logo: "/logos/mann.webp",
                title: "MANN-FILTER",
                image: "",
                description: "80 références disponibles",
              },
            ],
          }}
        />
      </MemoryRouter>,
    );

  it("affiche toutes les marques même sans texte qualifié, sans lien ni paragraphe vide", () => {
    const items = Array.from({ length: 13 }, (_, i) => ({
      pm_id: i + 1,
      pm_name: `Marque ${i + 1}`,
      pm_logo: i ? "/logos/filter.webp" : "/logos/default.webp",
      title: `Marque ${i + 1}`,
      image: "",
      description: "",
    }));
    const { container } = render(
      <EquipementiersSection
        hideTitle
        equipementiers={{ title: "Marques", items }}
      />,
    );
    expect(screen.getAllByRole("heading").map((h) => h.textContent)).toEqual(
      items.map((item) => item.pm_name),
    );
    expect(container.querySelectorAll("a, p")).toHaveLength(0);
    expect(container.querySelectorAll("img")).toHaveLength(12);
    expect(container.querySelector('img[src$="/default.webp"]')).toBeNull();
  });

  it("réserve le détail aux marques documentées et garde toute la grille", () => {
    const items = Array.from({ length: 12 }, (_, i) => ({
      pm_id: i + 1,
      pm_name: `Marque ${i + 1}`,
      pm_logo: "/logos/filter.webp",
      title: `Marque ${i + 1}`,
      image: "",
      description: i === 10 ? "Exemple A" : i === 11 ? "Exemple B" : "   ",
    }));
    const { container } = render(
      <EquipementiersSection
        expertiseGamme="Filtre à huile"
        hideTitle
        equipementiers={{ title: "Marques", items }}
      />,
    );
    expect(screen.getAllByRole("button")).toHaveLength(2);
    expect(screen.getAllByRole("heading")).toHaveLength(12);
    expect(screen.queryByText("Exemple A")).toBeNull();
    expect(container.querySelectorAll("a")).toHaveLength(0);
    fireEvent.click(screen.getByRole("button", { name: /Marque 11/ }));
    expect(
      screen.getByRole("dialog", { name: "Marque 11" }).textContent,
    ).toContain("Exemple A");
    expect(screen.queryByText("Exemple B")).toBeNull();
    fireEvent.click(screen.getByRole("button", { name: "Fermer" }));
    expect(screen.queryByRole("dialog")).toBeNull();
    fireEvent.click(screen.getByRole("button", { name: /Marque 12/ }));
    expect(
      screen.getByRole("dialog", { name: "Marque 12" }).textContent,
    ).toContain("Exemple B");
    fireEvent.keyDown(document, { key: "Escape" });
    expect(screen.queryByRole("dialog")).toBeNull();
  });

  it("ne rend aucun lien", () => {
    const { container } = renderSection();

    expect(container.querySelectorAll("a")).toHaveLength(0);
  });

  it("garde les marques et leur description", () => {
    renderSection();

    expect(screen.getByText("MONROE")).toBeTruthy();
    expect(screen.getByText("120 références disponibles")).toBeTruthy();
    expect(screen.getByText("MANN-FILTER")).toBeTruthy();
  });

  // Dossier filtre à huile, ligne « libellés codés hors liste » : badge et
  // accroche servis sur chaque page gamme, sans source.
  it("n'affirme ni confiance ni garantie", () => {
    const { container } = renderSection();
    const text = container.textContent ?? "";

    expect(text).not.toContain("Marque de confiance");
    expect(text).not.toMatch(/garanti/i);
  });

  // Ancre de non-vacuité du smoke E2E `url-validation.spec.ts` : présente si
  // la section est rendue, absente sinon.
  it("porte data-section seulement quand elle est rendue", () => {
    const { container, unmount } = renderSection();

    expect(
      container.querySelectorAll('[data-section="equipementiers"]'),
    ).toHaveLength(1);
    unmount();

    const empty = render(
      <EquipementiersSection equipementiers={{ title: "Vide", items: [] }} />,
    );
    expect(
      empty.container.querySelector('[data-section="equipementiers"]'),
    ).toBeNull();
  });
});
