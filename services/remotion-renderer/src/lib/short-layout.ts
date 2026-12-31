import { ADVANCES } from './liberation-sans';

// Place du texte d'un plan court : rien ne se recouvre, aucun texte n'est coupé ni masqué.
// Largeurs réelles de Liberation Sans, sans déduire les crénages qui resserrent le texte.
// Une ligne se coupe sur une espace ordinaire ou un trait d'union : U+00A0 et U+202F gardent leur groupe entier.
const SIZES = [58, 50, 44, 38];
const LINE = 1.25;
const TEXT_BOTTOM = 1400; // la mention permanente commence vers 1 410
const CENTER = 920; // sans visuel, le bloc est centré entre les marges 180 et 260

type Weight = keyof typeof ADVANCES;

/** Largeur en em ; hors police, le caractère le plus large mesuré. */
const emWidth = (s: string, weight: Weight) =>
  [...s].reduce((n, c) => n + (ADVANCES[weight].get(c) ?? 3), 0) +
  // Seul crénage latin qui élargit le texte : l'apostrophe après « f » ou « r ».
  (s.match(/[fr]’/g)?.length ?? 0) * (76 / 2048);

/** Nombre de lignes, au plus ; Infinity si un groupe dépasse la largeur. */
function lineCount(
  text: string,
  size: number,
  width: number,
  { spacing = 0, weight = 'bold' }: { spacing?: number; weight?: Weight } = {},
): number {
  const measure = (s: string) => emWidth(s, weight) * size + [...s].length * spacing;
  let lines = 1;
  let used = 0;
  const words = text.normalize('NFC').split(/[ \t\n\r]+/);
  for (const word of words.filter(Boolean)) {
    let gap = used ? measure(' ') : 0;
    // Entre deux lettres, le navigateur peut aussi couper après un trait d'union.
    for (const part of word.split(/(?<=\p{L}-)(?=\p{L})/u)) {
      const w = measure(part);
      if (w > width) return Infinity;
      const next = used + gap + w;
      if (next > width) lines += 1;
      used = next > width ? w : next;
      gap = 0;
    }
  }
  return lines;
}

const titleLines = (title: string) => lineCount(title.toUpperCase(), 34, 960, { spacing: 3 });

/** Titre : deux lignes. Alerte : trois, avant le visuel. Mention permanente : deux, sous le texte. */
export const titleFits = (text: string) => titleLines(text) <= 2;
export const warningFits = (text: string) => lineCount(text, 38, 928) <= 3;
export const disclaimerFits = (text: string) =>
  lineCount(text, 38, 1000, { weight: 'regular' }) <= 2;

/** Plus grande taille qui tient et lignes occupées, ou null si le texte est trop long pour le plan. */
export function shortTextFit(
  items: readonly string[],
  { media, title }: { media: boolean; title?: string },
): { size: number; lines: number } | null {
  if (!items.length) return { size: SIZES[0], lines: 0 };
  const cards = items.length > 1;
  const top = (media ? 1048 : 2 * CENTER - TEXT_BOTTOM) + (title ? titleLines(title) * 42 + 36 : 0);
  const extra = cards ? items.length * 32 + (items.length - 1) * 22 : 0;
  const sizes = items.length > 2 ? SIZES.filter((s) => s <= 44) : SIZES;
  for (const size of sizes) {
    const lines = items.reduce((n, t) => n + lineCount(t, size, cards ? 884 : 940), 0);
    if (lines * size * LINE + extra <= TEXT_BOTTOM - top) return { size, lines };
  }
  return null;
}

export const shortTextSize = (...args: Parameters<typeof shortTextFit>) =>
  shortTextFit(...args)?.size ?? null;
