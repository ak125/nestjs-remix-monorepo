// 🎨 VERSION AMÉLIORÉE — PAGE CATALOGUE CONSTRUCTEUR
// Format: /constructeurs/{constructeur}-{id}.html
// Exemple: /constructeurs/bmw-33.html, /constructeurs/renault-140.html
//
// Rôle SEO : R7 - BRAND
// Intention : Hub marque constructeur

import {
  type LoaderFunctionArgs,
  type MetaFunction,
  useLoaderData,
  useRouteError,
  isRouteErrorResponse,
} from "react-router";

// SEO Page Role (Phase 5 - Quasi-Incopiable)
import { ErrorGeneric } from "~/components/errors/ErrorGeneric";
import { buildCacheHeaders } from "~/utils/cache-control";
import { logger } from "~/utils/logger";
import { getOgImageUrl } from "~/utils/og-image.utils";
import { PageRole, createPageRoleMeta } from "~/utils/page-role.types";
import { buildBrandPageContent } from "../components/constructeurs/brand-page-content";
import { BrandPage } from "../components/constructeurs/BrandPage";
import { brandApi } from "../services/api/brand.api";
import {
  type PopularVehicle,
  type PopularPart as ApiPopularPart,
} from "../types/brand.types";
import { getSelectorBrands } from "../utils/vehicle-brands.server";

/**
 * Handle export pour propager le rôle SEO au root Layout
 */
export const handle = {
  pageRole: createPageRoleMeta(PageRole.R7_BRAND, {
    clusterId: "constructeurs",
  }),
};

// ==========================================
// 📦 CACHE — 5min browser + 1h stale
// ==========================================

export const headers = buildCacheHeaders(
  "public, max-age=300, stale-while-revalidate=3600",
);

// ==========================================
// 🔄 META
// ==========================================

export const meta: MetaFunction<typeof loader> = ({
  loaderData: data,
  location,
}) => {
  if (!data || !data.seo) {
    return [{ title: "Pièces Auto" }];
  }

  const canonicalUrl =
    data.seo.canonical || `https://www.automecanik.com${location.pathname}`;
  const brand = data.brand;
  // Mêmes textes que la page : la FAQ et le guide balisés sont ceux affichés.
  const content = brand
    ? buildBrandPageContent(
        brand.marque_name,
        data.r7Content?.rendered_json?.blocks,
      )
    : null;

  // 🏭 Schema @graph UNIFIÉ pour page constructeur - BreadcrumbList + Organization + ItemLists
  const brandSchema =
    brand && content
      ? {
          "@context": "https://schema.org",
          "@graph": [
            // 0️⃣ BreadcrumbList - Fil d'ariane
            {
              "@type": "BreadcrumbList",
              "@id": `${canonicalUrl}#breadcrumb`,
              itemListElement: [
                {
                  "@type": "ListItem",
                  position: 1,
                  name: "Accueil",
                  item: "https://www.automecanik.com/",
                },
                // Niveau "Constructeurs" retiré (index /constructeurs → 404, ADR-084)
                {
                  "@type": "ListItem",
                  position: 2,
                  name: `Pièces ${brand.marque_name}`,
                  item: canonicalUrl,
                },
              ],
            },
            // 1️⃣ Organization - Le constructeur automobile
            {
              "@type": "Organization",
              "@id": `${canonicalUrl}#organization`,
              name: brand.marque_name,
              url: canonicalUrl,
              // ✅ Migration /img/* : URL absolue pour JSON-LD
              logo:
                brand.marque_logo ||
                `https://www.automecanik.com/img/uploads/constructeurs-automobiles/marques-logos/${brand.marque_alias}.webp`,
              additionalType: "https://schema.org/AutomotiveBusiness",
            },
            // 2️⃣ CollectionPage - La page catalogue
            {
              "@type": "CollectionPage",
              "@id": canonicalUrl,
              name: data.seo.title,
              description: data.seo.description,
              url: canonicalUrl,
              about: { "@id": `${canonicalUrl}#organization` },
              mainEntity: { "@id": `${canonicalUrl}#vehicles` },
              breadcrumb: { "@id": `${canonicalUrl}#breadcrumb` },
            },
            // 3️⃣ ItemList - Véhicules populaires de cette marque
            ...(data.popular_vehicles && data.popular_vehicles.length > 0
              ? [
                  {
                    "@type": "ItemList",
                    "@id": `${canonicalUrl}#vehicles`,
                    name: `Véhicules ${brand.marque_name} les plus recherchés`,
                    numberOfItems: data.popular_vehicles.length,
                    itemListElement: data.popular_vehicles
                      .slice(0, 10)
                      .map((vehicle: PopularVehicle, index: number) => ({
                        "@type": "ListItem",
                        position: index + 1,
                        item: {
                          "@type": "Car",
                          name: `${brand.marque_name} ${vehicle.modele_name} ${vehicle.type_name || ""}`.trim(),
                          brand: { "@type": "Brand", name: brand.marque_name },
                          model: vehicle.modele_name,
                          ...(vehicle.type_power_ps && {
                            vehicleEngine: {
                              "@type": "EngineSpecification",
                              enginePower: {
                                "@type": "QuantitativeValue",
                                value: vehicle.type_power_ps,
                                unitCode: "HP",
                              },
                            },
                          }),
                          ...(vehicle.vehicle_url && {
                            url: `https://www.automecanik.com${vehicle.vehicle_url}`,
                          }),
                          ...(vehicle.image_url && {
                            image: vehicle.image_url,
                          }),
                        },
                      })),
                  },
                ]
              : []),
            // 4️⃣ ItemList - Pièces populaires pour cette marque (sans @type:Product pour éviter erreur offers manquant)
            ...(data.popular_parts && data.popular_parts.length > 0
              ? [
                  {
                    "@type": "ItemList",
                    "@id": `${canonicalUrl}#parts`,
                    name: `Pièces ${brand.marque_name} populaires`,
                    numberOfItems: data.popular_parts.length,
                    itemListElement: data.popular_parts
                      .slice(0, 8)
                      .map((part: ApiPopularPart, index: number) => ({
                        "@type": "ListItem",
                        position: index + 1,
                        name: `${part.pg_name} ${brand.marque_name}`,
                        ...(part.part_url && {
                          url: `https://www.automecanik.com${part.part_url}`,
                        }),
                      })),
                  },
                ]
              : []),
            // 5️⃣ FAQPage - Questions fréquentes marque
            {
              "@type": "FAQPage",
              "@id": `${canonicalUrl}#faq`,
              mainEntity: content.faq.map(({ q, a }) => ({
                "@type": "Question",
                name: q,
                acceptedAnswer: { "@type": "Answer", text: a },
              })),
            },
            // 6️⃣ HowTo - Guide compatibilité en 3 étapes
            {
              "@type": "HowTo",
              "@id": `${canonicalUrl}#howto`,
              name: `Comment reconnaître votre version ${content.name} ?`,
              description: `Guide en 3 étapes pour identifier la pièce compatible avec votre véhicule ${brand.marque_name}.`,
              step: content.steps.map((step, index) => ({
                "@type": "HowToStep",
                position: index + 1,
                name: step.title,
                text: step.text,
              })),
            },
          ],
        }
      : null;

  return [
    { title: data.seo.title },
    { name: "description", content: data.seo.description },
    { name: "robots", content: data.seo.robots },
    { property: "og:title", content: data.seo.og_title },
    { property: "og:description", content: data.seo.og_description },
    { property: "og:image", content: getOgImageUrl(null, "selection") },
    { property: "og:image:width", content: "1200" },
    { property: "og:image:height", content: "630" },
    { tagName: "link", rel: "canonical", href: canonicalUrl },

    // 🏭 JSON-LD Schema Organization
    ...(brandSchema ? [{ "script:ld+json": brandSchema }] : []),
  ];
};

