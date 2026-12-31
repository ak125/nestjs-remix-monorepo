import { cleanup, render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router";
import { afterEach, describe, expect, it } from "vitest";

import { prepareSections } from "~/components/blog/conseil/section-blocks";
import { GuideParts } from "~/components/guide/GuideParts";

afterEach(cleanup);

/**
 * Pages conseil, bloc « Pièces complémentaires » (S7).
 *
 * Défaut relevé le 2026-12-31 : ce bloc commence par trois questions de modèle,
 * retirées à l'affichage. La réponse à « Peut-on rouler… » réécrite pour les
 * mâchoires et le kit de freins arrière était retirée avec elles.
 */
const TEMPLATE_ANSWER =
  "Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.";

const question = (name: string, answer: string) =>
  `<div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">${name}</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">${answer}</p></div></div>`;

const faq = (...questions: string[]) =>
  `<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage">${questions.join("")}</div>`;

const templateFaq = (part: string, answer: string) =>
  faq(
    question(
      `Quel est le prix d'un ${part} ?`,
      "Le prix varie selon le véhicule et la marque.",
    ),
    question(
      `Comment savoir si mon ${part} est à changer ?`,
      "Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus.",
    ),
    question(`Peut-on rouler avec un ${part} défaillant ?`, answer),
  );

const PARTS =
  '<hr>- <b><a href="/pieces/cylindre-de-roue-277.html">Cylindre de roue</a></b>.<br>- <b><a href="/pieces/boulon-de-roue-657.html">Boulon de roue</a></b>.';

const prepare = (content: string) =>
  prepareSections([
    {
      title: "Pièces complémentaires",
      html: content,
      sectionType: "S7",
      anchor: "pieces-complementaires",
    },
  ] as unknown as Parameters<typeof prepareSections>[0]);

/** Même chemin que la page : préparation de la section, puis affichage. */
const shown = (content: string) => {
  const [section] = prepare(content);
  const { container } = render(
    <MemoryRouter>
      <GuideParts
        section={{
          title: section.title,
          content: section.html,
          sectionType: "S7",
          order: 7,
          qualityScore: null,
          sources: [],
          anchor: section.anchor,
        }}
      />
    </MemoryRouter>,
  );
  return container.textContent ?? "";
};

describe("GuideParts — consigne « peut-on rouler »", () => {
  it.each([
    [
      "mâchoires de frein",
      "Si une défaillance des mâchoires est suspectée, arrêtez-vous en sécurité. En cas de freinage anormal, de fuite, de roue bloquée ou de pédale molle, ne repartez pas et faites dépanner la voiture.",
    ],
    [
      "kit de freins arrière",
      "Non. Ne roulez pas si du liquide de frein fuit, si la pédale est molle, si une roue chauffe ou se bloque, ou si le frein à main ne tient plus. Faites contrôler les freins avant de reprendre la route.",
    ],
  ])("affiche la réponse écrite pour : %s", (part, answer) => {
    const text = shown(templateFaq(part, answer) + PARTS);
    expect(text).toContain(answer);
    expect(text).toContain("Peut-on rouler en cas de défaillance ?");
    // Placée avant les pièces, qui restent toutes affichées.
    expect(text.indexOf(answer)).toBeLessThan(text.indexOf("Cylindre de roue"));
    expect(screen.getAllByRole("link")).toHaveLength(2);
    // Les deux autres questions de modèle restent retirées.
    expect(text).not.toContain("Le prix varie");
    expect(text).not.toContain("Les signes d'usure");
    expect(text).not.toContain(`un ${part}`);
  });

  it("n'affiche toujours pas la réponse de modèle", () => {
    const text = shown(templateFaq("neiman", TEMPLATE_ANSWER) + PARTS);
    expect(text).not.toContain("Cela dépend");
    expect(text).not.toContain("Peut-on rouler");
    expect(text).toContain("Cylindre de roue");
  });

  it("ne reprend pas un bloc écrit hors modèle, déjà traité dans les questions de la page", () => {
    const text = shown(
      faq(
        question(
          "Peut-on rouler avec un émetteur d'embrayage qui fuit ?",
          "C'est fortement déconseillé.",
        ),
      ) + PARTS,
    );
    expect(text).not.toContain("fortement déconseillé");
    expect(text).toContain("Cylindre de roue");
  });

  it("garde la consigne quand la section n'a aucune pièce", () => {
    const text = shown(templateFaq("neiman", "Non, ne roulez pas."));
    expect(text).toContain("Non, ne roulez pas.");
    expect(text).not.toContain("Aucune pièce complémentaire");
    expect(text).not.toContain("restent à vérifier");
  });

  it("retire la section quand elle n'a ni pièce ni consigne", () => {
    expect(prepare(templateFaq("neiman", TEMPLATE_ANSWER))).toEqual([]);
  });
});
