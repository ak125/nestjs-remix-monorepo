import { designTokens } from "@fafa/design-tokens";
import { render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { expect, it, vi } from "vitest";

import BottomNav, { DOCKED_ACTION_CLASS } from "~/components/layout/BottomNav";

vi.mock("~/hooks/useRootData", () => ({
  useRootCart: () => ({ summary: { total_items: 12 } }),
}));

vi.stubGlobal(
  "ResizeObserver",
  class {
    observe() {}
    disconnect() {}
  },
);

it("réserve toujours la place de « Haut » et « Contact », sans texte sous 12 px", () => {
  render(
    <MemoryRouter>
      <BottomNav />
    </MemoryRouter>,
  );
  const nav = screen.getByLabelText("Navigation mobile");
  // 88 px = deux places de 44 px, quel que soit le défilement.
  expect(nav.classList.contains("pr-22")).toBe(true);
  expect(DOCKED_ACTION_CLASS.split(" ")).toContain("w-11");
  expect(DOCKED_ACTION_CLASS.split(" ")).toContain("text-xs");
  // P45 : 12 px au moins, compteur du panier compris.
  expect(nav.textContent).toContain("12");
  expect(nav.outerHTML).not.toMatch(/text-\[\d+px\]/);
});

const luminance = (hex: string) => {
  const [r, g, b] = [1, 3, 5].map((i) => {
    const v = parseInt(hex.slice(i, i + 2), 16) / 255;
    return v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4;
  });
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
};

it("libellés lisibles sur la barre blanche, onglet actif distinct (P45)", () => {
  render(
    <MemoryRouter initialEntries={["/pieces/filtre-a-huile-7.html"]}>
      <BottomNav />
    </MemoryRouter>,
  );
  const actif = screen.getByRole("link", { name: "Catalogue" });
  const inactif = screen.getByRole("link", { name: "Compte" });
  expect(actif.getAttribute("aria-current")).toBe("page");
  expect(actif.classList.contains("text-cta-700")).toBe(true);
  // Orange foncé des jetons sur blanc : 4,5:1 au moins.
  expect(
    1.05 / (luminance(designTokens.colors.cta["700"]) + 0.05),
  ).toBeGreaterThan(4.5);
  expect(inactif.classList.contains("text-slate-600")).toBe(true);
});
