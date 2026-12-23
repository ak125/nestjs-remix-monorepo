/**
 * @vitest-environment jsdom
 *
 * /aide et /unauthorized affichent les coordonnées de SITE_CONFIG,
 * comme /contact, et plus aucune valeur d'exemple.
 */
import { cleanup, render, screen } from "@testing-library/react";
import { createMemoryRouter, RouterProvider } from "react-router";
import { afterEach, describe, expect, it } from "vitest";
import { SITE_CONFIG } from "~/config/site";
import Aide from "~/routes/_public+/aide";
import Unauthorized from "~/routes/unauthorized";

const { phone, email } = SITE_CONFIG.contact;

const pages = [
  { path: "/aide", Page: Aide },
  { path: "/unauthorized", Page: Unauthorized },
];

function renderPage(path: string, Page: () => React.ReactElement) {
  const router = createMemoryRouter([{ path, Component: Page }], {
    initialEntries: [path],
  });
  return render(<RouterProvider router={router} />);
}

afterEach(cleanup);

describe.each(pages)("coordonnées de $path", ({ path, Page }) => {
  it("donne le téléphone et le courriel de SITE_CONFIG", () => {
    const { container } = renderPage(path, Page);

    expect(
      screen.getByRole("link", { name: phone.display }).getAttribute("href"),
    ).toBe(`tel:${phone.raw}`);
    expect(
      container.querySelector('a[href^="mailto:"]')?.getAttribute("href"),
    ).toBe(`mailto:${email}`);
  });

  it("n'affiche plus le numéro d'exemple", () => {
    const { container } = renderPage(path, Page);

    expect(container.innerHTML).not.toMatch(/23\s?45\s?67\s?89|123456789/);
  });
});

it("/aide n'affiche plus d'adresse fictive ni de promesse sans preuve", () => {
  const { container } = renderPage("/aide", Aide);

  expect(container.textContent).not.toMatch(
    /Mécaniciens|Carte à intégrer|sous 24h\s*7j|Support instantané|Démarrer le chat|\\n/,
  );
  expect(
    screen.getByRole("link", { name: "Contactez-nous" }).getAttribute("href"),
  ).toBe("/contact");
});

it("/unauthorized invite à nous contacter, pas un administrateur", () => {
  const { container } = renderPage("/unauthorized", Unauthorized);

  expect(container.textContent).toContain("Contactez-nous si vous pensez");
  expect(container.textContent).not.toContain("administrateur");
});

it("/aide donne partout les horaires de SITE_CONFIG", () => {
  const { container } = renderPage("/aide", Aide);

  expect(screen.getAllByText(phone.hours)).toHaveLength(2);
  expect(container.textContent).not.toMatch(/8h-18h|8h-12h|8h00/);
});
