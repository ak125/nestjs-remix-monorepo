/**
 * R3 Guide Page Engine — Typed payload contract.
 * Single endpoint GET /api/r3-guide/:pg_alias returns this structure.
 */

import type { AiMention } from '@common/utils/image-credit.util';
import type { BlogArticle } from './blog.interfaces';
import type {
  R3FallbackReason,
  R3ProjectionStatus,
  R3ServedBodySource,
  R3SheetDates,
} from '../services/r3-projection-decision.service';

export interface R3GuidePage {
  pg_alias: string;
  pg_id: number;
  title: string; // h1
  metaTitle: string;
  metaDescription: string;
  excerpt: string;
  keywords: string[];
  publishedAt: string;
  updatedAt: string;
  /** Dates de la fiche WIKI servie ; absent quand la page vient de l'ancien texte. */
  sheetDates?: R3SheetDates;
  /** Image de partage et des données structurées ; affichée en haut s'il n'y a pas de `heroImage`. */
  featuredImage: string | null;
  /** Photo du haut de page (emplacement HERO approuvé) ; null = image du catalogue. */
  heroImage: Pick<
    R3GuideSectionImage,
    'src' | 'alt' | 'caption' | 'aiMention'
  > | null;
  /** Une photo affichée a un auteur à citer. Son nom n'est servi que par les mentions légales. */
  hasImageCredits: boolean;
  viewsCount: number;
  readingTime: number;
  difficulty: 'facile' | 'moyen' | 'difficile' | null;
  durationMin: number | null;
  safetyLevel: 'faible' | 'moyen' | 'élevé' | null;
  sourceType: 'conseil' | 'article';
  tags: string[];
  cta_link: string | null;
  cta_anchor: string | null;
  /** Cible de l'encart « guide d'achat », décidée par la règle ADR-103 D5 ; null = pas d'encart. */
  buyingGuideHref: string | null;
}

export interface R3GuideSectionImage {
  src: string;
  alt: string;
  caption?: string;
  /** Mention d'IA à écrire sous l'image ; absent = aucune. */
  aiMention?: AiMention;
  aspectRatio: '16:9' | '4:3';
  loading: 'eager' | 'lazy';
  /** Étape montrée (dépose, repose), comptée à partir de 1 ; absent = sous le texte. */
  step?: number;
}

export interface R3GuideSection {
  sectionType: string | null; // S1, S2, S4_DEPOSE... null for article H2/H3
  level?: 2 | 3; // only when sourceType=article
  title: string;
  anchor: string; // pre-computed server-side
  order: number;
  html: string; // pre-normalized for S4/S5
  sources: string[];
  qualityScore: number | null;
  image?: R3GuideSectionImage | null;
  /** Autres photos de la section, sous la première, dans l'ordre de leur rang. */
  moreImages?: R3GuideSectionImage[];
}

/**
 * Verdict de la chaîne de décision projection (P2-R3-D).
 *
 * **Présent UNIQUEMENT si la paire `R3_CONSEILS@gamme:<alias>` est ciblée par la canary** — sa
 * présence EST le signal de ciblage (elle commande le bypass de cache backend et le `no-store`
 * côté loader). Absent = hors canary = chemin legacy strictement inchangé.
 *
 * `projectionStatus === 'READY_FOR_RENDER'` ⇔ `servedBodySource === 'projection'` : le corps
 * ci-joint (S1 + sections du corps, sans META) vient alors de la projection, rendue par le
 * renderer gouverné d'ADR-106. Sur `FALLBACK`, le corps est celui du chemin legacy et
 * `fallbackReason` en donne la cause.
 */
export interface R3ProjectionMeta {
  projectionStatus: R3ProjectionStatus;
  servedBodySource: R3ServedBodySource;
  fallbackReason: R3FallbackReason | null;
  mappedCount: number;
  invalidCount: number;
}

export interface R3GuidePayload {
  page: R3GuidePage;
  s1Sections: R3GuideSection[];
  bodySections: R3GuideSection[];
  metaSections: R3GuideSection[];
  /** Full BlogArticle objects for RelatedArticlesSidebar */
  related: BlogArticle[];
  vehicles: Record<string, unknown>[];
  seoSwitches: Record<string, unknown>[];
  /** Full BlogArticle objects for ArticleNavigation */
  adjacent: {
    previous: BlogArticle | null;
    next: BlogArticle | null;
  };
  /** Voir {@link R3ProjectionMeta} — absent hors canary (donc absent partout tant que les flags sont OFF). */
  projectionMeta?: R3ProjectionMeta;
}
