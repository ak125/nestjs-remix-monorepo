import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { renderToString } from "react-dom/server";
import {
  createMemoryRouter,
  createStaticHandler,
  createStaticRouter,
  RouterProvider,
  StaticRouterProvider,
} from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import {
  readDiagnosticEntryMode,
  readDiagnosticInitialMode,
} from "~/components/diagnostic-wizard/diagnostic-entry";
import { DiagnosticWizard } from "~/components/diagnostic-wizard/DiagnosticWizard";
import DiagnosticAutoIndex, { loader } from "~/routes/diagnostic-auto._index";
import { logger } from "~/utils/logger";

vi.mock("~/services/api/enhanced-vehicle.api", () => ({
  enhancedVehicleApi: {
    getBrands: vi.fn().mockResolvedValue([]),
    getModels: vi.fn().mockResolvedValue([]),
  },
}));

const SYMPTOM = "Comprendre un symptôme";
const MAINTENANCE = "Vérifier mon entretien";
const SESSION = "00000000-0000-4000-8000-000000000000";
let requests: string[];

beforeEach(() => {
  localStorage.clear();
  sessionStorage.clear();
  requests = [];
  vi.spyOn(logger, "error").mockImplementation(() => {});
  vi.stubGlobal(
    "fetch",
    vi.fn(async (url: string) => {
      requests.push(url);
      return new Response("{}", { status: 200 });
    }),
  );
});

afterEach(() => {
  cleanup();
  localStorage.clear();
  sessionStorage.clear();
  window.history.replaceState({}, "", "/");
  vi.restoreAllMocks();
  vi.unstubAllGlobals();
});

const draft = (content: Record<string, unknown>) =>
  localStorage.setItem(
    "diag-wizard-draft",
    JSON.stringify({
      step: 1,
      vehicle: { brand: "", model: "" },
      symptomSlugs: [],
      savedAt: Date.now(),
      ...content,
    }),
  );
const pressed = (name: string) =>
  screen.getByRole("button", { name }).getAttribute("aria-pressed");
const pathChoice = () =>
  screen.queryByRole("group", { name: "Choisir le parcours" });

/** The page as the server sends it: no effect has run, no script is needed. */
async function served(search: string) {
  const handler = createStaticHandler([
    { path: "/", Component: DiagnosticAutoIndex, loader },
  ]);
  const context = await handler.query(
    new Request("http://localhost/" + search),
  );
  if (context instanceof Response) throw new Error("unexpected response");
  const html = renderToString(
    <StaticRouterProvider
      router={createStaticRouter(handler.dataRoutes, context)}
      context={context}
    />,
  );
  return new DOMParser().parseFromString(html, "text/html");
}
const servedPressed = (page: Document) =>
  [...page.querySelectorAll("button[aria-pressed=true]")].map(
    (button) => button.textContent,
  );

describe("path of the page as served", () => {
  it("is read from the address alone", () => {
    const address = (search: string) => new URLSearchParams(search);
    expect(readDiagnosticInitialMode(address("mode=entretien"))).toBe(
      "maintenance",
    );
    for (const search of [
      "",
      "mode=",
      "mode=admin",
      "mode=maintenance",
      "mode=entretien&symptome=bruit-au-freinage",
      "mode=entretien&session=" + SESSION,
    ])
      expect(readDiagnosticInitialMode(address(search))).toBe("diagnostic");
    // A symptom link with no word in it asks for nothing.
    expect(
      readDiagnosticInitialMode(address("mode=entretien&symptome=--")),
    ).toBe("maintenance");
  });

  it.each([
    ["?mode=entretien", MAINTENANCE, "Progression du bilan entretien"],
    ["", SYMPTOM, "Progression du diagnostic"],
    ["?mode=admin", SYMPTOM, "Progression du diagnostic"],
    ["?mode=entretien&symptome=bruit", SYMPTOM, "Progression du diagnostic"],
  ])(
    "address %j is served on its path, without waiting for a script",
    async (search, expected, progress) => {
      const page = await served(search);
      expect(servedPressed(page)).toEqual([expected]);
      expect(
        page.querySelector(
          '[role="navigation"][aria-label="' + progress + '"]',
        ),
      ).not.toBeNull();
    },
  );
});

