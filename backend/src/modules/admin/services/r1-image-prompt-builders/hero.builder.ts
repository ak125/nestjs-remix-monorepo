import {
  type RagData,
  type BuilderResult,
  NEG_PHOTO,
  resolveAmbiance,
} from './types';

export function buildHeroPrompt(
  pgName: string,
  rag: RagData | null,
): BuilderResult {
  const fieldsUsed: string[] = [];
  let score = 0;
  const amb = resolveAmbiance(rag);

  if (rag?.completeness_profile || rag?.category) {
    fieldsUsed.push(
      rag?.completeness_profile ? 'completeness_profile' : 'category',
    );
    score++;
  }

  let roleHint = '';
  if (rag?.domain?.role) {
    const role =
      rag.domain.role.length > 80
        ? rag.domain.role.slice(0, 80)
        : rag.domain.role;
    roleHint = ` Fonction : ${role.toLowerCase()}.`;
    fieldsUsed.push('domain.role');
    score++;
  }

  let detailsHint = '';
  if (rag?.key_visual_features?.identifying_shapes?.length) {
    detailsHint = ` Détails visibles : ${rag.key_visual_features.identifying_shapes.slice(0, 2).join(', ')}.`;
    fieldsUsed.push('key_visual_features');
    score++;
  } else {
    const criteria = rag?.selection?.criteria?.slice(0, 2) ?? [];
    if (criteria.length > 0) {
      detailsHint = ` Montrant : ${criteria.join(', ').toLowerCase()}.`;
      fieldsUsed.push('selection.criteria');
      score++;
    }
  }

  const prompt = [
    `Photo autorisée de la référence vendue, haute résolution.`,
    `${pgName} neuf, angle trois-quarts, légère rotation pour montrer le volume.`,
    `Fond : ${amb.background}.`,
    `Éclairage : ${amb.lighting}.`,
    `Profondeur de champ faible, mise au point sur la pièce, arrière-plan doux.`,
    `${detailsHint}${roleHint}`,
    `Conserver les contours sur mobile, sans annotations.`,
    `Format 16:9.`,
  ]
    .filter(Boolean)
    .join(' ');

  return {
    prompt,
    neg: NEG_PHOTO + ', text, arrows, labels',
    alt: `${pgName} — pièce automobile neuve`,
    caption: `${pgName} — vue détaillée`,
    ragFieldsUsed: fieldsUsed,
    richnessScore: score,
  };
}
