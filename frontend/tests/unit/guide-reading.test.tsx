import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { type ReactNode } from "react";
import { MemoryRouter } from "react-router";
import { afterEach, describe, expect, it, vi } from "vitest";
import {
  GuideReading,
  heroImageSources,
} from "~/components/blog/conseil/GuideReading";
import {
  givesValue,
  prepareSections,
} from "~/components/blog/conseil/section-blocks";
import { type GammeConseil } from "~/components/blog/conseil/section-config";
import { Sommaire } from "~/components/blog/conseil/Sommaire";
import { SourcesDisclaimer } from "~/components/blog/conseil/SourcesDisclaimer";
import { GuideChecklist } from "~/components/guide/GuideChecklist";
import { GuideErrors } from "~/components/guide/GuideErrors";
import { GuideFaq } from "~/components/guide/GuideFaq";
import { GuideSteps } from "~/components/guide/GuideSteps";
import { GuideText } from "~/components/guide/GuideText";
import { MiniDiagnosticTable } from "~/components/guide/MiniDiagnosticTable";

afterEach(cleanup);

const show = (node: ReactNode) => render(<MemoryRouter>{node}</MemoryRouter>);
const section = (sectionType: string, content: string): GammeConseil => ({
  title: "Titre reçu",
  content,
  sectionType,
  order: null,
  qualityScore: null,
  sources: [],
  anchor: "ancre",
  number: 3,
});

describe("haut de page", () => {
  it("ne propose que les sections présentes, quatre au plus", () => {
    show(
      <GuideReading
        title="Conseil"
        badges={[]}
        chapters={[
          { title: "Quand", anchor: "quand", sectionType: "S2" },
          { title: "Choisir", anchor: "choisir", sectionType: "S3" },
          { title: "Pose", anchor: "pose", sectionType: "S4_REPOSE" },
          { title: "Contrôle", anchor: "controle", sectionType: "S6" },
          { title: "Questions", anchor: "questions", sectionType: "S8" },
        ]}
      />,
    );
    expect(
      screen.getAllByRole("link").map((a) => a.getAttribute("href")),
    ).toEqual(["#quand", "#choisir", "#pose", "#controle"]);
    expect(screen.queryByText("Diagnostic rapide")).toBeNull();
  });

  it("lien vers les pièces : adresse reçue, absent sans adresse", () => {
    show(<GuideReading title="Conseil" badges={[]} chapters={[]} />);
    expect(screen.queryByRole("link")).toBeNull();
    cleanup();
    show(
      <GuideReading
        title="Conseil"
        badges={[]}
        chapters={[]}
        catalogueHref="/pieces/filtre-a-air-8.html"
      />,
    );
    expect(
      screen
        .getByRole("link", { name: "Voir les pièces compatibles" })
        .getAttribute("href"),
    ).toBe("/pieces/filtre-a-air-8.html");
  });

  it("photo HERO : texte alternatif, plein cadre et versions allégées ; le catalogue garde son fond", () => {
    const storage = "https://x.supabase.co/storage/v1/object/public/uploads/";
    const img = (photo?: { src: string; alt: string }) => {
      const { container } = show(
        <GuideReading
          title="Conseil"
          image={`${storage}catalogue.webp`}
          photo={photo}
          badges={[]}
          chapters={[]}
        />,
      );
      return container.querySelector("img");
    };
    const hero = img({ src: `${storage}hero.webp`, alt: "Deux filtres" });
    expect(hero?.alt).toBe("Deux filtres");
    expect(hero?.className).toContain("object-cover");
    expect(hero?.srcset).toContain("hero.webp@webp 480w");
    const catalogue = img();
    expect(catalogue?.className).toContain("object-contain");
    expect(catalogue?.srcset).toContain("catalogue.webp@webp 800w");
  });

  it.each([
    ["introuvable avant l'hydratation : aucun cadre vide", true, 0],
    ["en cours de chargement : gardée", false, 1],
  ])("image %s", (_, complete, shown) => {
    const spy = vi
      .spyOn(HTMLImageElement.prototype, "complete", "get")
      .mockReturnValue(complete);
    const { container } = show(
      <GuideReading
        title="Conseil"
        image="/absente.webp"
        badges={[]}
        chapters={[]}
      />,
    );
    expect(container.querySelectorAll("img")).toHaveLength(shown);
    spy.mockRestore();
  });

  it("mène au diagnostic quand la page en a un", () => {
    show(
      <GuideReading
        title="Conseil"
        badges={[]}
        chapters={[{ title: "D", anchor: "diag", sectionType: "S2_DIAG" }]}
      />,
    );
    expect(
      screen.getByText("Diagnostic rapide").closest("a")?.getAttribute("href"),
    ).toBe("#diag");
  });

  it("numérote le sommaire comme les sections", () => {
    show(
      <Sommaire
        variant="mobile"
        sections={[{ title: "Pose", anchor: "pose", number: 6 }]}
      />,
    );
    expect(screen.getByRole("link", { hidden: true }).textContent).toBe(
      "06Pose",
    );
  });
});

