/**
 * 🚀 SEO HUB - Dashboard Index
 *
 * Dashboard unifié affichant:
 * - Health Score global
 * - KPIs consolidés (Queue, Risks, Crawl, Content)
 * - Quick Actions
 * - Top Issues
 */

import {
  CockpitAlertsSchema,
  CockpitDashboardSchema,
  type CockpitMeasureKey,
} from "@repo/seo-types";
import {
  Activity,
  AlertTriangle,
  CheckCircle2,
  Clock,
  FileText,
  Package,
  RefreshCw,
  TrendingDown,
  TrendingUp,
  Zap,
  Eye,
  Bug,
  Link as LinkIcon,
} from "lucide-react";
import { useState } from "react";
import {
  type LoaderFunctionArgs,
  type ActionFunctionArgs,
  type MetaFunction,
  useLoaderData,
  useFetcher,
} from "react-router";
import {
  COCKPIT_STATUS_LABEL,
  CockpitMeasure,
  UnavailableNotice,
  formatScore,
} from "~/components/admin/seo/CockpitMeasure";
import { Badge } from "~/components/ui/badge";
import { Button } from "~/components/ui/button";
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "~/components/ui/card";
import { cn } from "~/lib/utils";
import { readCockpit } from "~/utils/cockpit-api.server";
import { getInternalApiUrl } from "~/utils/internal-api.server";
import { createNoIndexMeta } from "~/utils/meta-helpers";

export const meta: MetaFunction = () => createNoIndexMeta("SEO Hub - Admin");

/** Chaque source répond pour elle-même : une panne n'efface pas l'autre. */
export async function loader({ request }: LoaderFunctionArgs) {
  const [dashboard, alerts] = await Promise.all([
    readCockpit(
      request,
      "/api/admin/seo-cockpit/dashboard",
      CockpitDashboardSchema,
    ),
    readCockpit(
      request,
      "/api/admin/seo-cockpit/monitoring/alerts?limit=10",
      CockpitAlertsSchema,
    ),
  ]);
  return { dashboard, alerts };
}

export async function action({ request }: ActionFunctionArgs) {
  const formData = await request.formData();
  const intent = formData.get("intent") as string;
  const backendUrl = getInternalApiUrl("");
  const cookieHeader = request.headers.get("Cookie") || "";

  try {
    if (intent === "refresh-risks") {
      const res = await fetch(
        `${backendUrl}/api/admin/seo-cockpit/actions/refresh-risks`,
        {
          method: "POST",
          headers: { Cookie: cookieHeader },
        },
      );
      const result = await res.json();
      return {
        success: res.ok && result.success === true,
        message: result.data?.message || result.error || "Réponse sans détail",
      };
    }

    if (intent === "trigger-monitor") {
      const res = await fetch(
        `${backendUrl}/api/admin/seo-cockpit/actions/trigger-monitor`,
        {
          method: "POST",
          headers: { Cookie: cookieHeader },
        },
      );
      const result = await res.json();
      return {
        success: res.ok && result.success === true,
        message: result.data?.message || result.error || "Réponse sans détail",
      };
    }

    return { success: false, message: "Unknown action" };
  } catch (error) {
    return { success: false, message: "Erreur réseau" };
  }
}

