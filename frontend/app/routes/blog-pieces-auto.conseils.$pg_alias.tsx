/**
 * Route R3 : /blog-pieces-auto/conseils/:pg_alias
 * Single-endpoint "page engine" — 1 fetch to GET /api/r3-guide/:pg_alias
 *
 * Rôle SEO : R3 - BLOG
 * Intention : Comprendre comment installer/entretenir une pièce
 */

import { ArrowLeft, Tag, BookOpen, ExternalLink } from "lucide-react";
import { lazy, Suspense, useEffect, useRef, type ReactNode } from "react";
import {
  type LoaderFunctionArgs,
  type MetaFunction,
  data,
  redirect,
  Await,
  Link,
  useLoaderData,
  useLocation,
  useRouteError,
  isRouteErrorResponse,
  type ShouldRevalidateFunction,
} from "react-router";

// Components
import { ArticleActionsBar } from "~/components/blog/ArticleActionsBar";
import { ArticleNavigation } from "~/components/blog/ArticleNavigation";
import { BlogPiecesAutoNavigation } from "~/components/blog/BlogPiecesAutoNavigation";
import { ConseilSections } from "~/components/blog/conseil/ConseilSections";
import { MetaLinksSection } from "~/components/blog/conseil/MetaLinksSection";
import {
  type GammeConseil,
  type HeroBadge,
} from "~/components/blog/conseil/section-config";
import { SourcesDisclaimer } from "~/components/blog/conseil/SourcesDisclaimer";
import { SummarySnippet } from "~/components/blog/conseil/SummarySnippet";
import CTAButton from "~/components/blog/CTAButton";
import { ScrollToTop } from "~/components/blog/ScrollToTop";
import { TableOfContents } from "~/components/blog/TableOfContents";
import { type CompatibleVehicle } from "~/components/blog/VehicleCarousel";
import { ErrorGeneric } from "~/components/errors/ErrorGeneric";
import {
  GuideHero,
  GuideChecklist,
  buildGuideSchemas,
} from "~/components/guide";
import { HtmlContent } from "~/components/seo/HtmlContent";
import { Badge } from "~/components/ui/badge";
import { Card, CardContent } from "~/components/ui/card";
import { resolveSlogan } from "~/config/visual-intent";

// Conseil components

// Utils
import {
  type R3GuidePayload,
  type R3GuideSection,
  type R3GuidePage,
} from "~/types/r3-guide.types";
import { trackArticleView, trackReadingTime } from "~/utils/analytics";
import { resolveLegacyAdviceAlias } from "~/utils/blog-article-redirect.server";
import { editorialPage } from "~/utils/blog-editorial.server";
import { blogPageTitle } from "~/utils/blog-title";
import {
  buildCacheHeaders,
  NO_STORE_CACHE_CONTROL,
} from "~/utils/cache-control";
import { getInternalApiUrlFromRequest } from "~/utils/internal-api.server";
import { logger } from "~/utils/logger";
import { getOgImageUrl } from "~/utils/og-image.utils";
import { PageRole, createPageRoleMeta } from "~/utils/page-role.types";
import { buildCanonicalUrl } from "~/utils/seo/canonical";
import { stripHtmlForMeta } from "~/utils/seo-clean.utils";
const RelatedArticlesSidebar = lazy(() =>
  import("~/components/blog/RelatedArticlesSidebar").then((m) => ({
    default: m.RelatedArticlesSidebar,
  })),
);
const VehicleCarousel = lazy(() => import("~/components/blog/VehicleCarousel"));

// Types

/**
 * Handle export pour propager le rôle SEO au root Layout
 */
export const handle = {
  pageRole: createPageRoleMeta(PageRole.R3_BLOG, {
    clusterId: "conseils",
  }),
};

// ── Adapters ─────────────────────────────────────────────

