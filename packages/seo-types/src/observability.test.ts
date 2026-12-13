import { describe, it } from "node:test";
import assert from "node:assert/strict";

import {
  GA4DailyRowSchema,
  GA4_DIMENSION_ABSENT,
  GA4_DIMENSION_AGGREGATED,
  isGa4DimensionAbsent,
  isGa4UrlPagePath,
  normalizeGa4Channel,
  normalizeGa4PagePath,
} from "./observability.js";

/**
 * GA4 2027 : la chaîne vide remplace `(not set)` (annonce Google du
 * 11 déc. 2026). Les deux formes doivent donner la même valeur stockée.
 */
describe("dimension GA4 absente — une seule représentation", () => {
  const absentes = [undefined, null, "", "   ", "(not set)", "(Not Set)"];

  it("les formes d'avant et d'après 2027 sont toutes reconnues absentes", () => {
    for (const v of absentes) assert.equal(isGa4DimensionAbsent(v), true);
  });

  it("canal absent → (not set), jamais un canal organique", () => {
    for (const v of absentes) {
      assert.equal(normalizeGa4Channel(v), GA4_DIMENSION_ABSENT);
    }
    assert.equal(GA4_DIMENSION_ABSENT, "(not set)");
  });

  it("canaux réels conservés (minuscules), inconnus compris", () => {
    const cas: Array<[string, string]> = [
      ["Organic Search", "organic search"],
      ["Organic Social", "organic social"],
      ["Organic Shopping", "organic shopping"],
      ["Direct", "direct"],
      ["Unassigned", "unassigned"],
      ["(other)", "(other)"],
      ["AI Assistant", "ai assistant"],
      ["Canal Futur 2028", "canal futur 2028"],
    ];
    for (const [brut, attendu] of cas) {
      assert.equal(normalizeGa4Channel(brut), attendu);
      assert.equal(isGa4DimensionAbsent(brut), false);
    }
  });

  it("page d'accueil / distincte d'un chemin absent", () => {
    assert.equal(normalizeGa4PagePath("/"), "/");
    assert.equal(isGa4DimensionAbsent("/"), false);
    assert.equal(isGa4UrlPagePath("/"), true);
    for (const v of absentes) {
      assert.equal(normalizeGa4PagePath(v), GA4_DIMENSION_ABSENT);
      assert.equal(isGa4UrlPagePath(v), false);
    }
  });

  it("chemin réel inchangé ; ligne agrégée (other) conservée mais non-URL", () => {
    assert.equal(
      normalizeGa4PagePath("/pieces/Frein-1.html"),
      "/pieces/Frein-1.html",
    );
    assert.equal(normalizeGa4PagePath(GA4_DIMENSION_AGGREGATED), "(other)");
    assert.equal(isGa4UrlPagePath(GA4_DIMENSION_AGGREGATED), false);
    assert.equal(isGa4UrlPagePath(GA4_DIMENSION_ABSENT), false);
  });
});

describe("GA4DailyRowSchema — contrat réellement stocké", () => {
  const ligne = {
    date: "2026-12-10",
    page: "/pieces/demarreur-2.html",
    channel: "organic search",
    sessions: 3,
    conversions: 1,
    bounce_rate: 0.5,
    avg_session_duration: 42,
  };

  it("accepte un pagePath (pas une URL absolue), / et la valeur absente", () => {
    assert.equal(GA4DailyRowSchema.safeParse(ligne).success, true);
    assert.equal(
      GA4DailyRowSchema.safeParse({ ...ligne, page: "/" }).success,
      true,
    );
    assert.equal(
      GA4DailyRowSchema.safeParse({
        ...ligne,
        page: GA4_DIMENSION_ABSENT,
        channel: GA4_DIMENSION_ABSENT,
      }).success,
      true,
    );
  });

  it("canal manquant : rejeté, plus de défaut organic", () => {
    const { channel: _omis, ...sansCanal } = ligne;
    assert.equal(GA4DailyRowSchema.safeParse(sansCanal).success, false);
    assert.equal(
      GA4DailyRowSchema.safeParse({ ...ligne, channel: "" }).success,
      false,
    );
    assert.equal(
      GA4DailyRowSchema.safeParse({ ...ligne, page: "" }).success,
      false,
    );
  });
});
