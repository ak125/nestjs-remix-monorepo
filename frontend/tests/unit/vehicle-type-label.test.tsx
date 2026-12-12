import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

import VehicleSelector from "~/components/vehicle/VehicleSelector";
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

  it.each([undefined, null, 0, Number.NaN])(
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
        if (url.includes("/models/140004/types")) data = CLIO_III_15_DCI;
        else if (url.includes("/years")) data = [2010];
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
    vi.unstubAllGlobals();
  });

  it.each([
    ["compact", ""],
    ["mobile-premium", ""],
    ["full", " (Diesel)"],
  ] as const)(
    "mode %s : nom et puissance en ch ; le choix retient, le bouton ouvre la page",
    async (mode, suffix) => {
      const { container } = render(<VehicleSelector mode={mode} />);
      const bouton = screen.getByRole("button", {
        name: "Rechercher des pièces",
      }) as HTMLButtonElement;
      const select = (index: number) =>
        container.querySelectorAll("select")[index] as HTMLSelectElement;

      fireEvent.focus(select(0));
      await screen.findByRole("option", { name: "RENAULT" });
      fireEvent.change(select(0), { target: { value: "140" } });
      await screen.findByRole("option", { name: "2010" });
      fireEvent.change(select(1), { target: { value: "2010" } });
      await screen.findByRole("option", { name: "CLIO III" });
      fireEvent.change(select(2), { target: { value: "140004" } });
      await waitFor(() => expect(select(3).options).toHaveLength(7));

      const options = [...select(3).options].slice(1);
      expect(select(3).textContent).not.toMatch(/\b(PS|kW)\b/i);
      expect(options.map((o) => [o.value, o.textContent])).toEqual(
        CLIO_III_15_DCI.map((t) => [
          t.type_id,
          `1.5 dCi · ${t.type_power_ps} ch${suffix}`,
        ]),
      );

      // Rien de choisi : bouton inactif. Choisir ne change pas de page (WCAG 3.2.2).
      expect(select(3).value).toBe("");
      expect(bouton.disabled).toBe(true);
      fireEvent.change(select(3), { target: { value: "19052" } });
      expect(navigate).not.toHaveBeenCalled();
      expect(bouton.disabled).toBe(false);

      fireEvent.click(bouton);
      expect(navigate.mock.calls).toEqual([
        ["/constructeurs/renault-140/clio-iii-140004/1-5-dci-19052.html"],
      ]);
    },
  );
});
