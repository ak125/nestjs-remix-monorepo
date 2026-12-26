import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { afterEach, expect, it, vi } from "vitest";

import GammeHero from "~/components/gamme/GammeHero";

vi.mock("~/components/vehicle/VehicleSelector", () => ({
  default: () => <button>Choisir mon véhicule</button>,
}));
afterEach(cleanup);

it("retire le picture en échec et réessaie pour la gamme suivante", () => {
  const hero = (file: string) => (
    <MemoryRouter>
      <GammeHero
        gammeName="Filtre"
        r1HeroPath={file}
        breadcrumbs={[]}
        kpis={{ motorisationsCount: 0, modelsCount: 0, equipCount: 0 }}
      />
    </MemoryRouter>
  );
  const { container, rerender } = render(hero("a.webp"));
  expect(container.querySelector("picture source")).not.toBeNull();
  fireEvent.error(screen.getByAltText("Filtre"));
  expect(container.querySelector("picture")).toBeNull();
  expect(screen.getAllByText("Choisir mon véhicule").length).toBeGreaterThan(0);
  rerender(hero("b.webp"));
  expect(screen.getByAltText("Filtre").getAttribute("src")).toContain("b.webp");
});
