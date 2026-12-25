import { render } from "@testing-library/react";
import { describe, it, expect, vi } from "vitest";
import { type GammeConseil } from "~/components/blog/conseil/section-config";
import { MiniDiagnosticTable } from "~/components/guide/MiniDiagnosticTable";

// HtmlContent dépend du routeur (useLocation) — hors sujet ici.
vi.mock("~/components/seo/HtmlContent", () => ({
  HtmlContent: ({ html, className }: { html: string; className?: string }) => (
    <div data-testid="tableau" className={className}>
      {html}
    </div>
  ),
}));

function section(over: Partial<GammeConseil> = {}): GammeConseil {
  return {
    title: "Diagnostic rapide du alternateur",
    content: "<table></table>",
    sectionType: "S2_DIAG",
    order: 2,
    qualityScore: null,
    sources: [],
    ...over,
  };
}

describe("MiniDiagnosticTable — ancre ADR-027 #diagnostic-rapide", () => {
  it("expose l'ancre stable des 301 R5 et garde l'ancre serveur du TOC", () => {
    const { container } = render(
      <MiniDiagnosticTable
        section={section({ anchor: "diagnostic-rapide-du-alternateur" })}
      />,
    );

    expect(container.querySelectorAll("#diagnostic-rapide")).toHaveLength(1);
    expect(
      container.querySelector("#diagnostic-rapide-du-alternateur"),
    ).not.toBeNull();
  });

  it("sans ancre serveur, l'id de la carte reste dérivé du titre", () => {
    const { container } = render(
      <MiniDiagnosticTable section={section({ anchor: undefined })} />,
    );

    expect(container.querySelectorAll("#diagnostic-rapide")).toHaveLength(1);
    expect(
      container.querySelector("#diagnostic-rapide-du-alternateur"),
    ).not.toBeNull();
  });

  it("titre slugifié en « diagnostic-rapide » : un seul id, pas de doublon", () => {
    const { container } = render(
      <MiniDiagnosticTable
        section={section({ title: "Diagnostic rapide", anchor: undefined })}
      />,
    );

    expect(container.querySelectorAll("#diagnostic-rapide")).toHaveLength(1);
  });

  it("téléphone : le symptôme prend toute la largeur, au-dessus de ses deux colonnes", () => {
    const { getByTestId } = render(<MiniDiagnosticTable section={section()} />);

    expect([...getByTestId("tableau").classList]).toEqual(
      expect.arrayContaining([
        "max-sm:[&_tr]:grid-cols-2",
        "max-sm:[&_tr>:first-child]:col-span-2",
      ]),
    );
  });
});