describe("démontage et remontage (S4)", () => {
  it("ont le même surtitre, au-dessus de leur nom", () => {
    for (const [type, name] of [
      ["S4_DEPOSE", "Démontage"],
      ["S4_REPOSE", "Remontage"],
    ]) {
      const [prepared] = prepareSections([
        { sectionType: type, title: "", html: "<p>Texte</p>" },
      ]);
      expect(prepared.title).toBe(name);
      show(
        <GuideSteps
          section={{ ...section(type, prepared.html), title: prepared.title }}
        />,
      );
      expect(screen.getByRole("heading", { name })).toBeTruthy();
      expect(screen.getByText("Pendant l'intervention")).toBeTruthy();
      cleanup();
    }
  });
});

describe("contrôles après le remontage (S6)", () => {
  it("compte et décoche les lignes de la liste", () => {
    show(
      <GuideChecklist
        section={section("S6", "- <b>Premier</b><br>- Second")}
      />,
    );
    expect(screen.getAllByRole("checkbox")).toHaveLength(2);
    fireEvent.click(screen.getByLabelText("Second"));
    expect(screen.getByText("1 / 2")).toBeTruthy();
    fireEvent.click(screen.getByText("Tout décocher"));
    expect(screen.getByText("0 / 2")).toBeTruthy();
  });

  it("affiche l'encart commun avant la liste, dans chaque montage", () => {
    const list =
      "<ul><li><b>Niveau</b> : lire.</li><li><b>Fuites</b> : regarder.</li></ul>";
    const parts = ["Vissé", "Cartouche"].map(
      (name) => `<section data-mounting><h3>${name}</h3>${list}</section>`,
    );
    const { container } = show(
      <GuideChecklist
        section={section(
          "S6",
          `${parts.join("")}<aside><p>Contrôler dans l'ordre.</p></aside>`,
        )}
      />,
    );
    const notice = screen.getByText("Contrôler dans l'ordre.");
    expect(notice.closest("[hidden]")).toBeNull();
    const lists = [...container.querySelectorAll("ul")];
    expect(lists).toHaveLength(2);
    for (const node of lists)
      expect(
        notice.compareDocumentPosition(node) & Node.DOCUMENT_POSITION_FOLLOWING,
      ).toBeTruthy();
  });

  it.each([
    [
      "liste",
      "<p>Contrôler :</p><ul><li><b>Niveau</b> : lire.</li><li>Fuites</li></ul>",
      "Contrôler :\n- Niveau : lire.\n- Fuites",
    ],
    ["texte", "<p>Précaution<br>à conserver</p>", "Précaution\nà conserver"],
  ])(
    "copie les contrôles, une ligne chacun (%s)",
    async (_cas, html, texte) => {
      const writeText = vi.fn().mockResolvedValue(undefined);
      vi.stubGlobal("navigator", { clipboard: { writeText } });
      show(<GuideChecklist section={section("S6", html)} />);
      fireEvent.click(
        screen.getByRole("button", { name: "Copier la checklist" }),
      );
      expect(
        await screen.findByRole("button", { name: "Copié\u{a0}!" }),
      ).toBeTruthy();
      expect(writeText).toHaveBeenCalledWith(texte);
      vi.unstubAllGlobals();
    },
  );

  it("copie refusée par le navigateur : le bouton ne dit pas « Copié »", async () => {
    const writeText = vi.fn().mockRejectedValue(new Error("refus"));
    vi.stubGlobal("navigator", { clipboard: { writeText } });
    show(
      <GuideChecklist
        section={section("S6", "<ul><li>Un</li><li>Deux</li></ul>")}
      />,
    );
    fireEvent.click(
      screen.getByRole("button", { name: "Copier la checklist" }),
    );
    await vi.waitFor(() => expect(writeText).toHaveBeenCalled());
    expect(screen.queryByText("Copié !")).toBeNull();
    vi.unstubAllGlobals();
  });

  it("ne transforme pas un paragraphe en cases à cocher", () => {
    show(
      <GuideChecklist
        section={section("S6", "<p>Précaution<br>à conserver</p>")}
      />,
    );
    expect(screen.queryByRole("checkbox")).toBeNull();
    expect(screen.getByText(/Précaution/)).toBeTruthy();
  });
});

