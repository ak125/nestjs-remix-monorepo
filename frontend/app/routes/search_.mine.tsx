/**
 * 🔍 RECHERCHE PAR CODE MINE
 *
 * Route: /search/mine. Le « _ » du nom de fichier la sort de search.tsx, qui n'a
 * pas d'<Outlet /> : imbriquée, cette page ne s'affichait jamais.
 */

import { Search, Car, AlertCircle, ArrowRight } from "lucide-react";
import { type ReactNode, useState } from "react";
import {
  type LoaderFunctionArgs,
  type MetaFunction,
  data,
  useLoaderData,
  Form,
  Link,
  useRouteError,
  isRouteErrorResponse,
} from "react-router";
import { ErrorGeneric } from "~/components/errors/ErrorGeneric";
import { Button } from "~/components/ui/button";
import { Card, CardContent, CardHeader } from "~/components/ui/card";
import { Input } from "~/components/ui/input";
import { getInternalApiUrl } from "~/utils/internal-api.server";
import { logger } from "~/utils/logger";
import { normalizeAlias, normalizeTypeAlias } from "~/utils/url-builder.utils";

/**
 * 🔍 SEO Meta Tags - noindex pour recherche code mine
 */
export const meta: MetaFunction = () => [
  { title: "Recherche par code mine | Identifier votre véhicule" },
  {
    name: "description",
    content:
      "Recherchez votre véhicule par code mine pour trouver les pièces compatibles.",
  },
  { name: "robots", content: "noindex, nofollow" }, // Recherche non indexée
  {
    tagName: "link",
    rel: "canonical",
    href: "https://www.automecanik.com/search/mine",
  },
];

/** Une motorisation rendue par `/api/vehicles/search/mine/:code`. */
interface MineVehicle {
  typeId: number;
  typeName: string;
  typeAlias: string | null;
  powerPs: number | null;
  fuel: string | null;
  yearFrom: number | null;
  yearTo: number | null;
  modelId: number;
  modelName: string;
  modelAlias: string | null;
  brandId: number;
  brandName: string;
  brandAlias: string | null;
}

type SearchState =
  | { status: "idle" | "invalid" | "unavailable"; searchTerm: string }
  | {
      status: "done";
      searchTerm: string;
      vehicles: MineVehicle[];
      unlisted: number;
    };

/** Panne : 503 et message dédié, jamais « aucun véhicule ». */
function unavailable(searchTerm: string) {
  return data<SearchState>(
    { status: "unavailable", searchTerm },
    { status: 503, headers: { "Cache-Control": "no-store" } },
  );
}

export async function loader({ request }: LoaderFunctionArgs) {
  const searchTerm = (new URL(request.url).searchParams.get("code") ?? "")
    .replace(/\s/g, "")
    .toUpperCase();

  if (!searchTerm) {
    return data<SearchState>({ status: "idle", searchTerm });
  }

  try {
    const response = await fetch(
      getInternalApiUrl(
        `/api/vehicles/search/mine/${encodeURIComponent(searchTerm)}`,
      ),
      { headers: { Accept: "application/json" } },
    );

    if (response.status === 400) {
      return data<SearchState>({ status: "invalid", searchTerm });
    }
    if (!response.ok) {
      logger.error("Recherche Type Mine : réponse API", response.status);
      return unavailable(searchTerm);
    }

    const result = await response.json();
    if (!Array.isArray(result?.vehicles)) {
      logger.error("Recherche Type Mine : réponse API sans liste de véhicules");
      return unavailable(searchTerm);
    }

    return data<SearchState>({
      status: "done",
      searchTerm,
      vehicles: result.vehicles,
      unlisted: result.unlisted ?? 0,
    });
  } catch (error) {
    logger.error("Recherche Type Mine en échec :", error);
    return unavailable(searchTerm);
  }
}

function vehicleUrl(vehicle: MineVehicle): string {
  const brand = vehicle.brandAlias || normalizeAlias(vehicle.brandName);
  const model = vehicle.modelAlias || normalizeAlias(vehicle.modelName);
  const type = normalizeTypeAlias(
    vehicle.typeAlias,
    vehicle.typeName,
    vehicle.typeId,
  );
  return `/constructeurs/${brand}-${vehicle.brandId}/${model}-${vehicle.modelId}/${type}-${vehicle.typeId}.html`;
}

