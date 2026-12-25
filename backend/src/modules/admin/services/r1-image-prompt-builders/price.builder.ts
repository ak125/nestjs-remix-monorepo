import { type BuilderResult, NEG_PHOTO } from './types';
import type { RagData } from './types';

/** Les prix appartiennent à l'interface. Un tarif ne décrit pas la qualité. */
export function buildPricePrompt(
  pgName: string,
  _rag: RagData | null,
): BuilderResult {
  return {
    prompt: `Pour ${pgName}, conserver les données tarifaires accessibles dans l’interface. Aucun visuel de classement à produire.`,
    neg: NEG_PHOTO + ', text, prices, labels, arrows, numbers',
    alt: '',
    caption: null,
    ragFieldsUsed: [],
    richnessScore: 0,
  };
}