/** Map R3GuideSection → GammeConseil (html→content) for legacy components */
function toConseil(s: R3GuideSection): GammeConseil {
  return {
    title: s.title,
    content: s.html,
    sectionType: s.sectionType,
    order: s.order,
    qualityScore: s.qualityScore,
    sources: s.sources,
    anchor: s.anchor,
    image: s.image ?? null,
  };
}

/** Build hero badges from pre-computed page metadata */
function buildHeroBadges(page: R3GuidePage): HeroBadge[] {
  const badges: HeroBadge[] = [];

  if (page.difficulty) {
    const map: Record<string, { v: string; c: HeroBadge["color"] }> = {
      facile: { v: "Facile", c: "green" },
      moyen: { v: "Intermédiaire", c: "amber" },
      difficile: { v: "Avancé", c: "red" },
    };
    const m = map[page.difficulty];
    if (m) badges.push({ label: "Difficulté", value: m.v, color: m.c });
  }

  if (page.durationMin) {
    badges.push({
      label: "Temps estimé",
      value:
        page.durationMin < 60
          ? `~${page.durationMin} min`
          : `~${Math.round(page.durationMin / 60)}h`,
      color: "blue",
    });
  }

  if (page.safetyLevel) {
    const smap: Record<string, { v: string; c: HeroBadge["color"] }> = {
      faible: { v: "Standard", c: "green" },
      moyen: { v: "Précautions requises", c: "amber" },
      élevé: { v: "Précautions requises", c: "red" },
    };
    const m = smap[page.safetyLevel];
    if (m) badges.push({ label: "Sécurité", value: m.v, color: m.c });
  }

  return badges;
}

// ── Loader ───────────────────────────────────────────────

/**
 * Marks a genuine "this guide does not exist" outcome. Everything else that can
 * go wrong on the way to the payload (429 from the app's own rate limiter, 5xx,
 * abort/timeout, socket error) is TRANSIENT and must NOT be reported as 404:
 * these URLs are indexed, and answering 404 on a transient fault invites
 * deindexing. Transient faults answer 503 + Retry-After instead, which Google
 * treats as "come back later" and which is never cached.
 */
class R3GuideNotFoundError extends Error {}

