/**
 * SEO HUB - CONTENT Dashboard (Index)
 *
 * Vue d'ensemble du contenu SEO:
 * - R4 References (definitions)
 * - R5 Diagnostics (observables)
 * - Articles Blog
 */

import {
  CockpitContentStatsSchema,
  type CockpitContentStats,
} from "@repo/seo-types";
import {
  BookOpen,
  Eye,
  FileText,
  PenTool,
  Plus,
  Search,
  Wand2,
  Zap,
} from "lucide-react";
import {
  type LoaderFunctionArgs,
  type MetaFunction,
  useLoaderData,
  Link,
} from "react-router";
import { CockpitMeasure } from "~/components/admin/seo/CockpitMeasure";
import { Button } from "~/components/ui/button";
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "~/components/ui/card";
import { Input } from "~/components/ui/input";
import { readCockpit } from "~/utils/cockpit-api.server";
import { createNoIndexMeta } from "~/utils/meta-helpers";

export const meta: MetaFunction = () =>
  createNoIndexMeta("Contenu SEO Hub - Admin");

export async function loader({ request }: LoaderFunctionArgs) {
  return {
    stats: await readCockpit(
      request,
      "/api/admin/seo-cockpit/content/stats",
      CockpitContentStatsSchema,
    ),
  };
}

export default function SeoHubContentIndex() {
  const { stats } = useLoaderData<typeof loader>();
  const figure = (key: keyof CockpitContentStats, detail = false) => (
    <CockpitMeasure
      measure={stats.data?.[key]}
      cause={stats.cause}
      detail={detail}
    />
  );
  const drafts = (total: keyof CockpitContentStats, done: typeof total) => {
    const [all, published] = [stats.data?.[total], stats.data?.[done]];
    return all?.valeur == null || published?.valeur == null
      ? "Brouillons non connus"
      : `${all.valeur - published.valeur} brouillons`;
  };

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-gray-900">Contenu SEO</h1>
          <p className="text-gray-600">
            Gerez vos pages R4, R5 et articles blog
          </p>
        </div>
        <div className="flex items-center gap-3">
          <div className="relative">
            <Search className="absolute left-3 top-1/2 -translate-y-1/2 h-4 w-4 text-gray-400" />
            <Input placeholder="Rechercher..." className="pl-9 w-64" />
          </div>
        </div>
      </div>

      {/* Stats Overview */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        {/* R4 References */}
        <Card className="border-indigo-200">
          <CardHeader className="pb-2">
            <div className="flex items-center justify-between">
              <CardTitle className="flex items-center gap-2 text-foreground">
                <Eye className="h-5 w-5" />
                R4 References
              </CardTitle>
              <div className="text-right">{figure("r4Total", true)}</div>
            </div>
            <CardDescription>Pages de definition mecanique</CardDescription>
          </CardHeader>
          <CardContent>
            <div className="flex gap-4 mb-4 text-sm">
              <div className="flex items-center gap-1">
                <div className="w-2 h-2 rounded-full bg-green-500" />
                <span className="text-gray-600">
                  {figure("r4Published")} publiés
                </span>
              </div>
              <div className="flex items-center gap-1">
                <div className="w-2 h-2 rounded-full bg-gray-400" />
                <span className="text-gray-600">
                  {drafts("r4Total", "r4Published")}
                </span>
              </div>
            </div>

            <Link to="/admin/seo-hub/content/references">
              <Button variant="outline" className="w-full">
                <PenTool className="h-4 w-4 mr-2" />
                Gerer R4
              </Button>
            </Link>
          </CardContent>
        </Card>

        {/* R5 Diagnostics */}
        <Card className="border-purple-200">
          <CardHeader className="pb-2">
            <div className="flex items-center justify-between">
              <CardTitle className="flex items-center gap-2 text-foreground">
                <Zap className="h-5 w-5" />
                R5 Diagnostics
              </CardTitle>
              <div className="text-right">{figure("r5Total", true)}</div>
            </div>
            <CardDescription>Pages de symptomes et pannes</CardDescription>
          </CardHeader>
          <CardContent>
            <div className="flex gap-4 mb-4 text-sm">
              <div className="flex items-center gap-1">
                <div className="w-2 h-2 rounded-full bg-green-500" />
                <span className="text-gray-600">
                  {figure("r5Published")} publiés
                </span>
              </div>
              <div className="flex items-center gap-1">
                <div className="w-2 h-2 rounded-full bg-gray-400" />
                <span className="text-gray-600">
                  {drafts("r5Total", "r5Published")}
                </span>
              </div>
            </div>

            <Link to="/admin/seo-hub/content/diagnostics">
              <Button variant="outline" className="w-full">
                <PenTool className="h-4 w-4 mr-2" />
                Gerer R5
              </Button>
            </Link>
          </CardContent>
        </Card>

        {/* Blog */}
        <Card className="border-pink-200">
          <CardHeader className="pb-2">
            <div className="flex items-center justify-between">
              <CardTitle className="flex items-center gap-2 text-pink-700">
                <BookOpen className="h-5 w-5" />
                Blog
              </CardTitle>
              <div className="text-right">{figure("conseils", true)}</div>
            </div>
            <CardDescription>Guides et conseils auto</CardDescription>
          </CardHeader>
          <CardContent>
            <div className="flex gap-4 mb-4 text-sm">
              <div className="flex items-center gap-1">
                <FileText className="h-3 w-3 text-blue-500" />
                <span className="text-gray-600">{figure("guides")} guides</span>
              </div>
              <div className="flex items-center gap-1">
                <FileText className="h-3 w-3 text-green-500" />
                <span className="text-gray-600">
                  {figure("conseils")} conseils
                </span>
              </div>
            </div>

            <Link to="/admin/blog">
              <Button variant="outline" className="w-full">
                <PenTool className="h-4 w-4 mr-2" />
                Gerer Blog
              </Button>
            </Link>
          </CardContent>
        </Card>
      </div>

      {/* Quick Actions */}
      <Card>
        <CardHeader>
          <CardTitle>Actions Rapides</CardTitle>
        </CardHeader>
        <CardContent>
          <div className="flex flex-wrap gap-3">
            <Link to="/admin/seo-hub/content/references/new">
              <Button variant="outline">
                <Plus className="h-4 w-4 mr-2" />
                Nouvelle R4 Reference
              </Button>
            </Link>
            <Link to="/admin/seo-hub/content/diagnostics/new">
              <Button variant="outline">
                <Plus className="h-4 w-4 mr-2" />
                Nouveau R5 Diagnostic
              </Button>
            </Link>
            <Link to="/admin/blog">
              <Button variant="outline">
                <Plus className="h-4 w-4 mr-2" />
                Nouvel Article Blog
              </Button>
            </Link>
            <Link to="/admin/seo-hub/content/generator">
              <Button variant="outline">
                <Wand2 className="h-4 w-4 mr-2" />
                Generateur IA
              </Button>
            </Link>
          </div>
        </CardContent>
      </Card>
    </div>
  );
}
