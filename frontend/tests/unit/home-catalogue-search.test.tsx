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

const renderCatalogue = (raw = RAW) =>
  render(
    <MemoryRouter>
      <CatalogueSection
        families={mapFamiliesToCatalog(mapFamiliesFromSplit(raw))}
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
  vi.stubGlobal("fetch", vi.fn());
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

describe("dépliage des familles du catalogue", () => {
  it.each([1, 3, 4, 5, 10, 17])(
    "affiche les %i liens dans l'ordre fourni, sans nouvelle requête",
    (size) => {
      const gammes = Array.from({ length: size }, (_, i) =>
        gamme(i + 1, `Pièce ${i + 1}`, `piece-${i + 1}`),
      );
      renderCatalogue({
        catalog: { families: [{ mf_id: 13, mf_name: "Alimentation", gammes }] },
      });
      const links = gammes.map((g) => [
        g.pg_name,
        `/pieces/${g.pg_alias}-${g.pg_id}.html`,
      ]);
      const preview = links.slice(0, 3);
      expect(pieceLinks()).toEqual(preview);
      expect(
        screen.getByText(size === 1 ? "1 gamme" : `${size} gammes`),
      ).toBeTruthy();

      const hidden = size - preview.length;
      if (hidden === 0) {
        expect(
          screen.queryByRole("button", { name: /autre.*gamme/ }),
        ).toBeNull();
        return;
      }
      const name = hidden === 1 ? "+1 autre gamme" : `+${hidden} autres gammes`;
      const button = screen.getByRole("button", { name });
      expect(button.getAttribute("aria-expanded")).toBe("false");
      fireEvent.click(button);
      expect(pieceLinks()).toEqual(links);
      expect(button.getAttribute("aria-expanded")).toBe("true");
      fireEvent.click(screen.getByRole("button", { name: "Voir moins" }));
      expect(pieceLinks()).toEqual(preview);
      expect(screen.getByRole("button", { name })).toBe(button);
      expect(fetch).not.toHaveBeenCalled();
    },
  );
});

describe("liste de gammes incomplète", () => {
  it.each([0, 1, 3, 5])(
    "signale %i gammes reçues sur 10 et ne déplie que les liens disponibles",
    (received) => {
      const gammes = FILTRES.slice(0, received);
      const family = {
        mf_id: 1,
        mf_name: "Filtres",
        gammes_count: 10,
        gammes,
      };
      renderCatalogue({ catalog: { families: [family] } });

      const label = received === 1 ? "1 gamme" : `${received} gammes`;
      expect(screen.getByText(`${label} sur 10`)).toBeTruthy();
      expect(screen.getByText(/Liste incomplète/)).toBeTruthy();
      expect(
        screen.getByRole("button", { name: "Recharger la page" }),
      ).toBeTruthy();
      const more = screen.queryByRole("button", { name: /autre.*gamme/ });
      if (received > 3) {
        expect(more?.textContent).toContain("+2 autres gammes");
        fireEvent.click(more!);
      } else {
        expect(more).toBeNull();
      }
      expect(pieceLinks()).toEqual(
        gammes.map((g) => [g.pg_name, `/pieces/${g.pg_alias}-${g.pg_id}.html`]),
      );
      expect(fetch).not.toHaveBeenCalled();
    },
  );
});

describe("recherche avec une liste incomplète", () => {
  const partial = {
    catalog: {
      families: [
        {
          mf_id: 1,
          mf_name: "Filtres",
          gammes: FILTRES.slice(0, 3),
          gammes_count: 10,
        },
        RAW.catalog.families[1],
      ],
    },
  };
  const retries = () =>
    screen.queryAllByRole("button", { name: "Recharger la page" });

  it("ne conclut pas à une absence si la gamme recherchée peut manquer", () => {
    renderCatalogue(partial);
    search("filtre d'habitacle");
    expect(pieceLinks()).toEqual([]);
    expect(screen.queryByText(/Aucune famille trouvée/)).toBeNull();
    expect(screen.getByText(/Résultats partiels/)).toBeTruthy();
    expect(retries()).toHaveLength(1);
    fireEvent.click(
      screen.getByRole("button", { name: "Effacer la recherche" }),
    );
    expect(screen.queryByText(/Résultats partiels/)).toBeNull();
    expect(screen.getByText(/Liste incomplète/)).toBeTruthy();
    expect(retries()).toHaveLength(1);
    expect(fetch).not.toHaveBeenCalled();
  });

  it.each([
    ["plaquette", "Plaquette de frein"],
    ["filtre à huile", "Filtre à huile"],
  ])("garde le lien pour %s et un seul avertissement", (query, name) => {
    renderCatalogue(partial);
    search(query);
    expect(pieceLinks().map(([text]) => text)).toEqual([name]);
    expect(screen.getByText(/Résultats partiels/)).toBeTruthy();
    expect(retries()).toHaveLength(1);
    expect(fetch).not.toHaveBeenCalled();
  });

  it("retire le message et retrouve la gamme dès que la liste est complète", () => {
    const view = renderCatalogue(partial);
    search("filtre d'habitacle");
    expect(retries()).toHaveLength(1);
    view.rerender(
      <MemoryRouter>
        <CatalogueSection
          families={mapFamiliesToCatalog(mapFamiliesFromSplit(RAW))}
        />
      </MemoryRouter>,
    );
    expect(pieceLinks()).toEqual([HABITACLE]);
    expect(retries()).toHaveLength(0);
    expect(screen.queryByText(/Résultats partiels/)).toBeNull();
  });

  it("limite l'avertissement au domaine dans lequel les gammes manquent", () => {
    renderCatalogue(partial);
    search("inconnue");
    const switchTo = (name: RegExp) =>
      fireEvent.mouseDown(screen.getByRole("tab", { name }), { button: 0 });
    switchTo(/Freinage/);
    expect(screen.getByText(/Aucune famille trouvée/)).toBeTruthy();
    expect(retries()).toHaveLength(0);
    switchTo(/Moteur/);
    expect(screen.getByText(/Résultats partiels/)).toBeTruthy();
    expect(retries()).toHaveLength(1);
  });
});

describe("catalogue indisponible", () => {
  it.each([null, {}, { catalog: { families: [] } }])(
    "ne propose ni lien fictif ni recherche sur les exemples de secours (%j)",
    (raw) => {
      const families = mapFamiliesToCatalog(mapFamiliesFromSplit(raw));
      render(
        <MemoryRouter>
          <CatalogueSection families={families} />
        </MemoryRouter>,
      );
      expect(pieceLinks()).toEqual([]);
      expect(screen.getByRole("status").textContent).toContain(
        "Catalogue temporairement indisponible",
      );
      expect(
        screen.getByRole("button", { name: "Recharger la page" }),
      ).toBeTruthy();
      expect(screen.queryByRole("textbox")).toBeNull();
      expect(screen.queryByRole("button", { name: /autre.*gamme/ })).toBeNull();
      expect(screen.queryByText(/Aucune famille trouvée/)).toBeNull();
      expect(screen.getByText(/Exemples de pièces/)).toBeTruthy();
      expect(fetch).not.toHaveBeenCalled();
    },
  );

  it("rétablit la recherche et les liens quand les données reviennent", () => {
    const view = renderCatalogue({ catalog: { families: [] } });
    expect(screen.getByRole("status").textContent).toContain(
      "Catalogue temporairement indisponible",
    );
    view.rerender(
      <MemoryRouter>
        <CatalogueSection
          families={mapFamiliesToCatalog(mapFamiliesFromSplit(RAW))}
        />
      </MemoryRouter>,
    );
    expect(
      screen.queryByText(/Catalogue temporairement indisponible/),
    ).toBeNull();
    expect(
      screen.queryByRole("button", { name: "Recharger la page" }),
    ).toBeNull();
    search("filtre d'habitacle");
    expect(pieceLinks()).toEqual([HABITACLE]);
    expect(fetch).not.toHaveBeenCalled();
  });
});

describe("récupération des listes tronquées par famille publiée", () => {
  const family = RAW.catalog.families[0];
  const partial = {
    catalog: {
      families: [{ ...family, gammes: FILTRES.slice(0, 3), gammes_count: 5 }],
    },
  };
  const recover = () =>
    screen.getByRole("button", { name: "Compléter la famille Filtres" });
  const published = (gammes = FILTRES) =>
    Response.json({ success: true, scope: "homepage", familyId: 1, gammes });
  it("retrouve une gamme publiée même si la liste reste partielle", async () => {
    renderCatalogue(partial);
    search("habitacle");
    vi.mocked(fetch).mockResolvedValueOnce(published(FILTRES.slice(0, 4)));
    fireEvent.click(recover());
    await screen.findByRole("link", { name: "Filtre d'habitacle" });
    expect(screen.getByText(/Résultats partiels/)).toBeTruthy();
    search("");
    expect(screen.getByText(/4 gammes sur 5/)).toBeTruthy();
    vi.mocked(fetch).mockResolvedValueOnce(published());
    fireEvent.click(recover());
    await screen.findByRole("button", { name: /2 autres gammes/ });
    expect(screen.queryByText(/Liste incomplète/)).toBeNull();
  });
  it.each([{}, { scope: "homepage", familyId: 2 }])(
    "ignore une réponse de l’ancien circuit ou d’une autre famille %j",
    async (meta) => {
      renderCatalogue(partial);
      vi.mocked(fetch).mockResolvedValueOnce(
        Response.json({ success: true, gammes: FILTRES, ...meta }),
      );
      fireEvent.click(recover());
      await screen.findByText(/Impossible de compléter/);
      expect(pieceLinks()).toHaveLength(3);
    },
  );
  it("ignore une hiérarchie non filtrée et interroge uniquement la famille demandée", async () => {
    const other = { ...RAW.catalog.families[1], gammes_count: 7 };
    renderCatalogue({
      catalog: { families: [...partial.catalog.families, other] },
    });
    const before = pieceLinks();
    vi.mocked(fetch).mockResolvedValueOnce(
      Response.json({
        success: true,
        catalog: { families: [{ ...family, gammes_count: 5 }] },
      }),
    );
    fireEvent.click(recover());
    await screen.findByText(/Impossible de compléter/);
    expect(fetch).toHaveBeenCalledTimes(1);
    expect(vi.mocked(fetch).mock.calls[0][0]).toBe(
      "/api/catalog/family-gammes/1?scope=homepage",
    );
    expect(pieceLinks()).toEqual(before);
    expect(
      screen.getByRole("button", {
        name: "Compléter la famille Système de freinage",
      }),
    ).toBeTruthy();
  });
  const refresh = (view: ReturnType<typeof renderCatalogue>, raw = partial) =>
    view.rerender(
      <MemoryRouter>
        <CatalogueSection
          families={mapFamiliesToCatalog(mapFamiliesFromSplit(raw))}
        />
      </MemoryRouter>,
    );
  it.each(["pendant", "après"])(
    "conserve la recherche et la réponse %s la requête si l'accueil recrée les mêmes données",
    async (when) => {
      const view = renderCatalogue(partial);
      search("habitacle");
      vi.mocked(fetch).mockResolvedValueOnce(published());
      fireEvent.click(recover());
      if (when === "pendant") refresh(view);
      await screen.findByRole("link", { name: "Filtre d'habitacle" });
      refresh(view);
      expect(pieceLinks()).toEqual([HABITACLE]);
      expect(screen.queryByText(/Résultats partiels/)).toBeNull();
      expect(fetch).toHaveBeenCalledTimes(1);
    },
  );
  it("écarte une réponse périmée après un changement des données, même si la liste initiale revient", async () => {
    const view = renderCatalogue(partial);
    search("habitacle");
    vi.mocked(fetch).mockResolvedValueOnce(published());
    fireEvent.click(recover());
    refresh(view, {
      catalog: {
        families: [{ ...partial.catalog.families[0], gammes_count: 6 }],
      },
    });
    refresh(view);
    expect(recover()).toBeTruthy();
    vi.mocked(fetch).mockResolvedValueOnce(published(FILTRES.slice(0, 3)));
    fireEvent.click(recover());
    await screen.findByText(/Impossible de compléter/);
    expect(pieceLinks()).toEqual([]);
    expect(fetch).toHaveBeenCalledTimes(2);
  });
  it("rétablit les liens absents sans perdre la recherche, puis déplie localement", async () => {
    renderCatalogue(partial);
    search("habitacle");
    vi.mocked(fetch).mockResolvedValueOnce(published());
    fireEvent.click(recover());
    await screen.findByRole("link", { name: "Filtre d'habitacle" });
    expect(screen.queryByText(/Résultats partiels/)).toBeNull();
    search("");
    fireEvent.click(screen.getByRole("button", { name: /2 autres gammes/ }));
    expect(pieceLinks()).toHaveLength(5);
    expect(fetch).toHaveBeenCalledTimes(1);
    expect(vi.mocked(fetch).mock.calls[0][0]).toBe(
      "/api/catalog/family-gammes/1?scope=homepage",
    );
  });
  it.each([4, 3, 2])(
    "remplace les liens retirés par la liste publiée de %i gammes, même sans gain de taille",
    async (size) => {
      renderCatalogue(partial);
      search("habitacle");
      const updated = [FILTRES[3], FILTRES[1], FILTRES[2], FILTRES[4]].slice(
        0,
        size,
      );
      vi.mocked(fetch).mockResolvedValueOnce(published(updated));
      fireEvent.click(recover());
      await screen.findByRole("link", { name: "Filtre d'habitacle" });
      expect(screen.getByText(/Résultats partiels/)).toBeTruthy();
      search("");
      expect(screen.getByText(new RegExp(size + " gammes sur 5"))).toBeTruthy();
      expect(screen.queryByRole("link", { name: "Filtre à huile" })).toBeNull();
      search("filtre à huile");
      expect(pieceLinks().some(([name]) => name === "Filtre à huile")).toBe(
        false,
      );
      expect(fetch).toHaveBeenCalledTimes(1);
    },
  );
  it("retire les liens si la liste publiée est vide puis accepte un nouvel essai", async () => {
    renderCatalogue(partial);
    vi.mocked(fetch)
      .mockResolvedValueOnce(published([]))
      .mockResolvedValueOnce(published());
    fireEvent.click(recover());
    await screen.findByText(/0 gammes sur 5/);
    expect(pieceLinks()).toHaveLength(0);
    fireEvent.click(recover());
    await screen.findByRole("button", { name: /2 autres gammes/ });
    expect(pieceLinks()).toHaveLength(3);
  });
  it.each([
    ["liste courte", FILTRES.slice(0, 3)],
    ["doublon", [...FILTRES.slice(0, 4), FILTRES[0]]],
    [
      "identifiant non entier",
      [...FILTRES.slice(0, 4), gamme(1.1, "Autre", "autre")],
    ],
    ["alias absent", [...FILTRES.slice(0, 4), gamme(11, "Autre", "")]],
  ] as const)(
    "conserve les liens et autorise un nouvel essai en cas de %s",
    async (_, gammes) => {
      renderCatalogue(partial);
      const before = pieceLinks();
      vi.mocked(fetch)
        .mockResolvedValueOnce(published([...gammes]))
        .mockResolvedValueOnce(published());
      fireEvent.click(recover());
      await screen.findByText(/Impossible de compléter/);
      expect(pieceLinks()).toEqual(before);
      fireEvent.click(recover());
      await screen.findByRole("button", { name: /2 autres gammes/ });
      expect(screen.queryByText(/Liste incomplète/)).toBeNull();
    },
  );
  it("préserve le catalogue après une erreur réseau", async () => {
    renderCatalogue(partial);
    vi.mocked(fetch).mockRejectedValueOnce(new Error("hors ligne"));
    fireEvent.click(recover());
    await screen.findByText(/Impossible de compléter/);
    expect(pieceLinks()).toHaveLength(3);
    expect(recover()).toBeTruthy();
  });
});
