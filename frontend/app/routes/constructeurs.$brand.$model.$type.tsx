// 🚗 Page détail véhicule - Logique métier PHP intégrée
//
// Rôle SEO : R8_VEHICLE — fiche véhicule (identité, motorisations, repères entretien).
// No-cart par canon. Handoff vers R1 (gamme) / R2 (achat). Voir
// .spec/00-canon/role-matrix.md §R8 et @repo/seo-roles forbidden-overlap.ts.

import {
  ChevronDown,
  ChevronUp,
  Copy,
  HeadphonesIcon,
  Info,
} from "lucide-react";
import { useState } from "react";
import {
  redirect,
  type LinksFunction,
  type LoaderFunctionArgs,
  type MetaFunction,
  type ShouldRevalidateFunctionArgs,
  useLoaderData,
  isRouteErrorResponse,
  useRouteError,
} from "react-router";

// SEO Page Role (Phase 5 - Quasi-Incopiable)
import brandColorsStyles from "~/styles/brand-colors.css?url";
import { getInternalApiUrl } from "~/utils/internal-api.server";
import { logger } from "~/utils/logger";
import { PageRole, createPageRoleMeta } from "~/utils/page-role.types";
import { ErrorGeneric } from "../components/errors";
import { ModelContentV1Display } from "../components/model";
import { HtmlContent } from "../components/seo/HtmlContent";
import {
  BreadcrumbSection,
  generateVehicleSchema,
  HeroSection,
  R8EnrichedSection,
  SeoIntroSection,
  transformRpcToLoaderData,
  TrustSection,
  type LoaderData,
} from "../components/vehicle/r8";
import { VehicleCatalogue } from "../components/vehicle/r8/sections/VehicleCatalogue";

import { buildCacheHeaders } from "../utils/cache-control";
import { isValidImagePath } from "../utils/image-optimizer";
import { detectMalformedSegment } from "../utils/pieces-route.utils";
import { normalizeTypeAlias } from "../utils/url-builder.utils";
import { resolveVehiclePageError } from "../utils/vehicle-page-status";
// 🔒 Propagate the loader / error-thrown X-Robots-Tag + Cache-Control to the
// document response. Without a route-level `headers` export, Remix v2 falls back
// to root.tsx `headers()` and DROPS the seoError() `noindex` on 404/410/503 — the
// SeoHeadersInterceptor default then leaks onto the error page (live: 404 vehicle
// shipped no X-Robots-Tag at all). `buildCacheHeaders` (shared with /pieces) reads
// errorHeaders first; success keeps the historical `private, max-age=60` (no
// caching-behaviour change).
export const headers = buildCacheHeaders("private, max-age=60");

/**
 * Handle export pour propager le rôle SEO au root Layout
 */
export const handle = {
  compactVehicleHeader: true,
  pageRole: createPageRoleMeta(PageRole.R8_VEHICLE, {
    clusterId: "constructeurs",
  }),
};

export const links: LinksFunction = () => [
  { rel: "stylesheet", href: brandColorsStyles },
];

// 🔄 Cache mémoire simple pour éviter les rechargements inutiles
const loaderCache = new Map<string, { data: LoaderData; timestamp: number }>();
const CACHE_TTL = 60000; // 1 minute

// 📡 INC-2026-007 — Comble le blindspot __error_logs : notifie le backend
// avant chaque throw 503 du loader. Fire-and-forget, jamais bloquant.
async function notify503ToErrorLog(
  url: string,
  subject: string,
  message: string,
  metadata?: Record<string, unknown>,
): Promise<void> {
  const internalKey = process.env.INTERNAL_API_KEY;
  if (!internalKey) return;

  try {
    await fetch(`${getInternalApiUrl("")}/api/internal/error-log`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "X-Internal-Key": internalKey,
      },
      body: JSON.stringify({
        status: 503,
        url,
        subject,
        message,
        metadata,
      }),
      signal: AbortSignal.timeout(500), // ne jamais bloquer le loader
    }).catch(() => {});
  } catch {
    // best-effort, jamais bloquant
  }
}

