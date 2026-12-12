/**
 * Route : /pieces/:slug
 * Page Gamme (R1 - ROUTEUR) - Sélection de pièces par famille
 *
 * Rôle SEO : R1 - ROUTEUR
 * Intention : Trouver la bonne pièce pour son véhicule
 *
 * Exemple :
 * /pieces/kit-d-embrayage-479.html
 */

import { useEffect, useMemo, useState, useTransition, Suspense } from "react";
import {
  redirect,
  type LoaderFunctionArgs,
  type MetaFunction,
  data,
  Await,
  useLoaderData,
  useNavigation,
  useNavigate,
  useRouteError,
  isRouteErrorResponse,
} from "react-router";
// SEO Page Role (Phase 5 - Quasi-Incopiable)

import { ErrorGeneric } from "~/components/errors";
import {
  GammeHero,
  GammeQuickNav,
  GammeDiagnosticCTA,
  GammeChecklist,
  GammeErrors,
  GammeGuideCTA,
  GammeFaq,
} from "~/components/gamme";
import { LazyFooter } from "~/components/home/LazyFooter";

import CatalogueSection from "~/components/pieces/CatalogueSection";
import EquipementiersSection from "~/components/pieces/EquipementiersSection";
import MotorisationsSection from "~/components/pieces/MotorisationsSection";
import { R1RelatedBlocks } from "~/components/pieces/R1RelatedBlocks";
import { R1SlotImage } from "~/components/pieces/R1SlotImage";
import { fetchGammePageData } from "~/services/api/gamme-api.service";
import {
  type GammePageDataV1,
  GAMME_PAGE_CONTRACT_VERSION,
} from "~/types/gamme-page-contract.types";
import { type R1ImagesBySlot } from "~/types/r1-images.types";
import { type R1RelatedBlocksPayload } from "~/types/r1-related.types";
import { buildCacheHeaders } from "~/utils/cache-control";
import {
  extractEditorialBlocks,
  mergeFaqBlocks,
  type EditorialBlocks,
} from "~/utils/editorial-parser";
import { parseGammePageData } from "~/utils/gamme-page-contract.utils";
import { getInternalApiUrl } from "~/utils/internal-api.server";
import { logger } from "~/utils/logger";
import { getOgImageUrl } from "~/utils/og-image.utils";
import { PageRole, createPageRoleMeta } from "~/utils/page-role.types";
import {
  buildR1Breadcrumbs,
  buildProofData,
  buildGammeJsonLd,
  sanitizePurchaseGuideForR1,
  stripTags,
  type R1PurchaseGuideData,
} from "~/utils/r1-builders";
import {
  buildR1SectionPack,
  type R1SectionPack,
} from "~/utils/r1-section-pack";
import {
  buildSourceMapFromPack,
  type R1SourceMap,
} from "~/utils/r1-source-tracker";
import { buildCanonicalUrl } from "~/utils/seo/canonical";
import { SHIPPING_DELAY } from "~/utils/shipping-delay";
import { normalizeAlias } from "../utils/url-builder.utils";
import {
  getVehicleClient,
  storeVehicleClient,
  type VehicleCookie,
} from "../utils/vehicle-cookie";

/**
 * Handle export pour propager le rôle SEO au root Layout
 * Permet l'ajout automatique de data-attributes sur <body>
 */
export const handle = {
  pageRole: createPageRoleMeta(PageRole.R1_ROUTER, {
    clusterId: "gamme",
    canonicalEntity: "pieces",
  }),
  hideGlobalFooter: true,
};

// R1 ROUTER: FAQ statiques orientées sélecteur véhicule (remplace les FAQ R3/guide-achat)
const R1_SELECTOR_FAQ = [
  {
    question: "Mon véhicule n'apparaît pas dans le sélecteur, que faire ?",
    answer:
      "Essayez de rechercher par la marque et le modèle exact. Si votre véhicule est très ancien ou importé hors Europe, il peut ne pas figurer dans notre base. Contactez-nous avec votre carte grise pour une recherche manuelle.",
  },
  {
    question: "Mon modèle a plusieurs motorisations, laquelle choisir ?",
    answer:
      "Vérifiez le code moteur sur votre carte grise (case D.2) ou sur la plaque constructeur. Deux motorisations proches (ex : 1.6 HDi 90 ch vs 110 ch) utilisent souvent des montages différents. En cas de doute, recherchez par VIN ou contactez notre équipe.",
  },
  {
    question:
      "Comment être sûr que la pièce est compatible avec mon véhicule ?",
    answer:
      "En sélectionnant votre véhicule exact dans notre sélecteur, seules les références 100% compatibles s'affichent. Nous vérifions la compatibilité via les bases techniques constructeur.",
  },
  {
    question: "Où trouver le CNIT ou le Type Mine de mon véhicule ?",
    answer:
      "Le CNIT (ex : M10RENCVP04E001) et le Type Mine figurent sur votre certificat d'immatriculation. Entrez-les dans notre recherche par Type Mine pour une identification précise.",
  },
];

// Contrat de donnees : voir frontend/app/types/gamme-page-contract.types.ts

/**
 * ✅ Migration 2026-01-21: Transforme les URLs Supabase en /img/* proxy
 * Avantages: Cache 1 an (Caddy), même comportement dev/prod (Vite proxy en dev)
 */
function createNoIndexHeaders(cacheControl: string) {
  return {
    "X-Robots-Tag": "noindex, follow",
    "Cache-Control": cacheControl,
  };
}

