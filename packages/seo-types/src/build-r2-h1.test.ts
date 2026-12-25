import assert from "node:assert/strict";
import { describe, it } from "node:test";

import { buildR2H1Emitted, buildR2VehicleLabel } from "./build-r2-h1.js";

const title = "Filtre à huile Renault Clio III 1.5 dCi 86 ch";

type Year = string | number | null | undefined;

describe("buildR2H1Emitted — titre servi + années", () => {
  const cases: Array<[string, Year, Year, string]> = [
    ["début et fin", "2005", "2012", `${title} (2005-2012)`],
    ["années numériques", 2005, 2012, `${title} (2005-2012)`],
    ["fin absente (null)", "2012", null, `${title} à partir de 2012`],
    ["fin absente (vide)", "2012", "", `${title} à partir de 2012`],
    ["une seule année", "2012", "2012", `${title} (2012)`],
    ["début absent", null, "2012", title],
    ["aucune date", undefined, undefined, title],
    ["dates illisibles", "0", "undefined", title],
  ];
  for (const [name, yearFrom, yearTo, expected] of cases) {
    it(name, () => {
      assert.equal(buildR2H1Emitted({ title, yearFrom, yearTo }), expected);
    });
  }

  it("garde le code moteur du titre départagé", () => {
    assert.equal(
      buildR2H1Emitted({
        title: `${title} K9K 770`,
        yearFrom: "2005",
        yearTo: "2012",
      }),
      `${title} K9K 770 (2005-2012)`,
    );
  });
});

describe("buildR2VehicleLabel — gamme sans gabarit de titre", () => {
  it("assemble les mêmes éléments que le gabarit", () => {
    assert.equal(
      buildR2VehicleLabel({
        gammeName: "Filtre à huile",
        marque: "RENAULT",
        modele: "CLIO III",
        typeName: "1.5 dCi",
        powerPs: "86",
        fuel: "Diesel",
      }),
      title,
    );
  });

  it("n'écrit ni « undefined » ni double espace sans puissance ni carburant", () => {
    assert.equal(
      buildR2VehicleLabel({
        gammeName: "Débitmètre d'air",
        marque: "BMW",
        modele: "X1 (E84)",
        typeName: "sDrive 18 d",
      }),
      "Débitmètre d'air BMW X1 (E84) sDrive 18 d",
    );
  });
});
