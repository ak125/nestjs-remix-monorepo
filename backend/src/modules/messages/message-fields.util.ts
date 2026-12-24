import { DomainValidationException } from '@common/exceptions';
import { REDIRECT_RULE_SUBJECT } from '../errors';

/** Sujets réservés au site. */
const RESERVED_SUBJECTS: ReadonlySet<string> = new Set([REDIRECT_RULE_SUBJECT]);

const isObject = (value: unknown) =>
  typeof value === 'object' && value !== null;

/** Casse, espaces et caractères invisibles ne comptent pas. */
function isReservedSubject(subject: string): boolean {
  return RESERVED_SUBJECTS.has(
    subject
      .normalize('NFKC')
      .replace(/[\s\p{C}]/gu, '')
      .toUpperCase(),
  );
}

/** Objet JSON, ou liste qui en contient. Des accolades dans une phrase passent. */
function isJsonRecord(content: string): boolean {
  try {
    const parsed: unknown = JSON.parse(content);
    return Array.isArray(parsed) ? parsed.some(isObject) : isObject(parsed);
  } catch {
    return false;
  }
}

/**
 * Contrôle des champs du formulaire de message, commun à la création, aux
 * réponses et à l'équipe. Le refus ne dit pas quel champ est en cause.
 */
export function assertMessageFields(fields: {
  subject?: unknown;
  content?: unknown;
}): void {
  const { subject, content } = fields;
  if (
    isObject(subject) ||
    isObject(content) ||
    (typeof subject === 'string' && isReservedSubject(subject)) ||
    (typeof content === 'string' && isJsonRecord(content))
  ) {
    throw new DomainValidationException({
      message: 'Message non accepté. Modifiez le sujet ou le texte.',
    });
  }
}
