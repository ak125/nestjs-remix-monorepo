import { describe, expect, it } from "vitest";
import { guideDateLabel } from "~/utils/date";

const publishedAt = "2024-10-05T12:00:00.000Z";

describe("date en tête d'une page conseil", () => {
  it("fiche datée : « Mis à jour le », au jour écrit dans la fiche", () => {
    expect(
      guideDateLabel({ publishedAt, sheetDates: { updatedAt: "2026-12-24" } }),
    ).toBe("Mis à jour le 24 décembre 2026");
  });

  it("fiche sans date : rien, pas la date de l'ancien texte", () => {
    expect(
      guideDateLabel({ publishedAt, sheetDates: { updatedAt: null } }),
    ).toBeNull();
  });

  it("fiche relue : la relecture n'est jamais affichée", () => {
    const sheetDates = {
      updatedAt: null,
      reviewedAt: "2026-12-24T09:00:00Z",
    };
    expect(guideDateLabel({ publishedAt, sheetDates })).toBeNull();
  });

  it("ancien texte : date de publication, sans changement", () => {
    expect(guideDateLabel({ publishedAt })).toBe("05/10/2024");
  });
});
