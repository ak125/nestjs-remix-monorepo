import {
  act,
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { createMemoryRouter, Link, RouterProvider } from "react-router";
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

// The view is reported by an effect, which may run after the page is drawn.
async function pageShown() {
  await screen.findByRole("group", { name: "Choisir le parcours" });
  await waitFor(() => expect(sent("diag_hub_view")).not.toHaveLength(0));
}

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
  await pageShown();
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

  it("is the home page too when its link was opened in a new tab", () => {
    const origin = "https://www.automecanik.com";
    const from = (referrer: string) =>
      readDiagnosticEntrySource(null, { referrer, origin });
    expect(from(origin + "/")).toBe("r0");
    expect(from(origin + "/?utm_source=x#outil")).toBe("r0");
    for (const referrer of [
      "",
      origin + "/diagnostic-auto",
      origin + "/pieces/disque-de-frein-82.html",
      "https://www.google.com/",
      "https://automecanik.com.example/",
      "not an address",
    ])
      expect(from(referrer)).toBe("other");
    // Without the page the browser came from, only the link can say so.
    expect(readDiagnosticEntrySource(null)).toBe("other");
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

  it("reports the home page for its link opened in a new tab", async () => {
    vi.spyOn(document, "referrer", "get").mockReturnValue(
      window.location.origin + "/",
    );
    await openPage(null);
    expect(sent("diag_hub_view")[0].payload).toMatchObject({
      entry_source: "r0",
    });
  });

  it("does not read where the browser came from after a navigation in the site", async () => {
    vi.spyOn(document, "referrer", "get").mockReturnValue(
      window.location.origin + "/",
    );
    const router = createMemoryRouter(
      [
        { path: "/page", Component: () => <Link to="/">Outil</Link> },
        {
          path: "/",
          Component: DiagnosticAutoIndex,
          loader,
          HydrateFallback: () => null,
        },
      ],
      { initialEntries: ["/page"] },
    );
    render(<RouterProvider router={router} />);
    fireEvent.click(await screen.findByRole("link", { name: "Outil" }));
    await pageShown();
    expect(sent("diag_hub_view")[0].payload).toMatchObject({
      entry_source: "other",
    });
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
