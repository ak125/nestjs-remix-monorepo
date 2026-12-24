// Page constructeur (R7), maquette V4.2 : textes, liens et données structurées.
import { renderToStaticMarkup } from "react-dom/server";
import { createMemoryRouter, RouterProvider } from "react-router";
import { describe, expect, it } from "vitest";

import {
  brandDisplayName,
  buildBrandPageContent,
  type FeaturedModel,
  frenchSpaces,
  partFamily,
  type R7Block,
} from "~/components/constructeurs/brand-page-content";
import { BrandPage } from "~/components/constructeurs/BrandPage";
import { meta } from "~/routes/constructeurs.$brand[.]html";
import renault from "./fixtures/r7-renault-v42.json";

const OLD_BLOCKS: R7Block[] = [
  {
    id: "R7_S7_COMPATIBILITY",
    renderedText: "**Étape 2** : puissance (carte grise, champ D.2).",
  },
  {
    id: "R7_S8_SAFE_TABLE",
    renderedText: "| Filtre à huile | 15 000 - 20 000 km |",
  },
  {
    id: "R7_S9_FAQ",
    renderedText:
      "**Question une ?**\nRéponse une.\n\n**Question deux ?**\nRéponse deux.",
  },
];

const gamme = (pg_id: number, pg_name: string, pg_alias: string) => ({
  pg_id,
  pg_name,
  pg_alias,
  pg_img: `${pg_alias}.webp`,
});
const page = (blocks: R7Block[], vehicles = true) => ({
  brand: {
    marque_id: 140,
    marque_name: "RENAULT",
    marque_alias: "renault",
    marque_logo: "logo.webp",
  },
  seo: {
    title: "Titre servi",
    description: "Description servie",
    robots: "index, follow",
    canonical: "https://www.automecanik.com/constructeurs/renault-140.html",
  },
  popular_gammes: [
    gamme(2, "Démarreur", "demarreur"),
    gamme(7, "Filtre à huile", "filtre-a-huile"),
    gamme(82, "Disque de frein", "disque-de-frein"),
  ],
  popular_parts: [
    {
      ...gamme(83, "Flexible de frein", "flexible-de-frein"),
      modele_name: "CLIO II",
      type_name: "1.5 dCi",
      part_url:
        "/pieces/flexible-de-frein-83/renault-140/clio-ii-140003/1-5-dci-29998.html",
    },
  ],
  popular_vehicles: vehicles
    ? [
        {
          modele_id: 140003,
          modele_name: "CLIO II",
          type_name: "1.2",
          type_power_ps: 58,
          type_fuel: "Essence",
          type_year_from: 1998,
          type_year_to: 2010,
          image_url: "https://example.test/no.webp",
          vehicle_url:
            "/constructeurs/renault-140/clio-ii-140003/1-2-9040.html",
        },
      ]
    : [],
  related_brands: [
    { marque_id: 47, marque_name: "DACIA", marque_alias: "dacia" },
  ],
  r7Content: { rendered_json: { blocks } },
});

function render(
  blocks: R7Block[],
  vehicles = true,
  featured: FeaturedModel[] = [],
) {
  const data = page(blocks, vehicles) as any;
  const router = createMemoryRouter([
    {
      path: "/",
      element: (
        <BrandPage
          brand={data.brand}
          content={buildBrandPageContent(
            data.brand.marque_name,
            blocks,
            featured,
          )}
          gammes={data.popular_gammes}
          parts={data.popular_parts}
          vehicles={data.popular_vehicles}
          relatedBrands={data.related_brands}
          vehicleBrands={[data.brand]}
        />
      ),
    },
  ]);
  const html = renderToStaticMarkup(<RouterProvider router={router} />);
  const doc = new DOMParser().parseFromString(html, "text/html");
  const raw = doc.body.textContent ?? "";
  // `text` compare les mots ; `raw` garde les espaces insécables.
  return { doc, raw, text: raw.replace(/\u{a0}/gu, " ") };
}

const graph = (blocks: R7Block[]) => {
  const tags = meta({
    loaderData: page(blocks),
    location: { pathname: "/constructeurs/renault-140.html" },
  } as any) as any[];
  return {
    tags,
    graph: tags.find((t) => t["script:ld+json"])["script:ld+json"]["@graph"],
  };
};