export async function loader({ params, request }: LoaderFunctionArgs) {
  const { pg_alias } = params;

  if (!pg_alias) {
    throw data(
      { message: "Alias manquant" },
      { status: 404, headers: { "Cache-Control": NO_STORE_CACHE_CONTROL } },
    );
  }

  const controller = new AbortController();
  const timeoutId = setTimeout(() => controller.abort(), 12000);

  try {
    const apiUrl = getInternalApiUrlFromRequest(
      `/api/r3-guide/${pg_alias}`,
      request,
    );
    const response = await fetch(apiUrl, {
      signal: controller.signal,
    });

    clearTimeout(timeoutId);

    if (!response.ok) {
      if (response.status === 404) {
        throw new R3GuideNotFoundError(`Guide R3 introuvable: ${pg_alias}`);
      }
      throw new Error(`R3 guide endpoint returned ${response.status}`);
    }

    const result = await response.json();
    const guide = result?.data as R3GuidePayload | null;

    if (!guide) {
      throw new R3GuideNotFoundError(`Pas de donnees R3 pour: ${pg_alias}`);
    }

    // Fetch R4 reference as a deferred promise (non-blocking for TTFB)
    const r4ReferencePromise = (async (): Promise<{
      slug: string;
      title: string;
      definition: string;
      roleMecanique: string | null;
      canonicalUrl: string | null;
    } | null> => {
      try {
        const pgId = guide.page.pg_id;
        if (!pgId) return null;

        const r4Controller = new AbortController();
        const r4Timeout = setTimeout(() => r4Controller.abort(), 2000);

        // `from` : page où le lien est affiché (mandat ER, règle unique des liens R4).
        const byGammeUrl = getInternalApiUrlFromRequest(
          `/api/seo/reference/by-gamme/${pgId}?from=${encodeURIComponent(`/blog-pieces-auto/conseils/${pg_alias}`)}`,
          request,
        );
        const byGammeRes = await fetch(byGammeUrl, {
          signal: r4Controller.signal,
        });
        if (!byGammeRes.ok) {
          clearTimeout(r4Timeout);
          return null;
        }

        const { slug: r4Slug, url: r4Url } = await byGammeRes.json();
        if (!r4Slug) {
          clearTimeout(r4Timeout);
          return null;
        }

        const refUrl = getInternalApiUrlFromRequest(
          `/api/seo/reference/${r4Slug}`,
          request,
        );
        const refRes = await fetch(refUrl, { signal: r4Controller.signal });
        clearTimeout(r4Timeout);
        if (!refRes.ok) return null;

        const refData = await refRes.json();
        const ref = refData?.data ?? refData;
        return {
          slug: r4Slug,
          title: ref.title ?? "",
          definition: ref.definition ?? "",
          roleMecanique: ref.roleMecanique ?? ref.role_mecanique ?? null,
          // null : page R4 redirigée vers cette page même (lien retiré, carte gardée).
          canonicalUrl:
            r4Url === undefined ? `/reference-auto/${r4Slug}` : (r4Url ?? null),
        };
      } catch {
        return null; // R4 reference is optional — fail silently
      }
    })();

    // Canary projection R3 (P2-R3-D) : `projectionMeta` n'est présent que si la paire
    // R3_CONSEILS@gamme:<alias> est allowlistée côté backend — sa présence EST le signal de
    // ciblage. Une réponse ciblée ne doit JAMAIS être mise en cache partagé : le contenu
    // dépend d'un flag runtime, donc un CDN/navigateur pourrait resservir la variante ciblée
    // à tout le monde (ou l'inverse) après un flip. Hors canary : politique publique inchangée.
    // `buildCacheHeaders` honore déjà les `loaderHeaders` — pas de réécriture de `headers()`.
    const isCanaryTargeted = guide.projectionMeta !== undefined;

    return data(
      {
        guide: { ...guide, page: editorialPage("advice", guide.page) },
        pg_alias,
        r4Reference: r4ReferencePromise,
      },
      {
        headers: isCanaryTargeted
          ? {
              "Cache-Control": "private, no-store",
              "X-R3-Canary": "1",
            }
          : {
              "Cache-Control":
                "public, max-age=300, stale-while-revalidate=3600",
            },
      },
    );
  } catch (error) {
    clearTimeout(timeoutId);
    if (error instanceof Response) throw error;

    // No guide under this alias. It may be a conseil's ba_alias (former links
    // /conseils/{ba_alias}): the article itself decides its canonical address.
    // A target equal to this URL is never followed (no redirect loop). A failed
    // lookup is transient (503), never a 404.
    if (error instanceof R3GuideNotFoundError) {
      const resolution = await resolveLegacyAdviceAlias(pg_alias, request);
      if (
        resolution.status === "found" &&
        resolution.location !== `/blog-pieces-auto/conseils/${pg_alias}`
      ) {
        throw redirect(resolution.location, 301);
      }
      if (resolution.status === "unavailable") {
        logger.error(
          `[R3 Guide] ba_alias lookup failed for: ${pg_alias}: ${resolution.reason}`,
        );
        throw data(
          { message: `Erreur chargement guide R3: ${pg_alias}` },
          { status: 503, headers: { "Retry-After": "60" } },
        );
      }
      // Genuine absence — the only case that legitimately answers 404.
      throw data(
        { message: error.message },
        { status: 404, headers: { "Cache-Control": NO_STORE_CACHE_CONTROL } },
      );
    }

    // Transient fault (429 / 5xx / abort / socket). Answer 503 so the URL stays
    // indexable. Retry-After is what carries this error to `headers` below:
    // React Router only hands a thrown data()'s init.headers to `errorHeaders`
    // when there are some, and buildCacheHeaders then stamps no-store.
    logger.error(`[R3 Guide] Error loading guide for: ${pg_alias}`, error);
    throw data(
      { message: `Erreur chargement guide R3: ${pg_alias}` },
      { status: 503, headers: { "Retry-After": "60" } },
    );
  }
}