export default function SeoHubDashboard() {
  const { dashboard, alerts } = useLoaderData<typeof loader>();
  const { data: board, cause } = dashboard;
  const fetcher = useFetcher<typeof action>();
  const [isRefreshing, setIsRefreshing] = useState(false);

  // Handle action result
  const handleAction = async (intent: string) => {
    setIsRefreshing(true);
    fetcher.submit({ intent }, { method: "POST" });
    setTimeout(() => setIsRefreshing(false), 2000);
  };

  const figure = (key: CockpitMeasureKey, className = "text-2xl") => (
    <CockpitMeasure
      measure={board?.mesures[key]}
      cause={cause}
      className={className}
    />
  );
  const brokenSources =
    alerts.data?.sources.filter((source) => source.statut !== "verifie") ?? [];

  const getStatusColor = (status: string | undefined) => {
    switch (status) {
      case "HEALTHY":
        return "from-green-500 to-emerald-600";
      case "WARNING":
        return "from-amber-500 to-orange-600";
      case "CRITICAL":
        return "from-red-500 to-rose-600";
      default:
        return "from-gray-400 to-gray-500";
    }
  };

  const getStatusIcon = (status: string | undefined) => {
    switch (status) {
      case "HEALTHY":
        return <CheckCircle2 className="h-8 w-8 text-white" />;
      case "WARNING":
        return <AlertTriangle className="h-8 w-8 text-white" />;
      case "CRITICAL":
        return <Bug className="h-8 w-8 text-white" />;
      default:
        return <Clock className="h-8 w-8 text-white" />;
    }
  };

  return (
    <div className="space-y-6">
      {/* Header with Health Score */}
      <div className="flex flex-col lg:flex-row gap-6">
        {/* Health Score Card */}
        <Card
          className={cn(
            "lg:w-72 bg-gradient-to-br text-white",
            getStatusColor(board?.status),
          )}
        >
          <CardHeader className="pb-2">
            <CardTitle className="text-white/90 text-sm font-medium">
              Santé SEO Globale
            </CardTitle>
          </CardHeader>
          <CardContent>
            <div className="flex items-center justify-between">
              <div>
                <div className={`${board ? "text-4xl" : "text-2xl"} font-bold`}>
                  {board ? formatScore(board.score) : "Indisponible"}
                </div>
                <div className="text-white/90 mt-1">
                  {board ? COCKPIT_STATUS_LABEL[board.status] : cause}
                </div>
              </div>
              {getStatusIcon(board?.status)}
            </div>
            {board && board.score.non_mesures.length > 0 && (
              <p className="mt-3 text-xs text-white/90">
                Non mesuré : {board.score.non_mesures.join(", ")}
              </p>
            )}
          </CardContent>
        </Card>

        {/* Quick Stats */}
        <div className="flex-1 grid grid-cols-2 lg:grid-cols-4 gap-4">
          <Card>
            <CardHeader className="pb-2">
              <CardTitle className="text-sm text-gray-500">
                Pages suivies
              </CardTitle>
            </CardHeader>
            <CardContent>{figure("totalUrls")}</CardContent>
          </Card>

          <Card className="border-amber-200 bg-amber-50">
            <CardHeader className="pb-2">
              <CardTitle className="text-sm text-amber-600">
                Pages à risque
              </CardTitle>
            </CardHeader>
            <CardContent>
              {figure("urlsAtRisk", "text-2xl text-amber-700")}
            </CardContent>
          </Card>

          <Card>
            <CardHeader className="pb-2">
              <CardTitle className="text-sm text-gray-500">
                Googlebot, 24 h
              </CardTitle>
            </CardHeader>
            <CardContent>{figure("crawl24h")}</CardContent>
          </Card>

          <Card>
            <CardHeader className="pb-2">
              <CardTitle className="text-sm text-gray-500">
                File de contrôle
              </CardTitle>
            </CardHeader>
            <CardContent>
              <dl className="space-y-1 text-sm">
                <div>
                  <dt className="inline text-gray-600">En attente : </dt>
                  <dd className="inline">{figure("queueWaiting", "")}</dd>
                </div>
                <div>
                  <dt className="inline text-gray-600">En échec : </dt>
                  <dd className="inline">{figure("queueFailed", "")}</dd>
                </div>
              </dl>
            </CardContent>
          </Card>
        </div>
      </div>

      {/* Risk Breakdown */}
      <Card>
        <CardHeader>
          <div className="flex items-center justify-between">
            <div>
              <CardTitle className="flex items-center gap-2">
                <AlertTriangle className="h-5 w-5 text-amber-500" />
                Répartition des Risques
              </CardTitle>
              <CardDescription>
                Problèmes mesurés, et ceux qui ne le sont pas encore
              </CardDescription>
            </div>
            <Button
              variant="outline"
              size="sm"
              onClick={() => handleAction("refresh-risks")}
              disabled={isRefreshing}
            >
              {isRefreshing ? (
                <RefreshCw className="h-4 w-4 mr-2 animate-spin" />
              ) : (
                <RefreshCw className="h-4 w-4 mr-2" />
              )}
              Rafraîchir
            </Button>
          </div>
        </CardHeader>
        <CardContent>
          <div className="grid grid-cols-2 lg:grid-cols-5 gap-4">
            {(
              [
                {
                  key: "confusionPairs",
                  label: "Pièces à ne pas confondre",
                  icon: Bug,
                  color: "red",
                },
                {
                  key: "riskOrphan",
                  label: "Orphelines",
                  icon: LinkIcon,
                  color: "orange",
                },
                {
                  key: "riskDuplicate",
                  label: "Doublons",
                  icon: FileText,
                  color: "amber",
                },
                {
                  key: "riskWeakCluster",
                  label: "Cluster faible",
                  icon: Package,
                  color: "yellow",
                },
                {
                  key: "riskLowCrawl",
                  label: "Crawl faible",
                  icon: TrendingDown,
                  color: "gray",
                },
              ] as const
            ).map(({ key, label, icon: Icon, color }) => (
              <div
                key={key}
                className={`p-4 rounded-lg bg-${color}-50 border border-${color}-200`}
              >
                <div className="flex items-center gap-2 mb-2">
                  <Icon className={`h-4 w-4 text-${color}-600`} />
                  <span className={`text-sm font-medium text-${color}-700`}>
                    {label}
                  </span>
                </div>
                {figure(key, `text-2xl text-${color}-800`)}
              </div>
            ))}
          </div>
        </CardContent>
      </Card>

      {/* Content Stats + Recent Alerts */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Content Stats */}
        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <FileText className="h-5 w-5 text-foreground" />
              Statistiques Contenu
            </CardTitle>
          </CardHeader>
          <CardContent>
            <div className="space-y-4">
              <div className="flex items-center justify-between p-3 bg-muted rounded-lg">
                <div className="flex items-center gap-3">
                  <div className="p-2 bg-muted rounded">
                    <Eye className="h-4 w-4 text-foreground" />
                  </div>
                  <span className="font-medium text-foreground">
                    Références (R4)
                  </span>
                </div>
                <div className="text-right">{figure("r4References", "")}</div>
              </div>

              <div className="flex items-center justify-between p-3 bg-muted rounded-lg">
                <div className="flex items-center gap-3">
                  <div className="p-2 bg-muted rounded">
                    <Zap className="h-4 w-4 text-foreground" />
                  </div>
                  <span className="font-medium text-foreground">
                    Diagnostics (R5)
                  </span>
                </div>
                <div className="text-right">{figure("r5Diagnostics", "")}</div>
              </div>

              <div className="flex items-center justify-between p-3 bg-pink-50 rounded-lg">
                <div className="flex items-center gap-3">
                  <div className="p-2 bg-pink-100 rounded">
                    <FileText className="h-4 w-4 text-pink-600" />
                  </div>
                  <span className="font-medium text-pink-900">Conseils</span>
                </div>
                <div className="text-right">{figure("blogArticles", "")}</div>
              </div>
            </div>
          </CardContent>
        </Card>

        {/* Recent Alerts */}
        <Card>
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <Activity className="h-5 w-5 text-red-500" />
              Alertes
            </CardTitle>
            <CardDescription>
              10 premières alertes, établies à la lecture
            </CardDescription>
          </CardHeader>
          <CardContent>
            {alerts.data === null ? (
              <UnavailableNotice
                title="Alertes indisponibles"
                cause={alerts.cause}
              />
            ) : alerts.data.alertes.length === 0 ? (
              brokenSources.length === 0 && (
                <div className="text-center py-8 text-gray-500">
                  <CheckCircle2 className="h-12 w-12 text-green-400 mx-auto mb-2" />
                  Aucune alerte active
                </div>
              )
            ) : (
              <div className="space-y-2 max-h-64 overflow-y-auto">
                {alerts.data.alertes.map((alert) => (
                  <div
                    key={alert.id}
                    className={cn(
                      "p-3 rounded-lg border text-sm",
                      alert.severity === "HIGH"
                        ? "bg-red-50 border-red-200"
                        : alert.severity === "MEDIUM"
                          ? "bg-amber-50 border-amber-200"
                          : "bg-gray-50 border-gray-200",
                    )}
                  >
                    <div className="flex items-start justify-between gap-2">
                      <div className="flex-1">
                        <div className="font-medium text-gray-900">
                          {alert.message}
                        </div>
                        {alert.url && (
                          <div className="text-xs text-gray-500 truncate mt-1">
                            {alert.url}
                          </div>
                        )}
                      </div>
                      <Badge
                        variant={
                          alert.severity === "HIGH"
                            ? "destructive"
                            : "secondary"
                        }
                        className="text-xs"
                      >
                        {alert.type}
                      </Badge>
                    </div>
                  </div>
                ))}
              </div>
            )}
            {brokenSources.map((source) => (
              <UnavailableNotice
                key={source.source}
                title={`Source non lue, ${source.source}`}
                cause={source.cause ?? source.statut}
              />
            ))}
          </CardContent>
        </Card>
      </div>

      {/* Quick Actions */}
      <Card>
        <CardHeader>
          <CardTitle>Actions Rapides</CardTitle>
        </CardHeader>
        <CardContent>
          {fetcher.data && (
            <p
              role="status"
              className={cn(
                "mb-3 text-sm",
                fetcher.data.success ? "text-green-700" : "text-red-700",
              )}
            >
              {fetcher.data.message}
            </p>
          )}
          <div className="flex flex-wrap gap-3">
            <Button
              variant="outline"
              onClick={() => handleAction("trigger-monitor")}
              disabled={isRefreshing}
            >
              <Activity className="h-4 w-4 mr-2" />
              Déclencher Monitoring
            </Button>
            <Button variant="outline" asChild>
              <a href="/admin/gammes-seo">
                <Package className="h-4 w-4 mr-2" />
                Gérer Gammes SEO
              </a>
            </Button>
            <Button variant="outline" asChild>
              <a href="/admin/seo-hub/monitoring">
                <TrendingUp className="h-4 w-4 mr-2" />
                Voir Monitoring
              </a>
            </Button>
          </div>
        </CardContent>
      </Card>
    </div>
  );
}
