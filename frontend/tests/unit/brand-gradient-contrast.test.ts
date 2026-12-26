/**
 * Textes posés sur les dégradés de marque.
 *
 * Le dégradé garde les teintes de la marque. Le titre est blanc ou foncé selon
 * le contraste, et blanc sur voile noir quand le dégradé va du noir au jaune.
 */
// @vitest-environment node
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";

import { brandColorsService } from "~/services/brand-colors.service";

const APP = resolve(__dirname, "../../app");
const read = (file: string) => readFileSync(resolve(APP, file), "utf8");
const HERO = "components/pieces/hero";
const BRAND_PAGE = "routes/constructeurs.$brand[.]html.tsx";
const BRANDS = brandColorsService.getAvailableBrands();

const rgb = (hex: string) =>
  [1, 3, 5].map((start) => parseInt(hex.slice(start, start + 2), 16));

function luminance(color: number[]): number {
  const [r, g, b] = color.map((value) => {
    const channel = value / 255;
    return channel <= 0.04045
      ? channel / 12.92
      : ((channel + 0.055) / 1.055) ** 2.4;
  });
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

function contrast(a: number[], b: number[]): number {
  const [light, dark] = [luminance(a), luminance(b)].sort((x, y) => y - x);
  return (light + 0.05) / (dark + 0.05);
}

const stops = (alias: string) =>
  brandColorsService
    .getBrandGradient(alias)
    .backgroundImage.match(/#[0-9a-f]{6}/gi) ?? [];

/** Pire contraste du titre sur 100 points du dégradé, voile compris. */
function worstTitleContrast(alias: string): number {
  const { color, backgroundColor } = brandColorsService.getBrandTitleStyle(alias);
  const veil = Number(backgroundColor?.match(/\/ (\d+)%/)?.[1] ?? 0) / 100;
  const colors = stops(alias).map(rgb);
  let worst = Infinity;
  for (let step = 0; step <= 100; step += 1) {
    const segment = step < 50 ? 0 : 1;
    const ratio = (step - segment * 50) / 50;
    const background = colors[segment].map(
      (value, channel) =>
        (value + (colors[segment + 1][channel] - value) * ratio) * (1 - veil),
    );
    worst = Math.min(worst, contrast(rgb(color), background));
  }
  return worst;
}

describe("bandeaux aux couleurs de la marque", () => {
  it.each(BRANDS)("%s : garde ses teintes d'origine", (alias) => {
    const { from, via, to } = brandColorsService.getBrandColors(alias)!.gradient;
    expect(stops(alias)).toEqual([from, via, to]);
  });

  it.each([...BRANDS, "marque-inconnue"])("%s : titre lisible partout", (alias) => {
    expect(stops(alias)).toHaveLength(3);
    expect(worstTitleContrast(alias)).toBeGreaterThanOrEqual(4.5);
  });

  it("choisit blanc, foncé ou voile selon le dégradé", () => {
    expect(brandColorsService.getBrandTitleStyle("peugeot")).toEqual({
      color: "#FFFFFF",
    });
    expect(brandColorsService.getBrandTitleStyle("smart")).toEqual({
      color: "#0F172A",
    });
    for (const alias of ["renault", "opel"]) {
      const style = brandColorsService.getBrandTitleStyle(alias);
      expect(style.color).toBe("#FFFFFF");
      expect(style.backgroundColor).toMatch(/^rgb\(0 0 0 \/ \d+%\)$/);
    }
  });

  it("fond le voile dans la couleur, sans bord au ras du titre", () => {
    const veiled = BRANDS.map((alias) =>
      brandColorsService.getBrandTitleStyle(alias),
    ).filter((style) => style.backgroundColor);
    expect(veiled.length).toBeGreaterThan(0);
    const opacity = (color: string) => Number(color.match(/\/ ([\d.]+)%/)![1]);
    for (const { backgroundColor, boxShadow } of veiled) {
      const shadows = [
        ...boxShadow!.matchAll(
          /0 0 clamp\((\d+)px, [^)]+\) clamp\((\d+)px, [^)]+\) (rgb\([^)]+\))/g,
        ),
      ];
      expect(shadows).toHaveLength(2);
      let light = 1;
      for (const [, blur, spread, color] of shadows) {
        expect(Number(spread)).toBeGreaterThan(Number(blur));
        light *= 1 - opacity(color) / 100;
      }
      // Les deux ombres réunies ont l'opacité du voile : aucune marche.
      expect((1 - light) * 100).toBeCloseTo(opacity(backgroundColor!), 0);
    }
  });

  it.each([
    ["components/pieces/PiecesHeader.tsx", "style={titleStyle}"],
    [BRAND_PAGE, "style={brandTitle}"],
  ])("%s : le H1 prend la couleur calculée", (file, style) => {
    const source = read(file);
    const h1 = source.match(/<h1[\s\S]*?<\/h1>/)?.[0] ?? "";
    expect(h1).not.toBe("");
    expect(h1).not.toMatch(/text-(?:white|foreground|black|(?:gray|slate|neutral)-)/);
    expect(source.slice(0, source.indexOf("<h1")).slice(-260)).toContain(style);
  });

  it.each(["PiecesHeroFactChip", "PiecesHeroMetaStrip", "PiecesHeroPriceCard"])(
    "%s : texte foncé sur fond blanc",
    (name) => {
      const source = read(`${HERO}/${name}.tsx`);
      expect(source).toContain("bg-white/90");
      expect(source).toContain("text-slate-900");
    },
  );

  it("les bandeaux de la page constructeur gardent le dégradé mesuré", () => {
    expect(read(BRAND_PAGE)).not.toContain("brandColor.backgroundImage");
  });
});
