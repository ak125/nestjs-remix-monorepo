/**
 * Editorial Parser — Extrait les blocs éditoriaux du HTML sg_content
 * et les redistribue dans les sections H2 narratives de la page R1.
 *
 * Le contenu éditorial est un blob HTML avec ses propres H2. Ce parser
 * les classe par section cible pour éviter les doublons de H2.
 *
 * Les H2 originaux sont downgrade en H3 car ils deviennent des sous-sections.
 *
 * 🛡️ Sécurité : `sg_content` est admin-éditable → le blob est sanitisé en
 * ENTRÉE (chokepoint unique) via `sanitizeEditorialHtml`, donc TOUS les
 * fragments produits (rendus ensuite en `dangerouslySetInnerHTML`) sont sûrs.
 * DOMPurify conserve `<h2>` : le split + downgrade H2→H3 restent intacts.
 */

import {
  hasEngineExample,
  hasR1SelectionClaim,
  hasWorkshopSteps,
} from "./r1-copy-gate";
import {
  readEditorialFaqDom,
  sanitizeEditorialHtml,
} from "./sanitize-editorial-html";

export interface EditorialBlocks {
  /** Blocs pour "Bien choisir votre {gamme}" — types, critères, choix */
  chooseSection: string[];
  /** Blocs pour "Qualité, prix et marques" — prix, marques, qualité */
  priceSection: string[];
  /** Anciens blocs mêlant rôle, emplacement et entretien, sans affichage sur R1 */
  locationSection: string[];
  /** Blocs pour "Trouver la bonne référence" — compatibilité, commande */
  referenceSection: string[];
  /** Questions FAQ extraites du contenu éditorial */
  faqSection: string[];
  /** Texte « Erreurs à éviter », sans son titre : le bloc GammeErrors le porte */
  errorsSection: string[];
  /** Blocs non classifiés, sans affichage automatique sur R1 */
  unmatched: string[];
}

/** Patterns de classification H2 → section */
const FAQ_HEADING = /questions?\s+fr[eé]quentes?|\bfaq\b|foire\s+aux/i;
const SECTION_PATTERNS: Array<{
  section: keyof EditorialBlocks;
  keywords: RegExp;
}> = [
  // FAQ — doit être testé en premier
  {
    section: "faqSection",
    keywords: FAQ_HEADING,
  },
  // Rubrique « Rôle » de la fiche WIKI : titre seul, jamais mêlé à l'entretien.
  // Les anciens titres (« Filtre à huile voiture : rôle, types… ») restent plus bas.
  {
    section: "chooseSection",
    keywords: /^\s*r[oô]le\s*$/i,
  },
  // Emplacement, rôle, remplacement — AVANT chooseSection car "rôle" est un signal fort
  {
    section: "locationSection",
    keywords:
      /\br[oô]le\b|emplacement|o[uù]\s+se\s+trouve|remplacer|remplacement|entretien|vidange|symptôme|usure|dur[eé]e\s+de\s+vie/i,
  },
  // Qualité, prix, marques
  {
    section: "priceSection",
    keywords:
      /\bprix\b(?!.*types)|tarif|fourchette|co[uû]t|budget|\bmarques?\s+de\b|[eé]quipement|qualit[eé]|gamme\s+(?:éco|standard|premium)/i,
  },
  // Bien choisir — types (au sens variantes), critères, sélection
  {
    section: "chooseSection",
    keywords:
      /^types?\s+de\s|variante|vissable|cartouche|centrifuge|critère|choix|choisir|bien\s+choisir|diff[eé]rence|diesel.+essence|essence.+diesel/i,
  },
  // Référence, commande, compatibilité
  {
    section: "referenceSection",
    keywords:
      /r[eé]f[eé]rence|compatible|compatibilit[eé]|commander|commande|stock|livraison|exp[eé]di/i,
  },
];

/**
 * Downgrade un H2 en H3 dans un fragment HTML.
 * Préserve les attributs (class, id).
 */
function downgradeH2toH3(html: string): string {
  return html.replace(/<h2(\s|>)/gi, "<h3$1").replace(/<\/h2>/gi, "</h3>");
}

const ERRORS_HEADING = /^\s*erreurs?\s+[aà]\s+[eé]viter\s*$/i;

/** Texte « Erreurs à éviter » entier, sans son titre : le tri par paragraphe
 * des autres rubriques ne s'y applique pas. */
function readErrorBlocks(html: string): string[] {
  return sanitizeEditorialHtml(html)
    .split(/(?=<h2[\s>])/i)
    .flatMap((part) => {
      const heading = part.match(/<h2[^>]*>([\s\S]*?)<\/h2>/i);
      if (!heading || !ERRORS_HEADING.test(heading[1].replace(/<[^>]+>/g, "")))
        return [];
      return sanitizeEditorialHtml(part.replace(heading[0], "")) || [];
    });
}

/**
 * Extrait et classifie les blocs éditoriaux d'un HTML contenant des H2.
 *
 * @param html - Contenu éditorial brut (sg_content)
 * @returns Les blocs classifiés par section, H2 downgrade en H3
 */
