/**
 * local-files.ts — entrées et sorties communes aux analyses hors ligne de ce dossier
 * (opportunity-lens, ai-probe-cycle, video-performance, backlinks-gsc) : arguments fermés, chemins locaux
 * seulement, lecture des relevés CSV remplis à la main. Aucune connexion.
 */
import * as fs from 'node:fs';
import * as path from 'node:path';

export const REPO = path.resolve(__dirname, '..', '..');

/** Appel refusé avant toute lecture ou écriture : code de sortie 2. */
export class Refusal extends Error {}

export function parseArgs(
  argv: string[],
  allowed: readonly string[],
): Map<string, string[]> {
  const out = new Map<string, string[]>();
  for (let i = 0; i < argv.length; i += 2) {
    const name = argv[i].replace(/^--/, '');
    const value = argv[i + 1];
    if (!argv[i].startsWith('--') || !allowed.includes(name)) {
      throw new Refusal(
        'option inconnue : ' +
          argv[i] +
          ' (aucune cible réseau ni base n’est acceptée)',
      );
    }
    if (!value || value.startsWith('--'))
      throw new Refusal('valeur manquante pour --' + name);
    out.set(name, [...(out.get(name) ?? []), value]);
  }
  return out;
}

/** Seul un chemin local est accepté : une URL, un hôte ou un DSN est refusé. */
export function localPath(value: string, mustExist = true): string {
  if (
    /^[a-z][a-z0-9+.-]*:/i.test(value) ||
    value.startsWith('//') ||
    /\bhost=/i.test(value)
  ) {
    throw new Refusal(
      'cible réseau refusée : un chemin de fichier local est attendu',
    );
  }
  const resolved = path.resolve(value);
  if (mustExist && !fs.existsSync(resolved))
    throw new Refusal('fichier absent : ' + value);
  return resolved;
}

/**
 * Contenu d'un fichier ordinaire, contrôlé et lu par la même ouverture : il ne peut pas être remplacé entre
 * les deux. Un lien symbolique, un dossier ou un tube rend `null`.
 */
export function readRegularFile(file: string): string | null {
  let fd: number;
  try {
    fd = fs.openSync(
      file,
      fs.constants.O_RDONLY | fs.constants.O_NOFOLLOW | fs.constants.O_NONBLOCK,
    );
  } catch (error) {
    const code = (error as NodeJS.ErrnoException).code ?? '';
    if (['ELOOP', 'ENOENT', 'ENXIO'].includes(code)) return null;
    throw error;
  }
  try {
    return fs.fstatSync(fd).isFile() ? fs.readFileSync(fd, 'utf8') : null;
  } finally {
    fs.closeSync(fd);
  }
}

/** Texte d'un export : UTF-8, UTF-16 (marque d'ordre des octets) ou, à défaut, Windows-1252. */
export function decodeText(bytes: Buffer): string {
  if (bytes[0] === 0xff && bytes[1] === 0xfe)
    return new TextDecoder('utf-16le').decode(bytes);
  if (bytes[0] === 0xfe && bytes[1] === 0xff)
    return new TextDecoder('utf-16be').decode(bytes);
  try {
    return new TextDecoder('utf-8', { fatal: true }).decode(bytes);
  } catch {
    return new TextDecoder('windows-1252').decode(bytes);
  }
}

/** Lignes lues par en-tête : une colonne ajoutée ou absente ne décale jamais les autres. */
export function parseCsv(text: string): Record<string, string>[] {
  // 65279 = marque d'ordre des octets laissée par un tableur.
  const clean = text.charCodeAt(0) === 65279 ? text.slice(1) : text;
  const separator = /^[^\n,;]*\t/.test(clean)
    ? '\t'
    : /^[^\n,]*;/.test(clean)
      ? ';'
      : ',';
  const rows: string[][] = [[]];
  let field = '';
  let quoted = false;
  const push = () => {
    rows[rows.length - 1].push(field.trim());
    field = '';
  };
  for (let i = 0; i < clean.length; i += 1) {
    const c = clean[i];
    if (quoted) {
      if (c !== '"') field += c;
      else if (clean[i + 1] === '"') {
        field += '"';
        i += 1;
      } else quoted = false;
    } else if (c === '"') quoted = true;
    else if (c === separator) push();
    else if (c === '\n') {
      push();
      rows.push([]);
    } else if (c !== '\r') field += c;
  }
  if (quoted) throw new Error('CSV invalide : guillemet non fermé');
  push();
  const [header, ...body] = rows.filter((r) => r.some((v) => v !== ''));
  if (!header) return [];
  if (new Set(header).size !== header.length)
    throw new Refusal('En-tête en double');
  return body.map((r, n) => {
    if (r.length > header.length) {
      throw new Error(
        'CSV invalide : ligne ' + (n + 2) + ' plus longue que l’en-tête',
      );
    }
    return Object.fromEntries(header.map((h, i) => [h, r[i] ?? '']));
  });
}

export const readCsv = (file: string): Record<string, string>[] =>
  parseCsv(fs.readFileSync(localPath(file), 'utf8'));

export function runCli(main: (argv: string[]) => string): void {
  try {
    process.stdout.write(main(process.argv.slice(2)) + '\n');
  } catch (error) {
    if (!(error instanceof Refusal)) throw error;
    process.stderr.write('REFUS : ' + error.message + '\n');
    process.exitCode = 2;
  }
}
