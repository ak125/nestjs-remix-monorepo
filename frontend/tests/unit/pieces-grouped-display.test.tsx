import { render, cleanup, fireEvent, screen } from "@testing-library/react";
import { renderToStaticMarkup } from "react-dom/server";
import { createMemoryRouter, RouterProvider } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";
import { PiecesGroupedDisplay } from "~/components/pieces/PiecesGroupedDisplay";
import { PiecesVehicleContent } from "~/components/pieces/PiecesVehicleContent";
import { type PiecesFilters, type SortBy } from "~/types/pieces-route.types";
import * as routeUtils from "~/utils/pieces-route.utils";

// Keep the real product cards; isolate cart and modal side effects.
vi.mock("~/hooks/useCart", () => ({
  useCart: () => ({ addToCart: vi.fn().mockResolvedValue(true) }),
}));
vi.mock("~/hooks/useCartSidebar", () => ({ openCartSidebar: vi.fn() }));
vi.mock("~/utils/analytics", () => ({ trackAddToCart: vi.fn() }));
vi.mock("~/components/pieces/PieceDetailModal", () => ({
  PieceDetailModal: () => null,
}));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));
// Blocs de la page R2 sans rapport avec le tri : seuls la barre d'outils, le
// panneau de filtres et les vues de pièces restent réels.
const vide = vi.hoisted(() => (name: string) => () => ({ [name]: () => null }));
vi.mock("~/components/pieces/PiecesHeader", vide("PiecesHeader"));
vi.mock("~/components/pieces/PiecesBuyingGuide", vide("PiecesBuyingGuide"));
vi.mock(
  "~/components/pieces/PiecesCatalogueFamille",
  vide("PiecesCatalogueFamille"),
);
vi.mock(
  "~/components/pieces/PiecesCompatibilityInfo",
  vide("PiecesCompatibilityInfo"),
);
vi.mock("~/components/pieces/PiecesCrossSelling", vide("PiecesCrossSelling"));
vi.mock("~/components/pieces/PiecesOemSection", vide("PiecesOemSection"));
vi.mock(
  "~/components/pieces/PiecesRecommendedSection",
  vide("PiecesRecommendedSection"),
);
vi.mock(
  "~/components/pieces/PiecesRelatedArticles",
  vide("PiecesRelatedArticles"),
);
vi.mock("~/components/pieces/PiecesSEOSection", vide("PiecesSEOSection"));
vi.mock("~/components/pieces/PiecesStatistics", vide("PiecesStatistics"));
vi.mock("~/components/pieces/PiecesVoirAussi", vide("PiecesVoirAussi"));
vi.mock("~/components/seo/FAQSection", vide("FAQSection"));
vi.mock("~/components/trust/FrictionReducer", vide("FrictionReducerGroup"));
vi.mock("~/components/ui/PublicBreadcrumb", vide("PublicBreadcrumb"));
vi.mock("~/utils/funnel-beacon", () => ({
  emitFunnel: vi.fn(),
  classifyReferrer: () => "direct",
  getFunnelSessionId: () => "test",
}));
vi.mock("~/hooks/useRootData", () => ({ useRootCart: () => null }));
vi.mock("~/hooks/useSeoLinkTracking", () => ({
  useSeoLinkTracking: () => ({ trackClick: vi.fn(), trackImpression: vi.fn() }),
}));

afterEach(() => {
  cleanup();
  vi.restoreAllMocks();
});
const filters: PiecesFilters = {
  brands: [],
  priceRange: "all",
  quality: "all",
  availability: "all",
  searchText: "",
};
const product = (id: number) => ({
  id,
  nom: "Alternateur",
  reference: `REF-${id}`,
  marque: "BOSCH",
  marque_id: 30,
  prix_unitaire: 50,
  prix_ttc: 50,
  image: "",
  dispo: true,
  quality: "OE",
  stock_status: "IN_STOCK",
  score: 90,
});
const props = {
  activeFilters: filters,
  viewMode: "grid" as const,
  vehicleModele: "146",
  vehicleMarque: "ALFA ROMEO",
  selectedPieces: [],
  onSelectPiece: vi.fn(),
  typeId: 7766,
};

