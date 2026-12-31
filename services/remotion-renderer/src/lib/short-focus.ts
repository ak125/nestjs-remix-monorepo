import { z } from 'zod';

// Repère de détail d'une image fixe : la pièce entière, un rapprochement facultatif, l'arrêt, le trait
// autour du détail, puis le texte. Tout dépend du numéro d'image : le rendu se lit dans le désordre.
export const STAGE = { width: 900, height: 640 };
const MOVE = [30, 60] as const; // pièce entière une seconde, mouvement une seconde
const RING = [60, 75] as const;
export const FOCUS_TEXT_FRAME = 75;
export const TITLE_FADE = 12;
export const ITEM_FADE = 10;
const READING = 60; // deux secondes à pleine opacité pour le titre et chaque texte, le dernier compris
const EXTRA_LINE = 45; // une seconde et demie de plus par ligne au-delà de la première

/** Durée minimale d'un plan à repère. `lines` compte les lignes des textes, pas celles du titre. */
export const focusMinFrames = (items: number, lines: number) =>
  FOCUS_TEXT_FRAME +
  Math.max(
    (Math.max(TITLE_FADE, ITEM_FADE) + READING) * Math.max(1, items),
    READING + EXTRA_LINE * Math.max(0, lines - 1),
  );
const RING_MARGIN = Math.SQRT2; // le trait entoure le rectangle sans le couper
const RING_STROKE = 8;

const share = z.number().finite().min(0).max(1);
/** Rectangle du détail, en parts de l'image (0 à 1), et agrandissement final. */
export const focusSchema = z
  .object({
    x: share,
    y: share,
    width: share.positive(),
    height: share.positive(),
    zoom: z.number().finite().min(1).max(3).default(1),
  })
  .strict()
  .refine((f) => f.x + f.width <= 1 && f.y + f.height <= 1, 'Detail outside the image');
export type Focus = z.infer<typeof focusSchema>;
export interface FocusImage {
  width: number;
  height: number;
}

const ramp = (frame: number, [from, to]: readonly [number, number]) =>
  Math.min(1, Math.max(0, (frame - from) / (to - from)));
const ease = (t: number) => t * t * (3 - 2 * t);

/** Position de l'image et du trait dans le cadre, en pixels, à une image donnée du plan. */
export function focusAt(image: FocusImage, focus: Focus, frame: number) {
  const fit = Math.min(STAGE.width / image.width, STAGE.height / image.height);
  const move = ease(ramp(frame, MOVE));
  const scale = fit * (1 + (focus.zoom - 1) * move);
  const axis = (size: number, stage: number, center: number) => {
    const drawn = size * scale;
    const start = (stage - size * fit) / 2;
    // L'arrivée centre le détail sans découvrir de vide quand l'image déborde du cadre.
    const full = size * fit * focus.zoom;
    const end =
      full <= stage
        ? (stage - full) / 2
        : Math.min(0, Math.max(stage - full, stage / 2 - center * full));
    const offset = start + (end - start) * move;
    return { drawn, offset, center: offset + center * drawn };
  };
  const h = axis(image.width, STAGE.width, focus.x + focus.width / 2);
  const v = axis(image.height, STAGE.height, focus.y + focus.height / 2);
  return {
    left: h.offset,
    top: v.offset,
    width: h.drawn,
    height: v.drawn,
    ring: {
      cx: h.center,
      cy: v.center,
      rx: (focus.width * h.drawn * RING_MARGIN) / 2,
      ry: (focus.height * v.drawn * RING_MARGIN) / 2,
      stroke: RING_STROKE,
      drawn: ease(ramp(frame, RING)),
    },
  };
}

/** Refuse un agrandissement au-delà des pixels de la photo, ou un trait coupé par le cadre. */
export function assertFocus(image: FocusImage, focus: Focus) {
  const { width, ring } = focusAt(image, focus, FOCUS_TEXT_FRAME);
  if (focus.zoom > 1 && width > image.width + 0.5)
    throw Error('Image too small for this zoom: use a fixed mark or a sharper photo');
  const { cx, cy, rx, ry, stroke } = ring;
  if (
    cx - rx < stroke ||
    cy - ry < stroke ||
    cx + rx > STAGE.width - stroke ||
    cy + ry > STAGE.height - stroke
  )
    throw Error('Detail too close to the edge: the mark would be cut');
}
