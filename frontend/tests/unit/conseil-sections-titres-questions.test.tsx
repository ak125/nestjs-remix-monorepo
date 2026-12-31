/**
 * Page conseil (R3) : les titres de section et les questions de la FAQ sont
 * ceux que l'API envoie. Les composants les affichent sans les réécrire :
 * un titre à corriger se corrige là où il est écrit, pas à l'affichage.
 */
import { renderToString } from "react-dom/server";
import { MemoryRouter } from "react-router";
import { describe, expect, it } from "vitest";

import { ConseilSections } from "~/components/blog/conseil/ConseilSections";
import { type GammeConseil } from "~/components/blog/conseil/section-config";

const section = (sectionType: string, title: string, content: string) =>
  ({
    title,
    content,
    anchor: `ancre-${sectionType.toLowerCase()}`,
    sectionType,
    order: null,
    qualityScore: null,
    sources: [],
  }) as GammeConseil;

const TYPES = [
  "S2",
  "S2_DIAG",
  "S3",
  "S4_DEPOSE",
  "S4_REPOSE",
  "S6",
  "S5",
  "S_GARAGE",
  "S7",
  "S8",
];

const QUESTIONS = [
  "Première question reçue ?",
  "Deuxième question reçue ?",
  "Troisième question reçue ?",
];

const faq = QUESTIONS.map(
  (q, i) =>
    `<details><summary><b>${q}</b></summary><p>Réponse reçue ${i + 1}.</p></details>`,
).join("");

const rendre = (sections: GammeConseil[]) =>
  renderToString(
    <MemoryRouter>
      <ConseilSections sections={sections} />
    </MemoryRouter>,
  );

const titres = (html: string) =>
  [...html.matchAll(/<h2[^>]*>(.*?)<\/h2>/gs)].map((m) =>
    m[1].replace(/&#x27;/g, "'"),
  );

describe("ConseilSections, titres et questions reçus", () => {
  it("rend à l'identique le titre reçu, pour chaque type de section", () => {
    const sections = TYPES.map((t) =>
      section(
        t,
        `Titre reçu pour ${t}`,
        t === "S8" ? faq : "<p>Contenu reçu.</p>",
      ),
    );
    const html = rendre(sections);
    expect(titres(html)).toEqual(TYPES.map((t) => `Titre reçu pour ${t}`));
  });

  it("rend chaque question reçue dans la FAQ, dans l'ordre reçu", () => {
    const html = rendre([section("S8", "Titre reçu", faq)]);
    const positions = QUESTIONS.map((q) => html.indexOf(q));
    expect(positions.every((p) => p >= 0)).toBe(true);
    expect([...positions].sort((a, b) => a - b)).toEqual(positions);
  });

  it("place « L'essentiel » juste après le premier bloc, à partir de trois points", () => {
    const phrase = (n: number) =>
      `<p>Phrase affichée numéro ${n}, assez longue.</p>`;
    const trois = ["S1", "S2", "S3"].map((t, i) =>
      section(t, `Bloc ${t}`, phrase(i)),
    );
    expect(titres(rendre(trois))).toEqual([
      "Bloc S1",
      "L'essentiel en 3 points",
      "Bloc S2",
      "Bloc S3",
    ]);
    expect(rendre(trois.slice(0, 2))).not.toContain("essentiel");
  });
});
