import { describe, expect, it } from "vitest";
import { matchSymptomText } from "~/components/diagnostic-wizard/symptom-text-match";
import {
  CATEGORIES,
  SYMPTOMS_BY_SYSTEM,
  SYSTEMS,
} from "./fixtures/diagnostic-vocabulary";

const vocabulary: Parameters<typeof matchSymptomText>[1] = {
  systems: SYSTEMS,
  symptomsBySystem: SYMPTOMS_BY_SYSTEM,
  categories: CATEGORIES,
};
const match = (text: string) => matchSymptomText(text, vocabulary);

describe("free-text entry of the symptom step (validated vocabulary only)", () => {
  it.each([
    "bruit au freinage",
    "Bruit au freinage",
    "  bruit    au   freinage  ",
    "BRUIT AU FREINAGE",
    "bruit-freinage",
    "freinage",
    "FREINAGE",
    "Système de freinage",
  ])("opens the braking system for %j", (text) => {
    expect(match(text)).toEqual({ kind: "single", system: "freinage" });
  });

  it.each([
    ["échappement", "echappement"],
    ["ECHAPPEMENT", "echappement"],
    ["l'embrayage", "embrayage"],
    ["l’embrayage", "embrayage"],
    ["bruit d’échappement", "echappement"],
    ["Éclairage", "eclairage"],
  ])("ignores case, accents and apostrophes: %j", (text, system) => {
    expect(match(text)).toEqual({ kind: "single", system });
  });

  it("keeps a lone generic word ambiguous", () => {
    const result = match("bruit");
    expect(result.kind).toBe("choices");
    if (result.kind !== "choices") return;
    expect(result.negated).toBe(false);
    expect(result.systems.length).toBeGreaterThan(1);
    expect(result.systems).toContain("freinage");
    expect(result.systems).toContain("suspension");
  });

  it("never picks braking for the word moteur", () => {
    const result = match("moteur");
    expect(result.kind).toBe("choices");
    if (result.kind !== "choices") return;
    expect(result.systems).not.toContain("freinage");
    expect(result.systems.length).toBeGreaterThan(1);
  });

  it.each([
    "pas de bruit au freinage",
    "aucun bruit au freinage",
    "bruit au freinage ? non",
    "ça ne freine plus, bruit au freinage",
  ])("opens nothing on a negated sentence: %j", (text) => {
    expect(match(text)).toEqual({
      kind: "choices",
      systems: ["freinage"],
      negated: true,
    });
  });

  it.each(["", "   ", "?!"])("reports an empty entry: %j", (text) => {
    expect(match(text)).toEqual({ kind: "empty" });
  });

  it.each(["zzz qwerty", "le la les", "électricité"])(
    "reports no match rather than a guess: %j",
    (text) => {
      expect(match(text)).toEqual({ kind: "none" });
    },
  );

  it("offers every system sharing a symptom label", () => {
    expect(match("perte de puissance")).toEqual({
      kind: "choices",
      systems: ["distribution", "echappement", "filtration", "injection"],
      negated: false,
    });
  });

  it("opens the system whose validated symptom label was typed in full", () => {
    expect(match("difficulté passage vitesses")).toEqual({
      kind: "single",
      system: "embrayage",
    });
  });

  it("keeps a named system beside a better symptom match", () => {
    expect(match("démarrage difficile")).toEqual({
      kind: "choices",
      systems: ["demarrage_charge", "injection"],
      negated: false,
    });
    expect(match("bruit sourd côté roue sur dos d'âne au freinage")).toEqual({
      kind: "choices",
      systems: ["freinage", "suspension"],
      negated: false,
    });
  });

  it("does not count grammar words as a match", () => {
    expect(match("le moteur")).toEqual(match("moteur"));
    expect(match("il est dans la voiture")).toEqual({ kind: "none" });
    expect(match("ma voiture, mon véhicule")).toEqual({ kind: "none" });
  });

  it("uses a WIKI category only for a system the engine offers", () => {
    expect(match("surchauffe")).toEqual({
      kind: "single",
      system: "refroidissement",
    });
    expect(
      matchSymptomText("surchauffe", { ...vocabulary, categories: [] }),
    ).toEqual({ kind: "none" });
    // « moteur » and « électricité » are WIKI categories, not offered systems.
    expect(match("claquements fumées").kind).not.toBe("single");
  });

  it.each([
    ["perte-puissance", 4],
    ["voyant-moteur", 2],
    ["vibrations", 2],
  ])("leaves the home shortcut %j as a choice", (text, atLeast) => {
    const result = match(text);
    expect(result.kind).toBe("choices");
    if (result.kind !== "choices") return;
    expect(result.systems.length).toBeGreaterThanOrEqual(atLeast);
  });

  it("never joins two sources of one system into a sentence nobody wrote", () => {
    // The clutch parts list names « volant moteur » and its WIKI category
    // « vibrations pédale » : read together they would open the clutch for a
    // steering-wheel vibration. Each source is matched on its own.
    const result = match("vibrations dans le volant");
    expect(result.kind).toBe("choices");
    if (result.kind !== "choices") return;
    expect(result.systems).toEqual(
      expect.arrayContaining(["freinage", "embrayage", "direction"]),
    );
  });

  it("only ever returns systems the engine offers", () => {
    const offered = new Set(SYSTEMS.map((system) => system.slug));
    for (const text of ["bruit", "moteur", "voyant", "fuite", "vibration"]) {
      const result = match(text);
      const systems =
        result.kind === "single"
          ? [result.system]
          : result.kind === "choices"
            ? result.systems
            : [];
      for (const system of systems) expect(offered.has(system)).toBe(true);
    }
  });
});