// Types, transform, schema, constants moved to components/vehicle/r8/
// - r8.types.ts        : VehicleData, CatalogFamily, PopularPart, SEOData, R8Block, R8Content, LoaderData
// - r8-transform.ts    : transformRpcToLoaderData (RPC → LoaderData, pure)
// - r8-schema.ts       : generateVehicleSchema (Car + BreadcrumbList JSON-LD)
// - r8-constants.ts    : FAMILY_MICRO_DESCRIPTIONS

// ⚡ Contrôle de revalidation pour éviter les rechargements inutiles
export function shouldRevalidate({
  currentUrl,
  nextUrl,
  formMethod,
  defaultShouldRevalidate: _defaultShouldRevalidate,
}: ShouldRevalidateFunctionArgs) {
  // Ne recharger que si l'URL change vraiment ou si c'est une soumission de formulaire
  if (formMethod && formMethod !== "GET") {
    return true;
  }

  // Ne recharger que si les paramètres de route changent
  return currentUrl.pathname !== nextUrl.pathname;
}

/**
 * Build an error Response for the R8 vehicle page. Every non-200 carries an explicit
 * X-Robots-Tag so a crawler never indexes an error page — the SeoHeadersInterceptor
 * delegates robots ownership for /constructeurs/ to this route (like /pieces).
 *
 * Cache-Control is status-aware so we never long-cache a *recoverable* state:
 *  - 503 → transient: no-cache + Retry-After.
 *  - 404 → "vehicle not displayable right now" can flip back to displayable when
 *          `type_display='1'` returns → short TTL (5 min) so recovery shows up fast.
 *  - 410 → permanent gone (legacy URL without id) → long TTL.
 *  - 400 → malformed request → no-cache.
 */
function seoError(
  status: 400 | 404 | 410 | 503,
  body: string,
  robots = "noindex, follow",
): Response {
  const headers: Record<string, string> = { "X-Robots-Tag": robots };
  if (status === 503) {
    headers["Retry-After"] = "300";
    headers["Cache-Control"] = "no-cache";
  } else if (status === 404) {
    headers["Cache-Control"] = "public, max-age=300";
  } else if (status === 410) {
    headers["Cache-Control"] = "public, max-age=86400";
  } else {
    headers["Cache-Control"] = "no-cache";
  }
  return new Response(body, { status, headers });
}

