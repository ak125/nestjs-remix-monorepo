/**
 * Lecture de la structure d'une section R3, commune à toutes les gammes.
 *
 * Le HTML éditorial suit quelques formes (liste, étapes, tableau à trois
 * colonnes). Ces fonctions les reconnaissent pour les afficher dans les blocs
 * de la maquette. Une forme inconnue rend `null` : l'appelant affiche alors le
 * HTML reçu, sans rien perdre. Aucun texte n'est ajouté ni déduit ici.
 */

import { elidePieceName, knownPlural, lowerPieceName } from "~/lib/seo-utils";
import {
  type GammeConseil,
  orderConseilSections,
  type R3Section,
  SECTION_LABELS,
  slugifyTitle,
  stripHtml,
} from "./section-config";

export interface GuideItem {
  title?: string;
  html: string;
  /** Bon geste, quand la ligne donne un seul couple « erreur → geste ». */
  fix?: string;
}

export interface GuideList {
  before: string;
  items: GuideItem[];
  after: string;
  /** Liste numérotée dans le texte reçu : l'ordre compte. */
  ordered?: boolean;
}

export interface GuideTable extends GuideList {
  kind: "symptoms" | "errors";
}

const TAG = /<(?:[^<>"']|"[^"]*"|'[^']*')*>/g;
const BLOCK_TAG = /<\/?(?:p|div|ul|ol|li|table|details|h[1-6]|br)\b/i;

function mapText(html: string, change: (text: string) => string) {
  let out = "";
  let last = 0;
  for (const tag of html.matchAll(TAG)) {
    out += change(html.slice(last, tag.index)) + tag[0];
    last = tag.index + tag[0].length;
  }
  return out + change(html.slice(last));
}

export const plainText = (html: string) =>
  html
    .replace(TAG, " ")
    .replace(/&nbsp;/g, " ")
    .replace(/\s+/g, " ")
    .trim();

const NUMBER_WORD = "(?:\\d|un|une|deux|trois|quatre|cinq|six|dix|douze)";
/** Couple de serrage chiffré, ou intervalle en distance ou en durée (« 90 km/h » n'en est pas un). */
const GIVEN_VALUE = new RegExp(
  `\\d\\s*(?:da)?N\\s?[·⋅.]?\\s?m(?![a-zà-ÿ])|(?:^|[^a-zà-ÿ])${NUMBER_WORD}\\s*(?:000\\s*)?\\+?\\s*(?:km(?!\\s?/)|kilomètres?|mois|ans?)(?![a-zà-ÿ])`,
  "i",
);

/** La page donne-t-elle une valeur de couple ou d'intervalle ? */
export const givesValue = (html: string) => GIVEN_VALUE.test(plainText(html));

function isBalanced(html: string) {
  const open: string[] = [];
  for (const [tag] of html.matchAll(TAG)) {
    const name = /^<\/?\s*([a-z0-9]+)/i.exec(tag)?.[1].toLowerCase();
    if (!name || name === "br" || name === "img" || tag.endsWith("/>"))
      continue;
    if (!tag.startsWith("</")) open.push(name);
    else if (open.pop() !== name) return false;
  }
  return open.length === 0;
}

/** Texte placé avant des points de suspension finaux, s'il finit par un mot ; sinon null. */
function beforeEllipsis(text: string) {
  const end = text.trimEnd();
  if (!end.endsWith("...")) return null;
  const kept = end.slice(0, -3).trimEnd();
  return /^\S{2}$/.test(kept.slice(-2)) ? kept : null;
}

/** Ligne numérotée d'un import dont la fin manque (« 1. Titre … Le... »). */
const isCutExtract = (line: string) =>
  /^\s*<b>\d+\.<\/b>/.test(line) && beforeEllipsis(line) !== null;

/** Retire un titre Markdown final coupé (« ## Titre … suite sur... »). */
function dropCutHeading(text: string) {
  const stem = beforeEllipsis(text)?.slice(0, -2);
  if (!stem) return text;
  const last = stem.lastIndexOf("#");
  if (last < 0 || stem[last + 1] !== " ") return text;
  let start = last;
  while (stem[start - 1] === "#") start--;
  const opens = start === 0 || !stem[start - 1].trim();
  return opens && last - start < 4 ? text.slice(0, start) : text;
}

/** Retire les sauts de ligne finaux et les espaces qui les suivent. */
function dropFinalBreaks(html: string) {
  const parts = html.split(/(<br\s*\/?>)/i);
  while (parts.length > 1 && !parts[parts.length - 1].trim()) parts.length -= 2;
  return parts.join("");
}

/** Retire le deux-points final d'un titre et les espaces qui le précèdent. */
function dropFinalColon(title: string) {
  let text = title.trim();
  if (!text.endsWith(":")) return text;
  text = text.slice(0, -1).trimEnd();
  while (text.endsWith("&nbsp;")) text = text.slice(0, -6).trimEnd();
  return text;
}

/**
 * Retire les restes d'import : extraits coupés (« ## Titre … suite sur... »),
 * marques Markdown visibles, émojis, élisions sans apostrophe (« l habitacle »).
 * Les attributs et les liens ne changent pas.
 */
export function cleanImport(html: string) {
  if (!html) return html;
  const kept = html
    .split(/(<br\s*\/?>)/i)
    .filter((line) => !isCutExtract(line))
    .join("");
  const text = mapText(kept, (part) =>
    dropCutHeading(part)
      .replace(/(^|\s)(?:- )?#{1,4} +(?=[A-ZÀ-Ö0-9])/g, "$1")
      .replace(/\*\*/g, "")
      .replace(/(?![©®™])\p{Extended_Pictographic}\u{fe0f}?\s*/gu, "")
      .replace(
        /(^|[\s(«])([ldnsjm]|qu) (?!(?:et|ou)\b)(?=[aeiouyhàâéèêëîïôûù])/g,
        "$1$2’",
      )
      .replace(
        /(^\s*|[.:—] )([LDNSJ]) (?!(?:et|ou)\b)(?=[aeiouyhàâéèêëîïôûù])/g,
        "$1$2’",
      ),
  );
  return dropFinalBreaks(text.replace(/^(?:\s*<br\s*\/?>)+/i, ""));
}

function toItem(html: string): GuideItem {
  const source = html.trim();
  const lead =
    /^<(strong|b)>([^<]+)<\/\1>((?:\s|&nbsp;)*[:—–-])?([\s\S]*)$/i.exec(source);
  const named =
    lead && (lead[3] || lead[2].trimEnd().endsWith(":") || !lead[4].trim());
  const title = named ? dropFinalColon(lead[2]) : undefined;
  const body = (named ? lead[4] : source).trim();
  const label =
    title === undefined
      ? /^([^<>:.!?→()]{3,48}?)\s*:\s+(?=\S)([\s\S]+)$/.exec(body)
      : null;
  if (label) return { title: label[1], ...readFix(label[2]) };
  return { title, ...readFix(body) };
}

function readFix(body: string): GuideItem {
  const parts = body.split("→");
  if (parts.length === 2 && parts.every((part) => plainText(part))) {
    const [why, fix] = parts.map((part) => part.trim());
    if (isBalanced(why) && isBalanced(fix)) return { html: why, fix };
  }
  return { html: body };
}

/** Une seule liste (HTML, tirets ou numéros séparés par <br>) et son contexte. */
export function parseList(html: string): GuideList | null {
  const source = html
    .replace(/^\s*<div[^>]*>([\s\S]*)<\/div>\s*$/i, (all, inner: string) =>
      /<\/?div\b/i.test(inner) ? all : inner,
    )
    .trim();
  if (/<(?:table|details)\b/i.test(source)) return null;

  let before: string;
  let after: string;
  let lines: string[];
  let ordered: boolean;
  if (/<[uo]l\b/i.test(source)) {
    const list = /^([\s\S]*?)<([uo]l)\b[^>]*>([\s\S]*?)<\/\2>([\s\S]*)$/i.exec(
      source,
    );
    if (!list || /<\/?[uo]l\b/i.test(list[1] + list[3] + list[4])) return null;
    const li = /<li\b[^>]*>([\s\S]*?)<\/li>/gi;
    if (list[3].replace(li, "").trim()) return null;
    ordered = list[2].toLowerCase() === "ol";
    before = list[1];
    after = list[4];
    lines = [...list[3].matchAll(li)].map((m) =>
      m[1].trim().replace(/^<p\b[^>]*>([\s\S]*)<\/p>$/i, "$1"),
    );
  } else {
    const marker = /^(?:[-•–]\s+|<b>\d+\.<\/b>\s*)/;
    const all = source
      .replace(/(?=<p\b)/gi, "<br>")
      .split(/<br\s*\/?>/i)
      .map((line) => line.trim())
      .filter(Boolean);
    const first = all.findIndex((line) => marker.test(line));
    if (first < 0) return null;
    const last =
      all.length -
      1 -
      [...all].reverse().findIndex((line) => marker.test(line));
    const run = all.slice(first, last + 1);
    if (!run.every((line) => marker.test(line))) return null;
    before = all.slice(0, first).join("<br>");
    after = all.slice(last + 1).join("<br>");
    ordered = run.every((line) => line.startsWith("<b>"));
    lines = run.map((line) => line.replace(marker, ""));
  }
  const items = lines.filter((line) => plainText(line));
  if (
    !items.length ||
    !items.every((item) => !BLOCK_TAG.test(item) && isBalanced(item)) ||
    !isBalanced(before) ||
    !isBalanced(after)
  )
    return null;
  return {
    before: before.trim(),
    items: items.map(toItem),
    after: after.trim(),
    ordered,
  };
}

const unescapeText = (text: string) =>
  text
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&quot;/g, '"')
    .replace(/&amp;/g, "&");

export interface GuideMountings {
  before: string;
  mountings: { name: string; hint?: string; html: string }[];
  warning: string;
  checklist: string;
}

/** Montages séparés par la fiche (balisage du présentateur R3) ; null si elle ne les sépare pas. */
export function parseMountings(html: string): GuideMountings | null {
  const mountings = [
    ...html.matchAll(
      /<section data-mounting(?:="")?(?: data-hint="([^"]*)")?><h3>([\s\S]*?)<\/h3>([\s\S]*?)<\/section>/g,
    ),
  ].map(([, hint, name, steps]) => ({
    name: unescapeText(name),
    hint: hint && unescapeText(hint),
    html: steps,
  }));
  if (!mountings.length) return null;
  return {
    before: html.slice(0, html.indexOf("<section data-mounting")),
    mountings,
    warning: /<aside>([\s\S]*?)<\/aside>/.exec(html)?.[1] ?? "",
    checklist:
      /<section data-checklist(?:="")?>([\s\S]*?)<\/section>/.exec(html)?.[1] ??
      "",
  };
}

/** Un seul tableau symptôme/cause/contrôle ou erreur/risque/correctif. */
export function parseTable(html: string): GuideTable | null {
  const table = /^([\s\S]*?)<table\b[^>]*>([\s\S]*?)<\/table>([\s\S]*)$/i.exec(
    html,
  );
  if (
    !table ||
    /<table\b|(?:col|row)span/i.test(table[1] + table[2] + table[3])
  )
    return null;
  const cells = (row: string, tag: "th" | "td") =>
    [
      ...row.matchAll(
        new RegExp("<" + tag + "\\b[^>]*>([\\s\\S]*?)<\\/" + tag + ">", "gi"),
      ),
    ].map((m) => m[1].trim());
  const head = cells(table[2], "th").map((h) => plainText(h).toLowerCase());
  if (head.length !== 3) return null;
  const kind = /^sympt/.test(head[0])
    ? "symptoms"
    : /^erreur/.test(head[0]) && /^correctif/.test(head[2])
      ? "errors"
      : null;
  if (!kind) return null;
  const rows = [...table[2].matchAll(/<tr\b[^>]*>([\s\S]*?)<\/tr>/gi)]
    .map((m) => cells(m[1], "td"))
    .filter((row) => row.length);
  if (
    !rows.length ||
    !rows.every((row) => row.length === 3 && plainText(row[0])) ||
    !rows.flat().every((cell) => isBalanced(cell)) ||
    !isBalanced(table[1]) ||
    !isBalanced(table[3])
  )
    return null;

  return {
    kind,
    before: table[1].trim(),
    items: rows.map(([name, detail, action]) => ({
      title: plainText(name),
      html: detail,
      fix: plainText(action) ? action : undefined,
    })),
    after: table[3].trim(),
  };
}

/** Les deux temps de l'intervention ont le même surtitre : leur nom les distingue. */
const STEP_TITLES: Record<string, string> = {
  S4_DEPOSE: "Démontage",
  S4_REPOSE: "Remontage",
};

/** Formule sans accord, par début de titre de modèle ; un autre début se suffit. */
const PLAIN_TITLES: Record<string, string> = {
  "Quand changer": "Quand prévoir le remplacement\u{a0}?",
  "Diagnostic rapide": "Reconnaître les symptômes",
  "Comment choisir": "Comment choisir la bonne pièce\u{a0}?",
  "Erreurs à éviter avec": "Les erreurs à éviter",
  "Vérifications après remplacement": "Les vérifications après le remplacement",
  "Quand confier le remplacement":
    "Quand faire appel à un professionnel\u{a0}?",
  "Pièces à contrôler et à remplacer avec":
    "Quelles autres pièces vérifier\u{a0}?",
  "Questions fréquentes sur": "Questions fréquentes",
};

/** La page emploie-t-elle ce nom au féminin, et jamais au masculin ? */
function isFeminine(name: string, text: string) {
  const says = (article: string) => text.includes(` ${article} ${name}`);
  return (says("une") || says("la")) && !says("un") && !says("le");
}

/**
 * Titre affiché. Les titres viennent d'un modèle qui accorde mal le nom de la
 * pièce (« les démarreur », « du amortisseur ») : seul un titre fautif change.
 * L'accord vient du dictionnaire des pluriels, de la règle d'élision ou du texte
 * de la page (en minuscules) ; s'il n'est pas connu, le nom passe en tête, sans accord.
 */
function readingTitle(title: string, pageText: string) {
  const text = title
    .replace(/(^|\s)(?:dune|du ne|d['’]un une)(?=\s)/gi, "$1d'une")
    .replace(/\s+/g, " ")
    .trim();
  const parts =
    /^(.+?) (les|vos|des|du)(?: (.+?))??( à un professionnel| ?[:—?].*)?$/i.exec(
      text,
    );
  if (!parts) return text;
  const [, start, article, name = "", end = ""] = parts;

  if (article.toLowerCase() === "du") {
    const elided = elidePieceName("le", name);
    if (elided.startsWith("l'")) return `${start} de ${elided}${end}`;
    return isFeminine(name.toLowerCase(), pageText)
      ? `${start} de la ${name}${end}`
      : text;
  }

  // Premier mot au pluriel ou invariable (« plaquettes », « bras »), ou sigle.
  if (/^\S*[sxz](?:\s|$)/i.test(name)) return text;
  if (name && lowerPieceName(name) === name.toUpperCase()) return text;
  const plural = knownPlural(name);
  if (plural) return `${start} ${article} ${plural}${end}`;

  const plain = PLAIN_TITLES[start] ?? start;
  if (!name) return plain;
  const piece = lowerPieceName(name);
  return `${piece[0].toUpperCase()}${piece.slice(1)}\u{a0}: ${plain[0].toLowerCase()}${plain.slice(1)}`;
}

/**
 * Espace insécable avant « ; », « : », « ? » et « ! », pour qu'aucun ne commence une ligne.
 * Les balises et leurs attributs ne sont pas touchés.
 */
export function keepPunctuation(html: string) {
  return html.replace(
    /(<[^>]*>)|\s+([;:?!])(?=[\s<]|$)/g,
    (_, tag?: string, mark?: string) => tag ?? `\u{a0}${mark}`,
  );
}

/**
 * Sections à afficher, dans l'ordre de la page. Une procédure de démontage ou
 * de remontage dont une étape importée est coupée n'est pas une procédure :
 * elle n'est pas affichée. Une section vide non plus, ni « Pièces à contrôler »
 * sans aucune pièce. Affichage seulement : le
 * JSON-LD est construit depuis les données de l'API.
 */
export function prepareSections<T extends R3Section>(sections: readonly T[]) {
  const pageText =
    ` ${sections.map((s) => plainText(`${s.title} ${s.html}`)).join(" ")}`
      .replace(/’|&#0?39;|&apos;/g, "'")
      .toLowerCase();
  return orderConseilSections(sections)
    .filter(
      ({ sectionType, html }) =>
        !sectionType?.startsWith("S4_") ||
        !html.split(/<br\s*\/?>/i).some(isCutExtract),
    )
    .map((section) => {
      const title =
        readingTitle(section.title ?? "", pageText) ||
        // Une section reçue sans titre prend le nom de son geste, sinon le surtitre de son type.
        STEP_TITLES[section.sectionType ?? ""] ||
        SECTION_LABELS[section.sectionType ?? ""] ||
        "";
      return {
        ...section,
        title,
        // L'ancre reçue vient du titre reçu : un titre corrigé a la sienne.
        anchor: title === section.title?.trim() ? section.anchor : "",
        // Les questions et réponses sont aussi dans le JSON-LD : mots inchangés.
        html: keepPunctuation(
          section.sectionType === "S8"
            ? section.html
            : cleanImport(section.html),
        ),
      };
    })
    .filter(
      ({ sectionType, html }) =>
        plainText(html) && (sectionType !== "S7" || hasPartContent(html)),
    )
    .map((section, index) => ({
      ...section,
      title: keepPunctuation(section.title),
      anchor: section.anchor || slugifyTitle(section.title),
      number: index + 1,
    }));
}

/** A part of the list. No `href` when no gamme page can be served for it. */
interface PartItem {
  name: string;
  href?: string;
}

/**
 * A link, or a part name the backend left without link
 * (`<span data-gamme-link="unresolved">`), in document order. The label may
 * carry inline markup (`<strong>`, `<b>`).
 */
const PART_RE =
  /<a\s[^>]*?href="([^"]+)"[^>]*>([\s\S]*?)<\/a>|<span data-gamme-link="unresolved">([\s\S]*?)<\/span>/gi;

/**
 * A gamme page is only served at `/pieces/{alias}-{id}.html` (vehicle pages
 * add segments). A `/pieces/…` target written without identifier answers 410:
 * it is never rendered as a link.
 */
function isServableHref(href: string): boolean {
  if (!href.startsWith("/pieces/")) return /^\/(?![/\\])/.test(href);
  const target = href.slice("/pieces/".length);
  if (/^[a-z0-9-]+-\d+\.html$/.test(target)) return true;
  return target.includes("/") && target.endsWith(".html");
}

/**
 * Remove inline markup from a label. Repeated until nothing is left to remove,
 * so that no tag can be rebuilt from the fragments around a removed one. The
 * label is rendered as text either way, never as HTML.
 */
function stripTags(html: string): string {
  let text = html;
  let previous: string;
  do {
    previous = text;
    text = text.replace(/<[^>]+>/g, "");
  } while (text !== previous);
  return text;
}

/** Extract the parts of the S7 HTML content, once each. */
function parseParts(html: string): PartItem[] {
  const parts = new Map<string, PartItem>();
  for (const match of html.matchAll(PART_RE)) {
    const href = match[1];
    // Clean name: remove inline markup and #LinkGamme_XXX# markers
    const name = stripTags(match[2] ?? match[3])
      .replace(/#LinkGamme_\d+#/g, "")
      .trim();
    if (!name) continue;
    const part: PartItem =
      href && isServableHref(href) ? { name, href } : { name };
    const key = part.href ?? `name:${name.toLowerCase()}`;
    if (!parts.has(key)) parts.set(key, part);
  }
  return [...parts.values()];
}

/** Une ligne de « Pièces à contrôler » : le nom de la pièce et ce que la fiche en dit. */
export interface PartLine extends PartItem {
  /** Précision donnée par le sous-titre (« inspection au démontage »). */
  hint?: string;
  html?: string;
}

export interface PartGroups {
  /** Consigne de sécurité écrite pour cette pièce, à montrer avant la liste. */
  warning?: string;
  groups: { before: string; parts: PartLine[] }[];
  after: string;
}

/** Une ligne de pièce commence par son nom, en gras ou en lien. */
const NAME_START =
  /^<(?:strong|b|a|span data-gamme-link="unresolved")(?=[\s>])/i;

/** Sépare le nom de la pièce (premier élément, balises comprises) de la suite. */
function splitName(line: string): [name: string, rest: string] | null {
  if (!NAME_START.test(line)) return null;
  let depth = 0;
  for (const tag of line.matchAll(/<(\/?)(?:strong|b|a|span)\b[^>]*>/gi)) {
    depth += tag[1] ? -1 : 1;
    if (!depth) {
      const end = tag.index + tag[0].length;
      return [line.slice(0, end), line.slice(end)];
    }
  }
  return null;
}

/** Réponse de modèle, la même sur toutes les pièces : elle ne dit rien de celle-ci. */
const TEMPLATE_ANSWER = /^cela dépend de la gravité du dysfonctionnement/i;

/**
 * Réponse à « Peut-on rouler avec … défaillant ? » dans un bloc de questions de
 * modèle, quand elle a été réécrite pour cette pièce. Le reste du bloc est
 * générique et n'est pas montré.
 */
function drivingWarning(html: string): string | undefined {
  if (!/\bitemtype=(["'])[^"']*\/FAQPage\1/i.test(html)) return undefined;
  for (const [, question, answer] of html.matchAll(
    /<h3\b[^>]*>([\s\S]*?)<\/h3>\s*<div\b[^>]*>\s*<p\b[^>]*>([\s\S]*?)<\/p>/gi,
  )) {
    if (
      !/^peut-on rouler avec .+ défaillante?s?\s*\?$/i.test(plainName(question))
    )
      continue;
    const text = plainText(answer).trim();
    // L'article du modèle ne s'accorde pas avec la pièce : question sans son nom.
    return text && !TEMPLATE_ANSWER.test(text) && isBalanced(answer)
      ? `<p><strong>Peut-on rouler en cas de défaillance ?</strong> ${dropDeadLinks(answer.trim())}</p>`
      : undefined;
  }
  return undefined;
}

/** Retire les blocs de questions génériques rangés par erreur avec les pièces. */
function dropFaqBlocks(html: string) {
  let text = html;
  for (;;) {
    const start = text.search(/<div\b[^>]*schema\.org\/FAQPage/i);
    if (start < 0) return text;
    let depth = 0;
    let end = -1;
    for (const tag of text.slice(start).matchAll(/<(\/?)div\b[^>]*>/gi)) {
      depth += tag[1] ? -1 : 1;
      if (!depth) {
        end = start + tag.index + tag[0].length;
        break;
      }
    }
    if (end < 0) return text;
    text = text.slice(0, start) + text.slice(end);
  }
}

/** Un lien vers une page non servie garde son texte, sans lien. */
const dropDeadLinks = (html: string) =>
  html.replace(
    /<a\s[^>]*?href="([^"]+)"[^>]*>([\s\S]*?)<\/a>/gi,
    (link, href: string, label: string) =>
      isServableHref(href) ? link : label,
  );

function toPartLine(line: string): PartLine {
  const named = splitName(line.trim());
  if (!named) return { name: "", html: dropDeadLinks(line.trim()) };
  const linked = parseParts(named[0]);
  const html = named[1].replace(/^(?:\s|&nbsp;|\u{a0})*[:—–-]?\s*/u, "").trim();
  return {
    name: dropFinalColon(unescapeText(plainName(named[0]))),
    ...(linked.length === 1 && linked[0].href && { href: linked[0].href }),
    ...(/[\p{L}\d]/u.test(plainText(html)) && { html: dropDeadLinks(html) }),
  };
}

const plainName = (html: string) =>
  stripTags(html)
    .replace(/#LinkGamme_\d+#/g, "")
    .replace(/&nbsp;/g, " ")
    .replace(/\s+/g, " ")
    .trim();

/** Une pièce par sous-titre ; un sous-titre qui pose une question n'en est pas une. */
function partsByHeading(html: string): PartGroups {
  // Une note en italique, seule dans le dernier paragraphe, vaut pour l'ensemble.
  const note =
    /<p\b[^>]*>\s*<em>(?:(?!<\/?p\b)[\s\S])*<\/em>\s*<\/p>\s*$/i.exec(html);
  const body = note ? html.slice(0, note.index) : html;
  const start = body.search(/<h3\b/i);
  const before = body.slice(0, start);
  const blocks = body.slice(start).split(/(?=<h3\b)/i);
  const parts = blocks.flatMap((block) => {
    const [, title, text] =
      /^<h3\b[^>]*>([\s\S]*?)<\/h3>([\s\S]*)$/i.exec(block) ?? [];
    if (!title || title.includes("?")) return [];
    const [name, ...hint] = unescapeText(plainName(title)).split(/\s+[—–]\s+/);
    const href = parseParts(title)[0]?.href;
    return [
      {
        name,
        ...(href && { href }),
        ...(hint.length && { hint: hint.join(", ") }),
        ...(plainText(text) && { html: dropDeadLinks(text.trim()) }),
      },
    ];
  });
  return {
    groups: parts.length ? [{ before, parts }] : [],
    after: note?.[0] ?? "",
  };
}

function partsByList(html: string): PartGroups {
  const groups: PartGroups["groups"] = [];
  let last = 0;
  for (const list of html.matchAll(/<([uo]l)\b[^>]*>([\s\S]*?)<\/\1>/gi)) {
    const parts = [...list[2].matchAll(/<li\b[^>]*>([\s\S]*?)<\/li>/gi)]
      .filter((item) => plainText(item[1]))
      .map((item) => toPartLine(item[1]));
    groups.push({ before: html.slice(last, list.index), parts });
    last = list.index + list[0].length;
  }
  return { groups, after: html.slice(last) };
}

function partsByDash(html: string): PartGroups {
  const lines = html
    .replace(/(?=<p\b)/gi, "<br>")
    .split(/<br\s*\/?>/i)
    .map((line) => line.trim())
    .filter(Boolean);
  const isPart = (line: string) => /^[-•–]\s+/.test(line);
  const first = lines.findIndex(isPart);
  if (first < 0) return { groups: [], after: "" };
  const end = lines.findIndex((line, i) => i > first && !isPart(line));
  const stop = end < 0 ? lines.length : end;
  return {
    groups: [
      {
        before: lines.slice(0, first).join("<br>"),
        parts: lines
          .slice(first, stop)
          .map((line) => toPartLine(line.replace(/^[-•–]\s+/, ""))),
      },
    ],
    after: lines.slice(stop).join("<br>"),
  };
}

function hasPartContent(html: string) {
  const { warning, groups } = parsePartGroups(html);
  return Boolean(warning || groups.length);
}

/**
 * Pièces à contrôler, avec l'explication de chacune et le texte qui les entoure.
 * Une forme inconnue ne donne que les noms des pièces liées.
 */
export function parsePartGroups(html: string): PartGroups {
  const warning = drivingWarning(html);
  const source = dropFaqBlocks(html)
    .replace(/<hr\b[^>]*>/gi, "")
    // Lien posé deux fois sur le même nom.
    .replace(/<a\b[^>]*>\s*(<a\b[^>]*>[\s\S]*?<\/a>)\s*<\/a>/gi, "$1")
    .trim();
  const read = /<table\b/i.test(source)
    ? null
    : /<h3\b/i.test(source)
      ? partsByHeading(source)
      : /<[uo]l\b/i.test(source)
        ? partsByList(source)
        : partsByDash(source);
  const texts = read && [
    read.after,
    ...read.groups.flatMap(({ before, parts }) => [
      before,
      ...parts.map((part) => part.html ?? ""),
    ]),
  ];
  if (
    read?.groups.some(({ parts }) => parts.some((part) => part.name)) &&
    texts?.every(isBalanced)
  )
    return {
      ...(warning && { warning }),
      groups: read.groups.map(({ before, parts }) => ({
        before: dropDeadLinks(before.trim()),
        parts: uniqueParts(parts),
      })),
      after: dropDeadLinks(read.after.trim()),
    };
  const parts = parseParts(source);
  return {
    ...(warning && { warning }),
    groups: parts.length ? [{ before: "", parts }] : [],
    after: "",
  };
}

/** Une pièce citée deux fois sans autre explication n'apparaît qu'une fois. */
function uniqueParts(parts: PartLine[]) {
  const seen = new Set<string>();
  return parts.filter((part) => {
    const key = part.href ?? part.name.toLowerCase();
    if (!part.html && !part.hint && seen.has(key)) return false;
    seen.add(key);
    return true;
  });
}

const LISTED =
  "(?:erreurs|pièges|vérifications|contrôles|points de contrôle|causes)";
/**
 * Phrase qui annonce une liste que le résumé ne montre pas : « ces vérifications »,
 * « plusieurs pièges », « les contrôles suivants », « (5 identifiées) », sous-titre
 * « Erreurs fréquentes… » sans la suite ; et la formule fixe des sections « En atelier ».
 */
const POINTS_ELSEWHERE = new RegExp(
  `(?:^|[^a-zà-ÿ])(?:ces|plusieurs|quelques|certaines|certains|voici les|une série de)\\s+${LISTED}(?![a-zà-ÿ])|${LISTED}\\s+suivante?s|\\(\\d+ identifiée?s\\)|^erreurs [^:]*$|^un garagiste qualifié dispose de`,
  "i",
);

/** Couple de serrage chiffré : « 20 à 30 N·m », « 12 N.m », « 280 Nm », « 9 newtons-mètres ». */
const TORQUE =
  /\d\s*(?:n[\s·⋅•.-]*m|newtons?[\s·⋅•.-]*m[èe]tres?)(?![a-zà-ÿ])/i;

/**
 * Première phrase d'au moins minLen caractères. Un paragraphe qui commence par
 * annoncer une liste ou par donner un couple de serrage n'en donne aucune : ses
 * phrases suivantes en dépendent.
 */
function firstSentence(text: string, minLen = 30): string | null {
  // Split into sentences: up to terminators followed by a space or end-of-string
  // (« 8 à 12 N.m » stays whole). Lookbehind-free on purpose — a lookbehind assertion (splitting
  // on whitespace preceded by a terminator) throws "invalid group specifier name"
  // on WebKit before Safari 16.4 (iOS < 16.4), crashing the component at render.
  // Each candidate is trimmed below, so any leading whitespace kept here is
  // irrelevant. Guarded by section-config-summary-sentence.test.ts.
  const sentences = (text.match(/[\s\S]+?(?:[.!?]+(?=\s|$)|$)/g) ?? [text])
    .map((s) => s.trim())
    .filter((s) => s.length >= minLen);
  if (sentences.length)
    return POINTS_ELSEWHERE.test(sentences[0]) || TORQUE.test(sentences[0])
      ? null
      : sentences[0];
  // Fallback: return full text if long enough
  return text.length >= minLen && !TORQUE.test(text)
    ? text.slice(0, 120) + "…"
    : null;
}

/** Un tiret entouré d'espaces ou une flèche : la suite est une explication à part. */
const ASIDE = /\s+[-–—]\s+|\s*→\s*/;
/** Suite qui limite ou inverse ce qui la précède : la phrase ne se coupe pas. */
const LIMITS =
  /^(?:sauf|sinon|uniquement|seulement|à condition|ou)(?![a-zà-ÿ])/i;
/** Mot d'alerte seul, sans la consigne qu'il annonce. */
const ALERT_ONLY =
  /^(?:attention|avertissement|important|remarque)(?![a-zà-ÿ])/i;

/**
 * Phrase sans tiret ni flèche. Ce qui précède est gardé s'il se lit seul ;
 * une incise, une parenthèse ou une restriction ne se coupe pas.
 */
function beforeAside(sentence: string, minLen = 15): string | null {
  const parts = sentence.split(ASIDE);
  if (parts.length === 1) return sentence;
  const head = parts[0].trim();
  const inserted = sentence.split("→")[0].split(/\s+[-–—]\s+/).length > 2;
  return !inserted &&
    head.length >= minLen &&
    !LIMITS.test(parts[1]) &&
    !ALERT_ONLY.test(head) &&
    head.split("(").length === head.split(")").length
    ? head
    : null;
}

/** Annonce que le libellé du point donne déjà : « voici les erreurs fréquentes : ». */
const PLAIN_LEAD = new RegExp(
  `^(?:pour choisir|après (?:le|la|les|l['’]))|${LISTED}|symptômes|signes|critères|caractéristiques|procédure`,
  "i",
);
/** Condition : sans elle, la phrase qui suit change de sens. */
const CONDITION =
  /(?:^|[^a-zà-ÿ])(?:si|s['’]il|sauf|tant que|à froid|à chaud|moteur (?:tournant|arrêté|chaud|froid|coupé|éteint)|contact (?:mis|coupé))(?![a-zà-ÿ])/i;
/** Au-delà, la phrase et ce qui l'introduit ne tiennent pas dans le résumé. */
const MAX_INTRODUCED = 200;
/** Titre propre à la ligne : « Véhicule : l'étrier doit être prévu pour… ». */
const OWN_TITLE = /^[^.!?:;]{2,60}\s?:\s/;
/** Annonce négative : sans elle, la ligne dirait le contraire. */
const NEGATIVE_LEAD =
  /(?:^|[^a-zà-ÿ])(?:ne|n['’][a-zà-ÿ]+|pas|jamais|évite[rz]|interdit[es]*|erreurs?)(?![a-zà-ÿ])/i;

interface SummaryLine {
  text: string;
  /** Condition ou consigne qui introduit la ligne. */
  lead?: string;
  /** Rang de la liste introduite : sa première ligne manquante écarte les autres. */
  list?: number;
}

/** Lignes d'une section, chacune avec la condition ou la consigne dont elle dépend. */
function summaryLines(html: string): SummaryLine[] {
  const lines: SummaryLine[] = [];
  let lead = "";
  let follows = false;
  let list = 0;
  const chunks = html
    .replace(/<h\d[^>]*>([\s\S]*?)<\/h\d>/gi, "<br>\u{e000}$1<br>")
    .replace(/<li\b[^>]*>/gi, "<br>- ")
    .split(/<br\s*\/?>|<\/?(?:p|li|ul|ol|div|section|t[drh]|table)\b[^>]*>/i);
  for (const chunk of chunks) {
    const raw = stripHtml(chunk);
    const heading = raw.startsWith("\u{e000}");
    const text = raw.replace(/^\u{e000}?\s*(?:[-–—•]\s*)*/u, "").trim();
    if (!text) continue;
    if (heading || text.endsWith(":")) {
      const last = (text.match(/[^.!?]+[.!?]*(?:\s|$)/g) ?? [text])
        .slice(-1)[0]
        .trim();
      const depends =
        CONDITION.test(last) || (!heading && !PLAIN_LEAD.test(text));
      lead = depends ? text.replace(/^\d+\.\s*/, "") : "";
      follows = true;
      list += 1;
      continue;
    }
    const listed = /^(?:[-–—•]|\d+\.)\s*/.test(raw);
    if (!listed && !follows) lead = "";
    follows = false;
    lines.push(lead ? { text, lead, list } : { text });
  }
  return lines;
}

/** Phrase à montrer pour cette ligne ; null si elle ne tient pas entière. */
function summarySentence({ text, lead }: SummaryLine): string | null {
  const first = firstSentence(text);
  const sentence = first && beforeAside(first);
  if (!sentence || !lead) return sentence;
  const whole = `${lead.replace(/\s*:?$/, "\u{a0}:")} ${sentence}`;
  if (
    whole.length > MAX_INTRODUCED ||
    sentence.endsWith("…") ||
    beforeAside(lead) !== lead
  )
    return null;
  // La ligne a déjà son titre : une simple annonce n'est pas collée devant.
  return OWN_TITLE.test(sentence) &&
    !CONDITION.test(lead) &&
    !NEGATIVE_LEAD.test(lead)
    ? sentence
    : whole;
}

interface SummaryPoint {
  label: string;
  text: string;
}

/** Début d'un conseil : la phrase dit quoi faire, elle n'est pas l'erreur. */
const ADVICE_START =
  /^(?:toujours|(?:ne )?jamais|éviter|vérifier|contrôler|respecter|penser à|il faut|attention|[a-zà-ÿ]+ez)(?![a-zà-ÿ])/i;

/** La phrase est-elle une erreur de la liste de la page, et non une phrase générale ou un conseil ? */
function isListedError(html: string, sentence: string) {
  const list = parseTable(html) ?? parseList(html);
  return (
    !ADVICE_START.test(sentence) &&
    !!list?.items.some((item) =>
      item.title
        ? sentence.startsWith(stripHtml(item.title))
        : stripHtml(item.html).startsWith(sentence),
    )
  );
}

/** Extract one key sentence per section type for featured snippet */
export function extractSummaryPoints(
  conseil: GammeConseil[] | null,
): SummaryPoint[] {
  if (!conseil) return [];

  const targetTypes = ["S1", "S2", "S3", "S4_DEPOSE", "S5", "S6", "S_GARAGE"];
  const points: SummaryPoint[] = [];

  for (const type of targetTypes) {
    const section = conseil.find((c) => c.sectionType === type);
    if (!section) continue;

    // Ligne par ligne : ni sous-titre, ni phrase d'annonce, ni lignes collées.
    const refused = new Set<number>();
    let sentence: string | null = null;
    for (const line of summaryLines(section.content)) {
      if (line.list && refused.has(line.list)) continue;
      sentence = summarySentence(line);
      if (sentence) break;
      if (line.list) refused.add(line.list);
    }
    if (sentence) {
      points.push({
        label:
          type === "S5" && isListedError(section.content, sentence)
            ? "Erreur à éviter"
            : SECTION_LABELS[type],
        text: sentence,
      });
    }
  }

  return points.length >= 3 ? points : [];
}
