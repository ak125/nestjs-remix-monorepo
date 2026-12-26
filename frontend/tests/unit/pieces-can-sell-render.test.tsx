import { render, screen, fireEvent, waitFor } from "@testing-library/react";
import { renderToString } from "react-dom/server";
import { describe, it, expect, vi } from "vitest";

import { PiecesGridView } from "~/components/pieces/PiecesGridView";
import { PiecesListView } from "~/components/pieces/PiecesListView";
import { type PieceData } from "~/types/pieces-route.types";

/**
 * #850 storefront can_sell gate — render proof of the OWNER's #1 requirement:
 * "aucune pièce à 0,00 € ne doit être achetable".
 *
 * Renders the real PiecesGridView and asserts:
 *  - price 0 (no sellable-dispo price) → "Indisponible", add-to-cart disabled.
 *  - price > 0 → price shown, add-to-cart enabled.
 * (Mocks the cart/analytics/sub-component deps, per the repo test convention.)
 */
const { addToCart, openCartSidebar, showError } = vi.hoisted(() => ({
  addToCart: vi.fn(),
  openCartSidebar: vi.fn(),
  showError: vi.fn(),
}));
vi.mock("~/hooks/useCart", () => ({
  useCart: () => ({ addToCart }),
}));
vi.mock("~/hooks/useCartSidebar", () => ({ openCartSidebar }));
vi.mock("~/utils/logger", () => ({
  logger: { log: vi.fn(), warn: vi.fn(), error: vi.fn() },
}));
vi.mock("~/utils/analytics", () => ({ trackAddToCart: vi.fn() }));
vi.mock("~/components/ui/BrandLogo", () => ({ BrandLogo: () => null }));
vi.mock("~/components/pieces/PieceDetailModal", () => ({
  PieceDetailModal: () => null,
}));
vi.mock("~/components/pieces/ProductGallery", () => ({
  ProductGallery: () => null,
}));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: showError } }));

const piece = (over: Partial<PieceData>): PieceData => ({
  id: 0,
  name: "Pièce",
  price: 0,
  priceFormatted: "0,00",
  brand: "NK",
  stock: "",
  reference: "REF",
  ...over,
});

describe("PiecesGridView — can_sell gate (#850)", () => {
  it("price 0 (no sellable price) → 'Indisponible' + add-to-cart disabled", () => {
    render(
      <PiecesGridView
        pieces={[piece({ id: 1, name: "Sans prix", price: 0 })]}
        typeId={1}
      />,
    );
    expect(screen.getByText("Indisponible")).toBeTruthy();
    const btn = screen.getByRole("button", { name: /indisponible/i });
    expect((btn as HTMLButtonElement).disabled).toBe(true);
  });

  it("price > 0 → buyable (Ajouter, enabled), no 'Indisponible'", () => {
    render(
      <PiecesGridView
        pieces={[
          piece({
            id: 2,
            name: "Vendable",
            price: 42.9,
            priceFormatted: "42,90",
          }),
        ]}
        typeId={1}
      />,
    );
    expect(screen.getByText("Ajouter")).toBeTruthy();
    const btn = screen.getByRole("button", { name: /Ajouter .* au panier/i });
    expect((btn as HTMLButtonElement).disabled).toBe(false);
    expect(screen.queryByText("Indisponible")).toBeNull();
  });
});

it("la carte ne capture pas Entrée et Espace sur le bouton d'ajout", () => {
  render(<PiecesGridView pieces={[piece({ id: 1, price: 10.56 })]} />);
  const button = screen.getByRole("button", { name: /Ajouter .* au panier/i });
  for (const key of ["Enter", " "])
    expect(fireEvent.keyDown(button, { key })).toBe(true);
  expect(
    fireEvent.keyDown(screen.getByRole("button", { name: /Voir .*10,56/ }), {
      key: "Enter",
    }),
  ).toBe(false);
});

it("la liste rend le refus visible et ne confirme que la réussite", async () => {
  addToCart.mockResolvedValueOnce(false).mockResolvedValueOnce(true);
  render(
    <PiecesListView
      pieces={[piece({ id: 6381981, price: 10.56 })]}
      typeId={19052}
    />,
  );
  const button = screen.getByRole("button", { name: /Ajouter .* au panier/i });
  fireEvent.click(button);
  await waitFor(() => expect(showError).toHaveBeenCalledTimes(1));
  expect(openCartSidebar).not.toHaveBeenCalled();
  fireEvent.click(button);
  await waitFor(() => expect(openCartSidebar).toHaveBeenCalledTimes(1));
  expect(addToCart).toHaveBeenCalledWith(6381981, 1, 19052, 1056);
});

it.each([PiecesGridView, PiecesListView])(
  "empêche un ajout inactif avant le démarrage de React (%#)",
  (View) => {
    const markup = renderToString(
      <View pieces={[piece({ id: 1, price: 10 })]} />,
    );
    const doc = new DOMParser().parseFromString(markup, "text/html");
    expect(
      doc
        .querySelector('button[aria-label="Ajouter Pièce au panier"]')
        ?.matches(":disabled"),
    ).toBe(true);
  },
);
