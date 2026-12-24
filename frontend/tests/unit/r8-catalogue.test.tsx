import { fireEvent, render, screen, within } from "@testing-library/react";
import { renderToString } from "react-dom/server";
import { describe, it, expect } from "vitest";
import {
  type VehicleData,
  type CatalogFamily,
} from "~/components/vehicle/r8/r8.types";
import { VehicleCatalogue } from "~/components/vehicle/r8/sections/VehicleCatalogue";
const v = {
  marque_alias: "renault",
  marque_id: 140,
  modele_alias: "clio-iii",
  modele_id: 140004,
  type_alias: "1-5-dci",
  type_id: 19052,
} as VehicleData;
const gammes = [
  "filtre-a-huile",
  "filtre-a-carburant",
  "turbo",
  "batterie",
  "alternateur",
  "capteur-abs",
].map((pg_alias, i) => ({
  pg_alias,
  pg_id: i + 1,
  pg_name: pg_alias.replace(/-/g, " "),
}));
const families = [1, 2].map((mf_id) => ({
  mf_id,
  mf_name: "famille",
  mf_description: "",
  mf_pic: "",
  gammes,
})) satisfies CatalogFamily[];
describe("R8 catalogue du type courant", () => {
  it("cherche au-delà de cinq, garde les familles et déduplique la recherche", () => {
    const { container, rerender } = render(
      <VehicleCatalogue key={1} vehicle={v} families={families} />,
    );
    const search = screen.getByLabelText("Quelle pièce cherchez-vous ?");
    const results = within(
      container.querySelector<HTMLElement>("#r8-results")!,
    );
    for (const [text, id] of [
      ["  Capteur   ABS", 6],
      ["gasoil", 2],
      ["Filtre à huile", 1],
    ] as const) {
      fireEvent.change(search, { target: { value: text } });
      expect(results.getByRole("link").getAttribute("href")).toContain(
        "-" + id + "/renault-140/",
      );
    }
    fireEvent.keyDown(search, { key: "Escape" });
    expect(results.queryAllByRole("link")).toHaveLength(0);
    expect(container.querySelectorAll("[data-family] a")).toHaveLength(12);
    rerender(
      <VehicleCatalogue
        key={2}
        vehicle={{ ...v, type_id: 19051 }}
        families={families}
      />,
    );
    expect(container.querySelectorAll('a[href*="19052"]')).toHaveLength(0);
    expect(
      container.querySelectorAll('[data-family] a[href$="19051.html"]'),
    ).toHaveLength(12);
  });
  it("distingue catalogue absent et terme introuvable", () => {
    const { container } = render(
      <VehicleCatalogue vehicle={v} families={[]} />,
    );
    expect(container.querySelector('[role="status"]')?.textContent).toMatch(
      /indisponible/,
    );
    expect(container.querySelectorAll('a[href^="/pieces/"]')).toHaveLength(0);
  });

  const row = (id: number, extra: object) => ({
    pg_alias: `gamme-${id}`,
    pg_id: id,
    pg_name: `Gamme ${id}`,
    ...extra,
  });
  const family = {
    mf_id: 1,
    mf_name: "Freinage",
    mf_description: "",
    mf_pic: "Freinage.webp",
    gammes: [
      row(1, { shown: true }),
      row(2, { shown: true }),
      row(3, { shown: false, hasOffer: true }),
      row(4, { shown: false }),
    ],
  } satisfies CatalogFamily;
  const visible = (root: HTMLElement) =>
    [...root.querySelectorAll("[data-family] a")]
      .filter((a) => !a.closest("details:not([open])"))
      .map((a) => a.textContent);

  it("montre les premières gammes sans clic dès le rendu serveur, avec la photo de famille", () => {
    const root = document.createElement("div");
    root.innerHTML = renderToString(
      <VehicleCatalogue vehicle={v} families={[family]} />,
    );
    expect(visible(root)).toEqual(["Gamme 1", "Gamme 2"]);
    expect(root.querySelector("[data-family] img")?.getAttribute("src")).toBe(
      "/img/uploads/articles/familles-produits/Freinage.webp",
    );
    // L'offre inconnue n'ajoute aucun lien au HTML servi.
    expect(root.querySelectorAll("[data-family] a")).toHaveLength(3);
  });

  it("déplie et replie toutes les familles, et trouve une gamme repliée", () => {
    const { container } = render(
      <VehicleCatalogue vehicle={v} families={[family]} />,
    );
    fireEvent.change(screen.getByLabelText("Quelle pièce cherchez-vous ?"), {
      target: { value: "gamme 4" },
    });
    expect(container.querySelectorAll("#r8-results a")).toHaveLength(1);
    fireEvent.click(screen.getByRole("button", { name: "Tout déplier" }));
    expect(visible(container)).toHaveLength(4);
    fireEvent.click(screen.getByRole("button", { name: "Tout replier" }));
    expect(visible(container)).toEqual(["Gamme 1", "Gamme 2"]);
  });
});
