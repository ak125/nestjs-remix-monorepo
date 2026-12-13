import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { DiagnosticWizard } from "~/components/diagnostic-wizard/DiagnosticWizard";
import { StepMaintenance } from "~/components/diagnostic-wizard/steps/StepMaintenance";

// One motorisation from the vehicle step to the list, the request and the
// stored draft. Clio III: 19047 petrol 65 ch, 19051 diesel 68 ch.
const clioTypes = [
  {
    type_id: 19047,
    type_name: "1.2 16V",
    type_alias: "1-2-16v",
    type_fuel: "Essence",
    type_power_ps: 65,
    year_from: 2005,
    year_to: 2014,
    modele_id: 140004,
  },
  {
    type_id: 19051,
    type_name: "1.5 dCi",
    type_alias: "1-5-dci",
    type_fuel: "Diesel",
    type_power_ps: 68,
    year_from: 2005,
    year_to: 2014,
    modele_id: 140004,
  },
];

vi.mock("~/services/api/enhanced-vehicle.api", () => ({
  enhancedVehicleApi: {
    getBrands: vi
      .fn()
      .mockResolvedValue([
        { marque_id: 140, marque_name: "RENAULT", marque_alias: "renault" },
      ]),
    getModels: vi.fn().mockResolvedValue([
      {
        modele_id: 140004,
        modele_name: "CLIO III",
        modele_alias: "clio-iii",
      },
    ]),
    getTypes: vi.fn(async () => clioTypes),
  },
}));

const analyzeUrl = "/api/diagnostic-engine/analyze";
const operationsUrl = "/api/diagnostic-engine/maintenance-operations";
const op = (slug: string, label: string) => ({
  slug,
  label,
  description: null,
});
const lists: Record<string, ReturnType<typeof op>[]> = {
  [operationsUrl]: [op("generic_oil", "Vidange générique")],
  [`${operationsUrl}?type_id=19047`]: [
    op("oil_change", "Vidange"),
    op("spark_plugs", "Bougies d'allumage"),
  ],
  [`${operationsUrl}?type_id=19051`]: [
    op("oil_change", "Vidange"),
    op("glow_plug_replacement", "Bougies de préchauffage"),
  ],
};

beforeEach(() => {
  localStorage.clear();
  vi.stubGlobal(
    "fetch",
    vi.fn(async (input: string) => {
      if (input === analyzeUrl)
        return {
          ok: true,
          json: async () => ({ success: false, error: "Test response" }),
        };
      if (input in lists)
        return {
          ok: true,
          json: async () => ({ success: true, operations: lists[input] }),
        };
      if (input === "/api/diagnostic-engine/wizard-steps")
        return { ok: false, json: async () => null };
      if (input === "/api/diagnostic-engine/systems")
        return { ok: true, json: async () => ({ success: true, systems: [] }) };
      throw new Error(`Unexpected request: ${input}`);
    }),
  );
  Element.prototype.scrollIntoView = vi.fn();
});

afterEach(() => {
  cleanup();
  localStorage.clear();
  document.cookie = "selected_vehicle=; path=/; max-age=0";
  vi.unstubAllGlobals();
});

const requested = () =>
  vi
    .mocked(fetch)
    .mock.calls.map(([input]) => String(input))
    .filter((input) => input.startsWith(operationsUrl));
const analyzeBodies = () =>
  vi
    .mocked(fetch)
    .mock.calls.filter(([input]) => input === analyzeUrl)
    .map(([, init]) => JSON.parse(String(init?.body)));
const submitButton = () =>
  screen.getByRole("button", {
    name: "Estimer les échéances",
  }) as HTMLButtonElement;
const conflictNotice = () =>
  screen.queryByRole("status", {
    name: "Véhicule du brouillon différent du véhicule sélectionné",
  });

