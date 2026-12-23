/**
 * La fiche WIKI servie en R1 est contrôlée par le backend sur le texte affiché
 * (`displayedR1Sections`). Ce test passe le même corps dans les vrais filtres de
 * la page : si la page retire un passage que le backend compte, il devient rouge.
 */
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import {
  extractEditorialBlocks,
  mergeFaqBlocks,
} from "~/utils/editorial-parser";

const fixture = JSON.parse(
  readFileSync(
    resolve(
      __dirname,
      "../../../packages/seo-role-contracts/src/__fixtures__/r1-displayed-text.json",
    ),
    "utf8",
  ),
) as { html: string; displayed: Record<string, string> };

/** Texte visible d'un fragment, sans l'intertitre de section. */
function visibleText(html: string): string {
  const doc = new DOMParser().parseFromString(html, "text/html");
  doc.querySelector("h3")?.remove();
  return Array.from(doc.body.querySelectorAll("p, li"))
    .map((node) => (node.textContent ?? "").replace(/\s+/g, " ").trim())
    .join(" ");
}

describe("texte de la fiche WIKI affiché par la page R1", () => {
  it("affiche exactement ce que le backend compte", () => {
    const blocks = extractEditorialBlocks(fixture.html);
    const faq = mergeFaqBlocks(blocks.faqSection, [])
      .map(({ question, answer }) => `${question} ${answer}`)
      .join(" ");

    expect({
      "R3_CONSEILS/function": blocks.locationSection.map(visibleText).join(" "),
      "R4_REFERENCE/variants": visibleText(blocks.chooseSection[0] ?? ""),
      "R6_GUIDE_ACHAT/selection_criteria": visibleText(
        blocks.chooseSection[1] ?? "",
      ),
      "R6_GUIDE_ACHAT/quality_tiers": blocks.priceSection
        .map(visibleText)
        .join(" "),
      "R3_CONSEILS/faq": faq,
    }).toEqual(fixture.displayed);
    expect(blocks.unmatched).toEqual([]);
  });
});
