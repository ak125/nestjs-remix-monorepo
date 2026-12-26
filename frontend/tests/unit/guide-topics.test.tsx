import { cleanup, render, screen } from "@testing-library/react";
import { type ReactElement } from "react";
import { MemoryRouter } from "react-router";
import { afterEach, describe, expect, it } from "vitest";
import { type GammeConseil } from "~/components/blog/conseil/section-config";
import { GuideText } from "~/components/guide/GuideText";
import { MiniDiagnosticTable } from "~/components/guide/MiniDiagnosticTable";
import { errorDrawings, topicDrawings } from "~/components/guide/step-drawings";

afterEach(cleanup);

const section = (sectionType: string, content: string): GammeConseil => ({
  title: "Titre",
  content,
  sectionType,
  order: null,
  qualityScore: null,
  sources: [],
});
const show = (element: ReactElement) =>
  render(<MemoryRouter>{element}</MemoryRouter>);
const names = (found: (string | undefined)[]) =>
  found.map((f) => f?.split("/").pop());

describe("sujets du guide", () => {
  it("met en alerte le symptôme dont le texte demande l'arrêt", () => {
    show(
      <MiniDiagnosticTable
        section={section(
          "S2_DIAG",
          "<ul><li><strong>Niveau d'huile bas</strong> : lire la jauge.</li><li><strong>Témoin rouge</strong> : s'arrêter immédiatement.</li></ul>",
        )}
      />,
    );
    const alert = screen.getByText("Arrêt en sécurité").parentElement!;
    expect(alert.textContent).toContain("Témoin rouge");
    expect(alert.textContent).not.toContain("Niveau");
  });

  it("ne montre une goutte que si la ligne nomme un liquide", () => {
    const { container } = show(
      <MiniDiagnosticTable
        section={section(
          "S2_DIAG",
          "<ul><li><strong>Surchauffe sans fuite visible</strong> : pompe usée.</li><li><strong>Consommation d'huile</strong> : joint usé.</li></ul>",
        )}
      />,
    );
    const drops = [...container.querySelectorAll(".lucide-droplets")];
    expect(drops).toHaveLength(1);
    expect(drops[0].closest("div")?.textContent).toContain("huile");
  });

  it("n'invente aucune alerte", () => {
    show(
      <MiniDiagnosticTable
        section={section(
          "S2_DIAG",
          "<ul><li><strong>Bruit</strong> : arrêt du moteur difficile.</li><li><strong>Fuite</strong> : essuyer.</li></ul>",
        )}
      />,
    );
    expect(screen.queryByText("Arrêt en sécurité")).toBeNull();
  });

  it("rend à cocher la seule liste annoncée comme préparation", () => {
    const list = "<ul><li>Une clé</li><li>Un chiffon</li></ul>";
    show(
      <GuideText section={section("S1", `<p>À réunir avant :</p>${list}`)} />,
    );
    expect(screen.getAllByRole("checkbox")).toHaveLength(2);
    expect(screen.getByText("À réunir avant")).toBeTruthy();
    cleanup();
    show(<GuideText section={section("S1", `<p>Le filtre :</p>${list}`)} />);
    expect(screen.queryByRole("checkbox")).toBeNull();
  });

  it("choisit un dessin par sujet, une seule fois", () => {
    expect(
      names(topicDrawings(["Niveau d'huile", "Niveau d'huile", "Bruit"])),
    ).toEqual(["niveau-huile.svg", undefined, undefined]);
    expect(
      names(
        errorDrawings([
          "Laisser l'ancienne bague d'étanchéité collée",
          "Serrer le filtre avec l'outil de dépose",
          "Déposer le filtre trop vite",
        ]),
      ),
    ).toEqual(["joint-double.svg", "cle-serrage.svg", undefined]);
  });
});
