import {
  cleanup,
  fireEvent,
  render,
  screen,
  within,
} from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";
import GammeHero from "~/components/gamme/GammeHero";
import GammeQuickNav from "~/components/gamme/GammeQuickNav";
import { buildGammeJsonLd } from "~/utils/r1-builders";

vi.mock("~/components/vehicle/VehicleSelector", () => ({
  default: () => <button>Choisir une marque</button>,
}));
afterEach(cleanup);

describe("Aide du sélecteur R1", () => {
  it("garde une seule aide après les deux sélecteurs et un accès sans carte grise", () => {
    render(
      <MemoryRouter>
        <GammeHero
          gammeName="Filtre"
          breadcrumbs={[]}
          kpis={{ motorisationsCount: 0, modelsCount: 0, equipCount: 0 }}
        />
      </MemoryRouter>,
    );
    const group = screen.getByRole("group", { name: "Sélection du véhicule" });
    const summary = within(group).getByText("Je ne trouve pas mon véhicule");
    const help = summary.closest("details")!;
    expect(help.open).toBe(false);
    expect(group.lastElementChild).toBe(help);
    fireEvent.click(summary);
    expect(help.open).toBe(true);
    expect(help.textContent).toContain("même sans carte grise");
    expect(within(help).getByRole("link").getAttribute("href")).toBe(
      "/contact",
    );
    fireEvent.click(summary);
    expect(help.open).toBe(false);
  });
  it.each([true, false])(
    "aligne le raccourci et les questions déclarées, FAQ présente %s",
    (hasFaq) => {
      render(<GammeQuickNav hasFaq={hasFaq} offerLabel={null} />);
      expect(Boolean(screen.queryByText("FAQ"))).toBe(hasFaq);
      const item = {
        question: "Quelle pièce choisir ?",
        answer: "Comparer les références avec le descriptif de la pièce.",
      };
      const graph = buildGammeJsonLd({
        pgName: "Filtre",
        gammeId: 7,
        canonicalUrl:
          "https://www.automecanik.com/pieces/filtre-a-huile-7.html",
        visibleFaq: hasFaq ? [item] : [],
        fallbackFaq: [
          {
            question: "Mon véhicule est absent ?",
            answer: "Voir le sélecteur pour demander de l’aide.",
          },
        ],
      })["@graph"];
      const schema = graph.find((n) => n["@type"] === "FAQPage");
      expect(Boolean(schema)).toBe(hasFaq);
      if (hasFaq)
        expect(schema).toMatchObject({
          mainEntity: [
            { name: item.question, acceptedAnswer: { text: item.answer } },
          ],
        });
    },
  );
});