// Cache — 5min browser + 1h stale (contenu stable). The thrown 404/503 above
// carry headers, so buildCacheHeaders sees them and never leaks this public TTL.
export const headers = buildCacheHeaders(
  "public, max-age=300, stale-while-revalidate=3600",
);

// Skip revalidation when navigating back to same guide
export const shouldRevalidate: ShouldRevalidateFunction = ({
  currentParams,
  nextParams,
  defaultShouldRevalidate,
}) => {
  if (currentParams.pg_alias === nextParams.pg_alias) return false;
  return defaultShouldRevalidate;
};

// ── Meta ─────────────────────────────────────────────────

export const meta: MetaFunction<typeof loader> = ({
  loaderData: data,
  location,
}) => {
  if (!data) {
    return [
      { title: "Article non trouvé" },
      { name: "robots", content: "noindex" },
    ];
  }

  const { guide } = data;
  const page = guide.page;
  const canonicalUrl = buildCanonicalUrl({
    baseUrl: location.pathname,
    includeHost: true,
  });
  const cleanDescription = stripHtmlForMeta(page.metaDescription);
  const title = blogPageTitle(page.metaTitle || page.title, "advice");

  // Adapter sections → GammeConseil[] for schema builder
  const allConseil: GammeConseil[] = [
    ...guide.s1Sections.map(toConseil),
    ...guide.bodySections.map(toConseil),
    ...guide.metaSections.map(toConseil),
  ];

  const { articleSchema, howToSchema, faqSchema, breadcrumbSchema } =
    buildGuideSchemas(
      {
        title: page.heading,
        meta_title: title,
        meta_description: cleanDescription,
        publishedAt: page.publishedAt,
        updatedAt: page.updatedAt,
        keywords: page.keywords,
        readingTime: page.readingTime,
        viewsCount: page.viewsCount,
        featuredImage: page.featuredImage ?? undefined,
        pg_alias: page.pg_alias,
      },
      page.sourceType === "conseil" ? allConseil : null,
      canonicalUrl,
    );

  const result: Array<Record<string, string | object>> = [
    { title },
    { name: "description", content: cleanDescription },
    ...(page.keywords.length > 0
      ? [{ name: "keywords", content: page.keywords.join(", ") }]
      : []),
    { tagName: "link", rel: "canonical", href: canonicalUrl },
    { name: "robots", content: "index, follow" },
    { name: "author", content: "Automecanik - Experts Automobile" },
    { property: "og:title", content: title },
    { property: "og:description", content: cleanDescription },
    { property: "og:type", content: "article" },
    { property: "og:url", content: canonicalUrl },
    {
      property: "og:image",
      content: getOgImageUrl(page.featuredImage, "blog-conseil"),
    },
    { property: "og:image:width", content: "1200" },
    { property: "og:image:height", content: "630" },
    { property: "article:published_time", content: page.publishedAt },
    {
      property: "article:modified_time",
      content: page.updatedAt || page.publishedAt,
    },
    ...page.keywords.slice(0, 8).map((k) => ({
      property: "article:tag",
      content: k,
    })),
    { name: "twitter:card", content: "summary_large_image" },
    { name: "twitter:title", content: title },
    { name: "twitter:description", content: cleanDescription },
    {
      name: "twitter:image",
      content: getOgImageUrl(page.featuredImage, "blog-conseil"),
    },
    { "script:ld+json": articleSchema },
    ...(howToSchema ? [{ "script:ld+json": howToSchema }] : []),
    ...(faqSchema ? [{ "script:ld+json": faqSchema }] : []),
    { "script:ld+json": breadcrumbSchema },
  ];

  if (page.featuredImage) {
    result.push({
      tagName: "link",
      rel: "preload",
      as: "image",
      href: page.featuredImage,
    });
  }

  return result;
};

