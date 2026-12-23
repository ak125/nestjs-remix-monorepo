import {
  cleanup,
  fireEvent,
  render,
  screen,
  within,
} from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { afterEach, expect, it } from "vitest";
import { BlogFAQ } from "~/components/blog/BlogFAQ";
import { BlogInternalLinks } from "~/components/blog/BlogInternalLinks";
import { ContentTabs } from "~/components/blog/ContentTabs";
import { IntentHero } from "~/components/blog/IntentHero";
import { ThemeExplorer } from "~/components/blog/ThemeExplorer";

afterEach(cleanup);
const links = () =>
  screen.getAllByRole("link").map((link) => link.getAttribute("href"));
it("propose dix thèmes distincts et les alias publiés dans les liens et la FAQ", () => {
  render(
    <MemoryRouter>
      <ThemeExplorer />
    </MemoryRouter>,
  );
  expect(new Set(links()).size).toBe(10);
  expect(links()).toEqual(
    expect.arrayContaining(
      [
        "kit-d-embrayage",
        "cardan",
        "compresseur-de-climatisation",
        "pompe-de-direction-assistee",
        "fap",
      ].map((slug) => "/blog-pieces-auto/conseils/" + slug),
    ),
  );
  cleanup();
  render(
    <MemoryRouter>
      <BlogInternalLinks />
      <BlogFAQ />
    </MemoryRouter>,
  );
  fireEvent.click(screen.getByRole("button", { name: /embrayage qui patine/ }));
  expect(
    screen
      .getByRole("link", { name: "Guide embrayage complet" })
      .getAttribute("href"),
  ).toBe("/blog-pieces-auto/conseils/kit-d-embrayage");
  expect(links().join(" ")).not.toMatch(
    /\/(kit-embrayage|volant-moteur|filtre-a-particules)\b/,
  );
});
it("sépare diagnostic, réparation et achat", () => {
  render(
    <MemoryRouter>
      <IntentHero />
    </MemoryRouter>,
  );
  expect(links()).toEqual(
    expect.arrayContaining([
      "/diagnostic-auto",
      "/blog-pieces-auto/conseils?type=HOWTO",
      "/blog-pieces-auto/guide-achat",
    ]),
  );
});
it("ouvre les quatre rubriques existantes dans l'onglet Catégories", () => {
  render(
    <MemoryRouter>
      <ContentTabs filteredArticles={[]} recentArticles={[]} />
    </MemoryRouter>,
  );
  fireEvent.mouseDown(screen.getByRole("tab", { name: /Catégories/ }), {
    button: 0,
    ctrlKey: false,
  });
  const panel = screen.getByRole("tabpanel", { name: /Catégories/ });
  expect(
    within(panel)
      .getAllByRole("link")
      .map((link) => link.getAttribute("href"))
      .sort(),
  ).toEqual([
    "/blog-pieces-auto/auto",
    "/blog-pieces-auto/conseils",
    "/blog-pieces-auto/guide-achat",
    "/reference-auto",
  ]);
});
