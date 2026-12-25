/**
 * 🏷️ LAYOUT BRANDS
 *
 * Layout pour toutes les pages marques automobiles
 * Route: /brands/*
 */

import {
  type MetaFunction,
  Outlet,
  useRouteError,
  isRouteErrorResponse,
} from "react-router";
import { ErrorGeneric } from "~/components/errors/ErrorGeneric";
import { buildCacheHeaders } from "~/utils/cache-control";

// Les erreurs des routes filles s'affichent ici : sans cet export, elles
// prendraient le cache de la racine et n'auraient pas de noindex.
export const headers = buildCacheHeaders("private, max-age=60", {
  defaultErrorRobots: "noindex, follow",
});

export const meta: MetaFunction = () => [
  { title: "Marques Automobiles - Catalogue | Automecanik" },
  {
    name: "description",
    content:
      "Explorez notre catalogue par marque automobile. Pièces détachées pour toutes marques et modèles.",
  },
  { name: "robots", content: "index, follow" },
  { property: "og:title", content: "Marques Automobiles | Automecanik" },
  {
    property: "og:description",
    content:
      "Explorez notre catalogue par marque automobile. Pièces détachées pour toutes marques et modèles.",
  },
  { property: "og:type", content: "website" },
];

export default function BrandsLayout() {
  return (
    <div className="min-h-screen bg-gray-50">
      {/* Header global brands */}
      <div className="bg-white border-b border-gray-200">
        <div className="max-w-7xl mx-auto px-4">
          <div className="flex items-center justify-center py-4">
            <div className="text-center">
              {/* Chaque page brands.* porte son propre H1. */}
              <p className="font-heading text-2xl font-bold tracking-tight text-gray-900">
                Catalogue Marques Automobiles
              </p>
              <p className="text-gray-600 text-sm">
                Explorez nos marques, modèles et motorisations
              </p>
            </div>
          </div>
        </div>
      </div>

      {/* Contenu des pages */}
      <Outlet />
    </div>
  );
}

// ============================================================
// ERROR BOUNDARY - Gestion des erreurs HTTP
// ============================================================
export function ErrorBoundary() {
  const error = useRouteError();

  if (isRouteErrorResponse(error)) {
    return <ErrorGeneric status={error.status} message={error.data?.message} />;
  }

  return <ErrorGeneric />;
}
