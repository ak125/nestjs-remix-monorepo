import { type BuilderResult, NEG_PHOTO, type RagData } from './types';

/** Brief documentaire. Le contexte de gamme seul ne prouve jamais un montage. */
export function buildLocationPrompt(
  pgName: string,
  rag: RagData | null,
): BuilderResult {
  const loc = rag?.location_on_vehicle;
  const landmarks = loc?.adjacent_parts?.filter(Boolean) ?? [];
  const fields = [];
  if (loc?.area) fields.push('location_on_vehicle.area');
  if (loc?.access) fields.push('location_on_vehicle.access');
  if (landmarks.length) fields.push('location_on_vehicle.adjacent_parts');
  const clues = [loc?.area, loc?.access, ...landmarks].filter(Boolean);
  return {
    prompt: [
      `Emplacement de ${pgName} : conserver le texte seul par défaut.`,
      'Pour une prise de vue, exiger une application identifiée et des droits vérifiés.',
      'Demander un cadrage serré sur la zone de montage, sans véhicule entier ni habitacle, contours de la pièce entiers sur mobile.',
      clues.length
        ? `Indices à confirmer sur cette application : ${clues.join(', ')}.`
        : '',
      'Aucune simulation de montage.',
    ]
      .filter(Boolean)
      .join(' '),
    neg: NEG_PHOTO + ', text, arrows, labels, numbers',
    alt: `${pgName} — repère de montage`,
    caption: null,
    ragFieldsUsed: fields,
    richnessScore: loc?.area && landmarks.length ? fields.length : 0,
  };
}
