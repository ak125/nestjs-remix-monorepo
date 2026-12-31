import { type RagData, type BuilderResult, NEG_PHOTO } from './types';
import { scoreExplodedView } from './in-article-selection';

/**
 * EXPLODED_VIEW — Photo de la pièce déposée et de ses points de fixation
 * (salvage R3 buildFixationPrompt ; l'identifiant historique est gardé).
 *
 * Une vraie photo, sans repère ni flèche : la pièce montrée ne donne ni le
 * couple ni l'emplacement d'un autre montage.
 *
 * RAG : installation.tools[], installation.steps[], installation.prerequisite
 */
export function buildExplodedViewPrompt(
  pgName: string,
  rag: RagData | null,
): BuilderResult {
  const fieldsUsed: string[] = [];

  const tools = rag?.installation?.tools ?? [];
  if (tools.length) fieldsUsed.push('installation.tools');

  const steps = rag?.installation?.steps ?? [];
  if (steps.length) fieldsUsed.push('installation.steps');

  const prerequisite = rag?.installation?.prerequisite ?? '';
  if (prerequisite) fieldsUsed.push('installation.prerequisite');

  const tool1 = tools[0] ?? 'clé dynamométrique';
  const tool2 = tools[1] ?? 'clé à douille';

  const firstSteps = steps
    .slice(0, 3)
    .map((s) => s.slice(0, 40))
    .join(', ');

  const prompt = [
    `Photo autorisée d'une pièce réelle, gros plan net, lumière d'atelier.`,
    `${pgName} déposé, points de montage et de fixation visibles.`,
    `Outils posés à côté : ${tool1} et ${tool2}.`,
    firstSteps ? `Étapes concernées : ${firstSteps}.` : '',
    prerequisite ? `Préparation : ${prerequisite.slice(0, 60)}.` : '',
    `Aucun texte, aucune flèche, aucun véhicule.`,
    `Format 4:3.`,
  ]
    .filter(Boolean)
    .join(' ');

  return {
    prompt,
    neg: NEG_PHOTO,
    alt: `${pgName} : pièce déposée`,
    caption: `${pgName} : points de fixation, pièce déposée`,
    ragFieldsUsed: fieldsUsed,
    richnessScore: scoreExplodedView(rag),
  };
}
