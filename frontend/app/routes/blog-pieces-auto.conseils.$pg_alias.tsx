/**
 * Route R3 : /blog-pieces-auto/conseils/:pg_alias
 * Single-endpoint "page engine" — 1 fetch to GET /api/r3-guide/:pg_alias
 *
 * Rôle SEO : R3 - BLOG
 * Intention : Comprendre comment installer/entretenir une pièce
 */

import { Tag, BookOpen, ExternalLink } from "lucide-react";
import { lazy, Suspense, useEffect, useRef, type ReactNode } from "react";
import {
  type LoaderFunctionArgs,
  type MetaFunction,
  data,
  redirect,
  Await,
  Link,
  useLoaderData,
  useRouteError,
  isRouteErrorResponse,
  type ShouldRevalidateFunction,
} from "react-router";

// Components
import { ArticleActionsBar } from "~/components/blog/ArticleActionsBar";
import { ArticleNavigation } from "~/components/blog/ArticleNavigation";
import { BlogPiecesAutoNavigation } from "~/components/blog/BlogPiecesAutoNavigation";
import { CatalogueVehicleChoice } from "~/components/blog/CatalogueVehicleChoice";
import { ConseilSections } from "~/components/blog/conseil/ConseilSections";
import {
  GuideReading,
  heroImageSources,
} from "~/components/blog/conseil/GuideReading";
import { MetaLinksSection } from "~/components/blog/conseil/MetaLinksSection";
import {
  givesValue,
  prepareSections,
} from "~/components/blog/conseil/section-blocks";
import {
  type GammeConseil,
  type HeroBadge,
} from "~/components/blog/conseil/section-config";
import { Sommaire } from "~/components/blog/conseil/Sommaire";
import { SourcesDisclaimer } from "~/components/blog/conseil/SourcesDisclaimer";
import CTAButton from "~/components/blog/CTAButton";
import { TableOfContents } from "~/components/blog/TableOfContents";
import VehicleCarousel, {
  type CompatibleVehicle,
} from "~/components/blog/VehicleCarousel";
import { ImageCreditsLink } from "~/components/content/ImageCreditsLink";
import { ErrorGeneric } from "~/components/errors/ErrorGeneric";
import { GuideHero, buildGuideSchemas } from "~/components/guide";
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
import {
  resolveLegacyAdviceAlias,
  resolveRenamedAdviceAlias,
} from "~/utils/blog-article-redirect.server";
import {
  buildCacheHeaders,
  NO_STORE_CACHE_CONTROL,
} from "~/utils/cache-control";
import { guideDateLabel } from "~/utils/date";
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
function toConseil(s: R3GuideSection & { number?: number }): GammeConseil {
  return {
    title: s.title,
    content: s.html,
    sectionType: s.sectionType,
    order: s.order,
    qualityScore: s.qualityScore,
    sources: s.sources,
    anchor: s.anchor,
    number: s.number,
    image: s.image ?? null,
    moreImages: s.moreImages,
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
      { guide, pg_alias, r4Reference: r4ReferencePromise },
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

    // No guide under this alias. It may be a former spelling of a guide's alias
    // (closed list, target read before redirecting), or a conseil's ba_alias
    // (former links /conseils/{ba_alias}): the article itself decides its
    // canonical address. A target equal to this URL is never followed (no
    // redirect loop). A failed lookup is transient (503), never a 404.
    if (error instanceof R3GuideNotFoundError) {
      const renamed = await resolveRenamedAdviceAlias(pg_alias, request);
      const resolution =
        renamed.status === "not_found"
          ? await resolveLegacyAdviceAlias(pg_alias, request)
          : renamed;
      if (
        resolution.status === "found" &&
        resolution.location !== `/blog-pieces-auto/conseils/${pg_alias}`
      ) {
        throw redirect(resolution.location, 301);
      }
      if (resolution.status === "unavailable") {
        logger.error(
          `[R3 Guide] alias lookup failed for: ${pg_alias}: ${resolution.reason}`,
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
  const title = page.metaTitle || page.title;

  // Adapter sections → GammeConseil[] for schema builder
  const allConseil: GammeConseil[] = [
    ...guide.s1Sections.map(toConseil),
    ...guide.bodySections.map(toConseil),
    ...guide.metaSections.map(toConseil),
  ];

  const { articleSchema, howToSchema, faqSchema, breadcrumbSchema } =
    buildGuideSchemas(
      {
        title: page.title,
        meta_title: page.metaTitle,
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
      content: getOgImageUrl(data.guide.page.featuredImage, "blog-conseil"),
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
      content: "https://www.automecanik.com/images/og/blog-conseil.webp",
    },
    { "script:ld+json": articleSchema },
    ...(howToSchema ? [{ "script:ld+json": howToSchema }] : []),
    ...(faqSchema ? [{ "script:ld+json": faqSchema }] : []),
    { "script:ld+json": breadcrumbSchema },
  ];

  const heroSrc = page.heroImage?.src ?? page.featuredImage;
  if (heroSrc) {
    const { src, srcSet, sizes } = heroImageSources(heroSrc);
    result.push({
      tagName: "link",
      rel: "preload",
      as: "image",
      href: src,
      ...(srcSet && { imageSrcSet: srcSet, imageSizes: sizes }),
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
  const page = guide.page;

  // Sections already split server-side
  const { metaSections } = guide;
  const sourceType = page.sourceType;
  const isConseil = sourceType === "conseil";
  const { s1Sections, bodySections } = guide;

  // Page conseil : contenu nettoyé, rangé et numéroté dans l'ordre de la maquette
  // R3. Affichage seulement : le JSON-LD garde les données et l'ordre de l'API.
  const displaySections = isConseil
    ? prepareSections([...s1Sections, ...bodySections])
    : [];
  const sources = [...new Set(displaySections.flatMap((s) => s.sources))];

  // Sommaire (barre latérale ≥ 1024 px, repliable en dessous) — ancres pré-calculées
  const tocSections = (
    isConseil ? displaySections : [...s1Sections, ...bodySections]
  )
    .filter(({ title, anchor }) => title?.trim() && anchor?.trim())
    .map((s: (typeof bodySections)[number] & { number?: number }) => ({
      level: (s.level ?? 2) as 2 | 3,
      title: s.title,
      anchor: s.anchor,
      number: s.number,
    }));

  // CTA catalogue de fin d'article — mode conseil uniquement
  const showCatalogCta = isConseil && Boolean(page.cta_link);

  // Hero badges from pre-computed metadata
  const heroBadges = buildHeroBadges(page);

  const description =
    s1Sections.length === 0 ? stripHtmlForMeta(page.excerpt, 300) : undefined;
  const slogan = resolveSlogan("blog-conseil", pg_alias);
  const metaLine = [
    guideDateLabel(page),
    `${page.readingTime} min`,
    page.viewsCount > 0 ? `${page.viewsCount.toLocaleString()} vues` : null,
  ]
    .filter(Boolean)
    .join(" · ");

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

  const complements = (
    <>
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
        <Await resolve={r4Reference} errorElement={<R4FallbackCard />}>
          {(resolvedR4) =>
            resolvedR4 ? (
              <Card className="bg-white">
                {/* Lien seul : l'extrait de l'ancienne fiche R4 n'a pas de source. */}
                <MaybeLink
                  to={resolvedR4.canonicalUrl}
                  className="group flex min-h-11 items-center gap-3 p-4 no-underline"
                >
                  <BookOpen
                    aria-hidden="true"
                    className="size-5 shrink-0 text-secondary"
                  />
                  <span className="min-w-0">
                    <span className="block font-heading font-bold text-navy">
                      {resolvedR4.title}
                    </span>
                    {resolvedR4.canonicalUrl && (
                      <span className="block text-sm text-secondary group-hover:underline">
                        Voir la fiche technique
                      </span>
                    )}
                  </span>
                </MaybeLink>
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
          <RelatedArticlesSidebar articles={guide.related as never[]} />
        </Suspense>
      )}
    </>
  );

  return (
    <div className="min-h-screen bg-neutral-50">
      {/* Navigation */}
      <BlogPiecesAutoNavigation />

      {/* Hero Blog — Guide design system */}
      {isConseil ? (
        <div className="mx-auto max-w-6xl px-3 pt-4 sm:px-4">
          <GuideReading
            key={pg_alias}
            image={page.featuredImage}
            photo={page.heroImage}
            chapters={displaySections}
            title={page.title}
            description={description ?? slogan}
            badges={heroBadges}
            catalogueHref={
              pg_alias ? `/pieces/${pg_alias}-${page.pg_id}.html` : undefined
            }
          />
        </div>
      ) : (
        <GuideHero
          title={page.title}
          description={description}
          slogan={slogan}
          metaLine={metaLine}
          badges={heroBadges}
        />
      )}
      {/* Contenu Principal */}
      <div className={isConseil ? "py-3 sm:py-6" : "py-6 lg:py-10"}>
        <div
          className={
            isConseil
              ? "mx-auto max-w-6xl px-3 sm:px-4"
              : "container mx-auto px-4 max-w-7xl"
          }
        >
          <div
            className={`grid grid-cols-1 lg:grid-cols-4 ${isConseil ? "lg:gap-6" : "gap-6 lg:gap-8"}`}
          >
            {/* Article - 3 colonnes. Sur mobile : en premier, sans cadre extérieur */}
            <article className="min-w-0 [overflow-wrap:anywhere] lg:col-span-3 order-1">
              <Card
                className={`border-0 bg-transparent shadow-none ${isConseil ? "" : "sm:bg-card sm:shadow-lg"}`}
              >
                <CardContent
                  className={isConseil ? "p-0" : "p-0 sm:p-8 lg:p-10"}
                >
                  {/* Image vedette */}
                  {!isConseil && page.featuredImage && (
                    <div className="mb-6 flex items-center justify-center rounded-xl border border-neutral-200 bg-white p-4">
                      <img
                        src={page.featuredImage}
                        alt={page.title}
                        width={800}
                        height={256}
                        sizes="(max-width: 640px) 100vw, 800px"
                        className="h-40 w-full object-contain sm:h-56"
                        loading="eager"
                        decoding="async"
                        fetchPriority="high"
                      />
                    </div>
                  )}

                  {/* Sommaire repliable (< 1024 px) */}
                  <Sommaire variant="mobile" sections={tocSections} />

                  {/* CTA Principal — mode article uniquement */}
                  {!isConseil && page.cta_link && page.cta_anchor && (
                    <CTAButton anchor={page.cta_anchor} link={page.cta_link} />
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

                  {/* Sections conseil S1-S8 */}
                  {isConseil && (
                    <ConseilSections
                      key={pg_alias}
                      sections={displaySections.map(toConseil)}
                      pgAlias={pg_alias}
                      pgId={page.pg_id}
                      buyingGuideHref={page.buyingGuideHref}
                    />
                  )}

                  {/* Fin d'article : une seule action principale (catalogue R1),
                      puis le guide d'achat R6 (cible décidée par le backend, ADR-103 D5) */}
                  {(showCatalogCta || page.buyingGuideHref) && (
                    <div className="mb-4 rounded-2xl bg-gradient-to-br from-navy to-navy-light p-5 text-white sm:mb-6 sm:p-8">
                      {showCatalogCta && page.cta_link && (
                        <CatalogueVehicleChoice
                          key={pg_alias}
                          catalogue={page.cta_link}
                          image={page.featuredImage}
                          vehicles={
                            guide.vehicles as unknown as CompatibleVehicle[]
                          }
                        />
                      )}
                      {page.buyingGuideHref && (
                        <div
                          className={`flex items-center gap-2 ${
                            showCatalogCta
                              ? "mt-4 border-t border-white/15 pt-4"
                              : ""
                          }`}
                        >
                          <ExternalLink className="h-4 w-4 shrink-0 text-white/70" />
                          <p className="text-sm text-white/80">
                            Choisir la bonne pièce&nbsp;?{" "}
                            <Link
                              to={page.buyingGuideHref}
                              className="font-medium text-white underline underline-offset-2"
                              rel="noopener"
                            >
                              Consultez notre guide d&apos;achat complet
                            </Link>
                          </p>
                        </div>
                      )}
                    </div>
                  )}

                  {/* Pour aller plus loin (META sections) */}
                  {isConseil && metaSections.length > 0 && (
                    <MetaLinksSection sections={metaSections.map(toConseil)} />
                  )}

                  {/* Tags */}
                  {!isConseil && page.tags.length > 0 && (
                    <div className="mb-8 flex flex-wrap gap-2">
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

                  {/* Signature, date et réserve d'usage */}
                  {isConseil && (
                    <SourcesDisclaimer
                      sources={sources}
                      meta={metaLine}
                      hasValues={displaySections.some((s) =>
                        givesValue(s.html),
                      )}
                    />
                  )}

                  {/* Actions (partager + enregistrer) */}
                  <div className="[&_button]:min-h-11">
                    <ArticleActionsBar
                      articleId={String(page.pg_id)}
                      articleTitle={page.title}
                      articleExcerpt={page.excerpt}
                    />
                  </div>
                </CardContent>
              </Card>
            </article>

            {/* Véhicules compatibles : import direct, sans Suspense, pour que les liens
                soient à leur place dans le HTML servi et non dans un segment différé */}
            {guide.vehicles.length > 0 && (
              <div
                className={`min-w-0 [overflow-wrap:anywhere] order-3 ${isConseil ? "lg:col-span-4" : "lg:col-span-3"}`}
              >
                <VehicleCarousel
                  key={pg_alias}
                  vehicles={guide.vehicles as unknown as CompatibleVehicle[]}
                  gamme={pg_alias}
                />
              </div>
            )}

            {/* Sidebar (1/3) - Sticky. Sur mobile : après l'article et les véhicules */}
            <aside className="lg:col-span-1 order-4 lg:order-2">
              <div className="lg:sticky lg:top-20 space-y-6">
                {/* Table des matières (≥ 1024 px) */}
                {isConseil ? (
                  <Sommaire variant="desktop" sections={tocSections} />
                ) : (
                  tocSections.length > 0 && (
                    <TableOfContents
                      sections={tocSections}
                      className="hidden lg:block"
                    />
                  )
                )}

                {!isConseil && complements}
              </div>
            </aside>
          </div>

          {/* Fiche technique et articles liés : sous le guide, hors du sommaire */}
          {isConseil && (
            <div className="mt-6 grid items-start gap-4 md:grid-cols-2">
              {complements}
            </div>
          )}

          {/* Navigation entre articles (précédent/suivant) */}
          <div className="max-w-6xl mx-auto mt-8">
            <ArticleNavigation
              previous={guide.adjacent.previous as never}
              next={guide.adjacent.next as never}
            />
          </div>
          <ImageCreditsLink pgId={page.pg_id} shown={page.hasImageCredits} />
        </div>
      </div>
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