export function extractEditorialBlocks(html: string): EditorialBlocks {
  const result: EditorialBlocks = {
    chooseSection: [],
    priceSection: [],
    locationSection: [],
    referenceSection: [],
    faqSection: [],
    errorsSection: [],
    unmatched: [],
  };

  if (!html || !html.trim()) return result;

  // 🛡️ Sanitisation en ENTRÉE : tous les fragments dérivés ci-dessous sont
  // ensuite rendus en HTML brut → on sécurise une seule fois ici. DOMPurify
  // conserve `<h2>`, donc le split + le downgrade H2→H3 fonctionnent à l'identique.
  result.errorsSection = readErrorBlocks(html);
  const safe = sanitizeEditorialHtml(
    html,
    undefined,
    (text) =>
      hasR1SelectionClaim(text) ||
      hasWorkshopSteps(text) ||
      hasEngineExample(text),
  );
  if (!safe.trim()) return result;

  // Pas de H2 dans le contenu → tout dans chooseSection
  if (!/<h2[\s>]/i.test(safe)) {
    result.chooseSection.push(safe);
    return result;
  }

  // Split aux <h2 — garde le délimiteur dans le fragment suivant
  const parts = safe.split(/(?=<h2[\s>])/i);

  for (const part of parts) {
    const trimmed = part.trim();
    if (!trimmed) continue;

    // Extraire le texte du H2 pour classifier
    const h2Match = trimmed.match(/<h2[^>]*>([\s\S]*?)<\/h2>/i);
    if (!h2Match) {
      // Texte avant le premier H2 → locationSection (contexte général rôle/intro)
      // Seulement si suffisamment long, sinon unmatched
      const textLen = trimmed.replace(/<[^>]+>/g, "").trim().length;
      if (textLen > 200) {
        result.locationSection.push(trimmed);
      } else if (textLen > 0) {
        result.unmatched.push(trimmed);
      }
      continue;
    }

    const h2Text = h2Match[1].replace(/<[^>]+>/g, ""); // strip inner tags
    if (ERRORS_HEADING.test(h2Text)) continue; // déjà lu, entier
    // Titre resté seul une fois ses paragraphes écartés : rien à montrer. La FAQ
    // est relue plus bas, dans le texte d'origine.
    const body = trimmed.replace(h2Match[0], "");
    if (
      !FAQ_HEADING.test(h2Text) &&
      !/<img\b/i.test(body) &&
      !body.replace(/<[^>]+>|&nbsp;/g, "").trim()
    )
      continue;
    const downgraded = downgradeH2toH3(trimmed);

    // Classifier par patterns
    let matched = false;
    for (const { section, keywords } of SECTION_PATTERNS) {
      if (keywords.test(h2Text)) {
        result[section].push(downgraded);
        matched = true;
        break;
      }
    }

    if (!matched) {
      result.unmatched.push(downgraded);
    }
  }

  // Le rendu éditorial ordinaire retire details/summary. Relire seulement
  // les rubriques FAQ dans un DOM isolé, sans élargir ses droits de rendu.
  if (result.faqSection.length && /<details\b/i.test(html)) {
    const root = readEditorialFaqDom(html);
    if (!root) return result;
    const sections = root.innerHTML
      .split(/(?=<h2>)/i)
      .filter((part) =>
        FAQ_HEADING.test(
          part.match(/^<h2>([\s\S]*?)<\/h2>/i)?.[1]?.replace(/<[^>]+>/g, "") ??
            "",
        ),
      );
    if (sections.length) result.faqSection = sections.map(downgradeH2toH3);
  }
  return result;
}

/**
 * Périodicité de remplacement, une phrase par gamme relue ; null pour les autres.
 * Aucune règle générale : les textes en base la donnent sous des formes trop
 * différentes (phrase, liste, « Durée : … »). Lue avant le tri de R1, qui écarte
 * le paragraphe entier du disque pour une promesse voisine.
 */
export function readReplacementInterval(
  gammeId: number,
  html: string | null | undefined,
): string | null {
  // Filtre à huile : aucun kilométrage, l'intervalle est celui du constructeur.
  if (gammeId === 7)
    return "Il se remplace à chaque vidange, à l'intervalle prévu par le constructeur et indiqué dans le carnet d'entretien, au minimum une fois par an.";
  if (gammeId !== 82) return null;
  return readSentence(
    html,
    /(?:^|[.!?] )(Sa durée de vie moyenne est .+?[.!?])(?= \p{Lu}|$)/u,
  );
}

/**
 * Signes d'usure du disque de frein, lus dans le même paragraphe et pour la même
 * raison. Un choix de cette gamme : le reste de R1 garde son tri (isR3R5Content).
 */
export function readWearSigns(
  gammeId: number,
  html: string | null | undefined,
): string | null {
  if (gammeId !== 82) return null;
  return readSentence(
    html,
    /(?:^|[.!?] )(Un disque usé .+?[.!?])(?= \p{Lu}|$)/u,
  );
}

