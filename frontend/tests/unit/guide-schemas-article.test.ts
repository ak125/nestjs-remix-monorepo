import { describe, expect, it } from "vitest";

import { buildGuideSchemas } from "~/components/guide/guide-schemas";

const URL =
  "https://www.automecanik.com/blog-pieces-auto/conseils/filtre-a-huile";

const article = (over: Record<string, unknown> = {}) =>
  buildGuideSchemas(
    {
      title: "Filtre à huile",
      meta_description: "Guide",
      publishedAt: "2024-06-18T10:00:00Z",
      keywords: [],
      pg_alias: "filtre-a-huile",
      ...over,
    },
    null,
    URL,
  ).articleSchema as Record<string, unknown> & { image: { url: string } };

describe("buildGuideSchemas — Article", () => {
  it("rend les dates de la base au format ISO 8601", () => {
    const schema = article({ updatedAt: "2026-02-17 22:27:42.373644+00" });
    expect(schema.datePublished).toBe("2024-06-18T10:00:00.000Z");
    expect(schema.dateModified).toBe("2026-02-17T22:27:42.373Z");
  });

  it("donne une image absolue, hors de /img/ que robots.txt interdit", () => {
    const { image } = article({
      featuredImage:
        "/img/uploads/articles/gammes-produits/catalogue/filtre-a-huile.webp",
    });
    expect(image.url).toMatch(/^https:\/\/www\.automecanik\.com\/imgproxy\//);
    expect(article().image.url).toBe(
      "https://www.automecanik.com/images/og/blog-conseil.webp",
    );
  });

  it("ne renvoie plus vers /pieces/<alias> sans numéro, qui répond 410", () => {
    expect(JSON.stringify(article())).not.toContain(
      "automecanik.com/pieces/filtre-a-huile",
    );
  });
});
