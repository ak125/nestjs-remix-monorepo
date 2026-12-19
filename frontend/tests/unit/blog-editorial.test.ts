import { describe, expect, it } from "vitest";
import entries from "../../app/utils/blog-editorial.json";
import {
  cardCopy,
  editorialPage,
  guidePhoto,
} from "../../app/utils/blog-editorial.server";

const catalog = "/img/uploads/articles/gammes-produits/catalogue/";
describe("Révision éditoriale du blog", () => {
  it("distingue les intentions de recherche et les introductions", () => {
    const items = [
      ...Object.values(entries.advice),
      ...Object.values(entries.guide),
    ];
    expect(items.length).toBeGreaterThanOrEqual(309);
    for (const key of ["title", "description"] as const) {
      const values = items.map((x) => x[key].trim());
      expect(new Set(values).size).toBe(items.length);
      expect(
        values.every(
          (x) => x && !/guide (?:complet )?\[?2026|\[2026\]/i.test(x),
        ),
      ).toBe(true);
    }
  });
  it("sépare le conseil du choix de pièce et respecte les modifications du CMS", () => {
    const key = "filtre-a-huile";
    const a = entries.advice[key],
      g = entries.guide[key];
    expect(cardCopy("advice", key, a.source)).toEqual({
      title: a.title,
      excerpt: a.description,
    });
    expect(cardCopy("guide", key, g.source).title).toBe(g.title);
    const page = {
      pg_alias: key,
      title: "Titre corrigé",
      metaTitle: "Autre titre",
      metaDescription: "Description mise à jour",
    };
    expect(cardCopy("guide", key, page.title)).toEqual({ title: page.title });
    expect(editorialPage("advice", page)).toMatchObject({
      ...page,
      heading: page.title,
    });
    expect(cardCopy("guide", "constructor", page.title)).toEqual({
      title: page.title,
    });
  });
  it.each([
    "galet-tendeur-de-courroie-de-distribution",
    "galet-enrouleur-de-courroie-de-distribution",
    "poulie-d-alternateur",
    "barre-de-direction",
    "soufflet-de-direction",
    "biellette-de-barre-stabilisatrice",
  ])("rétablit uniquement la photo obsolète de %s", (slug) => {
    const file = (entries.guide as Record<string, { missingPhoto?: string }>)[
      slug
    ].missingPhoto;
    expect(file).toBeTruthy();
    expect(guidePhoto(slug, catalog + file)).toBe(catalog + slug + ".webp");
    expect(guidePhoto(slug, "/photo.webp")).toBe("/photo.webp");
  });
});

it("résout les photos produit même pour le guide historique sans visuel", () => {
  expect(guidePhoto("batterie", null)).toBe(
    "/img/rack-images/440/U540L03BA.JPG",
  );
  expect(
    guidePhoto("serrure-de-porte", catalog + "serrure-de-porte.webp"),
  ).toBe("/img/rack-images/101/17016_1.JPG");
  expect(guidePhoto("batterie", "/nouvelle.webp")).toBe("/nouvelle.webp");
  expect(guidePhoto("inconnu", catalog + "no.webp")).toBeNull();
});