describe("navigation state naming the path to open", () => {
  it("reads only the two known paths", () => {
    expect(readDiagnosticEntryMode({ diagnosticMode: "maintenance" })).toBe(
      "maintenance",
    );
    expect(readDiagnosticEntryMode({ diagnosticMode: "diagnostic" })).toBe(
      "diagnostic",
    );
    for (const state of [
      null,
      undefined,
      "maintenance",
      {},
      { diagnosticMode: "admin" },
    ])
      expect(readDiagnosticEntryMode(state)).toBeUndefined();
  });

  it("falls back on the address when the state is lost", () => {
    const address = (search: string) => new URLSearchParams(search);
    expect(readDiagnosticEntryMode(null, address("mode=entretien"))).toBe(
      "maintenance",
    );
    expect(
      readDiagnosticEntryMode(
        { diagnosticMode: "diagnostic" },
        address("mode=entretien"),
      ),
    ).toBe("diagnostic");
    for (const search of ["", "mode=", "mode=admin", "mode=maintenance"])
      expect(readDiagnosticEntryMode(null, address(search))).toBeUndefined();
  });

  it("opens the maintenance path when the link asks for it", async () => {
    render(<DiagnosticWizard entry={{ mode: "maintenance", key: "k1" }} />);
    await waitFor(() => expect(pressed(MAINTENANCE)).toBe("true"));
    expect(pressed(SYMPTOM)).toBe("false");
  });

  it("wins over a draft left on the other path, back at the vehicle step", async () => {
    draft({ step: 2, systemScope: "freinage" });
    render(<DiagnosticWizard entry={{ mode: "maintenance", key: "k1" }} />);
    await waitFor(() => expect(pressed(MAINTENANCE)).toBe("true"));
    cleanup();
    draft({ analysisMode: "maintenance" });
    render(<DiagnosticWizard entry={{ mode: "diagnostic", key: "k2" }} />);
    await waitFor(() => expect(pressed(SYMPTOM)).toBe("true"));
  });

  it("resumes a draft of the same path where it was left", async () => {
    draft({ step: 2, analysisMode: "maintenance" });
    render(<DiagnosticWizard entry={{ mode: "maintenance", key: "k1" }} />);
    await waitFor(() => expect(pathChoice()).toBeNull());
  });

  it("is applied once per navigation: a refresh keeps what the visitor chose since", async () => {
    render(<DiagnosticWizard entry={{ mode: "maintenance", key: "k1" }} />);
    await waitFor(() => expect(pressed(MAINTENANCE)).toBe("true"));
    fireEvent.click(screen.getByRole("button", { name: SYMPTOM }));
    await waitFor(() => expect(pressed(SYMPTOM)).toBe("true"));
    cleanup();
    render(<DiagnosticWizard entry={{ mode: "maintenance", key: "k1" }} />);
    await waitFor(() => expect(pathChoice()).not.toBeNull());
    expect(pressed(SYMPTOM)).toBe("true");
    cleanup();
    render(<DiagnosticWizard entry={{ mode: "maintenance", key: "k2" }} />);
    await waitFor(() => expect(pressed(MAINTENANCE)).toBe("true"));
  });

  it("keeps a choice made since against the address, on a refresh", async () => {
    const page = () => (
      <DiagnosticWizard
        initialMode="maintenance"
        entry={{ mode: "maintenance", key: "k1" }}
      />
    );
    render(page());
    await waitFor(() => expect(pressed(MAINTENANCE)).toBe("true"));
    fireEvent.click(screen.getByRole("button", { name: SYMPTOM }));
    await waitFor(() =>
      expect(localStorage.getItem("diag-wizard-draft")).toContain(
        '"analysisMode":"diagnostic"',
      ),
    );
    cleanup();
    render(page());
    await waitFor(() => expect(pressed(SYMPTOM)).toBe("true"));
  });

  it("stays on the path of the address on a refresh when nothing was left", async () => {
    const page = () => (
      <DiagnosticWizard
        initialMode="maintenance"
        entry={{ mode: "maintenance", key: "k1" }}
      />
    );
    render(page());
    await waitFor(() =>
      expect(localStorage.getItem("diag-wizard-draft")).not.toBeNull(),
    );
    cleanup();
    localStorage.clear();
    render(page());
    await waitFor(() =>
      expect(localStorage.getItem("diag-wizard-draft")).not.toBeNull(),
    );
    expect(pressed(MAINTENANCE)).toBe("true");
  });

  it("leaves a reopened result in reading: the stored session is read, no path applied", async () => {
    window.history.replaceState({}, "", "/diagnostic-auto?session=" + SESSION);
    render(<DiagnosticWizard entry={{ mode: "maintenance", key: "k1" }} />);
    await waitFor(() =>
      expect(requests).toContain("/api/diagnostic-engine/sessions/" + SESSION),
    );
    expect(pathChoice()).toBeNull();
    expect(requests.some((url) => url.includes("/analyze"))).toBe(false);
  });

  it.each([
    [{ diagnosticMode: "maintenance" }, "", MAINTENANCE],
    [{ diagnosticMode: "admin" }, "", SYMPTOM],
    [null, "", SYMPTOM],
    [null, "?mode=entretien", MAINTENANCE],
    [null, "?mode=admin", SYMPTOM],
    [null, "?mode=entretien&symptome=bruit", SYMPTOM],
  ])(
    "page passes a validated state %j or address %j to the tool",
    async (state, search, expected) => {
      window.history.replaceState({}, "", "/diagnostic-auto" + search);
      const router = createMemoryRouter(
        [
          {
            path: "/",
            Component: DiagnosticAutoIndex,
            loader,
            HydrateFallback: () => null,
          },
        ],
        { initialEntries: [{ pathname: "/", search, state }] },
      );
      render(<RouterProvider router={router} />);
      await screen.findByRole("group", { name: "Choisir le parcours" });
      // The draft is saved once the link is applied: a navigation state is
      // only read then, after the first render.
      await waitFor(() =>
        expect(localStorage.getItem("diag-wizard-draft")).not.toBeNull(),
      );
      expect(pressed(expected)).toBe("true");
    },
  );
});
