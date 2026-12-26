import { cleanup, render, screen } from "@testing-library/react";
import { renderToString } from "react-dom/server";
import { MemoryRouter } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";

import ContactLink from "~/components/layout/ContactLink";

vi.mock("~/hooks/useRootData", () => ({ useRootCart: () => null }));

const NAME = "Nous écrire : formulaire de contact";

const page = (docked: boolean, path = "/") => (
  <MemoryRouter initialEntries={[path]}>
    <ContactLink docked={docked} />
  </MemoryRouter>
);

afterEach(cleanup);

describe("Lien permanent vers le formulaire de contact", () => {
  it.each([true, false])(
    "est un lien vers /contact, présent dès le rendu serveur (docked=%s)",
    (docked) => {
      const html = new DOMParser().parseFromString(
        renderToString(page(docked)),
        "text/html",
      );
      const link = html.querySelector("a");
      expect(link?.getAttribute("href")).toBe("/contact");
      expect(link?.getAttribute("aria-label")).toBe(NAME);
      expect(link?.textContent).toBe("Contact");
      expect(html.querySelector("button")).toBeNull();
    },
  );

  it("prend la place réservée de 44 px dans la barre du bas, sans réserve à lui", () => {
    const { container } = render(page(true));
    const classes = screen.getByRole("link", { name: NAME }).classList;
    for (const c of ["docked-action", "w-11", "right-0", "bottom-0"])
      expect(classes.contains(c)).toBe(true);
    expect(container.querySelector(".h-15")).toBeNull();
  });

  it("forme sa propre barre et réserve sa place sur une page sans BottomNav", () => {
    const { container } = render(page(false));
    const bar = screen.getByRole("link", { name: NAME });
    expect(bar.className).toContain("inset-x-0 bottom-0");
    expect(bar.className).toContain("min-h-15");
    expect(bar.className).toContain("bg-white");
    const space = container.querySelector("[aria-hidden].h-15");
    expect(space?.className).toContain("lg:hidden");
  });

  it("signale la page courante sur /contact seulement", () => {
    render(page(true, "/contact"));
    const current = () => screen.getByRole("link", { name: NAME });
    expect(current().getAttribute("aria-current")).toBe("page");
    cleanup();
    render(page(true, "/pieces/filtre-a-huile-7.html"));
    expect(current().getAttribute("aria-current")).toBeNull();
  });
});
