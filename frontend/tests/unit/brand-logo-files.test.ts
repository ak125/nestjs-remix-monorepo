/**
 * Le logo écrit AUTOMECANIK, en entier. Les fichiers servis ont longtemps écrit le
 * nom sans son second I, et l'image de partage coupait le K.
 */
import { execFileSync } from "node:child_process";
import { existsSync, readFileSync } from "node:fs";
import { resolve } from "node:path";
import sharp from "sharp";
import { describe, expect, it } from "vitest";

const ROOT = resolve(__dirname, "../../..");
const PUBLIC = resolve(ROOT, "frontend/public");
const read = (file: string) => readFileSync(resolve(ROOT, file), "utf8");

const TYPO = /automecank/i;

const SOURCES = execFileSync(
  "git",
  [
    "ls-files",
    "-z",
    "--",
    "frontend/app",
    "frontend/public",
    "backend/src",
    "packages",
    "scripts",
    "config",
    ".github",
  ],
  { cwd: ROOT, encoding: "utf8", maxBuffer: 64 * 1024 * 1024 },
)
  .split("\0")
  .filter((file) =>
    /\.(svg|tsx?|[cm]?js|jsx|json|css|html|ya?ml)$|Caddyfile$/.test(file),
  )
  .filter((file) => existsSync(resolve(ROOT, file)));

const LOGO_SVGS = ["logo-navbar-v2.svg", "logo-automecanik-v2.svg"];
const LOGO_WEBPS: [string, number, number][] = [
  ["logo-navbar-v2.webp", 296, 70],
  ["logo-navbar-v2@2x.webp", 592, 140],
  ["logo-og-v2.webp", 1200, 630],
  ["icon-512-v2.webp", 512, 512],
  ["icon-192-v2.webp", 192, 192],
];
/** Anciens noms, cités par des partages déjà faits : copies du fichier courant. */
const LEGACY = [...LOGO_SVGS, ...LOGO_WEBPS.map(([name]) => name)].map(
  (name) => [name.replace("-v2", ""), name],
);
const CITED =
  /(?:automecanik\.com|DOMAIN\}|OG_BASE\}|["'`])\/((?:logo|icon)-[\w@-]+\.(?:webp|svg|png))/g;

describe("fichiers du logo", () => {
  it("n'écrit nulle part le nom sans son second I", () => {
    expect(SOURCES.length).toBeGreaterThan(1000);
    expect(SOURCES.filter((file) => TYPO.test(read(file)))).toEqual([]);
  });

  it.each(LOGO_SVGS)("%s : nom dans <title>, texte en tracés", (name) => {
    const svg = readFileSync(resolve(PUBLIC, name), "utf8");
    expect(svg).toContain("<title>AUTOMECANIK</title>");
    expect(svg).not.toContain("<text");
  });

  it.each(LOGO_WEBPS)("%s : %i × %i, rien de coupé", async (name, w, h) => {
    const { data, info } = await sharp(resolve(PUBLIC, name))
      .ensureAlpha()
      .extractChannel(3)
      .raw()
      .toBuffer({ resolveWithObject: true });
    expect([info.width, info.height]).toEqual([w, h]);
    const touching = Array.from({ length: h }, (_, y) => y * w).filter(
      (row) => data[row] > 0 || data[row + w - 1] > 0,
    );
    expect(touching).toEqual([]);
  });

  it.each(LEGACY)("ancien nom %s : copie exacte de %s", (legacy, current) => {
    const old = readFileSync(resolve(PUBLIC, legacy));
    expect(old.equals(readFileSync(resolve(PUBLIC, current)))).toBe(true);
  });

  it("le code cite des logos qui existent, sous leur nom courant", () => {
    const cited = new Set(
      SOURCES.filter((file) =>
        /^(?:(?:frontend\/app|backend\/src)\/.+|.+manifest\.json)$/.test(file),
      )
        .flatMap((file) => [...read(file).matchAll(CITED)])
        .map((match) => match[1]),
    );
    expect(cited.size).toBeGreaterThan(0);
    expect(
      [...cited].filter((name) => !existsSync(resolve(PUBLIC, name))),
    ).toEqual([]);
    const old = LEGACY.map(([legacy]) => legacy);
    expect([...cited].filter((name) => old.includes(name))).toEqual([]);
  });
});
