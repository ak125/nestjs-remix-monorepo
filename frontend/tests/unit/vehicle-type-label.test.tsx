import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import VehicleSelector from "~/components/vehicle/VehicleSelector";
import {
  clearVehicleClient,
  getVehicleClient,
  storeVehicleClient,
} from "~/utils/vehicle-cookie";
import { formatVehicleTypeLabel } from "~/utils/vehicle-type-label";

const { navigate } = vi.hoisted(() => ({ navigate: vi.fn() }));
vi.mock("react-router", async (importOriginal) => ({
  ...(await importOriginal<object>()),
  useNavigate: () => navigate,
}));

// Lignes auto_type de la Clio III (modele_id 140004) encore produites en 2010,
// au format de l'API (puissances en texte).
const CLIO_III_15_DCI = [
  ["26627", "64"],
  ["19051", "68"],
  ["34744", "75"],
  ["19052", "86"],
  ["34746", "88"],
  ["19053", "106"],
].map(([type_id, type_power_ps]) => ({
  type_id,
  type_name: "1.5 dCi",
  type_alias: "1-5-dci",
  type_modele_id: "140004",
  type_fuel: "Diesel",
  type_power_ps,
}));

describe("formatVehicleTypeLabel", () => {
  it("rend distinctes les six motorisations 1.5 dCi de la Clio III", () => {
    const labels = CLIO_III_15_DCI.map((t) =>
      formatVehicleTypeLabel({
        type_name: t.type_name,
        type_power_ps: Number(t.type_power_ps),
      }),
    );
    expect(labels).toEqual([
      "1.5 dCi · 64 ch",
      "1.5 dCi · 68 ch",
      "1.5 dCi · 75 ch",
      "1.5 dCi · 86 ch",
      "1.5 dCi · 88 ch",
      "1.5 dCi · 106 ch",
    ]);
    expect(new Set(labels).size).toBe(6);
    expect(labels.join(" ")).not.toMatch(/\b(PS|kW)\b/i);
    const type19052 = CLIO_III_15_DCI.findIndex((t) => t.type_id === "19052");
    expect(labels[type19052]).toBe("1.5 dCi · 86 ch");
  });

  it.each([undefined, null, 0, Number.NaN, "inconnue", "0x56", -1])(
    "affiche le nom seul quand la puissance vaut %s",
    (power) => {
      expect(
        formatVehicleTypeLabel({
          type_name: "1.5 dCi",
          type_power_ps: power as number | undefined,
        }),
      ).toBe("1.5 dCi");
    },
  );

  it.each([
    // Puissance déjà écrite avec son unité : pas de doublon.
    ["Électrique 307ch", 307, "Électrique 307ch"],
    ["1.5 dCi 86 ch", 86, "1.5 dCi 86 ch"],
    // Les chevaux fiscaux ne renseignent pas la puissance du moteur.
    ["1.5 dCi 86 CV fiscaux", 86, "1.5 dCi 86 CV fiscaux · 86 ch"],
    ["1.5 dCi 86 CV", 86, "1.5 dCi 86 CV · 86 ch"],
    ["1.5 dCi 86 ch fiscaux", 86, "1.5 dCi 86 ch fiscaux · 86 ch"],
    ["1.5 dCi 86 CH (Diesel)", 86, "1.5 dCi 86 CH (Diesel)"],
    // Unité présente mais autre valeur : l'écart reste visible.
    ["Électrique 1307ch", 307, "Électrique 1307ch · 307 ch"],
    // Nombre sans unité : appellation commerciale, égale ou non à la puissance.
    ["dCi 85", 86, "dCi 85 · 86 ch"],
    ["2.2 BlueHDi 120", 120, "2.2 BlueHDi 120 · 120 ch"],
    ["116 d", 116, "116 d · 116 ch"],
  ])("%s (%i ch) → %s", (type_name, type_power_ps, expected) => {
    expect(formatVehicleTypeLabel({ type_name, type_power_ps })).toBe(expected);
  });

  it("ajoute le carburant seulement sur demande et s'il est connu", () => {
    const type = {
      type_name: "B4 Mild-Hybrid",
      type_power_ps: 197,
      type_fuel: "Diesel-Électrique",
    };
    expect(formatVehicleTypeLabel(type)).toBe("B4 Mild-Hybrid · 197 ch");
    expect(formatVehicleTypeLabel(type, { withFuel: true })).toBe(
      "B4 Mild-Hybrid · 197 ch (Diesel-Électrique)",
    );
    expect(
      formatVehicleTypeLabel(
        { ...type, type_fuel: undefined },
        { withFuel: true },
      ),
    ).toBe("B4 Mild-Hybrid · 197 ch");
  });
});

