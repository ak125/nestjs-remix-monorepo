import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import GammeChecklist from "~/components/gamme/GammeChecklist";
import GammeQuickNav from "~/components/gamme/GammeQuickNav";
import { extractEditorialBlocks, readRoleNote } from "~/utils/editorial-parser";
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

describe("Usure et périodicité, lues dans la rubrique « rôle »", () => {
  const rubrique = (titre: string, ...paragraphes: string[]) =>
    `<h2>${titre}</h2>` +
    paragraphes.map((p) => `<p>${p}</p>`).join("") +
    "<h2>Types</h2><p>Un disque usé ne se lit pas ici.</p>";
  const DISQUE = "Disque de frein voiture : rôle, types et références";
  const actuel =
    "Un disque usé ou voilé allonge la distance de freinage. Sa durée de vie moyenne est de <strong>60 000 à 80 000 km</strong> en usage mixte.";
  const actuelAffiche =
    "Un disque usé ou voilé allonge la distance de freinage. Sa durée de vie moyenne est de 60 000 à 80 000 km en usage mixte.";
  const promesses =
    " Chez nous, 137 000 pièces 100 % compatibles. Livraison sous 24 à 48h. Comptez 30 à 100 €.";
  it.each([
    ["texte actuel", DISQUE, actuel, actuelAffiche],
    [
      "débuts gardés, suite changée",
      "Disque de frein voiture : son rôle",
      "Un disque usé freine moins bien. Sa durée de vie moyenne est variable : elle dépend des trajets.",
    ],
    [
      "phrases entièrement reformulées",
      "Le rôle du disque",
      "Quand il s'amincit, le freinage perd en force. Il tient plus ou moins longtemps selon la conduite.",
    ],
  ])(
    "disque, %s : affiche la base, sans ses promesses",
    (_cas, titre, p, attendu = p) => {
      expect(
        readRoleNote(
          82,
          rubrique(titre, "Le disque ralentit la roue.", p + promesses),
        ),
      ).toBe(attendu);
    },
  );
  it("huile : affiche la phrase de la base, ou rien", () => {
    const p =
      "Le filtre retient les impuretés. Il se remplace lors de la vidange, aux échéances du constructeur.";
    expect(readRoleNote(7, rubrique("Filtre à huile : son rôle", p))).toBe(p);
    expect(
      readRoleNote(
        7,
        rubrique(
          "Filtre à huile : rôle",
          p,
          "Les moteurs 1.5 dCi ont une cartouche.",
        ),
      ),
    ).toBeNull();
  });
  it.each([
    ["autre gamme", 8, rubrique(DISQUE, "Rôle.", actuel)],
    ["rubrique absente", 82, "<h2>Types</h2><p>Un disque usé.</p>"],
    ["promesses seules", 82, rubrique(DISQUE, "Pièces 100 % compatibles.")],
    ["texte vide", 7, ""],
    ["texte absent", 82, null],
  ])("n'affiche rien : %s", (_cas, gamme, html) => {
    expect(readRoleNote(gamme, html)).toBeNull();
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
