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
import { clearVehicleClient, getVehicleClient } from "~/utils/vehicle-cookie";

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
    {
      modele_marque_id: 140,
      modele_id: 140004,
      modele_name: "CLIO III",
      modele_alias: "clio-iii",
    },
    {
      modele_marque_id: 140,
      modele_id: 140010,
      modele_name: "FLUENCE",
      modele_alias: "fluence",
    },
  ] as never);
  api.getTypes.mockImplementation((async (
    _id: number,
    options?: { year?: number },
  ) =>
    (options?.year === 2010 ? DE_2010 : COMPLETE).map((t) => ({
      ...t,
      modele_id: _id,
    }))) as never);
});
afterEach(() => {
  cleanup();
  clearVehicleClient();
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
        [140004, { year: 2010 }, expect.any(Function)],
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
      expect(api.getTypes.mock.calls[1]).toEqual([
        140004,
        {},
        expect.any(Function),
      ]);
      expect(lien()).toBeNull();
      expect(
        (liste(1) as HTMLSelectElement).selectedOptions[0].textContent,
      ).toBe("Toutes années");
      expect((liste(3) as HTMLSelectElement).value).toBe("");
      expect(onVehicleSelect).not.toHaveBeenCalled();
    });

    it("liste complète affichée : le focus du lien passe à la liste des motorisations", async () => {
      await choisirClio2010(mode);
      lien()!.focus();
      fireEvent.click(lien()!);
      // Pendant le chargement, le lien reste en place et garde le focus
      expect(document.activeElement).toBe(lien());
      // Le focus est donné par un effet après l'affichage : attendre les deux
      await waitFor(() => {
        expect(motorisations()).toHaveLength(3);
        expect(document.activeElement).toBe(liste(3));
      });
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
      fireEvent.click(
        screen.getByRole("button", { name: /motorisations.*réessay/i }),
      );
      await waitFor(() => expect(motorisations()).toHaveLength(3));
    });

    it("ne transmet et ne mémorise jamais 2010 pour une motorisation arrêtée en 2007", async () => {
      const onVehicleSelect = await choisirClio2010(mode);
      fireEvent.click(lien()!);
      await waitFor(() => expect(motorisations()).toHaveLength(3));
      fireEvent.change(liste(3), { target: { value: "19048" } });
      // Choisir une motorisation ne valide rien : c'est le bouton qui transmet le choix.
      expect(onVehicleSelect).not.toHaveBeenCalled();
      fireEvent.click(
        screen.getByRole("button", { name: "Rechercher des pièces" }),
      );
      expect(getVehicleClient()).toMatchObject({ type_id: 19048 });
      expect(getVehicleClient()).not.toHaveProperty("year");
      expect(onVehicleSelect.mock.calls[0][0]).not.toHaveProperty("year");
    });
    it("revenir à 2010 réapplique les deux filtres", async () => {
      await choisirClio2010(mode);
      fireEvent.click(lien()!);
      await waitFor(() => expect(motorisations()).toHaveLength(3));
      fireEvent.change(liste(1), { target: { value: "2010" } });
      expect(motorisations()).toEqual([]);
      await screen.findByRole("option", { name: "CLIO III" });
      fireEvent.change(liste(2), { target: { value: "140004" } });
      await waitFor(() => expect(motorisations()).toEqual(["19052", "19049"]));
      expect(api.getModels).toHaveBeenLastCalledWith(
        140,
        expect.objectContaining({ year: 2010 }),
      );
    });

    it("conserve les choix si la liste complète contredit le résultat filtré", async () => {
      await choisirClio2010(mode);
      api.getTypes.mockResolvedValueOnce([]);
      fireEvent.click(lien()!);
      await screen.findByRole("alert");
      expect(motorisations()).toEqual(["19052", "19049"]);
    });
    it("liste vide toutes années : invite à changer de modèle sans boucle de réessai", async () => {
      await choisirClio2010(mode);
      api.getTypes.mockResolvedValueOnce([]);
      fireEvent.change(liste(2), { target: { value: "140010" } });
      await waitFor(() =>
        expect(screen.getByRole("status").textContent).toContain(
          "Aucune version pour 2010",
        ),
      );
      api.getTypes.mockResolvedValueOnce([]);
      fireEvent.click(lien()!);
      await waitFor(() =>
        expect(screen.getByRole("status").textContent).toContain(
          "autre modèle",
        ),
      );
      expect(screen.queryByRole("alert")).toBeNull();
      expect(lien()).toBeNull();
    });
    it("changer de modèle revient à la liste filtrée", async () => {
      await choisirClio2010(mode);
      fireEvent.click(lien()!);
      await waitFor(() => expect(motorisations()).toHaveLength(3));
      fireEvent.change(liste(2), { target: { value: "140010" } });
      await waitFor(() => expect(motorisations()).toHaveLength(2));
      expect(api.getTypes.mock.calls[2]).toEqual([
        140010,
        { year: 2010 },
        expect.any(Function),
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

it("signale une liste partielle et termine à la dernière page exacte", async () => {
  const { enhancedVehicleApi: real } = await vi.importActual<{
    enhancedVehicleApi: typeof enhancedVehicleApi;
  }>("~/services/api/enhanced-vehicle.api");
  const data = Array.from({ length: 100 }, (_, i) => ({
    type_id: i + 1,
    type_modele_id: "140004",
    type_name: "Clio",
  }));
  const request = vi
    .fn()
    .mockResolvedValueOnce(
      Response.json({ data, total: 100, incomplete: true }),
    );
  vi.stubGlobal("fetch", request);
  try {
    const warn = vi.fn();
    await expect(real.getTypes(140004, {}, warn)).resolves.toHaveLength(100);
    expect(warn).toHaveBeenCalledOnce();
    expect(request).toHaveBeenCalledOnce();
  } finally {
    vi.unstubAllGlobals();
  }
});

describe("pagination des modèles du sélecteur", () => {
  const models = Array.from({ length: 237 }, (_, i) => ({
    modele_id: i + 1,
    modele_marque_id: 164,
    modele_name: "Nom commun",
  }));
  async function realApi() {
    const { enhancedVehicleApi: real } = await vi.importActual<{
      enhancedVehicleApi: typeof enhancedVehicleApi;
    }>("~/services/api/enhanced-vehicle.api");
    return real;
  }
  afterEach(() => {
    vi.unstubAllGlobals();
  });
  it.each([0, 42, 100, 101, 177, 200, 237])(
    "charge %i modèles sans perte, doublon ou page superflue",
    async (total) => {
      const real = await realApi();
      const request = vi.fn((url: string) => {
        const u = new URL(url);
        expect(u.pathname).toBe("/api/vehicles/brands/164/models");
        expect(u.searchParams.get("year")).toBe("2024");
        expect(u.searchParams.get("limit")).toBe("100");
        const page = Number(u.searchParams.get("page"));
        return Promise.resolve(
          Response.json({
            page,
            limit: 100,
            total,
            data: models.slice(page * 100, Math.min((page + 1) * 100, total)),
          }),
        );
      });
      vi.stubGlobal("fetch", request);
      const found = await real.getModels(164, { year: 2024 });
      expect(found.map((m) => m.modele_id)).toEqual(
        models.slice(0, total).map((m) => m.modele_id),
      );
      expect(request).toHaveBeenCalledTimes(
        Math.max(1, Math.ceil(total / 100)),
      );
    },
  );
  it("respecte une demande explicite de page", async () => {
    const real = await realApi();
    const request = vi
      .fn()
      .mockResolvedValueOnce(
        Response.json({ page: 1, total: 237, data: models.slice(100, 200) }),
      );
    vi.stubGlobal("fetch", request);
    expect(
      await real.getModels(164, { year: 2024, limit: 100, page: 1 }),
    ).toHaveLength(100);
    expect(request).toHaveBeenCalledOnce();
  });
  it.each([
    "doublon",
    "panne",
    "vide",
    "total changé",
    "autre marque",
    "page répétée",
  ])(
    "ne présente pas une liste tronquée si la suite est invalide (%s)",
    async (reason) => {
      const real = await realApi();
      const request = vi
        .fn()
        .mockResolvedValueOnce(
          Response.json({ total: 101, page: 0, data: models.slice(0, 100) }),
        )
        .mockResolvedValueOnce(
          reason === "panne"
            ? new Response(null, { status: 503 })
            : Response.json({
                total: reason === "total changé" ? 102 : 101,
                page: reason === "page répétée" ? 0 : 1,
                data:
                  reason === "vide"
                    ? []
                    : reason === "doublon"
                      ? [models[99]]
                      : reason === "autre marque"
                        ? [{ ...models[100], modele_marque_id: 140 }]
                        : [models[100]],
              }),
        );
      vi.stubGlobal("fetch", request);
      await expect(real.getModels(164, { year: 2024 })).rejects.toThrow();
      expect(request).toHaveBeenCalledTimes(2);
    },
  );
});
