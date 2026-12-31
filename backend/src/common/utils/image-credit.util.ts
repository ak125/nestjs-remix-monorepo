/**
 * Crédit d'une photo (colonne `rip_credit` des tables d'images R1 et R3).
 *
 *  - NULL : non renseigné, la photo n'est pas servie et le manque est signalé ;
 *  - []   : vérifié, personne à citer ;
 *  - liste : auteurs à citer ; un champ vide et la photo n'est pas servie.
 */
export interface ImageCredit {
  auteur: string;
  /** Titre de l'œuvre, écrit dans le lien vers la source. */
  titre?: string;
  /** Adresse de la page ou de la vidéo d'origine. */
  source: string;
  licence: string;
  lien_licence: string;
  retouchee: boolean;
}

const isText = (value: unknown): boolean =>
  typeof value === 'string' && value.trim() !== '';
const isLink = (value: unknown): boolean =>
  typeof value === 'string' && /^https:\/\/\S+$/.test(value);

function isImageCredit(value: unknown): value is ImageCredit {
  if (typeof value !== 'object' || value === null) return false;
  const credit = value as Partial<ImageCredit>;
  return (
    isText(credit.auteur) &&
    (credit.titre === undefined || isText(credit.titre)) &&
    isLink(credit.source) &&
    isText(credit.licence) &&
    isLink(credit.lien_licence) &&
    typeof credit.retouchee === 'boolean'
  );
}

/**
 * Lignes d'images servables, chacune avec ses auteurs. Un crédit non renseigné ou
 * incomplet écarte la ligne, motif au journal.
 */
export function withImageCredits<
  T extends { rip_slot_id: string; rip_credit?: unknown },
>(
  rows: T[],
  context: string,
  logger?: { warn: (message: string) => void },
): Array<T & { credits: ImageCredit[] }> {
  return rows.flatMap((row) => {
    const label = `[IMG-CREDIT] ${context} slot=${row.rip_slot_id}`;
    const raw = row.rip_credit ?? null;
    if (raw === null) {
      logger?.warn(`${label}: crédit non renseigné, photo non servie`);
      return [];
    }
    if (!Array.isArray(raw) || !raw.every(isImageCredit)) {
      logger?.warn(`${label}: crédit incomplet, photo non servie`);
      return [];
    }
    return [{ ...row, credits: raw }];
  });
}

/** Auteurs des photos affichées, chacun une fois par source. */
export function mergeImageCredits(
  lists: Array<ImageCredit[] | undefined>,
): ImageCredit[] {
  const merged = new Map<string, ImageCredit>();
  for (const credit of lists.flatMap((list) => list ?? [])) {
    const key = `${credit.source} ${credit.lien_licence} ${credit.retouchee}`;
    if (!merged.has(key)) merged.set(key, credit);
  }
  return [...merged.values()];
}
