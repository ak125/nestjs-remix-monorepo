import {
  act,
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { StrictMode } from "react";
import { hydrateRoot, type Root } from "react-dom/client";
import { renderToString } from "react-dom/server";
import { Link, MemoryRouter, useLocation } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import VehicleSelector from "~/components/vehicle/VehicleSelector";
import { enhancedVehicleApi } from "~/services/api/enhanced-vehicle.api";
import { clearVehicleClient } from "~/utils/vehicle-cookie";

vi.mock("~/services/api/enhanced-vehicle.api", async (importOriginal) => ({
  ...(await importOriginal<Record<string, unknown>>()),
  enhancedVehicleApi: {
    getBrands: vi.fn(),
    getYearsByBrand: vi.fn(),
    getModels: vi.fn(),
    getTypes: vi.fn(),
  },
}));

const brand = {
  marque_id: 140,
  marque_name: "RENAULT",
  marque_display: 1,
  marque_relfollow: 1,
  marque_sitemap: 1,
};
const getBrands = vi.mocked(enhancedVehicleApi.getBrands);

beforeEach(() => {
  vi.resetAllMocks();
  getBrands.mockResolvedValue([brand]);
  vi.mocked(enhancedVehicleApi.getYearsByBrand).mockResolvedValue([2011]);
});
afterEach(() => {
  cleanup();
  clearVehicleClient();
});

describe("VehicleSelector – marques", () => {
  it("prépare les deux sélecteurs de l'accueil avant le premier focus avec une seule requête", async () => {
    render(
      <StrictMode>
        <MemoryRouter>
          <VehicleSelector mode="compact" />
          <VehicleSelector mode="mobile-premium" />
        </MemoryRouter>
      </StrictMode>,
    );
    expect(getBrands).toHaveBeenCalledTimes(1);
    const selects = screen.getAllByRole<HTMLSelectElement>("combobox", {
      name: /marque/i,
    });
    expect(selects).toHaveLength(2);
    for (const select of selects) expect(select.disabled).toBe(true);
    await waitFor(() => expect(screen.getAllByText("RENAULT")).toHaveLength(2));
    for (const select of selects) {
      select.focus();
      expect(select.disabled).toBe(false);
      expect(select.options[1].text).toBe("RENAULT");
      expect(document.activeElement).toBe(select);
    }
    expect(getBrands).toHaveBeenCalledTimes(1);
    fireEvent.change(selects[0], { target: { value: "140" } });
    await screen.findByText("2011");
    expect(enhancedVehicleApi.getYearsByBrand).toHaveBeenCalledWith(140);
  });

  it("conserve la présélection et ses années en mode complet", async () => {
    render(
      <MemoryRouter>
        <VehicleSelector
          currentVehicle={{ brand: { id: 140, name: "RENAULT" } }}
        />
      </MemoryRouter>,
    );
    await screen.findByText("2011");
    expect(
      screen.getByRole<HTMLSelectElement>("combobox", { name: /marque/i })
        .value,
    ).toBe("140");
  });

  it("réinitialise la cascade quand la marque présélectionnée change", async () => {
    getBrands.mockResolvedValue([
      brand,
      { ...brand, marque_id: 55, marque_name: "FIAT" },
    ]);
    vi.mocked(enhancedVehicleApi.getModels).mockResolvedValue([]);
    const form = (id: number, name: string) => (
      <MemoryRouter>
        <VehicleSelector currentVehicle={{ brand: { id, name } }} />
      </MemoryRouter>
    );
    const { rerender } = render(form(140, "RENAULT"));
    await screen.findByText("2011");
    const select = (name: RegExp) =>
      screen.getByRole<HTMLSelectElement>("combobox", { name });
    fireEvent.change(select(/année/i), { target: { value: "2011" } });
    await waitFor(() => expect(select(/modèle/i).disabled).toBe(false));
    rerender(form(55, "FIAT"));
    await waitFor(() => expect(select(/marque/i).value).toBe("55"));
    expect(select(/année/i).value).toBe("");
    expect(select(/modèle/i).disabled).toBe(true);
    expect(enhancedVehicleApi.getYearsByBrand).toHaveBeenLastCalledWith(55);
  });

  it("retire les années précédentes pendant le chargement de la nouvelle marque", async () => {
    getBrands.mockResolvedValue([
      brand,
      { ...brand, marque_id: 55, marque_name: "FIAT" },
    ]);
    let finish!: (years: number[]) => void;
    const pending = new Promise<number[]>((resolve) => {
      finish = resolve;
    });
    vi.mocked(enhancedVehicleApi.getYearsByBrand)
      .mockResolvedValueOnce([2011])
      .mockReturnValueOnce(pending);
    render(
      <MemoryRouter>
        <VehicleSelector
          mode="compact"
          currentVehicle={{ brand: { id: 140, name: "RENAULT" } }}
        />
      </MemoryRouter>,
    );
    await screen.findByText("2011");
    fireEvent.change(screen.getByRole("combobox", { name: /marque/i }), {
      target: { value: "55" },
    });
    const years = screen.getByRole<HTMLSelectElement>("combobox", {
      name: /année/i,
    });
    expect(years.disabled).toBe(true);
    expect(screen.queryByText("2011")).toBeNull();
    expect(enhancedVehicleApi.getModels).not.toHaveBeenCalled();
    await act(async () => {
      finish([2024]);
      await pending;
    });
    await screen.findByText("2024");
    expect(years.disabled).toBe(false);
    expect(screen.queryByText("2011")).toBeNull();
  });

  it("permet de réessayer les années sans perdre la marque présélectionnée", async () => {
    const years = vi.mocked(enhancedVehicleApi.getYearsByBrand);
    years.mockRejectedValueOnce(new Error("HTTP 503"));
    render(
      <MemoryRouter>
        <VehicleSelector
          currentVehicle={{ brand: { id: 140, name: "RENAULT" } }}
        />
      </MemoryRouter>,
    );
    fireEvent.click(
      await screen.findByRole("button", { name: /années indisponibles/i }),
    );
    await screen.findByText("2011");
    expect(years).toHaveBeenCalledTimes(2);
    expect(years).toHaveBeenLastCalledWith(140);
    expect(getBrands).toHaveBeenCalledTimes(1);
    expect(screen.queryByText(/années indisponibles/i)).toBeNull();
  });

  it("arrête le chargement et ignore les années tardives après réinitialisation", async () => {
    let finish!: (values: number[]) => void;
    const pending = new Promise<number[]>((resolve) => {
      finish = resolve;
    });
    vi.mocked(enhancedVehicleApi.getYearsByBrand).mockReturnValueOnce(pending);
    const form = (mode: "compact" | "full") => (
      <MemoryRouter>
        <VehicleSelector mode={mode} />
      </MemoryRouter>
    );
    const { rerender } = render(form("compact"));
    await screen.findByText("RENAULT");
    fireEvent.change(screen.getByRole("combobox", { name: /marque/i }), {
      target: { value: "140" },
    });
    expect(enhancedVehicleApi.getYearsByBrand).toHaveBeenCalledWith(140);
    fireEvent.click(screen.getByRole("button", { name: /réinitialiser/i }));
    rerender(form("full"));
    expect(screen.queryByText("Chargement...")).toBeNull();
    await act(async () => {
      finish([1999]);
      await pending;
    });
    expect(screen.queryByText("1999")).toBeNull();
    expect(
      screen.getByRole<HTMLSelectElement>("combobox", { name: /année/i })
        .disabled,
    ).toBe(true);
  });

  it("ignore une erreur de modèles arrivée après le changement de marque", async () => {
    let fail!: (reason: Error) => void;
    const pending = new Promise<never>((_, reject) => {
      fail = reject;
    });
    vi.mocked(enhancedVehicleApi.getModels).mockReturnValueOnce(pending);
    render(
      <MemoryRouter>
        <VehicleSelector
          mode="compact"
          currentVehicle={{ brand: { id: 140, name: "RENAULT" } }}
        />
      </MemoryRouter>,
    );
    await screen.findByText("2011");
    fireEvent.change(screen.getByRole("combobox", { name: /année/i }), {
      target: { value: "2011" },
    });
    expect(enhancedVehicleApi.getModels).toHaveBeenCalledTimes(1);
    fireEvent.change(screen.getByRole("combobox", { name: /marque/i }), {
      target: { value: "" },
    });
    await act(async () => {
      fail(new Error("HTTP 503"));
      await pending.catch(() => undefined);
    });
    expect(screen.queryByText(/Erreur chargement des modèles/)).toBeNull();
  });

  it("ignore une erreur tardive de motorisations après le changement de modèle", async () => {
    let fail!: (reason: Error) => void;
    const pending = new Promise<never>((_, reject) => {
      fail = reject;
    });
    vi.mocked(enhancedVehicleApi.getTypes)
      .mockReturnValueOnce(pending)
      .mockResolvedValueOnce([]);
    vi.mocked(enhancedVehicleApi.getModels).mockResolvedValue(
      ["CLIO", "MEGANE"].map((modele_name, i) => ({
        modele_id: i + 1,
        modele_marque_id: 140,
        modele_name,
        modele_display: 1,
      })),
    );
    render(
      <MemoryRouter>
        <VehicleSelector
          mode="compact"
          currentVehicle={{ brand: { id: 140, name: "RENAULT" } }}
        />
      </MemoryRouter>,
    );
    await screen.findByText("2011");
    fireEvent.change(screen.getByRole("combobox", { name: /année/i }), {
      target: { value: "2011" },
    });
    await screen.findByText("CLIO");
    const model = screen.getByRole("combobox", { name: /modèle/i });
    fireEvent.change(model, { target: { value: "1" } });
    fireEvent.change(model, { target: { value: "2" } });
    expect(enhancedVehicleApi.getTypes).toHaveBeenCalledTimes(2);
    await act(async () => {
      fail(new Error("HTTP 503"));
      await pending.catch(() => undefined);
    });
    expect(
      screen.queryByText(/Erreur chargement des motorisations/),
    ).toBeNull();
  });

  it("préserve la saisie Type Mine lors d’un changement de présélection", async () => {
    getBrands.mockResolvedValue([
      brand,
      { ...brand, marque_id: 55, marque_name: "FIAT" },
    ]);
    const form = (id: number, name: string) => (
      <MemoryRouter>
        <VehicleSelector
          enableTypeMineSearch
          currentVehicle={{ brand: { id, name } }}
        />
      </MemoryRouter>
    );
    const { rerender } = render(form(140, "RENAULT"));
    await screen.findByText("2011");
    fireEvent.click(screen.getByRole("button", { name: /type mine/i }));
    const code = () =>
      screen.getByRole<HTMLInputElement>("textbox", {
        name: /code type mine/i,
      });
    fireEvent.change(code(), { target: { value: "AB123" } });
    rerender(form(55, "FIAT"));
    expect(code().value).toBe("AB123");
    fireEvent.click(screen.getByRole("button", { name: /par véhicule/i }));
    await screen.findByText("2011");
    expect(
      screen.getByRole<HTMLSelectElement>("combobox", { name: /marque/i })
        .value,
    ).toBe("55");
    expect(getBrands).toHaveBeenCalledTimes(1);
  });

  it("conserve les choix quand le parent confirme la même marque", async () => {
    vi.mocked(enhancedVehicleApi.getModels).mockResolvedValue([
      {
        modele_id: 1,
        modele_marque_id: 140,
        modele_name: "CLIO",
        modele_display: 1,
      },
    ]);
    vi.mocked(enhancedVehicleApi.getTypes).mockResolvedValue([
      { type_id: 2, modele_id: 1, type_name: "1.5 dCi", type_display: 1 },
    ]);
    const form = (confirmed: boolean) => (
      <MemoryRouter>
        <VehicleSelector
          mode="compact"
          redirectOnSelect={false}
          currentVehicle={
            confirmed ? { brand: { id: 140, name: "RENAULT" } } : undefined
          }
        />
      </MemoryRouter>
    );
    const { rerender } = render(form(false));
    const select = (name: RegExp) =>
      screen.getByRole<HTMLSelectElement>("combobox", { name });
    await screen.findByText("RENAULT");
    fireEvent.change(select(/marque/i), { target: { value: "140" } });
    await screen.findByText("2011");
    fireEvent.change(select(/année/i), { target: { value: "2011" } });
    await screen.findByText("CLIO");
    fireEvent.change(select(/modèle/i), { target: { value: "1" } });
    await screen.findByText("1.5 dCi");
    fireEvent.change(select(/motorisation/i), { target: { value: "2" } });
    const values = () =>
      [/marque/i, /année/i, /modèle/i, /motorisation/i].map(
        (name) => select(name).value,
      );
    expect(values()).toEqual(["140", "2011", "1", "2"]);
    rerender(form(true));
    expect(values()).toEqual(["140", "2011", "1", "2"]);
    expect(enhancedVehicleApi.getYearsByBrand).toHaveBeenCalledTimes(1);
  });

  it("signale les réponses sans tableau de modèles ou de motorisations et permet de réessayer", async () => {
    const { enhancedVehicleApi: api } = await vi.importActual<{
      enhancedVehicleApi: typeof enhancedVehicleApi;
    }>("~/services/api/enhanced-vehicle.api");
    vi.mocked(enhancedVehicleApi.getModels).mockImplementation(
      api.getModels.bind(api),
    );
    vi.mocked(enhancedVehicleApi.getTypes).mockImplementation(
      api.getTypes.bind(api),
    );
    const request = vi
      .fn()
      .mockResolvedValueOnce(Response.json({}))
      .mockResolvedValueOnce(
        Response.json({
          data: [{ modele_id: 1, modele_marque_id: 140, modele_name: "CLIO" }],
        }),
      )
      .mockResolvedValueOnce(Response.json({ data: null }))
      .mockResolvedValueOnce(
        Response.json({
          data: [
            {
              type_id: 2,
              type_name: "1.5 dCi",
              type_modele_id: 1,
              type_year_from: "2009-06-30",
            },
            {
              type_id: 3,
              type_name: "Date invalide",
              type_modele_id: 1,
              type_year_to: "inconnue",
            },
            {
              type_id: 4,
              type_name: "Période inversée",
              type_modele_id: 1,
              type_year_from: "2013",
              type_year_to: "2010",
            },
          ],
        }),
      )
      .mockResolvedValueOnce(
        Response.json({
          data: [
            {
              type_id: 2,
              type_name: "1.5 dCi",
              type_modele_id: 1,
              type_year_from: "2009",
            },
          ],
        }),
      );
    vi.stubGlobal("fetch", request);
    try {
      render(
        <MemoryRouter>
          <VehicleSelector
            mode="compact"
            currentVehicle={{ brand: { id: 140, name: "RENAULT" } }}
          />
        </MemoryRouter>,
      );
      await screen.findByText("2011");
      fireEvent.change(screen.getByRole("combobox", { name: /année/i }), {
        target: { value: "2011" },
      });
      fireEvent.click(
        await screen.findByRole("button", {
          name: /erreur chargement des modèles/i,
        }),
      );
      await screen.findByText("CLIO");
      fireEvent.change(screen.getByRole("combobox", { name: /modèle/i }), {
        target: { value: "1" },
      });
      fireEvent.click(
        await screen.findByRole("button", {
          name: /erreur chargement des motorisations/i,
        }),
      );
      await screen.findByText("1.5 dCi");
      expect(screen.queryByText("Date invalide")).toBeNull();
      expect(screen.queryByText("Période inversée")).toBeNull();
      fireEvent.click(
        await screen.findByRole("button", { name: /liste incomplète/i }),
      );
      await screen.findByText("1.5 dCi");
      expect(request).toHaveBeenCalledTimes(5);
      expect(screen.queryByRole("alert")).toBeNull();
    } finally {
      vi.unstubAllGlobals();
    }
  });

  it("refuse une motorisation sans identifiant avant le choix et la navigation", async () => {
    const { enhancedVehicleApi: api } = await vi.importActual<{
      enhancedVehicleApi: typeof enhancedVehicleApi;
    }>("~/services/api/enhanced-vehicle.api");
    vi.mocked(enhancedVehicleApi.getModels).mockResolvedValue([
      {
        modele_id: 1,
        modele_name: "CLIO",
        modele_marque_id: 140,
        modele_display: 1,
      },
    ]);
    vi.mocked(enhancedVehicleApi.getTypes).mockImplementation(
      api.getTypes.bind(api),
    );
    vi.stubGlobal(
      "fetch",
      vi.fn().mockResolvedValueOnce(
        Response.json({
          data: [{ type_name: "Invalide", type_modele_id: 1 }],
        }),
      ),
    );
    try {
      render(
        <MemoryRouter>
          <VehicleSelector
            mode="compact"
            currentVehicle={{ brand: { id: 140, name: "RENAULT" } }}
          />
        </MemoryRouter>,
      );
      await screen.findByText("2011");
      fireEvent.change(screen.getByRole("combobox", { name: /année/i }), {
        target: { value: "2011" },
      });
      await screen.findByText("CLIO");
      fireEvent.change(screen.getByRole("combobox", { name: /modèle/i }), {
        target: { value: "1" },
      });
      await screen.findByRole("button", { name: /motorisations.*réessay/i });
      expect(screen.queryByText("Invalide")).toBeNull();
      expect(
        screen.getByRole<HTMLSelectElement>("combobox", {
          name: /motorisation/i,
        }).options,
      ).toHaveLength(1);
    } finally {
      vi.unstubAllGlobals();
    }
  });

  it("distingue une liste vide des enveloppes invalides pour les quatre requêtes", async () => {
    const { enhancedVehicleApi: api } = await vi.importActual<{
      enhancedVehicleApi: typeof enhancedVehicleApi;
    }>("~/services/api/enhanced-vehicle.api");
    const request = vi.fn();
    vi.stubGlobal("fetch", request);
    try {
      for (const load of [
        () => api.getBrands(),
        () => api.getYearsByBrand(140),
        () => api.getModels(140),
        () => api.getTypes(1),
      ]) {
        for (const body of [
          {},
          { data: null },
          { data: {} },
          { success: false, data: [] },
        ]) {
          request.mockResolvedValueOnce(Response.json(body));
          await expect(load()).rejects.toThrow();
        }
        request.mockResolvedValueOnce(Response.json({ data: [] }));
        await expect(load()).resolves.toEqual([]);
      }
    } finally {
      vi.unstubAllGlobals();
    }
  });

  it("refuse les années et identifiants coercibles avant conversion", async () => {
    const { enhancedVehicleApi: api } = await vi.importActual<{
      enhancedVehicleApi: typeof enhancedVehicleApi;
    }>("~/services/api/enhanced-vehicle.api");
    const request = vi.fn();
    vi.stubGlobal("fetch", request);
    try {
      for (const year of [true, null, [2011], 1, 2011.5, "2e03", ""]) {
        request.mockResolvedValueOnce(Response.json({ data: [{ year }] }));
        await expect(api.getYearsByBrand(140)).rejects.toThrow();
      }
      request.mockResolvedValueOnce(
        Response.json({ data: [2020, { year: "2011" }] }),
      );
      await expect(api.getYearsByBrand(140)).resolves.toEqual([2020, 2011]);
      request.mockResolvedValueOnce(
        Response.json({ data: [{ marque_id: true, marque_name: "FIAT" }] }),
      );
      await expect(api.getBrands()).rejects.toThrow();
      request.mockResolvedValueOnce(
        Response.json({
          data: [
            { modele_id: "1", modele_name: "CLIO", modele_marque_id: [140] },
          ],
        }),
      );
      await expect(api.getModels(140)).rejects.toThrow();
      request.mockResolvedValueOnce(
        Response.json({
          data: [{ type_id: "2", type_name: "1.5 dCi", type_modele_id: "1" }],
        }),
      );
      await expect(api.getTypes(1)).resolves.toMatchObject([
        { type_id: 2, modele_id: 1 },
      ]);
    } finally {
      vi.unstubAllGlobals();
    }
  });

  it("limite les années au contrat et les motorisations à l’année sélectionnée", async () => {
    const { enhancedVehicleApi: api } = await vi.importActual<{
      enhancedVehicleApi: typeof enhancedVehicleApi;
    }>("~/services/api/enhanced-vehicle.api");
    const type = {
      type_modele_id: "140003",
      type_name: "CLIO II",
      type_year_from: "2001",
    };
    const request = vi
      .fn()
      .mockResolvedValueOnce(
        Response.json({
          // 1999 sous le plancher du catalogue, 2000 incluse.
          data: [1899, 1999, 2000, 2011, 2101].map((year) => ({ year })),
        }),
      )
      .mockResolvedValueOnce(
        Response.json({
          data: [
            { ...type, type_id: 1, type_year_to: "2010" },
            { ...type, type_id: 2, type_year_to: "2011" },
            { ...type, type_id: 3, type_year_from: "2011", type_year_to: null },
            { ...type, type_id: 4, type_year_from: "2012" },
            { ...type, type_id: 5, type_year_from: null, type_year_to: "2011" },
            { ...type, type_id: 6, type_year_from: null, type_year_to: "2009" },
            { ...type, type_id: 7, type_year_from: "", type_year_to: "0" },
            { ...type, type_id: 8, type_year_from: 0, type_year_to: 0 },
            {
              ...type,
              type_id: 9,
              type_year_from: " 2011 ",
              type_year_to: " 2011 ",
            },
            { ...type, type_id: 10, type_year_from: " 2012 " },
            { ...type, type_id: 11, type_year_to: " 2010 " },
            {
              ...type,
              type_id: 12,
              type_year_from: "2011-06",
              type_year_to: "2013-10",
            },
            { ...type, type_id: 13, type_year_from: "2012-01" },
            { ...type, type_id: 14, type_year_to: "2010-12" },
          ],
        }),
      );
    vi.stubGlobal("fetch", request);
    try {
      await expect(api.getYearsByBrand(140)).resolves.toEqual([2000, 2011]);
      const types = await api.getTypes(140003, { year: 2011 });
      expect(types.map((t) => t.type_id)).toEqual([2, 3, 5, 7, 8, 9, 12]);
      expect(types.find((t) => t.type_id === 12)).toMatchObject({
        year_from: 2011,
        year_to: 2013,
      });
      request.mockResolvedValueOnce(
        Response.json({
          data: [
            {
              ...type,
              type_id: 15,
              type_year_from: "2013",
              type_year_to: "2010",
            },
          ],
        }),
      );
      await expect(api.getTypes(140003, { year: 2011 })).rejects.toThrow();
      for (const bound of [
        "inconnue",
        "2011abc",
        "2011-13",
        "2011-02-30",
        "2e03",
        true,
        [2011],
        2011.5,
      ]) {
        for (const key of ["type_year_from", "type_year_to"]) {
          request.mockResolvedValueOnce(
            Response.json({ data: [{ ...type, type_id: 15, [key]: bound }] }),
          );
          await expect(api.getTypes(140003, { year: 2011 })).rejects.toThrow();
        }
      }
    } finally {
      vi.unstubAllGlobals();
    }
  });

  it("trouve une motorisation sur la page suivante et refuse une page répétée", async () => {
    const { enhancedVehicleApi: api } = await vi.importActual<{
      enhancedVehicleApi: typeof enhancedVehicleApi;
    }>("~/services/api/enhanced-vehicle.api");
    const type = {
      type_modele_id: "1",
      type_name: "CLIO",
      type_year_from: "2000",
      type_year_to: "2005",
    };
    const data = Array.from({ length: 100 }, (_, i) => ({
      ...type,
      type_id: i + 1,
    }));
    const request = vi
      .fn()
      .mockResolvedValueOnce(Response.json({ data }))
      .mockResolvedValueOnce(
        Response.json({
          data: [{ ...type, type_id: 101, type_year_to: "2012" }],
        }),
      )
      .mockResolvedValueOnce(Response.json({ data }))
      .mockResolvedValueOnce(Response.json({ data }));
    vi.stubGlobal("fetch", request);
    try {
      const types = await api.getTypes(1, { year: 2011 });
      expect(types.map((t) => t.type_id)).toEqual([101]);
      expect(new URL(request.mock.calls[1][0]).searchParams.get("page")).toBe(
        "1",
      );
      await expect(api.getTypes(1, { year: 2011 })).rejects.toThrow(
        /dupliquée/,
      );
      expect(request).toHaveBeenCalledTimes(4);
    } finally {
      vi.unstubAllGlobals();
    }
  });

  it.each(["empty", "error"])(
    "autorise une nouvelle tentative après %s",
    async (failure) => {
      if (failure === "empty") getBrands.mockResolvedValueOnce([]);
      else getBrands.mockRejectedValueOnce(new Error("HTTP 503"));
      render(
        <MemoryRouter>
          <VehicleSelector mode="compact" />
        </MemoryRouter>,
      );
      expect(getBrands).toHaveBeenCalledTimes(1);
      await screen.findByText(/réessay/i);
      fireEvent.click(screen.getByRole("button", { name: /réinitialiser/i }));
      fireEvent.click(screen.getByText(/réessay/i));
      await screen.findByText("RENAULT");
      expect(screen.queryByRole("alert")).toBeNull();
      expect(getBrands).toHaveBeenCalledTimes(2);
    },
  );
});

describe("Marques transmises avec la page", () => {
  it.each(["mobile-premium", "compact", "full"] as const)(
    "rend le menu natif %s disponible avant React et conserve le premier choix",
    async (mode) => {
      const tree = (
        <StrictMode>
          <MemoryRouter>
            <VehicleSelector mode={mode} initialBrands={[brand]} />
          </MemoryRouter>
        </StrictMode>
      );
      const host = document.createElement("div");
      host.innerHTML = renderToString(tree);
      const menu = host.querySelector("select")!;
      expect(menu.disabled).toBe(false);
      expect(menu.options[1].textContent).toContain("RENAULT");
      menu.value = "140";
      document.body.appendChild(host);
      let root: Root | undefined;
      try {
        await act(async () => {
          root = hydrateRoot(host, tree);
        });
        await waitFor(() =>
          expect(host.querySelectorAll("select")[1].textContent).toContain(
            "2011",
          ),
        );
        expect(menu.value).toBe("140");
        expect(getBrands).not.toHaveBeenCalled();
        expect(enhancedVehicleApi.getYearsByBrand).toHaveBeenCalledTimes(1);
      } finally {
        await act(async () => root?.unmount());
        host.remove();
      }
    },
  );
  it("reprend la requête navigateur si la liste initiale est vide", async () => {
    render(
      <MemoryRouter>
        <VehicleSelector mode="compact" initialBrands={[]} />
      </MemoryRouter>,
    );
    await screen.findByText("RENAULT");
    expect(getBrands).toHaveBeenCalledTimes(1);
  });
});

it("partage uniquement les marques publiques validées et borne l’attente serveur", async () => {
  const { getSelectorBrands } = await import("~/utils/vehicle-brands.server");
  const request = vi
    .fn()
    .mockRejectedValueOnce(new DOMException("Délai dépassé", "TimeoutError"))
    .mockResolvedValueOnce(
      Response.json({ data: [{ ...brand, marque_name: "" }] }),
    )
    .mockResolvedValueOnce(Response.json({ data: [] }))
    .mockResolvedValueOnce(Response.json({ data: [brand] }))
    .mockResolvedValueOnce(
      Response.json({
        data: [{ ...brand, marque_id: 55, marque_name: "FIAT" }],
      }),
    );
  vi.stubGlobal("fetch", request);
  const clock = vi.spyOn(Date, "now").mockReturnValue(1000);
  const timeout = vi.spyOn(AbortSignal, "timeout");
  try {
    for (let i = 0; i < 3; i++) expect(await getSelectorBrands()).toEqual([]);
    expect(timeout).toHaveBeenCalledWith(300);
    const [home, parts] = await Promise.all([
      getSelectorBrands(),
      getSelectorBrands(),
    ]);
    expect(home).toMatchObject([brand]);
    expect(parts).toEqual(home);
    expect(await getSelectorBrands()).toEqual(home);
    expect(request).toHaveBeenCalledTimes(4);
    expect(request.mock.calls[0][0]).toMatch(/\/api\/vehicles\/brands$/);
    expect(request.mock.calls[0][1].headers).toBeUndefined();
    clock.mockReturnValue(62000);
    expect(await getSelectorBrands()).toMatchObject([
      { marque_id: 55, marque_name: "FIAT" },
    ]);
  } finally {
    clock.mockRestore();
    timeout.mockRestore();
    vi.unstubAllGlobals();
  }
});

// Alias finissant par un tiret (« Z.E. », « (263HXE1B,... ») : l'adresse contient
// « -- » et c'est la canonique servie en 200. Adresses relevées le 2026-12-23.
const TRAILING_DASH_TYPES: [typeId: number, path: string][] = [
  [
    10543,
    "fiat-58/doblo-ii-platforme-chassis-263-58218/1-6-d-multijet-263hxe1b-263hxs1b-263hxy1b-263yxe1b--10543",
  ],
  [
    9300,
    "fiat-58/doblo-ii-platforme-chassis-263-58218/1-6-d-multijet-263yxd1b-263xyr1b-263yxx1b-263hxd1b--9300",
  ],
  [
    14589,
    "mercedes-benz-108/sprinter-3-5-t-platforme-chassis-b906-108316/319-cdi-bluetec-4x4-906-131-906-133-906-135--14589",
  ],
  [9245, "renault-140/fluence-140016/z-e--9245"],
  [8476, "renault-140/kangoo-ii-express-140024/z-e--8476"],
  [
    33707,
    "renault-140/master-ii-platforme-chassis-140189/2-3-dci-100-fwd-ev0a-ev0b-hv0a-hv0b-uv0a-uv0b--33707",
  ],
  [
    33708,
    "renault-140/master-ii-platforme-chassis-140189/2-3-dci-125-fwd-ev0c-ev0d-ev0j-hv0c-hv0d-hv0h--33708",
  ],
  [
    33709,
    "renault-140/master-ii-platforme-chassis-140189/2-3-dci-125-rwd-hv0c-hv0d-uv0c-uv0d-uv0h-uv0j--33709",
  ],
  [
    33711,
    "renault-140/master-ii-platforme-chassis-140189/2-3-dci-145-fwd-ev0e-ev0f-hv0e-hv0f-uv0e-uv0f--33711",
  ],
  [
    33710,
    "renault-140/master-ii-platforme-chassis-140189/2-3-dci-145-rwd-uv0f-uv0e-hv0e-hv0f-hv0t-hv10--33710",
  ],
  [
    13894,
    "toyota-164/dyna-platforme-chassis-kd-ly-y2-u3-u4-164591/4-0-d4d-xzu304-xzu308-xzu314-xzu324-xzu334-xzu344--13894",
  ],
  [
    58307,
    "toyota-164/dyna-platforme-chassis-kd-ly-y2-u3-u4-164591/4-0-hybrid-xku304-xku308-xku338-xku344-xku348--58307",
  ],
];

describe("Motorisations dont l'alias finit par un tiret", () => {
  const Path = () => (
    <output data-testid="path">{useLocation().pathname}</output>
  );
  const path = () => screen.getByTestId("path").textContent;
  const splitSlug = (slug: string) => {
    const at = slug.lastIndexOf("-");
    return { alias: slug.slice(0, at), id: Number(slug.slice(at + 1)) };
  };

  /** Parcourt marque → année → modèle → motorisation avec les alias du chemin. */
  async function choose(
    slugs: string,
    props: Partial<React.ComponentProps<typeof VehicleSelector>> = {},
  ) {
    const [marque, modele, type] = slugs.split("/").map(splitSlug);
    getBrands.mockResolvedValue([
      {
        ...brand,
        marque_id: marque.id,
        marque_name: "MARQUE",
        marque_alias: marque.alias,
      },
    ]);
    vi.mocked(enhancedVehicleApi.getModels).mockResolvedValue([
      {
        modele_id: modele.id,
        modele_marque_id: marque.id,
        modele_name: "MODELE",
        modele_alias: modele.alias,
        modele_display: 1,
      },
    ]);
    vi.mocked(enhancedVehicleApi.getTypes).mockResolvedValue([
      {
        type_id: type.id,
        modele_id: modele.id,
        type_name: "MOTEUR",
        type_alias: type.alias,
        type_display: 1,
      },
    ]);
    render(
      <MemoryRouter>
        <VehicleSelector mode="compact" {...props} />
        <Path />
        <Link to="/">Retour</Link>
      </MemoryRouter>,
    );
    const pick = async (label: RegExp, text: string, value: number) => {
      await screen.findByText(text);
      fireEvent.change(screen.getByRole("combobox", { name: label }), {
        target: { value: String(value) },
      });
    };
    await pick(/marque/i, "MARQUE", marque.id);
    await pick(/année/i, "2011", 2011);
    await pick(/modèle/i, "MODELE", modele.id);
    await pick(/motorisation/i, "MOTEUR", type.id);
  }

  it.each(TRAILING_DASH_TYPES)(
    "ouvre la fiche canonique du type %i",
    async (_typeId, slugs) => {
      await choose(slugs);
      expect(path()).toBe(`/constructeurs/${slugs}.html`);
    },
  );

  it.each(["compact", "full", "mobile-premium"] as const)(
    "ouvre la même fiche par « Voir les pièces » en mode %s",
    async (mode) => {
      const slugs = "renault-140/fluence-140016/z-e--9245";
      await choose(slugs, { mode });
      fireEvent.click(screen.getByRole("link", { name: "Retour" }));
      expect(path()).toBe("/");
      fireEvent.click(
        screen.getByRole("button", {
          name: /voir les pièces|rechercher des pièces/i,
        }),
      );
      expect(path()).toBe(`/constructeurs/${slugs}.html`);
    },
  );

  it.each([
    ["alias réduit à un tiret", "renault-140/fluence-140016/--9245"],
    ["alias undefined", "renault-140/fluence-140016/undefined-9245"],
    ["alias de modèle réduit à un tiret", "renault-140/--140016/z-e--9245"],
  ])("refuse toujours une adresse cassée : %s", async (_cas, slugs) => {
    await choose(slugs);
    expect(path()).toBe("/");
  });

  it("garde le refus de « -- » pour une adresse personnalisée", async () => {
    await choose("renault-140/fluence-140016/z-e--9245", {
      redirectTo: "custom",
      customRedirectUrl: () => "/pieces/filtre--7.html",
    });
    expect(path()).toBe("/");
  });
});
