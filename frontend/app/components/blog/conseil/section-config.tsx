/**
 * Configuration sections conseil R3 (S1-S8)
 * Shared by Guide design system components, ConseilSections, and the route.
 */

// --- Types ---

import { type AiMention } from "~/types/r1-images.types";

export interface GammeConseilImage {
  src: string;
  alt: string;
  caption?: string;
  aiMention?: AiMention;
  aspectRatio: "16:9" | "4:3";
  loading: "eager" | "lazy";
  /** Étape montrée (dépose, repose), comptée à partir de 1 ; absent = sous le texte. */
  step?: number;
}

export interface GammeConseil {
  title: string;
  content: string;
  sectionType: string | null;
  order: number | null;
  qualityScore: number | null;
  sources: string[];
  /** Pre-computed anchor slug from server (single source of truth for TOC) */
  anchor?: string;
  /** Rang affiché dans l'en-tête de la section et dans le sommaire */
  number?: number;
  /** Image approuvée pour cette section (pipeline R3 Image Prompts) */
  image?: GammeConseilImage | null;
  moreImages?: GammeConseilImage[];
}

export interface BlogSection {
  level: 2 | 3;
  title: string;
  content: string;
  anchor: string;
  cta_anchor?: string | null;
  cta_link?: string | null;
  wall?: string | null;
}

// --- Helpers ---

export function slugifyTitle(title: string): string {
  return title
    .toLowerCase()
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/(^-|-$)/g, "");
}

/** Normalise le contenu S4 legacy (- texte<br>) en <ol><li> */
export function normalizeStepHtml(html: string): string {
  if (html.includes("<ol>")) return html;

  const lines = html
    .split(/<br\s*\/?>/gi)
    .map((l) => l.trim())
    .filter(Boolean);
  const dashLines = lines.filter((l) => /^[-–—]\s/.test(l));

  if (dashLines.length < 3) return html;

  const items = lines
    .map((line) => {
      if (/^[-–—]\s/.test(line)) {
        return `<li>${line.replace(/^[-–—]\s*/, "")}</li>`;
      }
      return `</ol><p class="text-xs text-gray-500 mt-1 mb-2">${line}</p><ol>`;
    })
    .join("\n");

  return `<ol>${items}</ol>`.replace(/<ol>\s*<\/ol>/g, "");
}

/** Normalise le contenu S8 FAQ : <summary><b>Q</b> → <summary><h3>Q</h3> pour heading outline */
export function normalizeFaqHtml(html: string): string {
  return html.replace(
    /<summary>\s*<b>(.*?)<\/b>\s*<\/summary>/gi,
    '<summary><h3 class="text-sm font-bold inline">$1</h3></summary>',
  );
}

// --- Canonical section order (Page Contract R3) ---
// Maquette R3 : le diagnostic rapide (S2_DIAG) suit les signes d'usure (S2).
// L'API sert encore S2_DIAG après S_GARAGE (CANONICAL_ORDER du backend,
// html-normalize.utils.ts) : la route réordonne à l'affichage.

const CANONICAL_ORDER: Record<string, number> = {
  S1: 10,
  S2: 20,
  S2_DIAG: 25,
  S3: 30,
  S4_DEPOSE: 40,
  S4_REPOSE: 50,
  S5: 55,
  S6: 60,
  S_GARAGE: 65,
  S7: 80,
  S8: 85,
  META: 99,
};

/** Champs lus par l'affichage d'une section servie par l'API. */
export interface R3Section {
  sectionType: string | null;
  title: string;
  html: string;
  anchor?: string;
}

/** Surtitre de chaque type de section, commun à toutes les gammes. */
export const SECTION_LABELS: Record<string, string> = {
  S1: "Avant de commencer",
  S2: "Entretien",
  S2_DIAG: "Diagnostic rapide",
  S3: "Choix de la pièce",
  S4_DEPOSE: "Pendant l'intervention",
  S4_REPOSE: "Pendant l'intervention",
  S5: "Points de vigilance",
  S6: "Après l'intervention",
  S_GARAGE: "En atelier",
  S7: "Pièces et fournitures",
  S8: "FAQ",
};

/** Rang d'un type absent de la table : après la FAQ, avant META. */
const UNKNOWN_SECTION_RANK = 90;

/**
 * Sections du corps dans l'ordre d'affichage de la page. Tri stable : deux
 * sections de même rang gardent l'ordre reçu. Le tableau reçu n'est pas modifié.
 */
export function orderConseilSections<T extends { sectionType: string | null }>(
  sections: readonly T[],
): T[] {
  const rank = (s: T) =>
    CANONICAL_ORDER[s.sectionType ?? ""] ?? UNKNOWN_SECTION_RANK;
  return [...sections].sort((a, b) => rank(a) - rank(b));
}

// --- Source de vérité canonique (Phase B) ---

interface CanonicalContent {
  s1Sections: GammeConseil[];
  bodySections: GammeConseil[] | BlogSection[];
  metaSections: GammeConseil[];
  sourceType: "conseil" | "article";
}

