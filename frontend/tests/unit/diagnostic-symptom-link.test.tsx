import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
  within,
} from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { DiagnosticWizard } from "~/components/diagnostic-wizard/DiagnosticWizard";
import DiagnosticBanner from "~/components/home/DiagnosticBanner";
import { SYSTEMS, vocabularyResponse } from "./fixtures/diagnostic-vocabulary";

vi.mock("~/services/api/enhanced-vehicle.api", () => ({
  enhancedVehicleApi: {
    getBrands: vi.fn().mockResolvedValue([]),
    getModels: vi.fn().mockResolvedValue([]),
  },
}));

const key = "diag-wizard-draft";
const ok = (data: unknown) => ({ ok: true, json: async () => data });
let requests: string[];

beforeEach(() => {
  localStorage.clear();
  sessionStorage.clear();
  requests = [];
  vi.stubGlobal(
    "fetch",
    vi.fn(async (url: string) => {
      requests.push(url);
      if (url === "/api/diagnostic-engine/wizard-steps") return ok({});
      if (url === "/api/seo/funnel/event") return ok({});
      const data = vocabularyResponse(url);
      if (data !== undefined) return ok(data);
      throw new Error("Unexpected request " + url);
    }),
  );
});

afterEach(() => {
  cleanup();
  localStorage.clear();
  sessionStorage.clear();
  window.history.replaceState({}, "", "/");
  vi.unstubAllGlobals();
});

/** Opens the tool on a link; a draft puts the visitor on the symptom step. */
function open(search: string, draft?: Record<string, unknown>) {
  if (draft)
    localStorage.setItem(
      key,
      JSON.stringify({
        step: 2,
        vehicle: { brand: "", model: "" },
        symptomSlugs: [],
        savedAt: Date.now(),
        ...draft,
      }),
    );
  window.history.replaceState({}, "", "/diagnostic-auto" + search);
  render(<DiagnosticWizard />);
}

const label = (slug: string) =>
  SYSTEMS.find((system) => system.slug === slug)?.label ?? slug;
const field = () =>
  screen.getByRole("searchbox", { name: /avec vos mots/ }) as HTMLInputElement;
/** Systems are listed in the order served: a radio is read by its position. */
function openSystems() {
  const radios = screen.getAllByRole("radio");
  expect(radios).toHaveLength(SYSTEMS.length);
  return SYSTEMS.filter(
    (_, index) => radios[index].getAttribute("aria-checked") === "true",
  ).map((system) => system.slug);
}
const proposedSystems = () =>
  within(
    screen.getByRole("group", {
      name: "Systèmes évoqués par votre description",
    }),
  )
    .getAllByRole("button")
    .map((button) => button.textContent);
const tickedSymptoms = () =>
  screen
    .queryAllByRole("checkbox")
    .filter((box) => box.getAttribute("aria-checked") === "true");
const NOTICE = /Le symptôme indiqué par le lien sera repris/;

