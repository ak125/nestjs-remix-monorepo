import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";
import ts from "typescript";
import { describe, expect, it } from "vitest";

/**
 * Mandat IC-10 : les textes affichés du tunnel de commande portent leurs accents.
 * Contrôle les littéraux et le texte JSX ; ni le code, ni les commentaires, ni les
 * journaux techniques. Les valeurs envoyées au serveur gardent leur écriture.
 */
const APP = join(__dirname, "../../app");
const FILES = [
  ...["cart", "checkout"].flatMap((dir) =>
    readdirSync(join(APP, "components", dir)).map(
      (name) => `components/${dir}/${name}`,
    ),
  ),
  "components/navbar/CartSidebarSimple.tsx",
  "routes/cart.tsx",
  "routes/checkout.tsx",
  "routes/checkout-payment-return.tsx",
  "routes/checkout_.resume.tsx",
  "schemas/checkout.schemas.ts",
  "services/cart.server.ts",
  "services/order.server.ts",
  "services/payment.server.ts",
];

/** Valeurs de code, jamais affichées : civilité envoyée, identifiant de repli. */
const CODE_VALUES = new Set(["Societe", "cree"]);

const UNACCENTED = new RegExp(
  "(?<![\\p{L}/_-])(" +
    [
      "securisee?s?|coordonnees|methodes?|prenoms?|telephone|tel|expedi(tion|ee?s?)",
      "estimee?s?|livree?s?|creee?s?|creation|credit|debit|immediat|civilite|societe",
      "numero|donnees|quantites?|generales?|legales?|confidentialite|adresse enregistree",
      "enregistree?s?|completer|verifi(er|ez|ee?s?)|compatibilite|etat|etapes?|deja",
      "precedente?s?|reessaye[rz]|reessai|reussie?s?|echoue?e?s?|echec|probleme|preparation",
      "envoyee?s?|confirmee?s?|annulee?s?|payee?s?|traitee?s?|refusee?s?|conservee?s?",
      "connectee?s?|determinee?s?|expiree?s?|supprimee?s?|remboursee?s?|usagee?s?|pieces?",
      "references?|vehicules?|superieure?s?|reduire|etre|ete|prevue?s?|delais?|region",
      "ajoutee?s? au|oublie|applique|stock limite|mise a|a (completer|l'|la)|retour a|des que",
    ].join("|") +
    ")(?![\\p{L}/_-])",
  "iu",
);
/** Formes correctes sans accent : « Expédié », « confirme », « paye » au présent… */
const isDisplayed = (node: ts.Node): boolean => {
  for (let parent = node.parent; parent; parent = parent.parent) {
    if (ts.isImportDeclaration(parent)) return false;
    if (
      ts.isJsxAttribute(parent) &&
      /^(className|d|href|to|src|id|name|type|value|htmlFor|autoComplete)$/.test(
        parent.name.getText(),
      )
    )
      return false;
    if (
      ts.isCallExpression(parent) &&
      /^(logger|console)\./.test(parent.expression.getText())
    )
      return false;
    if (ts.isJsxElement(parent) || ts.isBlock(parent)) return true;
  }
  return true;
};

function unaccentedTexts(path: string): string[] {
  const source = ts.createSourceFile(
    path,
    readFileSync(join(APP, path), "utf8"),
    ts.ScriptTarget.Latest,
    true,
    ts.ScriptKind.TSX,
  );
  const found: string[] = [];
  const visit = (node: ts.Node) => {
    if (
      ts.isJsxText(node) ||
      ts.isStringLiteralLike(node) ||
      ts.isTemplateHead(node) ||
      ts.isTemplateMiddleOrTemplateTail(node)
    ) {
      const text = node.text.replace(/&apos;/g, "'").replace(/\s+/g, " ").trim();
      // Une phrase, ou un mot seul à majuscule : le reste est une clé de code.
      const isText = ts.isJsxText(node) || /^\p{Lu}| /u.test(text);
      if (
        isText &&
        !CODE_VALUES.has(text) &&
        UNACCENTED.test(text) &&
        isDisplayed(node)
      )
        found.push(`${path} : ${text}`);
    }
    ts.forEachChild(node, visit);
  };
  visit(source);
  return found;
}

describe("Accents du tunnel de commande", () => {
  it.each(FILES)("%s", (path) => {
    expect(unaccentedTexts(path)).toEqual([]);
  });
});