describe("VehicleSelector : liste des motorisations", () => {
  beforeEach(() => {
    navigate.mockReset();
    vi.stubGlobal(
      "fetch",
      vi.fn(async (input: RequestInfo | URL) => {
        const url = String(input);
        let data: unknown[] = [];
        if (url.includes("/models/140004/types")) {
          data = [
            ...CLIO_III_15_DCI.map((type) =>
              type.type_id === "19052"
                ? { ...type, type_power_ps: "86.0" }
                : type,
            ),
            // Ligne synthétique. La conversion Number("0x56") inventerait 86 ch.
            { ...CLIO_III_15_DCI[0], type_id: "99991", type_power_ps: "0x56" },
            { ...CLIO_III_15_DCI[0], type_id: "99992", type_power_ps: [86] },
          ];
        } else if (url.includes("/years")) data = [2010];
        else if (url.includes("/models"))
          data = [
            {
              modele_id: "140004",
              modele_name: "CLIO III",
              modele_alias: "clio-iii",
              modele_marque_id: "140",
            },
          ];
        else if (url.includes("/brands"))
          data = [
            {
              marque_id: 140,
              marque_name: "RENAULT",
              marque_alias: "renault",
            },
          ];
        return new Response(
          JSON.stringify({ success: true, data, total: data.length }),
          { status: 200, headers: { "Content-Type": "application/json" } },
        );
      }),
    );
  });

  afterEach(() => {
    cleanup();
    clearVehicleClient();
    vi.unstubAllGlobals();
  });

  const saved = {
    marque_id: 140,
    marque_name: "RENAULT",
    marque_alias: "renault",
    modele_id: 140004,
    modele_name: "CLIO III",
    modele_alias: "clio-iii",
    type_id: 19052,
    type_name: "1.5 dCi",
    type_alias: "1-5-dci",
  };
  const values = (root: HTMLElement) =>
    Array.from(root.querySelectorAll("select"), (s) => s.value);

  it.each(["compact", "full", "mobile-premium"] as const)(
    "restaure %s sans navigation puis remplace le véhicule après validation",
    async (mode) => {
      storeVehicleClient({ ...saved, year: 2010 });
      const before = document.cookie;
      const onVehicleSelect = vi.fn();
      const { container } = render(
        <VehicleSelector mode={mode} onVehicleSelect={onVehicleSelect} />,
      );
      await waitFor(() =>
        expect(values(container)).toEqual(["140", "2010", "140004", "19052"]),
      );
      expect(navigate).not.toHaveBeenCalled();
      expect(onVehicleSelect).not.toHaveBeenCalled();
      expect(document.cookie).toBe(before);
      fireEvent.change(container.querySelectorAll("select")[3], {
        target: { value: "19051" },
      });
      expect(document.cookie).toBe(before);
      expect(navigate).not.toHaveBeenCalled();
      expect(onVehicleSelect).not.toHaveBeenCalled();
      fireEvent.click(
        screen.getByRole("button", { name: "Rechercher des pièces" }),
      );
      expect(getVehicleClient()).toMatchObject({
        ...saved,
        type_id: 19051,
        year: 2010,
      });
      expect(navigate).toHaveBeenLastCalledWith(
        "/constructeurs/renault-140/clio-iii-140004/1-5-dci-19051.html",
      );
    },
  );

  it("propose les pièces du véhicule restauré et le réinitialise sur les deux écrans", async () => {
    storeVehicleClient({ ...saved, year: 2010 });
    const onVehicleSelect = vi.fn();
    const { container } = render(
      <>
        <VehicleSelector
          mode="compact"
          context="pieces"
          redirectOnSelect={false}
          onVehicleSelect={onVehicleSelect}
        />
        <VehicleSelector mode="mobile-premium" />
      </>,
    );
    await waitFor(() =>
      expect(values(container)).toEqual([
        "140",
        "2010",
        "140004",
        "19052",
        "140",
        "2010",
        "140004",
        "19052",
      ]),
    );
    expect(fetch).toHaveBeenCalledTimes(4);
    fireEvent.click(
      screen.getAllByRole("button", { name: "Rechercher des pièces" })[0],
    );
    expect(onVehicleSelect).toHaveBeenCalledWith(
      expect.objectContaining({
        year: 2010,
        type: expect.objectContaining({ type_id: 19052 }),
      }),
    );
    expect(navigate).not.toHaveBeenCalled();
    fireEvent.click(
      screen.getAllByRole("button", { name: /réinitialiser/i })[0],
    );
    expect(values(container)).toEqual(Array(8).fill(""));
    expect(getVehicleClient()).toBeNull();
  });

  it("ne devine pas l'année d'un ancien cookie et respecte une autre marque imposée", async () => {
    storeVehicleClient(saved);
    const { container, unmount } = render(<VehicleSelector mode="compact" />);
    await screen.findByRole("option", { name: "RENAULT" });
    await waitFor(() => expect(values(container)).toEqual(["140", "", "", ""]));
    unmount();
    storeVehicleClient({ ...saved, year: 2010 });
    const fresh = render(
      <VehicleSelector currentVehicle={{ brand: { id: 55, name: "Fiat" } }} />,
    );
    await screen.findByRole("option", { name: "RENAULT" });
    expect(values(fresh.container)).toEqual(["", "", "", ""]);
    expect(navigate).not.toHaveBeenCalled();
  });

  it("ne sélectionne pas une motorisation absente du catalogue", async () => {
    storeVehicleClient({ ...saved, year: 2010, type_id: 999999 });
    const { container } = render(<VehicleSelector mode="compact" />);
    await screen.findByRole("option", { name: /86 ch/ });
    expect(values(container)).toEqual(["140", "2010", "140004", ""]);
    expect(navigate).not.toHaveBeenCalled();
  });

  it("abandonne la restauration si la personne efface la marque en cours de chargement", async () => {
    storeVehicleClient({ ...saved, year: 2010 });
    let resolve!: (response: Response) => void;
    const promise = new Promise<Response>((done) => {
      resolve = done;
    });
    vi.mocked(fetch)
      .mockResolvedValueOnce(
        Response.json({ data: [{ marque_id: 140, marque_name: "RENAULT" }] }),
      )
      .mockReturnValueOnce(promise);
    const { container } = render(<VehicleSelector mode="compact" />);
    await waitFor(() => expect(fetch).toHaveBeenCalledTimes(2));
    fireEvent.change(container.querySelector("select")!, {
      target: { value: "" },
    });
    resolve(Response.json({ data: [2010] }));
    await waitFor(() => expect(values(container)).toEqual(["", "", "", ""]));
    expect(fetch).toHaveBeenCalledTimes(2);
    expect(navigate).not.toHaveBeenCalled();
  });

  it.each([
    ["compact", ""],
    ["mobile-premium", ""],
    ["full", " (Diesel)"],
  ] as const)(
    "mode %s : nom et puissance en ch, valeur et URL inchangées",
    async (mode, suffix) => {
      const onVehicleSelect = vi.fn();
      const { container } = render(
        <VehicleSelector mode={mode} onVehicleSelect={onVehicleSelect} />,
      );
      const select = (index: number) =>
        container.querySelectorAll("select")[index] as HTMLSelectElement;

      fireEvent.focus(select(0));
      await screen.findByRole("option", { name: "RENAULT" });
      fireEvent.change(select(0), { target: { value: "140" } });
      await screen.findByRole("option", { name: "2010" });
      fireEvent.change(select(1), { target: { value: "2010" } });
      await screen.findByRole("option", { name: "CLIO III" });
      fireEvent.change(select(2), { target: { value: "140004" } });
      await waitFor(() => expect(select(3).options).toHaveLength(9));

      const options = [...select(3).options].slice(1);
      expect(select(3).textContent).not.toMatch(/\b(PS|kW)\b/i);
      expect(options.map((o) => [o.value, o.textContent])).toEqual([
        ...CLIO_III_15_DCI.map((t) => [
          t.type_id,
          `1.5 dCi · ${t.type_power_ps} ch${suffix}`,
        ]),
        ["99991", `1.5 dCi${suffix}`],
        ["99992", `1.5 dCi${suffix}`],
      ]);

      for (const id of ["99991", "99992", "19052"]) {
        const previousCalls = onVehicleSelect.mock.calls.length;
        fireEvent.change(select(3), { target: { value: id } });
        expect(onVehicleSelect).toHaveBeenCalledTimes(previousCalls);
        fireEvent.click(
          screen.getByRole("button", { name: "Rechercher des pièces" }),
        );
        expect(onVehicleSelect).toHaveBeenLastCalledWith(
          expect.objectContaining({
            type: expect.objectContaining({
              type_id: Number(id),
              type_name: "1.5 dCi",
              type_alias: "1-5-dci",
              type_fuel: "Diesel",
              type_power_ps: id === "19052" ? 86 : undefined,
            }),
          }),
        );
      }
      expect(onVehicleSelect).toHaveBeenCalledTimes(3);
      expect(getVehicleClient()).toMatchObject({
        ...saved,
        year: 2010,
        type_power_ps: 86,
      });
      expect(navigate).toHaveBeenCalledWith(
        "/constructeurs/renault-140/clio-iii-140004/1-5-dci-19052.html",
      );
    },
  );
});