/** Première phrase d'un paragraphe reconnue par `pattern`, en texte seul. */
function readSentence(
  html: string | null | undefined,
  pattern: RegExp,
): string | null {
  if (!html) return null;
  for (const paragraph of readEditorialFaqDom(html)?.querySelectorAll("p") ??
    []) {
    const sentence = cleanText(paragraph.textContent ?? "").match(pattern);
    if (sentence) return sentence[1];
  }
  return null;
}

/** Paragraphe ou liste d'une réponse, en texte seul : aucun HTML n'est transmis. */
export type FaqAnswerBlock =
  | { type: "text"; text: string }
  | { type: "list"; ordered: boolean; items: string[] };

const cleanText = (text: string) => text.replace(/\s+/g, " ").trim();

const BLOCK_TAGS =
  "p,ul,ol,li,div,blockquote,table,thead,tbody,tr,th,td,dl,dt,dd,h2,h3,h4,pre,hr";

/** Texte d'un nœud, avec une espace entre deux blocs (« intervenir Garer »). */
function spacedText(node: Node): string {
  if (node.nodeType === 3) return node.textContent ?? "";
  const inner = Array.from(node.childNodes).map(spacedText).join("");
  return node.nodeType === 1 && (node as Element).matches(BLOCK_TAGS)
    ? ` ${inner} `
    : inner;
}

/** Découpe une réponse en paragraphes et en listes, dans l'ordre de la source. */
function answerBlocks(nodes: Node[]): FaqAnswerBlock[] {
  const blocks: FaqAnswerBlock[] = [];
  let inline = "";
  const flush = () => {
    const text = cleanText(inline);
    if (text) blocks.push({ type: "text", text });
    inline = "";
  };
  for (const node of nodes) {
    const element = node.nodeType === 1 ? (node as Element) : null;
    if (!element?.matches(BLOCK_TAGS)) {
      inline += spacedText(node);
      continue;
    }
    flush();
    if (element.matches("ul,ol")) {
      const items = Array.from(element.children)
        .map((item) => cleanText(spacedText(item)))
        .filter(Boolean);
      if (items.length)
        blocks.push({ type: "list", ordered: element.tagName === "OL", items });
    } else if (element.matches("div,blockquote,dd")) {
      blocks.push(...answerBlocks(Array.from(element.childNodes)));
    } else {
      inline = spacedText(element);
      flush();
    }
  }
  flush();
  return blocks;
}

/** `answer` porte tout le texte affiché : les filtres R1 et le schéma le lisent. */
function readAnswer(nodes: Node[]) {
  const blocks = answerBlocks(nodes);
  const answer = blocks
    .map((block) =>
      block.type === "list" ? block.items.join(" ") : block.text,
    )
    .join(" ");
  return blocks.some((block) => block.type === "list") || blocks.length > 1
    ? { answer, blocks }
    : { answer };
}

function readFaqItems(block: string) {
  const root = readEditorialFaqDom(block);
  if (!root) return [];
  const items: Array<{
    question: string;
    answer: string;
    blocks?: FaqAnswerBlock[];
    fromDisclosure?: true;
  }> = [];
  const text = (node: Node) => cleanText(node.textContent ?? "");
  for (const br of root.querySelectorAll("br")) br.replaceWith(" ");
  for (const node of root.querySelectorAll("details, h3, dt")) {
    if (node.parentElement?.closest("details,dd,summary,dt")) continue;
    if (node.tagName === "DETAILS") {
      const summary = node.firstElementChild;
      if (
        summary?.tagName !== "SUMMARY" ||
        node.querySelectorAll("summary").length !== 1 ||
        node.querySelector("details,h2,h3,dt,dd")
      )
        continue;
      const question = text(summary);
      const read = readAnswer(
        Array.from(node.childNodes).filter((child) => child !== summary),
      );
      if (question && read.answer && !FAQ_HEADING.test(question))
        items.push({ question, ...read, fromDisclosure: true });
      continue;
    }
    const question = text(node);
    if (!question.endsWith("?") || FAQ_HEADING.test(question)) continue;
    if (node.tagName === "DT") {
      const dd = node.nextElementSibling;
      if (dd?.tagName === "DD" && !dd.querySelector("details,h3,dt"))
        items.push({ question, ...readAnswer([dd]), fromDisclosure: true });
      continue;
    }
    const nodes: Node[] = [];
    for (let next = node.nextSibling; next; next = next.nextSibling) {
      if (
        next.nodeType === 1 &&
        ((next as Element).matches("h2,h3,h4,details,dl,dt,summary") ||
          (next as Element).querySelector("h2,h3,h4,details,dl,dt,summary"))
      )
        break;
      nodes.push(next);
    }
    const read = readAnswer(nodes);
    if (read.answer) items.push({ question, ...read });
  }
  return items;
}

/** L'éditorial précède la source de gamme. La validation et la déduplication
 * interviennent avant le rendu et la construction du schéma. */
export function mergeFaqBlocks(
  editorialFaqHtml: string[],
  staticFaq: Array<{ question: string; answer: string }>,
) {
  return [...editorialFaqHtml.flatMap(readFaqItems), ...staticFaq];
}
