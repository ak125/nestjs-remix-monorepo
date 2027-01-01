import { render, screen } from "@testing-library/react";
import { createMemoryRouter, RouterProvider } from "react-router";
import { describe, expect, it } from "vitest";
import BacklinksPage from "~/routes/admin.marketing.backlinks";

const show = (stats: object) => {
  const router = createMemoryRouter(
    [
      {
        path: "/",
        element: <BacklinksPage />,
        loader: () => ({
          backlinks: [],
          stats,
          total: 0,
          page: 1,
          totalPages: 0,
          error: null,
        }),
        HydrateFallback: () => null,
      },
    ],
    { initialEntries: ["/"] },
  );
  render(<RouterProvider router={router} />);
};
const stats = {
  total: 0,
  live: 0,
  lost: 0,
  broken: 0,
  pending: 0,
  uniqueDomains: 0,
};

describe("page Backlinks", () => {
  it("dit « Non mesuré » au lieu de zéro et signale la collecte absente", async () => {
    show({ ...stats, da30plus: null, dernierAjout: null });
    expect(await screen.findByText("Non mesuré")).toBeTruthy();
    expect(
      screen.getByText(/Collecte automatique non implémentée/).textContent,
    ).toContain("enregistré : aucun");
  });

  it("affiche la date du dernier lien et un vrai zéro", async () => {
    show({ ...stats, da30plus: 0, dernierAjout: "2027-01-04T10:00:00Z" });
    expect(await screen.findByText(/04\/01\/2027/)).toBeTruthy();
    expect(screen.queryByText("Non mesuré")).toBeNull();
  });
});
