import { cleanup, render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { afterEach, describe, expect, it } from "vitest";

import { RelatedArticlesSidebar } from "~/components/blog/RelatedArticlesSidebar";

afterEach(cleanup);

const article = (id: string, featuredImage: string | null) => ({
  id,
  title: `Article ${id}`,
  slug: id,
  pg_alias: id,
  excerpt: "Extrait",
  featuredImage,
  viewsCount: 10,
  updatedAt: "2026-02-17",
});

describe("RelatedArticlesSidebar", () => {
  it("n'affiche une vignette que si l'article a une image", () => {
    const { container } = render(
      <MemoryRouter>
        <RelatedArticlesSidebar
          articles={[article("a", "/img/a.webp"), article("b", null)]}
        />
      </MemoryRouter>,
    );
    expect(screen.getAllByRole("link")).toHaveLength(2);
    expect(container.querySelectorAll("img")).toHaveLength(1);
    expect(container.querySelector(".w-20:not(img)")).toBeNull();
  });
});