describe("page constructeur V4.2", () => {
  it("garde le H1 servi et tous les liens dans le HTML initial", () => {
    const { doc } = render([]);
    expect(doc.querySelectorAll("h1")).toHaveLength(1);
    expect(doc.querySelector("h1")?.textContent).toBe(
      "Catalogue pièces auto RENAULT",
    );
    const logo = doc.querySelector('img[alt="Logo RENAULT"]');
    expect(logo?.getAttribute("src")).toBe("logo.webp");
    const hrefs = [...doc.querySelectorAll("a")].map((a) =>
      a.getAttribute("href"),
    );
    for (const href of [
      "/pieces/demarreur-2.html",
      "/pieces/flexible-de-frein-83.html",
      "/pieces/plaquette-de-frein-402.html",
      "/pieces/flexible-de-frein-83/renault-140/clio-ii-140003/1-5-dci-29998.html",
      "/constructeurs/renault-140/clio-ii-140003/1-2-9040.html",
      "/constructeurs/dacia-47.html",
      "/diagnostic-auto",
    ])
      expect(hrefs).toContain(href);
  });

  it("ouvre le sélecteur de véhicule dans le premier rendu, avant la recherche", () => {
    for (const blocks of [[], renault.blocks as R7Block[]]) {
      const { doc } = render(blocks);
      const area = doc.querySelector("#votre-vehicule")!;
      const labels = [...area.querySelectorAll("label")].map((l) => [
        l.textContent?.trim(),
        doc.getElementById(l.htmlFor)?.tagName,
      ]);
      expect(labels).toEqual([
        ["Marque", "SELECT"],
        ["Année", "SELECT"],
        ["Modèle", "SELECT"],
        ["Motorisation", "SELECT"],
      ]);
      expect(
        area.querySelector("#brand-v2 option[selected]")?.textContent,
      ).toContain("RENAULT");
      // Ni volet, ni panneau masqué, ni bouton qui l'ouvrirait.
      expect(area.closest("details, [hidden], .hidden")).toBeNull();
      expect(doc.body.innerHTML).not.toMatch(/<button[^>]*>\s*Choisir ma/);
      // Un seul sélecteur, juste après le H1 et avant la recherche.
      expect(doc.querySelectorAll("#year-v2")).toHaveLength(1);
      const order = [...doc.querySelectorAll("h1, #year-v2, form")].map(
        (e) => e.tagName,
      );
      expect(order.slice(0, 3)).toEqual(["H1", "SELECT", "FORM"]);
      // Sans JavaScript, chaque renvoi vers le sélecteur reste un lien.
      expect(
        doc.querySelectorAll('a[href="#votre-vehicule"]').length,
      ).toBeGreaterThanOrEqual(3);
    }
  });

  it("montre les motorisations sans clic, avec leurs caractéristiques", () => {
    const { doc, text } = render([]);
    const link = doc.querySelector(
      'section[aria-labelledby="r7-motorisations"] a',
    )!;
    expect(link.getAttribute("href")).toBe(
      "/constructeurs/renault-140/clio-ii-140003/1-2-9040.html",
    );
    expect(link.textContent).toBe("CLIO II 1.2 58 ch · Essence · 1998-2010");
    expect(link.closest("details, [hidden], .hidden")).toBeNull();
    // Pas de photo au catalogue : pas d'image de remplacement.
    expect(link.querySelector("img")).toBeNull();
    expect(text.split("Pièces par motorisation")).toHaveLength(2);
    expect(render([], false).text).not.toContain("Pièces par motorisation");
  });

  it("n'affiche ni les kilométrages ni le champ D.2 des anciens blocs", () => {
    const { text } = render(OLD_BLOCKS);
    expect(text).not.toMatch(/\d\s?km|D\.2/);
    expect(text).toContain("P.2 la puissance en kilowatts");
    expect(text).toContain("Question deux ?");
  });

  it("montre les autres constructeurs sans clic", () => {
    const link = render([]).doc.querySelector(
      'a[href="/constructeurs/dacia-47.html"]',
    );
    expect(link?.textContent).toBe("Pièces DACIA");
    expect(link?.closest("details, [hidden], .hidden")).toBeNull();
  });

  it("reste complète sans photo, sans texte propre et sans véhicule", () => {
    const { doc, text } = render([], false);
    expect(text).toContain("Où trouver les pièces de votre Renault ?");
    expect(text).not.toContain("Choisissez votre Renault");
    expect(text).not.toContain("Crédits photographiques");
    expect(doc.querySelectorAll("details").length).toBeGreaterThan(3);
  });

  it("affiche les textes, les photos et les crédits fournis par les données", () => {
    const { doc, text } = render(renault.blocks as R7Block[]);
    expect(text).toContain("distinguez la Clio II de la Clio III");
    expect(text).toContain("Où lire la puissance de ma Renault ?");
    for (const author of [
      "M 93",
      "Herranderssvensson",
      "Alexander Migl",
      "Johann H. Addicks",
    ])
      expect(text).toContain(author);
    expect(doc.querySelector('img[alt^="Renault Kangoo III"]')).not.toBeNull();
  });

  it.each([
    ["textes communs", OLD_BLOCKS],
    ["textes Renault", renault.blocks as R7Block[]],
  ])("balise exactement la FAQ et le guide affichés : %s", (_, blocks) => {
    const { graph: nodes, tags } = graph(blocks);
    const { doc } = render(blocks);
    const summaries = [...doc.querySelectorAll("summary")].map((s) =>
      s.firstChild?.textContent?.trim(),
    );
    const faq = nodes.find((n: any) => n["@type"] === "FAQPage").mainEntity;
    expect(faq.map((q: any) => q.name)).toEqual(summaries.slice(0, faq.length));
    const steps = nodes.find((n: any) => n["@type"] === "HowTo").step;
    expect(steps.map((s: any) => s.name)).toEqual(
      [...doc.querySelectorAll("ol h3")].map((h) => h.textContent),
    );
    expect(tags).toContainEqual({ title: "Titre servi" });
    expect(nodes.map((n: any) => n["@type"])).toEqual([
      "BreadcrumbList",
      "Organization",
      "CollectionPage",
      "ItemList",
      "ItemList",
      "FAQPage",
      "HowTo",
    ]);
  });

  it("affiche les modèles retenus avec leur image du catalogue, sans crédit", () => {
    const featured = [
      [128014, "206"],
      [128018, "207"],
      [128035, "307"],
      [128040, "308 I"],
    ].map(([id, name]) => ({
      modele_id: Number(id),
      modele_name: String(name),
      image_url: `/img/uploads/constructeurs-automobiles/marques-modeles/peugeot/${name}.webp`,
    }));
    const cards = (list: FeaturedModel[]) =>
      [
        ...render([], true, list).doc.querySelectorAll(
          'section[aria-labelledby="r7-modeles"] li',
        ),
      ].map((li) => li.textContent?.trim());
    expect(cards(featured)).toEqual(["206", "207", "307", "308 I"]);
    expect(cards([])).toEqual(["CLIO II"]);
    const { doc, text } = render([], true, featured);
    expect(doc.querySelector('img[alt="Renault 206"]')).not.toBeNull();
    expect(text).not.toContain("Crédits photographiques");
  });

  it("préfère les photos créditées aux modèles retenus", () => {
    const { doc } = render(renault.blocks as R7Block[], true, [
      { modele_id: 1, modele_name: "Autre", image_url: "/img/uploads/a.webp" },
    ]);
    expect(doc.querySelector('img[alt="Renault Autre"]')).toBeNull();
  });

  it("met les espaces insécables à l'affichage seulement", () => {
    expect(frenchSpaces("Qui ? « SW » : oui ; non !")).toBe(
      "Qui\u{a0}? «\u{a0}SW\u{a0}»\u{a0}: oui\u{a0}; non\u{a0}!",
    );
    expect(frenchSpaces("https://a.test/b?c=1 à 10:30")).toBe(
      "https://a.test/b?c=1 à 10:30",
    );
    const before = JSON.stringify(renault.blocks);
    for (const blocks of [[], OLD_BLOCKS, renault.blocks as R7Block[]])
      expect(render(blocks).raw).not.toMatch(/ [?:;!»]|« /);
    expect(JSON.stringify(renault.blocks)).toBe(before);
  });

  it("écrit la marque et range les gammes par famille", () => {
    expect(brandDisplayName("LAND ROVER")).toBe("Land Rover");
    expect(brandDisplayName("BMW")).toBe("BMW");
    expect(brandDisplayName("CITROËN")).toBe("Citroën");
    expect(partFamily("filtre-a-huile")).toBe("Filtres");
    expect(partFamily("butee-d-embrayage")).toBe("Transmission");
    expect(partFamily("demarreur")).toBe("Moteur et électricité");
  });
});
