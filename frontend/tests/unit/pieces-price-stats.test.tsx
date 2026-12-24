import {
  act,
  render,
  renderHook,
  screen,
  within,
} from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";

import { PiecesComparisonView } from "~/components/pieces/PiecesComparisonView";
import { PiecesStatistics } from "~/components/pieces/PiecesStatistics";
import { usePiecesFilters } from "~/hooks/use-pieces-filters";
import { type PieceData } from "~/types/pieces-route.types";
import {
  getPriceRange,
  sortPiecesInPlace,
} from "~/utils/pieces-filters.utils";
import { calculatePriceStats } from "~/utils/pieces-route.utils";

/**
 * Page pièces par véhicule (R2) : une pièce sans prix reste affichée, mais ne
 * compte ni dans le minimum, ni dans la moyenne, ni dans « moins de 50 € ».
 */
const piece = (id: number, price: number, stockStatus?: string): PieceData =>
  ({
    id,
    name: `Butée ${id}`,
    price,
    priceFormatted: price.toFixed(2).replace(".", ","),
    brand: `Marque ${id}`,
    stock: "",
    reference: `REF${id}`,
    quality: "",
    stars: 3,
    stockStatus,
  }) as PieceData;

// Prix relevés sur butee-d-embrayage-48 / audi a4-iii 2.7 TDI (dont une à 0).
const MELANGE = [piece(1, 0), piece(2, 65.5), piece(3, 39.05), piece(4, 0)];
const ids = (l: PieceData[]) => l.map((p) => p.id);
/** Texte à plat, espaces insécables compris. */
const texte = (c: HTMLElement) => (c.textContent ?? "").replace(/\s+/g, " ");

describe("calculatePriceStats", () => {
  it("ignore les pièces sans prix et garde les centimes", () => {
    const s = calculatePriceStats(MELANGE);
    expect(s.pricedCount).toBe(2);
    expect(s.minPrice).toBe(39.05);
    expect(s.maxPrice).toBe(65.5);
    expect(s.avgPrice).toBeCloseTo(52.275, 5);
  });

  it("ignore une pièce indisponible même si un prix subsiste", () => {
    expect(
      calculatePriceStats([piece(1, 5, "OUT_OF_STOCK"), piece(2, 9.04)])
        .minPrice,
    ).toBe(9.04);
  });

  it("ne donne aucun prix, jamais 0, quand aucune pièce n'en a", () => {
    expect(calculatePriceStats([piece(1, 0)])).toEqual({
      pricedCount: 0,
      minPrice: null,
      maxPrice: null,
      avgPrice: null,
    });
  });
});

describe("tri et tranches de prix", () => {
  it("place les pièces sans prix en fin de liste dans les deux sens", () => {
    expect(ids(sortPiecesInPlace([...MELANGE], "price-asc"))).toEqual([
      3, 2, 1, 4,
    ]);
    expect(ids(sortPiecesInPlace([...MELANGE], "price-desc"))).toEqual([
      2, 3, 1, 4,
    ]);
  });

  it("ne range une pièce sans prix dans aucune tranche", () => {
    expect(getPriceRange(piece(1, 0))).toBeNull();
    expect(getPriceRange(piece(1, 49.99))).toBe("low");
    expect(getPriceRange(piece(1, 50))).toBe("medium");
    expect(getPriceRange(piece(1, 150))).toBe("high");
  });

  it("sort les pièces sans prix du filtre « moins de 50 € », pas de la page", () => {
    const { result } = renderHook(() => usePiecesFilters(MELANGE));
    expect(result.current.filteredProducts).toHaveLength(4);
    expect(result.current.dynamicFilterCounts.priceCounts).toEqual({
      low: 1,
      medium: 1,
      high: 0,
    });
    act(() =>
      result.current.setActiveFilters({
        ...result.current.activeFilters,
        priceRange: "low",
      }),
    );
    expect(ids(result.current.filteredProducts)).toEqual([3]);
  });
});

describe("PiecesStatistics", () => {
  it("affiche le minimum et la moyenne des seules pièces avec prix", () => {
    const { container } = render(
      <PiecesStatistics
        pieces={MELANGE}
        vehicleName="Audi A4 III"
        gammeName="Butée d'embrayage"
      />,
    );
    const t = texte(container);
    expect(t).toContain("Prix minimum39,05 €");
    expect(t).toContain("Prix moyen52,28 €");
    expect(t).not.toMatch(/(^|\D)0[.,]00/);
  });

  it("retire l'analyse des prix quand aucune pièce n'a de prix", () => {
    const { container } = render(
      <PiecesStatistics
        pieces={[piece(1, 0), piece(2, 0)]}
        vehicleName="Audi A8"
        gammeName="Récepteur d'embrayage"
      />,
    );
    expect(texte(container)).not.toContain("Prix minimum");
    expect(texte(container)).not.toMatch(/0[.,]00/);
  });
});

describe("PiecesComparisonView", () => {
  it("ne donne pas le meilleur prix à une pièce sans prix", () => {
    const { container } = render(
      <PiecesComparisonView
        pieces={MELANGE}
        selectedPieces={[1, 2, 3]}
        onRemovePiece={vi.fn()}
      />,
    );
    const lignePrix = screen.getByText("Prix").closest("tr") as HTMLElement;
    expect(within(lignePrix).getAllByText("Indisponible")).toHaveLength(1);
    expect(screen.getAllByText(/Meilleur prix/)).toHaveLength(1);
    const t = texte(container);
    expect(t).toContain("Prix minimum: 39,05 €");
    expect(t).toContain("Différence: 26,45 €");
    expect(t).not.toMatch(/(^|\D)0[.,]00/);
  });
});