// 🚀 Loader optimisé avec RPC (remplace 4 appels API → 1 seul)
export async function loader({ params }: LoaderFunctionArgs) {
  // 🔍 Vérifier le cache mémoire d'abord
  const cacheKey = `${params.brand}-${params.model}-${params.type}`;
  const cached = loaderCache.get(cacheKey);
  if (cached && Date.now() - cached.timestamp < CACHE_TTL) {
    logger.log("✅ [CACHE HIT] Données véhicule en cache:", cacheKey);
    return cached.data as unknown as Record<string, unknown>;
  }

  logger.log("🚀 [RPC] Vehicle detail loader avec params:", params);

  // Validation des paramètres
  const { brand, model, type } = params;

  if (!brand || !model || !type) {
    logger.error("❌ Paramètres manquants:", { brand, model, type });
    throw seoError(400, "Paramètres manquants");
  }

  // 🛑 SEO: URLs legacy sans ID (ex: /constructeurs/mazda/mazda-6/...) → 410 Gone
  // L'ancien 301 redirige vers /constructeurs/mazda.html qui retourne 404 (regex ID échoue)
  // 410 dit à Google "cette URL n'existe plus" → désindexation propre
  if (!brand.includes("-") || !model.includes("-")) {
    logger.log("🛑 [410] Format legacy sans ID, URL obsolète:", {
      brand,
      model,
      type,
    });
    throw seoError(410, "URL obsolète - format sans identifiant");
  }

  // 🛑 SEO: URLs mal formées (null, ID répété, espaces, accents) → 404
  // Économise l'appel RPC pour ~2k URLs historiques constructeurs
  const malformedReason = detectMalformedSegment(brand, model, type);
  if (malformedReason) {
    logger.log(
      `🚫 [404] URL constructeur mal formée (${malformedReason}): ${brand}/${model}/${type}`,
    );
    throw new Response(JSON.stringify({ reason: malformedReason }), {
      status: 404,
      headers: {
        "Content-Type": "application/json",
        "X-Robots-Tag": "noindex, follow",
        "Cache-Control": "public, max-age=86400",
      },
    });
  }

  // Parsing du type_id
  const typeWithoutHtml = type.replace(".html", "");
  const typeParts = typeWithoutHtml.split("-");
  const type_id = parseInt(typeParts[typeParts.length - 1]) || 0;

  const baseUrl = getInternalApiUrl("");

  // ── Redirect 301 : ancien type_id TecDoc (>= 100K) → nouveau massdoc ──
  if (type_id >= 100000) {
    try {
      const remapRes = await fetch(
        `${baseUrl}/api/vehicles/types/${type_id}/resolve-remap`,
        {
          headers: { "internal-call": "true" },
          signal: AbortSignal.timeout(3000),
        },
      );
      if (remapRes.ok) {
        const remap = await remapRes.json();
        if (remap.found) {
          logger.log(
            `🔄 [REMAP 301] type_id ${type_id} → ${remap.canonicalUrl}`,
          );
          return redirect(remap.canonicalUrl, 301);
        }
      }
    } catch {
      // Fallback : continue vers le flux normal → 410 naturel
    }
  }

  // ========================================
  // 🚀 APPEL RPC OPTIMISÉ (1 seul appel au lieu de 4)
  // ========================================
  logger.log(`⚡ [RPC] Appel page-data-rpc pour type_id=${type_id}`);

  let rpcResponse: Response | undefined;
  let rpcResult: any;

  try {
    rpcResponse = await fetch(
      `${baseUrl}/api/vehicles/types/${type_id}/page-data-rpc`,
      {
        headers: { "internal-call": "true" },
        signal: AbortSignal.timeout(10000), // 10s timeout (augmenté de 5s pour fiabilité)
      },
    );
    if (rpcResponse.ok) {
      rpcResult = await rpcResponse.json();
    }
  } catch (error) {
    // Re-throw already-formatted Response errors.
    if (error instanceof Response) {
      throw error;
    }
    // Timeout / network error happen before a response exists → genuine transient → 503.
    const isTimeout =
      error instanceof Error &&
      (error.name === "AbortError" || error.name === "TimeoutError");
    const code = isTimeout
      ? "LOADER_503_RPC_TIMEOUT"
      : "LOADER_503_RPC_FETCH_ERROR";
    logger.error(
      `${isTimeout ? "⏱️" : "❌"} [RPC] ${code} type_id=${type_id}:`,
      error,
    );
    await notify503ToErrorLog(
      `/constructeurs/${brand}/${model}/${type}`,
      code,
      `Backend page-data-rpc ${isTimeout ? "timeout (10s)" : "fetch failed"} for type_id=${type_id}: ${error instanceof Error ? error.message : String(error)}`,
      { type_id, error_name: error instanceof Error ? error.name : "unknown" },
    );
    throw seoError(503, "Service temporairement indisponible", "noindex");
  }

  // ── HTTP verdict (single source of truth: vehicle-page-status.ts) ──
  // A deterministic "vehicle not found / not displayable" (type_display != '1') is a 404,
  // NOT a 503 — 503 made Google retry forever and flag the site for "Erreur serveur (5xx)".
  const verdict = resolveVehiclePageError(
    rpcResponse?.ok ?? false,
    rpcResponse?.status ?? 0,
    rpcResult ?? null,
  );
  if (verdict) {
    if (verdict.isServerError) {
      // Genuine transient failure → 503 + observability alert (crawlers retry).
      logger.error(
        `❌ [RPC] ${verdict.code} type_id=${type_id} (backend HTTP ${rpcResponse?.status ?? "n/a"})`,
        rpcResult,
      );
      await notify503ToErrorLog(
        `/constructeurs/${brand}/${model}/${type}`,
        `LOADER_503_${verdict.code}`,
        `page-data-rpc ${verdict.code} for type_id=${type_id} (backend HTTP ${rpcResponse?.status ?? "n/a"})`,
        { type_id, backend_status: rpcResponse?.status ?? null },
      );
    } else {
      // Expected not-found / gone → NOT an error: don't pollute the 503 alert log.
      logger.log(
        `🔁 [${verdict.status}] ${verdict.code} type_id=${type_id} (déterministe, ex-503 avant fix GSC 5xx)`,
      );
    }
    const message =
      verdict.status === 503
        ? "Service temporairement indisponible"
        : verdict.status === 410
          ? "Véhicule supprimé du catalogue"
          : "Véhicule non trouvé";
    throw seoError(verdict.status, message, verdict.robots);
  }

  logger.log(
    `✅ [RPC] Données reçues en ${rpcResult._performance?.totalTime?.toFixed(0) || "N/A"}ms`,
  );

  // ========================================
  // 🔄 CANONICALIZATION: 301 redirect si URL non-canonique
  // Vérifie les 3 segments (brand, model, type) contre les alias DB
  // ========================================
  const v = rpcResult.data.vehicle;
  const canonicalBrand = `${v.marque_alias}-${v.marque_id}`;
  const canonicalModel = `${v.modele_alias}-${v.modele_id}`;
  const canonicalTypeAlias = normalizeTypeAlias(v.type_alias, v.type_name);
  const canonicalType = `${canonicalTypeAlias}-${type_id}`;

  if (
    brand !== canonicalBrand ||
    model !== canonicalModel ||
    typeWithoutHtml !== canonicalType
  ) {
    const canonicalUrl = `/constructeurs/${canonicalBrand}/${canonicalModel}/${canonicalType}.html`;
    logger.log(`🔄 [301] Full canonical redirect → ${canonicalUrl}`);
    return redirect(canonicalUrl, 301);
  }

  // ========================================
  // 🔄 TRANSFORMATION RPC → LoaderData
  // ========================================
  let loaderData: ReturnType<typeof transformRpcToLoaderData>;
  try {
    loaderData = transformRpcToLoaderData(rpcResult.data, {
      brand,
      model,
      type,
    });
  } catch (transformErr) {
    logger.error(
      `💥 [LOADER] transformRpcToLoaderData failed for type_id=${type_id}:`,
      transformErr instanceof Error ? transformErr.message : transformErr,
    );
    await notify503ToErrorLog(
      `/constructeurs/${brand}/${model}/${type}`,
      "LOADER_503_TRANSFORM_CRASH",
      `transformRpcToLoaderData threw for type_id=${type_id}: ${transformErr instanceof Error ? transformErr.message : String(transformErr)}`,
      { type_id },
    );
    throw seoError(503, "Service temporairement indisponible");
  }

  // Mettre en cache mémoire
  loaderCache.set(cacheKey, {
    data: loaderData,
    timestamp: Date.now(),
  });

  // Nettoyer les vieux caches (garder max 50 entrées)
  if (loaderCache.size > 50) {
    const oldestKey = Array.from(loaderCache.keys())[0];
    loaderCache.delete(oldestKey);
  }

  logger.log("✅ [RPC] Données générées:", {
    vehicle: `${loaderData.vehicle.marque_name} ${loaderData.vehicle.modele_name}`,
    families: loaderData.catalogFamilies.length,
    parts: loaderData.popularParts.length,
  });

  return loaderData as unknown as Record<string, unknown>;
}

