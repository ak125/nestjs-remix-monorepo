/**
 * R3 Guide Page Engine — Frontend types (mirror of backend R3GuidePayload).
 */

import { type AiMention } from "./r1-images.types";

export interface R3GuidePage {
  pg_alias: string;
  pg_id: number;
  title: string;
  metaTitle: string;
  metaDescription: string;
  excerpt: string;
  keywords: string[];
  publishedAt: string;
  updatedAt: string;
  /** Dates de la fiche WIKI servie ; absent quand la page vient de l'ancien texte. */
  sheetDates?: { updatedAt: string | null; reviewedAt: string | null };
  featuredImage: string | null;
  /** Photo du haut de page (emplacement HERO approuvé) ; null = image du catalogue. */
  heroImage: Pick<
    R3GuideSectionImage,
    "src" | "alt" | "caption" | "aiMention"
  > | null;
  /** Une photo affichée a un auteur à citer ; absent d'une réponse mise en cache plus tôt. */
  hasImageCredits?: boolean;
  viewsCount: number;
  readingTime: number;
  difficulty: "facile" | "moyen" | "difficile" | null;
  durationMin: number | null;
  safetyLevel: "faible" | "moyen" | "élevé" | null;
  sourceType: "conseil" | "article";
  tags: string[];
  cta_link: string | null;
  cta_anchor: string | null;
  /** Cible de l'encart « guide d'achat », décidée par le backend (ADR-103 D5) ; null = pas d'encart. */
  buyingGuideHref: string | null;
}

export interface R3GuideSectionImage {
  src: string;
  alt: string;
  caption?: string;
  /** Mention d'IA à écrire sous l'image ; absente = aucune. */
  aiMention?: AiMention;
  aspectRatio: "16:9" | "4:3";
  loading: "eager" | "lazy";
  /** Étape montrée (dépose, repose), comptée à partir de 1 ; absent = sous le texte. */
  step?: number;
}

export interface R3GuideSection {
  sectionType: string | null;
  level?: 2 | 3;
  title: string;
  anchor: string;
  order: number;
  html: string;
  sources: string[];
  qualityScore: number | null;
  image?: R3GuideSectionImage | null;
  /** Autres photos de la section, sous la première, dans l'ordre de leur rang. */
  moreImages?: R3GuideSectionImage[];
}

// eslint-disable-next-line @typescript-eslint/no-explicit-any
type AnyArticle = any;

/**
 * Miroir de `R3ProjectionMeta` (backend `r3-guide.interfaces.ts`) — verdict de la chaîne de
 * décision projection (ADR-106). **Présent uniquement si la paire R3_CONSEILS@gamme:<alias> est
 * ciblée par la canary** : sa présence EST le signal de ciblage (le loader impose alors
 * `private, no-store`). Absent hors canary — donc absent partout tant que les flags sont OFF.
 *
 * `READY_FOR_RENDER` ⇔ `servedBodySource === "projection"` : le corps (S1 + sections, sans META)
 * vient de la projection, déjà rendu en HTML côté backend. Sur `FALLBACK`, corps legacy.
 */
export interface R3ProjectionMeta {
  projectionStatus: "READY_FOR_RENDER" | "FALLBACK";
  servedBodySource: "legacy" | "projection";
  fallbackReason: string | null;
  mappedCount: number;
  invalidCount: number;
}

export interface R3GuidePayload {
  page: R3GuidePage;
  s1Sections: R3GuideSection[];
  bodySections: R3GuideSection[];
  metaSections: R3GuideSection[];
  /** Full article objects for RelatedArticlesSidebar */
  related: AnyArticle[];
  vehicles: Record<string, unknown>[];
  seoSwitches: Record<string, unknown>[];
  /** Full article objects for ArticleNavigation */
  adjacent: {
    previous: AnyArticle | null;
    next: AnyArticle | null;
  };
  /** Voir {@link R3ProjectionMeta} — absent hors canary. */
  projectionMeta?: R3ProjectionMeta;
}
