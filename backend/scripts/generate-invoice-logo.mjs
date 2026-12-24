/**
 * Mandat NB — logo du site pour les factures PDF.
 *
 * Rend `frontend/public/logo-automecanik-v2.svg` sur fond blanc et l'écrit en
 * couleurs indexées dans `invoice-logo.ts` : le PDF n'a pas à lire de fichier
 * ni à dépendre d'une bibliothèque au moment de l'émission. Un test compare
 * l'empreinte du SVG : un logo changé sans relancer ce script est signalé.
 *
 *   node backend/scripts/generate-invoice-logo.mjs
 */
import { createHash } from 'node:crypto';
import { readFileSync, writeFileSync } from 'node:fs';
import { deflateSync } from 'node:zlib';
import sharp from 'sharp';

const root = new URL('../../', import.meta.url);
const source = 'frontend/public/logo-automecanik-v2.svg';
const target = 'backend/src/modules/orders/services/invoice-logo.ts';
const WIDTH = 888;
const COLOURS = 128;

const svg = readFileSync(new URL(source, root));
const png = await sharp(svg, { density: 144 })
  .resize({ width: WIDTH })
  .flatten({ background: '#ffffff' })
  .png({ palette: true, colours: COLOURS, quality: 100, effort: 10 })
  .toBuffer();
const { data, info } = await sharp(png)
  .removeAlpha()
  .raw()
  .toBuffer({ resolveWithObject: true });

const palette = new Map();
const pixels = Buffer.alloc(info.width * info.height);
for (let i = 0; i < pixels.length; i++) {
  const rgb = data.subarray(i * 3, i * 3 + 3).toString('hex');
  if (!palette.has(rgb)) palette.set(rgb, palette.size);
  pixels[i] = palette.get(rgb);
}
if (palette.size > 256)
  throw new Error(`Palette trop grande : ${palette.size}`);

const base64 = deflateSync(pixels, { level: 9 }).toString('base64');
const chunks = base64.match(/.{1,74}/g).map((l) => `  '${l}',`);
writeFileSync(
  new URL(target, root),
  `/* eslint-disable */
// Généré par backend/scripts/generate-invoice-logo.mjs — ne pas éditer.
export const INVOICE_LOGO = {
  source: '${source}',
  sourceSha256:
    '${createHash('sha256').update(svg).digest('hex')}',
  width: ${info.width},
  height: ${info.height},
  /** Palette RVB en hexadécimal. */
  paletteHex: [
${[...palette.keys()].map((c) => `    '${c}',`).join('\n')}
  ],
  /** Index de palette, un octet par pixel, compressés (Flate) puis base64. */
  pixelsBase64: [
${chunks.map((l) => `  ${l}`).join('\n')}
  ].join(''),
} as const;
`,
);
console.log(
  `${target} : ${info.width}×${info.height}, ${palette.size} couleurs, ${base64.length} caractères`,
);
