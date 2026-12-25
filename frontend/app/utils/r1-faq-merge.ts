/**
 * R1 FAQ resolution — pipeline vs fallback (exclusive mode).
 *
 * Merge policy v2: pipeline ≥ minPipelineItems valid items → pipeline ONLY.
 * Otherwise → fallback entirely. No mixing pipeline + fallback.
 */

import { type FaqAnswerBlock } from "~/utils/editorial-parser";
import { isValidFaqItem, validateFaqItems } from "~/utils/faq-validator";

import {
  hasR1SelectionClaim,
  hasWorkshopSteps,
  isR3R5Content,
} from "~/utils/r1-copy-gate";
import { type R1Source } from "~/utils/r1-source-tracker";
import { SHIPPING_DELAY } from "~/utils/shipping-delay";

export interface FaqItem {
  question: string;
  /** Texte complet, lu par les filtres et par les données structurées. */
  answer: string;
  /** Même texte, découpé en paragraphes et listes pour l'affichage. */
  blocks?: FaqAnswerBlock[];
}

export function normalizeFaqKey(question: string): string {
  return question
    .toLowerCase()
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .replace(/[^a-z0-9\s]/g, "")
    .replace(/\s+/g, " ")
    .trim();
}

/**
 * Exclusive FAQ resolution: pipeline OR fallback, never both.
 * - If pipeline has ≥ minPipelineItems valid items → use pipeline only.
 * - Otherwise → use fallback entirely.
 */
export function resolveR1Faq(
  pipelineFaq: FaqItem[] | null | undefined,
  selectorFaq: FaqItem[],
  minPipelineItems = 3,
): { items: FaqItem[]; source: R1Source } {
  const validated = validateFaqItems(
    (pipelineFaq || []) as Array<{ question: string; answer: string }>,
    8,
  );
  if (validated.length >= minPipelineItems) {
    return { items: validated, source: "prompt" };
  }
  return { items: validateFaqItems(selectorFaq, 6), source: "fallback" };
}