function toProxyImageUrl(url: string | undefined): string | undefined {
  if (!url) return url;
  // Si c'est une URL Supabase, extraire le path et utiliser /img/*
  if (url.includes("supabase.co/storage")) {
    const match = url.match(/\/public\/(.+?)(?:\?|$)/);
    if (match) {
      return `/img/${match[1]}`;
    }
  }
  return url;
}

export async function loader({ params, request }: LoaderFunctionArgs) {
  const slug = params.slug;
  if (!slug) {
    throw new Response("Not Found", { status: 404 });
  }

  // Redirect /pieces/catalogue → homepage (page supprimée)
  if (slug === "catalogue") {
    return redirect("/", 301);
  }

  // Extraire l'ID de la gamme depuis le slug (format: nom-gamme-ID.html)
  const match = slug.match(/-(\d+)\.html$/);

  // 🛑 410 Gone - URLs sans ID (ex: /pieces/suspension)
  // Ces pages n'existent plus - gammes sans véhicule supprimées
  if (!match) {
    logger.log(`🛑 [410] /pieces/${slug}`);
    throw new Response(null, {
      status: 410,
      headers: createNoIndexHeaders(
        "public, max-age=600, stale-while-revalidate=3600",
      ),
    });
  }

  const gammeId = match[1];

  // 🛑 404 — gamme_id=0 n'existe pas en base (parseUrlParam fallback)
  if (gammeId === "0") {
    throw new Response(null, {
      status: 404,
      headers: createNoIndexHeaders(
        "public, max-age=60, stale-while-revalidate=300",
      ),
    });
  }

  try {
    // 🚀 Configuration API depuis variables d'environnement
    // 🚀 Récupération des données avec fallback automatique RPC V2 → Classic
    // ⚠️ Timeout 15s — laisse ~15s de marge sur le budget Googlebot (~30s patience totale)
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 15000);

    // 🚀 LCP V9: Substitution timeout séparé (3s) — ne bloque pas le gamme fetch
    const subController = new AbortController();
    const subTimeoutId = setTimeout(() => subController.abort(), 3000);

    // 🚀 Fetch en parallèle : données gamme + substitution (LCP optimization)
    const API_URL = getInternalApiUrl("");
    // 🛡️ Chemin substitution bâti depuis le param de route `slug` (toujours
    // propre) et NON depuis `request.url` : ce dernier conserve le suffixe
    // `.data` des requêtes React Router v8 single-fetch (navigation client),
    // ce qui faisait résoudre la substitution en `unknown_slug` → httpStatus
    // 404 → 404 sur une page R1 valide (incident 2026-06-25, figé 2 h par le CDN
    // en PROD). `slug` est nettoyé par RR avant le matching de route.
    const substitutionPath = `/pieces/${slug}`;

    const [apiData, substitutionResponse] = await Promise.all([
      fetchGammePageData(gammeId, { signal: controller.signal }),
      // 🔄 Substitution API pour données enrichies (412/410 handling)
      // ⚡ vehicleOptions=false : on ne lit que httpStatus/type et on jette `lock`
      // du payload client (plus bas) → mode léger côté serveur pour éviter le
      // parse ~1,1 Mo (lock.options, ~5 300 motorisations). Audit LCP §2A.
      fetch(
        `${API_URL}/api/substitution/check?url=${encodeURIComponent(substitutionPath)}&vehicleOptions=false`,
        {
          signal: subController.signal,
        },
      )
        .then((res) => (res.ok ? res.json() : null))
        .catch(() => null),
    ]).finally(() => {
      clearTimeout(timeoutId);
      clearTimeout(subTimeoutId);
    });

    // Guard: si pas de données hero ou gamme sans nom, la gamme n'existe pas
    if (
      !apiData?.hero ||
      (!apiData.hero.pg_name && !apiData.hero.h1 && !apiData.hero.pg_alias)
    ) {
      throw new Response("Gamme not found", { status: 404 });
    }

    // Mapper hero → content
    const heroData = apiData.hero;
    const content = heroData
      ? {
          h1: heroData.h1,
          content: heroData.content,
          pg_name: heroData.pg_name || heroData.famille_info?.mf_name || "",
          pg_alias: heroData.pg_alias || normalizeAlias(heroData.pg_name || ""),
          buyingGuideHref: heroData.buyingGuideHref ?? null,
          // La page conseils répond 404 sans article de la gamme : ne la lier
          // que si le backend a émis le bloc guide (même source, __blog_advice).
          conseilsHref: apiData.guideAchat?.link || null,
          pg_pic: toProxyImageUrl(heroData.image) ?? "",
          pg_wall: toProxyImageUrl(heroData.wall) ?? "",
        }
      : undefined;

    // 🔄 SEO: 301 redirect si le slug dans l'URL ne correspond pas au vrai pg_alias
    // Ex: /pieces/demarreur-402.html → 301 → /pieces/plaquette-de-frein-402.html
    // Ex: /pieces/gamme-2462.html → 301 → /pieces/rotule-de-suspension-2462.html
    const correctAlias =
      content?.pg_alias || normalizeAlias(content?.pg_name || "");
    if (correctAlias) {
      const correctSlug = `${correctAlias}-${gammeId}.html`;
      if (correctSlug !== slug) {
        logger.log(
          `🔄 [301] Slug mismatch: /pieces/${slug} → /pieces/${correctSlug}`,
        );
        return redirect(`/pieces/${correctSlug}`, 301);
      }
    }

    // Canonical URL calculée depuis les données API (pas location.pathname)
    // Utilise buildCanonicalUrl pour normalisation cohérente (tracking params, tri)
    const canonicalPath = buildCanonicalUrl({
      baseUrl: `/pieces/${correctAlias || slug.replace(/\.html$/, "")}-${gammeId}.html`,
    });

    // Breadcrumbs (sans vehicule sur page gamme seule — evite hydration mismatch)
    // Aligné avec le JSON-LD BreadcrumbList (3 niveaux: Accueil → Pièces Auto → gamme)
    const breadcrumbItems = buildR1Breadcrumbs(content?.pg_name || "Piece");

    // Substitution : 404/410 handling
    if (substitutionResponse) {
      logger.log(
        `🔄 Substitution: httpStatus=${substitutionResponse.httpStatus}, lock=${substitutionResponse.lock?.type || "none"}`,
      );
    }
    if (substitutionResponse?.httpStatus === 404) {
      throw new Response("Not Found", {
        status: 404,
        headers: createNoIndexHeaders(
          "public, max-age=60, stale-while-revalidate=300",
        ),
      });
    }
    if (substitutionResponse?.httpStatus === 410) {
      throw new Response("Gone", {
        status: 410,
        headers: createNoIndexHeaders(
          "public, max-age=600, stale-while-revalidate=3600",
        ),
      });
    }

    // Validation Zod avec degradation gracieuse
    const { data: pageData, degraded } = parseGammePageData({
      _v: GAMME_PAGE_CONTRACT_VERSION,
      pageRole: createPageRoleMeta(PageRole.R1_ROUTER, {
        clusterId: "gamme",
        canonicalEntity: `gamme:${gammeId}`,
      }),
      status: 200,
      meta: apiData.meta,
      content,
      breadcrumbs: { items: breadcrumbItems },
      famille: heroData?.famille_info,
      performance: apiData.performance,
      motorisations: apiData.motorisations,
      catalogueMameFamille: apiData.catalogueMameFamille,
      equipementiers: apiData.equipementiers,
      seoSwitches: apiData.seoSwitches,
      purchaseGuideData: apiData.purchaseGuideData,
      // La réponse substitution ne sert qu'au routing 404/410 ci-dessus (le
      // 410 jette une Response nue — aucun consommateur client de
      // data.substitution sur cette route). Son wizard `lock` embarque la
      // liste complète des options véhicule (5 309 options ≈ 540KB
      // turbo-stream mesurés sur gamme 7, ~70% du script d'hydration → input
      // delay INP mobile) : on le retire du payload client. SubstitutionSchema
      // déclare lock optional.
      substitution: substitutionResponse
        ? (() => {
            const { lock: _wizardLock, ...slim } = substitutionResponse;
            return slim;
          })()
        : substitutionResponse,
      reference: apiData.reference,
    });

    if (degraded.length > 0) {
      logger.warn(`[pieces/$slug] Sections degradees: ${degraded.join(", ")}`);
    }

    // ── LCP STREAMING: extractions légères pour above-fold ──
    // Evite de garder motorisations/equipementiers en sync (150-300KB → ~5KB)
    const motorItems = pageData.motorisations?.items || [];

    // JSON-LD ItemList: 30 items max (même limite que meta())
    const motorisationsSchema = motorItems.slice(0, 30).map((item) => ({
      marque_name: item.marque_name,
      modele_name: item.modele_name,
      type_name: item.type_name,
      link: item.link,
    }));

    // Période range pour proofs (calculé dans buildProofData)
    const allYears = motorItems
      .flatMap((m) => (m.periode || "").match(/\d{4}/g) || [])
      .map(Number)
      .filter((y) => y > 1900 && y < 2100);

    // Micro-preuves pour R1ReusableContent (S_BUY_ARGS)
    const equipNames = (pageData.equipementiers?.items || [])
      .map((e) => e.pm_name)
      .filter(Boolean);
    const proofData = buildProofData({
      motorItems,
      equipNames,
      allYears,
      motorisationsCount: pageData.performance?.motorisations_count,
    });

    // ── LCP STREAMING: defer() — above-fold sync, below-fold streamed ──
    // pageData sort du scope après defer() → GC naturel sans mutation
    const responseHeaders: Record<string, string> = {
      "Cache-Control":
        "public, max-age=3600, s-maxage=86400, stale-while-revalidate=7200",
    };

    const purchaseGuideData = sanitizePurchaseGuideForR1(
      pageData.purchaseGuideData,
    );
    const sectionPack = buildR1SectionPack({
      purchaseGuideData,
      proofData,
      gammeName: pageData.content?.pg_name?.toLowerCase() || "piece",
      familleName: pageData.famille?.mf_name || "",
      gammeId: parseInt(gammeId, 10),
      selectorFaq: R1_SELECTOR_FAQ,
    });
    const r1Sources = buildSourceMapFromPack(sectionPack);

    return data(
      {
        // === SYNC (above-fold + meta/JSON-LD) — ~5-10KB ===
        _v: pageData._v,
        pageRole: pageData.pageRole,
        status: pageData.status,
        meta: pageData.meta,
        content: pageData.content,
        editorialBlocks: extractEditorialBlocks(
          pageData.content?.content || "",
        ),
        breadcrumbs: pageData.breadcrumbs,
        famille: pageData.famille,
        performance: pageData.performance,
        purchaseGuideData,
        sectionPack,
        r1Sources,
        substitution: pageData.substitution,
        reference: pageData.reference,
        r1Images: apiData.r1Images,
        relatedResources: apiData.relatedResources ?? null,
        // Sync pour EquipementiersSection (évite Suspense/Await qui ne rend pas)
        equipementiersSync: apiData.equipementiers ?? null,
        canonicalPath,
        gammeId: parseInt(gammeId, 10),
        motorisationsSchema,
        proofData,

        // === DEFERRED (real Promises → Remix streaming via Suspense) — ~100-250KB ===
        motorisations: Promise.resolve(pageData.motorisations ?? null),
        // apiData direct — pageData.equipementiers est dégradé par le Zod parser
        equipementiers: Promise.resolve(apiData.equipementiers ?? null),
        catalogueMameFamille: Promise.resolve(
          pageData.catalogueMameFamille ?? null,
        ),
        seoSwitches: Promise.resolve(pageData.seoSwitches ?? null),
      },
      { headers: responseHeaders },
    );
  } catch (error) {
    // Propager les Response HTTP (404, etc.) telles quelles
    if (error instanceof Response) {
      throw error;
    }
    logger.error("Erreur lors du chargement des données:", error);
    throw new Response("Internal Server Error", { status: 500 });
  }
}