async function choose(trigger: string | RegExp, option: string) {
  const button = await screen.findByRole("button", { name: trigger });
  await waitFor(() =>
    expect((button as HTMLButtonElement).disabled).toBe(false),
  );
  fireEvent.click(button);
  fireEvent.click(await screen.findByRole("button", { name: option }));
}

const clio = (typeId: number, extra = {}) => ({
  brand: "RENAULT",
  brandId: 140,
  model: "CLIO III",
  modelId: 140004,
  typeId,
  typeName: typeId === 19051 ? "1.5 dCi" : "1.2 16V",
  ...extra,
});

function saveDraft(draft: Record<string, unknown>) {
  localStorage.setItem(
    "diag-wizard-draft",
    JSON.stringify({
      version: 1,
      savedAt: Date.now(),
      analysisMode: "maintenance",
      ...draft,
    }),
  );
}

function setSiteVehicle(typeId: number) {
  document.cookie = `selected_vehicle=${encodeURIComponent(
    JSON.stringify({
      marque_id: 140,
      marque_name: "RENAULT",
      marque_alias: "renault",
      modele_id: 140004,
      modele_name: "CLIO III",
      modele_alias: "clio-iii",
      type_id: typeId,
      type_name: typeId === 19051 ? "1.5 dCi" : "1.2 16V",
      type_alias: typeId === 19051 ? "1-5-dci" : "1-2-16v",
    }),
  )}; path=/`;
}

describe("maintenance list and chosen motorisation", () => {
  it("asks the calendar of the chosen motorisation and submits the same type_id", async () => {
    render(<DiagnosticWizard />);
    fireEvent.click(
      screen.getByRole("button", { name: "Vérifier mon entretien" }),
    );
    await choose("Sélectionner une marque", "RENAULT");
    await choose("Sélectionner un modèle", "CLIO III");
    await choose(
      "Sélectionner une motorisation",
      "1.2 16V · 65 ch · Essence · 2005–2014",
    );
    fireEvent.click(screen.getByRole("button", { name: "Suivant" }));

    fireEvent.click(
      await screen.findByRole("checkbox", { name: "Bougies d'allumage" }),
    );
    expect(requested()).toEqual([`${operationsUrl}?type_id=19047`]);
    expect(screen.queryByText(/préchauffage/i)).toBeNull();
    expect(screen.getByText(/carburant de la motorisation/)).toBeTruthy();
    await waitFor(() => expect(submitButton().disabled).toBe(false));
    fireEvent.click(submitButton());
    await screen.findByText("Test response");

    expect(analyzeBodies()).toHaveLength(1);
    expect(analyzeBodies()[0].vehicle_context.type_id).toBe(19047);
    expect(analyzeBodies()[0].usage_context.maintenance_records).toEqual([
      { operation_slug: "spark_plugs" },
    ]);
  });

  it("keeps the generic list, named as such, without a motorisation", async () => {
    render(<DiagnosticWizard />);
    fireEvent.click(
      screen.getByRole("button", { name: "Vérifier mon entretien" }),
    );
    fireEvent.click(screen.getByRole("button", { name: "Suivant" }));

    await screen.findByRole("checkbox", { name: "Vidange générique" });
    expect(requested()).toEqual([operationsUrl]);
    expect(screen.getByText(/applicabilité constructeur/)).toBeTruthy();
    expect(screen.queryByText(/carburant de la motorisation/)).toBeNull();
  });

  it("blocks an operation the new motorisation does not list and keeps the others", async () => {
    saveDraft({
      step: 1,
      vehicle: clio(19051, { fuel: "diesel", mileage_km: 90000 }),
      maintenanceRecords: [
        { operation_slug: "glow_plug_replacement", last_service_km: 60000 },
        { operation_slug: "oil_change", last_service_km: 80000 },
      ],
    });
    render(<DiagnosticWizard />);
    await choose(/^1\.5 dCi/, "1.2 16V · 65 ch · Essence · 2005–2014");
    fireEvent.click(screen.getByRole("button", { name: "Suivant" }));

    await screen.findByText(/Opération indisponible : glow_plug_replacement/);
    expect(requested()).toEqual([`${operationsUrl}?type_id=19047`]);
    expect(submitButton().disabled).toBe(true);
    expect(
      (
        screen.getByLabelText(
          "Kilométrage du dernier entretien — Vidange",
        ) as HTMLInputElement
      ).value,
    ).toBe("80000");

    fireEvent.click(
      screen.getByRole("button", { name: "Retirer glow_plug_replacement" }),
    );
    await waitFor(() => expect(submitButton().disabled).toBe(false));
    fireEvent.click(submitButton());
    await screen.findByText("Test response");
    expect(analyzeBodies()).toHaveLength(1);
    expect(analyzeBodies()[0].vehicle_context.type_id).toBe(19047);
    expect(analyzeBodies()[0].usage_context.maintenance_records).toEqual([
      { operation_slug: "oil_change", last_service_km: 80000 },
    ]);
  });

  it("sends one analysis for two clicks on the submit button", async () => {
    saveDraft({
      step: 2,
      vehicle: clio(19047),
      maintenanceRecords: [{ operation_slug: "oil_change" }],
    });
    render(<DiagnosticWizard />);
    await screen.findByRole("checkbox", { name: "Vidange" });
    const submit = submitButton();
    await waitFor(() => expect(submit.disabled).toBe(false));
    fireEvent.click(submit);
    fireEvent.click(submit);
    await screen.findByText("Test response");
    expect(analyzeBodies()).toHaveLength(1);
  });
});

