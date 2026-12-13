import {
  act,
  cleanup,
  fireEvent,
  render,
  screen,
} from "@testing-library/react";
import { createMemoryRouter, RouterProvider } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import {
  readDiagnosticEntryMode,
  readDiagnosticEntrySource,
} from "~/components/diagnostic-wizard/diagnostic-entry";
import DiagnosticAutoIndex, { loader } from "~/routes/diagnostic-auto._index";
import { emitFunnel } from "~/utils/funnel-beacon";
import { logger } from "~/utils/logger";

vi.mock("~/services/api/enhanced-vehicle.api", () => ({
  enhancedVehicleApi: {
    getBrands: vi.fn().mockResolvedValue([]),
    getModels: vi.fn().mockResolvedValue([]),
  },
}));
vi.mock("~/utils/funnel-beacon", () => ({
  emitFunnel: vi.fn(),
  getFunnelSessionId: () => "sid",
  getFunnelDevice: () => "desktop",
}));

beforeEach(() => {
  localStorage.clear();
  sessionStorage.clear();
  vi.mocked(emitFunnel).mockClear();
  vi.spyOn(logger, "error").mockImplementation(() => {});
  vi.stubGlobal(
    "fetch",
    vi.fn(async () => new Response("{}", { status: 200 })),
  );
});

afterEach(() => {
  cleanup();
  localStorage.clear();
  sessionStorage.clear();
  vi.restoreAllMocks();
  vi.unstubAllGlobals();
});

const sent = (type: string) =>
  vi
    .mocked(emitFunnel)
    .mock.calls.map(([event]) => event)
    .filter((event) => event.event_type === type);

async function openPage(state: unknown) {
  const router = createMemoryRouter(
    [
      {
        path: "/",
        Component: DiagnosticAutoIndex,
        loader,
        HydrateFallback: () => null,
      },
    ],
    { initialEntries: [{ pathname: "/", state }] },
  );
  render(<RouterProvider router={router} />);
  await screen.findByRole("group", { name: "Choisir le parcours" });
  return router;
}

describe("entry source named by the navigation state", () => {
  it("is the home page only when the link says so", () => {
    expect(
      readDiagnosticEntrySource({
        diagnosticMode: "diagnostic",
        diagnosticSource: "r0",
      }),
    ).toBe("r0");
    for (const state of [
      null,
      undefined,
      "r0",
      {},
      { diagnosticMode: "maintenance" },
      { diagnosticMode: "diagnostic", diagnosticSource: "/recherche?q=1" },
    ])
      expect(readDiagnosticEntrySource(state)).toBe("other");
  });

  it("does not change the path a link asks for", () => {
    expect(
      readDiagnosticEntryMode({
        diagnosticMode: "maintenance",
        diagnosticSource: "r0",
      }),
    ).toBe("maintenance");
    expect(
      readDiagnosticEntryMode({
        diagnosticMode: "maintenance",
        diagnosticSource: "/recherche?q=1",
      }),
    ).toBe("maintenance");
  });
});

describe("diagnostic funnel: entry source and path of the hub view", () => {
  it("reports the home page and the path its link asked for", async () => {
    await openPage({ diagnosticMode: "maintenance", diagnosticSource: "r0" });
    expect(sent("diag_hub_view")).toEqual([
      {
        event_type: "diag_hub_view",
        payload: {
          session_id: "sid",
          device: "desktop",
          entry_source: "r0",
          mode: "maintenance",
        },
      },
    ]);
  });

  it("reports any other arrival as such, with no path asked", async () => {
    await openPage(null);
    expect(sent("diag_hub_view")).toEqual([
      {
        event_type: "diag_hub_view",
        payload: {
          session_id: "sid",
          device: "desktop",
          entry_source: "other",
        },
      },
    ]);
  });

  it("keeps the source of the visit when a link of the page is followed", async () => {
    const router = await openPage({
      diagnosticMode: "diagnostic",
      diagnosticSource: "r0",
    });
    await act(() => router.navigate("/?cluster=freinage"));
    fireEvent.click(await screen.findByRole("button", { name: "Suivant" }));
    await screen.findByRole("button", { name: "Lancer le diagnostic" });

    expect(sent("diag_hub_view")).toHaveLength(1);
    expect(sent("diag_wizard_start")).toEqual([
      {
        event_type: "diag_wizard_start",
        payload: {
          session_id: "sid",
          device: "desktop",
          mode: "diagnostic",
          entry_source: "r0",
        },
      },
    ]);
  });
});
