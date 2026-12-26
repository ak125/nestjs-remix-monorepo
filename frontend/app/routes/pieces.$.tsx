/**
 * 🔄 ROUTE DE MIGRATION AUTOMATIQUE - ANCIENNES URLs PIÈCES
 *
 * Route catch-all pour intercepter les anciennes URLs de pièces
 * et effectuer des redirections 301 automatiques vers la nouvelle structure
 *
 * Pattern capturé: /pieces/{category-name-id}/{brand-brandId}/{model-modelId}/{type-typeId}.html
 *
 * @version 1.0.0
 * @since 2025-09-14
 * @author SEO Migration Team
 */

import {
  redirect,
  type LoaderFunctionArgs,
  type MetaFunction,
  Link,
  useRouteError,
  isRouteErrorResponse,
} from "react-router";
import { ErrorGeneric } from "~/components/errors/ErrorGeneric";
import { logger } from "~/utils/logger";
import {
  findDisplayedGamme,
  IdResolutionUnavailableError,
} from "~/utils/pieces-id-resolution.server";
import {
  detectMalformedSegment,
  parseUrlParam,
} from "~/utils/pieces-route.utils";
import {
  resolutionUnavailableResponse,
  resolveServedR2Path,
} from "~/utils/pieces-vehicle.loader.server";
import { buildGammeUrl } from "~/utils/url-builder.utils";

// ====================================
// 🎯 INTERFACES & TYPES
// ====================================

interface MigrationResult {
  success: boolean;
  legacy_url: string;
  new_url?: string;
  metadata?: {
    migration_type: string;
    legacy_category: string;
    modern_category: string;
    vehicle_brand: string;
    vehicle_model: string;
    vehicle_type: string;
    seo_keywords: string[];
  };
  error?: string;
}

function buildNoindexNotFoundResponse(message: string): Response {
  return new Response(message, {
    status: 404,
    headers: { "X-Robots-Tag": "noindex, follow" },
  });
}

// ====================================
// 🔧 UTILITAIRES DE MIGRATION
// ====================================

/**
 * Appelle l'API de migration backend pour tester une URL
 * @param legacyUrl - L'URL legacy à tester
 * @param baseUrl - L'URL de base de l'API (passée depuis le loader)
 */
async function testUrlMigration(
  legacyUrl: string,
  baseUrl: string,
): Promise<MigrationResult> {
  try {
    const encodedUrl = encodeURIComponent(legacyUrl);
    const response = await fetch(
      `${baseUrl}/api/vehicles/migration/test/${encodedUrl}`,
    );

    if (!response.ok) {
      throw new Error(`HTTP ${response.status}: ${response.statusText}`);
    }

    const data = await response.json();
    return {
      success: data.success,
      legacy_url: legacyUrl,
      new_url: data.migration?.new_url,
      metadata: data.migration?.metadata,
    };
  } catch (error) {
    logger.error("Erreur test migration:", error);
    return {
      success: false,
      legacy_url: legacyUrl,
      error: error instanceof Error ? error.message : "Erreur inconnue",
    };
  }
}

// ====================================
// 🧭 ANCIENNES ADRESSES LISIBLES
// ====================================

/**
 * Ancienne adresse sous /pieces/ dont la gamme se lit sans ambiguïté :
 * - `page` : adresse d'une page pièce + véhicule mal écrite (« .html » final
 *   oublié, ou marque et numéro séparés par une barre) ;
 * - `product` : ancienne fiche produit, soit une page pièce + véhicule suivie de
 *   l'équipementier et de la référence, soit la variante
 *   `{gamme}/vehicules/{marque}/types/{motorisation}/equipementiers/{fiche}.html`.
 */
interface LegacyPiecesAddress {
  kind: "page" | "product";
  gammeAlias: string;
  gammeId: number;
  /** `null` : l'adresse ne désigne aucune motorisation lisible. */
  typeId: number | null;
}

const HTML_SUFFIX = ".html";

/** Numéro d'un segment `alias-123` bien formé, sinon 0. */
function readSegmentId(segment: string): number {
  if (detectMalformedSegment(segment)) return 0;
  const { alias, id } = parseUrlParam(segment);
  return alias ? id : 0;
}

/** Numéro de motorisation de trois segments marque / modèle / motorisation. */
function readVehicleTypeId(
  marque: string,
  modele: string,
  type: string,
): number {
  return readSegmentId(marque) > 0 && readSegmentId(modele) > 0
    ? readSegmentId(type)
    : 0;
}

