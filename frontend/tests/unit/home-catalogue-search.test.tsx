import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import CatalogueSection from "~/components/home/CatalogueSection";
import {
  mapFamiliesFromSplit,
  mapFamiliesToCatalog,
} from "~/utils/homepage-rpc.mapper";

// Mandat IA : le champ du catalogue de l'accueil trouve la même gamme avant et
// après ouverture de sa famille, quels que soient la casse, les accents, les
// espaces et l'apostrophe. Même chaîne que la route : réponse de
// getHomepageFamilies → mapFamiliesFromSplit → mapFamiliesToCatalog.
const gamme = (pg_id: number, pg_name: string, pg_alias: string) => ({
  pg_id,
  pg_name,
  pg_alias,
  pg_img: `${pg_alias}.webp`,
});
const FILTRES = [
  gamme(7, "Filtre à huile", "filtre-a-huile"),
  gamme(8, "Filtre à air", "filtre-a-air"),
  gamme(9, "Filtre à carburant", "filtre-a-carburant"),
  // 4e gamme de la famille, comme en production : absente des 3 du rendu initial.
  gamme(424, "Filtre d'habitacle", "filtre-d-habitacle"),
  gamme(416, "Filtre à huile de boîte auto", "filtre-a-huile-de-boite-auto"),
];
const RAW = {
  catalog: {
    families: [
      { mf_id: 1, mf_name: "Filtres", gammes: FILTRES },
      {
        mf_id: 2,
        mf_name: "Système de freinage",
        gammes: [gamme(402, "Plaquette de frein", "plaquette-de-frein")],
      },
    ],
  },
};

const pieceLinks = () =>
  screen
    .queryAllByRole("link")
    .map((link) => [link.textContent, link.getAttribute("href")]);

const renderCatalogue = () =>
  render(
    <MemoryRouter>
      <CatalogueSection
        families={mapFamiliesToCatalog(mapFamiliesFromSplit(RAW))}
      />
    </MemoryRouter>,
  );

const openFiltres = async () => {
  fireEvent.click(screen.getByRole("button", { name: /autres gammes/ }));
  await screen.findByRole("button", { name: "Voir moins" });
};

const search = (value: string) =>
  fireEvent.change(screen.getByPlaceholderText("Rechercher une pièce..."), {
    target: { value },
  });

beforeEach(() => {
  vi.stubGlobal(
    "IntersectionObserver",
    class {
      observe() {}
      unobserve() {}
      disconnect() {}
    },
  );
  vi.stubGlobal(
    "fetch",
    vi.fn(async () => ({
      ok: true,
      json: async () => ({ success: true, gammes: FILTRES }),
    })),
  );
});

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

const HUILE = ["Filtre à huile", "/pieces/filtre-a-huile-7.html"];
const HABITACLE = ["Filtre d'habitacle", "/pieces/filtre-d-habitacle-424.html"];

describe.each([
  ["avant ouverture des familles", async () => {}],
  ["après ouverture de « Filtres »", openFiltres],
])("recherche du catalogue de l'accueil, %s", (_state, prepare) => {
  it.each([
    ["filtre à huile", HUILE],
    ["filtre a huile", HUILE],
    ["FILTRE A  HUILE", HUILE],
    ["filtre d'habitacle", HABITACLE],
    ["filtre d’habitacle", HABITACLE],
  ])("« %s » donne un lien direct vers la gamme", async (query, expected) => {
    renderCatalogue();
    await prepare();
    search(query);
    expect(pieceLinks()[0]).toEqual(expected);
    // Seules les gammes qui correspondent restent affichées.
    expect(pieceLinks()).not.toContainEqual([
      "Filtre à air",
      "/pieces/filtre-a-air-8.html",
    ]);
  });

  it.each(["zzz gamme inconnue", "’"])(
    "« %s » reste sans résultat",
    async (query) => {
      renderCatalogue();
      await prepare();
      search(query);
      expect(pieceLinks()).toEqual([]);
      expect(screen.getByText(/Aucune famille trouvée/)).toBeTruthy();
    },
  );
});

describe("catalogue de l'accueil sans recherche", () => {
  it("garde les 3 gammes du rendu initial et le compte total", () => {
    renderCatalogue();
    expect(pieceLinks().map(([, href]) => href)).toEqual([
      "/pieces/filtre-a-huile-7.html",
      "/pieces/filtre-a-air-8.html",
      "/pieces/filtre-a-carburant-9.html",
      "/pieces/plaquette-de-frein-402.html",
    ]);
    expect(screen.getByText("5 gammes")).toBeTruthy();
  });

  it("une famille trouvée par son seul nom garde son affichage habituel", () => {
    renderCatalogue();
    search("systeme de FREINAGE");
    expect(pieceLinks()).toEqual([
      ["Plaquette de frein", "/pieces/plaquette-de-frein-402.html"],
    ]);
  });
});