// Les références, années, puissances et précisions de montage restent dans la clé.
// Les formulations proches n’impliquent pas à elles seules la même demande.
function wording(text: string) {
  return text
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .toLowerCase()
    .replace(/['’]/g, " ")
    .replace(/(\d),(?=\d)/g, "$1.")
    .replace(/[?!.\s]+$/g, "")
    .replace(/\s+/g, " ")
    .trim();
}

function questionKey(question: string) {
  // Ne rapprocher les deux tournures de prix que si l’objet entier coïncide.
  return wording(question)
    .replace(
      /^quel est le prix (?:d un |d une |de la |du |des |de l |de )/,
      "prix ",
    )
    .replace(/^combien coute (?:un |une |le |la |l )/, "prix ");
}

// Paires observées dans les Autres questions de la gamme 7 (30 mars et
// 5 novembre 2026). Ces libellés servent à reconnaître, jamais à remplir la FAQ.
const filterGroups = [
  [
    "Quel est le prix d’un filtre à huile",
    "Quel est le prix d’un filtre à huile pour vidange",
  ],
  [
    "Le filtre à huile et le filtre à carburant sont-ils identiques",
    "Les filtres à carburant et les filtres à huile sont-ils identiques",
  ],
];
const filterKeys = new Map(
  filterGroups.flatMap((group) =>
    group.map((label) => [questionKey(label), questionKey(group[0])] as const),
  ),
);

// Autres questions du 05/11/2026 pour
// « quel filtre à huile choisir ». Conserver les sources et leur portée.
// Une autre gamme nécessite son propre relevé et son texte relu.
const brandGuides = new Map<
  number,
  {
    title: string;
    sources: readonly string[];
    answer: string;
    explainOrigin?: boolean;
  }
>([
  [
    7,
    {
      title: "Comment choisir la marque de son filtre à huile ?",
      sources: [
        "Quelle est la meilleure marque de filtre à huile pour voiture ?",
        "Quelle est la meilleure marque de filtre à huile pour auto ?",
      ],
      answer:
        "Pour comparer deux marques, sélectionnez votre véhicule, puis comparez les prix des filtres compatibles. Vérifiez aussi si les joints sont fournis.",
      explainOrigin: true,
    },
  ],
]);

export function brandGuideFor(gammeId: number) {
  return brandGuides.get(gammeId);
}

// Archives DS du 15/12, retour JN 02V. Le libellé source repère une
// intention, jamais une autorisation de republier la réponse historique.
const dispatchQuestion =
  "Combien de temps pour la livraison d'un filtre à huile ?";
const compareDiscs = "Quelle différence entre un disque à 30 € et un à 100 € ?";
const dispatch: FaqItem = {
  question: dispatchQuestion,
  answer:
    SHIPPING_DELAY +
    ". Ce délai concerne le départ du colis. Le temps de transport s’ajoute ensuite.",
};
const compare: FaqItem = {
  question:
    "Comment comparer deux offres de disques de frein à des prix différents ?",
  answer:
    "Pour le même véhicule et le même essieu, vérifiez que les dimensions correspondent. Comparez ensuite les prix pour la même quantité, à l’unité ou par paire.",
};

function reviewedFaq(
  gammeId: number,
  item: FaqItem & { fromDisclosure?: boolean },
): FaqItem | null {
  if (
    !isValidFaqItem(item) ||
    /questions?\s+fr[eé]quentes?|\bfaq\b|foire aux questions/i.test(
      item.question,
    )
  )
    return null;
  const q = questionKey(item.question);
  if (q === questionKey(dispatchQuestion))
    return gammeId === 7 ? dispatch : null;
  if (q === questionKey(compareDiscs)) return gammeId === 82 ? compare : null;
  // Les autres paires nouvellement reconnues restent à qualifier par gamme.
  // Le budget, la sélection et les repères ont déjà leurs blocs sur R1.
  if (item.fromDisclosure) return null;
  const content = item.question + " " + item.answer;
  if (
    hasR1SelectionClaim(content) ||
    hasWorkshopSteps(content) ||
    isR3R5Content(content) ||
    /(?:\d\s*(?:€|euros?\b)|\b15\s*h\b|\b(?:livr(?:aison|ée?s?)|expédition)\b[^.!?]{0,60}\d+\s*(?:h|jours?)\b|\d[\d\s]*références?\s+en stock|jour même|changer (?:les|ses|soi)|changement des|rodage|<[^>]+>)/i.test(
      content,
    )
  )
    return null;
  return {
    question: item.question.trim(),
    answer: item.answer.trim(),
    ...(item.blocks && { blocks: item.blocks }),
  };
}

export function selectComplementaryFaq({
  gammeId,
  questions,
  sections,
  priceTitle,
  brandTitle,
  checks,
}: {
  gammeId: number;
  questions: Array<FaqItem & { fromDisclosure?: boolean }>;
  sections: string[];
  priceTitle?: string;
  brandTitle?: string;
  checks: Array<{ element: string; howToCheck: string }>;
}): FaqItem[] {
  const guide = brandGuideFor(gammeId);
  const displayQuestion = (question: string) =>
    guide?.sources.some(
      (source) => questionKey(source) === questionKey(question),
    )
      ? guide.title
      : question;
  const key = (text: string) => {
    const value = questionKey(displayQuestion(text));
    if (gammeId === 82 && value === questionKey(compareDiscs))
      return questionKey(compare.question);
    return gammeId === 7 ? (filterKeys.get(value) ?? value) : value;
  };
  const covered = new Set<string>();
  if (priceTitle) covered.add(key(priceTitle));
  if (brandTitle) covered.add(key(brandTitle));
  // Ne compter que les titres qui ont un texte dans un bloc effectivement rendu.
  const plain = (html: string) =>
    html
      .replace(/<[^>]*>/g, " ")
      .replace(/&nbsp;|&#160;/gi, " ")
      .trim();
  for (const section of sections) {
    for (const [, title, body] of section.matchAll(
      /<h3\b[^>]*>([\s\S]*?)<\/h3>([\s\S]*?)(?=<h3\b|$)/gi,
    )) {
      if (plain(body)) covered.add(key(plain(title)));
    }
  }
  for (const check of checks) {
    if (!check.howToCheck.trim()) continue;
    covered.add(key(check.element));
    if (
      gammeId === 7 &&
      wording(check.element) === "type de filtre" &&
      /viss/i.test(check.howToCheck) &&
      /cartouche/i.test(check.howToCheck)
    ) {
      covered.add(key("Quels sont les différents types de filtres à huile"));
    }
  }
  const visible: FaqItem[] = [];
  for (const candidate of questions) {
    const item = reviewedFaq(gammeId, candidate);
    if (!item) continue;
    const intent = key(item.question);
    if (!intent || covered.has(intent)) continue;
    covered.add(intent);
    const question = displayQuestion(item.question);
    visible.push(question === item.question ? item : { ...item, question });
    if (visible.length === 8) break;
  }
  return visible;
}