function vehicleDetails({
  powerPs,
  fuel,
  yearFrom,
  yearTo,
}: MineVehicle): string {
  let period: string | null = null;
  if (yearFrom && yearTo) period = `de ${yearFrom} à ${yearTo}`;
  else if (yearFrom) period = `depuis ${yearFrom}`;
  else if (yearTo) period = `jusqu'en ${yearTo}`;

  return [powerPs ? `${powerPs} ch` : null, fuel, period]
    .filter(Boolean)
    .join(" · ");
}

function VehicleSummary({ vehicle }: { vehicle: MineVehicle }) {
  return (
    <span className="min-w-0">
      <span className="block font-semibold text-gray-900">
        {vehicle.brandName} {vehicle.modelName} {vehicle.typeName}
      </span>
      <span className="block text-sm text-gray-600">
        {vehicleDetails(vehicle)}
      </span>
    </span>
  );
}

/** Issues proposées à qui n'a pas trouvé son véhicule. */
function OtherWays() {
  return (
    <div className="flex flex-wrap gap-3">
      <Button asChild variant="outline">
        <Link to="/">Choisir par marque et modèle</Link>
      </Button>
      <Button asChild variant="outline">
        <Link to="/contact">Nous contacter</Link>
      </Button>
    </div>
  );
}

function Notice({ title, children }: { title: string; children: ReactNode }) {
  return (
    <Card role="status">
      <CardContent className="p-6 space-y-4">
        <div className="flex items-start gap-3">
          <AlertCircle
            className="h-5 w-5 mt-0.5 shrink-0 text-gray-700"
            aria-hidden="true"
          />
          <div>
            <h2 className="text-lg font-semibold text-gray-900">{title}</h2>
            <p className="text-sm text-gray-600">{children}</p>
          </div>
        </div>
        <OtherWays />
      </CardContent>
    </Card>
  );
}

function SearchOutcome({ state }: { state: SearchState }) {
  const { searchTerm } = state;

  if (state.status === "invalid") {
    return (
      <Notice title="Numéro incomplet">
        Recopiez le numéro en entier, tel qu'il figure sur votre carte grise.
      </Notice>
    );
  }
  if (state.status === "unavailable") {
    return (
      <Notice title="Recherche momentanément indisponible">
        Nous n'avons pas pu vérifier le numéro {searchTerm}. Réessayez dans
        quelques instants : cela ne veut pas dire que votre véhicule est absent.
      </Notice>
    );
  }
  if (state.status !== "done") return null;

  const { vehicles, unlisted } = state;
  if (vehicles.length === 0) {
    return unlisted > 0 ? (
      <Notice title="Véhicule absent de notre catalogue">
        Le numéro {searchTerm} est connu, mais la motorisation qu'il désigne
        n'est pas présentée sur le site.
      </Notice>
    ) : (
      <Notice title={`Aucun véhicule trouvé pour ${searchTerm}`}>
        Vérifiez les lettres et les chiffres : un 0 et un O, ou un 1 et un I, se
        confondent facilement.
      </Notice>
    );
  }

  const single = vehicles.length === 1 ? vehicles[0] : null;
  return (
    <Card>
      <CardHeader>
        <h2 className="text-lg font-semibold">
          {single
            ? `Un véhicule correspond à ${searchTerm}`
            : `${vehicles.length} motorisations correspondent à ${searchTerm}`}
        </h2>
        <p className="text-sm text-gray-600">
          {single
            ? "Vérifiez qu'il s'agit bien du vôtre."
            : "Choisissez la vôtre : la puissance et les années les distinguent."}
        </p>
      </CardHeader>
      <CardContent className="space-y-4">
        {single ? (
          <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
            <VehicleSummary vehicle={single} />
            <Button
              asChild
              className="bg-cta hover:bg-cta-hover text-navy font-semibold"
            >
              <Link to={vehicleUrl(single)}>
                Voir les pièces de ce véhicule
                <ArrowRight aria-hidden="true" />
              </Link>
            </Button>
          </div>
        ) : (
          <ul className="space-y-2">
            {vehicles.map((vehicle) => (
              <li key={vehicle.typeId}>
                <Link
                  to={vehicleUrl(vehicle)}
                  className="flex min-h-[44px] items-center justify-between gap-3 rounded-lg border border-gray-300 px-4 py-3 hover:bg-gray-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
                >
                  <VehicleSummary vehicle={vehicle} />
                  <ArrowRight
                    className="h-4 w-4 shrink-0 text-gray-600"
                    aria-hidden="true"
                  />
                </Link>
              </li>
            ))}
          </ul>
        )}
        {unlisted > 0 && (
          <p className="text-sm text-gray-600">
            {unlisted === 1
              ? "Ce numéro désigne aussi une motorisation absente de notre catalogue."
              : `Ce numéro désigne aussi ${unlisted} motorisations absentes de notre catalogue.`}{" "}
            Si vous ne reconnaissez pas la vôtre, contactez-nous avant de
            commander.
          </p>
        )}
        <div className="space-y-3 border-t pt-4">
          <p className="text-sm text-gray-600">Ce n'est pas votre véhicule ?</p>
          <OtherWays />
        </div>
      </CardContent>
    </Card>
  );
}

