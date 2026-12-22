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
 * Règle chiffrée de repli (`compareR1WikiToServed`) : la fiche n'est servie que si son texte est au
 * moins aussi long que le corps servi aujourd'hui (rapport `R1_MIN_WIKI_TO_SERVED_RATIO`) et si sa
 * FAQ porte au moins autant de questions. Les deux corps sont mesurés de la même façon ; les
 * intertitres ajoutés par ce module ne comptent pas.
 */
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

/** Rapport minimal texte de la fiche / texte servi pour que la fiche remplace le corps. */
export const R1_MIN_WIKI_TO_SERVED_RATIO = 1;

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

/** Causes de repli propres à la comparaison avec le corps servi. */
export type R1PoorerReason = 'POORER_THAN_SERVED' | 'FAQ_NOT_PRESERVED';

/**
 * Règle chiffrée de repli. `null` : la fiche peut remplacer le corps servi.
 * Cas d'octobre 2026 : 1 381 caractères contre 9 128 servis ⇒ `POORER_THAN_SERVED`.
 */
export function compareR1WikiToServed(
  wiki: R1BodyMeasure,
  served: R1BodyMeasure,
): R1PoorerReason | null {
  if (wiki.textChars < served.textChars * R1_MIN_WIKI_TO_SERVED_RATIO) {
    return 'POORER_THAN_SERVED';
  }
  if (wiki.faqQuestions < served.faqQuestions) return 'FAQ_NOT_PRESERVED';
  return null;
}