describe("PiecesGroupedDisplay — nullable catalog labels", () => {
  it.each<[SortBy, number[]]>([
    ["price-desc", [2, 1, 3]],
    ["price-asc", [3, 1, 2]],
    ["name", [1, 3, 2]],
    ["brand", [2, 3, 1]],
  ])(
    "applies %s within each group without remapping products",
    (sortBy, ids) => {
      const mapper = vi.spyOn(routeUtils, "mapApiPieceToData");
      const groupedPieces = [
        {
          filtre_gamme: "Alternateur",
          pieces: [
            {
              ...product(1),
              nom: "Alternateur 2",
              marque: "Z",
              prix_ttc: 20,
              prix_unitaire: 20,
            },
            {
              ...product(2),
              nom: "Alternateur 10",
              marque: "A",
              prix_ttc: 60,
              prix_unitaire: 60,
            },
            {
              ...product(3),
              nom: "Alternateur 4",
              marque: "B",
              prix_ttc: 10,
              prix_unitaire: 10,
            },
          ],
        },
      ];
      const { container, rerender } = render(
        <PiecesGroupedDisplay
          {...props}
          groupedPieces={groupedPieces}
          sortBy="price-asc"
        />,
      );
      expect(mapper).toHaveBeenCalledTimes(3);
      rerender(
        <PiecesGroupedDisplay
          {...props}
          groupedPieces={groupedPieces}
          sortBy={sortBy}
        />,
      );
      expect(
        Array.from(container.querySelectorAll("code"), (e) => e.textContent),
      ).toEqual(ids.map((id) => `REF-${id}`));
      expect(mapper).toHaveBeenCalledTimes(3);
      rerender(
        <PiecesGroupedDisplay
          {...props}
          groupedPieces={groupedPieces}
          sortBy={sortBy}
          activeFilters={{ ...filters, brands: ["A"] }}
        />,
      );
      expect(
        Array.from(container.querySelectorAll("code"), (e) => e.textContent),
      ).toEqual(["REF-2"]);
      expect(mapper).toHaveBeenCalledTimes(3);
      expect(groupedPieces[0].pieces.map((p) => p.id)).toEqual([1, 2, 3]);
    },
  );
  it.each([1, 2])(
    "SSR: a group without a label keeps its %i products without a fabricated heading",
    (count) => {
      // Real RM shape observed for gamme=4 / vehicle=7766; loader converts side null to undefined.
      const html = renderToStaticMarkup(
        <PiecesGroupedDisplay
          {...props}
          groupedPieces={[
            {
              filtre_gamme: null,
              filtre_side: undefined,
              title_h2: null,
              pieces: Array.from({ length: count }, (_, i) => product(i + 1)),
            },
          ]}
        />,
      );
      const container = document.createElement("div");
      container.innerHTML = html;
      expect(container.querySelectorAll("h2, h3")).toHaveLength(0);
      expect(container.textContent).not.toMatch(/null|undefined/);
      expect(
        container.querySelectorAll('[role="button"][tabindex="0"]'),
      ).toHaveLength(count);
    },
  );

  it.each([
    {
      title_h2: null,
      filtre_gamme: "Alternateur",
      filtre_side: undefined,
      expected: "Alternateur",
    },
    {
      title_h2: "",
      filtre_gamme: "Disque de frein",
      filtre_side: "Avant",
      expected: "Disque de frein Avant",
    },
    {
      title_h2: "Courroie trapézoïdale à nervures",
      filtre_gamme: "Courroie",
      filtre_side: null,
      expected: "Courroie trapézoïdale à nervures",
    },
  ])("uses available catalog labels: $expected", ({ expected, ...group }) => {
    const { getByRole } = render(
      <PiecesGroupedDisplay
        {...props}
        groupedPieces={[{ ...group, pieces: [product(1)] }]}
      />,
    );
    expect(getByRole("heading", { level: 3 }).textContent).toBe(expected);
  });

  it("keeps the authoritative H2 and vehicle context for a populated group", () => {
    const { getByRole } = render(
      <PiecesGroupedDisplay
        {...props}
        groupedPieces={[
          {
            filtre_gamme: "Disque de frein",
            filtre_side: "Avant",
            title_h2: "Disque de frein - Avant",
            pieces: [product(1), product(2)],
          },
        ]}
      />,
    );
    expect(getByRole("heading", { level: 2 }).textContent).toBe(
      "Disque de frein - Avant 146(2 articles)",
    );
  });

  it("does not create an empty heading for whitespace-only metadata", () => {
    const { queryByRole, getAllByRole } = render(
      <PiecesGroupedDisplay
        {...props}
        groupedPieces={[
          {
            filtre_gamme: " ",
            filtre_side: " ",
            title_h2: " ",
            pieces: [product(1)],
          },
        ]}
      />,
    );
    expect(queryByRole("heading")).toBeNull();
    expect(getAllByRole("button", { name: /Voir Alternateur/ })).toHaveLength(
      1,
    );
  });

  it("preserves pagination and selection for groups without labels", () => {
    const onSelectPiece = vi.fn();
    const { getByRole, getAllByRole, queryByRole } = render(
      <PiecesGroupedDisplay
        {...props}
        onSelectPiece={onSelectPiece}
        groupedPieces={[
          {
            filtre_gamme: null,
            filtre_side: null,
            title_h2: null,
            pieces: Array.from({ length: 21 }, (_, i) => product(i + 1)),
          },
        ]}
      />,
    );
    expect(getAllByRole("button", { name: /Voir Alternateur/ })).toHaveLength(
      20,
    );
    fireEvent.click(
      getByRole("button", { name: "Charger 1 produits de plus" }),
    );
    expect(getAllByRole("button", { name: /Voir Alternateur/ })).toHaveLength(
      21,
    );
    expect(queryByRole("heading")).toBeNull();
    fireEvent.click(
      getAllByRole("button", { name: "Sélectionner Alternateur" })[0],
    );
    expect(onSelectPiece).toHaveBeenCalledWith(1);
  });
});

