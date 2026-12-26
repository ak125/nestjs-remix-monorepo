import { expect, it } from "vitest";
import { sanitizeEditorialHtml } from "~/utils/sanitize-editorial-html";
it("limite le dépliage à la FAQ et ne change pas la liste des attributs autorisés", () => {
  const source =
    '<details open ontoggle="x()"><summary onclick="x()">Choix</summary><p>Réponse</p></details>';
  expect(sanitizeEditorialHtml(source)).toBe("Choix<p>Réponse</p>");
  expect(sanitizeEditorialHtml(source, "guide-faq")).toBe(
    "<details><summary>Choix</summary><p>Réponse</p></details>",
  );
});