function readLegacyPiecesAddress(splat: string): LegacyPiecesAddress | null {
  const segments = splat.split("/");
  if (segments.length < 4 || segments.some((segment) => !segment)) return null;

  const gammeId = readSegmentId(segments[0]);
  if (gammeId <= 0) return null;
  const gamme = { gammeAlias: parseUrlParam(segments[0]).alias, gammeId };
  const page = (typeId: number): LegacyPiecesAddress | null =>
    typeId > 0 ? { kind: "page", ...gamme, typeId } : null;

  const last = segments[segments.length - 1];
  if (!last.endsWith(HTML_SUFFIX)) {
    // Page pièce + véhicule sans « .html » final.
    return segments.length === 4
      ? page(readVehicleTypeId(segments[1], segments[2], segments[3]))
      : null;
  }
  // Quatre segments en « .html » : c'est la page pièce + véhicule elle-même.
  if (segments.length === 4) return null;

  // Marque et numéro séparés par une barre : {gamme}/{marque}/{numéro}/{modèle}/{motorisation}.html
  if (
    segments.length === 5 &&
    /^\d+$/.test(segments[2]) &&
    parseUrlParam(segments[1]).id === 0
  ) {
    return page(
      readVehicleTypeId(
        `${segments[1]}-${segments[2]}`,
        segments[3],
        last.slice(0, -HTML_SUFFIX.length),
      ),
    );
  }

  const typeId =
    segments.length === 7 &&
    segments[1] === "vehicules" &&
    segments[3] === "types" &&
    segments[5] === "equipementiers"
      ? readSegmentId(segments[4])
      : readVehicleTypeId(segments[1], segments[2], segments[3]);
  return { kind: "product", ...gamme, typeId: typeId > 0 ? typeId : null };
}

/** 301 vers une adresse du site : paramètres conservés, ancien `r` retiré. */
function redirectWithinSite(documentUrl: URL, pathname: string): Response {
  const target = new URL(documentUrl);
  target.pathname = pathname;
  target.searchParams.delete("r");
  return redirect(target.toString(), 301);
}

/**
 * Réponse d'une ancienne adresse lisible, ou `null` pour laisser la suite du
 * loader répondre comme avant.
 *
 * 1. La page pièce + véhicule désignée sert des pièces : 301 en un saut vers son
 *    adresse canonique (ancien numéro de motorisation compris).
 * 2. Sinon, adresse de page mal écrite : `null`, pas de redirection vers une
 *    page vide.
 * 3. Sinon, ancienne fiche produit : 301 vers la page de la gamme si elle est
 *    affichée au catalogue, 410 sinon. Jamais l'accueil.
 *
 * Une lecture en panne répond 503 non mis en cache (règle du loader de la page
 * pièce + véhicule), jamais 301, 404 ni 410.
 */
async function resolveLegacyPiecesAddress(
  address: LegacyPiecesAddress,
  documentUrl: URL,
): Promise<Response | null> {
  const pathname = documentUrl.pathname;

  if (address.typeId !== null) {
    const servedPath = await resolveServedR2Path(
      pathname,
      address.gammeId,
      address.typeId,
    );
    if (servedPath) {
      logger.log(`🔄 [301] Ancienne adresse: ${pathname} → ${servedPath}`);
      return redirectWithinSite(documentUrl, servedPath);
    }
  }
  if (address.kind === "page") return null;

  let gamme: Awaited<ReturnType<typeof findDisplayedGamme>>;
  try {
    gamme = await findDisplayedGamme(address.gammeAlias);
  } catch (err) {
    if (err instanceof IdResolutionUnavailableError) {
      throw await resolutionUnavailableResponse(pathname, err);
    }
    throw err;
  }
  // L'alias et le numéro de l'adresse doivent désigner la même gamme.
  const gammeUrl =
    gamme?.id === address.gammeId
      ? buildGammeUrl(gamme.alias, gamme.id)
      : undefined;
  if (gammeUrl) {
    logger.log(`🔄 [301] Ancienne fiche produit: ${pathname} → ${gammeUrl}`);
    return redirectWithinSite(documentUrl, gammeUrl);
  }

  logger.log(`🚫 [410] Ancienne fiche produit sans page: ${pathname}`);
  throw new Response(null, {
    status: 410,
    headers: {
      "X-Robots-Tag": "noindex, follow",
      "Cache-Control": "public, max-age=600, stale-while-revalidate=3600",
    },
  });
}

// ====================================
// 📡 LOADER FUNCTION
// ====================================

