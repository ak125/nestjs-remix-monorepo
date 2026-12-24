/**
 * Page constructeur : le sélecteur du bandeau sert sans clic préalable, et une
 * carte de modèle y ramène avec le focus sur l'année.
 */
import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
  within,
} from "@testing-library/react";
import { createMemoryRouter, RouterProvider } from "react-router";
import { afterEach, beforeEach, expect, it, vi } from "vitest";

import { buildBrandPageContent } from "~/components/constructeurs/brand-page-content";
import { BrandPage } from "~/components/constructeurs/BrandPage";
import { enhancedVehicleApi } from "~/services/api/enhanced-vehicle.api";
import { clearVehicleClient, storeVehicleClient } from "~/utils/vehicle-cookie";

vi.mock("~/services/api/enhanced-vehicle.api", () => ({
  enhancedVehicleApi: {
    getBrands: vi.fn(),
    getYearsByBrand: vi.fn(),
    getModels: vi.fn(),
    getTypes: vi.fn(),
  },
}));

const api = vi.mocked(enhancedVehicleApi);
const brand = {
  marque_id: 128,
  marque_name: "PEUGEOT",
  marque_alias: "peugeot",
};
const URL_207 = "/constructeurs/peugeot-128/207-128018/1-4-hdi-18376.html";

beforeEach(() => {
  Element.prototype.scrollIntoView = vi.fn();
  api.getYearsByBrand.mockResolvedValue([2010]);
  api.getModels.mockResolvedValue([
    {
      modele_marque_id: 128,
      modele_id: 128018,
      modele_name: "207",
      modele_alias: "207",
    },
  ] as never);
  api.getTypes.mockResolvedValue([
    {
      type_id: 18376,
      type_name: "1.4 HDi",
      type_alias: "1-4-hdi",
      modele_id: 128018,
    },
  ] as never);
});
afterEach(() => {
  cleanup();
  clearVehicleClient();
  vi.clearAllMocks();
});

function open() {
  const router = createMemoryRouter(
    [
      {
        path: "/",
        element: (
          <BrandPage
            brand={brand as never}
            content={buildBrandPageContent("PEUGEOT", [])}
            gammes={[]}
            parts={[]}
            vehicles={[{ modele_id: 128018, modele_name: "207" }] as never}
            relatedBrands={[]}
            vehicleBrands={[brand] as never}
          />
        ),
      },
      { path: "*", element: <p>Page véhicule</p> },
    ],
    { initialEntries: ["/"] },
  );
  render(<RouterProvider router={router} />);
  return router;
}
const field = (name: string) => screen.getByLabelText<HTMLSelectElement>(name);

it("mène à la page véhicule sans aucun clic avant l'année", async () => {
  const router = open();
  expect(field("Marque").value).toBe("128");
  await waitFor(() => expect(field("Année").options).toHaveLength(2));
  fireEvent.change(field("Année"), { target: { value: "2010" } });
  await waitFor(() => expect(field("Modèle").options).toHaveLength(2));
  fireEvent.change(field("Modèle"), { target: { value: "128018" } });
  await waitFor(() => expect(field("Motorisation").options).toHaveLength(2));
  fireEvent.change(field("Motorisation"), { target: { value: "18376" } });
  await waitFor(() => expect(router.state.location.pathname).toBe(URL_207));
});

it("une carte de modèle amène au sélecteur, focus sur l'année, modèle rappelé", async () => {
  open();
  await waitFor(() => expect(field("Année").options).toHaveLength(2));
  fireEvent.click(screen.getByRole("link", { name: "207" }));
  expect(document.activeElement).toBe(field("Année"));
  const area = screen.getByRole("group", { name: "Choisir ma Peugeot" });
  expect(within(area).getByText("207")).toBeTruthy();
  expect(area.textContent).toContain("choisissez l'année, puis ce modèle");
  expect(document.querySelectorAll("#year-v2")).toHaveLength(1);
});

it("affiche le véhicule enregistré et garde le sélecteur utilisable", async () => {
  storeVehicleClient({
    year: 2010,
    marque_id: 128,
    marque_name: "PEUGEOT",
    marque_alias: "peugeot",
    modele_id: 128018,
    modele_name: "207",
    modele_alias: "207",
    type_id: 18376,
    type_name: "1.4 HDi",
    type_alias: "1-4-hdi",
  });
  open();
  const area = screen.getByRole("group", { name: "Choisir ma Peugeot" });
  await waitFor(() => expect(field("Motorisation").value).toBe("18376"));
  expect(area.textContent).toMatch(/Votre véhicule\s: .*207/);
  expect(field("Année").disabled).toBe(false);
  expect(within(area).getByText("Voir les pièces")).toBeTruthy();
});
