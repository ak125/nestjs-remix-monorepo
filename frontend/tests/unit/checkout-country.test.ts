import { describe, expect, it } from "vitest";
import {
  isUsableZipCode,
  restoreLeadingZero,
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
    ["corse", "Corse"],
    ["MONACO", "Monaco"],
    // Outre-mer : hors de la liste, la valeur enregistrée part telle quelle au
    // serveur, qui la refuse.
    ["LA REUNION", "LA REUNION"],
    ["Polynésie française", "Polynésie française"],
    ["Autre pays", "Autre pays"],
    ["BELGIQUE", "BELGIQUE"],
  ])("fiche « %s » → %s", (stored, choice) => {
    expect(toCountryChoice(stored)).toBe(choice);
  });

  it.each([
    ["75002", "France", true],
    ["6000", "France", false],
    ["2000", "Corse", false],
    ["97110", "Guadeloupe", true],
    ["1000", "Belgique", true],
    ["SW1A 1AA", "Autre pays", true],
    ["", "Autre pays", false],
  ])("code « %s », %s → %s", (zip, country, usable) => {
    expect(isUsableZipCode(zip, country)).toBe(usable);
  });

  it.each([
    ["6000", "France", "06000"],
    ["1000", "1", "01000"],
    ["9100", "", "09100"],
    ["600", "France", "600"],
    ["0600", "France", "0600"], // « 00600 » serait un code militaire
    ["75001", "France", "75001"],
    ["6A00", "France", "6A00"],
    ["1000", "BELGIQUE", "1000"],
    ["1000", "Autre pays", "1000"],
    ["9800", "Monaco", "9800"],
  ])("zéro perdu : « %s », pays « %s » → %s", (zip, country, restored) => {
    expect(restoreLeadingZero(zip, country)).toBe(restored);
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
