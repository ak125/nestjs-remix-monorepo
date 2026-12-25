import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import GammeChecklist from "~/components/gamme/GammeChecklist";
import GammeQuickNav from "~/components/gamme/GammeQuickNav";
import {
  extractEditorialBlocks,
  readReplacementInterval,
  readWearSigns,
} from "~/utils/editorial-parser";
import { getR1ChoiceRows, retainedReferenceLink } from "~/utils/r1-copy-gate";

vi.mock("~/components/layout", () => ({
  Reveal: ({ children }: { children: React.ReactNode }) => children,
}));
afterEach(cleanup);
describe("Repères d'achat de la gamme", () => {
  const row = { element: "Essieu", howToCheck: "Avant ou arrière" };
  it("sans critère propre, garde ceux de la famille tels quels", () => {
    expect(getR1ChoiceRows()).toEqual([]);
    expect(getR1ChoiceRows({ source: "prompt", data: [] })).toEqual([]);
    const famille = [
      row,
      {
        element: "Type de volant moteur",
        howToCheck: "Vérifier si bi-masse ou simple masse avant commande",
      },
    ];
    expect(getR1ChoiceRows({ source: "fallback", data: famille })).toEqual(
      famille,
    );
  });
  it("écarte les procédures, les promesses de compatibilité, les doublons et les priorités écartées", () => {
    const data = [
      row,
      row,
      { ...row, element: "  " },
      { element: "Boulon", howToCheck: "Dévisser le boulon" },
      { element: "Offre", howToCheck: "100 % compatible" },
      { ...row, element: "Compatibilité huile longlife" },
    ];
    expect(getR1ChoiceRows({ source: "prompt", data }, 7)).toEqual([row]);
  });
  it("huile : garde le clapet anti-retour, tel qu'il est écrit en base", () => {
    const clapet = {
      element: "Présence clapet anti-retour",
      howToCheck:
        "Certains moteurs modernes l'exigent — consultez la fiche technique du véhicule",
    };
    expect(
      getR1ChoiceRows({ source: "prompt", data: [row, clapet] }, 7),
    ).toEqual([row, clapet]);
  });
  it.each(["Type de filtre", "Essieu", "Type de filtration"])(
    "conserve le repère %s",
    (element) => {
      expect(
        getR1ChoiceRows({
          source: "prompt",
          data: [{ element, howToCheck: "Comparer les variantes" }],
        }),
      ).toHaveLength(1);
    },
  );
  it("préserve le lien utile du même bloc", () => {
    const [html] = extractEditorialBlocks(
      '<h2>Types de filtre</h2><ul><li>Dévisser la fixation</li><li>Cartouche</li></ul><p><a href="/aide">Consulter le guide</a></p>',
    ).chooseSection;
    expect(html).toContain('href="/aide"');
    expect(html).toContain("Cartouche");
    expect(html).not.toContain("Dévisser");
  });
  it("ne crée pas de raccourci sans contenu", () => {
    render(<GammeQuickNav hasChoice={false} offerLabel="Prix & Marques" />);
    expect(screen.queryByText("Emplacement")).toBeNull();
    expect(screen.queryByText("Bien choisir")).toBeNull();
    expect(screen.getByText("Véhicule")).toBeTruthy();
  });
  it("cocher tous les points ne confirme aucune compatibilité", () => {
    render(
      <GammeChecklist items={[{ label: row.element, desc: row.howToCheck }]} />,
    );
    const button = screen.getByRole("button");
    fireEvent.click(button);
    expect(button.getAttribute("aria-pressed")).toBe("true");
    expect(screen.queryByText(/Tout validé/)).toBeNull();
    expect(screen.getByText(/conditions de montage/)).toBeTruthy();
  });
});

it("garde uniquement un lien R4 existant et cohérent avec la gamme", () => {
  const blocks = extractEditorialBlocks(
    '<h2>Emplacement</h2><p><a href="/reference-auto/filtre-a-huile">En savoir plus</a></p>',
  );
  expect(retainedReferenceLink(blocks, "filtre-a-huile")).toBe(
    "/reference-auto/filtre-a-huile",
  );
  expect(retainedReferenceLink(blocks, "autre")).toBeNull();
  expect(retainedReferenceLink(blocks)).toBeNull();
  expect(
    retainedReferenceLink(
      { ...blocks, chooseSection: blocks.locationSection },
      "filtre-a-huile",
    ),
  ).toBeNull();
});

describe("Signes d'usure du disque de frein", () => {
  const signes =
    "Un disque usé ou voilé allonge la distance de freinage, transmet des vibrations au volant et détruit prématurément les plaquettes neuves.";
  const texte = `<h2>Disque de frein : rôle</h2><p>Le <strong>disque</strong> ralentit la roue.</p><p>${signes} Sa durée de vie moyenne est de <strong>60 000 à 80 000 km</strong> en usage mixte. Pièces 100 % compatibles.</p>`;
  it("reprend la phrase en base, seule et mot pour mot", () => {
    expect(readWearSigns(82, texte)).toBe(signes);
    expect(readReplacementInterval(82, texte)).toBe(
      "Sa durée de vie moyenne est de 60 000 à 80 000 km en usage mixte.",
    );
  });
  it.each([
    ["autre gamme", 7, texte],
    ["phrase absente", 82, "<p>Le disque ralentit la roue.</p>"],
    ["texte absent", 82, null],
  ])("n'affiche rien : %s", (_cas, gamme, html) => {
    expect(readWearSigns(gamme, html)).toBeNull();
  });
});

describe("Affichage progressif des repères R1", () => {
  const items = Array.from({ length: 6 }, (_, i) => ({
    label: "Point " + (i + 1),
    desc: "Critère " + (i + 1),
  }));
  it("ne propose pas de dépliage si tout tient dans trois cartes", () => {
    render(<GammeChecklist items={items.slice(0, 3)} />);
    expect(screen.queryByRole("button", { expanded: false })).toBeNull();
  });
  it("traite le singulier", () => {
    render(<GammeChecklist items={items.slice(0, 4)} />);
    expect(
      screen.getByRole("button", { name: "Voir le dernier critère" }),
    ).toBeTruthy();
  });
  it("conserve l’ordre et la sélection des cartes supplémentaires", () => {
    render(<GammeChecklist items={items} />);
    const more = screen.getByRole("button", {
      name: "Voir les autres critères (3)",
      expanded: false,
    });
    const extra = document.getElementById(more.getAttribute("aria-controls")!)!;
    expect(extra.querySelectorAll("button")).toHaveLength(3);
    expect(extra.textContent).not.toContain("Point 3");
    fireEvent.click(more);
    const fourth = screen.getByRole("button", { name: /Point 4/ });
    fireEvent.click(fourth);
    fireEvent.click(more);
    fireEvent.click(more);
    expect(fourth.getAttribute("aria-pressed")).toBe("true");
    expect(more.getAttribute("aria-expanded")).toBe("true");
    expect(
      screen
        .getByRole("button", { name: /Point 1/ })
        .getAttribute("aria-pressed"),
    ).toBe("false");
  });
});
