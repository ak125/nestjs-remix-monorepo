/**
 * Textes posés sur les dégradés de marque.
 *
 * Le dégradé garde les teintes de la marque. Le titre est blanc ou foncé selon
 * le contraste, et blanc sur voile noir quand le dégradé va du noir au jaune.
 * La page constructeur (R7) a son propre bandeau, marine pour toutes les
 * marques : ses couleurs sont lues dans le HTML rendu.
 */
// @vitest-environment node
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import tokens from "@fafa/design-tokens/tailwind-tokens";
import { createElement } from "react";
import { renderToStaticMarkup } from "react-dom/server";
import { createMemoryRouter, RouterProvider } from "react-router";
import { describe, expect, it } from "vitest";

import { buildBrandPageContent } from "~/components/constructeurs/brand-page-content";
import { BrandPage } from "~/components/constructeurs/BrandPage";
import { brandColorsService } from "~/services/brand-colors.service";

const APP = resolve(__dirname, "../../app");
const read = (file: string) => readFileSync(resolve(APP, file), "utf8");
const HERO = "components/pieces/hero";
const BRAND_PAGE = "routes/constructeurs.$brand[.]html.tsx";
const BRAND_PAGE_VIEW = "components/constructeurs/BrandPage.tsx";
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

/** Valeur d'une couleur Tailwind du bandeau R7 : « white », « navy-500 ». */
function tokenRgb(name: string): number[] {
  if (name === "white") return [255, 255, 255];
  const [family, step] = name.split("-");
  const colors = tokens.colors as unknown as Record<
    string,
    Record<string, string>
  >;
  return rgb(colors[family][step]);
}

/** Bandeau de la page constructeur tel que le serveur le rend. */
function renderBrandHeader() {
  const brand = {
    marque_id: 140,
    marque_name: "RENAULT",
    marque_alias: "renault",
    marque_logo: "/logo.webp",
  } as Parameters<typeof BrandPage>[0]["brand"];
  const router = createMemoryRouter([
    {
      path: "/",
      element: createElement(BrandPage, {
        brand,
        content: buildBrandPageContent(brand.marque_name),
        gammes: [],
        parts: [],
        vehicles: [],
        relatedBrands: [],
        vehicleBrands: [],
      }),
    },
  ]);
  const html = renderToStaticMarkup(createElement(RouterProvider, { router }));
  const [, header] = html.match(/class="([^"]*bg-gradient-to-r[^"]*)"/)!;
  const [, h1, content] = html.match(/<h1 class="([^"]*)">([\s\S]*?)<\/h1>/)!;
  const [, name] = content.match(/<span class="([^"]*)">/)!;
  const stop = (kind: string) =>
    header.match(new RegExp(`(?:^| )${kind}-([a-z]+-\\w+)`))![1];
  return {
    header,
    h1,
    name,
    gradient: ["from", "via", "to"].map((kind) => tokenRgb(stop(kind))),
  };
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

  it.each([["components/pieces/PiecesHeader.tsx", "style={titleStyle}"]])(
    "%s : le H1 prend la couleur calculée",
    (file, style) => {
      const source = read(file);
      const h1 = source.match(/<h1[\s\S]*?<\/h1>/)?.[0] ?? "";
      expect(h1).not.toBe("");
      expect(h1).not.toMatch(
        /text-(?:white|foreground|black|(?:gray|slate|neutral)-)/,
      );
      expect(source.slice(0, source.indexOf("<h1")).slice(-260)).toContain(
        style,
      );
    },
  );

  it("page constructeur : H1 blanc et nom de marque lisibles sur tout le bandeau", () => {
    const { header, h1, name, gradient } = renderBrandHeader();
    // Le H1 hérite du blanc du bandeau ; seul le nom de marque a sa couleur.
    expect(header.split(" ")).toContain("text-white");
    expect(h1).not.toMatch(/(?:^| )text-(?!\d?xl|sm|base|lg)/);
    const brandColor = name.match(/(?:^| )text-([a-z]+-\d+)/)![1];
    for (const text of ["white", brandColor]) {
      const worst = Math.min(
        ...[0, 1].flatMap((segment) =>
          Array.from({ length: 51 }, (_, step) =>
            contrast(
              tokenRgb(text),
              gradient[segment].map(
                (value, channel) =>
                  value +
                  (gradient[segment + 1][channel] - value) * (step / 50),
              ),
            ),
          ),
        ),
      );
      expect(worst, text).toBeGreaterThanOrEqual(4.5);
    }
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
    expect(read(BRAND_PAGE_VIEW)).not.toContain("backgroundImage");
    expect(read(BRAND_PAGE_VIEW).match(/bg-gradient-/g)).toHaveLength(1);
  });
});
