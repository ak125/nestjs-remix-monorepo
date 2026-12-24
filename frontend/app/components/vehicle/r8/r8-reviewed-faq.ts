/**
 * Questions fréquentes propres à un véhicule, lues dans le bloc `dedicated_faq` de
 * `__seo_r8_pages.rendered_json` (contenu R8 existant, aucun autre stockage).
 *
 * Le générateur R8 écrit ce bloc sans relecture : son texte ne s'affiche jamais.
 * Le bloc doit porter la marque de relecture (`reviewed_by` et `reviewed_at`, mêmes
 * noms que les fiches WIKI) et exactement trois paires « **question** / réponse ».
 * Au moindre défaut : `null`, et la page garde les trois questions communes.
 */
import { type R8Block } from "./r8.types";

export const VEHICLE_FAQ_COUNT = 3;

export interface ReviewedFaqItem {
  question: string;
  answer: string;
}

const isReviewed = (block: R8Block) =>
  typeof block.reviewed_by === "string" &&
  block.reviewed_by.trim() !== "" &&
  typeof block.reviewed_at === "string" &&
  !Number.isNaN(Date.parse(block.reviewed_at));

export function readReviewedFaq(
  blocks: R8Block[] | undefined,
): ReviewedFaqItem[] | null {
  const block = blocks?.find((b) => b.type === "dedicated_faq");
  if (!block?.renderedText || !isReviewed(block)) return null;

  const paragraphs = block.renderedText
    .replace(/\r\n/g, "\n")
    .split(/\n\s*\n/)
    .map((paragraph) => paragraph.trim())
    .filter(Boolean);
  // Une introduction peut précéder la première question ; elle n'est pas affichée.
  const start = paragraphs.findIndex((p) => p.startsWith("**"));
  if (start === -1) return null;

  const items: ReviewedFaqItem[] = [];
  for (const paragraph of paragraphs.slice(start)) {
    const [first, ...rest] = paragraph.split("\n");
    const question = first
      .trim()
      .match(/^\*\*(.+?)\*\*$/)?.[1]
      .trim();
    const answer = rest
      .map((line) => line.trim())
      .join(" ")
      .trim();
    // Un paragraphe mal formé rendrait la réponse incomplète : tout est refusé.
    if (!question || !answer) return null;
    items.push({ question, answer });
  }
  return items.length === VEHICLE_FAQ_COUNT ? items : null;
}
