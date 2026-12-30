import {
  type LoaderFunctionArgs,
  type MetaFunction,
  redirect,
  Outlet,
  useLoaderData,
  useRouteError,
  isRouteErrorResponse,
} from "react-router";
import { ErrorGeneric } from "~/components/errors/ErrorGeneric";
import { getInternalApiUrl } from "~/utils/internal-api.server";
import { logger } from "~/utils/logger";
import { createNoIndexMeta } from "~/utils/meta-helpers";
import { getOptionalUser } from "../auth/unified.server";
import { CommercialSidebar } from "../components/CommercialSidebar";

export const meta: MetaFunction = () =>
  createNoIndexMeta("Interface Commerciale - Commercial");

/**
 * Chiffres du menu, ou `null` s'ils sont illisibles : le menu n'affiche alors
 * aucun bloc, jamais des zéros. Seule la cause est journalisée, pas la réponse.
 */
async function loadSidebarStats(request: Request) {
  const unreadable = (cause: string) => {
    logger.warn(`[commercial] chiffres du menu illisibles (${cause})`);
    return null;
  };

  try {
    const response = await fetch(getInternalApiUrl("/api/dashboard/stats"), {
      headers: {
        "internal-call": "true",
        Cookie: request.headers.get("Cookie") || "",
      },
    });
    if (!response.ok) return unreadable(`HTTP ${response.status}`);

    const stats = await response.json();
    if (stats?.success !== true) return unreadable("success false");
    // DashboardService rend des zéros avec success: true quand la lecture des
    // commandes échoue : zéro commande au total vaut « illisible ».
    if (!stats.totalOrders) return unreadable("aucune commande comptée");
    return stats;
  } catch (error) {
    return unreadable(error instanceof Error ? error.name : "erreur inconnue");
  }
}

export async function loader({ request, context }: LoaderFunctionArgs) {
  const user = await getOptionalUser({ context });
  if (!user) throw redirect("/login");
  if (!user.level || user.level < 3) throw redirect("/unauthorized");

  return { user, stats: await loadSidebarStats(request) };
}

export default function CommercialLayout() {
  const { stats } = useLoaderData<typeof loader>();

  return (
    <div className="min-h-screen bg-background">
      <CommercialSidebar stats={stats || undefined} />
      <div className="lg:pl-64">
        <main className="min-h-screen">
          <Outlet />
        </main>
      </div>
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
