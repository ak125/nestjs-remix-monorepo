/**
 * Free-text entry of the symptom step.
 *
 * Maps the words a visitor types to the systems the diagnostic engine offers,
 * using only the validated vocabulary the API serves: the systems, their
 * symptoms and the WIKI categories. No synonym list lives here: a word the
 * validated vocabulary does not contain matches nothing.
 *
 * The result opens a system or offers a choice. It never selects a symptom
 * and never states a cause: the visitor still answers the questionnaire.
 */
import { normalizeAlias } from "@repo/seo-url-contract";

interface VocabularyEntry {
  slug: string;
  label: string;
  description: string;
}

interface SymptomVocabulary {
  systems: VocabularyEntry[];
  symptomsBySystem: Record<string, { label: string; description: string }[]>;
  /** WIKI categories: only those whose slug is an offered system are read. */
  categories: VocabularyEntry[];
}

export type SymptomTextMatch =
  | { kind: "empty" }
  | { kind: "none" }
  | { kind: "single"; system: string }
  | { kind: "choices"; systems: string[]; negated: boolean };

// French function words: grammar, not diagnostic vocabulary. Words of one or
// two letters (au, de, du, la, le, un, en, et, ou, il, se…) are dropped too.
const FUNCTION_WORDS = new Set(
  (
    "aux des les une sur sous dans pour avec par chez vers entre depuis pendant " +
    "lors mon mes ton tes son ses notre nos votre vos leur leurs cet cette ces " +
    "que qui quoi dont quand comme mais donc car puis alors aussi est sont ete " +
    "etre suis avoir ont elle elles ils nous vous moi lui meme tout toute tous " +
    "toutes tres trop peu assez bien cela ceci " +
    // The vehicle as a whole names no system.
    "voiture vehicule auto"
  ).split(" "),
);

// A negated sentence is never opened automatically: « pas de bruit au
// freinage » names braking without describing a braking fault.
const NEGATION_WORDS = new Set(
  "n ne ni non pas plus sans aucun aucune jamais".split(" "),
);

function words(text: string): string[] {
  return normalizeAlias(text.replace(/[^\p{L}\p{N}]+/gu, " "))
    .split("-")
    .filter(Boolean);
}

const singular = (word: string) =>
  word.length > 3 && /[sx]$/.test(word) ? word.slice(0, -1) : word;

function terms(text: string): Set<string> {
  return new Set(
    words(text)
      .filter(
        (word) =>
          word.length > 2 &&
          !FUNCTION_WORDS.has(word) &&
          !NEGATION_WORDS.has(word),
      )
      .map(singular),
  );
}

const count = (query: Set<string>, entry: Set<string>) =>
  [...query].filter((term) => entry.has(term)).length;

/**
 * Systems matching a free text, in the order the engine lists them.
 *
 * A system scores the largest number of typed terms found together in one of
 * its validated entries: its own name and description, its WIKI category, or
 * one symptom's label and description. Two entries are never read as one
 * sentence. The best-scoring systems are kept. When the visitor wrote
 * a system's own name, that system always stays, and among equal scores a
 * match read in a label wins over one read only in a description (« bruit au
 * freinage » is braking, although a suspension symptom mentions braking as a
 * circumstance).
 */
export function matchSymptomText(
  text: string,
  vocabulary: SymptomVocabulary,
): SymptomTextMatch {
  const typed = words(text);
  if (typed.length === 0) return { kind: "empty" };
  const query = terms(text);
  if (query.size === 0) return { kind: "none" };

  const scores = vocabulary.systems.map((system) => {
    const category = vocabulary.categories.find(
      (item) => item.slug === system.slug,
    );
    const name = [system.slug, system.label].join(" ");
    const entries = [
      { label: name, description: system.description },
      // The WIKI category is a source of its own, read with the system's name
      // but never with the engine's description: joined, « volant moteur »
      // and « vibrations pédale » would describe a fault neither source states.
      ...(category
        ? [
            {
              label: [name, category.label].join(" "),
              description: category.description,
            },
          ]
        : []),
      ...(vocabulary.symptomsBySystem[system.slug] ?? []),
    ];
    let total = 0;
    let inLabel = 0;
    for (const entry of entries) {
      const label = terms(entry.label);
      const entryTotal = count(
        query,
        new Set([...label, ...terms(entry.description)]),
      );
      const entryInLabel = count(query, label);
      if (
        entryTotal > total ||
        (entryTotal === total && entryInLabel > inLabel)
      ) {
        total = entryTotal;
        inLabel = entryInLabel;
      }
    }
    return {
      slug: system.slug,
      total,
      inLabel,
      named: count(query, terms(system.slug)) > 0,
    };
  });

  const best = Math.max(...scores.map((score) => score.total));
  if (best === 0) return { kind: "none" };
  let kept = scores.filter((score) => score.total === best);
  if (kept.some((score) => score.named)) {
    const strongest = Math.max(...kept.map((score) => score.inLabel));
    kept = kept.filter((score) => score.named || score.inLabel === strongest);
  } else {
    kept = scores.filter((score) => score.total === best || score.named);
  }

  const systems = kept.map((score) => score.slug);
  const negated = typed.some((word) => NEGATION_WORDS.has(word));
  if (systems.length === 1 && !negated)
    return { kind: "single", system: systems[0] };
  return { kind: "choices", systems, negated };
}