describe("maintenance history the server would refuse", () => {
  it("names a service beyond the odometer, blocks the estimate and lets it be corrected", async () => {
    saveDraft({
      step: 2,
      vehicle: clio(19047, { mileage_km: 10000 }),
      maintenanceRecords: [
        { operation_slug: "oil_change", last_service_km: 20000 },
        { operation_slug: "spark_plugs", last_service_date: "2025-01-01" },
      ],
    });
    render(<DiagnosticWizard />);
    const km = (await screen.findByLabelText(
      "Kilométrage du dernier entretien — Vidange",
    )) as HTMLInputElement;

    expect((await screen.findByRole("alert")).textContent).toMatch(
      /dépasse le compteur actuel \(10\s?000 km\)/,
    );
    expect(km.getAttribute("aria-invalid")).toBe("true");
    expect(submitButton().disabled).toBe(true);

    fireEvent.change(km, { target: { value: "5000" } });
    await waitFor(() => expect(submitButton().disabled).toBe(false));
    expect(screen.queryByRole("alert")).toBeNull();
    expect(
      (
        screen.getByLabelText(
          "Date du dernier entretien — Bougies d'allumage",
        ) as HTMLInputElement
      ).value,
    ).toBe("2025-01-01");
    expect(analyzeBodies()).toHaveLength(0);
  });

  it.each([
    ["a future date", { last_service_date: "2999-01-01" }, /date future/i],
    ["a negative mileage", { last_service_km: -5 }, /ne peut pas être négatif/],
  ])("refuses %s before any request", async (_name, record, message) => {
    const onAvailabilityChange = vi.fn();
    render(
      <StepMaintenance
        typeId={19047}
        records={[{ operation_slug: "oil_change", ...record }]}
        onChange={vi.fn()}
        onAvailabilityChange={onAvailabilityChange}
      />,
    );
    await screen.findByRole("checkbox", { name: "Vidange" });
    expect((await screen.findByRole("alert")).textContent).toMatch(message);
    expect(onAvailabilityChange).toHaveBeenLastCalledWith(false);
  });

  it("leaves an unknown history acceptable and closes the step when it unmounts", async () => {
    const onAvailabilityChange = vi.fn();
    const { unmount } = render(
      <StepMaintenance
        typeId={19047}
        records={[{ operation_slug: "oil_change" }]}
        onChange={vi.fn()}
        onAvailabilityChange={onAvailabilityChange}
      />,
    );
    await screen.findByText(/Historique inconnu/);
    await waitFor(() =>
      expect(onAvailabilityChange).toHaveBeenLastCalledWith(true),
    );
    expect(screen.queryByRole("alert")).toBeNull();
    unmount();
    expect(onAvailabilityChange).toHaveBeenLastCalledWith(false);
  });
});

