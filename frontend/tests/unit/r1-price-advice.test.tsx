import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import GammePriceAdvice, {
  selectPriceAdvice,
  GammeBrandAdvice,
  selectBrandAdvice,
} from "~/components/gamme/GammePriceAdvice";
import { R1SlotImage } from "~/components/pieces/R1SlotImage";
import { extractEditorialBlocks } from "~/utils/editorial-parser";
import { retainedReferenceLink } from "~/utils/r1-copy-gate";

afterEach(cleanup);
describe("Orientation prix R1", () => {
  it.each([
    [7, "Filtre à huile", "vidange", "plaquettes"],
    [82, "Disque de frein", "plaquettes", "vidange"],
  ] as const)(
    "sépare prestation et pièce pour %i",
    (id, label, term, other) => {
      const input = extractEditorialBlocks(
        "<h2>" +
          label +
          " prix : fourchettes selon le type et la marque</h2><p>15 €</p><h2>Qualité vérifiée</h2><p>Conserver</p>",
      );
      const { advice, blocks } = selectPriceAdvice(id, input);
      expect(blocks.priceSection.join("")).toContain("Conserver");
      expect(blocks.priceSection.join("")).not.toContain("€");
      expect(input.priceSection).toHaveLength(2);
      expect(selectPriceAdvice(8, input).blocks).toBe(input);
      expect(selectPriceAdvice(id === 7 ? 82 : 7, input).advice).toBeNull();
      const onSelect = vi.fn();
      const { container } = render(
        <GammePriceAdvice advice={advice!} onSelect={onSelect} />,
      );
      expect(container.textContent).toContain(term);
      expect(container.textContent).toContain("main-d’œuvre");
      expect(container.textContent).not.toContain(other);
      expect(container.textContent).not.toContain("€");
      fireEvent.click(screen.getByRole("button"));
      expect(onSelect).toHaveBeenCalledOnce();
    },
  );
  it("préserve le lien technique du disque et écarte les classements historiques", () => {
    const input = extractEditorialBlocks(
      '<h2>Marques de disques de frein : Brembo, ATE, TRW, Bosch</h2><p><a href="/reference-auto/disque-de-frein">Fiche</a></p><h2>Disque de frein prix : fourchettes selon le type et la marque</h2><p>31 €</p>',
    );
    const { blocks } = selectPriceAdvice(82, input);
    expect(blocks.priceSection).toHaveLength(0);
    expect(retainedReferenceLink(blocks, "disque-de-frein")).toBe(
      "/reference-auto/disque-de-frein",
    );
  });
  // Titres de la fiche filtre à huile, qui n'a pas de texte sur le prix.
  const fiche =
    "<h2>Rôle</h2><p>Filtrer l’huile.</p><h2>Variantes</h2><p>Vissé ou cartouche.</p><h2>Niveaux de qualité</h2><p>Comparer les gammes.</p>";
  const affiche = (id: number, html: string) => {
    const input = extractEditorialBlocks(html);
    const { advice, blocks } = selectPriceAdvice(id, input);
    const { container } = render(
      <>{advice && <GammePriceAdvice advice={advice} onSelect={vi.fn()} />}</>,
    );
    return { input, blocks, container };
  };
  it("affiche le conseil à la place de l’ancien texte", () => {
    const { container, blocks } = affiche(
      7,
      "<h2>Filtre à huile prix : fourchettes selon le type et la marque</h2><p>15 €</p>",
    );
    expect(container.textContent).toContain("Quel est le prix d’un filtre");
    expect(blocks.priceSection).toEqual([]);
  });
  it("garde le conseil quand la page vient de la fiche, sans toucher ses blocs", () => {
    const { container, blocks, input } = affiche(7, fiche);
    expect(container.textContent).toContain("Quel est le prix d’un filtre");
    expect(container.textContent).not.toContain("€");
    expect(blocks).toBe(input);
    expect(blocks.priceSection.join("")).toContain("Niveaux de qualité");
    expect(selectBrandAdvice(7, input, true)).toBeNull();
  });
  it("n’affiche rien sans conseil, pas même un titre", () => {
    const { container, blocks, input } = affiche(8, fiche);
    expect(container.innerHTML).toBe("");
    expect(blocks).toBe(input);
  });
  it("n’écrase pas les nouveaux textes", () => {
    const input = extractEditorialBlocks(
      "<h2>Prix du filtre</h2><p>Nouvelle version</p>",
    );
    expect(selectPriceAdvice(7, input)).toEqual({
      advice: null,
      blocks: input,
    });
  });
});
it("retire une illustration déjà en erreur avant l’attachement du gestionnaire", () => {
  const complete = vi
    .spyOn(HTMLImageElement.prototype, "complete", "get")
    .mockReturnValue(true);
  try {
    const { container } = render(
      <R1SlotImage
        path="articles/gammes-produits/r1/filtre-a-huile-3.webp"
        alt="Filtre"
      />,
    );
    expect(container.querySelector("figure")).toBeNull();
  } finally {
    complete.mockRestore();
  }
});

it("réserve le conseil aux marques présentes et au texte historique documenté", () => {
  const price =
    "<h2>Filtre à huile prix : fourchettes selon le type et la marque</h2><p>Ancienne fourchette</p>";
  const brands =
    "<h2>Marques de filtre à huile : BOSCH, MANN FILTER, PURFLUX</h2><p>Ancien classement</p>";
  const blocks = extractEditorialBlocks(price + brands);
  expect(selectBrandAdvice(7, blocks, true)?.title).toBe(
    "Comment choisir la marque de son filtre à huile ?",
  );
  expect(selectBrandAdvice(7, blocks, false)).toBeNull();
  expect(selectBrandAdvice(82, blocks, true)).toBeNull();
  expect(selectBrandAdvice(7, extractEditorialBlocks(price), true)).toBeNull();
  expect(selectBrandAdvice(7, extractEditorialBlocks(brands), true)).toBeNull();
});

describe("Conseil avant les marques", () => {
  const advice = {
    title: "Choix de la marque",
    answer: "Comparer les offres pour la même référence.",
    explainOrigin: true,
  };
  it("donne accès aux explications sans palmarès ni renvoi au guide incomplet", () => {
    const { container } = render(<GammeBrandAdvice advice={advice} />);
    const disclosure = container.querySelector("details")!;
    expect(disclosure.open).toBe(false);
    const toggle = screen.getByText("Comprendre les mentions OEM et OES");
    expect(toggle.tagName).toBe("SUMMARY");
    fireEvent.click(toggle);
    expect(disclosure.open).toBe(true);
    expect(
      [...disclosure.querySelectorAll("dt")].map((t) => t.textContent),
    ).toEqual(["OEM", "OES", "Rechange indépendante"]);
    expect(disclosure.textContent).toContain("ne classent pas");
    expect(container.querySelector("a")).toBeNull();
    fireEvent.click(toggle);
    expect(disclosure.open).toBe(false);
  });
  it("laisse le texte seul quand la gamme ne prévoit pas ces explications", () => {
    const { container } = render(
      <GammeBrandAdvice advice={{ ...advice, explainOrigin: false }} />,
    );
    expect(screen.getByText(advice.answer)).toBeTruthy();
    expect(container.querySelector("details")).toBeNull();
  });
});
