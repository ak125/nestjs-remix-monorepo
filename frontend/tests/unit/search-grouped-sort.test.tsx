import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { createMemoryRouter, RouterProvider } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import SearchPage from "~/routes/search";
import {
  groupSearchResultsByGamme,
  mapSearchResultsToPieces,
  type SearchResultItem,
} from "~/utils/search-mappers";

/**
 * Recherche groupée par gamme : vraie route, vrai hook, vrai comparateur et
 * vrais mappers. Le réseau, le panier, la fiche pièce, le logo et la barre de
 * recherche sont simulés.
 * Les prix sont des données de test, pas des tarifs.
 */
vi.mock("~/hooks/useCart", () => ({
  useCart: () => ({ addToCart: vi.fn().mockResolvedValue(true) }),
}));
vi.mock("~/hooks/useCartSidebar", () => ({ openCartSidebar: vi.fn() }));
vi.mock("~/components/pieces/PieceDetailModal", () => ({
  PieceDetailModal: () => null,
}));
// L'image du logo ne se charge pas dans jsdom ; elle nomme le bouton de marque.
vi.mock("~/components/ui/BrandLogo", () => ({
  BrandLogo: ({ brandName }: { brandName: string }) => (
    <span>Logo {brandName}</span>
  ),
}));
vi.mock("~/components/search/SearchBar", () => ({ SearchBar: () => null }));

beforeEach(() => {
  vi.stubGlobal(
    "IntersectionObserver",
    class {
      observe() {}
      disconnect() {}
    },
  );
});
afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

const OEM = "7701208265";
const item = (
  id: number,
  category: string,
  reference: string,
  price: number,
  brand: string,
  reste: Partial<SearchResultItem> = {},
): SearchResultItem => ({
  id,
  category,
  reference,
  price,
  brand,
  name: `${category} ${reference}`,
  quality: "AFTERMARKET",
  stars: 3,
  ...reste,
});
const exact = { oemRef: "7701 208 265", _prsKind: 2 };

// Disque : gamme prioritaire, plus chère ; référence OEM la plus chère devant.
const DISQUES = [
  item(1, "Disque", "D1", 150, "BREMBO", {
    ...exact,
    quality: "OES",
    stars: 5,
    side: "Avant",
  }),
  item(2, "Disque", "D2", 149.99, "ATE", { ...exact, side: "Arrière" }),
  item(3, "Disque", "D3", 54.38, "TEXTAR", { stars: 5, side: "Avant" }),
  item(4, "Disque", "D4", 54.38, "BREMBO", { side: "Arrière" }),
  item(5, "Disque", "D0", 0, "ATE", { side: "Avant" }),
];
const PLAQUETTES = [
  item(11, "Plaquette", "P1", 50, "TEXTAR", {
    ...exact,
    stars: 5,
    side: "Avant",
  }),
  item(12, "Plaquette", "P2", 10.56, "BOSCH", { ...exact, side: "Avant" }),
  item(13, "Plaquette", "P3", 49.99, "ATE", { side: "Arrière" }),
  item(14, "Plaquette", "P4", 0, "BREMBO", { side: "Arrière" }),
];
const CROISSANT = {
  Disque: ["D3", "D4", "D2", "D1", "D0"],
  Plaquette: ["P2", "P3", "P1", "P4"],
};

/** Gèle les données du loader : les trier sur place lèverait une erreur. */
function geler<T>(valeur: T): T {
  if (valeur && typeof valeur === "object" && !Object.isFrozen(valeur)) {
    Object.freeze(valeur);
    Object.values(valeur).forEach(geler);
  }
  return valeur;
}
const reponse = (items: SearchResultItem[], query: string, hasMore = false) =>
  geler({
    results: { items, total: items.length, page: 1, limit: 48, hasMore },
    pieces: mapSearchResultsToPieces(items),
    groupedPieces: groupSearchResultsByGamme(items, query),
    query,
    filters: {},
    hasError: false,
    performance: { loadTime: 1, totalItems: items.length },
  });

function afficher(
  items: SearchResultItem[],
  { query = OEM, page2 }: { query?: string; page2?: SearchResultItem[] } = {},
) {
  const premiere = reponse(items, query, Boolean(page2));
  const router = createMemoryRouter(
    [
      {
        id: "search",
        path: "/search",
        Component: SearchPage,
        loader: () => reponse(page2 ?? [], query),
      },
    ],
    {
      initialEntries: [`/search?q=${query}`],
      hydrationData: { loaderData: { search: premiere } },
    },
  );
  render(<RouterProvider router={router} />);
  return premiere;
}

