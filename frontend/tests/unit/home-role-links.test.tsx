import { cleanup, render, screen, waitFor } from "@testing-library/react";
import { createRoutesStub } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import Homepage from "~/routes/_index";
import {
  getPageRoleFromUrl,
  isR6GuideAchatSurface,
  PageRole,
} from "../../../backend/src/modules/seo/types/page-role.types";

// Mandat IS, principe P55 (.claude/governance/journal-des-principes.md) et
// .spec/00-canon/role-matrix.md § R0 : l'accueil ne mène à aucune page R4, R5
// ni R6 (guide d'achat). On rend la page entière, pied de page compris, et on
// classe ses liens avec le classifieur du backend : aucune règle recopiée ici.

// L'outil de diagnostic n'est pas une page R5 (role-matrix § R0 : « outil =
// /diagnostic-auto, pas un role »). Seul ce chemin exact passe : une fiche
// /diagnostic-auto/<slug> reste interdite.
const DIAGNOSTIC_TOOL = "/diagnostic-auto";

const FORBIDDEN_ROLES: Array<PageRole | null> = [
  PageRole.R4_REFERENCE,
  PageRole.R5_DIAGNOSTIC,
  PageRole.R6_GUIDE_ACHAT,
];

const pathOf = (href: string) =>
  new URL(href, "https://www.automecanik.com").pathname;

const isForbidden = (href: string) => {
  const path = pathOf(href);
  if (path === DIAGNOSTIC_TOOL) return false;
  return (
    FORBIDDEN_ROLES.includes(getPageRoleFromUrl(path)) ||
    isR6GuideAchatSurface(path)
  );
};

const LOADER_DATA = {
  families: [
    {
      mf_id: 2,
      mf_name: "Système de freinage",
      gammes: [
        {
          pg_id: 402,
          pg_name: "Plaquette de frein",
          pg_alias: "plaquette-de-frein",
          pg_img: "plaquette-de-frein.webp",
        },
      ],
    },
  ],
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

const renderedLinks = async () => {
  const Stub = createRoutesStub([
    { path: "/", Component: Homepage, loader: () => LOADER_DATA },
  ]);
  render(<Stub initialEntries={["/"]} />);
  // Sections différées : constructeurs, blog, pied de page.
  await waitFor(() => {
    const hrefs = screen
      .getAllByRole("link", { hidden: true })
      .map((link) => link.getAttribute("href"));
    expect(hrefs).toContain("/constructeurs/renault-140.html");
    expect(hrefs).toContain("/plan-du-site");
  });
  return screen.getAllByRole("link", { hidden: true }).map((link) => ({
    text: link.textContent ?? "",
    href: link.getAttribute("href") ?? "",
  }));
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
});

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

describe("Accueil R0 : destinations des liens rendus (P55)", () => {
  it("ne mène à aucune page R4, R5 ou R6", async () => {
    const links = await renderedLinks();
    expect(links.filter(({ href }) => isForbidden(href))).toEqual([]);
  });

  it("mène aux conseils R3 et à la recherche depuis les anciens accès guide d'achat et référence", async () => {
    const links = await renderedLinks();
    const hrefsOf = (label: string) => [
      ...new Set(
        links.filter(({ text }) => text.startsWith(label)).map((l) => l.href),
      ),
    ];
    expect(hrefsOf("Guides & conseils")).toEqual([
      "/blog-pieces-auto/conseils",
    ]);
    expect(hrefsOf("Guides d'achat")).toEqual(["/blog-pieces-auto/conseils"]);
    expect(hrefsOf("Réf. techniques")).toEqual(["/recherche"]);
  });

  it("n'annonce pas de durée de diagnostic sans preuve", async () => {
    await renderedLinks();
    expect(document.body.textContent).toContain("Décrivez vos symptômes");
    expect(document.body.textContent).not.toContain("2 min");
  });

  it.each([
    ["/reference-auto", true],
    ["/blog-pieces-auto/glossaire", true],
    ["/diagnostic-auto/bruit-freinage", true],
    ["/blog-pieces-auto/guide-achat", true],
    ["/blog-pieces-auto/guide-achat/filtre-a-air", true],
    ["/diagnostic-auto", false],
    ["/diagnostic-auto?symptome=vibrations", false],
    ["/blog-pieces-auto/conseils", false],
    ["/recherche", false],
  ])("classe %s interdit = %s", (href, expected) => {
    expect(isForbidden(href)).toBe(expected);
  });
});
