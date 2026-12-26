/**
 * Un seul seuil de port offert dans les textes servis (mandat LR).
 *
 * La source est la règle de port du backend (shipping-policy.config.ts, mandat
 * LS), servie au site. Ce test échoue si un texte du site ou un modèle du backend
 * annonce un autre montant, si l'annonce oublie d'exclure la Corse, ou si le
 * seuil est recopié en dur ailleurs.
 */
// @vitest-environment node
import { readdirSync, readFileSync } from "node:fs";
import { join, relative, resolve } from "node:path";
import { describe, expect, it } from "vitest";

import { buildFaqFallback } from "~/components/home/constants";

const REPO = resolve(__dirname, "../../..");
const POLICY = "backend/src/modules/cart/config/shipping-policy.config.ts";
const FREE_SHIPPING_THRESHOLD = Number(
  readFileSync(join(REPO, POLICY), "utf8").match(
    /FREE_SHIPPING_THRESHOLD_TTC = (\d+);/,
  )?.[1],
);

/** « Livraison gratuite dès 50€ », « port offerts … supérieures à 100€ »… */
const ANNOUNCED_AMOUNT =
  /(?:livraison|\bport)\s+(?:est\s+)?(?:offert|gratuit)[^.\n<]{0,80}?(\d+(?:[.,]\d+)?)\s*(?:€|EUR)/gi;
/** Ligne « Offerte dès 150 € » du récapitulatif du panier. */
const OFFERED_FROM = /\bofferte?s? dès (\d+)\s*€/gi;
/** Seuil écrit en dur : « FREE_SHIPPING_THRESHOLD = 50 ». */
const HARDCODED_THRESHOLD = /free_?shipping_?threshold\w*\s*=\s*(\d+)/gi;
const SAME_DAY_PROMISE =
  /avant 15 ?h[^.\n]*jour même|jour même[^.\n]*avant 15 ?h/i;

/** Décode les échappements JSX du type d{"è"}s et réunit les lignes. */
function readable(source: string): string {
  return source
    .replace(/\\u([0-9a-f]{4})/gi, (_, hex) =>
      String.fromCharCode(parseInt(hex, 16)),
    )
    .replace(/\{"([^"{}]*)"\}/g, "$1")
    .replace(/\s+/g, " ");
}

function announcedAmounts(source: string): number[] {
  const text = readable(source);
  return [ANNOUNCED_AMOUNT, OFFERED_FROM, HARDCODED_THRESHOLD]
    .flatMap((pattern) => [...text.matchAll(pattern)])
    .map((match) => Number(match[1].replace(",", ".")));
}

function sourceFiles(dir: string): string[] {
  return readdirSync(dir, { withFileTypes: true }).flatMap((entry) => {
    const path = join(dir, entry.name);
    if (entry.isDirectory()) return sourceFiles(path);
    return /\.tsx?$/.test(entry.name) && !/\.(test|spec)\./.test(entry.name)
      ? [path]
      : [];
  });
}

const SOURCES = ["frontend/app", "backend/src"]
  .flatMap((dir) => sourceFiles(join(REPO, dir)))
  .map((path) => ({
    file: relative(REPO, path),
    // Les lignes de commentaire ne sont pas servies.
    source: readFileSync(path, "utf8").replace(/^\s*(?:\/\/|\*).*$/gm, ""),
  }));

describe("port offert : un seul seuil affiché", () => {
  it("reconnaît les anciens textes fautifs", () => {
    expect(announcedAmounts("Livraison gratuite dès 50€ d'achat.")).toEqual([
      50,
    ]);
    expect(
      announcedAmounts(
        "Frais de port offerts en France métropolitaine pour les commandes supérieures à 100€",
      ),
    ).toEqual([100]);
    expect(announcedAmounts("const freeShippingThreshold = 50;")).toEqual([50]);
  });

  it("aucun texte du site ni modèle du backend n'annonce un autre seuil", () => {
    const wrong = SOURCES.flatMap(({ file, source }) =>
      announcedAmounts(source)
        .filter((amount) => amount !== FREE_SHIPPING_THRESHOLD)
        .map((amount) => file + " : " + amount + " €"),
    );
    expect(wrong).toEqual([]);
  });

  it("chaque annonce écrite en toutes lettres exclut la Corse", () => {
    const missing = SOURCES.flatMap(({ file, source }) =>
      source
        .split("\n")
        .filter((line) => readable(line).match(ANNOUNCED_AMOUNT))
        .filter((line) => !line.includes("hors Corse"))
        .map((line) => file + " : " + line.trim()),
    );
    expect(missing).toEqual([]);
  });

  it("aucun texte ne promet l'expédition le jour même avant 15h", () => {
    expect(
      SOURCES.filter(({ source }) => SAME_DAY_PROMISE.test(source)).map(
        ({ file }) => file,
      ),
    ).toEqual([]);
  });

  it("le seuil est écrit une seule fois : dans la règle de port du backend", () => {
    expect(FREE_SHIPPING_THRESHOLD).toBe(150);
    expect(
      SOURCES.filter(({ source }) => {
        HARDCODED_THRESHOLD.lastIndex = 0;
        return HARDCODED_THRESHOLD.test(source);
      }).map(({ file }) => file),
    ).toEqual([POLICY]);
  });

  it("la FAQ de l'accueil, reprise dans le JSON-LD, annonce ce seuil", () => {
    const answer = buildFaqFallback(
      {
        flatFeeTTC: 9.9,
        freeShippingThresholdTTC: FREE_SHIPPING_THRESHOLD,
        freeShippingScope: "en France métropolitaine, hors Corse",
      } as Parameters<typeof buildFaqFallback>[0],
      null,
    ).find(({ q }) => q.includes("livraison"))?.a;
    expect(answer).toContain(
      "Livraison gratuite dès 150€ d'achat en France métropolitaine, hors Corse.",
    );
  });
});
