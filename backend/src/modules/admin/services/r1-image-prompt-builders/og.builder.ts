import {
  type RagData,
  type BuilderResult,
  NEG_SOCIAL,
  resolveAmbiance,
} from './types';

export function buildOgPrompt(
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
    const short =
      rag.domain.role.length > 80
        ? rag.domain.role.slice(0, 80)
        : rag.domain.role;
    roleHint = ` Fonction : ${short.toLowerCase()}.`;
    fieldsUsed.push('domain.role');
    score++;
  }

  // Visual features pour un rendu plus précis de la pièce
  let visualHint = '';
  if (rag?.key_visual_features?.identifying_shapes?.length) {
    visualHint = ` Forme caractéristique : ${rag.key_visual_features.identifying_shapes[0]}.`;
    fieldsUsed.push('key_visual_features');
    score++;
  }

  const prompt = [
    `Photo autorisée pour aperçu social uniquement, ratio 1200x630.`,
    `Fond : dégradé sombre, ${amb.accentTone} vers noir.`,
    `${pgName} neuf centré, légèrement en dessous du centre vertical (rule of thirds).`,
    `Éclairage dramatique latéral gauche, rim light subtil à droite, halo ${amb.accentTone} derrière la pièce.`,
    `${visualHint}${roleHint}`,
    `Ultra réaliste, haute résolution, profondeur de champ très faible.`,
    `Conserver les contours sur mobile, sans annotations.`,
    `Format 1200:630.`,
  ]
    .filter(Boolean)
    .join(' ');

  return {
    prompt,
    neg: NEG_SOCIAL + ', text, arrows, labels',
    alt: `${pgName} — AutoMecanik`,
    caption: null,
    ragFieldsUsed: fieldsUsed,
    richnessScore: score,
  };
}