export const meta: MetaFunction<typeof loader> = ({
  loaderData: rawData,
  location,
}) => {
  const data = rawData as PiecesPageSyncData | undefined;
  if (!data || data.status !== 200) {
    return [
      { title: "Page non trouvée" },
      { name: "description", content: "La page demandée n'a pas été trouvée." },
    ];
  }

  // Construire l'URL canonique depuis les données API (pas location.pathname)
  // Utilise buildCanonicalUrl pour garantir: même source meta/og:url/JSON-LD
  const canonicalUrl = buildCanonicalUrl({
    baseUrl: data.canonicalPath || location.pathname,
    includeHost: true,
  });

  // ✅ Utiliser les données SEO du backend (priorité absolue)
  // Les titres/descriptions viennent de __seo_gamme_car via l'API RPC
  const title =
    data.meta?.title ||
    `${data.content?.pg_name || "Pièces auto"} compatible véhicule | Prix & Livraison rapide`;
  const description =
    data.meta?.description ||
    `${data.content?.pg_name || "Pièces"} pour votre véhicule. Trouvez la référence compatible parmi nos équipementiers de confiance. Livraison rapide.`;

  // 📊 Schema @graph — CollectionPage + ItemList + FAQPage + Organization
  const gammeSchema = data.content?.pg_name
    ? buildGammeJsonLd({
        pgName: data.content.pg_name,
        pgPic: data.content.pg_pic,
        canonicalUrl,
        gammeId: data.gammeId,
        motorisationsSchema: data.motorisationsSchema,
        faq: data.purchaseGuideData?.faq,
        fallbackFaq: R1_SELECTOR_FAQ,
      })
    : null;

  // Construire le tableau de meta tags Remix
  const result: Array<{
    title?: string;
    name?: string;
    content?: string;
    property?: string;
    "script:ld+json"?: Record<string, unknown>;
    tagName?: string;
    rel?: string;
    href?: string;
    as?: string;
  }> = [];

  // Title
  result.push({ title });

  // Description
  result.push({ name: "description", content: description });

  // OG image — slot OG > slot HERO > pg_pic > fallback transaction
  const r1OgSlot = data.r1Images?.OG;
  const r1HeroSlot = data.r1Images?.HERO;
  const ogSourcePath = r1OgSlot?.path ?? r1HeroSlot?.path ?? null;
  const ogImage = ogSourcePath
    ? getOgImageUrl(`/img/uploads/${ogSourcePath}`, null)
    : getOgImageUrl(data.content?.pg_pic, "transaction");

  // Open Graph
  result.push({ property: "og:title", content: title });
  result.push({ property: "og:description", content: description });
  result.push({ property: "og:url", content: canonicalUrl });
  result.push({ property: "og:type", content: "website" });
  result.push({ property: "og:image", content: ogImage });
  result.push({ property: "og:image:width", content: "1200" });
  result.push({ property: "og:image:height", content: "630" });
  result.push({
    property: "og:image:alt",
    content: r1OgSlot?.alt ?? r1HeroSlot?.alt ?? title,
  });
  result.push({ property: "og:site_name", content: "Automecanik" });
  result.push({ property: "og:locale", content: "fr_FR" });

  // Twitter Cards
  result.push({ name: "twitter:card", content: "summary_large_image" });
  result.push({ name: "twitter:title", content: title });
  result.push({ name: "twitter:description", content: description });
  result.push({ name: "twitter:image", content: ogImage });
  result.push({ name: "twitter:site", content: "@automecanik" });

  // Canonical
  result.push({ tagName: "link", rel: "canonical", href: canonicalUrl });

  // Robots
  if (data.meta?.robots) {
    result.push({ name: "robots", content: data.meta.robots });
  } else {
    result.push({ name: "robots", content: "index, follow" });
  }

  // 📊 JSON-LD Schema
  if (gammeSchema) {
    result.push({ "script:ld+json": gammeSchema });
  }

  // 🚀 LCP: pg_wall est un fond décoratif (opacity-25) — PAS l'element LCP (= H1 texte)
  // Preload supprimé pour libérer la priorité browser vers CSS/fonts (vrais bloqueurs LCP)
  // pg_pic n'est pas non plus above-fold sur R1

  // Logo navbar preload (above-fold on all pages)
  result.push({
    tagName: "link",
    rel: "preload",
    as: "image",
    href: "https://www.automecanik.com/logo-navbar.webp",
  });

  return result;
};

