/**
 * sanitizeEditorialHtml — sanitiseur partagé pour le HTML éditorial `sg_content`.
 *
 * Source unique de vérité pour nettoyer + sécuriser le HTML éditorial issu du
 * WIKI (`sg_content`, admin-éditable) AVANT tout rendu (`dangerouslySetInnerHTML`
 * ou `html-react-parser`). Extrait depuis `components/seo/HtmlContent.tsx` pour
 * que tous les sinks éditoriaux réutilisent la MÊME allowlist DOMPurify — pas de
 * sanitisation dupliquée, pas de sink brut non couvert.
 *
 * **DOMPurify est l'unique autorité de sanitisation** (allowlist stricte de
 * tags/attributs éditoriaux). Il retire à lui seul : scripts, handlers
 * d'événements, iframes, `javascript:`, toute balise hors-allowlist (résidus
 * Word `<o:p>`/`<spancalibri>`…) et tout attribut hors-allowlist — dont `style=`
 * (→ html-react-parser SSR-safe). On NE fait AUCun strip de balise par regex :
 * la sanitisation HTML par regex est incomplète/contournable (CWE-116). Seul un
 * post-traitement cosmétique (normalisation des blancs) s'applique, sur HTML
 * déjà sûr — il ne touche jamais à la sécurité.
 *
 * Le contenu éditorial est du HTML *par conception* (`<h2>`/`<p>`/`<table>`…) :
 * on **sanitise**, on n'**échappe pas** (échapper rendrait les balises littérales).
 * Les accents français sont préservés (DOMPurify ne strip pas le texte).
 */

import DOMPurify from "isomorphic-dompurify";

/** Tags éditoriaux autorisés (structure de contenu, jamais script/style/iframe). */
const ALLOWED_TAGS = [
  "p",
  "br",
  "strong",
  "em",
  "b",
  "i",
  "u",
  "a",
  "ul",
  "ol",
  "li",
  "h2",
  "h3",
  "h4",
  "span",
  "div",
  "table",
  "thead",
  "tbody",
  "tr",
  "th",
  "td",
  "img",
  "blockquote",
  "pre",
  "code",
  "hr",
  "sup",
  "sub",
  "dl",
  "dt",
  "dd",
];

/** Attributs autorisés (liens, classes, data-* de tracking, dimensions image). */
const ALLOWED_ATTR = [
  "href",
  "class",
  "id",
  "data-link-type",
  "data-formula",
  "data-target-gamme",
  "target",
  "rel",
  "src",
  "alt",
  "width",
  "height",
  "title",
  "colspan",
  "rowspan",
  "scope",
];

/** Coupe un nœud après `length` caractères de texte, balisage conservé. */
function truncateText(node: Node, length: number): void {
  let left = length;
  for (const child of Array.from(node.childNodes)) {
    const size = child.textContent?.length ?? 0;
    if (left <= 0) node.removeChild(child);
    else if (size > left) {
      if (child.nodeType === 3)
        child.textContent = (child.textContent ?? "").slice(0, left);
      else truncateText(child, left);
    }
    left -= size;
  }
}

/**
 * Élément de liste « **libellé** — définition. Geste écarté… » : garde le libellé
 * et les phrases entières qui précèdent la première phrase écartée. La suite part
 * avec elle, car elle peut prolonger le geste. Aucun texte n'est réécrit.
 *
 * @returns false si rien ne définit le libellé avant la phrase écartée.
 */
function keepLabelledDefinition(
  item: Element,
  omit: (text: string) => boolean,
): boolean {
  const label = Array.from(item.childNodes).find((n) => n.textContent?.trim());
  if (
    item.tagName !== "LI" ||
    !label ||
    !/^(?:STRONG|B)$/.test(label.nodeName) ||
    item.querySelector("ul, ol")
  )
    return false;
  const text = item.textContent ?? "";
  let start = 0;
  // Ponctuation capturée, sans regard arrière : il fait planter iOS < 16.4.
  const parts = text.split(/([.!?]\s+)(?=\p{Lu})/u);
  for (let i = 0; i < parts.length; i += 2) {
    const sentence = parts[i] + (parts[i + 1] ?? "");
    if (omit(sentence)) break;
    start += sentence.length;
  }
  const kept = text.slice(0, start).trimEnd();
  if (
    start >= text.length ||
    kept.trim().length <= (label.textContent ?? "").trim().length ||
    omit(kept)
  )
    return false;
  truncateText(item, kept.length);
  return true;
}

// Post-traitement cosmétique sur HTML DÉJÀ sûr : normaliser les blancs (résidus
// de copier-coller). N'altère aucune balise — sans impact sur la sécurité.
// L'espace insécable reste : elle tient la ponctuation avec le mot qui précède.
const normalizeSpaces = (html: string) =>
  html.replace(/[^\S\u{a0}]+/gu, " ").trim();

/**
 * Nettoie et sécurise un fragment HTML éditorial.
 *
 * @param html - HTML éditorial brut (ex. `sg_content`).
 * @returns HTML sûr (mêmes balises légitimes préservées, XSS strippé) ou `""`.
 */
export function sanitizeEditorialHtml(
  html: string,
  mode?: "guide-faq",
  omitParagraph?: (text: string) => boolean,
): string {
  if (!html || typeof html !== "string") return "";

  // 🛡️ Unique autorité de sanitisation. L'allowlist retire scripts, handlers,
  // iframes, `javascript:`, les balises hors-allowlist (résidus Word `<o:p>`,
  // `<spancalibri>`…) et les attributs hors-allowlist (dont `style=` → SSR-safe).
  // Pas de strip de balise par regex (sanitisation regex = incomplète, CWE-116).
  const config = {
    ALLOWED_TAGS:
      mode === "guide-faq"
        ? [...ALLOWED_TAGS, "details", "summary"]
        : ALLOWED_TAGS,
    ALLOWED_ATTR,
  };
  if (omitParagraph) {
    // R1 peut écarter une unité éditoriale après purification, sans injecter de HTML.
    const body = DOMPurify.sanitize(html, { ...config, RETURN_DOM: true });
    if (body.nodeType !== 1) return "";
    const root = body as Element;
    for (const node of root.querySelectorAll("p, li, dd")) {
      if (
        omitParagraph(node.textContent ?? "") &&
        !keepLabelledDefinition(node, omitParagraph)
      )
        node.remove();
    }
    for (const list of root.querySelectorAll("ul, ol")) {
      if (!list.children.length) list.remove();
    }
    return normalizeSpaces(root.innerHTML);
  }
  const safe = DOMPurify.sanitize(html, config);

  return normalizeSpaces(safe);
}

// Lecture isolée de la structure de FAQ. Aucun attribut ni fragment de ce
// DOM n'est destiné au rendu HTML. L'allowlist des autres usages reste intacte.
export function readEditorialFaqDom(html: string): Element | null {
  const body = DOMPurify.sanitize(html, {
    ALLOWED_TAGS: [...ALLOWED_TAGS, "details", "summary"],
    ALLOWED_ATTR: [],
    ALLOW_DATA_ATTR: false,
    ALLOW_ARIA_ATTR: false,
    RETURN_DOM: true,
  });
  return body.nodeType === 1 ? (body as Element) : null;
}
