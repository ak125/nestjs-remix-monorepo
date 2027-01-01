import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { renderToStaticMarkup } from "react-dom/server";
import { MemoryRouter } from "react-router";
import { describe, expect, it } from "vitest";
import { BlogPiecesAutoNavigation } from "~/components/blog/BlogPiecesAutoNavigation";

const read = (path: string) =>
  readFileSync(resolve(__dirname, "../../app", path), "utf8");

describe("barre « Pièces Auto » et arrivée depuis le sommaire", () => {
  it("n'est collée qu'à partir de 1024 px", () => {
    const html = renderToStaticMarkup(
      <MemoryRouter
        initialEntries={["/blog-pieces-auto/conseils/filtre-a-air"]}
      >
        <BlogPiecesAutoNavigation />
      </MemoryRouter>,
    );
    const nav = /<nav[^>]*>/.exec(html)?.[0] ?? "";
    const classes = (/class="([^"]*)"/.exec(nav)?.[1] ?? "").split(" ");
    expect(nav).toContain("data-blog-navigation");
    expect(classes).toContain("lg:sticky");
    expect(classes).not.toContain("sticky");
  });

  it("fait arriver les ancres sous la barre du site, puis sous « Pièces Auto » dès 1024 px", () => {
    expect(read("global.css")).toMatch(
      /html:has\(\[data-blog-navigation\]\) \{\s*scroll-padding-top: 2rem;\s*\}\s*@media \(min-width: 64rem\) \{\s*html:has\(\[data-blog-navigation\]\) \{\s*scroll-padding-top: 6rem;/,
    );
  });

  it.each([
    "routes/blog-pieces-auto.guide-achat._index.tsx",
    "routes/reference-auto._index.tsx",
    "routes/blog-pieces-auto.auto.$marque.$modele.tsx",
    "routes/blog-pieces-auto.auto.$marque.index.tsx",
  ])("%s ne colle pas sa propre barre de filtres sur téléphone", (route) => {
    expect(read(route)).not.toMatch(
      /<section[^>]*className="(?:[^"]* )?sticky /,
    );
  });
});
