#!/usr/bin/env node
/**
 * Convertit les logos et les images de partage SVG en WebP avec sharp (dépendance du
 * dépôt).
 *
 *   node scripts/convert-logos.js                    toutes les variantes
 *   node scripts/convert-logos.js logo-og-v2.webp    seulement celles nommées
 *
 * Les textes des SVG sont en tracés : le rendu ne dépend d'aucune police installée.
 * Ces fichiers sont servis « immutable » pendant un an : un dessin modifié prend un
 * nouveau nom (-v3…). Les anciens noms, cités par des partages déjà faits, restent
 * servis : ce sont des copies du fichier courant (LEGACY_NAMES), jamais des dessins.
 *
 * Les images de partage (images/og) gardent leur nom, que R-SEO-09 fige dans le `meta`
 * des routes : après un changement de dessin, vider leur cache Cloudflare.
 */

const fs = require("fs");
const path = require("path");
const sharp = require("sharp");

const PUBLIC_DIR = path.join(__dirname, "../frontend/public");

const VARIANTS = [
  // Logo navbar
  {
    input: "logo-navbar-v2.svg",
    output: "logo-navbar-v2.webp",
    width: 296,
    height: 70,
  },
  {
    input: "logo-navbar-v2.svg",
    output: "logo-navbar-v2@2x.webp",
    width: 592,
    height: 140,
  },

  // Icône carrée (pour favicon, PWA, etc.)
  {
    input: "logo-navbar-v2.svg",
    output: "icon-512-v2.webp",
    width: 512,
    height: 512,
  },
  {
    input: "logo-navbar-v2.svg",
    output: "icon-192-v2.webp",
    width: 192,
    height: 192,
  },

  // Open Graph / Social Media
  {
    input: "logo-automecanik-v2.svg",
    output: "logo-og-v2.webp",
    width: 1200,
    height: 630,
  },
];

/** Images de partage : une par famille de pages (IntentClass, og-constants.ts). */
const SHARE_IMAGES = [
  "blog-conseil",
  "diagnostic",
  "glossaire-reference",
  "guide-achat",
  "outil",
  "panne-symptome",
  "selection",
  "transaction",
].map((name) => ({
  input: `images/og/${name}.svg`,
  output: `images/og/${name}.webp`,
  width: 1200,
  height: 630,
}));

/** Fichier courant → ancien nom, qui en reçoit une copie. */
const LEGACY_NAMES = {
  "logo-navbar-v2.svg": "logo-navbar.svg",
  "logo-automecanik-v2.svg": "logo-automecanik.svg",
  "logo-navbar-v2.webp": "logo-navbar.webp",
  "logo-navbar-v2@2x.webp": "logo-navbar@2x.webp",
  "logo-og-v2.webp": "logo-og.webp",
  "icon-512-v2.webp": "icon-512.webp",
  "icon-192-v2.webp": "icon-192.webp",
};

function copyToLegacyName(file) {
  const legacy = LEGACY_NAMES[file];
  fs.copyFileSync(path.join(PUBLIC_DIR, file), path.join(PUBLIC_DIR, legacy));
  console.log(`${file} → ${legacy} (copie)`);
}

/** Refuse un rendu dont le dessin touche le bord : un mot y serait coupé. */
async function assertNotCropped(file) {
  const { data, info } = await sharp(file)
    .ensureAlpha()
    .extractChannel(3)
    .raw()
    .toBuffer({ resolveWithObject: true });
  for (let y = 0; y < info.height; y++) {
    const row = y * info.width;
    if (data[row] > 0 || data[row + info.width - 1] > 0) {
      throw new Error(
        `${path.basename(file)} : le dessin touche le bord, élargir le viewBox`,
      );
    }
  }
}

async function main() {
  const wanted = process.argv.slice(2);
  const unknown = wanted.filter(
    (name) => ![...VARIANTS, ...SHARE_IMAGES].some((v) => v.output === name),
  );
  if (unknown.length > 0) {
    throw new Error(`Variante inconnue : ${unknown.join(", ")}`);
  }

  for (const { input, output, width, height } of VARIANTS) {
    if (wanted.length > 0 && !wanted.includes(output)) continue;
    const outputPath = path.join(PUBLIC_DIR, output);
    await sharp(path.join(PUBLIC_DIR, input))
      .resize(width, height, {
        fit: "contain",
        background: { r: 0, g: 0, b: 0, alpha: 0 },
      })
      .webp({ quality: 90 })
      .toFile(outputPath);
    await assertNotCropped(outputPath);
    console.log(`${input} → ${output} (${width}×${height})`);
    copyToLegacyName(input);
    copyToLegacyName(output);
  }

  for (const { input, output, width, height } of SHARE_IMAGES) {
    if (wanted.length > 0 && !wanted.includes(output)) continue;
    await sharp(path.join(PUBLIC_DIR, input))
      .resize(width, height)
      .flatten({ background: "#ffffff" })
      .webp({ quality: 90 })
      .toFile(path.join(PUBLIC_DIR, output));
    console.log(`${input} → ${output} (${width}×${height})`);
  }
}

main().catch((error) => {
  console.error(error.message);
  process.exit(1);
});
