import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";

import { siteTrustClaims } from "~/components/pieces/hero/site-trust-claims";

/** Mandat IC-10, décisions de Marwane du 24 décembre 2026. */
describe("Étiquettes du site", () => {
  it("délai d'expédition des pages de pièces", () => {
    expect(siteTrustClaims(null).find((c) => c.id === "shipping")?.label).toBe(
      "Expédié sous 24-48h",
    );
  });

  it.each([
    "components/checkout/CheckoutOrderSummary.tsx",
    "components/checkout/CheckoutPaiementSection.tsx",
    "routes/checkout.tsx",
    "components/pieces/R1TrustStrip.tsx",
    "components/home/HeroSection.tsx",
    "components/home/WhyAutomecanikSection.tsx",
    "routes/pieces.$slug.tsx",
  ])("%s : « Sélection par véhicule »", (path) => {
    const source = readFileSync(join(__dirname, "../../app", path), "utf8");
    expect(source).toContain("Sélection par véhicule");
    expect(source).not.toMatch(/Compatibilit[eé] v[eé]rifi[eé]e/);
  });
});