export const headers = buildCacheHeaders(
  "public, max-age=3600, s-maxage=86400, stale-while-revalidate=7200",
);

// Sync data: disponible immediatement (above-fold + meta/JSON-LD)
type PiecesPageSyncData = Omit<
  GammePageDataV1,
  | "purchaseGuideData"
  | "motorisations"
  | "equipementiers"
  | "catalogueMameFamille"
  | "seoSwitches"
  | "guide"
> & {
  gammeId: number;
  canonicalPath?: string;
  purchaseGuideData?: R1PurchaseGuideData;
  sectionPack?: R1SectionPack;
  motorisationsSchema?: Array<{
    marque_name: string;
    modele_name: string;
    type_name: string;
    link: string;
  }>;
  proofData?: {
    topMarques: string[];
    topEquipementiers: string[];
    motorisationsCount: number;
    modelsCount: number;
    periodeRange: string;
    topMotorCodes: string[];
  };
  r1Sources?: R1SourceMap;
  r1Images?: R1ImagesBySlot;
  relatedResources?: R1RelatedBlocksPayload | null;
  equipementiersSync?: {
    title?: string;
    items?: Array<{ title: string; description?: string; image?: string }>;
  } | null;
  // ⚡ Precomputed server-side (loader) instead of client useMemo — the DOMPurify
  // sanitize + regex classification only needs to run once (SSR), not a second
  // time during client hydration (INP fix — see extractEditorialBlocks call site)
  editorialBlocks: EditorialBlocks;
};

