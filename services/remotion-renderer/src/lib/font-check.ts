import { execFileSync } from 'child_process';
import { readFileSync } from 'fs';
import { ADVANCES } from './liberation-sans';

// Le calcul de place des plans courts vaut pour un seul fichier de police par graisse.
const FAMILY = 'Liberation Sans';
const FACES = { regular: 'Regular', bold: 'Bold' } as const;

const fc = (command: string, args: string[]) =>
  execFileSync(command, args, { encoding: 'utf8', timeout: 10000 }).trim();

/** Avance en em de chaque caractère demandé ; undefined s'il manque dans la police. */
function fontAdvances(path: string, chars: Iterable<string>): Map<string, number | undefined> {
  const font = readFileSync(path);
  const table = (tag: string) => {
    for (let i = 0; i < font.readUInt16BE(4); i++) {
      const at = 12 + i * 16;
      if (font.toString('latin1', at, at + 4) === tag) return font.readUInt32BE(at + 8);
    }
    throw new Error(`${path}: missing ${tag} table`);
  };
  const cmap = table('cmap');
  let sub = 0;
  for (let i = 0; i < font.readUInt16BE(cmap + 2); i++) {
    const at = cmap + 4 + i * 8;
    const offset = cmap + font.readUInt32BE(at + 4);
    // Windows, Unicode BMP, format 4 : la table présente dans toute police TrueType latine.
    if (font.readUInt32BE(at) === 0x00030001 && font.readUInt16BE(offset) === 4) sub = offset;
  }
  if (!sub) throw new Error(`${path}: unsupported cmap`);
  const segX2 = font.readUInt16BE(sub + 6);
  const glyph = (code: number) => {
    for (let i = 0; i < segX2; i += 2) {
      if (code > font.readUInt16BE(sub + 14 + i)) continue;
      const start = font.readUInt16BE(sub + 16 + segX2 + i);
      if (code < start) return 0;
      const delta = font.readUInt16BE(sub + 16 + 2 * segX2 + i);
      const at = sub + 16 + 3 * segX2 + i;
      const range = font.readUInt16BE(at);
      const id = range ? font.readUInt16BE(at + range + 2 * (code - start)) : code;
      return id && (id + delta) & 0xffff;
    }
    return 0;
  };
  const unitsPerEm = font.readUInt16BE(table('head') + 18);
  const metrics = font.readUInt16BE(table('hhea') + 34);
  const hmtx = table('hmtx');
  const advance = (id: number) =>
    font.readUInt16BE(hmtx + 4 * Math.min(id, metrics - 1)) / unitsPerEm;
  return new Map(
    [...chars].map((c) => {
      const id = glyph(c.codePointAt(0)!);
      return [c, id ? advance(id) : undefined];
    }),
  );
}

/** Fichiers choisis par Fontconfig, ou une erreur si le calcul ne vaut pas pour eux. */
export function checkFonts(): Record<keyof typeof FACES, string> {
  const selected = { regular: '', bold: '' };
  for (const face of ['regular', 'bold'] as const) {
    const style = FACES[face];
    const [file, family] = fc('fc-match', ['-f', '%{file}\n%{family}', `${FAMILY}:${face}`]).split(
      '\n',
    );
    if (family !== FAMILY) throw new Error(`${FAMILY} ${style}: ${family} selected instead`);
    const installed = fc('fc-list', ['-f', '%{file}\n', `:family=${FAMILY}:style=${style}`]);
    const files = [...new Set(installed.split('\n'))];
    if (files.length !== 1 || files[0] !== file)
      throw new Error(`${FAMILY} ${style}: one file expected, found ${files.join(', ')}`);
    const actual = fontAdvances(file, ADVANCES[face].keys());
    const wrong = [...ADVANCES[face]].filter(([c, em]) => actual.get(c) !== em).map(([c]) => c);
    if (wrong.length)
      throw new Error(
        `${file}: ${wrong.length} widths differ from liberation-sans.ts (${wrong
          .slice(0, 8)
          .map((c) => `U+${c.codePointAt(0)!.toString(16).toUpperCase().padStart(4, '0')}`)
          .join(', ')})`,
      );
    selected[face] = file;
  }
  return selected;
}

if (require.main === module) console.log(JSON.stringify(checkFonts()));
