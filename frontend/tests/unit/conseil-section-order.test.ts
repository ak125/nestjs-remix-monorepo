import { describe, it, expect } from "vitest";

import { orderConseilSections } from "~/components/blog/conseil/section-config";

/**
 * Ordre d'affichage du corps d'une page conseil (R3).
 *
 * L'API sert le corps dans l'ordre S2, S3, S4_DEPOSE, S4_REPOSE, S6, S5,
 * S_GARAGE, S2_DIAG, S7, S8. La maquette R3 place le diagnostic rapide
 * (S2_DIAG) juste après les signes d'usure (S2) et les erreurs (S5) avant la vérification (S6).
 */

const section = (sectionType: string | null, title = sectionType ?? "?") => ({
  sectionType,
  title,
});

const types = (sections: { sectionType: string | null }[]) =>
  sections.map((s) => s.sectionType);

describe("orderConseilSections", () => {
  it("place le diagnostic rapide juste après les signes d'usure", () => {
    const served = [
      "S2",
      "S3",
      "S4_DEPOSE",
      "S4_REPOSE",
      "S6",
      "S5",
      "S_GARAGE",
      "S2_DIAG",
      "S7",
      "S8",
    ].map((t) => section(t));

    expect(types(orderConseilSections(served))).toEqual([
      "S2",
      "S2_DIAG",
      "S3",
      "S4_DEPOSE",
      "S4_REPOSE",
      "S5",
      "S6",
      "S_GARAGE",
      "S7",
      "S8",
    ]);
  });

  it("ne change rien pour une gamme sans diagnostic rapide ni garage", () => {
    const served = [
      "S2",
      "S3",
      "S4_DEPOSE",
      "S4_REPOSE",
      "S5",
      "S6",
      "S7",
      "S8",
    ];

    expect(types(orderConseilSections(served.map((t) => section(t))))).toEqual(
      served,
    );
  });

  it("garde l'ordre reçu entre sections de même type ou de type inconnu", () => {
    const served = [
      section("S8", "faq"),
      section("S_FUTUR", "a"),
      section(null, "b"),
      section("S2", "usure"),
      section("S_FUTUR", "c"),
    ];

    expect(orderConseilSections(served).map((s) => s.title)).toEqual([
      "usure",
      "faq",
      "a",
      "b",
      "c",
    ]);
  });

  it("ne modifie pas le tableau reçu", () => {
    const served = [section("S8"), section("S2")];
    orderConseilSections(served);

    expect(types(served)).toEqual(["S8", "S2"]);
  });
});
