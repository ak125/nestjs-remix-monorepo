import { describe, expect, it } from "vitest";

import { elidePieceName, lowerPieceName } from "~/lib/seo-utils";

describe("elidePieceName", () => {
  it.each([
    ["de", "alternateur", "d'alternateur"],
    ["le", "alternateur", "l'alternateur"],
    ["de", "étrier de frein", "d'étrier de frein"],
    ["de", "Évaporateur", "d'Évaporateur"],
    ["le", "œillet", "l'œillet"],
    ["de", "huile moteur", "d'huile moteur"],
    ["le", "hayon", "le hayon"],
    ["de", "haut-parleur", "de haut-parleur"],
    ["le", "filtre à huile", "le filtre à huile"],
  ] as const)("%s + %s : %s", (mot, nom, attendu) => {
    expect(elidePieceName(mot, nom)).toBe(attendu);
  });
});

describe("lowerPieceName", () => {
  it.each([
    ["Capteur abs", "capteur ABS"],
    ["Vanne EGR", "vanne EGR"],
    ["Fap", "FAP"],
    ["Absorbeur de choc", "absorbeur de choc"],
    ["Étrier de frein", "étrier de frein"],
  ])("%s : %s", (nom, attendu) => {
    expect(lowerPieceName(nom)).toBe(attendu);
  });
});