/** Références des cartes (grille ou liste), dans l'ordre du document. */
const refs = (racine: ParentNode = document) =>
  Array.from(racine.querySelectorAll("code, .font-mono"), (e) =>
    e.textContent?.trim(),
  ).filter((texte) => /^[DPK]\d$/.test(texte ?? ""));
/** Gammes affichées, dans l'ordre, avec leurs références et leur compteur. */
const groupes = () =>
  Array.from(document.querySelectorAll("main .space-y-4 > div h2"), (h2) => {
    const bloc = h2.closest(".space-y-4") as HTMLElement;
    const affichees = refs(bloc);
    expect(bloc.textContent).toContain(
      `${affichees.length} pièce${affichees.length > 1 ? "s" : ""} disponible`,
    );
    return [h2.textContent, affichees];
  });
const triActif = () =>
  [
    "Trier par nom (A→Z)",
    "Prix croissant",
    "Prix décroissant",
    "Trier par marque",
  ].filter((titre) => screen.getByTitle(titre).className.includes("shadow-md"));
const cliquer = (titre: string) => fireEvent.click(screen.getByTitle(titre));
const bouton = (nom: string | RegExp) =>
  fireEvent.click(screen.getByRole("button", { name: nom }));

describe("recherche multigamme — tri dans chaque gamme", () => {
  it("affiche d'abord le prix croissant, la gamme prioritaire restant devant", () => {
    const source = afficher([...PLAQUETTES, ...DISQUES]);
    expect(triActif()).toEqual(["Prix croissant"]);
    expect(groupes()).toEqual(Object.entries(CROISSANT));
    expect(
      screen.getByRole("button", { name: /Disque D3 TEXTAR — 54,38 € TTC/ }),
    ).toBeTruthy();
    cliquer("Vue liste");
    expect(groupes()).toEqual(Object.entries(CROISSANT));
    expect(source.groupedPieces[0].items.map((p) => p.reference)).toEqual([
      "D1",
      "D2",
      "D3",
      "D4",
      "D0",
    ]);
  });

  it("applique chaque tri seul, puis revient au prix croissant après reset", () => {
    afficher([...DISQUES, ...PLAQUETTES]);
    const attendus = {
      "Prix décroissant": [
        ["D1", "D2", "D3", "D4", "D0"],
        ["P1", "P3", "P2", "P4"],
      ],
      "Trier par nom (A→Z)": [
        ["D0", "D1", "D2", "D3", "D4"],
        ["P1", "P2", "P3", "P4"],
      ],
      "Trier par marque": [
        ["D2", "D0", "D1", "D4", "D3"],
        ["P3", "P2", "P4", "P1"],
      ],
    };
    for (const [titre, [disques, plaquettes]] of Object.entries(attendus)) {
      cliquer(titre);
      expect(triActif()).toEqual([titre]);
      expect(groupes()).toEqual([
        ["Disque", disques],
        ["Plaquette", plaquettes],
      ]);
    }
    // Le choix « marque » survit au changement de vue et au retrait d'un filtre.
    cliquer("Vue liste");
    bouton("50-150€");
    expect(groupes()).toEqual([
      ["Disque", ["D2", "D4", "D3"]],
      ["Plaquette", ["P1"]],
    ]);
    fireEvent.click(screen.getAllByRole("button", { name: "Tous" }).pop()!);
    expect(triActif()).toEqual(["Trier par marque"]);
    expect(groupes()[0]).toEqual(["Disque", attendus["Trier par marque"][0]]);

    bouton("Réinitialiser les filtres");
    expect(triActif()).toEqual(["Prix croissant"]);
    expect(groupes()).toEqual(Object.entries(CROISSANT));
  });

  it("range 0, 49,99, 50, 149,99 et 150 € dans la bonne tranche", () => {
    afficher([...DISQUES, ...PLAQUETTES]);
    bouton("50-150€");
    expect(groupes()).toEqual([
      ["Disque", ["D3", "D4", "D2"]],
      ["Plaquette", ["P1"]],
    ]);
    // Une seule gamme restante : ni en-tête de groupe, ni pièce exclue.
    bouton("<50€");
    expect(groupes()).toEqual([]);
    expect(refs()).toEqual(["P2", "P3"]);
    bouton(">150€");
    expect(refs()).toEqual(["D1"]);
    // Aucune gamme : le tri choisi et les pièces reviennent après reset.
    bouton("9+");
    expect(refs()).toEqual([]);
    bouton("Réinitialiser les filtres");
    expect(groupes()).toEqual(Object.entries(CROISSANT));
  });

  it("croise marque, qualité, note et position dans les groupes", () => {
    afficher([...DISQUES, ...PLAQUETTES]);
    bouton("Avant");
    expect(groupes()).toEqual([
      ["Disque", ["D3", "D1", "D0"]],
      ["Plaquette", ["P2", "P1"]],
    ]);
    bouton("8+");
    expect(groupes()).toEqual([
      ["Disque", ["D3", "D1"]],
      ["Plaquette", ["P1"]],
    ]);
    bouton(/^Logo TEXTAR/);
    expect(groupes()).toEqual([
      ["Disque", ["D3"]],
      ["Plaquette", ["P1"]],
    ]);
    bouton(/Qualité standard/);
    expect(groupes()).toHaveLength(2);
  });
});

