/**
 * Bloc « Véhicules fréquemment concernés » de la page conseil (R3).
 *
 * Le bloc sert au maillage : chaque lien de véhicule doit être dans le HTML
 * rendu par le serveur, y compris quand la liste est repliée (mobile) ou
 * au-delà des douze premières cartes. Rien n'est rendu au clic.
 */
import { fireEvent, render } from "@testing-library/react";
import { renderToString } from "react-dom/server";
import { describe, expect, it, vi } from "vitest";

import VehicleCarousel, {
  type CompatibleVehicle,
} from "~/components/blog/VehicleCarousel";

const vehicule = (i: number): CompatibleVehicle => ({
  type_id: 1000 + i,
  type_alias: `type-${i}`,
  type_name: `Motorisation ${i}`,
  type_power: 90 + i,
  type_fuel: "Diesel",
  type_body: "Berline",
  period: "2010 - 2015",
  modele_id: 200 + i,
  modele_alias: `modele-${i}`,
  modele_name: `Modèle ${i}`,
  modele_pic: null,
  marque_id: 30,
  marque_alias: "marque-test",
  marque_name: "Marque test",
  marque_logo: null,
  catalog_url: `/pieces/gamme-test-1/marque-test-30/modele-${i}-${200 + i}/type-${i}-${1000 + i}.html`,
});

const rendre = (n: number) =>
  renderToString(
    <VehicleCarousel
      vehicles={Array.from({ length: n }, (_, i) => vehicule(i))}
      gamme="gamme-test"
    />,
  );

describe("VehicleCarousel, rendu serveur", () => {
  it("met le lien de chaque véhicule dans le HTML servi, au-delà des douze affichés", () => {
    const html = rendre(19);
    for (let i = 0; i < 19; i++) {
      expect(html).toContain(`href="${vehicule(i).catalog_url}"`);
    }
    expect(html.match(/<a /g)).toHaveLength(19);
  });

  it("rend toutes les cartes dans la rangée sans dépendre du JS", () => {
    const html = rendre(19);
    expect(html.match(/<a [^>]*class="block /g)).toHaveLength(19);
    expect(html).toContain("overflow-x-auto");
    expect(html).not.toContain("80 000 km");
    expect(rendre(1).match(/<a /g)).toHaveLength(1);
  });

  it("replie la liste derrière « Voir les véhicules » sous 768 px, fermée au chargement", () => {
    const html = rendre(3);
    const details = html.match(/<details[^>]*>/);
    expect(details?.[0]).toContain("md:hidden");
    expect(details?.[0]).not.toContain("open");
    expect(html).toMatch(/<summary[^>]*>.*Voir les véhicules/s);
    // la liste est le voisin du <details> : masquée fermée, affichée ouverte et dès 768 px
    expect(html).toMatch(
      /<\/details><div class="hidden peer-open:block md:block">/,
    );
    expect(html).not.toContain("Voir plus de véhicules");
  });

  it("donne la largeur des cartes de la maquette R3-13, en rangée comme en grille", () => {
    const html = rendre(3);
    const rail = html.match(/<div class="([^"]*overflow-x-auto[^"]*)"/)?.[1];
    // 2 cartes, puis 3 dès 561 px, 4 dès 841 px, 5 dès 1061 px.
    for (const n of [
      "[--n:2]",
      "min-[561px]:[--n:3]",
      "min-[841px]:[--n:4]",
      "min-[1061px]:[--n:5]",
    ])
      expect(rail?.split(" ")).toContain(n);
    expect(html).toContain(
      "w-[calc((100%-var(--peek)+var(--gap))/var(--n)-var(--gap))]",
    );

    // jsdom ne mesure rien : une largeur suffit pour que le bouton apparaisse.
    vi.stubGlobal(
      "ResizeObserver",
      class {
        observe() {}
        disconnect() {}
      },
    );
    vi.spyOn(Element.prototype, "clientWidth", "get").mockReturnValue(300);
    const { container, getByRole } = render(
      <VehicleCarousel vehicles={[vehicule(0), vehicule(1)]} />,
    );
    fireEvent.click(getByRole("button", { name: "Tout afficher" }));
    const grid = container.querySelector(".grid")?.className.split(" ");
    expect(grid).toContain("grid-cols-[repeat(var(--n),minmax(0,1fr))]");
    expect(grid).toContain("[--n:2]");
    vi.unstubAllGlobals();
    vi.restoreAllMocks();
  });

  it("ne rend rien sans véhicule", () => {
    expect(rendre(0)).toBe("");
  });
});

/**
 * Le titre du bloc. L'alias d'URL n'a ni accents ni apostrophes et ne dit pas
 * l'article (du, de la, de l', des) : le composant ne recompose donc pas le
 * nom de la gamme. Un titre accordé arrive par `title`.
 */
describe("VehicleCarousel, titre du bloc", () => {
  const titre = (html: string) => html.match(/<h2[^>]*>(.*?)<\/h2>/s)?.[1];

  it.each(["filtre-a-huile", "disque-de-frein", "bougie-d-allumage"])(
    "ne recompose pas le nom de la gamme depuis l'alias %s",
    (alias) => {
      const html = renderToString(
        <VehicleCarousel vehicles={[vehicule(0)]} gamme={alias} />,
      );
      expect(titre(html)).toBe(
        "Véhicules fréquemment concernés par le remplacement",
      );
    },
  );

  it("rend tel quel le titre fourni par l'appelant", () => {
    const html = renderToString(
      <VehicleCarousel
        vehicles={[vehicule(0)]}
        gamme="gamme-test"
        title="Titre reçu de l'appelant"
      />,
    );
    expect(titre(html)).toBe("Titre reçu de l&#x27;appelant");
  });
});
