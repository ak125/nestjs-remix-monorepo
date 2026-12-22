/**
 * Loader server-only pour la route R2 Produit
 * /pieces/:gamme/:marque/:modele/:type.html
 *
 * Extrait de la route pour reduire le fichier principal a un thin orchestrator.
 */

import { enrichTypeNameForHeadings } from "@repo/seo-types";
import { redirect, type LoaderFunctionArgs, data } from "react-router";
import { type NoProductsData } from "~/components/pieces/NoProductsAlternatives";
import { type FiltersData } from "~/components/pieces/PiecesFilterSidebar";
import { fetchRmPageV2 } from "~/services/api/rm-api.service";
import { ApiError } from "~/services/common/errors";
import {
  fetchBlogArticleWithRelated,
  fetchSeoSwitches,
} from "~/services/pieces/pieces-route.service";
import { fetchJsonOrNull } from "~/utils/fetch.utils";
import { getInternalApiUrl } from "~/utils/internal-api.server";
import { logger } from "~/utils/logger";
import {
  IdResolutionUnavailableError,
  LEGACY_TYPE_ID_MIN,
  resolveGammeId,
  resolveRemappedVehicle,
  resolveVehicleIds,
  type RemappedVehicle,
} from "~/utils/pieces-id-resolution.server";
import {
  buildCataloguePromise,
  findGammeThumbnail,
  type HierarchyData,
} from "~/utils/pieces-loader.utils";
import {
  detectMalformedSegment,
  parseUrlParam,
  validateVehicleIds,
} from "~/utils/pieces-route.utils";
import { mapRmV2ToLoaderData, isRmV2DataUsable } from "~/utils/rm-mapper";
import { loadCatalogGammeIds } from "~/utils/seo/catalog-gammes.server";
import {
  countSellableProducts,
  readR2SellableGateConfig,
  resolveR2Robots,
} from "~/utils/seo/r2-indexability";
import { stripHtmlForMeta } from "~/utils/seo-clean.utils";
import {
  buildTypeSlug,
  buildVoirAussiLinks,
  normalizeAlias,
} from "~/utils/url-builder.utils";

const INITIAL_PRODUCTS_LIMIT = 200;

// 📡 INC-2026-005 — Comble le blindspot __error_logs : notifie le backend avant
// chaque throw 503 du loader. Fire-and-forget, jamais bloquant (timeout 500ms).
// Pattern porté depuis frontend/app/routes/constructeurs.$brand.$model.$type.tsx
// (INC-2026-007) — voir feedback_no_new_patterns_for_isolated_bugs.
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
      signal: AbortSignal.timeout(500),
    }).catch(() => {});
  } catch {
    // best-effort, jamais bloquant
  }
}

/**
 * API de résolution indisponible : une panne n'est pas la preuve que la page
 * n'existe pas. 503 non mis en cache, jamais un 404/410 (désindexation) ni une
 * redirection.
 */
export async function resolutionUnavailableResponse(
  pathname: string,
  err: IdResolutionUnavailableError,
): Promise<Response> {
  logger.error(
    `❌ [LOADER] ID resolution unavailable for ${pathname}:`,
    err.message,
  );
  await notify503ToErrorLog(
    pathname,
    "LOADER_503_ID_RESOLUTION_UNAVAILABLE",
    err.message,
    { target: err.target },
  );
  return new Response("Service temporairement indisponible", {
    status: 503,
    headers: {
      "Retry-After": "300",
      "Cache-Control": "no-store, must-revalidate",
    },
  });
}

/** Lecture du catalogue en panne : 503 non mis en cache, même politique. */
const catalogueUnavailableResponse = () =>
  new Response("Service temporairement indisponible", {
    status: 503,
    headers: {
      "Retry-After": "300",
      "Cache-Control": "no-store, must-revalidate",
    },
  });

type RmPageV2Result = Awaited<ReturnType<typeof fetchRmPageV2>>;

type CatalogueRead =
  | { absentFromCatalogue: false; response: RmPageV2Result }
  | { absentFromCatalogue: true; response: null };

/**
 * Lecture page-v2 d'une gamme pour une motorisation, réduite à ses deux issues
 * exploitables : un résultat cohérent, ou une combinaison absente du catalogue.
 * Toute autre issue est une panne : 503 non mis en cache, signalé au journal
 * d'erreurs, jamais présentée comme un catalogue vide.
 */