// ── Lien R4 de la carte : absent quand la page R4 est redirigée ici (mandat ER)
export function MaybeLink({
  to,
  className,
  children,
}: {
  to: string | null;
  className: string;
  children: ReactNode;
}) {
  if (!to) {
    return (
      <div className={className.replace(/\s*\bgroup\b/, "")}>{children}</div>
    );
  }
  return (
    <Link to={to} className={className}>
      {children}
    </Link>
  );
}

// ── R4 Fallback (glossaire générique) ──────────────────────
function R4FallbackCard() {
  return (
    <Card className="border-indigo-200 bg-muted/50">
      <div className="p-4">
        <Link to="/reference-auto" className="flex items-center gap-3 group">
          <div className="p-2 bg-muted rounded-lg shrink-0">
            <BookOpen className="w-4 h-4 text-foreground" />
          </div>
          <div>
            <p className="text-sm font-medium text-gray-900 group-hover:text-foreground transition-colors">
              Glossaire pieces auto
            </p>
            <p className="text-xs text-gray-500">138 definitions techniques</p>
          </div>
        </Link>
      </div>
    </Card>
  );
}

// ── Component ────────────────────────────────────────────

export default function R3GuidePage() {
  const { guide, pg_alias, r4Reference } = useLoaderData<typeof loader>();
  const { state } = useLocation();
  const search =
    typeof state?.blogSearch === "string" && state.blogSearch.startsWith("?")
      ? state.blogSearch
      : "";
  const page = guide.page;

  // Sections already split server-side
  const { s1Sections, bodySections, metaSections } = guide;
  const sourceType = page.sourceType;

  // Hero badges from pre-computed metadata
  const heroBadges = buildHeroBadges(page);

  // Adapter sections → GammeConseil for legacy components
  const conseilForSnippet: GammeConseil[] | null =
    sourceType === "conseil"
      ? [
          ...s1Sections.map(toConseil),
          ...bodySections.map(toConseil),
          ...metaSections.map(toConseil),
        ]
      : null;

  // SSR-safe: Use ref for startTime to avoid hydration mismatch
  const startTimeRef = useRef<number>(0);

  // Analytics : vue après 3s + temps de lecture au cleanup
  useEffect(() => {
    startTimeRef.current = Date.now();

    const viewTimer = setTimeout(() => {
      trackArticleView(String(page.pg_id), page.title);
    }, 3000);

    return () => {
      clearTimeout(viewTimer);
      if (!startTimeRef.current) return;
      const duration = Math.floor((Date.now() - startTimeRef.current) / 1000);
      if (duration > 5) {
        trackReadingTime(String(page.pg_id), duration, page.title);
      }
    };
  }, [page.pg_id, page.title]);

  return (
    <div className="min-h-screen bg-gradient-to-br from-gray-50 to-blue-50">
      {/* Navigation */}
      <BlogPiecesAutoNavigation />

      {/* Hero Blog — Guide design system */}
      <GuideHero
        title={page.heading}
        description={
          s1Sections.length === 0
            ? stripHtmlForMeta(page.excerpt, 300)
            : undefined
        }
        slogan={resolveSlogan("blog-conseil", pg_alias)}
        metaLine={`${new Date(page.publishedAt).toLocaleDateString("fr-FR")} · ${page.readingTime} min${
          page.viewsCount > 0
            ? ` · ${page.viewsCount.toLocaleString()} vues`
            : ""
        }`}
        badges={heroBadges}
        ctaSoft={
          sourceType === "conseil" && pg_alias
            ? {
                label: "Voir les pièces compatibles",
                href: `/pieces/${pg_alias}-${page.pg_id}.html`,
              }
            : undefined
        }
      />

      <div className="container mx-auto px-4 max-w-6xl py-8">
        {/* Bouton retour */}
        <Link
          to={{ pathname: "/blog-pieces-auto", search }}
          className="mb-6 px-4 py-2 bg-white hover:bg-gray-50 rounded-lg transition-all flex items-center gap-2 border border-gray-200 shadow-sm"
        >
          <ArrowLeft className="w-4 h-4" />
          <span className="font-medium text-gray-700">
            {search ? "Retour aux résultats" : "Retour au blog"}
          </span>
        </Link>

        {/* Featured Image */}
        {page.featuredImage && (
          <Card className="mb-8 border shadow-lg overflow-hidden">
            <CardContent className="p-0">
              <div className="bg-gradient-to-br from-gray-50 via-white to-gray-100 p-6 flex items-center justify-center">
                <img
                  src={page.featuredImage}
                  alt={page.title}
                  width={800}
                  height={256}
                  sizes="(max-width: 640px) 100vw, 800px"
                  className="w-full h-64 object-contain drop-shadow-lg"
                  loading="eager"
                  decoding="async"
                  fetchPriority="high"
                />
              </div>
            </CardContent>
          </Card>
        )}

        {/* Tags */}
        {page.tags.length > 0 && (
          <div className="flex flex-wrap gap-2 mb-8">
            {page.tags.slice(0, 6).map((tag) => (
              <Badge
                key={tag}
                variant="secondary"
                className="px-3 py-1 text-sm"
              >
                <Tag className="w-3 h-3 mr-1.5 inline" />
                {tag}
              </Badge>
            ))}
          </div>
        )}
      </div>

      {/* Contenu Principal */}
      <div className="bg-gray-50 min-h-screen py-12">
        <div className="container mx-auto px-4 max-w-7xl">
          <div className="grid grid-cols-1 lg:grid-cols-4 gap-8">
            {/* Article - 3 colonnes */}
            <article className="lg:col-span-3 order-2 lg:order-1">
              <Card className="shadow-xl border-0 overflow-hidden">
                <CardContent className="p-8 lg:p-12">
                  {/* Sections S1 — Avant de commencer */}
                  {s1Sections.map((s1, idx) => (
                    <GuideChecklist
                      key={idx}
                      section={toConseil(s1)}
                      variant="before"
                    />
                  ))}

                  {/* Résumé en N points — featured snippet */}
                  {sourceType === "conseil" && (
                    <SummarySnippet conseil={conseilForSnippet} />
                  )}

                  {/* CTA Catalogue R1 — maillage conseil → transaction */}
                  {sourceType === "conseil" && page.cta_link && (
                    <div className="my-6 rounded-xl border-2 border-blue-200 bg-gradient-to-r from-blue-50 p-5">
                      <div className="flex flex-col sm:flex-row items-start sm:items-center gap-4">
                        <div className="flex-1">
                          <p className="font-semibold text-gray-900 text-lg">
                            Besoin de cette pièce ?
                          </p>
                          <p className="text-sm text-gray-600 mt-1">
                            Trouvez la pièce compatible avec votre véhicule.
                          </p>
                        </div>
                        {/* page.title est le titre du guide (« Comment changer… ») :
                            il ne nomme pas la pièce, d'où un libellé fixe */}
                        <Link
                          to={page.cta_link}
                          className="inline-flex items-center gap-2 px-5 py-3 bg-blue-600 text-white font-medium rounded-lg hover:bg-blue-700 transition-colors shadow-sm whitespace-nowrap"
                        >
                          <Tag className="h-4 w-4" />
                          Voir les pièces compatibles
                        </Link>
                      </div>
                    </div>
                  )}

                  {/* CTA Principal — mode article uniquement */}
                  {sourceType !== "conseil" &&
                    page.cta_link &&
                    page.cta_anchor && (
                      <CTAButton
                        anchor={page.cta_anchor}
                        link={page.cta_link}
                      />
                    )}

                  {/* Sections H2/H3 (article fallback — pas de conseil S2-S8) */}
                  {sourceType === "article" &&
                    bodySections.map((section, index) => (
                      <section key={index} id={section.anchor} className="mb-8">
                        {section.level === 2 ? (
                          <h2 className="text-2xl font-bold text-gray-900 mb-4 pb-2 border-b-2 border-blue-500">
                            {section.title}
                          </h2>
                        ) : (
                          <h3 className="text-xl font-semibold text-gray-800 mb-3 ml-4">
                            {section.title}
                          </h3>
                        )}

                        <HtmlContent
                          html={section.html}
                          className={`max-w-none ${section.level === 3 ? "ml-4" : ""}
                            [&_p]:text-gray-700 [&_p]:leading-relaxed
                            [&_a]:text-primary [&_a]:no-underline hover:[&_a]:underline
                            [&_strong]:font-semibold
                            [&_ul]:list-disc [&_ul]:pl-6
                            [&_li]:text-gray-700`}
                          trackLinks={true}
                        />
                      </section>
                    ))}

                  {/* Sections conseil S2-S8 */}
                  {sourceType === "conseil" && (
                    <ConseilSections
                      sections={bodySections.map(toConseil)}
                      pgAlias={pg_alias}
                      pgId={page.pg_id}
                      buyingGuideHref={page.buyingGuideHref}
                    />
                  )}

                  {/* CTA catalogue bas de page — après lecture complète */}
                  {sourceType === "conseil" && page.cta_link && (
                    <div className="my-6 rounded-lg border border-emerald-200 bg-emerald-50/50 p-4">
                      <div className="flex items-center gap-3">
                        <Tag className="w-5 h-5 text-emerald-600 shrink-0" />
                        <p className="text-sm text-gray-700">
                          Trouvez la{" "}
                          <Link
                            to={page.cta_link}
                            className="font-medium text-emerald-600 hover:text-emerald-800 underline"
                          >
                            pièce compatible avec votre véhicule
                          </Link>{" "}
                          dans le catalogue.
                        </p>
                      </div>
                    </div>
                  )}

                  {/* Sources / responsabilité */}
                  {sourceType === "conseil" && <SourcesDisclaimer />}

                  {/* Pour aller plus loin (META sections) */}
                  {sourceType === "conseil" && metaSections.length > 0 && (
                    <MetaLinksSection sections={metaSections.map(toConseil)} />
                  )}

                  {/* Cross-link R6 guide d'achat (cible décidée par le backend, ADR-103 D5) */}
                  {page.buyingGuideHref && (
                    <div className="rounded-lg border border-emerald-200 bg-emerald-50/50 p-4 mb-8">
                      <div className="flex items-center gap-2">
                        <ExternalLink className="w-4 h-4 text-emerald-600 shrink-0" />
                        <p className="text-sm text-gray-700">
                          <Link
                            to={page.buyingGuideHref}
                            className="font-medium text-emerald-600 hover:text-emerald-800 underline"
                            rel="noopener"
                          >
                            Comment choisir une pièce compatible avec votre
                            voiture ?
                          </Link>
                        </p>
                      </div>
                    </div>
                  )}

                  {/* Actions (partager + enregistrer) */}
                  <ArticleActionsBar
                    articleId={String(page.pg_id)}
                    articleTitle={page.heading}
                    articleExcerpt={page.excerpt}
                  />
                </CardContent>
              </Card>
            </article>

            {/* Véhicules Compatibles */}
            {guide.vehicles.length > 0 && (
              <div className="lg:col-span-3 order-3">
                <Suspense
                  fallback={
                    <div className="h-48 animate-pulse bg-gray-100 rounded-lg" />
                  }
                >
                  <VehicleCarousel
                    vehicles={guide.vehicles as unknown as CompatibleVehicle[]}
                    gamme={pg_alias}
                    seoSwitches={
                      guide.seoSwitches as unknown as Array<{
                        sis_id: string;
                        sis_pg_id: string;
                        sis_alias: string;
                        sis_content: string;
                      }>
                    }
                  />
                </Suspense>
              </div>
            )}

            {/* Sidebar (1/3) - Sticky */}
            <aside className="lg:col-span-1 order-1 lg:order-2">
              <div className="lg:sticky lg:top-40 space-y-6">
                {/* Table des matières — anchors pré-calculés */}
                {(s1Sections.length > 0 || bodySections.length > 0) && (
                  <TableOfContents
                    sections={[
                      ...s1Sections.map((s) => ({
                        level: 2 as const,
                        title: s.title,
                        anchor: s.anchor,
                      })),
                      ...bodySections.map((s) => ({
                        level: (s.level ?? 2) as 2 | 3,
                        title: s.title,
                        anchor: s.anchor,
                      })),
                    ]}
                  />
                )}

                {/* Fiche technique R4 (spécifique) ou Glossaire (fallback) — streamed via defer */}
                <Suspense
                  fallback={
                    <Card className="border-indigo-200 bg-muted/50">
                      <div className="p-4 animate-pulse">
                        <div className="flex items-center gap-3">
                          <div className="w-8 h-8 bg-muted rounded-lg" />
                          <div className="flex-1 space-y-1">
                            <div className="h-4 bg-muted rounded w-3/4" />
                            <div className="h-3 bg-muted rounded w-1/2" />
                          </div>
                        </div>
                      </div>
                    </Card>
                  }
                >
                  <Await
                    resolve={r4Reference}
                    errorElement={<R4FallbackCard />}
                  >
                    {(resolvedR4) =>
                      resolvedR4 ? (
                        <Card className="border-indigo-200 bg-muted/50">
                          <div className="p-4">
                            <MaybeLink
                              to={resolvedR4.canonicalUrl}
                              className="flex items-start gap-3 group"
                            >
                              <div className="p-2 bg-muted rounded-lg shrink-0">
                                <BookOpen className="w-4 h-4 text-foreground" />
                              </div>
                              <div className="min-w-0">
                                <p className="text-sm font-medium text-gray-900 group-hover:text-foreground transition-colors">
                                  {resolvedR4.title}
                                </p>
                                {resolvedR4.roleMecanique && (
                                  <p className="text-xs text-gray-600 mt-0.5 line-clamp-2">
                                    {resolvedR4.roleMecanique}
                                  </p>
                                )}
                                {resolvedR4.canonicalUrl && (
                                  <p className="text-xs text-foreground mt-1 font-medium">
                                    Voir la fiche technique
                                  </p>
                                )}
                              </div>
                            </MaybeLink>
                          </div>
                        </Card>
                      ) : (
                        <R4FallbackCard />
                      )
                    }
                  </Await>
                </Suspense>
                {/* END R4 deferred block — was previously blocking TTFB by 200-400ms */}

                {/* Articles Croisés */}
                {guide.related.length > 0 && (
                  <Suspense
                    fallback={
                      <div className="h-32 animate-pulse bg-gray-100 rounded-lg" />
                    }
                  >
                    <RelatedArticlesSidebar
                      articles={guide.related as never[]}
                    />
                  </Suspense>
                )}
              </div>
            </aside>
          </div>

          {/* Navigation entre articles (précédent/suivant) */}
          <div className="max-w-6xl mx-auto mt-8">
            <ArticleNavigation
              previous={guide.adjacent.previous as never}
              next={guide.adjacent.next as never}
            />
          </div>
        </div>
      </div>

      {/* Bouton retour en haut */}
      <ScrollToTop />
    </div>
  );
}

// ── Error Boundary ───────────────────────────────────────

export function ErrorBoundary() {
  const error = useRouteError();

  if (isRouteErrorResponse(error)) {
    return <ErrorGeneric status={error.status} message={error.data?.message} />;
  }

  return <ErrorGeneric />;
}
