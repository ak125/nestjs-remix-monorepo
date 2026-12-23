import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
  within,
} from "@testing-library/react";
import {
  createRoutesStub,
  RouterContextProvider,
  useLocation,
} from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import HeroSection from "~/components/home/HeroSection";
import Homepage, { loader } from "~/routes/_index";
import {
  mapFamiliesFromSplit,
  mapFamiliesToCatalog,
} from "~/utils/homepage-rpc.mapper";
import { remixApplicationPortContext } from "~/utils/load-context";
import { type RemixApplicationPort } from "~/utils/remix-application-port";
import {
  getPageRoleFromUrl,
  isR6GuideAchatSurface,
  PageRole,
} from "../../../backend/src/modules/seo/types/page-role.types";

// Mandat KO : premier écran de l'accueil R0 (direction V9 ordinateur, V10
// téléphone). Contrat vérifié ici : .spec/00-canon/role-matrix.md § R0 et
// principes P45, P46 et P55 (.claude/governance/journal-des-principes.md).

const RAW_FAMILIES = {
  catalog: {
    families: [
      {
        mf_id: 1,
        mf_name: "Filtration",
        gammes: [
          {
            pg_id: 8,
            pg_name: "Filtre à air",
            pg_alias: "filtre-a-air",
            pg_img: "filtre-a-air.webp",
          },
        ],
        gammes_count: 1,
      },
      {
        mf_id: 9,
        mf_name: "Éclairage",
        gammes: [
          {
            pg_id: 259,
            pg_name: "Feu avant",
            pg_alias: "feu-avant",
            pg_img: "feu-avant.webp",
          },
        ],
        gammes_count: 1,
      },
      {
        mf_id: 5,
        mf_name: "Direction et liaison au sol",
        // La page ne rend d'abord que trois gammes par famille : la quatrième
        // part dans more_gammes, où le repère doit quand même la trouver.
        gammes: [
          {
            pg_id: 188,
            pg_name: "Ressort de suspension",
            pg_alias: "ressort-de-suspension",
            pg_img: "ressort-de-suspension.webp",
          },
          {
            pg_id: 2066,
            pg_name: "Rotule de direction",
            pg_alias: "rotule-de-direction",
          },
          { pg_id: 854, pg_name: "Amortisseur", pg_alias: "amortisseur" },
          {
            pg_id: 273,
            pg_name: "Bras de suspension",
            pg_alias: "bras-de-suspension",
          },
        ],
        gammes_count: 4,
      },
    ],
  },
};

const FAMILIES = mapFamiliesFromSplit(RAW_FAMILIES);
const CATALOG = mapFamiliesToCatalog(FAMILIES);

const LOADER_DATA = {
  families: FAMILIES,
  belowFold: Promise.resolve({
    brands: [{ id: 140, name: "Renault", slug: "renault" }],
    equipementiers: [],
    blogArticles: [
      {
        ba_title: "Changer un alternateur",
        ba_alias: "changer-un-alternateur",
        pg_alias: "alternateur",
        pg_name: "Alternateur",
      },
    ],
  }),
  faqs: Promise.resolve([]),
};

function LocationProbe() {
  const location = useLocation();
  return <p data-testid="location">{location.pathname + location.search}</p>;
}

const renderHero = (families = CATALOG) => {
  const Stub = createRoutesStub([
    { path: "/", Component: () => <HeroSection families={families} /> },
    { path: "/recherche", Component: LocationProbe },
  ]);
  return render(<Stub initialEntries={["/"]} />);
};

const renderHome = async () => {
  const Stub = createRoutesStub([
    { path: "/", Component: Homepage, loader: () => LOADER_DATA },
  ]);
  const view = render(<Stub initialEntries={["/"]} />);
  // Sections différées : constructeurs, conseils, pied de page.
  await waitFor(() => {
    const hrefs = screen
      .getAllByRole("link", { hidden: true })
      .map((link) => link.getAttribute("href"));
    expect(hrefs).toContain("/constructeurs/renault-140.html");
    expect(hrefs).toContain("/blog-pieces-auto/conseils/alternateur");
  });
  return view;
};

const hrefsNamed = (name: string | RegExp) =>
  screen
    .getAllByRole("link", { name, hidden: true })
    .map((link) => link.getAttribute("href"));

beforeEach(() => {
  vi.stubGlobal(
    "IntersectionObserver",
    class {
      observe() {}
      unobserve() {}
      disconnect() {}
    },
  );
});

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