// 🎯 Meta function avec SEO optimisé (logique PHP)
export const meta: MetaFunction<typeof loader> = ({ loaderData: rawData }) => {
  const data = rawData as LoaderData | undefined;
  if (!data) {
    return [
      { title: "Page non trouvée" },
      { name: "robots", content: "noindex, nofollow" },
    ];
  }

  // R8 enriched meta override (only if indexed R8 content exists)
  const seoTitle = data.r8Content?.metaTitle || data.seo.title;
  const seoDescription =
    data.r8Content?.metaDescription || data.seo.description;

  const result: Record<string, unknown>[] = [
    { title: seoTitle },
    { name: "description", content: seoDescription },
    { name: "keywords", content: data.seo.keywords },
    { name: "robots", content: data.seo.robots },
    { tagName: "link", rel: "canonical", href: data.seo.canonical },
    { property: "og:title", content: seoTitle },
    { property: "og:description", content: seoDescription },
    { property: "og:url", content: data.seo.canonical },
    { property: "og:type", content: "website" },
    {
      property: "og:image",
      content: "https://www.automecanik.com/images/og/selection.webp",
    },
    { property: "og:image:width", content: "1200" },
    { property: "og:image:height", content: "630" },
    { name: "twitter:card", content: "summary_large_image" },
    {
      name: "twitter:image",
      content: "https://www.automecanik.com/images/og/selection.webp",
    },
    // 🚗 JSON-LD @graph: Car + BreadcrumbList pour rich snippets Google
    {
      "script:ld+json": generateVehicleSchema(data.vehicle, data.breadcrumb),
    },
  ];

  // ✅ Migration /img/* : Preload via proxy Caddy
  if (isValidImagePath(data.vehicle?.modele_pic)) {
    result.push({
      tagName: "link",
      rel: "preload",
      as: "image",
      href: `/img/uploads/constructeurs-automobiles/marques-modeles/${data.vehicle.marque_alias}/${data.vehicle.modele_pic}`,
    });
  }

  return result;
};
export default function VehicleDetailPage() {
  const data = useLoaderData<LoaderData>();
  return <VehicleContent key={data.vehicle.type_id} data={data} />;
}
function VehicleContent({ data }: { data: LoaderData }) {
  const [openFaqIndex, setOpenFaqIndex] = useState<number | null>(null);
  const {
    vehicle,
    catalogFamilies,
    seo,
    breadcrumb,
    modelContentV1,
    r8Content,
  } = data;
  // Le producteur R8 fournit une introduction puis des paires "**question**\nréponse".
  // Une introduction ou une FAQ absente ne doit pas créer de contenu de secours.
  const r8FaqBlock = r8Content?.blocks.find((b) => b.type === "dedicated_faq");
  const r8FaqParsed: Array<{ question: string; answer: string }> = [];
  if (r8FaqBlock?.renderedText) {
    const paragraphs = r8FaqBlock.renderedText
      .replace(/\r\n/g, "\n")
      .split(/\n\s*\n/);
    for (const pair of paragraphs) {
      const lines = pair.trim().split("\n");
      const question = lines[0]
        ?.trim()
        .match(/^\*\*(.+?)\*\*$/)?.[1]
        .trim();
      const answer = lines
        .slice(1)
        .map((line) => line.trim())
        .join(" ")
        .trim();
      if (question && answer) r8FaqParsed.push({ question, answer });
    }
  }
  const faqItems = r8FaqParsed.length >= 2 ? r8FaqParsed : [];
  const hasR8Block = (type: string) =>
    r8Content?.blocks.some((b) => b.type === type) ?? false;

  return (
    <div
      className="min-h-screen bg-gray-50"
      data-brand={vehicle.marque_alias?.toLowerCase()}
    >
      <div className="[&_nav]:py-1.5 [&_nav>div]:max-w-[1152px]">
        <BreadcrumbSection vehicle={vehicle} breadcrumb={breadcrumb} />
      </div>
      <div className="bg-slate-50 px-3 md:px-6 pt-1.5 md:pt-3">
        <HeroSection vehicle={vehicle} />
        <VehicleCatalogue vehicle={vehicle} families={catalogFamilies} />
      </div>
      <section
        id="fiche"
        data-section="S_IDENTITY"
        className="scroll-mt-28 bg-white border-b"
      >
        <div className="max-w-[1120px] mx-auto px-4 py-6">
          <div>
            <div className="w-full min-w-0 flex-1">
              <div data-section="S_SAFE_TABLE">
                <div className="bg-white rounded-2xl border border-gray-200 shadow-sm overflow-hidden">
                  <div className="bg-gradient-to-r from-gray-800 to-gray-900 text-white p-4">
                    <div className="flex items-center gap-3">
                      <div className="p-2 bg-white/10 rounded-lg">
                        <Info size={24} />
                      </div>
                      <div>
                        <h2 className="text-xl font-bold">Fiche technique</h2>
                        <p className="text-gray-300 text-sm">
                          {vehicle.marque_name} {vehicle.modele_name}{" "}
                          {vehicle.type_name}
                        </p>
                      </div>
                    </div>
                  </div>
                  <div className="p-4">
                    <table className="w-full table-fixed break-words text-sm">
                      <tbody className="divide-y divide-gray-100">
                        <tr>
                          <td className="py-2 pr-4 font-medium text-gray-500 w-2/5">
                            Motorisation
                          </td>
                          <td className="py-2 font-semibold text-gray-900">
                            {vehicle.type_name}
                          </td>
                        </tr>
                        <tr>
                          <td className="py-2 pr-4 font-medium text-gray-500">
                            Puissance
                          </td>
                          <td className="py-2 font-semibold text-gray-900">
                            {vehicle.type_power_ps} ch
                          </td>
                        </tr>
                        <tr>
                          <td className="py-2 pr-4 font-medium text-gray-500">
                            Carburant
                          </td>
                          <td className="py-2 font-semibold text-gray-900">
                            {vehicle.type_fuel || "Non spécifié"}
                          </td>
                        </tr>
                        <tr>
                          <td className="py-2 pr-4 font-medium text-gray-500">
                            Carrosserie
                          </td>
                          <td className="py-2 font-semibold text-gray-900">
                            {vehicle.type_body || "Non spécifié"}
                          </td>
                        </tr>
                        <tr>
                          <td className="py-2 pr-4 font-medium text-gray-500">
                            Période
                          </td>
                          <td className="py-2 font-semibold text-gray-900">
                            {vehicle.type_year_from} -{" "}
                            {vehicle.type_year_to || "aujourd'hui"}
                          </td>
                        </tr>
                      </tbody>
                    </table>
                    {(vehicle.motor_codes_formatted ||
                      vehicle.cnit_codes_formatted) && (
                      <details className="border-t">
                        <summary className="cursor-pointer py-3 font-semibold text-blue-900">
                          Codes et références du véhicule
                        </summary>
                        <table className="w-full table-fixed text-sm">
                          <tbody>
                            {vehicle.motor_codes_formatted && (
                              <tr>
                                <td className="py-2 pr-4 font-medium text-gray-500">
                                  Code moteur
                                </td>
                                <td className="py-2 font-semibold text-gray-900 break-words">
                                  {vehicle.motor_codes_formatted}
                                </td>
                              </tr>
                            )}
                            {vehicle.cnit_codes_formatted && (
                              <tr>
                                <td className="py-2 pr-4 font-medium text-gray-500">
                                  Références d’identification
                                </td>
                                <td className="py-2 font-semibold text-gray-900 flex items-center gap-2">
                                  <span className="break-words min-w-0">
                                    {vehicle.cnit_codes_formatted}
                                  </span>
                                  <button
                                    onClick={() => {
                                      navigator.clipboard.writeText(
                                        vehicle.cnit_codes_formatted ?? "",
                                      );
                                    }}
                                    aria-label="Copier les références"
                                    className="p-3 hover:bg-gray-100 rounded transition-colors"
                                    title="Copier"
                                  >
                                    <Copy size={14} className="text-gray-400" />
                                  </button>
                                </td>
                              </tr>
                            )}
                          </tbody>
                        </table>
                      </details>
                    )}{" "}
                  </div>
                  {/* R8 technical_specs overlay (RAG motorisations) */}
                  {r8Content?.blocks
                    .filter((b) => b.type === "technical_specs")
                    .map((block) => (
                      <div
                        key={block.id}
                        className="p-6 border-t border-gray-200 bg-gray-50"
                      >
                        <h3 className="font-semibold text-gray-900 mb-2">
                          {block.title}
                        </h3>
                        <div className="prose prose-sm max-w-none text-gray-700">
                          <HtmlContent
                            html={block.renderedText}
                            trackLinks={true}
                          />
                        </div>
                      </div>
                    ))}
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>
      <div className="max-w-7xl mx-auto px-4 py-6">
        {(hasR8Block("vehicle_identity") || hasR8Block("selection_help")) && (
          <SeoIntroSection r8Content={r8Content} seo={seo} />
        )}
        {r8Content && hasR8Block("maintenance_context") && (
          <R8EnrichedSection
            r8Content={{
              ...r8Content,
              blocks: r8Content.blocks.filter(
                (b) => b.type === "maintenance_context",
              ),
            }}
          />
        )}
        {/* FAQ éditoriale : même contenu visible et structuré, sans fallback. */}
        {faqItems.length > 0 && (
          <div className="mb-12" data-section="S_FAQ">
            <div className="bg-white rounded-2xl border border-gray-200 shadow-sm overflow-hidden">
              <div className="p-6 border-b border-gray-100">
                <div className="flex items-center gap-3">
                  <div className="p-2 rounded-lg bg-brand">
                    <HeadphonesIcon size={24} className="text-white" />
                  </div>
                  <div>
                    <h2 className="text-xl font-bold text-gray-900">
                      Questions fréquentes
                    </h2>
                    <p className="text-gray-500 text-sm">
                      Tout savoir sur les pièces pour votre{" "}
                      {vehicle.modele_name}
                    </p>
                  </div>
                </div>
              </div>

              {/* FAQ Schema.org JSON-LD */}
              <script
                type="application/ld+json"
                dangerouslySetInnerHTML={{
                  __html: JSON.stringify({
                    "@context": "https://schema.org",
                    "@type": "FAQPage",
                    mainEntity: faqItems.map((item) => ({
                      "@type": "Question",
                      name: item.question,
                      acceptedAnswer: {
                        "@type": "Answer",
                        text: item.answer,
                      },
                    })),
                  }).replace(/</g, "\\u003c"),
                }}
              />

              <div className="divide-y divide-gray-100">
                {faqItems.map((item, index) => (
                  <div key={index} className="group">
                    <button
                      aria-expanded={openFaqIndex === index}
                      onClick={() =>
                        setOpenFaqIndex(openFaqIndex === index ? null : index)
                      }
                      className="w-full flex items-center justify-between p-5 text-left hover:bg-gray-50 transition-colors"
                    >
                      <span className="font-medium text-gray-900 pr-4">
                        {item.question}
                      </span>
                      <div
                        className={`shrink-0 p-1 rounded-full ${openFaqIndex === index ? "bg-brand" : "bg-gray-200"}`}
                      >
                        {openFaqIndex === index ? (
                          <ChevronUp size={18} className="text-white" />
                        ) : (
                          <ChevronDown size={18} className="text-gray-500" />
                        )}
                      </div>
                    </button>
                    {openFaqIndex === index && (
                      <div className="px-5 pb-5 text-gray-600 animate-in slide-in-from-top-2 duration-200">
                        <div className="pl-4 border-brand">{item.answer}</div>
                      </div>
                    )}
                  </div>
                ))}
              </div>
            </div>
          </div>
        )}
        {/* 📚 Contenu V1 - Guide encyclopédique du modèle (APRÈS catalogue et FAQ) */}
        {modelContentV1 && (
          <div className="mb-12">
            <ModelContentV1Display
              content={modelContentV1}
              collapsedByDefault={false}
            />
          </div>
        )}

        <TrustSection />

        {/* 🔗 CTA retour hub marque R7 (maillage R8→R7) */}
        <div className="mt-8 text-center">
          <a
            href={`/constructeurs/${vehicle.marque_alias}-${vehicle.marque_id}.html`}
            className="inline-flex items-center gap-2 px-6 py-3 bg-gray-100 hover:bg-gray-200 rounded-xl text-gray-700 font-medium transition-colors"
          >
            Voir toutes les pièces {breadcrumb.brand}
            <span aria-hidden="true">&rarr;</span>
          </a>
        </div>
      </div>
    </div>
  );
}

// 🔥 Error Boundary pour capturer les erreurs de rendu
export function ErrorBoundary() {
  const error = useRouteError();

  // Handle 410/404
  if (
    isRouteErrorResponse(error) &&
    (error.status === 410 || error.status === 404)
  ) {
    return (
      <ErrorGeneric
        status={error.status}
        message={error.statusText || error.data?.message}
      />
    );
  }

  // Generic error for other cases
  logger.error("ERROR BOUNDARY:", error);
  if (isRouteErrorResponse(error)) {
    return <ErrorGeneric status={error.status} message={error.statusText} />;
  }

  return <ErrorGeneric />;
}
