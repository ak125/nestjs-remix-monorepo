import {
  cleanup,
  fireEvent,
  render,
  screen,
  within,
} from "@testing-library/react";
import { createRef } from "react";
import { MemoryRouter } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";
import GammeHero from "~/components/gamme/GammeHero";
import GammePurchaseHelp from "~/components/gamme/GammePurchaseHelp";

vi.mock("~/components/vehicle/VehicleSelector", () => ({
  default: () => <button>Choisir une marque</button>,
}));
afterEach(cleanup);

describe("Aide avant achat R1", () => {
  it.each([7, 82, 8])(
    "revient au véhicule et laisse le contact sans référence pour %i",
    (gammeId) => {
      const entry = createRef<() => void>();
      render(
        <MemoryRouter>
          <GammeHero
            vehicleEntry={entry}
            gammeName="Pièces"
            breadcrumbs={[]}
            kpis={{ motorisationsCount: 0, modelsCount: 0, equipCount: 0 }}
          />
          <GammePurchaseHelp
            gammeId={gammeId}
            onSelect={() => entry.current?.()}
          />
        </MemoryRouter>,
      );
      const help = within(
        screen.getByRole("complementary", { name: "Aide avant achat" }),
      );
      expect(help.getByRole("link").getAttribute("href")).toBe("/contact");
      expect(help.getByText(/même sans référence/)).toBeTruthy();
      expect(Boolean(help.queryByText(/joint est vendu/))).toBe(gammeId === 7);
      const target = screen.getByRole("group", {
        name: "Sélection du véhicule",
      });
      target.scrollIntoView = vi.fn();
      fireEvent.click(screen.getAllByRole("tab", { name: /Type Mine/i })[0]);
      expect(screen.queryByText("Choisir une marque")).toBeNull();
      fireEvent.click(
        help.getByRole("button", { name: "Sélectionner mon véhicule" }),
      );
      expect(document.activeElement).toBe(target);
      expect(target.scrollIntoView).toHaveBeenCalledOnce();
      expect(screen.getAllByText("Choisir une marque").length).toBeGreaterThan(
        0,
      );
    },
  );
});