export default function SearchMinePage() {
  const state = useLoaderData<typeof loader>();
  const { searchTerm } = state;
  const [mineCode, setMineCode] = useState(searchTerm);

  return (
    <div className="max-w-4xl mx-auto px-4 py-8">
      <div className="mb-8">
        <div className="flex items-center gap-3 mb-4">
          <Car className="h-8 w-8 text-blue-600" aria-hidden="true" />
          <h1 className="text-3xl font-bold text-gray-900">
            Recherche par code mine
          </h1>
        </div>
        <p className="text-gray-600">
          Saisissez le Type Mine ou le CNIT de votre carte grise pour retrouver
          votre véhicule.
        </p>
      </div>

      {/* Réponse avant le formulaire : visible sans défiler sur téléphone */}
      <SearchOutcome state={state} />

      {/* Formulaire de recherche */}
      <Card className="my-8">
        <CardContent className="p-6">
          <Form method="get" className="space-y-3">
            <label
              htmlFor="mine-code"
              className="flex items-center gap-2 font-semibold text-gray-900"
            >
              <Search className="h-5 w-5" aria-hidden="true" />
              Code mine
            </label>
            <div className="flex flex-col gap-3 sm:flex-row">
              <Input
                id="mine-code"
                type="text"
                name="code"
                value={mineCode}
                onChange={(e) =>
                  setMineCode(e.target.value.replace(/\s/g, "").toUpperCase())
                }
                placeholder="Ex : M10RENVP000N038"
                className="h-11 shrink-0 font-mono text-base uppercase sm:flex-1"
                pattern="[A-Z0-9]{5,20}"
                title="5 à 20 lettres et chiffres"
                maxLength={20}
                autoComplete="off"
                required
              />
              <Button type="submit" className="px-8" disabled={!mineCode}>
                <Search aria-hidden="true" />
                Rechercher
              </Button>
            </div>
            <p className="text-sm text-gray-600">
              Lettres et chiffres, sans espace.
            </p>
          </Form>
        </CardContent>
      </Card>

      {/* Aide */}
      {state.status === "idle" && (
        <Card className="bg-gray-50">
          <CardHeader>
            <h2 className="text-lg font-semibold">
              Qu'est-ce qu'un code mine ?
            </h2>
          </CardHeader>
          <CardContent className="space-y-3 text-gray-600">
            <p>
              C'est le numéro d'homologation de votre véhicule. Il figure sur la
              carte grise, case D.2.1 (CNIT), ou à la ligne « Type » des
              anciennes cartes grises.
            </p>
            <p>
              Un même numéro peut désigner plusieurs motorisations : dans ce
              cas, nous vous les montrons toutes et vous choisissez la vôtre.
            </p>
          </CardContent>
        </Card>
      )}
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