describe("maintenance list unavailable", () => {
  const failWith = (status: number) =>
    vi.stubGlobal(
      "fetch",
      vi.fn(async () => ({ ok: false, status, json: async () => ({}) })),
    );

  it("tells an unknown motorisation from a failure of the calendar", async () => {
    failWith(404);
    const { unmount } = render(
      <StepMaintenance
        typeId={55555}
        records={[]}
        onChange={vi.fn()}
        onAvailabilityChange={vi.fn()}
      />,
    );
    await screen.findByText(/Motorisation inconnue/);
    expect(screen.queryByText(/Impossible de charger/)).toBeNull();
    unmount();

    failWith(503);
    render(
      <StepMaintenance
        typeId={19047}
        records={[]}
        onChange={vi.fn()}
        onAvailabilityChange={vi.fn()}
      />,
    );
    await screen.findByText(/Impossible de charger/);
    expect(screen.queryByText(/Motorisation inconnue/)).toBeNull();
    expect(screen.getByRole("button", { name: "Réessayer" })).toBeTruthy();
  });
});

describe("draft vehicle against the vehicle chosen on the site", () => {
  it("shows both vehicles and switches only on request, keeping the history", async () => {
    setSiteVehicle(19047);
    saveDraft({
      step: 1,
      vehicle: clio(19051, { fuel: "diesel" }),
      maintenanceRecords: [
        { operation_slug: "oil_change", last_service_km: 80000 },
      ],
    });
    render(<DiagnosticWizard />);

    await waitFor(() => expect(conflictNotice()).not.toBeNull());
    expect(conflictNotice()?.textContent).toMatch(/RENAULT CLIO III 1\.5 dCi/);
    expect(conflictNotice()?.textContent).toMatch(/RENAULT CLIO III 1\.2 16V/);
    // The draft stays in use until the driver chooses.
    await screen.findByRole("button", { name: /^1\.5 dCi · 68 ch/ });

    fireEvent.click(
      screen.getByRole("button", {
        name: "Utiliser RENAULT CLIO III 1.2 16V 65 ch",
      }),
    );
    await screen.findByRole("button", { name: /^1\.2 16V · 65 ch/ });
    expect(conflictNotice()).toBeNull();
    fireEvent.click(screen.getByRole("button", { name: "Suivant" }));
    expect(
      (
        (await screen.findByLabelText(
          "Kilométrage du dernier entretien — Vidange",
        )) as HTMLInputElement
      ).value,
    ).toBe("80000");
    expect(requested()).toEqual([`${operationsUrl}?type_id=19047`]);
  });

  it("keeps the draft vehicle when the driver says so", async () => {
    setSiteVehicle(19047);
    saveDraft({ step: 1, vehicle: clio(19051, { fuel: "diesel" }) });
    render(<DiagnosticWizard />);
    fireEvent.click(
      await screen.findByRole("button", {
        name: "Garder RENAULT CLIO III 1.5 dCi 68 ch",
      }),
    );
    expect(conflictNotice()).toBeNull();
    await screen.findByRole("button", { name: /^1\.5 dCi · 68 ch/ });
  });

  it("says nothing when the draft and the site name the same motorisation", async () => {
    setSiteVehicle(19051);
    saveDraft({ step: 1, vehicle: clio(19051, { fuel: "diesel" }) });
    render(<DiagnosticWizard />);
    await screen.findByRole("button", { name: /^1\.5 dCi · 68 ch/ });
    expect(conflictNotice()).toBeNull();
  });
});
