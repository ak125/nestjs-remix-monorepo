/**
 * Bloc « Véhicules fréquemment concernés » de la page conseil (R3).
 *
 * Le bloc sert au maillage : chaque lien de véhicule doit être dans le HTML
 * rendu par le serveur, y compris quand la liste est repliée (mobile) ou
 * au-delà des douze premières cartes (« Voir plus »). Rien n'est rendu au clic.
 */
import { renderToString } from "react-dom/server";
import { describe, expect, it } from "vitest";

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

  it("masque en CSS les cartes au-delà des douze premières, sans les retirer du HTML", () => {
    const html = rendre(19);
    expect(html.match(/<a [^>]*class="hidden /g)).toHaveLength(7);
    expect(html.match(/<a [^>]*class="block /g)).toHaveLength(12);
    expect(html).toContain("Voir plus de véhicules");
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

  it("ne rend rien sans véhicule", () => {
    expect(rendre(0)).toBe("");
  });
});