describe("Accueil R0 : premier écran (role-matrix § R0, P55)", () => {
  it("porte un seul titre principal et l'invitation à choisir le véhicule", () => {
    renderHero();
    const titles = screen.getAllByRole("heading", { level: 1 });
    expect(titles).toHaveLength(1);
    // H1 indexé de l'accueil : inchangé tant que Marwane n'a pas tranché.
    expect(titles[0].textContent).toBe(
      "Trouvez la pièce compatible avec votre véhicule",
    );
    expect(
      screen.getByRole("heading", { level: 2, name: "Choisir mon véhicule" }),
    ).toBeTruthy();
  });

  it("mène au diagnostic par l'action principale et à l'entretien par le second accès", () => {
    renderHero();
    // jsdom n'applique pas les classes : le libellé court du téléphone et le
    // libellé complet sont lus ensemble.
    expect(hrefsNamed(/Comprendre un symptôme$/)).toEqual(["/diagnostic-auto"]);
    expect(hrefsNamed(/Vérifier mon entretien$/)).toEqual([
      "/diagnostic-auto?mode=entretien",
    ]);
  });

  it("envoie la recherche directe vers /recherche, espaces retirés", async () => {
    renderHero();
    const form = screen.getByRole("search");
    expect(form.getAttribute("action")).toBe("/recherche");
    expect(form.getAttribute("method")).toBe("get");
    fireEvent.change(screen.getByLabelText("Pièce ou référence"), {
      target: { value: "  filtre à air " },
    });
    fireEvent.submit(form);
    await waitFor(() =>
      expect(screen.getByTestId("location").textContent).toBe(
        "/recherche?q=filtre%20%C3%A0%20air",
      ),
    );
  });

  it("ne part pas en recherche sur une saisie vide", () => {
    renderHero();
    fireEvent.change(screen.getByLabelText("Pièce ou référence"), {
      target: { value: "   " },
    });
    fireEvent.submit(screen.getByRole("search"));
    expect(screen.queryByTestId("location")).toBeNull();
  });

  it("replie le sélecteur sur téléphone et l'ouvre au bouton", () => {
    renderHero();
    const toggle = screen.getByRole("button", { name: "Choisir mon véhicule" });
    const panel = document.getElementById("hero-vehicule");
    expect(toggle.getAttribute("aria-controls")).toBe("hero-vehicule");
    expect(toggle.getAttribute("aria-expanded")).toBe("false");
    expect(panel?.className).toContain("hidden lg:block");
    fireEvent.click(toggle);
    expect(toggle.getAttribute("aria-expanded")).toBe("true");
    expect(panel?.className).not.toContain("hidden");
  });
});

describe("Accueil R0 : véhicule en pièces", () => {
  it("relie chaque repère à la page R1 de la gamme, nom et adresse tirés du catalogue", () => {
    renderHero();
    const hero = document.getElementById("hero-v9") as HTMLElement;
    const partLinks = [
      ...new Map(
        within(hero)
          .getAllByRole("link", { hidden: true })
          .filter((link) => link.getAttribute("href")?.startsWith("/pieces/"))
          .map((link) => [link.getAttribute("href"), link.textContent]),
      ),
    ];
    // Quatre gammes présentes dans les données ; « Soufflet de Cardan » (193)
    // en est absente : son repère n'est pas rendu.
    expect(partLinks).toEqual([
      ["/pieces/feu-avant-259.html", "Feu avant"],
      ["/pieces/filtre-a-air-8.html", "Filtre à air"],
      ["/pieces/ressort-de-suspension-188.html", "Ressort de suspension"],
      ["/pieces/bras-de-suspension-273.html", "Bras de suspension"],
    ]);
    for (const [href] of partLinks) {
      expect(getPageRoleFromUrl(href as string)).toBe(PageRole.R1_ROUTER);
    }
  });

  it("annonce le nombre réel de familles et renvoie vers le catalogue", () => {
    renderHero();
    expect(hrefsNamed("Explorer les 3 familles de pièces")).toContain(
      "#catalogue",
    );
  });

  it("n'affiche aucun repère sans données de catalogue", () => {
    renderHero([]);
    const hero = document.getElementById("hero-v9") as HTMLElement;
    expect(
      within(hero)
        .getAllByRole("link", { hidden: true })
        .filter((link) => link.getAttribute("href")?.startsWith("/pieces/")),
    ).toEqual([]);
    expect(hero.querySelector("dialog")).toBeNull();
    expect(hrefsNamed("Explorer le catalogue")).toContain("#catalogue");
  });

  it("garde l'image fixe et dimensionnée (LCP, CLS)", () => {
    renderHero();
    const image = screen.getByAltText(
      "Silhouette d'une voiture composée de pièces détachées",
    );
    expect(image.getAttribute("width")).toBe("1280");
    expect(image.getAttribute("height")).toBe("512");
    expect(image.getAttribute("loading")).toBeNull();
    expect(image.getAttribute("srcset")).toContain("512w");
    expect(image.className).not.toMatch(/animate-|transition|opacity-0/);
    expect(image.parentElement?.className).toContain("aspect-[5/2]");
  });

  it("n'anime rien hors de motion-safe (P45)", () => {
    renderHero();
    const hero = document.getElementById("hero-v9") as HTMLElement;
    const classes = [...hero.querySelectorAll("[class]")].flatMap((el) =>
      (el.getAttribute("class") ?? "").split(/\s+/),
    );
    // Les transitions des boutons et champs partagés sont arrêtées par la règle
    // globale prefers-reduced-motion (app/styles/animations.css).
    const animated = classes.filter((c) => /(^|:)animate-/.test(c));
    expect(animated.length).toBeGreaterThan(0);
    expect(animated.filter((c) => !c.startsWith("motion-safe:"))).toEqual([]);
  });
});