describe("page R2 — tri par prix croissant au premier affichage", () => {
  // Le nom suit l'ordre reçu et le prix l'ordre inverse : trier par nom
  // laisserait la pièce la moins chère après la première tranche de 20.
  const serie = (debut: number, nombre: number, side: string) =>
    Array.from({ length: nombre }, (_, i) => ({
      ...product(debut + i),
      nom: `Disque ${String(i + 1).padStart(2, "0")}`,
      marque: i % 2 ? "ATE" : "BREMBO",
      prix_unitaire: 100 - i + 0.38,
      prix_ttc: 100 - i + 0.38,
      filtre_side: side,
    }));
  const avant = serie(100, 22, "Avant");
  const arriere = serie(200, 3, "Arrière");
  const groupes = [
    { filtre_gamme: "Disque", filtre_side: "Avant", pieces: avant },
    { filtre_gamme: "Disque", filtre_side: "Arrière", pieces: arriere },
  ];
  const refs = (liste: { reference: string }[]) =>
    liste.map((p) => p.reference);
  const croissantAvant = refs([...avant].reverse());
  const croissantArriere = refs([...arriere].reverse());
  const connues = new Set(refs([...avant, ...arriere]));

  /** Références affichées, dans l'ordre du document (grille ou liste). */
  const affichees = () =>
    Array.from(document.querySelectorAll("main *"))
      .filter((e) => !e.children.length && connues.has(e.textContent ?? ""))
      .map((e) => e.textContent);
  const afficher = (grouped_pieces: unknown[]) => {
    const pieces = [...avant, ...arriere].map(routeUtils.mapApiPieceToData);
    const router = createMemoryRouter(
      [
        {
          id: "r2",
          path: "/",
          loader: () => null,
          Component: PiecesVehicleContent,
        },
      ],
      {
        hydrationData: {
          loaderData: {
            r2: {
              pieces,
              grouped_pieces,
              count: pieces.length,
              minPrice: 79.38,
              gamme: { id: 82, name: "Disque", alias: "disque-de-frein" },
              vehicle: {
                marque: "Alfa Romeo",
                modele: "146",
                type: "1.6",
                typeId: 7766,
              },
              seo: { h1: "Disque" },
              seoContent: {},
              performance: { loadTime: 1 },
              crossSellingGammes: [],
              voirAussiLinks: {},
            },
          },
        },
      },
    );
    render(<RouterProvider router={router} />);
  };
  const cliquer = (titre: string) =>
    fireEvent.click(screen.getAllByTitle(titre)[0]);

  it("garde l'ordre des positions et trie avant de découper, en grille et en liste", () => {
    afficher(groupes);
    const premier = [...croissantAvant.slice(0, 20), ...croissantArriere];
    expect(affichees()).toEqual(premier);
    cliquer("Liste");
    expect(affichees()).toEqual(premier);

    fireEvent.click(screen.getByRole("button", { name: /Charger 2 produits/ }));
    expect(affichees()).toEqual([...croissantAvant, ...croissantArriere]);
    cliquer("Grille");
    expect(affichees()).toEqual([...croissantAvant, ...croissantArriere]);

    fireEvent.click(screen.getByRole("button", { name: "Arrière" }));
    expect(affichees()).toEqual(croissantArriere);
    expect(avant.map((p) => p.id)[0]).toBe(100);
  });

  it.each([
    ["groupée", groupes],
    ["sans groupe", []],
  ])("vue %s : garde le tri choisi, puis revient au prix croissant", (_, g) => {
    afficher(g);
    const parMarque = ["REF-201", "REF-200", "REF-202"];
    cliquer("Trier par marque");
    cliquer("Liste");
    const arrieres = () =>
      affichees().filter((ref) => croissantArriere.includes(ref ?? ""));
    expect(arrieres()).toEqual(parMarque);

    fireEvent.click(screen.getByRole("button", { name: "50-150€" }));
    expect(arrieres()).toEqual(parMarque);
    fireEvent.click(screen.getAllByRole("button", { name: "Tous" }).pop()!);
    expect(arrieres()).toEqual(parMarque);

    fireEvent.click(
      screen.getByRole("button", { name: "Réinitialiser les filtres" }),
    );
    expect(arrieres()).toEqual(croissantArriere);
  });
});