// ==========================================
// 🔄 LOADER
// ==========================================

export async function loader({ params }: LoaderFunctionArgs) {
  const brandSlug = params.brand; // ex: "bmw-33" (car extension .html est dans le nom de fichier)

  if (!brandSlug) {
    throw new Response("Brand not found", { status: 404 });
  }

  // Extraction ID depuis le slug (format: alias-ID)
  const match = brandSlug.match(/^(.*)-(\d+)$/);
  if (!match) {
    throw new Response("Invalid brand slug format", { status: 404 });
  }

  const marque_id = parseInt(match[2], 10);

  try {
    // ⚡ LCP/TTFB (audit 2026-07-14 §2C) : les deux appels loopback ne dépendent
    // que de marque_id → lancés en parallèle. getR7Content() ne rejette jamais
    // (return null interne) : si les gates ci-dessous throw, sa promesse en vol
    // est simplement abandonnée sans unhandled-rejection.
    const bestsellersPromise = brandApi.getBrandPageData(marque_id);
    const r7ContentPromise = brandApi.getR7Content(marque_id);
    // Ne rejette jamais non plus : liste vide, le sélecteur reprend dans le navigateur.
    const vehicleBrandsPromise = getSelectorBrands();

    const bestsellersResponse = await bestsellersPromise;

    if (!bestsellersResponse.success || !bestsellersResponse.data) {
      throw new Error("Failed to fetch brand data");
    }

    // 🔴 FIX GAP 410: Marque désactivée → 410 Gone
    if (bestsellersResponse.data.brand?.marque_display === 0) {
      throw new Response("Cette marque n'est plus disponible", {
        status: 410,
        headers: {
          "X-Robots-Tag": "noindex, follow",
          "Cache-Control": "public, max-age=3600",
        },
      });
    }

    // 🏭 R7 enriched content (optional overlay) — déjà en vol depuis le début
    const r7Content = await r7ContentPromise;

    return {
      ...bestsellersResponse.data,
      r7Content,
      vehicleBrands: await vehicleBrandsPromise,
    };
  } catch (error) {
    // Propager les Response HTTP (404, etc.) telles quelles
    if (error instanceof Response) {
      throw error;
    }
    logger.error("Erreur récupération bestsellers:", error);
    throw new Response("Marque non trouvée", { status: 404 });
  }
}

// ==========================================
// 🎨 COMPONENT
// ==========================================

export default function BrandCatalogPage() {
  const {
    brand,
    popular_parts,
    popular_vehicles,
    related_brands,
    popular_gammes,
    r7Content,
    vehicleBrands,
  } = useLoaderData<typeof loader>();

  return (
    <BrandPage
      key={brand.marque_id}
      brand={brand}
      content={buildBrandPageContent(
        brand.marque_name,
        r7Content?.rendered_json?.blocks,
        r7Content?.featured_models,
      )}
      gammes={popular_gammes ?? []}
      parts={popular_parts ?? []}
      vehicles={popular_vehicles ?? []}
      relatedBrands={related_brands ?? []}
      vehicleBrands={vehicleBrands}
    />
  );
}

export function ErrorBoundary() {
  const error = useRouteError();

  if (isRouteErrorResponse(error)) {
    return <ErrorGeneric status={error.status} message={error.data?.message} />;
  }

  return <ErrorGeneric />;
}
