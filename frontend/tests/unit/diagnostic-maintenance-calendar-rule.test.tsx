import { cleanup, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { StepMaintenance } from "~/components/diagnostic-wizard/steps/StepMaintenance";

// C-2 (mandat GE, complément 3) : avec une motorisation, la liste des
// opérations déclarables est celle du calendrier pour ce type_id.
const calendarOperations = [
  {
    slug: "vidange-essence",
    label: "Vidange moteur essence",
    description: null,
  },
  {
    slug: "bougies-essence",
    label: "Remplacement bougies essence",
    description: null,
  },
];
const referenceOperations = [
  {
    slug: "glow_plug_replacement",
    label: "Remplacement bougies de préchauffage",
    description: null,
  },
];
let requested: string[] = [];
beforeEach(() => {
  requested = [];
  vi.stubGlobal(
    "fetch",
    vi.fn(async (input: string) => {
      requested.push(input);
      const operations = input.includes("type_id=")
        ? calendarOperations
        : referenceOperations;
      return { ok: true, json: async () => ({ success: true, operations }) };
    }),
  );
});
afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

describe("StepMaintenance et la règle du calendrier", () => {
  it("demande les opérations du calendrier pour la motorisation connue", async () => {
    render(
      <StepMaintenance
        typeId={19047}
        records={[]}
        onChange={() => {}}
        onAvailabilityChange={() => {}}
      />,
    );
    expect(await screen.findByText("Vidange moteur essence")).toBeTruthy();
    expect(requested).toEqual([
      "/api/diagnostic-engine/maintenance-operations?type_id=19047",
    ]);
    expect(screen.queryByText(/préchauffage/i)).toBeNull();
  });

  it("sans motorisation, garde la liste actuelle et la mention d'applicabilité", async () => {
    render(
      <StepMaintenance
        records={[]}
        onChange={() => {}}
        onAvailabilityChange={() => {}}
      />,
    );
    expect(
      await screen.findByText("Remplacement bougies de préchauffage"),
    ).toBeTruthy();
    expect(requested).toEqual([
      "/api/diagnostic-engine/maintenance-operations",
    ]);
    expect(screen.getByText(/applicabilité constructeur/)).toBeTruthy();
  });

  it("un historique enregistré sous un ancien identifiant est signalé et bloque la suite", async () => {
    const availability = vi.fn();
    render(
      <StepMaintenance
        typeId={19047}
        records={[
          { operation_slug: "glow_plug_replacement", last_service_km: 80000 },
        ]}
        onChange={() => {}}
        onAvailabilityChange={availability}
      />,
    );
    expect(
      await screen.findByText(/Opération indisponible : glow_plug_replacement/),
    ).toBeTruthy();
    await waitFor(() => expect(availability).toHaveBeenLastCalledWith(false));
  });
});
