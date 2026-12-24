import { renderToStaticMarkup } from "react-dom/server";
import { describe, expect, it } from "vitest";
import { type VehicleData } from "~/components/vehicle/r8/r8.types";
import { VehicleFaq } from "~/components/vehicle/r8/sections/VehicleFaq";

const clio3 = {
  marque_alias: "renault",
  marque_name: "RENAULT",
  modele_alias: "clio-iii",
  modele_name: "CLIO III",
} as VehicleData;
const p206 = {
  marque_alias: "peugeot",
  marque_name: "PEUGEOT",
  modele_alias: "206",
  modele_name: "206",
} as VehicleData;

/** HTML servi, sans hydratation : ce que voit un navigateur sans JavaScript. */
function serve(vehicle: VehicleData) {
  const html = renderToStaticMarkup(<VehicleFaq vehicle={vehicle} />);
  const root = new DOMParser().parseFromString(html, "text/html").body;
  return { html, root, text: root.textContent ?? "" };
}

describe("R8 — questions fréquentes communes", () => {
  it("sert trois questions et leurs réponses dans des volets natifs, sans balisage", () => {
    const { html, root } = serve(clio3);
    const volets = [...root.querySelectorAll("details")];
    expect(volets).toHaveLength(3);
    for (const volet of volets)
      expect(volet.querySelector("p")?.textContent).toBeTruthy();
    // Seul lien du bloc : la recherche qui accepte une référence, non indexée.
    const liens = [...root.querySelectorAll("a")];
    expect(liens.map((a) => [a.getAttribute("href"), a.rel])).toEqual([
      ["/search", "nofollow"],
    ]);
    expect(html).not.toContain("ld+json");
    expect(html).not.toContain("FAQPage");
  });

  it("prend le nom du véhicule dans les données", () => {
    expect(serve(clio3).text).toContain("votre RENAULT CLIO III ?");
    const { text } = serve(p206);
    expect(text).toContain("votre PEUGEOT 206 ?");
    expect(text).not.toMatch(/renault|clio/i);
  });

  it("donne les mêmes réponses à tous les véhicules, au nom près", () => {
    const reponses = (vehicle: VehicleData) =>
      [...serve(vehicle).root.querySelectorAll("details p")].map((p) =>
        p.textContent?.replace(
          `${vehicle.marque_name} ${vehicle.modele_name}`,
          "véhicule",
        ),
      );
    expect(reponses(clio3)[0]).toBe(
      "Dans le carnet d’entretien de la voiture.",
    );
    expect(reponses(clio3)).toEqual(reponses(p206));
  });

  it("prévoit le cas d'une ancienne carte grise sans lettres", () => {
    expect(serve(p206).text).toContain(
      "Au champ E de la carte grise. Si votre carte grise est ancienne et n’a pas ces lettres, contactez notre service client avec le document en main. Donnez ce numéro si vous hésitez sur les restrictions d’une pièce.",
    );
  });

  it("reste correct sans nom de véhicule", () => {
    const { text, root } = serve({} as VehicleData);
    expect(root.querySelectorAll("details")).toHaveLength(3);
    expect(text).toContain("votre véhicule ?");
    expect(text).not.toMatch(/undefined|null/);
  });

  it("ne compare aucune motorisation", () => {
    for (const v of [clio3, p206])
      expect(serve(v).text).not.toMatch(
        /\bch\b|\bkW\b|hésitez entre|motorisation/,
      );
  });
});