describe("recherche multigamme — page suivante", () => {
  const suite = [
    item(12, "Plaquette", "P2", 10.56, "BOSCH", { side: "Avant" }),
    item(15, "Plaquette", "P9", 5, "VALEO"),
    item(21, "Kit", "K2", 30, "BOSCH"),
    item(22, "Kit", "K1", 20, "VALEO"),
  ];
  const charger = async () => {
    bouton("Charger plus de résultats");
    await waitFor(() => expect(refs()).toContain("P9"));
  };

  it("place la nouvelle pièce à son prix, sans doublon ni gamme retirée", async () => {
    const source = afficher([...DISQUES, ...PLAQUETTES], { page2: suite });
    await charger();
    expect(groupes()).toEqual([
      ["Disque", CROISSANT.Disque],
      ["Plaquette", ["P9", "P2", "P3", "P1", "P4"]],
      // Hors des gammes à référence exacte, mais déjà affichée aujourd'hui.
      ["Kit", ["K1", "K2"]],
    ]);
    expect(source.groupedPieces.map((g) => g.items.length)).toEqual([5, 4]);
  });

  it("garde le tri choisi avant le chargement", async () => {
    afficher([...DISQUES, ...PLAQUETTES], { page2: suite });
    cliquer("Prix décroissant");
    await charger();
    expect(triActif()).toEqual(["Prix décroissant"]);
    expect(groupes()[1]).toEqual(["Plaquette", ["P1", "P3", "P2", "P9", "P4"]]);
  });

  it("laisse devant la gamme de la référence exacte, même moins fournie", async () => {
    afficher(DISQUES.slice(0, 2), {
      query: "D1",
      page2: PLAQUETTES.concat(suite.slice(1)),
    });
    // Une seule gamme : la vue simple est triée une fois, par le hook.
    expect(refs()).toEqual(["D2", "D1"]);
    await charger();
    expect(groupes().map(([nom]) => nom)).toEqual([
      "Disque",
      "Plaquette",
      "Kit",
    ]);
    expect(groupes()[0]).toEqual(["Disque", ["D2", "D1"]]);
  });
});

describe("barre de tri — icônes des boutons inactifs", () => {
  const TITRES = [
    "Vue grille",
    "Vue liste",
    "Comparer",
    "Trier par nom (A→Z)",
    "Prix croissant",
    "Prix décroissant",
    "Trier par marque",
  ];
  const sontLisibles = (actifs: string[]) => {
    for (const titre of TITRES) {
      const actif = actifs.includes(titre);
      // Chaque recherche par rôle parcourt aussi les boutons des cartes produit.
      const bouton = screen.getByRole("button", { name: titre });
      expect([titre, bouton.classList.contains("text-white")]).toEqual([
        titre,
        actif,
      ]);
      expect([titre, bouton.classList.contains("text-gray-700")]).toEqual([
        titre,
        !actif,
      ]);
    }
  };

  it("grise l'icône inactive et garde l'icône active en blanc", () => {
    afficher([...DISQUES, ...PLAQUETTES]);
    sontLisibles(["Vue grille", "Prix croissant"]);
    cliquer("Vue liste");
    cliquer("Prix décroissant");
    sontLisibles(["Vue liste", "Prix décroissant"]);
    cliquer("Comparer");
    cliquer("Trier par nom (A→Z)");
    sontLisibles(["Comparer", "Trier par nom (A→Z)"]);
  });
});
