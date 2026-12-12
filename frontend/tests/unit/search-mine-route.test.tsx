/**
 * Page /search/mine : zéro, une, plusieurs réponses, et panne.
 *
 * Le loader réel est exécuté ; seule l'API est simulée. Rien n'est choisi à la
 * place du client : aucune navigation sans clic, toutes les réponses affichées.
 */
import { render, screen, within } from "@testing-library/react";
import { createRoutesStub } from "react-router";
import { beforeEach, describe, expect, it, vi } from "vitest";

import routeConfig from "~/routes";
import SearchMinePage, { loader, meta } from "~/routes/search_.mine";

vi.mock("~/utils/logger", () => ({
  logger: { error: vi.fn(), warn: vi.fn(), info: vi.fn() },
}));

const CLIO_86 = {
  typeId: 19052,
  typeName: "1.5 dCi",
  typeAlias: "1-5-dci",
  powerPs: 86,
  fuel: "Diesel",
  yearFrom: 2005,
  yearTo: 2014,
  modelId: 140004,
  modelName: "CLIO III",
  modelAlias: "clio-iii",
  brandId: 140,
  brandName: "RENAULT",
  brandAlias: "renault",
};
const CLIO_106 = { ...CLIO_86, typeId: 19053, powerPs: 106, yearTo: null };

const URL_86 = "/constructeurs/renault-140/clio-iii-140004/1-5-dci-19052.html";
const URL_106 = "/constructeurs/renault-140/clio-iii-140004/1-5-dci-19053.html";

const fetchMock = vi.fn();
const answer = (body: unknown, status = 200) =>
  fetchMock.mockResolvedValue(
    new Response(JSON.stringify(body), { status }) as never,
  );

const run = (query: string) =>
  loader({
    request: new Request(`https://www.automecanik.com/search/mine${query}`),
    params: {},
    context: {},
  } as never);

/** Rend la page à partir du loader réel, comme au premier affichage. */
async function show(query: string) {
  const Stub = createRoutesStub([
    {
      path: "/search/mine",
      Component: SearchMinePage,
      loader: loader as never,
    },
    { path: "*", Component: () => <p>autre page</p> },
  ]);
  render(<Stub initialEntries={[`/search/mine${query}`]} />);
  await screen.findByRole("heading", { level: 1 });
}

const vehicleLinks = () =>
  screen
    .getAllByRole("link")
    .map((link) => link.getAttribute("href"))
    .filter((href) => href?.startsWith("/constructeurs/"));

beforeEach(() => {
  fetchMock.mockReset();
  vi.stubGlobal("fetch", fetchMock);
});

describe("/search/mine", () => {
  it("affiche toutes les motorisations d'un même numéro, sans en choisir une", async () => {
    answer({ found: true, vehicles: [CLIO_86, CLIO_106], unlisted: 0 });
    await show("?code=BR2N06");

    expect(
      screen.getByText("2 motorisations correspondent à BR2N06"),
    ).toBeTruthy();
    expect(vehicleLinks()).toEqual([URL_86, URL_106]);
    const [first, second] = screen.getAllByRole("listitem");
    expect(
      within(first).getByText(/86 ch · Diesel · de 2005 à 2014/),
    ).toBeTruthy();
    expect(
      within(second).getByText(/106 ch · Diesel · depuis 2005/),
    ).toBeTruthy();
    expect(screen.queryByText("autre page")).toBeNull();
  });

  it("affiche le véhicule seul et attend le clic du client", async () => {
    answer({ found: true, vehicles: [CLIO_86], unlisted: 0 });
    await show("?code=M10RENVP000N038");

    expect(
      screen.getByText("Un véhicule correspond à M10RENVP000N038"),
    ).toBeTruthy();
    expect(vehicleLinks()).toEqual([URL_86]);
    expect(screen.queryByText("autre page")).toBeNull();
  });

  it("prévient quand le numéro désigne aussi une motorisation hors catalogue", async () => {
    answer({ found: true, vehicles: [CLIO_86], unlisted: 1 });
    await show("?code=BR2N06");

    expect(
      screen.getByText(/désigne aussi une motorisation absente/),
    ).toBeTruthy();
  });

  it("dit clairement qu'aucun véhicule ne correspond, avec une issue", async () => {
    answer({ found: false, vehicles: [], unlisted: 0 });
    await show("?code=ZZZZZZ");

    expect(screen.getByText("Aucun véhicule trouvé pour ZZZZZZ")).toBeTruthy();
    expect(
      screen
        .getByRole("link", { name: "Choisir par marque et modèle" })
        .getAttribute("href"),
    ).toBe("/");
    expect(vehicleLinks()).toEqual([]);
  });

  it("distingue un numéro connu dont la motorisation est hors catalogue", async () => {
    answer({ found: false, vehicles: [], unlisted: 2 });
    await show("?code=BR2N06");

    expect(screen.getByText("Véhicule absent de notre catalogue")).toBeTruthy();
    expect(screen.queryByText(/Aucun véhicule trouvé/)).toBeNull();
  });

  it.each([
    ["API en 503", () => answer({ statusCode: 503 }, 503)],
    ["API en 429", () => answer({ statusCode: 429 }, 429)],
    ["réseau coupé", () => fetchMock.mockRejectedValue(new Error("refusé"))],
    ["réponse sans liste", () => answer({ found: false })],
  ])("annonce une panne, pas une absence : %s", async (_cas, arrange) => {
    arrange();
    await show("?code=BR2N06");

    expect(
      screen.getByText("Recherche momentanément indisponible"),
    ).toBeTruthy();
    expect(screen.queryByText(/Aucun véhicule trouvé/)).toBeNull();
  });

  it("répond 503 sans mise en cache en cas de panne", async () => {
    answer({ statusCode: 503 }, 503);
    const { init } = await run("?code=BR2N06");

    expect(init?.status).toBe(503);
    expect(new Headers(init?.headers).get("Cache-Control")).toBe("no-store");
  });

  it("signale un numéro trop court refusé par l'API", async () => {
    answer({ statusCode: 400 }, 400);
    await show("?code=BR");

    expect(screen.getByText("Numéro incomplet")).toBeTruthy();
  });

  it("nettoie le numéro avant d'interroger l'API", async () => {
    answer({ found: false, vehicles: [], unlisted: 0 });
    await run("?code=br2%20n06%20");

    expect(fetchMock.mock.calls[0][0]).toMatch(
      /\/api\/vehicles\/search\/mine\/BR2N06$/,
    );
  });

  it("n'interroge pas l'API sans numéro et explique où le trouver", async () => {
    await show("");

    expect(fetchMock).not.toHaveBeenCalled();
    expect(screen.getByText(/case D\.2\.1/)).toBeTruthy();
  });

  it("a sa propre route, hors de /search qui n'a pas d'<Outlet />", async () => {
    const routes = await routeConfig;
    expect(routes.find((route) => route.path === "search/mine")?.file).toBe(
      "routes/search_.mine.tsx",
    );
  });

  it("reste hors de l'index", () => {
    expect(meta({} as never)).toContainEqual({
      name: "robots",
      content: "noindex, nofollow",
    });
  });
});
