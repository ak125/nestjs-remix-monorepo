/**
 * Corps éditorial de la page gamme R1 assemblé à partir de la fiche WIKI de la gamme (mandat KR).
 *
 * Chaîne : fiche WIKI promue → `exports/seo/gamme/<slug>.json` → writer → projection en base →
 * `SeoProjectionReaderService` → ce module → `hero.content` de la page R1. Ce module ne lit ni
 * fichier, ni base, ni RAW, ni RAG : il reçoit des blocs déjà lus et reste pur et déterministe.
 * La preuve d'origine WIKI des blocs est tenue à l'écriture (`projection-r3.wiki.ts` pour les
 * conseils) ; la lecture ne la rejoue pas.
 *
 * R1 n'a pas de section propre dans l'export : la fiche déclare ses blocs sous trois rôles
 * (`R1_WIKI_SOURCE_ROLES`). « R1 compose les rôles existants »
 * (`docs/r1/r1-content-media-contract.md`) : la table ci-dessous est la seule liste des sections
 * reprises, dans l'ordre du corps. Toute autre section de ces rôles est laissée de côté et comptée.
 *
 * Règles :
 *   - le texte d'un bloc est rendu tel quel par le renderer Markdown gouverné (aucune réécriture,
 *     aucune structure déduite) ; seul l'intertitre de section vient de la table, sans nom de gamme
 *     ni mot-clé ;
 *   - un bloc de la table doit respecter le contrat de bloc de l'export (texte, sources, niveau de
 *     vérité), le même que celui des conseils : sinon il n'est pas rendu et le corps n'est pas prêt ;
 *   - deux blocs pour la même section : aucun des deux n'est rendu, le corps n'est pas prêt ;
 *   - une section obligatoire absente : le corps n'est pas prêt ;
 *   - un corps non prêt n'a pas de HTML (`html === ''`) : rien de partiel ne peut être servi.
 *
 * Contrôle des sujets (`checkR1Topics`, mandat ME) : la fiche n'est servie que si chaque sujet du
 * socle R1 (`R1_ROUTER_CONTRACT.core_topics`, seule liste) a une réponse. La longueur et le nombre
 * de questions sont mesurés de la même façon pour les deux corps, mais ne refusent plus rien.
 */
import { R1_ROUTER_CONTRACT } from '@repo/seo-role-contracts';
import { decodeHtmlEntities } from '../../utils/html-entities';
import { renderProjectionMarkdown } from './projection-markdown.renderer';
import { blockContractViolations } from './projection-r3.mapper';
import type { ProjectionBlock } from './seo-projection-reader.service';

/** Version du contrat de composition R1 ; à incrémenter à chaque changement de la table. */
export const R1_RENDER_CONTRACT_VERSION = '1.0.0' as const;

/** Rôles de la fiche dont R1 reprend des sections. */
export const R1_WIKI_SOURCE_ROLES = [
  'R3_CONSEILS',
  'R4_REFERENCE',
  'R6_GUIDE_ACHAT',
] as const;

export type R1WikiSourceRole = (typeof R1_WIKI_SOURCE_ROLES)[number];

export interface R1ContractEntry {
  role: R1WikiSourceRole;
  /** Section de l'export WIKI (`content.section`). */
  section: string;
  /** Intertitre de la section dans le corps R1. */
  heading: string;
  required: boolean;
}

/**
 * Table de composition, dans l'ordre du corps. Les intertitres sont ceux que la page range déjà
 * (`frontend/app/utils/editorial-parser.ts` : rôle, choix, prix et qualité, FAQ).
 */
export const R1_RENDER_CONTRACT: readonly R1ContractEntry[] = [
  { role: 'R3_CONSEILS', section: 'function', heading: 'Rôle', required: true },
  {
    role: 'R4_REFERENCE',
    section: 'variants',
    heading: 'Variantes',
    required: false,
  },
  {
    role: 'R6_GUIDE_ACHAT',
    section: 'selection_criteria',
    heading: 'Critères de choix',
    required: true,
  },
  {
    role: 'R6_GUIDE_ACHAT',
    section: 'quality_tiers',
    heading: 'Niveaux de qualité',
    required: false,
  },
  {
    role: 'R3_CONSEILS',
    section: 'faq',
    heading: 'Questions fréquentes',
    required: false,
  },
];

