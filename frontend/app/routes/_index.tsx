import { Suspense } from "react";
import {
  type LoaderFunctionArgs,
  type MetaFunction,
  Await,
  data,
  useLoaderData,
} from "react-router";

import {
  HomepageJsonLd,
  HeroSection,
  CatalogueSection,
  BrandsGrid,
  BlogCarousel,
  FaqSection,
} from "~/components/home";
import BeforeOrderSection from "~/components/home/BeforeOrderSection";
import { type BrandItem } from "~/components/home/constants";
import { LazyFooter } from "~/components/home/LazyFooter";
import { getRemixApplicationPort } from "~/server/remix-api.server";
import { buildCacheHeaders } from "~/utils/cache-control";
import {
  type SlimFamily,
  mapFamiliesFromSplit,
  mapBelowFoldData,
  mapFamiliesToCatalog,
  mapBrandsWithFallback,
  mapBlogArticles,
} from "~/utils/homepage-rpc.mapper";
import { getInternalApiUrl } from "~/utils/internal-api.server";
import { logger } from "~/utils/logger";
import { PageRole, createPageRoleMeta } from "~/utils/page-role.types";
import { getSelectorBrands } from "../utils/vehicle-brands.server";

// ─── SEO page role ───────────────────────────────────────
export const handle = {
  pageRole: createPageRoleMeta(PageRole.R0_HOME, {
    clusterId: "homepage",
    canonicalEntity: "automecanik",
  }),
  hideGlobalFooter: true,
};

// ─── Meta tags ───────────────────────────────────────────
export const meta: MetaFunction = () => [
  {
    title: "Pièces auto neuves compatibles toutes marques | AutoMecanik",
  },
  {
    name: "description",
    content:
      "Trouvez la pièce compatible avec votre véhicule grâce à la recherche par véhicule, référence OE ou Type Mine. Pièces neuves, grandes marques, diagnostic assisté et livraison rapide.",
  },
  { tagName: "link", rel: "canonical", href: "https://www.automecanik.com/" },
  { property: "og:type", content: "website" },
  { property: "og:url", content: "https://www.automecanik.com/" },
  { property: "og:site_name", content: "Automecanik" },
  {
    property: "og:title",
    content: "Pièces auto neuves compatibles toutes marques | AutoMecanik",
  },
  {
    property: "og:description",
    content:
      "Trouvez la pièce compatible avec votre véhicule. Recherche par véhicule, référence OE ou Type Mine. Grandes marques, livraison rapide.",
  },
  {
    property: "og:image",
    content: "https://www.automecanik.com/logo-og.webp",
  },
  { property: "og:image:width", content: "1200" },
  { property: "og:image:height", content: "630" },
  {
    property: "og:image:alt",
    content: "AutoMecanik - Pièces auto neuves compatibles toutes marques",
  },
  { property: "og:locale", content: "fr_FR" },
  { name: "twitter:card", content: "summary_large_image" },
  { name: "twitter:site", content: "@automecanik" },
  {
    name: "twitter:title",
    content: "Pièces auto neuves compatibles toutes marques | AutoMecanik",
  },
  {
    name: "twitter:description",
    content:
      "Trouvez la pièce compatible avec votre véhicule. Recherche par véhicule, référence OE ou Type Mine. Grandes marques, livraison rapide.",
  },
  {
    name: "twitter:image",
    content: "https://www.automecanik.com/logo-og.webp",
  },
  {
    name: "twitter:image:alt",
    content: "AutoMecanik - Pièces auto neuves compatibles toutes marques",
  },
  { name: "robots", content: "index, follow" },
  { name: "googlebot", content: "index, follow" },
];

// ─── Loader (Phase 1 perf: split above-fold / below-fold) ─
// Above-fold: families via lightweight homepage-families → awaited (blocks SSR)
// Below-fold: brands, equipementiers, blog via homepage-below-fold → REAL deferred streaming
//
// Layer 2 perf: families + below-fold come from NestJS DI (no HTTP loopback).
// FAQ stays on internal HTTP because FaqService isn't exported by SupportModule
// — separate scope, deferred so non-blocking anyway.
// Budget temps (ms) des données différées below-fold de la home. Doit rester
// < ABORT_DELAY (5 s, entry.server.tsx) : sur le chemin bot (onAllReady), React
// attend les frontières <Await> belowFold/faqs avant d'émettre le HTML ; un fetch
// non borné les ferait dépasser la fenêtre d'abort → tout le rendu bot avorte.
// Même classe que PR #979 (cascade blog).
const HOME_DEFER_BUDGET_MS = 3000;

