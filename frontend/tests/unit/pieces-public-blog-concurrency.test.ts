// @vitest-environment node
import { afterEach, expect, it, vi } from "vitest";
import { fetchBlogArticleWithRelated } from "~/services/pieces/pieces-route.service";
import { type GammeData, type VehicleData } from "~/types/pieces-route.types";
afterEach(() => {
  vi.unstubAllGlobals();
});

it("shares only overlapping identical public chains, without retaining results or failures", async () => {
  const fetcher = vi.fn(async () => new Response("{}", { status: 404 }));
  vi.stubGlobal("fetch", fetcher);
  const read = (name = "Démarreur", alias = "demarreur") =>
    fetchBlogArticleWithRelated(
      { name, alias } as GammeData,
      {} as VehicleData,
    );
  const [a, b] = await Promise.all([
    read(),
    read(),
    read("Autre"),
    read("Démarreur", "autre"),
  ]);
  expect(fetcher).toHaveBeenCalledTimes(12);
  expect(a).toEqual(b);
  expect(a.relatedArticles).not.toBe(b.relatedArticles);
  await read();
  expect(fetcher).toHaveBeenCalledTimes(16);
});
