import { cleanup, render, waitFor } from "@testing-library/react";
import { createRoutesStub } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import R1Page, { loader } from "~/routes/pieces.$slug";
import { fetchGammePageData } from "~/services/api/gamme-api.service";

// Le titre et le bouton du bloc « marques » suivent ce qui est affiché. La page
// entière est rendue depuis son loader, seule la réponse du backend est fournie.
vi.mock("~/utils/logger", () => ({
  logger: { log: vi.fn(), error: vi.fn(), warn: vi.fn(), info: vi.fn() },
}));
vi.mock("~/utils/internal-api.server", () => ({
  getInternalApiUrl: () => "http://internal-api",
}));
vi.mock("~/services/api/gamme-api.service", () => ({
  fetchGammePageData: vi.fn(),
}));
vi.mock("~/components/vehicle/VehicleSelector", () => ({
  default: () => <div data-testid="selecteur" />,
}));
vi.mock("~/components/home/LazyFooter", () => ({ LazyFooter: () => null }));

const marques = {
  title: "Équipementiers",
  items: ["BOSCH", "MANN-FILTER"].map((title, i) => ({
    pm_id: i + 1,
    title,
    description: "",
    image: "/logo.webp",
  })),
};
/** Réponse du backend : liste reçue (degraded 0), ou lecture sans résultat (degraded 1). */
const reponse = (
  pg: { id: number; nom: string; alias: string; content?: string },
  equipementiers: typeof marques | null,
  degraded?: 0 | 1,
) => ({
  hero: {
    pg_name: pg.nom,
    pg_alias: pg.alias,
    h1: pg.nom,
    content: pg.content ?? "",
  },
  meta: {
    title: pg.nom,
    description: `${pg.nom} pour votre véhicule.`,
    keywords: pg.alias,
    robots: "index,follow",
    canonical: `/pieces/${pg.alias}-${pg.id}.html`,
  },
  // Sans marqueur : ancienne réponse, dont la liste ne suit pas la règle.
  performance:
    degraded === undefined ? {} : { equipementiers_degraded: degraded },
  equipementiers,
});
const HUILE = { id: 7, nom: "Filtre à huile", alias: "filtre-a-huile" };
const AIR = { id: 8, nom: "Filtre à air", alias: "filtre-a-air" };

const page = async (
  pg: { id: number; nom: string; alias: string; content?: string },
  equipementiers: typeof marques | null,
  degraded?: 0 | 1,
) => {
  vi.mocked(fetchGammePageData).mockResolvedValue(
    reponse(pg, equipementiers, degraded) as never,
  );
  const Stub = createRoutesStub([
    { path: "/pieces/:slug", Component: R1Page, loader: loader as never },
  ]);
  const { container } = render(
    <Stub initialEntries={[`/pieces/${pg.alias}-${pg.id}.html`]} />,
  );
  await waitFor(() =>
    expect(container.querySelector("#reference")).not.toBeNull(),
  );
  const nav = container.querySelector('nav[aria-label="Navigation rapide"]')!;
  const bloc = container.querySelector("#qualite-prix");
  return {
    bloc,
    titre: bloc?.querySelector("h2")?.textContent?.trim(),
    boutons: [...nav.querySelectorAll("button")].map((b) =>
      b.textContent?.trim(),
    ),
    fonds: ["qualite-prix", "reference", "aller-plus-loin"].map(
      (id) =>
        container
          .querySelector(`#${id}`)
          ?.className.match(/bg-(?:white|slate-50)/)?.[0],
    ),
  };
};

beforeEach(() => {
  vi.stubGlobal(
    "IntersectionObserver",
    class {
      observe() {}
      unobserve() {}
      disconnect() {}
    },
  );
  global.fetch = vi.fn(
    async () =>
      new Response("{}", {
        status: 200,
        headers: { "content-type": "application/json" },
      }),
  ) as never;
});
afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

describe("Bloc des marques de la page R1", () => {
  it("liste reçue : le titre et le bouton nomment les marques", async () => {
    const { bloc, titre, boutons } = await page(HUILE, marques, 0);
    expect(bloc?.textContent).toContain("BOSCH");
    expect(titre).toBe("Prix et marques");
    expect(boutons).toContain("Prix & Marques");
  });

  // Le backend répond de la même façon dans les deux cas (degraded 1) ; la
  // limite de 3 s est vérifiée dans backend/tests/unit/gamme-rpc.thumbnails.test.ts.
  it.each([
    ["lecture échouée", null],
    ["lecture trop longue (3 s)", { title: "Équipementiers", items: [] }],
  ])("%s : ni marques ni prix, le conseil reste", async (_cas, liste) => {
    const { bloc, titre, boutons } = await page(HUILE, liste as never, 1);
    expect(bloc?.textContent).toContain("Quel est le prix d’un filtre à huile");
    expect(titre).toBe("Bien comparer");
    expect(boutons).toContain("Bien comparer");
    expect([titre, ...boutons].join(" ")).not.toMatch(/marque|prix/i);
  });

  it("cache : une liste manquante l'interdit, quelle que soit la gamme", async () => {
    for (const [pg, degraded, cache] of [
      [HUILE, 0, "public"],
      [HUILE, 1, "no-store"],
      [HUILE, undefined, "no-store"],
      [AIR, 0, "public"],
      [AIR, 1, "no-store"],
      [AIR, undefined, "no-store"],
    ] as const) {
      vi.mocked(fetchGammePageData).mockResolvedValue(
        reponse(pg, marques, degraded) as never,
      );
      const slug = `${pg.alias}-${pg.id}.html`;
      const vu = (await loader({
        params: { slug },
        request: new Request(`http://localhost/pieces/${slug}`),
        context: {},
      } as never)) as { init: { headers: Record<string, string> } };
      expect(vu.init.headers["Cache-Control"]).toContain(cache);
    }
  });

  it("gamme sans contenu dans ce bloc : ni bloc, ni bouton, fonds alternés", async () => {
    const { bloc, boutons, fonds } = await page(AIR, null);
    expect(bloc).toBeNull();
    expect(boutons).toEqual(["Bien choisir", "Véhicule"]);
    expect(fonds).toEqual([undefined, "bg-slate-50", undefined]);
  });

  it("autre gamme : le titre ne nomme que ce qui est affiché", async () => {
    const qualite = "<h2>Niveaux de qualité</h2><p>Comparer les gammes.</p>";
    const prix = "<h2>Tarif d’un filtre à air</h2><p>Selon le véhicule.</p>";
    for (const [content, liste, titre] of [
      ["", marques, "Marques"],
      [qualite, marques, "Qualité et marques"],
      [qualite + prix, marques, "Qualité, prix et marques"],
      [qualite + prix, null, "Bien comparer"],
    ] as const) {
      const vu = await page({ ...AIR, content }, liste, 0);
      expect(vu.titre).toBe(titre);
      cleanup();
    }
  });
});
