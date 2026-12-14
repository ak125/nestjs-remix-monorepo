import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { StrictMode } from "react";
import { MemoryRouter } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import VehicleSelector from "~/components/vehicle/VehicleSelector";
import { enhancedVehicleApi } from "~/services/api/enhanced-vehicle.api";

vi.mock("~/services/api/enhanced-vehicle.api", () => ({
  enhancedVehicleApi: {
    getBrands: vi.fn(),
    getYearsByBrand: vi.fn(),
    getModels: vi.fn(),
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
afterEach(cleanup);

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
      fireEvent.click(await screen.findByText(/réessay/i));
      await screen.findByText("RENAULT");
      expect(screen.queryByRole("alert")).toBeNull();
      expect(getBrands).toHaveBeenCalledTimes(2);
    },
  );
});
