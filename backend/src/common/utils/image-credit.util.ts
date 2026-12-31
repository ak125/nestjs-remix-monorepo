import { BadRequestException } from '@nestjs/common';

/**
 * Crédit d'une photo (colonne `rip_credit` des tables d'images R1 et R3).
 *
 *  - NULL : non renseigné, la photo reste servie et le manque est signalé ;
 *  - []   : vérifié, personne à citer ;
 *  - liste : auteurs à citer ; un champ vide et la photo n'est pas servie.
 */
export interface ImageCredit {
  auteur: string;
  /** Titre de l'œuvre, facultatif. */
  titre?: string;
  /** Adresse de la page ou de la vidéo d'origine. */
  source: string;
  licence: string;
  lien_licence: string;
  retouchee: boolean;
}

/** Où une photo s'affiche : page gamme (R1) ou guide (R3), et sa place dans la page. */
export interface ImagePlace {
  page: 'gamme' | 'conseils';
  section: string;
  /** Légende, seulement si la section montre aussi des photos d'une autre source. */
  legende?: string;
}

export interface PlacedImageCredit extends ImageCredit {
  emplacements: ImagePlace[];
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
    isLink(credit.source) &&
    isText(credit.licence) &&
    isLink(credit.lien_licence) &&
    typeof credit.retouchee === 'boolean'
  );
}

/**
 * Lignes d'images servables, chacune avec ses auteurs. Un crédit incomplet
 * écarte la ligne, motif au journal.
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
      logger?.warn(`${label}: crédit non renseigné`);
      return [{ ...row, credits: [] }];
    }
    if (!Array.isArray(raw) || !raw.every(isImageCredit)) {
      logger?.warn(`${label}: crédit incomplet, photo non servie`);
      return [];
    }
    return [{ ...row, credits: raw }];
  });
}

/**
 * Lit des photos avec leur crédit. Si la base n'a pas encore la colonne
 * `rip_credit` (42703, migration non passée), relit sans elle : les photos
 * restent servies, sans crédit, et l'incident est écrit au journal. Toute autre
 * erreur est rendue telle quelle à l'appelant.
 */
export async function readWithImageCredit<
  R extends { error: { code?: string; message: string } | null },
>(
  read: (creditColumn: string) => PromiseLike<R>,
  context: string,
  logger: { error: (message: string) => void },
): Promise<R> {
  const result = await read(', rip_credit');
  const { error } = result;
  if (error?.code !== '42703' || !error.message.includes('rip_credit')) {
    return result;
  }
  logger.error(
    `[IMG-CREDIT] ${context}: colonne rip_credit absente, photos servies sans crédit (${error.message})`,
  );
  return read('');
}

/** Crédit reçu avec une photo : liste d'auteurs complets, ou vide si personne n'est à citer. */
export function parseImageCredits(value: unknown): ImageCredit[] {
  if (Array.isArray(value) && value.every(isImageCredit)) return value;
  throw new BadRequestException(
    'Auteur, source et licence de la photo à fournir. Rien n’a été changé.',
  );
}

/**
 * Ce qui change quand on pose `imageUrl` à la place de la photo vue. Une photo n'est
 * jamais posée sans crédit connu : la photo en place reste alors telle quelle. La même
 * adresse n'est pas réécrite et garde son crédit, s'il est valable pour la page, sauf
 * si un crédit est fourni.
 */
export function imageChange(
  seen: { rip_image_url: string | null; rip_credit: unknown },
  imageUrl: string,
  credit?: unknown,
): { rip_image_url?: string; rip_credit?: ImageCredit[] } {
  if (!isText(imageUrl)) {
    throw new BadRequestException('Adresse de la photo manquante');
  }
  const replaced = seen.rip_image_url !== imageUrl;
  if (!replaced && credit === undefined) {
    parseImageCredits(seen.rip_credit);
    return {};
  }
  const rip_credit = parseImageCredits(credit);
  return replaced ? { rip_image_url: imageUrl, rip_credit } : { rip_credit };
}

/**
 * Ce qu'une approbation demande : rien si la ligne est déjà approuvée, sinon un crédit
 * valable quand elle porte une photo que la page ne montrait pas encore. `served` : les
 * autres statuts que la page affiche déjà. Rend `false` s'il n'y a rien à écrire.
 */
export function checkApproval(
  seen: {
    rip_status: string | null;
    rip_image_url: string | null;
    rip_credit: unknown;
  },
  served: string[] = [],
): boolean {
  if (seen.rip_status === 'approved') return false;
  if (seen.rip_image_url && !served.includes(seen.rip_status ?? '')) {
    parseImageCredits(seen.rip_credit);
  }
  return true;
}

/** Filtre PostgREST : la valeur lue est encore celle de la base au moment d'écrire. */
export function stillSeen(value: unknown): ['is' | 'eq', string | null] {
  if (value === null || value === undefined) return ['is', null];
  return ['eq', typeof value === 'string' ? value : JSON.stringify(value)];
}

/** Auteurs des photos affichées, chacun une fois par source. */
export function mergeImageCredits(
  credits: PlacedImageCredit[],
): PlacedImageCredit[] {
  const merged = new Map<string, PlacedImageCredit>();
  // Un titre donné une fois vaut pour toute la source.
  const titles = new Map<string, string>();
  for (const { titre, ...credit } of credits) {
    if (titre && isText(titre)) titles.set(credit.source, titre);
    const key = `${credit.source} ${credit.lien_licence} ${credit.retouchee}`;
    const known = merged.get(key);
    merged.set(key, {
      ...(known ?? credit),
      emplacements: [...(known?.emplacements ?? []), ...credit.emplacements],
    });
  }
  return [...merged.values()].map((credit) => {
    const titre = titles.get(credit.source);
    return titre ? { ...credit, titre } : credit;
  });
}
