/**
 * JSX text does not interpret JavaScript escape codes: typed between two tags,
 * the code itself reaches the screen. The commercial menu showed three of them.
 */
import { cleanup, render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { afterEach, describe, expect, it } from "vitest";
import { CommercialSidebar } from "~/components/CommercialSidebar";

afterEach(cleanup);

const renderMenu = () =>
  render(
    <MemoryRouter initialEntries={["/commercial"]}>
      <CommercialSidebar
        stats={{
          totalUsers: 1,
          totalOrders: 20,
          totalRevenue: 42000,
          activeUsers: 1,
          pendingOrders: 3,
          completedOrders: 12,
          totalSuppliers: 0,
        }}
      />
    </MemoryRouter>,
  ).container;

describe("CommercialSidebar labels", () => {
  it("shows no raw escape code", () => {
    expect(renderMenu().innerHTML).not.toContain("\\u");
  });

  it("shows the accents and the euro sign", () => {
    const { textContent } = renderMenu();
    expect(textContent).toContain("Terminées");
    expect(textContent).toContain("42k€");
    expect(textContent).toContain("Expédition");
    expect(textContent).toContain("Véhicules");
    expect(textContent).toContain("Recherche compatibilité");
    expect(screen.getByRole("button", { name: "Déconnexion" })).toBeTruthy();
  });

  it("names the claims page for what it lists", () => {
    renderMenu();
    expect(
      screen.getByRole("link", { name: /Réclamations/ }).getAttribute("href"),
    ).toBe("/commercial/returns");
    expect(screen.queryByRole("link", { name: /Retours/ })).toBeNull();
  });
});