async function settleCatalogueRead(
  pathname: string,
  read: Promise<RmPageV2Result>,
): Promise<CatalogueRead> {
  let response: RmPageV2Result;
  try {
    response = await read;
  } catch (err) {
    // Contrat page-v2 (#690) : 404 = combinaison gamme × véhicule absente du
    // catalogue (VEHICLE_NOT_FOUND / GAMME_NOT_FOUND). État permanent, pas une
    // panne : il suit la politique « 0 produit » de l'appelant, jamais un 503.
    if (err instanceof ApiError && err.status === 404) {
      logger.warn(
        `[RM V2] Combinaison absente du catalogue (404) pour ${pathname}`,
      );
      return { absentFromCatalogue: true, response: null };
    }
    logger.error(
      `❌ [RM V2] Failed:`,
      err instanceof Error ? err.message : err,
    );
    await notify503ToErrorLog(
      pathname,
      "LOADER_503_BACKEND_RPC_ERROR",
      `RM V2 fetch failed: ${err instanceof Error ? err.message : String(err)}`,
      { error_name: err instanceof Error ? err.name : "unknown" },
    );
    // A failed catalogue read is not evidence of zero products. Do not emit
    // an indexation decision or let the alternatives cache prolong the outage.
    throw catalogueUnavailableResponse();
  }

  // A 200 transport response may still carry an upstream error or an invalid
  // payload. Only a successful, coherent zero count is an empty catalogue.
  // Keep the existing usable-data predicate for positive results; a genuine
  // empty result may legitimately have validation.valid=false (no relations).
  if (
    !response ||
    response.success !== true ||
    !Number.isInteger(response.count) ||
    response.count < 0 ||
    !Array.isArray(response.products) ||
    (response.count === 0) !== (response.products.length === 0) ||
    (response.count > 0 && !isRmV2DataUsable(response, 1))
  ) {
    logger.error(`[RM V2] Invalid catalogue payload for ${pathname}`);
    await notify503ToErrorLog(
      pathname,
      "LOADER_503_RPC_INVALID_PAYLOAD",
      "RM V2 did not return a successful, coherent catalogue result",
    );
    throw catalogueUnavailableResponse();
  }
  return { absentFromCatalogue: false, response };
}

type R2PageData = ReturnType<typeof mapRmV2ToLoaderData>;

/**
 * Adresse canonique d'une page pièce + véhicule, calculée depuis les données
 * du Read Model (jamais depuis l'adresse demandée).
 */
function buildR2CanonicalPath(
  gamme: R2PageData["gamme"],
  vehicle: R2PageData["vehicle"],
): string {
  const correctGammeSlug = `${gamme.alias}-${gamme.id}`;
  const correctBrandSlug = `${vehicle.marqueAlias || normalizeAlias(vehicle.marque)}-${vehicle.marqueId}`;
  const correctModelSlug = `${vehicle.modeleAlias || normalizeAlias(vehicle.modele)}-${vehicle.modeleId}`;
  const correctTypeSlug = buildTypeSlug({
    type_alias: vehicle.typeAlias,
    type_name: vehicle.type,
    type_id: vehicle.typeId,
  });
  return `/pieces/${correctGammeSlug}/${correctBrandSlug}/${correctModelSlug}/${correctTypeSlug}.html`;
}

/**
 * Adresse canonique de la page pièce + véhicule qui sert des pièces pour cette
 * gamme et cette motorisation, ou `null` si aucune page n'en sert (combinaison
 * absente du catalogue, aucune pièce, gamme ou véhicule absents du résultat).
 *
 * Pour les anciennes adresses qui désignent cette page sans en avoir la forme
 * (route `pieces.$.tsx`) : mêmes lectures et mêmes règles que le loader de la
 * page — correspondance des anciens numéros, page-v2, adresse canonique — pour
 * qu'une redirection y arrive en un seul saut. Une panne lève le même 503 non
 * mis en cache que le loader, jamais `null`.
 */
