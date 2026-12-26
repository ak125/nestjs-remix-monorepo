/**
 * VehicleSelector du hero R1 et de l'accueil (modes « mobile-premium » et « compact ») :
 * deux motorisations de même nom se distinguent par la puissance du catalogue, et seul le
 * bouton « Rechercher des pièces » valide le choix (complément n° 18 au mandat DS).
 *
 * Complément n° 15 au mandat DS (lot 4) : sur la Clio III, les types 19052 et 19053
 * s'appelaient tous deux « 1.5 dCi » dans la liste mobile. Le libellé vient de
 * formatVehicleTypeLabel (« {type_name} · {type_power_ps} ch »), repris du mandat IH (#2339).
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
import { clearVehicleClient, getVehicleClient } from "~/utils/vehicle-cookie";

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
  modele_marque_id: 140,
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
  clearVehicleClient();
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

const bouton = () =>
  screen.getByRole("button", {
    name: "Rechercher des pièces",
  }) as HTMLButtonElement;

describe.each(["mobile-premium", "compact"] as const)(
  "VehicleSelector %s — motorisations et bouton de validation",
  (mode) => {
    it("distingue 19052 (86 ch) et 19053 (106 ch) ; sans puissance, le nom seul", async () => {
      const { motorisation } = await choisirJusquAuModele(mode);
      expect(libelles(motorisation).slice(1)).toEqual([
        ["19052", "1.5 dCi · 86 ch"],
        ["19053", "1.5 dCi · 106 ch"],
        ["1", "1.2 16V"],
      ]);
    });

    it.each([
      [86, T19052],
      [106, T19053],
    ])(
      "%i ch : le choix seul n'envoie rien, le bouton transmet le type du catalogue inchangé",
      async (puissance, type) => {
        const { motorisation, onVehicleSelect } =
          await choisirJusquAuModele(mode);
        const option = within(motorisation).getByRole("option", {
          name: `1.5 dCi · ${puissance} ch`,
        }) as HTMLOptionElement;
        fireEvent.change(motorisation, { target: { value: option.value } });
        expect(
          (motorisation as HTMLSelectElement).selectedOptions[0].textContent,
        ).toBe(`1.5 dCi · ${puissance} ch`);
        expect(onVehicleSelect).not.toHaveBeenCalled();

        fireEvent.click(bouton());
        expect(onVehicleSelect.mock.calls).toEqual([
          [{ brand: RENAULT, year: 2008, model: CLIO_III, type }],
        ]);
      },
    );

    it("aucun choix silencieux : bouton inactif tant que rien n'est choisi, ou si le choix est retiré", async () => {
      const { motorisation, onVehicleSelect } =
        await choisirJusquAuModele(mode);
      expect((motorisation as HTMLSelectElement).value).toBe("");
      expect(bouton().disabled).toBe(true);
      fireEvent.click(bouton());

      fireEvent.change(motorisation, { target: { value: "19052" } });
      expect(bouton().disabled).toBe(false);
      fireEvent.change(motorisation, { target: { value: "" } });
      expect(bouton().disabled).toBe(true);
      fireEvent.click(bouton());
      expect(onVehicleSelect).not.toHaveBeenCalled();
    });

    it("changer d'avis avant de valider : seul le dernier choix part", async () => {
      const { motorisation, onVehicleSelect } =
        await choisirJusquAuModele(mode);
      fireEvent.change(motorisation, { target: { value: "19052" } });
      fireEvent.change(motorisation, { target: { value: "19053" } });
      fireEvent.click(bouton());
      expect(onVehicleSelect.mock.calls.map((c) => c[0].type.type_id)).toEqual([
        19053,
      ]);
    });

    it("mémorise seulement le choix validé et efface le véhicule au reset", async () => {
      const { motorisation } = await choisirJusquAuModele(mode);
      const choisir = (value: string) =>
        fireEvent.change(motorisation, { target: { value } });
      choisir("19052");
      expect(getVehicleClient()).toBeNull();
      fireEvent.click(bouton());
      expect(getVehicleClient()).toMatchObject({ type_id: 19052, year: 2008 });
      choisir("19053");
      expect(getVehicleClient()?.type_id).toBe(19052);
      fireEvent.click(bouton());
      expect(getVehicleClient()?.type_id).toBe(19053);
      fireEvent.click(screen.getByRole("button", { name: /réinitialiser/i }));
      expect(getVehicleClient()).toBeNull();
      expect(bouton().disabled).toBe(true);
    });

    it("texte navy sur le bouton orange (P44)", async () => {
      await choisirJusquAuModele(mode);
      expect(bouton().className).toMatch(/\bbg-cta\b/);
      expect(bouton().className).toMatch(/\btext-navy\b/);
      expect(bouton().className).not.toMatch(/\btext-(black|white)\b/);
    });
  },
);