export async function loader({ request, context }: LoaderFunctionArgs) {
  // Public homepage capabilities — actor-bound port, no HTTP loopback. The port
  // is always injected per request; `getRemixApplicationPort` is synchronous.
  const port = getRemixApplicationPort(context);

  // Below-fold: direct service call wrapped in a Promise so Remix can
  // still defer-stream it via <Await>. The await is captured *inside* the
  // Promise chain — the loader proceeds without blocking.
  const belowFoldEmpty = {
    brands: [] as BrandItem[],
    equipementiers: [] as Array<{ name: string; logo?: string }>,
    blogArticles: [] as any[],
  };
  // Les familles sont lues une fois : elles servent au catalogue et donnent leur
  // image aux articles de conseils (toutes les gammes, pas seulement l'aperçu).
  const familiesRawPromise = Promise.resolve().then(() =>
    port.getHomepageFamilies(),
  );
  const belowFoldPromise = Promise.race([
    Promise.resolve(port.getHomepageBelowFold()),
    // Deadline : si le service DI dépasse le budget, on RÉSOUT le fallback vide
    // (jamais un reject) → la frontière <Await> bot se résout avant l'abort.
    new Promise<null>((resolve) =>
      setTimeout(() => resolve(null), HOME_DEFER_BUDGET_MS),
    ),
  ])
    // Hors du délai : le loader attend déjà les familles avant de répondre. Des
    // familles lentes ne vident donc pas un bas de page reçu à temps.
    .then(async (data) =>
      data
        ? mapBelowFoldData(data, await familiesRawPromise.catch(() => null))
        : belowFoldEmpty,
    )
    .catch(() => belowFoldEmpty);

  // FAQ: kept on HTTP (FaqService not exported by SupportModule yet).
  // Borné par une deadline partagée (< ABORT_DELAY) — le .catch rend [].
  const faqPromise = fetch(
    getInternalApiUrl("/api/support/faq?status=published&limit=5"),
    { signal: AbortSignal.timeout(HOME_DEFER_BUDGET_MS) },
  )
    .then((res) => (res.ok ? res.json() : null))
    .then(
      (data) =>
        (data?.faqs || []) as Array<{
          id: string;
          question: string;
          answer: string;
        }>,
    )
    .catch(() => [] as Array<{ id: string; question: string; answer: string }>);

  // Les marques du sélecteur et les familles se chargent en parallèle.
  const vehicleBrands = getSelectorBrands();
  try {
    const familiesRaw = await familiesRawPromise;
    const families = mapFamiliesFromSplit(familiesRaw);

    return {
      families,
      vehicleBrands: await vehicleBrands,
      belowFold: belowFoldPromise,
      faqs: faqPromise,
    };
  } catch (err) {
    logger.error("[homepage-families] Service call failed:", {
      error: err instanceof Error ? err.message : String(err),
    });
    return data(
      {
        families: [] as SlimFamily[],
        vehicleBrands: await vehicleBrands,
        belowFold: belowFoldPromise,
        faqs: faqPromise,
      },
      {
        headers: {
          "Cache-Control": "no-store",
          "X-Robots-Tag": "noindex, follow",
        },
      },
    );
  }
}

export const headers = buildCacheHeaders(
  "public, max-age=300, stale-while-revalidate=3600",
);

// ─── Skeleton placeholders for below-fold sections ──────
function BrandsGridSkeleton() {
  return (
    <div className="py-8 px-4">
      <div className="h-8 w-48 bg-slate-200 rounded animate-pulse mx-auto mb-6" />
      <div className="grid grid-cols-3 sm:grid-cols-4 md:grid-cols-6 gap-3 max-w-6xl mx-auto">
        {Array.from({ length: 12 }).map((_, i) => (
          <div
            key={i}
            className="rounded-2xl border border-slate-200 bg-white p-2 pb-3"
          >
            <div className="h-[80px] bg-slate-100 rounded-xl animate-pulse" />
            <div className="h-3 w-16 bg-slate-100 rounded animate-pulse mt-2 mx-auto" />
          </div>
        ))}
      </div>
    </div>
  );
}

// ─── Page Component ──────────────────────────────────────
export default function Homepage() {
  const loaderData = useLoaderData<typeof loader>();

  // Above-fold: families are synchronous (slim, 3 gammes each)
  const catalogFamilies = mapFamiliesToCatalog(loaderData.families);

  return (
    <div className="min-h-screen bg-neutral-50 font-body pb-20 lg:pb-0">
      <HomepageJsonLd />
      <HeroSection
        vehicleBrands={loaderData.vehicleBrands}
        families={catalogFamilies}
      />
      <CatalogueSection families={catalogFamilies} />

      {/* Below-fold: streamed via defer() */}
      <Suspense fallback={<BrandsGridSkeleton />}>
        <Await
          resolve={loaderData.belowFold}
          errorElement={<BrandsGridSkeleton />}
        >
          {(belowFold: {
            brands: BrandItem[];
            equipementiers: Array<{ name: string; logo?: string }>;
            blogArticles: any[];
          }) => {
            const brandsList = mapBrandsWithFallback(belowFold.brands);
            const blogList = mapBlogArticles(belowFold.blogArticles);
            return (
              <>
                <BrandsGrid
                  brands={brandsList}
                  equipementiers={belowFold.equipementiers}
                />
                <BlogCarousel articles={blogList} />
              </>
            );
          }}
        </Await>
      </Suspense>

      <BeforeOrderSection />
      <FaqSection faqsPromise={loaderData.faqs} />
      <LazyFooter />
    </div>
  );
}
