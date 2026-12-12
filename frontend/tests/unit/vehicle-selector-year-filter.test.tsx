/**
 * VehicleSelector : l'année choisie filtre les motorisations, et « Ma version
 * n'apparaît pas » ouvre la liste complète du modèle (complément n° 18 au mandat
 * DS, point 4). Le filtre lui-même est côté serveur :
 * backend/tests/unit/vehicle-types-year-filter.test.ts.
 */
import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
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

const type = (type_id: number, type_name: string) => ({
  type_id,
  type_name,
  type_alias: `t-${type_id}`,
  modele_id: 140004,
});
const DE_2010 = [type(19052, "1.5 dCi"), type(19049, "1.6 16V 112")];
const ARRETE_EN_2007 = type(19048, "1.6 16V 88");
const COMPLETE = [...DE_2010, ARRETE_EN_2007];

const api = vi.mocked(enhancedVehicleApi);

beforeEach(() => {
  api.getBrands.mockResolvedValue([
    { marque_id: 140, marque_name: "RENAULT", marque_alias: "renault" },
  ] as never);
  api.getYearsByBrand.mockResolvedValue([2010, 2007]);
  api.getModels.mockResolvedValue([
    { modele_id: 140004, modele_name: "CLIO III", modele_alias: "clio-iii" },
    { modele_id: 140010, modele_name: "FLUENCE", modele_alias: "fluence" },
  ] as never);
  api.getTypes.mockImplementation((async (
    _id: number,
    options?: { year?: number },
  ) => (options?.year === 2010 ? DE_2010 : COMPLETE)) as never);
});
afterEach(() => {
  cleanup();
  vi.resetAllMocks();
});

const liste = (i: number) => screen.getAllByRole("combobox")[i];
const motorisations = () =>
  within(liste(3))
    .getAllByRole("option")
    .map((o) => (o as HTMLOptionElement).value)
    .filter(Boolean);
const lien = () =>
  screen.queryByRole("button", { name: "Ma version n'apparaît pas" });

async function choisirClio2010(mode: "mobile-premium" | "compact" | "full") {
  const onVehicleSelect = vi.fn();
  render(
    <MemoryRouter>
      <VehicleSelector
        mode={mode}
        redirectOnSelect={false}
        onVehicleSelect={onVehicleSelect}
      />
    </MemoryRouter>,
  );
  fireEvent.focus(liste(0));
  await screen.findByRole("option", { name: "RENAULT" });
  fireEvent.change(liste(0), { target: { value: "140" } });
  await screen.findByRole("option", { name: "2010" });
  expect(lien()).toBeNull();
  fireEvent.change(liste(1), { target: { value: "2010" } });
  await screen.findByRole("option", { name: "CLIO III" });
  expect(lien()).toBeNull();
  fireEvent.change(liste(2), { target: { value: "140004" } });
  await waitFor(() => expect(motorisations()).toHaveLength(2));
  return onVehicleSelect;
}

describe.each(["mobile-premium", "compact", "full"] as const)(
  "VehicleSelector %s — filtre par année",
  (mode) => {
    it("demande les motorisations de l'année ; celle arrêtée en 2007 est absente pour 2010", async () => {
      const onVehicleSelect = await choisirClio2010(mode);
      expect(api.getTypes.mock.calls).toEqual([
        [140004, { year: 2010, limit: 100 }],
      ]);
      expect(motorisations()).toEqual(["19052", "19049"]);
      expect((liste(3) as HTMLSelectElement).value).toBe("");
      expect(onVehicleSelect).not.toHaveBeenCalled();
    });

    it("« Ma version n'apparaît pas » : liste complète, sans année, sans choix à la place du client", async () => {
      const onVehicleSelect = await choisirClio2010(mode);
      fireEvent.click(lien()!);
      await waitFor(() =>
        expect(motorisations()).toEqual(["19052", "19049", "19048"]),
      );
      expect(api.getTypes.mock.calls[1]).toEqual([140004, { limit: 100 }]);
      expect(lien()).toBeNull();
      expect(screen.getByRole("status").textContent).toContain("2010");
      expect((liste(3) as HTMLSelectElement).value).toBe("");
      expect(onVehicleSelect).not.toHaveBeenCalled();
    });

    it("liste complète affichée : le focus du lien passe à la liste des motorisations", async () => {
      await choisirClio2010(mode);
      lien()!.focus();
      fireEvent.click(lien()!);
      // Pendant le chargement, le lien reste en place et garde le focus
      expect(document.activeElement).toBe(lien());
      await waitFor(() => expect(motorisations()).toHaveLength(3));
      expect(document.activeElement).toBe(liste(3));
    });

    it("focus déplacé par le client pendant le chargement : il n'est pas repris", async () => {
      await choisirClio2010(mode);
      fireEvent.click(lien()!);
      liste(0).focus();
      await waitFor(() => expect(motorisations()).toHaveLength(3));
      expect(document.activeElement).toBe(liste(0));
    });

    it("la place du lien est réservée du premier affichage à la liste complète", async () => {
      await choisirClio2010(mode);
      const place = lien()!.parentElement!;
      expect(place.className).toContain("min-h-11");
      expect(place.contains(screen.getByRole("status"))).toBe(true);
      fireEvent.click(lien()!);
      await waitFor(() => expect(motorisations()).toHaveLength(3));
      expect(place.isConnected).toBe(true);
      cleanup();
      render(
        <MemoryRouter>
          <VehicleSelector mode={mode} />
        </MemoryRouter>,
      );
      expect(screen.getByRole("status").parentElement!.className).toBe(
        place.className,
      );
    });

    it("aucune motorisation pour l'année : le lien reste proposé", async () => {
      await choisirClio2010(mode);
      api.getTypes.mockResolvedValueOnce([]);
      fireEvent.change(liste(2), { target: { value: "140010" } });
      await waitFor(() => expect(motorisations()).toEqual([]));
      await waitFor(() => expect(lien()).not.toBeNull());
    });

    it("panne de la liste complète : message, liste filtrée gardée, nouvel essai possible", async () => {
      await choisirClio2010(mode);
      api.getTypes.mockRejectedValueOnce(new Error("503"));
      fireEvent.click(lien()!);
      expect((await screen.findByRole("alert")).textContent).toContain(
        "motorisations",
      );
      expect(motorisations()).toEqual(["19052", "19049"]);
      expect(lien()).not.toBeNull();
      expect(screen.getByRole("status").textContent).toBe("");
    });

    it("changer de modèle revient à la liste filtrée", async () => {
      await choisirClio2010(mode);
      fireEvent.click(lien()!);
      await waitFor(() => expect(motorisations()).toHaveLength(3));
      fireEvent.change(liste(2), { target: { value: "140010" } });
      await waitFor(() => expect(motorisations()).toHaveLength(2));
      expect(api.getTypes.mock.calls[2]).toEqual([
        140010,
        { year: 2010, limit: 100 },
      ]);
      expect(lien()).not.toBeNull();
    });

    it("réponse tardive d'une demande abandonnée : ignorée", async () => {
      await choisirClio2010(mode);
      let repondre: (v: unknown) => void = () => {};
      api.getTypes.mockImplementationOnce(
        () => new Promise((ok) => (repondre = ok)) as never,
      );
      fireEvent.click(lien()!);
      fireEvent.change(liste(2), { target: { value: "140010" } });
      await waitFor(() => expect(motorisations()).toHaveLength(2));
      repondre(COMPLETE);
      await Promise.resolve();
      await waitFor(() => expect(motorisations()).toHaveLength(2));
      expect(screen.getByRole("status").textContent).toBe("");
    });
  },
);