export const loader = async ({
  request,
  params,
  url: documentUrl,
}: LoaderFunctionArgs) => {
  const legacyAddress = readLegacyPiecesAddress(params["*"] ?? "");
  if (legacyAddress) {
    const response = await resolveLegacyPiecesAddress(
      legacyAddress,
      documentUrl,
    );
    if (response) return response;
  }

  const url = new URL(request.url);
  const legacyUrl = url.pathname;
  // Get base URL from request origin (server-side only)
  const baseUrl = url.origin;

  logger.log(`🔄 Interception URL: ${legacyUrl}`);

  // Vérifier si c'est bien une URL de pièce
  if (!legacyUrl.includes("/pieces/") || !legacyUrl.endsWith(".html")) {
    throw buildNoindexNotFoundResponse("URL non reconnue comme URL de pièce");
  }

  // Vérifier si c'est une URL de pièces avec véhicule (4 segments)
  const vehiclePattern = /^\/pieces\/[^/]+\/[^/]+\/[^/]+\/[^/]+$/;
  if (vehiclePattern.test(legacyUrl)) {
    logger.log(
      "🔧 [PIECES V4] URL pièces avec véhicule détectée, laissant passer pour pieces.$gamme.$marque.$modele.$type.tsx",
    );
    throw buildNoindexNotFoundResponse(
      "URL pièces avec véhicule - gérée par la route spécialisée",
    );
  }

  // Pattern pour nos nouvelles URLs gamme simple: /pieces/{alias}-{id}.html
  const newPatternMatch = legacyUrl.match(/\/pieces\/(.+)-(\d+)\.html$/);

  if (newPatternMatch) {
    const [, alias, gammeId] = newPatternMatch;
    logger.log(
      `✅ [PIECES V4] URL gamme simple détectée: alias=${alias}, gammeId=${gammeId}`,
    );
    // URL gamme simple - rediriger vers pieces.$slug.tsx
    throw buildNoindexNotFoundResponse(
      "URL gamme simple - gérée par pieces.$slug.tsx",
    );
  }

  // Sinon, tenter la migration avec l'ancien système
  const migration = await testUrlMigration(legacyUrl, baseUrl);

  // Si migration réussie, redirection 301 immédiate (tous environnements)
  if (migration.success && migration.new_url) {
    return redirect(migration.new_url, { status: 301 });
  }

  // Si migration échouée, rediriger vers l'accueil
  // Cela évite que Google indexe des pages "Page déplacée" ou "undefined"
  return redirect("/", { status: 301 });
};

// ====================================
// 🎯 META FUNCTION
// ====================================

export const meta: MetaFunction<typeof loader> = () => {
  // Cette route fait toujours un 301 redirect, donc le meta ne sera jamais visible.
  // Mais on garde un fallback propre au cas où.
  return [
    { title: "Redirection - Pièces Auto | Automecanik" },
    {
      name: "description",
      content: "Cette page a été déplacée. Redirection automatique en cours.",
    },
    { name: "robots", content: "noindex, nofollow" },
  ];
};

export function headers({
  loaderHeaders,
  errorHeaders,
}: {
  loaderHeaders: Headers;
  errorHeaders: Headers | undefined;
}) {
  const robotsTag =
    errorHeaders?.get("X-Robots-Tag") || loaderHeaders.get("X-Robots-Tag");
  const headers: Record<string, string> = robotsTag
    ? { "X-Robots-Tag": robotsTag }
    : {};
  // Réponses d'erreur du loader (503 de panne, 410) : leur politique de cache
  // et leur délai de nouvel essai doivent atteindre le client.
  for (const name of ["Cache-Control", "Retry-After"]) {
    const value = errorHeaders?.get(name);
    if (value) headers[name] = value;
  }
  return headers;
}

// ====================================
// 🎨 COMPOSANT PRINCIPAL
// ====================================

export default function LegacyPartUrlMigrationPage() {
  // Le loader fait toujours un 301 redirect, ce composant ne devrait jamais s'afficher.
  // Fallback de sécurité uniquement.
  return (
    <div className="min-h-screen flex items-center justify-center">
      <div className="text-center p-8">
        <h1 className="text-xl font-bold text-gray-900 mb-4">
          Redirection en cours...
        </h1>
        <p className="text-gray-600">
          Si vous n'êtes pas redirigé automatiquement,{" "}
          <Link to="/" className="text-blue-600 underline">
            cliquez ici
          </Link>
          .
        </p>
      </div>
    </div>
  );
}

// ============================================================
// ERROR BOUNDARY - Gestion des erreurs HTTP avec composants
// ============================================================
export function ErrorBoundary() {
  const error = useRouteError();

  if (isRouteErrorResponse(error)) {
    return <ErrorGeneric status={error.status} message={error.data?.message} />;
  }

  return <ErrorGeneric />;
}
