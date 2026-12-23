// @vitest-environment node
import { afterEach, beforeEach, expect, it, vi } from "vitest";
import { type searchBlog as SearchBlog } from "~/utils/blog-search.server";
let searchBlog: typeof SearchBlog;
beforeEach(async () => {
  vi.resetModules();
  ({ searchBlog } = await import("~/utils/blog-search.server"));
});

afterEach(() => {
  vi.unstubAllGlobals();
  vi.useRealTimers();
});
const request = new Request("http://localhost:3000/blog-pieces-auto");
const kit = {
  title: "Changer le kit d’embrayage",
  slug: "changer-kit",
  pg_alias: "kit-d-embrayage",
};
const advice = {
  success: true,
  data: {
    families: [
      {
        articles: [
          { title: "Contrôler le moteur", slug: "moteur", tags: ["embrayage"] },
          kit,
          kit,
        ],
      },
    ],
  },
};

it("classe le titre avant les tags, dédoublonne et utilise l'alias de gamme", async () => {
  const fetcher = vi.fn(async () => Response.json(advice));
  vi.stubGlobal("fetch", fetcher);
  const result = await searchBlog(request, "EMBRAYAGE", "advice");
  expect(fetcher).toHaveBeenCalledTimes(1);
  expect(result.results.map((r) => r.href)).toEqual([
    "/blog-pieces-auto/conseils/kit-d-embrayage",
    "/blog-pieces-auto/article/moteur",
  ]);
  expect(
    (await searchBlog(request, "kit d'embrayage", "advice")).results,
  ).toHaveLength(1);
});

it("accepte un filtre seul et retrouve une marque sans accent", async () => {
  vi.stubGlobal("fetch", async () =>
    Response.json({
      success: true,
      data: [{ marque_name: "Citroën", marque_alias: "CITROEN" }],
    }),
  );
  for (const query of ["", "citroen"]) {
    const { results } = await searchBlog(request, query, "constructeur");
    expect(results[0]?.href).toBe("/blog-pieces-auto/auto/citroen");
  }
});

it("conserve les guides et le glossaire quand les conseils et les marques sont indisponibles", async () => {
  vi.stubGlobal("fetch", async (url: string) => {
    if (url.includes("/guides?"))
      return Response.json({
        success: true,
        data: { guides: [{ title: "Alternateur", slug: "alternateur" }] },
      });
    if (url.endsWith("/reference"))
      return Response.json({
        references: [{ title: "Alternateur", slug: "alternateur" }],
      });
    return url.includes("brands")
      ? Response.json({ success: false })
      : new Response(null, { status: 503 });
  });
  const { results, unavailable } = await searchBlog(request, "alternateur");
  expect(unavailable).toEqual(["advice", "constructeur"]);
  expect(results.map((r) => r.href)).toEqual([
    "/blog-pieces-auto/guide-achat/alternateur",
    "/reference-auto/alternateur",
  ]);
});
it("distingue une absence réelle d'une panne et évite de tout afficher pour une ponctuation seule", async () => {
  vi.stubGlobal("fetch", async () => Response.json(advice));
  for (const query of ["introuvable", "?!"])
    expect(await searchBlog(request, query, "advice")).toEqual({
      results: [],
      unavailable: [],
    });
  vi.useFakeTimers();
  vi.advanceTimersByTime(121_000);
  vi.stubGlobal("fetch", async () => {
    throw new Error("offline");
  });
  expect(await searchBlog(request, "kit", "advice")).toEqual({
    results: [],
    unavailable: ["advice"],
  });
});

it("mutualise les appels concurrents et expire le cache des conseils", async () => {
  vi.useFakeTimers();
  const fetcher = vi.fn(async () => Response.json(advice));
  vi.stubGlobal("fetch", fetcher);
  await Promise.all(
    ["kit", "embrayage", "moteur"].map((q) => searchBlog(request, q, "advice")),
  );
  expect(fetcher).toHaveBeenCalledTimes(1);
  vi.advanceTimersByTime(121_000);
  await searchBlog(request, "kit", "advice");
  expect(fetcher).toHaveBeenCalledTimes(2);
});
it("retente la lecture après une panne et résout uniquement les liens reconnus", async () => {
  const fetcher = vi
    .fn()
    .mockResolvedValueOnce(new Response(null, { status: 503 }))
    .mockResolvedValueOnce(Response.json(advice));
  vi.stubGlobal("fetch", fetcher);
  const { blogCards } = await import("~/utils/blog-search.server");
  expect((await searchBlog(request, "kit", "advice")).unavailable).toEqual([
    "advice",
  ]);
  const cards = await blogCards();
  const item = {
    ...kit,
    id: "1",
    type: "advice" as const,
    excerpt: "",
    viewsCount: 1,
    readingTime: 1,
    publishedAt: "2026-01-01",
  };
  expect(cards([item])[0].canonicalUrl).toBe(
    "https://www.automecanik.com/blog-pieces-auto/conseils/kit-d-embrayage",
  );
  expect(
    cards([{ ...item, slug: "inconnu", canonicalUrl: "/ancien" }])[0]
      .canonicalUrl,
  ).toBe("/ancien");
});

it("relie la photo de catalogue à la gamme exacte et conserve son vrai nom", async () => {
  const image = "/img/uploads/articles/gammes-produits/catalogue/kit.webp";
  vi.stubGlobal("fetch", async () =>
    Response.json({
      success: true,
      data: { families: [{ articles: [{ ...kit, featuredImage: image }] }] },
    }),
  );
  const { cataloguePhotos } = await import("~/utils/blog-search.server");
  const photos = await cataloguePhotos();
  expect(photos.get("kit-d-embrayage")).toBe(image);
  expect(photos.has("kit-embrayage")).toBe(false);
});

it("réutilise l’index des guides de la rubrique sans recharger les articles", async () => {
  const { indexLoadedGuides } = await import("~/utils/blog-search.server");
  const fetcher = vi.fn();
  vi.stubGlobal("fetch", fetcher);
  indexLoadedGuides({
    success: true,
    data: {
      guides: [
        { slug: "alternateur", title: "Alternateur", content: "champ exclu" },
      ],
    },
  });
  indexLoadedGuides({ success: false });
  const out = await searchBlog(request, "alternateur", "guide");
  expect(fetcher).not.toHaveBeenCalled();
  expect(out.results).toEqual([
    {
      title: "Alternateur",
      href: "/blog-pieces-auto/guide-achat/alternateur",
      type: "guide",
    },
  ]);
});

it("ne remplace pas un index complet par une seule page de guides", async () => {
  const { indexLoadedGuides } = await import("~/utils/blog-search.server");
  const first = { slug: "moteur", title: "Moteur" };
  const second = {
    slug: "joint-spi",
    title: "Joint d’étanchéité",
    tags: ["moteur"],
  };
  indexLoadedGuides({
    success: true,
    data: { guides: [first, second], page: 1, total: 2 },
  });
  indexLoadedGuides({
    success: true,
    data: { guides: [first], page: 1, total: 2 },
  });
  indexLoadedGuides({
    success: true,
    data: { guides: [first], page: 2, total: 1 },
  });
  const fetcher = vi.fn();
  vi.stubGlobal("fetch", fetcher);
  const matches = await searchBlog(request, "moteur", "guide");
  expect(matches.results.map((x) => x.title)).toEqual([
    "Moteur",
    "Joint d’étanchéité",
  ]);
  expect((await searchBlog(request, "ETANCHEITE", "guide")).results).toEqual(
    matches.results.slice(1),
  );
  expect(fetcher).not.toHaveBeenCalled();
});
