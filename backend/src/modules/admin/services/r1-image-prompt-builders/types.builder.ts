import { type RagData, type BuilderResult, NEG_PHOTO } from './types';

export function buildTypesPrompt(
  pgName: string,
  rag: RagData | null,
): BuilderResult {
  const fieldsUsed: string[] = [];
  let score = 0;
  const n = pgName.toLowerCase();
  // Note: TYPES always uses white background, not family ambiance

  // Ne compter chaque variante documentée qu’une fois.
  let variantsDesc = '';
  const names = new Set<string>();
  const variants = (rag?.variants ?? []).filter((v) => {
    const name = v.name?.normalize('NFKC').trim().toLowerCase();
    if (!name || names.has(name)) return false;
    names.add(name);
    return true;
  });
  if (variants.length > 0) {
    const items = variants.slice(0, 3).map((v) => {
      const shapes = v.visual_differences?.slice(0, 2).join(', ') ?? '';
      return shapes ? `${v.name} (${shapes})` : v.name;
    });
    variantsDesc = ` Formes documentées : ${items.join(' — ')}.`;
    fieldsUsed.push('variants');
    score += 2;
  } else {
    const criteria = rag?.selection?.criteria ?? [];
    if (criteria.length > 0) {
      variantsDesc = ` Critères à vérifier avant toute comparaison : ${criteria
        .slice(0, 3)
        .map((c) => c.toLowerCase())
        .join(', ')}.`;
      fieldsUsed.push('selection.criteria');
      score++;
    }
  }

  // Key visual features pour guider l'IA sur les formes
  let visualHint = '';
  if (rag?.key_visual_features?.identifying_shapes?.length) {
    visualHint = ` Formes distinctives : ${rag.key_visual_features.identifying_shapes.slice(0, 3).join(', ')}.`;
    fieldsUsed.push('key_visual_features');
    score++;
  }

  // Confusion pour contexte
  let confusionHint = '';
  const confusions = rag?.domain?.confusion_with ?? [];
  if (confusions.length > 0) {
    confusionHint = ` Ne montrer que des ${n}, pas de ${confusions[0].term.replace(/-/g, ' ')}.`;
    fieldsUsed.push('domain.confusion_with');
    score++;
  }

  const comparison = variants.length > 1;
  const prompt = [
    comparison
      ? `Comparer uniquement les ${Math.min(variants.length, 3)} variantes documentées de ${n}, à la même échelle et au même angle.`
      : `Vue unique de ${n}, sans inventer de variante.`,
    `Photos autorisées, contours entiers sur mobile, fond blanc.`,
    `Ultra réaliste, éclairage studio flat uniforme, pas d'ombres portées dures.`,
    `${variantsDesc}${visualHint}${confusionHint}`,
    `Haute résolution, chaque pièce nettement distincte visuellement.`,
    `Format 4:3.`,
  ]
    .filter(Boolean)
    .join(' ');

  return {
    prompt,
    neg:
      NEG_PHOTO +
      ', text, labels, arrows, annotations, dimensions, numbers, letters',
    alt: comparison ? `Types de ${n}` : pgName,
    caption: comparison ? `Comment distinguer les types de ${n}` : null,
    ragFieldsUsed: fieldsUsed,
    richnessScore: score,
  };
}