export async function resolveServedR2Path(
  pathname: string,
  gammeId: number,
  typeId: number,
): Promise<string | null> {
  let servedTypeId = typeId;
  if (typeId >= LEGACY_TYPE_ID_MIN) {
    try {
      servedTypeId = (await resolveRemappedVehicle(typeId))?.typeId ?? typeId;
    } catch (remapErr) {
      if (remapErr instanceof IdResolutionUnavailableError) {
        throw await resolutionUnavailableResponse(pathname, remapErr);
      }
      throw remapErr;
    }
  }

  // Même lecture que la page (même limite) : son cache sert la page demandée
  // juste après la redirection.
  const { absentFromCatalogue, response } = await settleCatalogueRead(
    pathname,
    fetchRmPageV2(gammeId, servedTypeId, INITIAL_PRODUCTS_LIMIT),
  );
  if (
    absentFromCatalogue ||
    response.count === 0 ||
    !response.vehicleInfo ||
    !response.gamme
  ) {
    return null;
  }

  let canonicalPath: string;
  try {
    const page = mapRmV2ToLoaderData(response);
    canonicalPath = buildR2CanonicalPath(page.gamme, page.vehicle);
  } catch (mapErr) {
    logger.error(
      `❌ [LOADER] mapRmV2ToLoaderData failed for ${pathname}:`,
      mapErr instanceof Error ? mapErr.message : mapErr,
    );
    await notify503ToErrorLog(
      pathname,
      "LOADER_503_RPC_INVALID_PAYLOAD",
      `mapRmV2ToLoaderData failed: ${mapErr instanceof Error ? mapErr.message : String(mapErr)}`,
      { error_name: mapErr instanceof Error ? mapErr.name : "unknown" },
    );
    throw catalogueUnavailableResponse();
  }

  // Jamais de redirection vers une adresse que la page refuserait (segment
  // sans alias, segment en trop) : le catalogue est alors inexploitable.
  const segments = canonicalPath
    .slice("/pieces/".length, -".html".length)
    .split("/");
  if (segments.length !== 4 || detectMalformedSegment(...segments)) {
    logger.error(
      `[RM V2] Adresse canonique inutilisable pour ${pathname}: ${canonicalPath}`,
    );
    await notify503ToErrorLog(
      pathname,
      "LOADER_503_RPC_INVALID_PAYLOAD",
      "RM V2 returned a vehicle or gamme without a usable URL segment",
    );
    throw catalogueUnavailableResponse();
  }
  return canonicalPath;
}

