import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";

import GammeFaq from "~/components/gamme/GammeFaq";
import {
  extractEditorialBlocks,
  mergeFaqBlocks,
} from "~/utils/editorial-parser";
import { selectComplementaryFaq } from "~/utils/r1-faq-merge";

vi.stubGlobal(
  "IntersectionObserver",
  class {
    observe() {}
    disconnect() {}
  },
);

const question = "Comment vérifier le niveau d'huile après la vidange ?";
const html =
  "<h2>Rôle</h2><p>Le filtre retient les impuretés de l'huile.</p>" +
  "<h2>Variantes</h2><p>Filtre vissé ou cartouche.</p>" +
  "<h2>Questions fréquentes</h2><h3>" +
  question +
  "</h3><p>Avant d'intervenir</p><ul><li>Garer sur une <strong>surface plane</strong>.</li><li>Attendre dix minutes.</li></ul>" +
  "<ol><li>Lire la jauge.</li><li>Compléter si besoin.</li></ol><p>Suivre la notice.</p>";
const read = (source: string) =>
  selectComplementaryFaq({
    gammeId: 7,
    questions: mergeFaqBlocks(extractEditorialBlocks(source).faqSection, []),
    sections: [],
    checks: [],
  });

describe("R1, structure des réponses de la fiche", () => {
  it("ne laisse jamais « ? » ou « : » seul à la ligne", () => {
    render(
      <GammeFaq
        items={[
          { question: "Filtre : quand le changer ?", answer: "À la vidange." },
        ]}
      />,
    );
    expect(screen.getByRole("button").textContent).toBe(
      "Filtre\u00a0: quand le changer\u00a0?",
    );
  });

  it("garde les paragraphes, les listes et leur ordre", () => {
    const [item] = read(html);
    expect(item.blocks).toEqual([
      { type: "text", text: "Avant d'intervenir" },
      {
        type: "list",
        ordered: false,
        items: ["Garer sur une surface plane.", "Attendre dix minutes."],
      },
      {
        type: "list",
        ordered: true,
        items: ["Lire la jauge.", "Compléter si besoin."],
      },
      { type: "text", text: "Suivre la notice." },
    ]);
    expect(item.answer).toBe(
      "Avant d'intervenir Garer sur une surface plane. Attendre dix minutes. Lire la jauge. Compléter si besoin. Suivre la notice.",
    );
  });

  it("laisse une réponse d'un seul paragraphe inchangée", () => {
    const [item] = read(
      "<h2>FAQ</h2><h3>" +
        question +
        "</h3><p>Lire la <em>jauge</em>, moteur froid.</p>",
    );
    expect(item).toEqual({
      question,
      answer: "Lire la jauge, moteur froid.",
    });
  });

  it("filtre le texte des listes comme celui des paragraphes", () => {
    expect(
      read(
        "<h2>FAQ</h2><h3>" +
          question +
          "</h3><p>Regarder dessous.</p><ul><li>Le filtre fuit.</li></ul>",
      ),
    ).toEqual([]);
  });

  it("affiche puces et étapes numérotées", () => {
    const { container } = render(<GammeFaq items={read(html)} />);
    fireEvent.click(screen.getByText(question));
    expect(container.querySelectorAll("ul.list-disc > li")).toHaveLength(2);
    expect(container.querySelectorAll("ol.list-decimal > li")).toHaveLength(2);
  });

  it("affiche la rubrique « Rôle » de la fiche avant les variantes", () => {
    const blocks = extractEditorialBlocks(html);
    expect(blocks.chooseSection.map((b) => b.slice(0, 13))).toEqual([
      "<h3>Rôle</h3>",
      "<h3>Variantes",
    ]);
    // Titre ancien, mêlé à d'autres sujets : toujours hors de la page.
    const old = extractEditorialBlocks(
      "<h2>Filtre à huile voiture : rôle, types et références</h2><p>Texte.</p>",
    );
    expect(old.chooseSection).toEqual([]);
    expect(old.locationSection).toHaveLength(1);
  });
});
