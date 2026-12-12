/**
 * Origine d'une demande de contact ouverte depuis un diagnostic (mandat IC).
 *
 * Passée dans l'état de navigation du lien, pas dans l'URL : /contact garde une
 * seule adresse, et document.referrer est vide après une navigation interne.
 * /contact la place dans son champ `source_page`, déjà enregistré avec la
 * demande et affiché aux conseillers (« Page d'origine »).
 */
const CONTACT_PATH = "/contact";
const DIAGNOSTIC_PATH = "/diagnostic-auto";

export interface ContactLinkState {
  contactSource: string;
}

/** État à joindre au lien si la cible est la page de contact, sinon rien. */
export function diagnosticContactState(
  target: string,
  sessionId: string | null,
): ContactLinkState | undefined {
  if (target !== CONTACT_PATH) return undefined;
  return {
    contactSource: sessionId
      ? `${DIAGNOSTIC_PATH}?session=${encodeURIComponent(sessionId)}`
      : DIAGNOSTIC_PATH,
  };
}

/** Lit l'origine ; seule une page du diagnostic est acceptée. */
export function readContactSource(state: unknown): string | null {
  if (typeof state !== "object" || state === null) return null;
  const source = (state as Partial<ContactLinkState>).contactSource;
  return typeof source === "string" &&
    (source === DIAGNOSTIC_PATH || source.startsWith(`${DIAGNOSTIC_PATH}?`))
    ? source
    : null;
}
