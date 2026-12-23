import { describe, expect, it } from "vitest";
import {
  isUsableZipCode,
  toCountryChoice,
  validateShippingAddress,
} from "~/schemas/checkout.schemas";

/** Pays de l'adresse : valeurs enregistrées, code postal attendu. */
describe("Pays de livraison", () => {
  it.each([
    [undefined, "France"],
    ["", "France"],
    ["FR", "France"],
    ["FRANCE", "France"],
    ["1", "France"],
    ["LA REUNION", "La Réunion"],
    ["Polynesie Francaise", "Polynésie française"],
    ["Autre pays", "Autre pays"],
    ["BELGIQUE", "BELGIQUE"],
  ])("fiche « %s » → %s", (stored, choice) => {
    expect(toCountryChoice(stored)).toBe(choice);
  });

  it.each([
    ["75002", "France", true],
    ["6000", "France", false],
    ["971", "Guadeloupe", false],
    ["1000", "Belgique", true],
    ["SW1A 1AA", "Autre pays", true],
    ["", "Autre pays", false],
  ])("code « %s », %s → %s", (zip, country, usable) => {
    expect(isUsableZipCode(zip, country)).toBe(usable);
  });

  it("le code à corriger est signalé en même temps que les autres champs", () => {
    const errors = validateShippingAddress({
      civility: "M.",
      firstName: "",
      lastName: "Test",
      address: "1 rue de Paris",
      zipCode: "6000",
      city: "Nice",
      country: "France",
      phone: "0102030405",
    });
    expect(errors?.firstName).toBeDefined();
    expect(errors?.zipCode).toEqual([
      "Code postal invalide : 5 chiffres attendus.",
    ]);
  });
});