describe("a ?symptome= link is read like a description typed by the visitor", () => {
  it("announces the link at the vehicle step, then opens the one system it names", async () => {
    open("?symptome=bruit-freinage");
    expect(await screen.findByText(NOTICE)).not.toBeNull();
    expect(requests.some((url) => url.includes("/symptoms"))).toBe(false);

    fireEvent.click(screen.getByRole("button", { name: /Suivant/ }));
    await waitFor(() => expect(openSystems()).toEqual(["freinage"]));
    expect(field().value).toBe("bruit freinage");
    expect(
      screen.getByText(/Système proposé d’après votre description/),
    ).not.toBeNull();
    expect(screen.queryByText(NOTICE)).toBeNull();
    // The link opens a system: the visitor still answers the questionnaire.
    await screen.findAllByRole("checkbox");
    expect(tickedSymptoms()).toHaveLength(0);
  });

  it("presents the choices when the words fit several systems", async () => {
    open("?symptome=perte-puissance", {});
    await waitFor(() =>
      expect(proposedSystems()).toEqual(
        ["distribution", "echappement", "filtration", "injection"].map(label),
      ),
    );
    expect(openSystems()).toEqual([]);
    expect(field().value).toBe("perte puissance");
  });

  it("says so when the words fit no system, and opens none", async () => {
    open("?symptome=zzz-inconnu", {});
    expect(
      await screen.findByText(/Aucun système ne correspond à ces mots/),
    ).not.toBeNull();
    expect(openSystems()).toEqual([]);
    expect(field().value).toBe("zzz inconnu");
  });

  it("ignores an empty link", async () => {
    open("?symptome=", {});
    await screen.findByRole("radio", { name: /Système de freinage/ });
    expect(field().value).toBe("");
    expect(requests.some((url) => url.includes("/symptoms"))).toBe(false);
  });

  it("wins over a draft left on the maintenance path", async () => {
    open("?symptome=surchauffe", { analysisMode: "maintenance" });
    expect(await screen.findByText(NOTICE)).not.toBeNull();
    expect(
      screen
        .getByRole("button", { name: "Comprendre un symptôme" })
        .getAttribute("aria-pressed"),
    ).toBe("true");
    expect(requests.some((url) => url.includes("maintenance"))).toBe(false);

    fireEvent.click(screen.getByRole("button", { name: /Suivant/ }));
    await waitFor(() => expect(openSystems()).toEqual(["refroidissement"]));
  });

  it("replaces the system of an older draft", async () => {
    open("?symptome=surchauffe", { systemScope: "freinage" });
    await waitFor(() => expect(openSystems()).toEqual(["refroidissement"]));
  });

  it("is applied once: a refresh keeps what the visitor chose since", async () => {
    open("?symptome=bruit-freinage", {});
    await waitFor(() => expect(openSystems()).toEqual(["freinage"]));
    fireEvent.click(screen.getByRole("radio", { name: /embrayage/ }));
    await waitFor(() =>
      expect(JSON.parse(localStorage.getItem(key) ?? "{}").systemScope).toBe(
        "embrayage",
      ),
    );

    cleanup();
    render(<DiagnosticWizard />);
    await waitFor(() => expect(openSystems()).toEqual(["embrayage"]));
    expect(field().value).toBe("");

    // Another link is a new choice.
    cleanup();
    window.history.replaceState({}, "", "/diagnostic-auto?symptome=surchauffe");
    render(<DiagnosticWizard />);
    await waitFor(() => expect(openSystems()).toEqual(["refroidissement"]));
  });
});

// Relation of each home shortcut to the vocabulary served in DEV on
// 12 Dec. 2026: one system, or the systems the visitor chooses from.
const HOME_SHORTCUTS: Record<string, string | string[]> = {
  "bruit-freinage": "freinage",
  surchauffe: "refroidissement",
  "perte-puissance": ["distribution", "echappement", "filtration", "injection"],
  "voyant-moteur": [
    "demarrage_charge",
    "distribution",
    "echappement",
    "injection",
  ],
  vibrations: ["freinage", "embrayage", "injection", "transmission"],
};

describe("home shortcuts to the diagnostic tool", () => {
  it("each lead to an opened system or to the choices, never to a dead notice", async () => {
    render(
      <MemoryRouter>
        <DiagnosticBanner />
      </MemoryRouter>,
    );
    const params = screen
      .getAllByRole("link")
      .map((link) => new URL(link.getAttribute("href") ?? "", "http://x"))
      .filter((url) => url.pathname === "/diagnostic-auto")
      .map((url) => url.searchParams.get("symptome") ?? "");
    expect([...params].sort()).toEqual(Object.keys(HOME_SHORTCUTS).sort());
    cleanup();

    for (const param of params) {
      localStorage.clear();
      sessionStorage.clear();
      open("?symptome=" + param, {});
      const relation = HOME_SHORTCUTS[param];
      if (typeof relation === "string") {
        await waitFor(() => expect(openSystems()).toEqual([relation]));
      } else {
        await waitFor(() =>
          expect(proposedSystems()).toEqual(relation.map(label)),
        );
        expect(openSystems()).toEqual([]);
      }
      expect(tickedSymptoms()).toHaveLength(0);
      cleanup();
    }
  });
});
