import { type RagData, type BuilderResult, NEG_PHOTO } from './types';
import { scoreComparisonAb } from './in-article-selection';

/**
 * COMPARISON_AB — Photo comparative A et B (salvage R3 buildComparisonPrompt).
 *
 * Côté A et côté B résolus depuis domain.confusion_with (gamme et terme
 * confondu), sinon variantes extraites de selection.criteria, sinon
 * « Type A » / « Type B » générique.
 *
 * Une vraie photo, sans texte ni flèche dans l'image : les différences sont
 * écrites dans la page.
 *
 * RAG : domain.confusion_with[], selection.criteria[]
 */
export function buildComparisonAbPrompt(
  pgName: string,
  rag: RagData | null,
): BuilderResult {
  const fieldsUsed: string[] = [];

  const confusion = rag?.domain?.confusion_with ?? [];
  if (confusion.length) fieldsUsed.push('domain.confusion_with');

  const criteria = rag?.selection?.criteria ?? [];
  if (criteria.length) fieldsUsed.push('selection.criteria');

  // Résolution des deux côtés du comparatif
  let variantA = 'Type A';
  let variantB = 'Type B';
  if (confusion.length > 0) {
    variantA = pgName;
    variantB = confusion[0].term.replace(/-/g, ' ');
  } else if (criteria.length >= 2) {
    // Tente d'extraire des variantes type depuis le texte des critères.
    // NOTE : la version legacy R3 utilisait /:\s*(.+?)(?:,|\.|$)/ (non-greedy,
    // stoppait à la 1ère virgule) → la capture ne contenait jamais de virgule
    // et ce fallback était du code mort. Corrigé : capture jusqu'au point/fin.
    const typeMatch = criteria
      .find((c) => c.toLowerCase().includes('type'))
      ?.match(/:\s*([^.]+)/);
    if (typeMatch) {
      const types = typeMatch[1]
        .split(',')
        .map((t) => t.trim())
        .filter(Boolean);
      if (types.length >= 2) {
        variantA = types[0];
        variantB = types[1];
      }
    }
  }

  const criteriaLabels = criteria
    .slice(0, 3)
    .map((c) => {
      const colonIdx = c.indexOf(':');
      return colonIdx > 0 ? c.slice(0, colonIdx).trim() : c.slice(0, 30);
    })
    .join(', ');

  const prompt = [
    `Photo autorisée de deux pièces réelles, « ${variantA} » et « ${variantB} »${pgName !== variantA ? ` (${pgName})` : ''}, côte à côte.`,
    `Même angle, même échelle, même fond clair uni, contours entiers.`,
    criteriaLabels ? `Différences à rendre visibles : ${criteriaLabels}.` : '',
    `Aucun texte, aucune flèche, aucun véhicule.`,
    `Format 4:3.`,
  ]
    .filter(Boolean)
    .join(' ');

  return {
    prompt,
    neg: NEG_PHOTO,
    alt: `${variantA} et ${variantB} côte à côte`,
    caption: `${variantA} et ${variantB} : à comparer avant montage`,
    ragFieldsUsed: fieldsUsed,
    richnessScore: scoreComparisonAb(rag),
  };
}