export async function piecesVehicleLoader({
  params,
  request,
  url: documentUrl,
}: LoaderFunctionArgs) {
  const startTime = performance.now();
  // Durations overlap when work runs in parallel; do not sum these metrics.
  // This measures the critical loader path, not deferred work or SSR rendering.
  const timings: string[] = [];
  const timed = async <T>(name: string, work: () => Promise<T>): Promise<T> => {
    const start = performance.now();
    try {
      return await work();
    } finally {
      timings.push(`${name};dur=${(performance.now() - start).toFixed(1)}`);
    }
  };
  const serverTiming = () =>
    [
      ...timings,
      `r2_loader;dur=${(performance.now() - startTime).toFixed(1)}`,
    ].join(", ");

  // Debug URL complete
  const url = new URL(request.url);
  logger.log("📍 [LOADER] URL complète:", url.pathname);

  // 1. Parse des parametres URL
  const {
    gamme: rawGamme,
    marque: rawMarque,
    modele: rawModele,
    type: rawType,
  } = params;

  if (!rawGamme || !rawMarque || !rawModele || !rawType) {
    throw new Response(`Paramètres manquants`, { status: 400 });
  }

  // 1b. Guard: detection URLs mal formees AVANT appels API
  // Economise les API calls pour ~60k URLs historiques (anciens sitemaps, liens externes)
  const malformedReason = detectMalformedSegment(
    rawGamme,
    rawMarque,
    rawModele,
    rawType,
  );
  if (malformedReason) {
    // 410 Gone pour patterns générés par sitemap legacy / TecDoc V1 orphelins
    // (désindexation GSC plus rapide que 404)
    // 404 conservé pour patterns récupérables (URL tapée, lien externe mal encodé)
    const PERMANENT_MALFORMED = new Set([
      "type_prefix_fallback", // /type-{id}.html : alias fallback quand type_alias était NULL
      "missing_alias", // /-{id}.html : slug vide, alias n'existait pas
      "null_in_url", // /null-{id}.html : null littéral
      "repeated_id", // /12563-12563.html : bug sitemap pagination
      "repeated_id_multi", // /12563-12563-12563.html
    ]);
    const status = PERMANENT_MALFORMED.has(malformedReason) ? 410 : 404;
    logger.log(
      `🚫 [${status}] URL mal formée (${malformedReason}): ${url.pathname}`,
    );
    throw new Response(
      JSON.stringify({ reason: malformedReason, url: url.pathname }),
      {
        status,
        headers: {
          "Content-Type": "application/json",
          "X-Robots-Tag": "noindex, follow",
          "Cache-Control": "public, max-age=86400",
        },
      },
    );
  }

  // 2. Parse les IDs depuis les URLs
  const gammeData = parseUrlParam(rawGamme);
  const _marqueData = parseUrlParam(rawMarque);
  const _modeleData = parseUrlParam(rawModele);
  const _typeData = parseUrlParam(rawType);

  // 3. Resolution des IDs via API (PARALLELISE pour performance)
  let vehicleIds: Awaited<ReturnType<typeof resolveVehicleIds>>;
  let gammeId: number;
  try {
    [vehicleIds, gammeId] = await timed("r2_resolve", () =>
      Promise.all([
        resolveVehicleIds(rawMarque, rawModele, rawType),
        resolveGammeId(rawGamme),
      ]),
    );
  } catch (resolveErr) {
    if (resolveErr instanceof IdResolutionUnavailableError) {
      throw await resolutionUnavailableResponse(url.pathname, resolveErr);
    }
    // Paramètres invalides : 404
    logger.error(
      `❌ [LOADER] ID resolution failed for ${url.pathname}:`,
      resolveErr instanceof Error ? resolveErr.message : resolveErr,
    );
    throw new Response(
      JSON.stringify({ reason: "id_resolution_failed", url: url.pathname }),
      {
        status: 404,
        headers: {
          "Content-Type": "application/json",
          "X-Robots-Tag": "noindex, follow",
          "Cache-Control": "public, max-age=60, s-maxage=300",
        },
      },
    );
  }

  // Validation des IDs vehicule - Si invalides, 301 redirect vers page gamme
  // gammeId n'est PAS valide ici - delegue au RM V2 RPC pour permettre gammeId=0 -> 404 SEO
  let vehicleValidationFailed = false;
  try {
    validateVehicleIds({
      marqueId: vehicleIds.marqueId,
      modeleId: vehicleIds.modeleId,
      typeId: vehicleIds.typeId,
      // gammeId: gammeId, // Retire - validation par RM V2 RPC
      source: "loader-validation",
    });
  } catch (validationError) {
    // IDs invalides -> 301 redirect vers page gamme (SEO optimal)
    logger.warn(
      `⚠️ [LOADER] Validation IDs échouée, redirect 301 vers gamme:`,
      validationError,
    );
    vehicleValidationFailed = true;
  }

  // SEO: Si validation vehicule echouee -> 410 Gone (désindexation GSC rapide)
  // Raison TecDoc V2 remap : ~3,545 type_ids orphelins (100001-134362) héritent du
  // sitemap V1. Ces IDs ne seront jamais restaurés -> 410 permanent.
  // Historique : 301 vers gamme créait 43.9k "pages avec redirection" dans GSC,
  // 404 signalait juste "peut-être temporaire" (désindexation lente, >6 mois).
  // 410 = "definitely gone" -> désindexation GSC en semaines, pas mois.
  if (vehicleValidationFailed) {
    logger.log(
      `🚫 [410] Validation véhicule échouée (type orphelin): /pieces/${gammeData.alias}-${gammeId}.html`,
    );
    throw new Response(
      JSON.stringify({
        reason: "invalid_vehicle",
        gammeAlias: gammeData.alias,
        gammeId,
        gammeUrl: `/pieces/${gammeData.alias}-${gammeId}.html`,
      }),
      {
        status: 410,
        headers: {
          "Content-Type": "application/json",
          "X-Robots-Tag": "noindex, follow",
          "Cache-Control":
            "public, max-age=60, s-maxage=3600, stale-while-revalidate=3600",
        },
      },
    );
  }

  // Ancien numéro de motorisation (>= 100000) : le véhicule a été renuméroté et
  // sa page vit sous le nouveau numéro. Le loader repart du véhicule actuel : la
  // redirection canonique plus bas émet alors le 301, en un seul saut. Sans
  // correspondance, la suite est inchangée. Aucun appel sous ce seuil.
  let remappedVehicle: RemappedVehicle | null = null;
  if (vehicleIds.typeId >= LEGACY_TYPE_ID_MIN) {
    try {
      remappedVehicle = await timed("r2_remap", () =>
        resolveRemappedVehicle(vehicleIds.typeId),
      );
    } catch (remapErr) {
      if (remapErr instanceof IdResolutionUnavailableError) {
        throw await resolutionUnavailableResponse(url.pathname, remapErr);
      }
      throw remapErr;
    }
    if (remappedVehicle) {
      vehicleIds = {
        marqueId: remappedVehicle.marqueId,
        modeleId: remappedVehicle.modeleId,
        typeId: remappedVehicle.typeId,
      };
    }
  }

  // RM API V2 - Complete Read Model (single source of truth)
  // Returns: products, grouped_pieces, vehicleInfo, gamme, seo, oemRefs, crossSelling, filters

  // LCP V8: Lancer hierarchy immediatement (pour catalogueMameFamille deferred)
  const hierarchyPromise = timed("r2_hierarchy", () =>
    fetchJsonOrNull<HierarchyData>(
      `http://127.0.0.1:3000/api/catalog/homepage-families`,
      3000,
    ),
  );

  // SEO switches pour anchor text varies
  const seoSwitchesPromise = fetchSeoSwitches(gammeId, 3000);

  // RM V2: Single RPC for ALL data (~400ms, cached in Redis)
  // LCP V9: seoSwitches deferred (below-fold only, has fallback anchors)
  const { absentFromCatalogue, response: rmV2Response } =
    await settleCatalogueRead(
      url.pathname,
      timed("r2_catalogue", () =>
        fetchRmPageV2(gammeId, vehicleIds.typeId, INITIAL_PRODUCTS_LIMIT),
      ),
    );

  // Genuine zero products, or a combination absent from the catalogue (404):
  // preserve the governed alternatives/noindex policy.
  if (absentFromCatalogue || rmV2Response.count === 0) {
    // Ancien numéro avec correspondance : même sans pièce, la page de cette
    // gamme pour ce véhicule vit sous le nouveau numéro. Le segment gamme est
    // celui de l'adresse demandée, le véhicule celui de la correspondance.
    if (remappedVehicle) {
      const remappedUrl = new URL(documentUrl);
      remappedUrl.pathname = `/pieces/${rawGamme}/${remappedVehicle.marqueAlias}-${remappedVehicle.marqueId}/${remappedVehicle.modeleAlias}-${remappedVehicle.modeleId}/${buildTypeSlug(
        {
          type_alias: remappedVehicle.typeAlias,
          type_name: remappedVehicle.typeName,
          type_id: remappedVehicle.typeId,
        },
      )}.html`;
      remappedUrl.searchParams.delete("r");
      return redirect(remappedUrl.toString(), 301);
    }
    // Retirer l'ancien paramètre interne même sur les pages alternatives.
    // Aucun alias catalogue n'est inventé sur cette branche vide.
    if (documentUrl.searchParams.has("r")) {
      const cleanUrl = new URL(documentUrl);
      cleanUrl.searchParams.delete("r");
      return redirect(cleanUrl.toString(), 301);
    }
    logger.log(
      `🔄 [NO_PRODUCTS] 0 produits, page alternatives pour: /pieces/${gammeData.alias}-${gammeId}.html`,
    );

    // Fetch alternatives — distinguish transient upstream failure from
    // genuine empty so each gets the right cache policy downstream.
    // `fetchJsonOrNull` would conflate both into `null`, leading to silent
    // long-TTL caching of a transient blip (canon: no silent fallback).
    type RmAlternativesResponse = {
      success: boolean;
      version?: "v2";
      etag?: string;
      alternativeGammes: NoProductsData["alternativeGammes"];
      alternativeVehicles: NoProductsData["alternativeVehicles"];
      relatedModels: NoProductsData["relatedModels"];
    };
    let alternativesData: RmAlternativesResponse | null = null;
    let alternativesFetchOk = false;
    const alternativesStart = performance.now();
    try {
      const altResp = await fetch(
        `http://127.0.0.1:3000/api/rm/alternatives?gamme_id=${gammeId}&type_id=${vehicleIds.typeId}&limit=12`,
        {
          headers: { Accept: "application/json" },
          signal: AbortSignal.timeout(3000),
        },
      );
      if (altResp.ok) {
        const payload: unknown = await altResp.json();
        // A 200 alone does not establish that alternatives were computed.
        // Preserve the governed no-store degradation for failed/invalid bodies.
        if (
          payload !== null &&
          typeof payload === "object" &&
          "success" in payload &&
          payload.success === true &&
          "alternativeGammes" in payload &&
          Array.isArray(payload.alternativeGammes) &&
          "alternativeVehicles" in payload &&
          Array.isArray(payload.alternativeVehicles) &&
          "relatedModels" in payload &&
          Array.isArray(payload.relatedModels)
        ) {
          alternativesData = payload as RmAlternativesResponse;
          alternativesFetchOk = true;
        } else {
          logger.warn(
            `[R2_ALTS_INVALID_PAYLOAD] gamme=${gammeId} type=${vehicleIds.typeId}`,
          );
        }
      } else {
        logger.warn(
          `[R2_ALTS_FETCH_NON_OK] gamme=${gammeId} type=${vehicleIds.typeId} status=${altResp.status}`,
        );
      }
    } catch (e) {
      logger.warn(
        `[R2_ALTS_FETCH_FAILED] gamme=${gammeId} type=${vehicleIds.typeId}: ${
          e instanceof Error ? e.message : String(e)
        }`,
      );
    }

    timings.push(
      `r2_alternatives;dur=${(performance.now() - alternativesStart).toFixed(1)}`,
    );

    // Construire le label vehicule lisible depuis les params URL
    const vehicleLabel = [rawMarque, rawModele, rawType]
      .filter(Boolean)
      .map((s) => s!.replace(/-\d+$/, "").replace(/-/g, " "))
      .join(" ");

    // vehicleContext : données véhicule enrichies depuis rmV2Response.vehicleInfo
    // (disponible même avec 0 produits) avec fallback URL params dégradé
    const vi = rmV2Response?.vehicleInfo;
    const vehicleContext = {
      marqueName: vi?.marqueName ?? _marqueData.alias.replace(/-/g, " "),
      modeleName: vi?.modeleName ?? _modeleData.alias.replace(/-/g, " "),
      typeName: vi?.typeName ?? _typeData.alias.replace(/-/g, " "),
      typeFuel: vi?.typeFuel ?? "",
      typePowerPs: vi?.typePowerPs ?? "",
      yearFrom: vi?.typeYearFrom ?? "",
      yearTo: vi?.typeYearTo ?? "",
    };

    // Beacon télémétrie fire-and-forget (n'attend jamais)
    void fetch("http://127.0.0.1:3000/api/rm/alternatives/track-soft-404", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "user-agent": request.headers.get("user-agent") ?? "",
        referer: request.headers.get("referer") ?? "",
      },
      body: JSON.stringify({ pg_id: gammeId, type_id: vehicleIds.typeId }),
    }).catch(() => {
      /* swallow: jamais bloquant */
    });

    const alternativeGammes = alternativesData?.alternativeGammes ?? [];
    const alternativeVehicles = alternativesData?.alternativeVehicles ?? [];
    const relatedModels = alternativesData?.relatedModels ?? [];
    const hasAlternatives =
      alternativeGammes.length +
        alternativeVehicles.length +
        relatedModels.length >
      0;

    // Canon: cache TTL must reflect payload confidence — no silent fallback,
    // no long-TTL on error paths (feedback_no_long_ttl_cache_on_error_paths).
    //   upstream fetch failed  → no-store (don't poison CDN, recover next req)
    //   genuine empty payload  → ≤30s   (fast recovery if alts become available)
    //   populated              → 1h CDN as designed
    const cacheControl = !alternativesFetchOk
      ? "no-store, must-revalidate"
      : hasAlternatives
        ? "public, max-age=300, s-maxage=3600"
        : "public, max-age=30, s-maxage=30";

    return data(
      {
        noProducts: true as const,
        gammeId,
        gammeAlias: gammeData.alias,
        gammeName:
          rmV2Response?.gamme?.pg_name || gammeData.alias.replace(/-/g, " "),
        vehicleLabel,
        vehicleContext,
        alternativeGammes,
        alternativeVehicles,
        relatedModels,
      } satisfies NoProductsData,
      {
        headers: {
          "X-Robots-Tag": "noindex, follow",
          "Cache-Control": cacheControl,
          "Server-Timing": serverTiming(),
        },
      },
    );
  }

  logger.log(
    `🚀 [RM V2] ${rmV2Response.count} products in ${rmV2Response.duration_ms}ms (cache: ${rmV2Response.cacheHit})`,
  );

  // Guard: si la gamme ou le vehicule n'existent pas -> 404
  if (!rmV2Response?.vehicleInfo || !rmV2Response?.gamme) {
    throw new Response("Gamme non trouvée", { status: 404 });
  }

  // Map RM V2 response to LoaderData format
  let loaderData: ReturnType<typeof mapRmV2ToLoaderData>;
  try {
    loaderData = mapRmV2ToLoaderData(rmV2Response, {
      loadTime: performance.now() - startTime,
    });
  } catch (mapErr) {
    logger.error(
      `❌ [LOADER] mapRmV2ToLoaderData failed for ${url.pathname}:`,
      mapErr instanceof Error ? mapErr.message : mapErr,
    );
    await notify503ToErrorLog(
      url.pathname,
      "LOADER_503_RPC_INVALID_PAYLOAD",
      `mapRmV2ToLoaderData failed: ${mapErr instanceof Error ? mapErr.message : String(mapErr)}`,
      { error_name: mapErr instanceof Error ? mapErr.name : "unknown" },
    );
    throw new Response("Service temporairement indisponible", {
      status: 503,
      headers: {
        "Retry-After": "300",
        "Cache-Control": "no-store, must-revalidate",
      },
    });
  }

  // Unclassified catalog groups can have no heading. Preserve their products
  // and report the missing metadata before the UI omits the absent heading.
  const missingGroupLabelCount = (rmV2Response.grouped_pieces || []).filter(
    (group) =>
      !group.title_h2?.trim() &&
      !group.filtre_gamme?.trim() &&
      !group.filtre_side?.trim(),
  ).length;
  if (missingGroupLabelCount > 0) {
    logger.warn("[R2_GROUP_LABEL_MISSING]", {
      gammeId,
      typeId: vehicleIds.typeId,
      missingGroupLabelCount,
    });
  }

  // Extract mapped data
  const { vehicle, gamme, pieces: piecesData } = loaderData;

  // try/catch global pour le bloc de construction de la reponse
  // Protege contre les crashes dans canonical, FAQ, mapping, etc.
  try {
    // SEO: Canonical URL calculee depuis les donnees RM V2 (pas location.pathname)
    // Corrige les ~1.4k pages "Page en double" dans Google Search Console
    const canonicalPath = buildR2CanonicalPath(gamme, vehicle);

    // 301 redirect si l'URL courante ne correspond pas a l'URL canonique
    // Normalisation URI pour eviter les faux positifs (encoding, trailing slash)
    // React Router fournit l'URL document normalisée, y compris en single-fetch.
    // request.url contient encore `.data` : le comparer créait de faux 301.
    const currentPath = decodeURIComponent(documentUrl.pathname);
    const targetPath = decodeURIComponent(canonicalPath);

    if (currentPath !== targetPath || documentUrl.searchParams.has("r")) {
      const redirectUrl = new URL(documentUrl);
      redirectUrl.pathname = canonicalPath;
      // `r` était un contournement du contrôle canonique, jamais une variante.
      // Sa suppression empêche sa propagation et nettoie les anciennes URLs.
      redirectUrl.searchParams.delete("r");
      logger.log(
        `🔄 [301] Canonical normalization: ${currentPath} → ${targetPath}`,
      );
      return redirect(redirectUrl.toString(), 301);
    }

    // SEO: URLs pre-calculees pour section "Voir aussi" (pas de construction cote client)
    const voirAussiLinks = buildVoirAussiLinks(gamme, vehicle);

    // Respecter l'absence de contenu éditorial dans le Read Model.
    // Les anciens générateurs ajoutaient partout les mêmes promesses non sourcées.
    const { faqItems, buyingGuide } = loaderData;

    // LCP: blogData deferred (below-fold, non-bloquant pour TTFB)
    // Googlebot execute JS et verra les liens une fois le defer resolu
    const blogDataPromise = fetchBlogArticleWithRelated(gamme, vehicle).catch(
      () => ({ article: null, relatedArticles: [] }),
    );

    // LCP OPTIMIZATION V8: Catalogue Famille streame via defer() (below-fold)
    // T5: Top 8 liens SSR pour crawl interne, reste deferred
    const catalogueMameFamillePromise = buildCataloguePromise(
      gammeId,
      hierarchyPromise,
    );
    // Await hierarchy (already fetched in parallel with RM V2, should be resolved)
    const catalogueMameFamille = await timed(
      "r2_hierarchy_wait",
      () => catalogueMameFamillePromise,
    );
    const catalogueTop8 = catalogueMameFamille?.items?.slice(0, 8) ?? [];
    // Vignette de la gamme pour og:image (hiérarchie déjà résolue ci-dessus)
    const gammeThumbnail = findGammeThumbnail(await hierarchyPromise, gammeId);

    // Filters from RM V2 (already includes counts)
    const filtersData: FiltersData | null = rmV2Response.filters
      ? {
          filters: [],
          summary: {
            total_filters: 3, // brands, qualities, sides
            total_options:
              (rmV2Response.filters.brands?.length || 0) +
              (rmV2Response.filters.qualities?.length || 0) +
              (rmV2Response.filters.sides?.length || 0),
          },
          ...rmV2Response.filters,
        }
      : null;

    // 🔎 R2 indexability (owner rule 2026-06-10): pre-compute the served robots
    // directive server-side (sync scalar — Remix meta() cannot read deferred data).
    // Gate OFF by default → byte-identical to the legacy count/dataQuality rule.
    const rmCount = rmV2Response.count || piecesData.length;
    const rmDataQuality = rmV2Response.validation?.dataQuality?.quality ?? 0;
    const sellableCount = countSellableProducts(rmV2Response.products);
    const { enabled: sellableGateEnabled, minSellable } =
      readR2SellableGateConfig();
    // Borne stricte aux 232 gammes catalogue (pg_level 1/2). On ne charge le set
    // (cached) QUE si le gate est activé → zéro overhead/fetch quand OFF
    // (byte-identique). Échec de chargement → false → règle legacy (fail-safe).
    const isCatalogGamme = sellableGateEnabled
      ? ((await loadCatalogGammeIds())?.has(gammeId) ?? false)
      : false;
    const robots = resolveR2Robots({
      sellableGateEnabled,
      isCatalogGamme,
      sellableCount,
      minSellable,
      count: rmCount,
      dataQuality: rmDataQuality,
    });

    // LCP OPTIMIZATION V6: defer() pour streamer donnees non-critiques
    // Donnees critiques (vehicle, pieces, seo) : retournees immediatement
    // Donnees non-critiques (relatedArticles, blogArticle) : streamees apres le first paint
    return data(
      {
        // === DONNEES CRITIQUES (bloquantes, necessaires pour LCP) ===
        canonicalPath,
        vehicle,
        gamme,
        pieces: piecesData,
        // Map grouped_pieces with null -> undefined conversion for filtre_side
        grouped_pieces: (rmV2Response.grouped_pieces || []).map((g) => ({
          ...g,
          filtre_side: g.filtre_side ?? undefined, // Convert null to undefined
        })),
        count: rmCount,
        // R2 indexability (owner rule 2026-06-10) — served robots directive +
        // the sellable signal it is derived from (observability / debug).
        robots,
        sellableCount,
        minPrice: loaderData.minPrice,
        maxPrice: loaderData.maxPrice,
        filtersData,
        seoContent: loaderData.seoContent,
        faqItems,
        buyingGuide,
        compatibilityInfo: loaderData.compatibilityInfo,
        crossSellingGammes: loaderData.crossSellingGammes,
        oemRefs: loaderData.oemRefs,
        oemRefsSeo: loaderData.oemRefsSeo,
        voirAussiLinks,
        catalogueTop8,
        gammeThumbnail,
        seo: {
          title:
            rmV2Response.seo?.title ||
            // R2 title fallback : enrichir `type_name` ambigu avec
            // `powerPs`/`fuel` (audit 2026-05-26, H1+title duplicates).
            // No-op si non-ambigu → byte-identique à l'actuel.
            `${gamme.name} ${vehicle.marque} ${vehicle.modele} ${
              enrichTypeNameForHeadings({
                typeName: vehicle.typeName || vehicle.type,
                powerPs: vehicle.typePowerPs?.toString(),
                fuel: vehicle.typeFuel,
              }).value
            } | Pièces Auto`,
          h1: rmV2Response.seo?.h1 || loaderData.seoContent.h1,
          description: stripHtmlForMeta(
            rmV2Response.seo?.description ||
              loaderData.seoContent.longDescription,
          ),
          // Per-pg_id technique variations (sgcs_alias=2) pour rotation H1
          // suffix côté PiecesHeader (audit 2026-05-26 : "au meilleur prix"
          // figé partout, restaurer le pattern legacy PHP #CompSwitch_2#).
          compSwitch2: rmV2Response.seo?.compSwitch2 ?? [],
        },
        performance: {
          loadTime: Math.round(performance.now() - startTime),
          source: "rm-v2",
          cacheHit: rmV2Response.cacheHit || false,
          rmDuration: rmV2Response.duration_ms,
        },
        dataQuality: rmDataQuality,

        // === DONNEES STREAMEES (non-bloquantes, chargees en background) ===
        // LCP: blogData deferred (below-fold, Googlebot execute JS)
        blogData: blogDataPromise,
        // LCP V9: seoSwitches deferred (below-fold, fallback anchors in getAnchorText)
        seoSwitches: seoSwitchesPromise,
        // Catalogue complet (deja resolu pour SSR top 8, passe en direct)
        catalogueMameFamille: catalogueMameFamille
          ? Promise.resolve(catalogueMameFamille)
          : Promise.resolve(null),
      },
      {
        headers: {
          "Server-Timing": serverTiming(),
          "Cache-Control":
            "public, max-age=60, s-maxage=86400, stale-while-revalidate=3600",
        },
      },
    );
  } catch (renderErr) {
    // Re-throw Response objects (404, 301, etc.) — they are intentional
    if (renderErr instanceof Response) throw renderErr;

    logger.error(
      `💥 [LOADER] Unhandled error building response for ${url.pathname}:`,
      renderErr instanceof Error ? renderErr.message : renderErr,
    );
    await notify503ToErrorLog(
      url.pathname,
      "LOADER_503_BACKEND_RPC_ERROR",
      `Unhandled error building response: ${renderErr instanceof Error ? renderErr.message : String(renderErr)}`,
      { error_name: renderErr instanceof Error ? renderErr.name : "unknown" },
    );
    throw new Response("Service temporairement indisponible", {
      status: 503,
      headers: {
        "Retry-After": "300",
        "Cache-Control": "no-store, must-revalidate",
      },
    });
  }
}
