import { describe, expect, it } from "vitest";
import { extractEditorialBlocks } from "~/utils/editorial-parser";
import { sanitizeForR1Router } from "~/utils/r1-copy-gate";
import { sanitizeEditorialHtml } from "~/utils/sanitize-editorial-html";

describe("R1 oriente vers les résultats véhicule", () => {
  it.each(["Filtre à huile", "Disque de frein", "Plaquettes de frein"])(
    "garde les conseils et les liens de %s",
    (name) => {
      const source =
        "<h2>Choisir " +
        name +
        '</h2><p>Pièces <strong>100&nbsp;%</strong> compatibles</p><ul><li>Compatibilité constructeur vérifiée</li><li>Vérifier le montage</li></ul><p><a href="/conseils" onclick="danger()">Guide</a></p>';
      const [html] = extractEditorialBlocks(source).chooseSection;
      expect(html).toContain(name);
      expect(html).toContain("Vérifier le montage");
      expect(html).toContain('href="/conseils"');
      expect(html).not.toMatch(/100|constructeur vérifiée|onclick/);
      expect(sanitizeEditorialHtml(source)).toContain("100");
    },
  );
  it.each([
    "100% compatibles",
    "Compatibilité vérifiée",
    "Le sélecteur affiche instantanément les pièces",
    "Le code moteur figure en case D.2",
    "Filtres vérifiés compatibles",
  ])("écarte la promesse %s", (claim) => {
    expect(sanitizeForR1Router(claim)).toBeNull();
  });
  it("conserve les réserves de montage", () => {
    const note = "La compatibilité dépend du montage.";
    expect(sanitizeForR1Router(note)).toBe(note);
  });
});
