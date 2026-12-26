/**
 * Garde : aucun « \n » écrit en toutes lettres dans un texte JSX.
 *
 * Dans une chaîne JavaScript, `\n` est un retour à la ligne. Dans un texte JSX,
 * c'est un antislash suivi d'un n, que le visiteur lit sur le bouton
 * (« \n Voir les pièces\n »). L'analyse passe par TypeScript : les vraies chaînes
 * et expressions régulières du code ne sont pas concernées.
 */
import { readFileSync, readdirSync } from "node:fs";
import { dirname, join, sep } from "node:path";
import { fileURLToPath } from "node:url";
import ts from "typescript";
import { describe, expect, it } from "vitest";

const APP_DIR = join(dirname(fileURLToPath(import.meta.url)), "../../app");

/** Déjà corrigé dans la PR #2335 : retirer cette exception après sa fusion. */
const FIXED_IN_2335 = "routes/_public+/aide.tsx";

const LITERAL_NEWLINE = /\\n/;

function literalNewlines(name: string, source: string): string[] {
  if (!LITERAL_NEWLINE.test(source)) return [];
  const file = ts.createSourceFile(
    name,
    source,
    ts.ScriptTarget.Latest,
    true,
    ts.ScriptKind.TSX,
  );
  const found: string[] = [];
  const visit = (node: ts.Node) => {
    // Un attribut entre guillemets (title="…") garde lui aussi l'antislash.
    const isText =
      ts.isJsxText(node) ||
      (ts.isStringLiteral(node) && ts.isJsxAttribute(node.parent));
    if (isText) {
      const raw = source.slice(node.pos, node.end);
      const at = raw.search(LITERAL_NEWLINE);
      if (at >= 0) {
        const { line } = file.getLineAndCharacterOfPosition(node.pos + at);
        found.push(`${name}:${line + 1}`);
      }
    }
    ts.forEachChild(node, visit);
  };
  visit(file);
  return found;
}

describe("retours à la ligne littéraux dans le JSX", () => {
  it("les repère dans un texte et un attribut, pas dans une chaîne de code", () => {
    expect(
      literalNewlines("a.tsx", String.raw`const a = <b>\n Payer\n</b>;`),
    ).toEqual(["a.tsx:1"]);
    expect(
      literalNewlines("b.tsx", String.raw`const b = <b title="Un\nDeux" />;`),
    ).toEqual(["b.tsx:1"]);
    expect(
      literalNewlines("c.tsx", String.raw`const c = <b>{x.split("\n")}</b>;`),
    ).toEqual([]);
  });

  it("aucune page ni composant n'en affiche", () => {
    const offenders = readdirSync(APP_DIR, {
      recursive: true,
      encoding: "utf8",
    })
      .filter((name) => /\.[jt]sx$/.test(name))
      .map((name) => name.split(sep).join("/"))
      .filter((name) => name !== FIXED_IN_2335)
      .flatMap((name) =>
        literalNewlines(name, readFileSync(join(APP_DIR, name), "utf8")),
      );
    expect(offenders, "Retirer le « \\n » du texte affiché").toEqual([]);
  });
});
