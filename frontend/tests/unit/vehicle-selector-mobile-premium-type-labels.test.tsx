/**
 * VehicleSelector, mode « mobile-premium » (sélecteur mobile du hero R1, GammeHero) :
 * deux motorisations de même nom se distinguent par la puissance du catalogue.
 *
 * Complément n° 15 au mandat DS (lot 4) : sur la Clio III, les types 19052 et 19053
 * s'appelaient tous deux « 1.5 dCi » dans la liste mobile. Le libellé reprend le format
 * déjà servi ailleurs (« {type_name} {type_power_ps} ch », fil d'Ariane et schéma R8).
 *
 * Données de test (fixtures, pas de base) : attributs relevés dans `auto_type` le
 * 20 nov. 2026 (docs/audit/maquette-r8-clio-iii-20261120/README.md §1.1) —
 * 19052 : 86 ch, 2005-2012 ; 19053 : 106 ch, 2005-2014 ; alias « 1-5-dci ».
 * Identifiant, alias et objet transmis au rappel restent ceux du catalogue.
 */
import {
  cleanup,
  fireEvent,
  render,
  screen,
  within,
} from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import VehicleSelector from "~/components/vehicle/VehicleSelector";
import { enhancedVehicleApi } from "~/services/api/enhanced-vehicle.api";

vi.mock("~/services/api/enhanced-vehicle.api", () => ({
  enhancedVehicleApi: {
    getBrands: vi.fn(),
    getYearsByBrand: vi.fn(),
    getModels: vi.fn(),
    getTypes: vi.fn(),
  },
}));

const RENAULT = {
  marque_id: 140,
  marque_name: "RENAULT",
  marque_alias: "renault",
};
const CLIO_III = {
  modele_id: 140004,
  modele_name: "CLIO III",
  modele_alias: "clio-iii",
  marque_id: 140,
};
const T19052 = {
  type_id: 19052,
  type_name: "1.5 dCi",
  type_alias: "1-5-dci",
  modele_id: 140004,
  type_fuel: "Diesel",
  type_power_ps: 86,
  year_from: 2005,
  year_to: 2012,
};
const T19053 = {
  type_id: 19053,
  type_name: "1.5 dCi",
  type_alias: "1-5-dci",
  modele_id: 140004,
  type_fuel: "Diesel",
  type_power_ps: 106,
  year_from: 2005,
  year_to: 2014,
};
const SANS_PUISSANCE = {
  type_id: 1,
  type_name: "1.2 16V",
  type_alias: "1-2-16v",
  modele_id: 140004,
};

beforeEach(() => {
  vi.mocked(enhancedVehicleApi.getBrands).mockResolvedValue([RENAULT] as never);
  vi.mocked(enhancedVehicleApi.getYearsByBrand).mockResolvedValue([2008]);
  vi.mocked(enhancedVehicleApi.getModels).mockResolvedValue([
    CLIO_III,
  ] as never);
  vi.mocked(enhancedVehicleApi.getTypes).mockResolvedValue([
    T19052,
    T19053,
    SANS_PUISSANCE,
  ] as never);
});
afterEach(() => {
  cleanup();
  vi.clearAllMocks();
});

async function choisirJusquAuModele(
  mode: "mobile-premium" | "compact",
  onVehicleSelect = vi.fn(),
) {
  render(
    <MemoryRouter>
      <VehicleSelector
        mode={mode}
        context="pieces"
        redirectOnSelect={false}
        onVehicleSelect={onVehicleSelect}
      />
    </MemoryRouter>,
  );
  // Listes par position (marque, année, modèle, motorisation) : le mode compact n'a pas les mêmes aria-label.
  const liste = (i: number) => screen.getAllByRole("combobox")[i];
  const marque = liste(0);
  fireEvent.focus(marque);
  await screen.findByRole("option", { name: "RENAULT" });
  fireEvent.change(marque, { target: { value: "140" } });
  await screen.findByRole("option", { name: "2008" });
  fireEvent.change(liste(1), { target: { value: "2008" } });
  await screen.findByRole("option", { name: "CLIO III" });
  fireEvent.change(liste(2), { target: { value: "140004" } });
  const motorisation = liste(3);
  await within(motorisation).findAllByRole("option", { name: /1\.5 dCi/ });
  return { motorisation, onVehicleSelect };
}

const libelles = (select: HTMLElement) =>
  within(select)
    .getAllByRole("option")
    .map((o) => [(o as HTMLOptionElement).value, o.textContent]);

describe("VehicleSelector mobile-premium — libellés des motorisations", () => {
  it("distingue 19052 (86 ch) et 19053 (106 ch) ; sans puissance, le nom seul", async () => {
    const { motorisation } = await choisirJusquAuModele("mobile-premium");
    expect(libelles(motorisation)).toEqual([
      ["", "Sélectionner"],
      ["19052", "1.5 dCi 86 ch"],
      ["19053", "1.5 dCi 106 ch"],
      ["1", "1.2 16V"],
    ]);
  });

  it.each([
    [T19052, "1.5 dCi 86 ch"],
    [T19053, "1.5 dCi 106 ch"],
  ])(
    "le choix « %#» transmet le type du catalogue inchangé",
    async (type, libelle) => {
      const { motorisation, onVehicleSelect } =
        await choisirJusquAuModele("mobile-premium");
      fireEvent.change(motorisation, {
        target: { value: String(type.type_id) },
      });
      expect(
        (motorisation as HTMLSelectElement).selectedOptions[0].textContent,
      ).toBe(libelle);
      expect(onVehicleSelect).toHaveBeenCalledTimes(1);
      const v = onVehicleSelect.mock.calls[0][0];
      expect(v.type).toEqual(type);
      expect(v.model).toEqual(CLIO_III);
      expect(v.brand).toEqual(RENAULT);
      expect(v.year).toBe(2008);
    },
  );

  it("le changement de motorisation retransmet le nouveau type", async () => {
    const { motorisation, onVehicleSelect } =
      await choisirJusquAuModele("mobile-premium");
    fireEvent.change(motorisation, { target: { value: "19052" } });
    fireEvent.change(motorisation, { target: { value: "19053" } });
    expect(onVehicleSelect.mock.calls.map((c) => c[0].type.type_id)).toEqual([
      19052, 19053,
    ]);
  });

  it("le mode compact garde le nom seul (autres modes inchangés)", async () => {
    const { motorisation } = await choisirJusquAuModele("compact");
    expect(libelles(motorisation).slice(1)).toEqual([
      ["19052", "1.5 dCi"],
      ["19053", "1.5 dCi"],
      ["1", "1.2 16V"],
    ]);
  });
});
