/**
 * Images de partage et logo cités par le site : dessinés, au bon format, existants.
 * Les huit images de images/og ont été servies dix mois avec « Placeholder OG Image ».
 */
import { execFileSync } from "node:child_process";
import { existsSync, readFileSync, readdirSync } from "node:fs";
import { resolve } from "node:path";
import sharp from "sharp";
import { describe, expect, it } from "vitest";
import { SITE_CONFIG } from "~/config/site";

const ROOT = resolve(__dirname, "../../..");
const PUBLIC = resolve(ROOT, "frontend/public");
const OG = resolve(PUBLIC, "images/og");
const IMAGES = readdirSync(OG).filter((name) => name.endsWith(".webp"));
const read = (file: string) => readFileSync(resolve(ROOT, file), "utf8");
const CODE = execFileSync(
  "git",
  ["ls-files", "-z", "--", "frontend/app", "backend/src"],
  { cwd: ROOT, encoding: "utf8", maxBuffer: 64 * 1024 * 1024 },
)
  .split("\0")
  .filter((file) => /\.[jt]sx?$/.test(file))
  .filter((file) => existsSync(resolve(ROOT, file)));

/** Part de la couleur la plus présente, par pas de 32 : 95 % et plus sur une image provisoire. */
async function flatShare(input: string | Buffer): Promise<number> {
  const { data, info } = await sharp(input)
    .removeAlpha()
    .raw()
    .toBuffer({ resolveWithObject: true });
  const counts = new Map<number, number>();
  for (let i = 0; i < data.length; i += 3) {
    const key =
      ((data[i] >> 5) << 6) | ((data[i + 1] >> 5) << 3) | (data[i + 2] >> 5);
    counts.set(key, (counts.get(key) ?? 0) + 1);
  }
  return Math.max(...counts.values()) / (info.width * info.height);
}

const MAX_FLAT = 0.9;

describe("images de partage", () => {
  it("une image par nom cité dans le code", () => {
    const cited = new Set(
      CODE.flatMap((file) =>
        [...read(file).matchAll(/\/images\/og\/([\w-]+\.webp)/g)].map(
          (match) => match[1],
        ),
      ),
    );
    expect(cited.size).toBeGreaterThan(5);
    expect([...cited].filter((name) => !IMAGES.includes(name))).toEqual([]);
  });

  it("reconnaît une image provisoire, même réenregistrée", async () => {
    const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="630"><rect width="1200" height="630" fill="#d93025"/><g fill="#fff"><rect x="366" y="235" width="470" height="24"/><rect x="356" y="300" width="488" height="24"/></g></svg>`;
    const fake = await sharp(Buffer.from(svg)).webp({ quality: 60 }).toBuffer();
    expect(await flatShare(fake)).toBeGreaterThan(MAX_FLAT);
  });

  it.each(IMAGES)("%s : dessinée, 1200 × 630, légère", async (name) => {
    const bytes = readFileSync(resolve(OG, name));
    const { width, height } = await sharp(bytes).metadata();
    expect([width, height]).toEqual([1200, 630]);
    expect(bytes.length).toBeLessThan(100_000);
    expect(await flatShare(bytes)).toBeLessThan(MAX_FLAT);
  });

  it.each(IMAGES)("%s : texte sans prix, délai ni promesse", (name) => {
    const svg = readFileSync(
      resolve(OG, name.replace(".webp", ".svg")),
      "utf8",
    );
    const title = svg.match(/<title>([^<]+)<\/title>/)?.[1] ?? "";
    expect(title).toMatch(/\. AUTOMECANIK$/);
    expect(title).not.toMatch(
      /placeholder|€|\d|prix|pas cher|livraison|garanti|gratuit/i,
    );
    expect(svg).not.toContain("<text");
  });
});

describe("logo des données structurées", () => {
  it("existe et fait au moins 112 × 112 px, comme Google le demande", async () => {
    const { width, height } = await sharp(
      resolve(PUBLIC, SITE_CONFIG.logo.path.slice(1)),
    ).metadata();
    expect(Math.min(width ?? 0, height ?? 0)).toBeGreaterThanOrEqual(112);
    expect(SITE_CONFIG.logo.url).toBe(
      `https://www.automecanik.com${SITE_CONFIG.logo.path}`,
    );
    expect(read("backend/src/config/site.constants.ts")).toContain(
      `SITE_LOGO_PATH = '${SITE_CONFIG.logo.path}'`,
    );
  });

  it.each([
    "home/HomepageJsonLd.tsx",
    "guide/guide-schemas.ts",
    "guide/r6-guide-schemas.ts",
  ])("%s emploie ce logo, pas celui de 70 px de haut", (name) => {
    const source = read(`frontend/app/components/${name}`);
    expect(source).toContain("SITE_CONFIG.logo.url");
    expect(source).not.toContain("logo-navbar-v2.webp");
  });

  it("aucun logo.png ni logo.svg, qui répondent 404", () => {
    const broken = CODE.filter((file) =>
      /["'/]logo\.(png|svg)["']/.test(read(file)),
    );
    expect(broken).toEqual([]);
  });

  it("chaque adresse de logo écrite dans un schéma a son fichier dans public/", () => {
    // Les logos de constructeurs (`${alias}`) viennent du stockage, pas de public/.
    const written = CODE.filter(
      (file) =>
        file.startsWith("frontend/app/") && read(file).includes('"@type"'),
    ).flatMap((file) =>
      [
        ...read(file).matchAll(
          /\blogo"?:\s*(?:\{[^{}]*?\burl:\s*)?["'`]([^"'`$]+)["'`]/g,
        ),
      ].map((match) => ({ file, url: match[1] })),
    );
    expect(written.length).toBeGreaterThan(0);
    const missing = written.filter(
      ({ url }) =>
        !existsSync(
          resolve(
            PUBLIC,
            url.replace("https://www.automecanik.com", "").slice(1),
          ),
        ),
    );
    expect(missing).toEqual([]);
  });
});