/** Section de la table qui porte la FAQ. */
const FAQ_SECTION = 'faq';

export type R1InvalidKind =
  | 'block_contract_invalid'
  | 'slot_collision'
  | 'required_section_missing';

export interface R1InvalidEntry {
  kind: R1InvalidKind;
  role: R1WikiSourceRole;
  section: string;
  detail: string;
}

export interface R1WikiSection {
  role: R1WikiSourceRole;
  section: string;
  heading: string;
  /** Contenu du bloc rendu, sans l'intertitre. */
  html: string;
  source_ids: string[];
  truth_level: string;
  textChars: number;
}

/** Mesure d'un corps : texte visible et questions de FAQ. */
export interface R1BodyMeasure {
  textChars: number;
  faqQuestions: number;
}

export interface R1WikiBody extends R1BodyMeasure {
  renderContractVersion: typeof R1_RENDER_CONTRACT_VERSION;
  /** Vrai si toutes les sections obligatoires sont rendues et qu'aucun bloc n'est refusé. */
  ready: boolean;
  /** Corps complet ; chaîne vide tant que `ready` est faux. */
  html: string;
  sections: R1WikiSection[];
  /** Sections rendues, dans l'ordre de la table (`<rôle>/<section>`). */
  mapped: string[];
  /** Blocs des trois rôles hors table (`<rôle>/<section>`), triés. */
  unmapped: string[];
  invalid: R1InvalidEntry[];
  /** Blocs d'un autre rôle que les trois rôles repris. */
  ignoredOtherRoles: number;
}