// Loader payload complet: sync + deferred Promises
type PiecesPageLoaderData = PiecesPageSyncData & {
  motorisations: Promise<GammePageDataV1["motorisations"] | null>;
  equipementiers: Promise<GammePageDataV1["equipementiers"] | null>;
  catalogueMameFamille: Promise<GammePageDataV1["catalogueMameFamille"] | null>;
  seoSwitches: Promise<GammePageDataV1["seoSwitches"] | null>;
};

export default function PiecesDetailPage() {
  const data = useLoaderData<
    typeof loader
  >() as unknown as PiecesPageLoaderData;
  const navigation = useNavigation();
  const navigate = useNavigate();
  // ⚡ Defer the vehicle-select navigation so the browser can paint the tap
  // feedback before React reconciles this page's full tree (INP fix)
  const [, startVehicleSelectTransition] = useTransition();

  // Nom de la gamme en minuscule pour les titres
  const n = (data.content?.pg_name || "pièce").toLowerCase();

  // Blocs éditoriaux par section narrative (6 H2), précalculés dans le loader
  // (SSR). DOMPurify.sanitize (~9,5KB) + regex ne s'exécutent donc plus une
  // seconde fois côté client à l'hydratation (INP fix — l'ancien useMemo
  // protégeait les re-renders suivants, mais pas ce premier passage client).
  const editorialBlocks = data.editorialBlocks;

  // FAQ unique fusionnée (éditorial + fallback statique)
  const mergedFaq = useMemo(
    () =>
      mergeFaqBlocks(
        editorialBlocks.faqSection,
        data.sectionPack?.sections.faq.data ?? R1_SELECTOR_FAQ,
      ),
    [editorialBlocks.faqSection, data.sectionPack?.sections.faq.data],
  );

  // Afficher un indicateur de chargement si les données sont en cours de chargement
  const isLoading = navigation.state === "loading";

  // 🚗 Véhicule sélectionné — côté client uniquement (évite cache poisoning SSR)
  const [selectedVehicle, setSelectedVehicle] = useState<VehicleCookie | null>(
    null,
  );

  useEffect(() => {
    setSelectedVehicle(getVehicleClient());
  }, []);

  // GA4: track view_item_list when R1 page loads
  useEffect(() => {
    if (data.content?.pg_name && data.gammeId) {
      import("~/utils/analytics").then(({ trackViewItemList }) => {
        trackViewItemList(
          `gamme-${data.gammeId}`,
          data.content?.pg_name || "",
          [],
        );
      });
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [data.gammeId]);

  useEffect(() => {
    if (isLoading) {
      logger.log("⏳ Chargement des données en cours...");
    }
  }, [isLoading]);

  // Dev-guard: détecte les doublons data-section + log source tracking
  useEffect(() => {
    if (process.env.NODE_ENV !== "development") return;
    const sections = document.querySelectorAll("[data-section]");
    const vals = [...sections]
      .map((s) => s.getAttribute("data-section"))
      .filter(Boolean) as string[];
    const dupes = [...new Set(vals.filter((v, i) => vals.indexOf(v) !== i))];
    if (dupes.length)
      console.error(`[R1] Duplicate sections: ${dupes.join(", ")}`);

    // R1 Source Tracking log (mount-only debug, data stable from loader)
    if (data?.r1Sources) {
      const entries = Object.values(data.r1Sources);
      const prompt = entries.filter((s) => s?.source === "prompt").length;
      const fallback = entries.filter((s) => s?.source === "fallback").length;
      const api = entries.filter((s) => s?.source === "api").length;
      console.log(
        `[R1 Sources] prompt=${prompt}, fallback=${fallback}, api=${api}`,
      );
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  if (!data || data.status !== 200) {
    return <ErrorGeneric />;
  }

  // Construire les breadcrumbs depuis l'API (déjà avec véhicule si présent)
  const breadcrumbs: Array<{ label: string; href: string; current?: boolean }> =
    data.breadcrumbs?.items.map((item) => ({
      label: item.label,
      href: item.href || "",
      current: item.current,
    })) || [
      { label: "Accueil", href: "/" },
      {
        label: data.content?.pg_name || "Pièce",
        current: true as const,
      },
    ];

  return (
    <div className="min-h-screen bg-neutral-50 font-body">
      <a
        href="#hero-v9"
        className="sr-only focus:not-sr-only focus:absolute focus:z-50 focus:top-4 focus:left-4 focus:bg-blue-500 focus:text-white focus:px-4 focus:py-2 focus:rounded-md focus:shadow-lg"
      >
        Aller au contenu principal
      </a>
      {/* Indicateur de chargement désormais géré globalement dans root.tsx
          (AppShell, navigation.state !== "idle") — évite un doublon de barre
          identique empilée sur cette route. */}
      <GammeHero
        gammeName={
          stripTags(data.sectionPack?.sections.hero.data.h1Override ?? "") ||
          stripTags(data.content?.h1 ?? "") ||
          data.content?.pg_name ||
          "Pièces auto"
        }
        familleTag={data.famille?.mf_name}
        subtitle={
          data.sectionPack?.sections.hero.data.heroSubtitle ||
          `Trouvez votre ${data.content?.pg_name?.toLowerCase() || "pièce"} compatible en quelques secondes`
        }
        pgPic={data.content?.pg_pic}
        r1HeroPath={data.r1Images?.HERO?.path}
        r1HeroAlt={data.r1Images?.HERO?.alt}
        breadcrumbs={breadcrumbs.map((b) => ({
          label: b.label,
          href: b.current ? undefined : b.href,
        }))}
        kpis={{
          motorisationsCount:
            data.proofData?.motorisationsCount ||
            data.performance?.motorisations_count ||
            0,
          modelsCount: data.proofData?.modelsCount || 0,
          equipCount: data.proofData?.topEquipementiers?.length || 0,
        }}
        onVehicleSelect={(vehicle) => {
          const brandSlug = `${vehicle.brand.marque_alias || normalizeAlias(vehicle.brand.marque_name)}-${vehicle.brand.marque_id}`;
          const modelSlug = `${vehicle.model.modele_alias || normalizeAlias(vehicle.model.modele_name)}-${vehicle.model.modele_id}`;
          const typeSlug = `${vehicle.type.type_alias || normalizeAlias(vehicle.type.type_name)}-${vehicle.type.type_id}`;
          const gammeSlug = `${data.content?.pg_alias || normalizeAlias(data.content?.pg_name || "")}-${data.gammeId}`;
          storeVehicleClient({
            marque_id: vehicle.brand.marque_id,
            marque_name: vehicle.brand.marque_name,
            marque_alias:
              vehicle.brand.marque_alias ||
              normalizeAlias(vehicle.brand.marque_name),
            modele_id: vehicle.model.modele_id,
            modele_name: vehicle.model.modele_name,
            modele_alias:
              vehicle.model.modele_alias ||
              normalizeAlias(vehicle.model.modele_name),
            type_id: vehicle.type.type_id,
            type_name: vehicle.type.type_name,
            type_alias:
              vehicle.type.type_alias || normalizeAlias(vehicle.type.type_name),
          });
          startVehicleSelectTransition(() => {
            navigate(
              `/pieces/${gammeSlug}/${brandSlug}/${modelSlug}/${typeSlug}.html`,
            );
          });
        }}
        selectedVehicle={selectedVehicle}
      />
      {/* Hero secondaire — Réassurance compacte + liens utiles (1 seul bloc, pas de redondance) */}
      <div className="relative py-4 px-4 sm:px-6 bg-slate-50 border-b border-slate-100">
        <div className="max-w-[1280px] mx-auto flex flex-wrap items-center justify-between gap-3">
          {/* Trust badges — texte compact inline */}
          <div className="flex flex-wrap items-center gap-x-5 gap-y-1 text-xs text-slate-500">
            <span className="flex items-center gap-1.5">
              <span className="w-1.5 h-1.5 rounded-full bg-green-500" />
              Compatibilité vérifiée
            </span>
            <span className="flex items-center gap-1.5">
              <span className="w-1.5 h-1.5 rounded-full bg-blue-500" />
              {SHIPPING_DELAY}
            </span>
            <span className="flex items-center gap-1.5">
              <span className="w-1.5 h-1.5 rounded-full bg-amber-500" />
              Retours 30 jours
            </span>
            <span className="flex items-center gap-1.5">
              <span className="w-1.5 h-1.5 rounded-full bg-primary" />
              Paiement sécurisé
            </span>
          </div>

          {/* Liens utiles — compact inline */}
          <div className="flex items-center gap-4 text-xs font-medium">
            {data.content?.buyingGuideHref && (
              <a
                href={data.content.buyingGuideHref}
                className="inline-flex items-center min-h-6 text-blue-600 hover:text-blue-800 transition-colors"
              >
                Guide d&apos;achat
              </a>
            )}
            {data.content?.conseilsHref && (
              <a
                href={data.content.conseilsHref}
                className="inline-flex items-center min-h-6 text-success hover:text-emerald-800 transition-colors"
              >
                Conseils entretien
              </a>
            )}
            <a
              href="/reference-auto"
              className="inline-flex items-center min-h-6 text-foreground hover:text-foreground transition-colors"
            >
              Fiche technique
            </a>
          </div>
        </div>
      </div>
      <GammeQuickNav />
      {/* ═══════════════════════════════════════════════════════
           H2 #1 — Trouver la bonne référence (maquette R1, mandat DS)
           Achat d'abord : compatibilités et motorisations → pages R2
           ═══════════════════════════════════════════════════════ */}
      <section
        id="reference"
        className="py-10 px-4 sm:px-6 bg-slate-50 cv-auto"
      >
        <div className="max-w-[1280px] mx-auto">
          <h2 className="text-2xl font-bold text-slate-900 mb-6">
            Trouver la bonne référence pour votre véhicule
          </h2>

          {/* Contenu éditorial "référence/commande". Liens soulignés au repos : sans soulignement, le
              lien « Conseils : … » ne se distinguait du texte que par sa couleur (1,44:1, WCAG 1.4.1,
              complément 8). Même décalage que .seo-internal-link ; .gamme-editorial (partagée) intacte. */}
          {editorialBlocks.referenceSection.length > 0 && (
            <div className="gamme-editorial text-sm text-slate-600 leading-relaxed space-y-3 mb-8 [&_a]:underline [&_a]:underline-offset-2">
              {editorialBlocks.referenceSection.map((block, i) => (
                <div key={i} dangerouslySetInnerHTML={{ __html: block }} />
              ))}
            </div>
          )}

          {/* Motorisations — composant premium avec search, logos, advice */}
          <Suspense
            fallback={
              <div className="h-96 bg-white/50 animate-pulse rounded-2xl" />
            }
          >
            <Await resolve={data.motorisations}>
              {(motorisations) => (
                <MotorisationsSection
                  motorisations={motorisations ?? undefined}
                  totalCount={data.performance?.motorisations_count}
                  hideTitle
                  compatibilitiesIntro={
                    data.sectionPack?.sections.motorisations.data
                      .compatibilitiesIntro ?? undefined
                  }
                  familleName={data.famille?.mf_name}
                  variant="R1"
                />
              )}
            </Await>
          </Suspense>
        </div>
      </section>
      {/* ═══════════════════════════════════════════════════════
           H2 #2 — Bien choisir votre {gamme}
           Types, critères, vérifications, erreurs à éviter
           ═══════════════════════════════════════════════════════ */}
      <section
        id="bien-choisir"
        className="py-10 px-4 sm:px-6 bg-white cv-auto"
      >
        <div className="max-w-[1280px] mx-auto">
          <h2 className="text-2xl font-bold text-slate-900 mb-6">
            Bien choisir votre {n}
          </h2>

          {/* Image TYPES + contenu éditorial — côte à côte si texte */}
          <div
            className={`${editorialBlocks.chooseSection.length > 0 ? "grid grid-cols-1 lg:grid-cols-2 gap-8" : ""} mb-8`}
          >
            {data.r1Images?.TYPES && (
              <div>
                <h3 className="text-lg font-semibold text-slate-800 mb-3">
                  Types de {n}
                </h3>
                <R1SlotImage
                  path={data.r1Images.TYPES.path}
                  alt={data.r1Images.TYPES.alt}
                  caption={data.r1Images.TYPES.caption}
                  aspect={data.r1Images.TYPES.aspect}
                  className={`rounded-2xl${editorialBlocks.chooseSection.length === 0 ? " max-w-2xl" : ""}`}
                />
              </div>
            )}
            {editorialBlocks.chooseSection.length > 0 && (
              <div className="gamme-editorial text-sm text-slate-600 leading-relaxed space-y-3 [&_a]:underline [&_a]:underline-offset-2">
                {editorialBlocks.chooseSection.map((block, i) => (
                  <div key={i} dangerouslySetInnerHTML={{ __html: block }} />
                ))}
              </div>
            )}
          </div>

          {/* Vérifications avant achat */}
          <GammeChecklist
            gammeName={data.content?.pg_name}
            items={data.sectionPack?.sections.safeTable.data?.map((row) => ({
              label: row.element,
              desc: row.howToCheck,
            }))}
            h2Override=" "
          />

          {/* Erreurs à éviter */}
          <GammeErrors
            errors={data.sectionPack?.sections.compatErrors.data}
            gammeName={data.content?.pg_name}
            h2Override=" "
          />
        </div>
      </section>
      {/* ═══════════════════════════════════════════════════════
           H2 #3 — Qualité, prix et marques
           Image PRICE, marques, fiche technique
           ═══════════════════════════════════════════════════════ */}
      <section
        id="qualite-prix"
        className="py-10 px-4 sm:px-6 bg-slate-50 cv-auto"
      >
        <div className="max-w-[1280px] mx-auto">
          <h2 className="text-2xl font-bold text-slate-900 mb-6">
            Qualité, prix et marques
          </h2>

          {/* Image PRICE + contenu éditorial — côte à côte si texte */}
          <div
            className={`${editorialBlocks.priceSection.length > 0 ? "grid grid-cols-1 lg:grid-cols-2 gap-8" : ""} mb-8`}
          >
            {/* Pas de h3 codé : « Niveaux de qualité » annonçait des gammes de
                prix que R1 n'expose pas (paliers = R6) ; la légende décrit l'image. */}
            {data.r1Images?.PRICE && (
              <div>
                <R1SlotImage
                  path={data.r1Images.PRICE.path}
                  alt={data.r1Images.PRICE.alt}
                  caption={data.r1Images.PRICE.caption}
                  aspect={data.r1Images.PRICE.aspect}
                  className={`rounded-2xl${editorialBlocks.priceSection.length === 0 ? " max-w-2xl" : ""}`}
                />
              </div>
            )}
            {editorialBlocks.priceSection.length > 0 && (
              <div className="gamme-editorial text-sm text-slate-600 leading-relaxed space-y-3 [&_a]:underline [&_a]:underline-offset-2">
                {editorialBlocks.priceSection.map((block, i) => (
                  <div key={i} dangerouslySetInnerHTML={{ __html: block }} />
                ))}
              </div>
            )}
          </div>

          {/* Équipementiers — rendu sync (pas Suspense, données déjà résolues) */}
          {data.equipementiersSync?.items &&
            data.equipementiersSync.items.length > 0 && (
              <EquipementiersSection
                equipementiers={{
                  title: data.equipementiersSync.title || "Équipementiers",
                  items: data.equipementiersSync.items.map(
                    (
                      e: {
                        title: string;
                        description?: string;
                        image?: string;
                      },
                      i: number,
                    ) => ({
                      pm_id: i,
                      pm_name: e.title,
                      pm_logo: e.image || "",
                      title: e.title,
                      image: e.image || "",
                      description: e.description || "",
                    }),
                  ),
                }}
                maxItems={8}
                hideTitle
              />
            )}
        </div>
      </section>
      {/* ═══════════════════════════════════════════════════════
           H2 #4 — Où se trouve et quand remplacer
           Image LOCATION, rôle, symptômes, entretien
           ═══════════════════════════════════════════════════════ */}
      <section id="emplacement" className="py-10 px-4 sm:px-6 bg-white cv-auto">
        <div className="max-w-[1280px] mx-auto">
          <h2 className="text-2xl font-bold text-slate-900 mb-6">
            Où se trouve le {n} et quand le remplacer
          </h2>

          {/* Image LOCATION + contenu éditorial — côte à côte si texte, sinon image seule */}
          {(() => {
            const hasLocationText =
              editorialBlocks.locationSection.length > 0 ||
              editorialBlocks.unmatched.length > 0;
            return (
              <div
                className={`${hasLocationText ? "grid grid-cols-1 lg:grid-cols-2 gap-8" : ""} mb-8`}
              >
                {data.r1Images?.LOCATION && (
                  <div>
                    <h3 className="text-lg font-semibold text-slate-800 mb-3">
                      Emplacement sur le véhicule
                    </h3>
                    <R1SlotImage
                      path={data.r1Images.LOCATION.path}
                      alt={data.r1Images.LOCATION.alt}
                      caption={data.r1Images.LOCATION.caption}
                      aspect={data.r1Images.LOCATION.aspect}
                      className="rounded-2xl max-w-2xl"
                    />
                  </div>
                )}
                {hasLocationText && (
                  <div className="gamme-editorial text-sm text-slate-600 leading-relaxed space-y-3 [&_a]:underline [&_a]:underline-offset-2">
                    {editorialBlocks.locationSection.map((block, i) => (
                      <div
                        key={i}
                        dangerouslySetInnerHTML={{ __html: block }}
                      />
                    ))}
                    {editorialBlocks.unmatched.map((block, i) => (
                      <div
                        key={`u-${i}`}
                        dangerouslySetInnerHTML={{ __html: block }}
                      />
                    ))}
                  </div>
                )}
              </div>
            );
          })()}
        </div>
      </section>
      {/* ═══════════════════════════════════════════════════════
           H2 #5 — Questions fréquentes (UNE SEULE)
           ═══════════════════════════════════════════════════════ */}
      <section id="faq" className="py-10 px-4 sm:px-6 bg-slate-50 cv-auto">
        <div className="max-w-[1280px] mx-auto">
          <GammeFaq
            items={mergedFaq}
            h2Override={data.sectionPack?.sections.faq.h2Override}
          />
        </div>
      </section>
      {/* Liens de sortie (décision 82) : diagnostic, puis R3 / famille / R2 */}
      <GammeDiagnosticCTA />
      {/* ═══════════════════════════════════════════════════════
           H2 #6 — Aller plus loin
           Maillage, famille, guide CTA
           ═══════════════════════════════════════════════════════ */}
      <section
        id="aller-plus-loin"
        className="py-10 px-4 sm:px-6 bg-white cv-auto"
      >
        <div className="max-w-[1280px] mx-auto">
          <h2 className="text-2xl font-bold text-slate-900 mb-6">
            Aller plus loin
          </h2>

          {/* Catalogue même famille — composant premium avec badges urgence et SEO switches */}
          <Suspense
            fallback={
              <div className="h-48 bg-white/50 animate-pulse rounded-2xl" />
            }
          >
            <Await resolve={data.catalogueMameFamille}>
              {(catalogueMameFamille) => (
                <CatalogueSection
                  catalogueMameFamille={catalogueMameFamille ?? undefined}
                  intro={
                    data.sectionPack?.sections.catalogue.data
                      .familyCrossSellIntro ?? undefined
                  }
                  variant="R1"
                  maxItems={12}
                  hideTitle
                />
              )}
            </Await>
          </Suspense>

          {/* Guide CTA */}
          <div id="guide-link">
            <GammeGuideCTA
              gammeName={data.content?.pg_name || "Pièces auto"}
              href={data.content?.conseilsHref}
            />
          </div>

          {/* Maillage contextuel */}
          {data.relatedResources?.blocks && (
            <R1RelatedBlocks blocks={data.relatedResources.blocks} />
          )}
        </div>
      </section>
      <LazyFooter />
    </div>
  );
}

// ============================================================
// ERROR BOUNDARY - Gestion des erreurs HTTP par status
// ============================================================
export function ErrorBoundary() {
  const error = useRouteError();

  if (isRouteErrorResponse(error)) {
    return (
      <ErrorGeneric
        status={error.status}
        message={error.statusText || error.data?.message}
      />
    );
  }

  return <ErrorGeneric />;
}
