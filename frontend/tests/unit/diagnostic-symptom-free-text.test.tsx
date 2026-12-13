import {
  cleanup,
  fireEvent,
  render,
  screen,
  waitFor,
} from "@testing-library/react";
import { useReducer } from "react";
import { afterEach, describe, expect, it, vi } from "vitest";
import { StepSymptom } from "~/components/diagnostic-wizard/steps/StepSymptom";
import {
  type WizardAction,
  type WizardState,
} from "~/components/diagnostic-wizard/types";
import { SYSTEMS, vocabularyResponse } from "./fixtures/diagnostic-vocabulary";

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

const base: WizardState = {
  step: 2,
  vehicle: { brand: "Test", model: "Test" },
  systemScope: "",
  symptomSlugs: [],
  result: null,
  loading: false,
  error: null,
};

// Same transitions as the wizard reducer for the two actions the step sends.
function reduce(state: WizardState, action: WizardAction): WizardState {
  if (action.type === "SET_SYSTEM")
    return { ...state, systemScope: action.payload, symptomSlugs: [] };
  if (action.type === "SET_SYMPTOMS")
    return { ...state, symptomSlugs: action.payload };
  if (action.type === "ADD_SYMPTOM")
    return { ...state, symptomSlugs: [...state.symptomSlugs, action.payload] };
  return state;
}
function Step({ initial = base }: { initial?: WizardState }) {
  const [state, dispatch] = useReducer(reduce, initial);
  return (
    <>
      <StepSymptom state={state} dispatch={dispatch} />
      <span data-testid="selection">{state.symptomSlugs.join(",")}</span>
    </>
  );
}

const ok = (data: unknown) => ({ ok: true, json: async () => data });
const down = { ok: false, json: async () => ({}) };

/** The validated vocabulary as the three endpoints serve it. */
function stubVocabulary(fail: (url: string) => boolean = () => false) {
  const calls: string[] = [];
  vi.stubGlobal(
    "fetch",
    vi.fn(async (url: string) => {
      calls.push(url);
      if (fail(url)) return down;
      const data = vocabularyResponse(url);
      if (data !== undefined) return ok(data);
      throw new Error("Unexpected request " + url);
    }),
  );
  return calls;
}

const field = () =>
  screen.getByRole("searchbox", { name: /avec vos mots/ }) as HTMLInputElement;
async function describeProblem(text: string) {
  await screen.findByRole("radio", { name: /Système de freinage/ });
  fireEvent.change(field(), { target: { value: text } });
  fireEvent.submit(field().closest("form")!);
}
const checkedSystems = () =>
  screen
    .getAllByRole("radio")
    .filter((radio) => radio.getAttribute("aria-checked") === "true")
    .map((radio) => radio.textContent);
const checkedSymptoms = () =>
  screen
    .queryAllByRole("checkbox")
    .filter((box) => box.getAttribute("aria-checked") === "true");

