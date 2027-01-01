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

/** Mention sous une image faite ou modifiée par IA (colonne `rip_ai_mention`) ; NULL = aucune. */
export const AI_MENTIONS = ['generee', 'modifiee'] as const;
export type AiMention = (typeof AI_MENTIONS)[number];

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

/** Bucket des photos du site : stockage, proxy /img, ou chemin seul. */
const UPLOADS_PATH =
  /^\/?(?:(?:storage\/v1\/(?:object|render\/image)\/public|img)\/)?uploads\/(.+)$/;
const PROXY_ROUTE = '/imgproxy/';
const PROXY_SOURCE = '/plain/';
/** Format demandé à imgproxy : en fin d'adresse, ou devant un paramètre ou une ancre. */
const PROXY_FORMAT = /@(?:webp|avif|jpe?g|png|gif)(?=[?#]|$)/i;
const OWN_HOST = /^(?:www\.)?automecanik\.com$/;

/** Source d'une adresse imgproxy, sans le format demandé ni ce qui le suit (paramètre, ancre). */
function proxiedSource(address: string): string | null {
  const route = address.indexOf(PROXY_ROUTE);
  if (route < 0) return null;
  // Le « / » final de la route peut être celui qui ouvre « /plain/ ».
  const plain = address.indexOf(PROXY_SOURCE, route + PROXY_ROUTE.length - 1);
  if (plain < 0) return null;
  const source = address.slice(plain + PROXY_SOURCE.length);
  if (!source) return null;
  const format = source.search(PROXY_FORMAT);
  return format < 0 ? source : source.slice(0, format);
}

/**
 * Fichier que désigne une adresse. Une photo du site se lit par plusieurs routes (stockage,
 * /img, imgproxy), avec ou sans paramètre : même `path`. `host` est celui du stockage, absent
 * quand la route du site le tait. Ailleurs, `path` est l'adresse entière.
 */
function imageFile(address: string): { host: string | null; path: string } {
  let url = proxiedSource(address) ?? address;
  try {
    if (/^https?%3A/i.test(url)) url = decodeURIComponent(url);
    const { protocol, host, pathname } = new URL(url, 'site:/');
    const path = decodeURIComponent(pathname).replace(/\/{2,}/g, '/');
    const local = protocol === 'site:' || OWN_HOST.test(host);
    const upload = path.match(UPLOADS_PATH)?.[1];
    if (upload && (local || path.startsWith('/storage/'))) {
      return { host: local ? null : host, path: upload };
    }
    if (protocol === 'site:') {
      return { host: null, path: path.replace(/^\//, '') };
    }
  } catch {
    // Adresse mal formée : comparée telle quelle.
  }
  return { host: null, path: url };
}

/** Les deux adresses désignent la même photo ; deux stockages différents, jamais. */
function sameImageFile(a: string, b: string): boolean {
  const [x, y] = [imageFile(a), imageFile(b)];
  return x.path === y.path && (x.host === y.host || !x.host || !y.host);
}

/**
 * Mention d'IA du fichier que désigne une adresse. Elle appartient au fichier : repris à un
 * autre emplacement, ou par l'image du catalogue, il la garde.
 */
export function aiMentionByFile(
  rows: { rip_image_url?: string | null; rip_ai_mention?: AiMention | null }[],
): (url?: string | null) => AiMention | null {
  const marked = rows.filter((row) => row.rip_image_url && row.rip_ai_mention);
  return (url) =>
    (url &&
      marked.find((row) => sameImageFile(row.rip_image_url!, url))
        ?.rip_ai_mention) ||
    null;
}

/**
 * Lignes d'images servables, chacune avec ses auteurs. Un crédit incomplet
 * écarte la ligne, motif au journal.
 */
export function withImageCredits<
  T extends {
    rip_slot_id: string;
    rip_image_url?: string | null;
    rip_credit?: unknown;
    rip_ai_mention?: AiMention | null;
  },
>(
  rows: T[],
  context: string,
  logger?: { warn: (message: string) => void },
): Array<T & { credits: ImageCredit[]; aiMention: AiMention | null }> {
  const mentionOf = aiMentionByFile(rows);
  return rows.flatMap((row) => {
    const label = `[IMG-CREDIT] ${context} slot=${row.rip_slot_id}`;
    const raw = row.rip_credit ?? null;
    const aiMention = row.rip_ai_mention ?? mentionOf(row.rip_image_url);
    if (raw === null) {
      logger?.warn(`${label}: crédit non renseigné`);
      return [{ ...row, credits: [], aiMention }];
    }
    if (!Array.isArray(raw) || !raw.every(isImageCredit)) {
      logger?.warn(`${label}: crédit incomplet, photo non servie`);
      return [];
    }
    // Refaite par IA d'après une photo sous licence, une image porte la mention et l'auteur.
    return [{ ...row, credits: raw, aiMention }];
  });
}

/** Colonnes facultatives lues avec une photo, et ce que leur absence change. */
const PHOTO_COLUMNS = {
  rip_credit: 'photos servies sans crédit',
  rip_ai_mention: 'photos servies sans mention d’IA',
};

/**
 * Lit des photos avec leur crédit et leur origine. Si la base n'a pas encore une de ces
 * colonnes (42703, migration non passée), relit sans elle : les photos restent servies
 * et l'incident est écrit au journal. Toute autre erreur est rendue telle quelle.
 */
export async function readWithImageCredit<
  R extends { error: { code?: string; message: string } | null },
>(
  read: (photoColumns: string) => PromiseLike<R>,
  context: string,
  logger: { error: (message: string) => void },
): Promise<R> {
  let columns = Object.keys(PHOTO_COLUMNS) as (keyof typeof PHOTO_COLUMNS)[];
  for (;;) {
    const result = await read(columns.map((column) => `, ${column}`).join(''));
    const { error } = result;
    const missing =
      error?.code === '42703' &&
      columns.find((column) => error.message.includes(column));
    if (!missing) return result;
    logger.error(
      `[IMG-CREDIT] ${context}: colonne ${missing} absente, ${PHOTO_COLUMNS[missing]} (${error.message})`,
    );
    columns = columns.filter((column) => column !== missing);
  }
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
 * si un crédit est fourni. La mention d'IA appartient au fichier : une autre photo repart
 * sans elle, la même photo sous une autre adresse la garde.
 */
export function imageChange(
  seen: { rip_image_url: string | null; rip_credit: unknown },
  imageUrl: string,
  credit?: unknown,
): {
  rip_image_url?: string;
  rip_credit?: ImageCredit[];
  rip_ai_mention?: null;
} {
  if (!isText(imageUrl)) {
    throw new BadRequestException('Adresse de la photo manquante');
  }
  const replaced = seen.rip_image_url !== imageUrl;
  if (!replaced && credit === undefined) {
    parseImageCredits(seen.rip_credit);
    return {};
  }
  const rip_credit = parseImageCredits(credit);
  if (!replaced) return { rip_credit };
  return {
    rip_image_url: imageUrl,
    rip_credit,
    ...(!(
      seen.rip_image_url && sameImageFile(seen.rip_image_url, imageUrl)
    ) && { rip_ai_mention: null }),
  };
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