describe("questions fréquentes (S8)", () => {
  it("le bouton suit l'état réel des questions", async () => {
    const { container } = show(
      <GuideFaq
        section={section(
          "S8",
          "<details><summary>Un ?</summary><p>A</p></details><details><summary>Deux ?</summary><p>B</p></details>",
        )}
      />,
    );
    const button = screen.getByRole("button");
    const [one, two] = container.querySelectorAll("details");
    const turn = (item: HTMLDetailsElement, open: boolean) => {
      item.open = open;
      fireEvent(item, new Event("toggle"));
    };
    turn(one, true);
    expect(button.textContent).toBe("Tout déplier");
    turn(two, true);
    expect(button.textContent).toBe("Tout replier");
    turn(one, false);
    expect(button.textContent).toBe("Tout déplier");

    fireEvent.click(button);
    expect([one.open, two.open]).toEqual([true, true]);
    expect(button.textContent).toBe("Tout replier");
    fireEvent.click(button);
    expect([one.open, two.open]).toEqual([false, false]);
    expect(button.textContent).toBe("Tout déplier");
  });
});

describe("erreurs (S5)", () => {
  it("met l'erreur face au bon geste et le cache à la demande", () => {
    show(
      <GuideErrors
        section={section(
          "S5",
          "<ol><li><strong>Erreur A</strong> — risque A → geste A</li><li><strong>Erreur B</strong> — risque B → geste B</li></ol>",
        )}
      />,
    );
    expect(screen.getByText("2 erreurs fréquentes")).toBeTruthy();
    expect(screen.getByText("geste A")).toBeTruthy();
    fireEvent.click(
      screen.getByRole("switch", { name: "Cacher les bons gestes" }),
    );
    expect(screen.queryByText("geste A")).toBeNull();
    fireEvent.click(screen.getAllByText("Voir le bon geste")[0]);
    expect(screen.getByText("geste A")).toBeTruthy();
    expect(screen.queryByText("geste B")).toBeNull();
  });

  it("n'invente pas de bon geste absent du contenu", () => {
    show(
      <GuideErrors
        section={section("S5", "<ul><li>Risque — sans correctif</li></ul>")}
      />,
    );
    expect(screen.getByText("Risque — sans correctif")).toBeTruthy();
    expect(screen.queryByText("Bon geste")).toBeNull();
    expect(screen.queryByRole("switch")).toBeNull();
  });
});

it("diagnostic (S2_DIAG) : le tableau reçu garde ses trois colonnes et tous les contrôles", () => {
  const { container } = show(
    <MiniDiagnosticTable
      section={section(
        "S2_DIAG",
        "<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody>" +
          "<tr><td>Témoin allumé</td><td>Cause A</td><td>Un contrôle ?</td></tr>" +
          "<tr><td>Bruit</td><td>Cause B</td><td>Contrôle documenté</td></tr></tbody></table>",
      )}
    />,
  );
  expect(screen.getByText("Cause A")).toBeTruthy();
  expect(container.querySelectorAll("th")).toHaveLength(3);
  expect(container.querySelectorAll("tbody td")).toHaveLength(6);
  expect(screen.getByText(/^Un contrôle\s\?$/)).toBeTruthy();
  expect(container.querySelectorAll("details")).toHaveLength(0);
  expect(screen.getByText("Contrôle documenté")).toBeTruthy();
  // Téléphone : le tableau défile, les mots ne sont pas coupés.
  const scroller = container
    .querySelector("table")
    ?.closest(".overflow-x-auto");
  expect(scroller?.className).toContain("[overflow-wrap:normal]");
});

