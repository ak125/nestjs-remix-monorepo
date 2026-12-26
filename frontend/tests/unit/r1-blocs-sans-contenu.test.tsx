import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
  within,
} from "@testing-library/react";
import { createRoutesStub } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import GammeErrors from "~/components/gamme/GammeErrors";
import R1Page, { loader } from "~/routes/pieces.$slug";
import { fetchGammePageData } from "~/services/api/gamme-api.service";

// La page entière est rendue depuis son loader ; seule la réponse du backend est
// fournie. Périodicité, critères de famille, blocs et raccourcis sans contenu.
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

type Gamme = { id: number; nom: string; alias: string };
const HUILE = { id: 7, nom: "Filtre à huile", alias: "filtre-a-huile" };
const AIR = { id: 8, nom: "Filtre à air", alias: "filtre-a-air" };
const DISQUE = { id: 82, nom: "Disque de frein", alias: "disque-de-frein" };
const KIT = {
  id: 334,
  nom: "Kit de réparation compresseur",
  alias: "kit-de-reparation-compresseur",
};

const page = async (
  pg: Gamme,
  { content = "", ...reste }: { content?: string; [cle: string]: unknown } = {},
) => {
  vi.mocked(fetchGammePageData).mockResolvedValue({
    hero: { pg_name: pg.nom, pg_alias: pg.alias, h1: pg.nom, content },
    meta: {
      title: pg.nom,
      description: `${pg.nom} pour votre véhicule.`,
      keywords: pg.alias,
      robots: "index,follow",
      canonical: `/pieces/${pg.alias}-${pg.id}.html`,
    },
    performance: {},
    equipementiers: null,
    ...reste,
  } as never);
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
  return {
    container,
    bloc: (id: string) => container.querySelector<HTMLElement>(`#${id}`),
    boutons: [...nav.querySelectorAll("button")].map((b) =>
      b.textContent?.trim(),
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

const DUREE =
  "Sa durée de vie moyenne est de 60 000 à 80 000 km en usage mixte, mais peut varier selon le style de conduite et le poids du véhicule.";
/** Le paragraphe en base promet aussi « 100 % compatibles » : R1 l'écarte en entier. */
const texteDisque = (duree: string) =>
  `<h2>Disque de frein voiture : rôle, types et références compatibles</h2><p>Un disque usé allonge la distance de freinage. ${duree} Sélectionnez votre véhicule pour afficher uniquement les pièces 100 % compatibles.</p>`;

describe("Périodicité dans « Bien choisir »", () => {
  it("filtre à huile : la phrase vient du texte en base, sinon rien", async () => {
    const phrase =
      "Le filtre se remplace lors de la vidange, aux échéances fixées par le constructeur.";
    const vu = await page(HUILE, {
      content: `<h2>Filtre à huile voiture : son rôle</h2><p>${phrase}</p>`,
    });
    expect(vu.bloc("bien-choisir")!.textContent!.split(phrase)).toHaveLength(2);
    cleanup();
    const sans = await page(HUILE, { content: "" });
    expect(sans.container.textContent).not.toMatch(
      /une fois par an|vidange, à l'intervalle/,
    );
  });

  it("disque de frein : les phrases viennent du texte en base et le suivent", async () => {
    const balisee = DUREE.replace(
      "60 000 à 80 000 km",
      "<strong>60 000 à 80 000 km</strong>",
    );
    const vu = await page(DISQUE, { content: texteDisque(balisee) });
    const texte = vu.bloc("bien-choisir")!.textContent!;
    expect(
      texte.split(`Un disque usé allonge la distance de freinage. ${DUREE}`),
    ).toHaveLength(2);
    expect(texte).not.toMatch(/100 % compatibles/);
    cleanup();

    const autre = "Il tient plus ou moins longtemps selon les trajets.";
    const apres = await page(DISQUE, { content: texteDisque(autre) });
    expect(apres.bloc("bien-choisir")!.textContent).toContain(autre);
    expect(apres.container.textContent).not.toContain("80 000 km");
  });

  it.each([
    ["disque dont le texte n'en donne plus", DISQUE, texteDisque("")],
    ["gamme sans phrase relue", AIR, texteDisque(DUREE)],
    ["kit", KIT, ""],
  ])("%s : aucune périodicité", async (_cas, pg, content) => {
    const { container } = await page(pg, { content });
    expect(container.textContent).not.toMatch(
      /durée de vie|Il se remplace|\d\s*km\b/,
    );
  });
});

describe("Photo du bloc « Types »", () => {
  const types = (path: string) => ({
    r1Images: {
      TYPES: {
        slot: "TYPES",
        path,
        alt: "Types",
        caption: null,
        aspect: "4:3",
      },
    },
  });
  const R1 = "articles/gammes-produits/r1/";
  const content =
    "<h2>Types de filtre à huile</h2><p>À visser ou à cartouche.</p>";
  it("photo retirée : le texte reste, sans image, même si la base la désigne", async () => {
    const { bloc } = await page(HUILE, {
      content,
      ...types(R1 + "filtre-a-huile-2.webp"),
    });
    expect(bloc("bien-choisir")!.textContent).toContain("À visser ou");
    expect(bloc("bien-choisir")!.querySelector("figure")).toBeNull();
  });
  it.each([
    [HUILE, "filtre-a-huile-types-20261224-v2.webp"],
    [AIR, "filtre-a-air-2.webp"],
  ])("autre photo : affichée", async (pg, nom) => {
    const { bloc } = await page(pg, { content, ...types(R1 + nom) });
    expect(bloc("bien-choisir")!.querySelector("figure")).not.toBeNull();
  });
});

describe("Critères de « Bien choisir »", () => {
  const reperes = (container: HTMLElement) =>
    [
      ...container.querySelectorAll(
        '[data-section="reperes-achat"] [aria-pressed]',
      ),
    ].map((b) => b.textContent);

  it("gamme sans critère propre : les quatre de sa famille", async () => {
    const { container } = await page(KIT);
    const vus = reperes(container);
    expect(vus).toHaveLength(4);
    expect(vus.join(" ")).toContain(
      "Type de réfrigérantVérifier R134a ou R1234yf selon le véhicule",
    );
    expect(vus.join(" ")).toContain(
      "Raccords et fixationsComparer le type de raccords avec le montage d'origine",
    );
  });

  it("critères et aide avant achat : clés distinctes, liste jamais doublée", async () => {
    const erreurs = vi.spyOn(console, "error").mockImplementation(() => {});
    await page(KIT);
    const doublons = erreurs.mock.calls.filter(([m]) =>
      String(m).includes("two children with the same key"),
    );
    erreurs.mockRestore();
    expect(doublons).toEqual([]);
  });

  it("gamme qui a les siens : eux seuls", async () => {
    const { container } = await page(KIT, {
      purchaseGuideData: {
        id: 334,
        pgId: "334",
        intro: { title: "", role: "", syncParts: [] },
        risk: {
          title: "",
          explanation: "",
          consequences: [],
          costRange: "",
          conclusion: "",
        },
        timing: { title: "", years: "", km: "", note: "" },
        arguments: [],
        safeTableRows: [{ element: "Poulie", howToCheck: "Comparer la gorge" }],
      },
    });
    expect(reperes(container)).toEqual(["1PoulieComparer la gorge"]);
  });
});

describe("Aucun bloc ni raccourci sans contenu", () => {
  const catalogue = {
    title: "Même famille",
    items: [
      {
        name: "Condenseur",
        link: "/pieces/condenseur-448.html",
        image: "/img/c.webp",
        description: "",
        meta_description: "",
      },
    ],
  };
  const lies = (items: unknown[]) => ({
    blocks: [{ kind: "compatible-parts", heading: "Pièces associées", items }],
  });
  const lien = {
    kind: "R1",
    title: "Condenseur",
    href: "/pieces/condenseur-448.html",
    reason: "Même circuit",
  };

  it("kit : ni « Aller plus loin », ni « Voir aussi »", async () => {
    const { bloc, boutons, container } = await page(KIT);
    expect(bloc("aller-plus-loin")).toBeNull();
    expect(container.textContent).not.toContain("Aller plus loin");
    expect(boutons).toEqual(["Bien choisir", "Véhicule"]);
  });

  it.each([
    ["pièces de la famille", { catalogueMameFamille: catalogue }],
    ["page conseils", { guideAchat: { link: "/blog-pieces-auto/conseils/x" } }],
    ["pièces associées", { relatedResources: lies([lien]) }],
  ])("%s : le bloc et son raccourci reviennent", async (_cas, reste) => {
    const { bloc, boutons } = await page(KIT, reste);
    expect(bloc("aller-plus-loin")).not.toBeNull();
    expect(boutons).toContain("Voir aussi");
    await waitFor(() =>
      expect(bloc("aller-plus-loin")!.querySelector("a[href]")).not.toBeNull(),
    );
  });

  it("encadré lié sans lien : pas de titre seul", async () => {
    const { bloc, container } = await page(KIT, { relatedResources: lies([]) });
    expect(bloc("aller-plus-loin")).toBeNull();
    expect(container.textContent).not.toContain("Pièces associées");
  });

  it("crédits photo seuls : le lien reste, sans titre au-dessus", async () => {
    const { bloc } = await page(KIT, {
      r1Images: {
        HERO: { path: "x.webp", alt: "Kit", aspect: "4/3", credited: true },
      },
    });
    expect(bloc("aller-plus-loin")).toBeNull();
    expect(screen.getByRole("link", { name: "Crédits photos" })).toBeTruthy();
  });

  it("sans motorisation : une phrase et un bouton vers le sélecteur", async () => {
    const { bloc, boutons } = await page(KIT);
    expect(boutons).toContain("Véhicule");
    expect(bloc("reference")!.querySelector("p")?.textContent).toMatch(
      /Sélectionnez votre motorisation/,
    );
    Element.prototype.scrollIntoView = vi.fn();
    fireEvent.click(
      within(bloc("reference")!).getByRole("button", {
        name: "Sélectionner mon véhicule",
      }),
    );
    expect(document.activeElement).toBe(
      screen.getByRole("group", { name: "Sélection du véhicule" }),
    );
  });

  it("avec motorisations : la liste, sans second bouton", async () => {
    const { bloc } = await page(AIR, {
      motorisations: {
        title: "Motorisations",
        items: [
          {
            title: "RENAULT CLIO",
            marque_name: "RENAULT",
            modele_name: "CLIO",
            type_name: "1.5",
            puissance: "90 ch",
            periode: "2012-2019",
            image: "/img/clio.webp",
            link: "/pieces/filtre-a-air-8/renault-140/clio-1/x-1.html",
            description: "",
            advice: "",
          },
        ],
      },
    });
    await waitFor(() =>
      expect(bloc("reference")!.textContent).toContain("RENAULT CLIO"),
    );
    expect(
      within(bloc("reference")!).queryByRole("button", {
        name: "Sélectionner mon véhicule",
      }),
    ).toBeNull();
  });

  it("rubrique en base réduite à son titre : pas de titre seul", async () => {
    const { bloc, boutons, container } = await page(AIR, {
      content:
        "<h2>Filtre à air prix : de 5 € à 30 €</h2><p>Pièces 100 % compatibles.</p><h2>Commander en stock</h2><p>Pièces 100 % compatibles.</p>",
    });
    expect(bloc("qualite-prix")).toBeNull();
    expect(boutons).toEqual(["Bien choisir", "Véhicule"]);
    expect(container.textContent).not.toMatch(
      /de 5 € à 30 €|Commander en stock/,
    );
  });

  it("aucune erreur à éviter : pas de titre seul", () => {
    const { container } = render(<GammeErrors errors={[]} />);
    expect(container.innerHTML).toBe("");
  });
});