describe("free-text entry of the symptom step", () => {
  it("is part of the step and reads nothing more until it is used", async () => {
    const calls = stubVocabulary();
    render(<Step />);
    await screen.findByRole("radio", { name: /Système de freinage/ });
    expect(field().closest("form")?.getAttribute("role")).toBe("search");
    expect(calls).toEqual(["/api/diagnostic-engine/systems"]);
  });

  it("opens braking for « Bruit au freinage » and ticks no symptom", async () => {
    stubVocabulary();
    render(<Step />);
    await describeProblem("Bruit au freinage");
    await waitFor(() =>
      expect(checkedSystems()).toEqual([
        expect.stringContaining("Système de freinage"),
      ]),
    );
    expect(screen.getByRole("status").textContent).toMatch(
      /Système proposé d’après votre description : Système de freinage/,
    );
    // Both noises are offered; neither grinding nor rumbling is imposed.
    expect(
      await screen.findByRole("checkbox", { name: /Grincement aigu/ }),
    ).toBeTruthy();
    expect(
      screen.getByRole("checkbox", { name: /Bruit sourd \/ grondement/ }),
    ).toBeTruthy();
    expect(checkedSymptoms()).toHaveLength(0);
    expect(screen.getByTestId("selection").textContent).toBe("");
  });

  it("asks for a choice when the words fit several systems", async () => {
    stubVocabulary();
    render(<Step />);
    await describeProblem("bruit");
    await screen.findByText(/Plusieurs systèmes peuvent/);
    expect(checkedSystems()).toEqual([]);
    const choices = screen.getByRole("group", { name: /Systèmes évoqués/ });
    expect(choices.querySelectorAll("button").length).toBeGreaterThan(1);
    // Announcements carry no control: a screen reader hears the message only.
    expect(screen.getByRole("status").querySelector("button")).toBeNull();
    fireEvent.click(
      screen.getByRole("button", { name: "Suspension et amortisseurs" }),
    );
    await waitFor(() =>
      expect(checkedSystems()).toEqual([
        expect.stringContaining("Suspension et amortisseurs"),
      ]),
    );
    expect(checkedSymptoms()).toHaveLength(0);
  });

  it("never opens braking for « moteur »", async () => {
    stubVocabulary();
    render(<Step />);
    await describeProblem("Moteur");
    await screen.findByText(/Plusieurs systèmes peuvent/);
    expect(checkedSystems()).toEqual([]);
    expect(
      screen.queryByRole("button", { name: "Système de freinage" }),
    ).toBeNull();
  });

  it("opens nothing on a negated sentence", async () => {
    stubVocabulary();
    render(<Step />);
    await describeProblem("pas de bruit au freinage");
    expect(await screen.findByText(/contient une négation/)).toBeTruthy();
    expect(checkedSystems()).toEqual([]);
    expect(
      screen.getByRole("button", { name: "Système de freinage" }),
    ).toBeTruthy();
  });

  it("says so when no system matches and keeps the list usable", async () => {
    stubVocabulary();
    render(<Step />);
    await describeProblem("zzz qwerty");
    expect(
      await screen.findByText(/Aucun système ne correspond à ces mots/),
    ).toBeTruthy();
    expect(screen.queryByText(/indisponible/)).toBeNull();
    expect(checkedSystems()).toEqual([]);
    expect(screen.getAllByRole("radio")).toHaveLength(SYSTEMS.length);
  });

  it("reports an unreadable vocabulary as unavailable, not as no match, then retries only what is missing", async () => {
    let broken = true;
    const calls = stubVocabulary(
      (url) => broken && url.endsWith("system=suspension"),
    );
    render(<Step />);
    await describeProblem("bruit au freinage");
    expect(
      await screen.findByText(/recherche par description est indisponible/),
    ).toBeTruthy();
    expect(screen.queryByText(/Aucun système ne correspond/)).toBeNull();
    expect(checkedSystems()).toEqual([]);

    broken = false;
    const before = calls.length;
    fireEvent.click(
      screen.getByRole("button", { name: /Réessayer la recherche/ }),
    );
    await waitFor(() =>
      expect(checkedSystems()).toEqual([
        expect.stringContaining("Système de freinage"),
      ]),
    );
    const retried = calls
      .slice(before)
      .filter((url) => !url.endsWith("system=freinage"));
    expect(retried).toEqual([
      "/api/diagnostic-engine/symptoms?system=suspension",
    ]);
  });

  it("reports the WIKI categories as part of the vocabulary", async () => {
    stubVocabulary((url) => url.endsWith("/vocab-clusters"));
    render(<Step />);
    await describeProblem("surchauffe");
    expect(
      await screen.findByText(/recherche par description est indisponible/),
    ).toBeTruthy();
    expect(checkedSystems()).toEqual([]);
  });

  it("does nothing for an empty entry", async () => {
    const calls = stubVocabulary();
    render(<Step />);
    await describeProblem("   ");
    expect(calls).toEqual(["/api/diagnostic-engine/systems"]);
    expect(screen.getByRole("status").textContent).toBe("");
  });

  it("clears the symptoms of the previous system when the words open another", async () => {
    stubVocabulary();
    render(
      <Step
        initial={{
          ...base,
          systemScope: "embrayage",
          symptomSlugs: ["patinage_embrayage"],
        }}
      />,
    );
    expect(screen.getByTestId("selection").textContent).toBe(
      "patinage_embrayage",
    );
    await describeProblem("freinage");
    await waitFor(() =>
      expect(checkedSystems()).toEqual([
        expect.stringContaining("Système de freinage"),
      ]),
    );
    expect(screen.getByTestId("selection").textContent).toBe("");
  });

  it("keeps the selection when the words name the system already open", async () => {
    stubVocabulary();
    render(
      <Step
        initial={{
          ...base,
          systemScope: "freinage",
          symptomSlugs: ["brake_noise_metallic"],
        }}
      />,
    );
    await describeProblem("bruit au freinage");
    await screen.findByText(/Système proposé/);
    expect(screen.getByTestId("selection").textContent).toBe(
      "brake_noise_metallic",
    );
  });

  it("closes the system it proposed when the next words no longer name it", async () => {
    stubVocabulary();
    render(<Step />);
    await describeProblem("embrayage");
    await waitFor(() =>
      expect(checkedSystems()).toEqual([
        expect.stringContaining("Système d'embrayage"),
      ]),
    );
    await describeProblem("zzz qwerty");
    await screen.findByText(/Aucun système ne correspond à ces mots/);
    await waitFor(() => expect(checkedSystems()).toEqual([]));
    await describeProblem("embrayage");
    await screen.findByText(/Système proposé/);
    await describeProblem("pas de bruit au freinage");
    await screen.findByText(/contient une négation/);
    await waitFor(() => expect(checkedSystems()).toEqual([]));
  });

  it("keeps a proposed system the visitor has answered or confirmed", async () => {
    stubVocabulary();
    render(<Step />);
    await describeProblem("freinage");
    fireEvent.click(
      await screen.findByRole("checkbox", { name: /Grincement aigu/ }),
    );
    await describeProblem("zzz qwerty");
    await screen.findByText(/Aucun système ne correspond à ces mots/);
    expect(checkedSystems()).toEqual([
      expect.stringContaining("Système de freinage"),
    ]);
    expect(screen.getByTestId("selection").textContent).not.toBe("");

    cleanup();
    render(<Step />);
    await describeProblem("embrayage");
    await screen.findByText(/Système proposé/);
    fireEvent.click(screen.getByRole("radio", { name: /Système d'embrayage/ }));
    await describeProblem("zzz qwerty");
    await screen.findByText(/Aucun système ne correspond à ces mots/);
    expect(checkedSystems()).toEqual([
      expect.stringContaining("Système d'embrayage"),
    ]);
  });

  it("never closes a system the visitor chose by hand", async () => {
    stubVocabulary();
    render(<Step />);
    fireEvent.click(await screen.findByRole("radio", { name: /^Direction/ }));
    await describeProblem("zzz qwerty");
    await screen.findByText(/Aucun système ne correspond à ces mots/);
    expect(checkedSystems()).toEqual([expect.stringContaining("Direction")]);
  });

  it("sends the typed words nowhere", async () => {
    const calls = stubVocabulary();
    render(<Step />);
    await describeProblem("Grincement bizarre au freinage");
    await screen.findByText(/Système proposé/);
    const fetchMock = vi.mocked(fetch);
    for (const [, init] of fetchMock.mock.calls)
      expect((init as RequestInit | undefined)?.body).toBeUndefined();
    expect(calls.join(" ")).not.toMatch(/grincement|bizarre/i);
    expect(
      calls.every((url) => url.startsWith("/api/diagnostic-engine/")),
    ).toBe(true);
  });
});
