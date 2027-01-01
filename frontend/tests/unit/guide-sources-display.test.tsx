import { cleanup, render } from "@testing-library/react";
import { Wrench } from "lucide-react";
import { afterEach, describe, expect, it } from "vitest";
import { SourcesDisclaimer } from "~/components/blog/conseil/SourcesDisclaimer";
import { GuideCard } from "~/components/guide/GuideCard";
import { R6SourcesBlock } from "~/components/guide/R6SourcesBlock";

afterEach(cleanup);

const text = (node: HTMLElement) =>
  (node.textContent ?? "").replace(/\s+/g, " ").trim();

describe("affichage des sources", () => {
  it("guide sans source : aucun bloc", () => {
    const { container } = render(
      <R6SourcesBlock
        sourceType={null}
        sourceVerified={false}
        updatedAt="2026-12-01T00:00:00Z"
      />,
    );
    expect(container.innerHTML).toBe("");
  });

  it("guide avec source réelle : titre et libellé affichés", () => {
    const { container } = render(
      <R6SourcesBlock
        sourceType="Manuel constructeur"
        sourceVerified={false}
        updatedAt="2026-12-01T00:00:00Z"
      />,
    );
    expect(text(container)).toContain("Sources et fiabilite");
    expect(text(container)).toContain("Manuel constructeur");
    expect(text(container)).not.toContain("Verifie par nos experts");
  });

  it.each([undefined, []])(
    "carte sans source (%o) : pas de ligne",
    (sources) => {
      const { container } = render(
        <GuideCard
          icon={Wrench}
          label="Étapes"
          title="Remplacement"
          gradient=""
          border=""
          sources={sources}
        >
          contenu
        </GuideCard>,
      );
      expect(text(container)).not.toContain("Sources");
    },
  );

  it("avertissement sur les couples et intervalles", () => {
    const { container } = render(
      <SourcesDisclaimer sources={[]} meta="" hasValues />,
    );
    expect(text(container)).toBe(
      "Les valeurs de couple et les intervalles de remplacement sont donnés à titre indicatif. Seules les valeurs du constructeur de votre véhicule font foi : consultez son manuel ou un professionnel avant toute intervention.",
    );
    // `text` réduit les espaces : l'insécable se lit sur le texte brut.
    expect(container.textContent).toContain("font foi\u{a0}: consultez");
  });
});