// --- Helpers strip HTML ---

/** Strip all HTML tags and decode common entities */
export function stripHtml(html: string): string {
  return html
    .replace(/<[^>]+>/g, "")
    .replace(/&nbsp;/gi, " ")
    .replace(/&amp;/gi, "&")
    .replace(/&lt;/gi, "<")
    .replace(/&gt;/gi, ">")
    .replace(/&#?\w+;/g, "")
    .replace(/\s+/g, " ")
    .trim();
}

// --- JSON-LD schema helpers ---

/** Parse S4_DEPOSE sections into a HowTo JSON-LD schema */
export function parseHowToFromS4(
  conseil: GammeConseil[] | null,
  articleTitle: string,
  canonicalUrl: string,
): Record<string, unknown> | null {
  if (!conseil) return null;

  const deposeSection = conseil.find((c) => c.sectionType === "S4_DEPOSE");
  if (!deposeSection) return null;

  // Normalize to <ol><li> then extract <li> text
  const normalized = normalizeStepHtml(deposeSection.content);
  const liMatches = [...normalized.matchAll(/<li>(.*?)<\/li>/gi)];
  const steps = liMatches
    .map((m) => stripHtml(m[1]))
    .filter((t) => t.length > 5);

  if (steps.length < 2) return null;

  const totalMinutes = steps.length * 5;

  return {
    "@context": "https://schema.org",
    "@type": "HowTo",
    name: deposeSection.title || `Comment démonter : ${articleTitle}`,
    description: `Procédure de démontage étape par étape — ${articleTitle}`,
    url: canonicalUrl,
    totalTime: `PT${totalMinutes}M`,
    step: steps.map((text, i) => ({
      "@type": "HowToStep",
      position: i + 1,
      text,
    })),
  };
}

/** Parse S8 sections into a FAQPage JSON-LD schema */
export function parseFAQFromS8(
  conseil: GammeConseil[] | null,
): Record<string, unknown> | null {
  if (!conseil) return null;

  const faqSections = conseil.filter((c) => c.sectionType === "S8");
  if (faqSections.length === 0) return null;

  // Combine all S8 content
  const combined = faqSections.map((s) => s.content).join("\n");

  // Strip unresolved #LinkGamme_Y# markers
  const cleaned = combined.replace(/#LinkGamme_\d+#/g, "");

  // Extract Q&A: <details><summary><b>Q</b></summary><p>A</p></details>
  const qaRegex =
    /<details>\s*<summary>\s*<b>(.*?)<\/b>\s*<\/summary>\s*<p>(.*?)<\/p>\s*<\/details>/gi;
  const pairs: { q: string; a: string }[] = [];
  let match: RegExpExecArray | null;
  while ((match = qaRegex.exec(cleaned)) !== null) {
    const q = stripHtml(match[1]).trim();
    const a = stripHtml(match[2]).trim();
    if (q.length > 5 && a.length > 5) {
      pairs.push({ q, a });
    }
  }

  if (pairs.length < 3) return null;

  return {
    "@context": "https://schema.org",
    "@type": "FAQPage",
    mainEntity: pairs.map(({ q, a }) => ({
      "@type": "Question",
      name: q,
      acceptedAnswer: {
        "@type": "Answer",
        text: a,
      },
    })),
  };
}

// --- Hero badges (métadonnées de page calculées par le backend) ---

export interface HeroBadge {
  label: string;
  value: string;
  color: "green" | "amber" | "red" | "blue" | "slate";
}

// --- Source de vérité canonique (Phase B) ---

export function resolveCanonicalSections(
  conseil: GammeConseil[] | null,
  articleSections: BlogSection[],
): CanonicalContent {
  const hasConseil =
    conseil?.some(
      (c) =>
        c.sectionType && c.sectionType !== "S1" && c.sectionType !== "META",
    ) ?? false;

  const body = hasConseil
    ? orderConseilSections(
        conseil!.filter(
          (c) =>
            c.sectionType && c.sectionType !== "S1" && c.sectionType !== "META",
        ),
      )
    : articleSections;

  const s1 = conseil?.filter((c) => c.sectionType === "S1") ?? [];
  const meta = conseil?.filter((c) => c.sectionType === "META") ?? [];

  // Dev-only: assert no section type rendered in both S1 and body
  if (
    typeof process !== "undefined" &&
    process.env.NODE_ENV !== "production" &&
    hasConseil
  ) {
    const s1Types = new Set(s1.map((s) => s.sectionType));
    const bodyTypes = new Set(
      (body as GammeConseil[])
        .filter((s) => s.sectionType)
        .map((s) => s.sectionType),
    );
    const overlap = [...s1Types].filter((t) => bodyTypes.has(t));
    if (overlap.length > 0) {
      console.warn(
        `[R3 anti-doublon] Section types in both S1 and body: ${overlap.join(", ")}`,
      );
    }
  }

  return {
    s1Sections: s1,
    bodySections: body,
    metaSections: meta,
    sourceType: hasConseil ? "conseil" : "article",
  };
}