describe("Accueil R0 : sections de la page (P45, P46, P55)", () => {
  const isForbidden = (href: string) => {
    const path = new URL(href, "https://www.automecanik.com").pathname;
    // L'outil de diagnostic n'est pas une page R5 (role-matrix § R0).
    if (path === "/diagnostic-auto") return false;
    return (
      [
        PageRole.R4_REFERENCE,
        PageRole.R5_DIAGNOSTIC,
        PageRole.R6_GUIDE_ACHAT,
      ].includes(getPageRoleFromUrl(path) as PageRole) ||
      isR6GuideAchatSurface(path)
    );
  };

  // Écart nommé à P55 : l'owner a demandé de garder ces deux liens (question 23,
  // 22 déc. 2026). Toute autre page R4, R5 ou R6 reste refusée.
  const KEPT_BY_OWNER = ["/blog-pieces-auto/guide-achat", "/reference-auto"];

  it("ne mène à aucune autre page R4, R5 ou R6 depuis le contenu de la page", async () => {
    await renderHome();
    // Le pied de page, commun au site, n'est pas modifié par ce mandat.
    const links = screen
      .getAllByRole("link", { hidden: true })
      .filter((link) => !link.closest("footer"))
      .map((link) => link.getAttribute("href") ?? "");
    expect(links.length).toBeGreaterThan(10);
    expect(links.filter(isForbidden).sort()).toEqual(KEPT_BY_OWNER);
  });

  it("reprend les cinq symptômes et les deux ressources dans les sections existantes", async () => {
    await renderHome();
    const hrefsIn = (list: HTMLElement) =>
      within(list)
        .getAllByRole("link")
        .map((link) => link.getAttribute("href"));
    const hero = document.getElementById("hero-v9") as HTMLElement;
    expect(
      hrefsIn(within(hero).getByRole("list", { name: "Symptômes courants" })),
    ).toEqual(
      [
        "bruit-freinage",
        "perte-puissance",
        "voyant-moteur",
        "surchauffe",
        "vibrations",
      ].map((symptome) => `/diagnostic-auto?symptome=${symptome}`),
    );
    const conseils = document.getElementById("conseils") as HTMLElement;
    expect(
      hrefsIn(
        within(conseils).getByRole("list", { name: "Autres ressources" }),
      ),
    ).toEqual(KEPT_BY_OWNER);
  });

  it("présente les conseils réels et les pages d'information avant commande", async () => {
    await renderHome();
    expect(hrefsNamed("Voir tous les conseils")).toEqual([
      "/blog-pieces-auto/conseils",
    ]);
    const conseils = document.getElementById("conseils") as HTMLElement;
    expect(
      within(conseils)
        .getByRole("link", { name: /Changer un alternateur/ })
        .getAttribute("href"),
    ).toBe("/blog-pieces-auto/conseils/alternateur");
    const avant = document.getElementById("avant-de-commander") as HTMLElement;
    expect(
      within(avant)
        .getAllByRole("link")
        .map((link) => link.getAttribute("href")),
    ).toEqual(["/legal/warranty", "/legal/faq", "/legal/shipping"]);
  });

  it("n'utilise ni couleur en dur ni texte sous 12 px dans les sections du mandat", async () => {
    await renderHome();
    const roots = ["hero-v9", "conseils", "avant-de-commander"].map(
      (id) => document.getElementById(id) as HTMLElement,
    );
    const classes = roots.flatMap((root) =>
      [root, ...root.querySelectorAll("[class]")].flatMap((el) =>
        (el.getAttribute("class") ?? "").split(/\s+/),
      ),
    );
    // Le sélecteur véhicule, partagé avec d'autres pages, n'est pas modifié ici.
    const selector = new Set(
      [
        ...(document
          .getElementById("hero-vehicule")
          ?.querySelectorAll("[data-nosnippet] [class], [data-nosnippet]") ??
          []),
      ].flatMap((el) => (el.getAttribute("class") ?? "").split(/\s+/)),
    );
    const own = classes.filter((c) => !selector.has(c));
    expect(
      own.filter((c) => /#[0-9a-f]{3,8}|rgba?\(|hsla?\(/i.test(c)),
    ).toEqual([]);
    const small = own.filter((c) => {
      const px = /text-\[(\d+(?:\.\d+)?)px\]/.exec(c);
      const rem = /text-\[(\d*\.?\d+)rem\]/.exec(c);
      return (
        (px && Number(px[1]) < 12) ||
        (rem && Number(rem[1]) * 16 < 12) ||
        /(^|:)text-(2xs|3xs)$/.test(c)
      );
    });
    expect(small).toEqual([]);
    expect(
      roots
        .flatMap((root) => [...root.querySelectorAll("[style]")])
        .filter((el) => !el.closest("[data-nosnippet]"))
        .map((el) => el.outerHTML.slice(0, 120)),
    ).toEqual([]);
  });
});

// La photo d'un conseil vient des familles : une lecture des familles plus lente
// que le délai du bas de page ne doit pas vider marques et conseils déjà reçus.
describe("Accueil R0 : données du bas de page", () => {
  const article = { pg_alias: "alternateur", title: "Changer un alternateur" };
  const load = (getHomepageFamilies: () => Promise<unknown>) => {
    const context = new RouterContextProvider();
    context.set(remixApplicationPortContext, {
      getHomepageFamilies,
      getHomepageBelowFold: async () => ({ blog_articles: [article] }),
    } as unknown as RemixApplicationPort);
    return loader({
      request: new Request("http://localhost/"),
      params: {},
      context,
    } as unknown as Parameters<typeof loader>[0]);
  };
  const belowFoldOf = async (result: Awaited<ReturnType<typeof load>>) =>
    ("data" in result ? result.data : result).belowFold;

  beforeEach(() => {
    vi.useFakeTimers();
    vi.stubGlobal(
      "fetch",
      vi.fn(async () => new Response("{}", { status: 503 })),
    );
  });
  afterEach(() => {
    vi.useRealTimers();
    vi.unstubAllGlobals();
  });

  it("garde les conseils, avec leur photo, quand les familles arrivent après le délai", async () => {
    const pending = load(
      () =>
        new Promise((resolve) =>
          setTimeout(
            () =>
              resolve({
                catalog: {
                  families: [
                    {
                      mf_id: 1,
                      mf_name: "Électrique",
                      gammes: [
                        {
                          pg_id: 4,
                          pg_name: "Alternateur",
                          pg_alias: "alternateur",
                          pg_img: "alternateur.webp",
                        },
                      ],
                    },
                  ],
                },
              }),
            4000,
          ),
        ),
    );
    await vi.advanceTimersByTimeAsync(4500);
    const belowFold = await belowFoldOf(await pending);
    expect(belowFold.blogArticles).toEqual([
      { ...article, pg_img: "alternateur.webp" },
    ]);
  });

  it("garde les conseils, sans photo, quand les familles échouent", async () => {
    const pending = load(() => Promise.reject(new Error("indisponible")));
    await vi.advanceTimersByTimeAsync(4500);
    const belowFold = await belowFoldOf(await pending);
    expect(belowFold.blogArticles).toEqual([article]);
  });
});