describe("listes de lecture", () => {
  it("garde les numéros d'une procédure dans une réponse de la FAQ", () => {
    const { container } = show(
      <GuideFaq
        section={section(
          "S8",
          "<h3>Comment faire ?</h3><ol><li>Déposer.</li><li>Poser.</li></ol>",
        )}
      />,
    );
    const list = container.querySelector("ol");
    expect(list?.children).toHaveLength(2);
    expect(list?.closest("[class*='[&_ol]:list-decimal']")).not.toBeNull();
  });

  it("numérote les étapes d'une section et laisse les puces aux autres", () => {
    const { container, unmount } = show(
      <GuideText
        section={section("S2", "<ol><li>Couper.</li><li>Ouvrir.</li></ol>")}
      />,
    );
    expect(container.querySelector("ol")?.textContent).toBe(
      "1.Couper.2.Ouvrir.",
    );
    unmount();
    const other = show(
      <GuideText
        section={section("S1", "<ul><li>Un</li><li>Deux</li></ul>")}
      />,
    );
    expect(other.container.querySelector("ul")?.textContent).toBe("UnDeux");
  });
});

describe("réserve sur les couples et les intervalles", () => {
  it("reconnaît une valeur donnée, pas une vitesse ni un mot voisin", () => {
    for (const html of [
      "<p>Serrer à <strong>25</strong> Nm.</p>",
      "<p>Entre 2,5 et 3 daN·m.</p>",
      "<p>Tous les 15 000 km ou une fois par an, soit 12&nbsp;mois.</p>",
      "<p>Au plus tard après deux ans.</p>",
      "<p>Peut durer 200 000+ km.</p>",
    ])
      expect(givesValue(html), html).toBe(true);
    for (const html of [
      "<p>Serrer au couple indiqué par la notice.</p>",
      "<p>Rouler à 90 km/h, joint de 3 mm.</p>",
      "<p>Suivre l'intervalle du carnet d'entretien.</p>",
    ])
      expect(givesValue(html), html).toBe(false);
  });

  it("ne parle de valeurs que si la page en donne, et garde le conseil de prudence", () => {
    const text = (hasValues: boolean) => {
      const { container } = show(
        <SourcesDisclaimer sources={[]} meta="date" hasValues={hasValues} />,
      );
      const said = container.textContent ?? "";
      cleanup();
      return said;
    };
    expect(text(true)).toContain(
      "Seules les valeurs du constructeur de votre véhicule font foi",
    );
    expect(text(false)).not.toContain("valeurs de couple");
    expect(text(false)).toContain("Consultez le manuel de votre véhicule");
  });
});

describe("numéros des étapes", () => {
  it("ne réserve pas de place à un dessin absent", () => {
    const { container } = show(
      <GuideSteps
        section={section(
          "S4_DEPOSE",
          "<ol><li>Nettoyer la portée.</li><li>Ouvrir le capot.</li><li>Lever la voiture.</li><li>Fermer.</li></ol>",
        )}
      />,
    );
    const steps = [...container.querySelectorAll("li")];
    expect(steps.map((li) => li.querySelectorAll("img").length)).toEqual([
      1, 0, 0, 0,
    ]);
    // Le numéro est seul dans sa colonne ; le dessin est dans le texte.
    for (const li of steps) expect(li.children[0].tagName).toBe("SPAN");
  });
});

it("image du haut : seules les adresses du stockage reçoivent des versions allégées", () => {
  for (const src of [
    "/img/uploads/a.webp",
    "https://exemple.test/storage/v1/object/public/uploads/a.webp",
  ])
    expect(heroImageSources(src).srcSet).toBeTruthy();
  for (const src of [
    "/images/a.webp",
    "https://exemple.test/img/a.webp",
    "/images/" + " ".repeat(50_000),
  ])
    expect(heroImageSources(src)).toEqual({ src });
});