const HTML_TAG = /<[^>]*>/g;
const HTML_ENTITY = /&(?:#\d+|#x[0-9a-f]+|[a-z][a-z0-9]*);/gi;
/** Titre de section FAQ, tel que la page le reconnaît (`editorial-parser.ts`, `faqSection`). */
const FAQ_HEADING = /questions?\s+fr[eé]quentes?|faq|foire\s+aux/i;

/** Longueur du texte visible : balises retirées, une entité = un caractère, espaces réduits. */
function visibleTextLength(html: string): number {
  return html
    .replace(HTML_TAG, ' ')
    .replace(HTML_ENTITY, '_')
    .replace(/\s+/g, ' ')
    .trim().length;
}

function countMatches(text: string, pattern: RegExp): number {
  return text.match(pattern)?.length ?? 0;
}

/** Questions des sections FAQ d'un corps servi : `<summary>` ou intertitre `<h3>`. */
function countServedFaqQuestions(html: string): number {
  let questions = 0;
  for (const part of html.split(/(?=<h2[\s>])/i)) {
    const title = /^<h2[^>]*>([\s\S]*?)<\/h2>/i.exec(part);
    if (title === null || !FAQ_HEADING.test(title[1].replace(HTML_TAG, ' '))) {
      continue;
    }
    const sectionBody = part.slice(title[0].length);
    questions +=
      countMatches(sectionBody, /<summary[\s>]/gi) +
      countMatches(sectionBody, /<h3[\s>]/gi);
  }
  return questions;
}

/** Mesure le corps servi aujourd'hui (HTML de `hero.content`). */
export function measureR1ServedBody(html: string): R1BodyMeasure {
  const served = html ?? '';
  return {
    textChars: visibleTextLength(served),
    faqQuestions: countServedFaqQuestions(served),
  };
}

function strcmp(a: string, b: string): number {
  return a < b ? -1 : a > b ? 1 : 0;
}

function isSourceRole(role: unknown): role is R1WikiSourceRole {
  return (R1_WIKI_SOURCE_ROLES as readonly unknown[]).includes(role);
}

const INVALID_KIND_ORDER: readonly R1InvalidKind[] = [
  'block_contract_invalid',
  'slot_collision',
  'required_section_missing',
];

/**
 * Compose le corps R1 depuis les blocs projetés de la gamme (tous rôles confondus).
 * L'ordre des blocs en entrée ne change pas le résultat.
 */
export function composeR1WikiBody(
  blocks: readonly ProjectionBlock[],
): R1WikiBody {
  const unmapped: string[] = [];
  const invalid: R1InvalidEntry[] = [];
  let ignoredOtherRoles = 0;

  // Blocs conformes, regroupés par position de la table.
  const byEntry = new Map<R1ContractEntry, Record<string, unknown>[]>();

  for (const block of blocks ?? []) {
    const role: unknown = block?.role;
    if (!isSourceRole(role)) {
      ignoredOtherRoles += 1;
      continue;
    }
    const raw: unknown = block.content;
    const content =
      raw !== null && typeof raw === 'object' && !Array.isArray(raw)
        ? (raw as Record<string, unknown>)
        : null;
    const section =
      typeof content?.section === 'string' && content.section.length > 0
        ? content.section
        : null;
    const entry =
      section === null
        ? undefined
        : R1_RENDER_CONTRACT.find(
            (e) => e.role === role && e.section === section,
          );
    if (content === null || entry === undefined) {
      unmapped.push(`${role}/${section ?? '?'}`);
      continue;
    }

    // Le bloc vise une position de la table : contrat de bloc obligatoire.
    const violations = blockContractViolations(content);
    if (violations.length > 0) {
      invalid.push({
        kind: 'block_contract_invalid',
        role: entry.role,
        section: entry.section,
        detail: `champs hors contrat : ${violations.join(', ')}`,
      });
      continue;
    }
    byEntry.set(entry, [...(byEntry.get(entry) ?? []), content]);
  }

  const sections: R1WikiSection[] = [];
  let faqQuestions = 0;
  for (const entry of R1_RENDER_CONTRACT) {
    const group = byEntry.get(entry) ?? [];
    if (group.length > 1) {
      // Jamais de « dernier bloc gagnant » : la section entière est écartée.
      invalid.push({
        kind: 'slot_collision',
        role: entry.role,
        section: entry.section,
        detail: `${group.length} blocs pour une section`,
      });
      continue;
    }
    if (group.length === 0) {
      if (entry.required) {
        invalid.push({
          kind: 'required_section_missing',
          role: entry.role,
          section: entry.section,
          detail: 'section obligatoire absente',
        });
      }
      continue;
    }
    const content = group[0];
    const html = renderProjectionMarkdown(content.content_md as string);
    if (entry.section === FAQ_SECTION) {
      faqQuestions = countMatches(html, /<h3>/g);
    }
    sections.push({
      role: entry.role,
      section: entry.section,
      heading: entry.heading,
      html,
      source_ids: [...(content.source_ids as string[])],
      truth_level: content.truth_level as string,
      textChars: visibleTextLength(html),
    });
  }

  invalid.sort(
    (a, b) =>
      INVALID_KIND_ORDER.indexOf(a.kind) - INVALID_KIND_ORDER.indexOf(b.kind) ||
      strcmp(a.role, b.role) ||
      strcmp(a.section, b.section),
  );
  unmapped.sort(strcmp);

  const ready = sections.length > 0 && invalid.length === 0;
  return {
    renderContractVersion: R1_RENDER_CONTRACT_VERSION,
    ready,
    html: ready
      ? sections.map((s) => `<h2>${s.heading}</h2>\n${s.html}`).join('\n')
      : '',
    sections,
    mapped: sections.map((s) => `${s.role}/${s.section}`),
    unmapped,
    invalid,
    ignoredOtherRoles,
    textChars: sections.reduce((sum, s) => sum + s.textChars, 0),
    faqQuestions,
  };
}

const BLOCK_TAG =
  /<\/?(?:p|div|section|h[1-6]|ul|ol|li|dl|dt|dd|br|table|tr|td|th|details|summary|blockquote)\b[^>]*>/gi;

/** Lignes de texte visible : une par bloc HTML, balises en ligne retirées, entités décodées. */
function visibleLines(html: string): string[] {
  return decodeHtmlEntities(html.replace(BLOCK_TAG, '\n').replace(HTML_TAG, ''))
    .split('\n')
    .map((line) => line.replace(/\s+/g, ' ').trim())
    .filter((line) => line.length > 0);
}

/**
 * Lignes qu'affiche la page pour une section de la fiche. Mêmes règles que
 * `frontend/app/utils/editorial-parser.ts` : la FAQ n'est affichée que par paires question (`<h3>`)
 * et réponse ; les autres sections le sont en entier. Le test du frontend
 * `r1-wiki-displayed-text.test.ts` passe le même corps dans les vrais filtres et rougit à tout écart.
 */
function displayedLines(section: R1WikiSection): string[] {
  if (section.section !== FAQ_SECTION) return visibleLines(section.html);
  const pairs = section.html.matchAll(
    /<h3[^>]*>(.*?)<\/h3>\s*([\s\S]*?)(?=<h3|$)/gi,
  );
  return [...pairs].flatMap(([, question, answer]) => {
    const q = visibleLines(question).join(' ');
    const a = visibleLines(answer).join(' ');
    return q && a ? [`${q} ${a}`] : [];
  });
}

/** Texte affiché par section (`<rôle>/<section>`), après les filtres de la page R1. */
export function displayedR1Sections(body: R1WikiBody): Map<string, string> {
  return new Map(
    body.sections.map((s) => [
      `${s.role}/${s.section}`,
      displayedLines(s).join(' '),
    ]),
  );
}

/**
 * Ce que la fiche déclare dans les `facts` de sa projection (`key` / `value`, déjà transportés de
 * l'export jusqu'à la lecture). Le WIKI ne les écrit pas encore : tant qu'ils manquent, le contrôle
 * refuse. Voir `docs/r1/r1-content-media-contract.md`.
 */
export const R1_FACT_KEYS = {
  /** Suivi de l'id du sujet ; valeur : motif écrit de l'absence. */
  absentPrefix: 'r1_topic_absent:',
  /** Avis écrit du département 11 sur les précautions servies qui disparaissent. */
  precautionsReview: 'r1_precautions_avis_11',
  /** Empreinte `sha256:<64 hex>` de la relecture indépendante favorable de la fiche. */
  independentReview: 'r1_independent_review',
} as const;

function declaredText(facts: readonly unknown[], key: string): string | null {
  for (const fact of facts) {
    const { key: k, value } = (fact ?? {}) as Record<string, unknown>;
    if (k === key && typeof value === 'string' && value.trim().length > 0) {
      return value.trim();
    }
  }
  return null;
}

const PRICE_WORD = /\b(?:prix|tarifs?|co[uû]t(?:s|e|ent)?|budget)(?![a-zà-ÿ])/i;
const AMOUNT = /\d\s*(?:€|euros?\b)/i;
/** Pour signaler une perte. Large : un faux signalement demande un avis, un oubli perdrait la précaution. */
const PRECAUTION =
  /(?:^|[^a-zà-ÿ])(?:jamais|ne pas|attention|dangers?|dangereu(?:x|se)s?|risques?|précautions?|impérati(?:f|ve|vement)|interdite?s?|couple de serrage|serr(?:er|age) au couple|br[uû]lures?|endommager?)(?![a-zà-ÿ])/i;

/** Pour déclarer le sujet traité. Étroit : une consigne au lecteur, pas la description d'un dégât. */
const INSTRUCTION =
  /(?:^|[^a-zà-ÿ])(?:ne (?:jamais|pas) (?:(?:le|la|les|se|y|en) |l['’]|s['’])?[a-zà-ÿ]+(?:er|ir|re|oir)|attention à|précautions?|impérati(?:f|ve|vement)|immédiatement|prudemment|mises? en garde|interdite?s?|couple de serrage|serr(?:er|age) au couple)(?![a-zà-ÿ])/i;

function precautionSentences(lines: readonly string[]): string[] {
  return lines
    .flatMap((line) => line.split(/(?<=[.!?])\s+/))
    .filter((sentence) => PRECAUTION.test(sentence));
}

/**
 * Preuve, lue dans le texte affiché de la fiche, qu'un sujet a une réponse. Un sujet absent de cette
 * table ne peut être tenu que par un bloc de la page ou un motif. La machine prouve une présence ;
 * la justesse relève de la relecture indépendante, exigée à part.
 */
const FICHE_ANSWERS: Record<
  string,
  (displayed: ReadonlyMap<string, readonly string[]>) => boolean
> = {
  prix: (displayed) =>
    [...displayed.values()]
      .flat()
      .some((line) => PRICE_WORD.test(line) && AMOUNT.test(line)),
  types: (displayed) =>
    (displayed.get('R4_REFERENCE/variants') ?? []).length > 0,
  precautions: (displayed) =>
    [...displayed.values()].flat().some((line) => INSTRUCTION.test(line)),
};

/** Un bloc de la page répond s'il affiche un texte ; pour le prix, il lui faut un montant. */
function pageAnswers(topicId: string, texts: readonly string[]): boolean {
  return texts.some(
    (text) =>
      text.trim().length > 0 && (topicId !== 'prix' || AMOUNT.test(text)),
  );
}

export type R1TopicState =
  | 'page'
  | 'fiche'
  | 'absent_with_reason'
  | 'unanswered';

export interface R1TopicVerdict {
  id: string;
  label: string;
  state: R1TopicState;
}

/** Causes de repli propres au contrôle des sujets, dans l'ordre où elles sont retenues. */
export type R1TopicRefusal =
  | 'TOPIC_UNANSWERED'
  | 'PRECAUTION_LOST'
  | 'REVIEW_NOT_PROVEN';

export interface R1TopicCheck {
  /** `null` : la fiche peut remplacer le corps servi. */
  refusal: R1TopicRefusal | null;
  topics: R1TopicVerdict[];
  unanswered: R1TopicVerdict[];
  /** Phrases de précaution du corps servi que le texte affiché de la fiche ne reprend pas. */
  lostPrecautions: string[];
  /** Faux tant que l'avis écrit du 11 manque pour ces phrases. */
  precautionsCleared: boolean;
  reviewProven: boolean;
}

/**
 * Contrôle des sujets : la fiche remplace-t-elle le corps servi ?
 * @param pageAnswers texte des blocs que la page affiche elle-même pour cette gamme, par sujet, sans
 * dépendre du corps servi. Un bloc vide ne compte pas.
 */
export function checkR1Topics(input: {
  body: R1WikiBody;
  servedHtml: string;
  pageAnswers: Readonly<Record<string, readonly string[]>>;
  facts: readonly unknown[];
}): R1TopicCheck {
  const { body, facts } = input;
  const displayed = new Map(
    body.sections.map((s) => [`${s.role}/${s.section}`, displayedLines(s)]),
  );

  const stateOf = (id: string, absence: 'never' | 'with_reason') => {
    if (pageAnswers(id, input.pageAnswers[id] ?? [])) return 'page';
    if (FICHE_ANSWERS[id]?.(displayed)) return 'fiche';
    return absence === 'with_reason' &&
      declaredText(facts, `${R1_FACT_KEYS.absentPrefix}${id}`) !== null
      ? 'absent_with_reason'
      : 'unanswered';
  };
  const topics = (R1_ROUTER_CONTRACT.core_topics ?? []).map(
    ({ id, label, absence }): R1TopicVerdict => ({
      id,
      label,
      state: stateOf(id, absence),
    }),
  );
  const unanswered = topics.filter((topic) => topic.state === 'unanswered');

  const displayedText = [...displayed.values()].flat().join(' ');
  const lostPrecautions = precautionSentences(
    visibleLines(input.servedHtml ?? ''),
  ).filter((sentence) => !displayedText.includes(sentence));
  const precautionsCleared =
    lostPrecautions.length === 0 ||
    declaredText(facts, R1_FACT_KEYS.precautionsReview) !== null;
  const reviewProven = /^sha256:[0-9a-f]{64}$/.test(
    declaredText(facts, R1_FACT_KEYS.independentReview) ?? '',
  );

  // Socle vide : rien n'est prouvé, donc refus.
  const topicsAnswered = topics.length > 0 && unanswered.length === 0;
  const refusal = !topicsAnswered
    ? 'TOPIC_UNANSWERED'
    : !precautionsCleared
      ? 'PRECAUTION_LOST'
      : !reviewProven
        ? 'REVIEW_NOT_PROVEN'
        : null;
  return {
    refusal,
    topics,
    unanswered,
    lostPrecautions,
    precautionsCleared,
    reviewProven,
  };
}
