/**
 * 🔍 SEO HUB - MONITORING
 *
 * Page de monitoring unifiée:
 * - Activité Crawl (Googlebot)
 * - Changements d'indexation
 * - Alertes consolidées
 * - Pièces à ne pas confondre
 */

import {
  ConfusionPairSchema,
  CrawlActivityDaySchema,
  IndexChangesSchema,
} from "@repo/seo-types";
import {
  AlertTriangle,
  Bot,
  ChevronDown,
  ChevronUp,
  Clock,
  Eye,
  FileText,
  RefreshCw,
} from "lucide-react";
import { useState } from "react";
import {
  type LoaderFunctionArgs,
  type MetaFunction,
  useLoaderData,
  useSearchParams,
} from "react-router";
import { z } from "zod";
import {
  UnavailableNotice,
  formatCockpitDate,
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
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "~/components/ui/select";
import { cn } from "~/lib/utils";
import { readCockpit } from "~/utils/cockpit-api.server";
import { createNoIndexMeta } from "~/utils/meta-helpers";

const ConfusionsSchema = z.object({
  paires: z.array(ConfusionPairSchema),
  total: z.number().nullable(),
});

export const meta: MetaFunction = () =>
  createNoIndexMeta("Monitoring SEO - Admin");

export async function loader({ request }: LoaderFunctionArgs) {
  const url = new URL(request.url);
  const days = url.searchParams.get("days") || "30";
  const base = "/api/admin/seo-cockpit/monitoring";
  const [crawl, index, confusions] = await Promise.all([
    readCockpit(
      request,
      `${base}/crawl?days=${encodeURIComponent(days)}`,
      z.array(CrawlActivityDaySchema),
    ),
    readCockpit(request, `${base}/index?limit=50`, IndexChangesSchema),
    readCockpit(request, `${base}/confusions?limit=100`, ConfusionsSchema),
  ]);
  return { crawl, index, confusions };
}

export default function SeoHubMonitoring() {
  const { crawl, index, confusions } = useLoaderData<typeof loader>();
  const crawlActivity = crawl.data ?? [];
  const indexChanges = index.data?.changements ?? [];
  const indexState = index.data?.source;
  const pairs = confusions.data?.paires ?? [];
  const [searchParams, setSearchParams] = useSearchParams();
  const [expandedSection, setExpandedSection] = useState<string | null>(
    "crawl",
  );

  const days = searchParams.get("days") || "30";

  const handleDaysChange = (value: string) => {
    const params = new URLSearchParams(searchParams);
    params.set("days", value);
    setSearchParams(params);
  };

  // Calculate crawl stats
  const totalCrawls = crawlActivity.reduce((acc, d) => acc + d.count, 0);
  // Moyenne pondérée : un jour à trois visites ne pèse pas autant qu'un jour à mille.
  const avgResponseMs =
    totalCrawls > 0
      ? Math.round(
          crawlActivity.reduce((acc, d) => acc + d.avgResponseMs * d.count, 0) /
            totalCrawls,
        )
      : null;
  // Aucun jour enregistré : le suivi est absent, ce n'est pas zéro visite.
  const crawlCause =
    crawl.cause ??
    (crawlActivity.length === 0 ? "aucun passage enregistré" : null);

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-gray-900">Monitoring SEO</h1>
          <p className="text-gray-600">Activité crawl, indexation et alertes</p>
        </div>
        <div className="flex items-center gap-3">
          <Select value={days} onValueChange={handleDaysChange}>
            <SelectTrigger className="w-32">
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="7">7 jours</SelectItem>
              <SelectItem value="14">14 jours</SelectItem>
              <SelectItem value="30">30 jours</SelectItem>
              <SelectItem value="60">60 jours</SelectItem>
              <SelectItem value="90">90 jours</SelectItem>
            </SelectContent>
          </Select>
          <Button variant="outline" onClick={() => window.location.reload()}>
            <RefreshCw className="h-4 w-4 mr-2" />
            Rafraîchir
          </Button>
        </div>
      </div>

      {/* Quick Stats */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        <Card>
          <CardHeader className="pb-2">
            <CardTitle className="text-sm text-gray-500 flex items-center gap-2">
              <Bot className="h-4 w-4" />
              Crawls ({days}j)
            </CardTitle>
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">
              {crawlCause
                ? crawl.cause
                  ? "Indisponible"
                  : "Non mesuré"
                : totalCrawls.toLocaleString("fr-FR")}
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="pb-2">
            <CardTitle className="text-sm text-gray-500 flex items-center gap-2">
              <Clock className="h-4 w-4" />
              Temps moyen
            </CardTitle>
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">
              {avgResponseMs === null ? "—" : `${avgResponseMs} ms`}
            </div>
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="pb-2">
            <CardTitle className="text-sm text-gray-500 flex items-center gap-2">
              <FileText className="h-4 w-4" />
              Changements index
            </CardTitle>
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">
              {index.data === null
                ? "Indisponible"
                : indexState?.statut === "non_mesure"
                  ? "Non mesuré"
                  : indexChanges.length}
            </div>
            <p className="text-xs text-gray-500">
              {index.cause ?? indexState?.cause}
              {indexState?.observe_le &&
                ` ; dernier relevé le ${formatCockpitDate(indexState.observe_le)}`}
            </p>
          </CardContent>
        </Card>

        <Card className="border-amber-200 bg-amber-50">
          <CardHeader className="pb-2">
            <CardTitle className="text-sm text-amber-600 flex items-center gap-2">
              <AlertTriangle className="h-4 w-4" />
              Pièces à ne pas confondre
            </CardTitle>
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold text-amber-700">
              {confusions.data
                ? (confusions.data.total ?? pairs.length)
                : "Indisponible"}
            </div>
          </CardContent>
        </Card>
      </div>

      {/* Crawl Activity */}
      <Card>
        <CardHeader
          className="cursor-pointer"
          onClick={() =>
            setExpandedSection(expandedSection === "crawl" ? null : "crawl")
          }
        >
          <div className="flex items-center justify-between">
            <div>
              <CardTitle className="flex items-center gap-2">
                <Bot className="h-5 w-5 text-blue-500" />
                Activité Crawl Googlebot
              </CardTitle>
              <CardDescription>
                Historique des visites du robot Google
              </CardDescription>
            </div>
            {expandedSection === "crawl" ? (
              <ChevronUp className="h-5 w-5 text-gray-400" />
            ) : (
              <ChevronDown className="h-5 w-5 text-gray-400" />
            )}
          </div>
        </CardHeader>
        {expandedSection === "crawl" && (
          <CardContent>
            {crawlCause ? (
              <UnavailableNotice
                title={crawl.cause ? "Crawl indisponible" : "Crawl non mesuré"}
                cause={crawlCause}
              />
            ) : (
              <div className="overflow-x-auto">
                <table className="w-full text-sm">
                  <thead className="bg-gray-50">
                    <tr>
                      <th className="px-4 py-3 text-left">Date</th>
                      <th className="px-4 py-3 text-right">Requêtes</th>
                      <th className="px-4 py-3 text-right">Temps moy.</th>
                      <th className="px-4 py-3 text-center">2xx</th>
                      <th className="px-4 py-3 text-center">3xx</th>
                      <th className="px-4 py-3 text-center">4xx</th>
                      <th className="px-4 py-3 text-center">5xx</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y">
                    {crawlActivity.slice(0, 14).map((day, i) => (
                      <tr key={i} className="hover:bg-gray-50">
                        <td className="px-4 py-3 font-medium">
                          {new Date(day.date).toLocaleDateString("fr-FR")}
                        </td>
                        <td className="px-4 py-3 text-right">
                          {day.count.toLocaleString()}
                        </td>
                        <td className="px-4 py-3 text-right">
                          {day.avgResponseMs} ms
                        </td>
                        <td className="px-4 py-3 text-center">
                          <Badge
                            variant="outline"
                            className="bg-green-50 text-green-700"
                          >
                            {day.status2xx}
                          </Badge>
                        </td>
                        <td className="px-4 py-3 text-center">
                          <Badge
                            variant="outline"
                            className="bg-blue-50 text-blue-700"
                          >
                            {day.status3xx}
                          </Badge>
                        </td>
                        <td className="px-4 py-3 text-center">
                          {day.status4xx > 0 ? (
                            <Badge
                              variant="outline"
                              className="bg-amber-50 text-amber-700"
                            >
                              {day.status4xx}
                            </Badge>
                          ) : (
                            <span className="text-gray-300">-</span>
                          )}
                        </td>
                        <td className="px-4 py-3 text-center">
                          {day.status5xx > 0 ? (
                            <Badge variant="destructive">{day.status5xx}</Badge>
                          ) : (
                            <span className="text-gray-300">-</span>
                          )}
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </CardContent>
        )}
      </Card>

      {/* Index Changes */}
      <Card>
        <CardHeader
          className="cursor-pointer"
          onClick={() =>
            setExpandedSection(expandedSection === "index" ? null : "index")
          }
        >
          <div className="flex items-center justify-between">
            <div>
              <CardTitle className="flex items-center gap-2">
                <Eye className="h-5 w-5 text-foreground" />
                Changements d'Indexation
              </CardTitle>
              <CardDescription>
                URLs dont le statut d'indexation a changé
              </CardDescription>
            </div>
            {expandedSection === "index" ? (
              <ChevronUp className="h-5 w-5 text-gray-400" />
            ) : (
              <ChevronDown className="h-5 w-5 text-gray-400" />
            )}
          </div>
        </CardHeader>
        {expandedSection === "index" && (
          <CardContent>
            {index.data === null || indexState?.statut === "non_mesure" ? (
              <UnavailableNotice
                title={
                  index.data
                    ? "Indexation non mesurée"
                    : "Relevés indisponibles"
                }
                cause={index.cause ?? indexState?.cause ?? ""}
              />
            ) : indexChanges.length === 0 ? (
              <p className="text-center text-gray-500 py-8">
                Aucun changement sur les {index.data.urls_comparees} pages
                relevées au moins deux fois
              </p>
            ) : (
              <div className="space-y-2 max-h-96 overflow-y-auto">
                {indexChanges.map((change, i) => (
                  <div
                    key={i}
                    className="flex items-center justify-between p-3 bg-gray-50 rounded-lg"
                  >
                    <div className="flex-1 truncate">
                      <a
                        href={change.url}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="text-blue-600 hover:underline text-sm"
                      >
                        {change.url}
                      </a>
                      <div className="text-xs text-gray-500 mt-1">
                        {new Date(change.changedAt).toLocaleDateString("fr-FR")}
                      </div>
                    </div>
                    <div className="flex items-center gap-2 ml-4">
                      <Badge variant="outline" className="text-xs">
                        {change.oldStatus}
                      </Badge>
                      <span className="text-gray-400">→</span>
                      <Badge
                        className={cn(
                          "text-xs",
                          change.newStatus === "INDEXED"
                            ? "bg-green-500"
                            : change.newStatus === "NOT_INDEXED"
                              ? "bg-red-500"
                              : "bg-gray-500",
                        )}
                      >
                        {change.newStatus}
                      </Badge>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </CardContent>
        )}
      </Card>

      {/* URLs at Risk */}
      <Card>
        <CardHeader
          className="cursor-pointer"
          onClick={() =>
            setExpandedSection(expandedSection === "risk" ? null : "risk")
          }
        >
          <div className="flex items-center justify-between">
            <div>
              <CardTitle className="flex items-center gap-2">
                <AlertTriangle className="h-5 w-5 text-amber-500" />
                Pièces à ne pas confondre
              </CardTitle>
              <CardDescription>
                Règles de rédaction : elles ne désignent aucune page en faute
              </CardDescription>
            </div>
            {expandedSection === "risk" ? (
              <ChevronUp className="h-5 w-5 text-gray-400" />
            ) : (
              <ChevronDown className="h-5 w-5 text-gray-400" />
            )}
          </div>
        </CardHeader>
        {expandedSection === "risk" && (
          <CardContent>
            {confusions.data === null ? (
              <UnavailableNotice
                title="Liste indisponible"
                cause={confusions.cause}
              />
            ) : pairs.length === 0 ? (
              <p className="text-center text-gray-500 py-8">
                Aucune règle enregistrée
              </p>
            ) : (
              <ul className="divide-y text-sm">
                {pairs.map((pair) => (
                  <li key={pair.id} className="px-4 py-3">
                    <span className="font-medium">
                      {pair.pieceA} / {pair.pieceB}
                    </span>{" "}
                    <Badge variant="outline">{pair.category}</Badge>
                    {pair.message && (
                      <p className="text-gray-600">{pair.message}</p>
                    )}
                  </li>
                ))}
              </ul>
            )}
          </CardContent>
        )}
      </Card>
    </div>
  );
}
