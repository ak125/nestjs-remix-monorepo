import { it, expect } from "vitest";
import { blogTitle, blogPageTitle, guideExcerpt } from "~/utils/blog-title";
it("retire la formule datée et garde le sujet du conseil", () => {
  expect(
    blogTitle("Changer votre alternateur : guide complet [2026]", "advice"),
  ).toBe("Comment changer un alternateur ?");
  expect(blogTitle("Alternateur : guide d'achat complet [2026]", "guide")).toBe(
    "Quel alternateur choisir pour sa voiture ?",
  );
  expect(blogTitle("Kit d’embrayage : achat [2026]", "guide")).toBe(
    "Choisir un kit d’embrayage adapté à sa voiture",
  );
});
it("préserve une année utile et les titres rédigés", () => {
  expect(blogTitle("Clio 2026 : guide complet [2026]", "advice")).toBe(
    "Clio 2026",
  );
  for (const title of [
    "Guide des modèles [2026]",
    "Comment choisir un alternateur ?",
    "Courroie de distribution 2012–2026",
  ]) {
    expect(blogPageTitle(title, "guide")).toBe(title);
    expect(blogPageTitle(title, "advice")).toBe(title);
  }
});

it("distingue l’achat du remplacement et respecte une révision de la source", () => {
  const old = "Alternateur : Guide Symptomes Choix et Remplacement";
  expect(blogPageTitle(old, "advice")).toContain("remplacer");
  expect(blogPageTitle(old, "guide")).toBe(old);
  expect(blogPageTitle(old + " modifié", "advice")).toBe(old + " modifié");
  expect(
    blogPageTitle(
      "Comment choisir son alternateur ? Guide achat | AutoMecanik",
      "guide",
    ),
  ).toBe("Quel alternateur choisir pour sa voiture ?");
});

it("préfère une introduction propre à la pièce au résumé générique", () => {
  const base =
    "Guide d'achat Alternateur. Identifier, commander et vérifier la bonne pièce pour votre véhicule.";
  const html =
    "<p>Alternateur : recharge la <strong>batterie</strong>. Autre phrase.</p>";
  expect(guideExcerpt(base, html)).toBe("Recharge la batterie.");
  expect(guideExcerpt("Un résumé rédigé.", html)).toBe("Un résumé rédigé.");
  expect(
    guideExcerpt(base, "<ol><li>Choisir la référence</li></ol>" + html),
  ).toBe("Recharge la batterie.");
  expect(guideExcerpt(base)).toBe("");
});

it("allège le titre du guide sur les pièces d’origine sans changer le nom de la pièce guide d’embrayage", () => {
  expect(
    blogPageTitle(
      "Guide achat de pièce auto:pièces de rechange, pièces d’origine, pièces équipementier",
      "guide",
    ),
  ).toBe("Pièce d’origine ou d’équipementier, que choisir ?");
  expect(
    blogTitle("Guide d'embrayage : guide d'achat complet [2026]", "guide"),
  ).toBe("Guide d'embrayage");
});
