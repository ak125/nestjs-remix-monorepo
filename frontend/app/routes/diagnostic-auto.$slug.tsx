/**
 * Route : /diagnostic-auto/:slug
 * Page Diagnostic détail (R5 - DIAGNOSTIC) - Observable Pro
 *
 * Rôle SEO : R5 - DIAGNOSTIC
 * Intention : Identifier un symptôme
 *
 * Structure 3 niveaux :
 * - Symptom (60%) : Ce que le client ressent
 * - Sign (85%) : Ce que le technicien peut vérifier
 * - DTC (95%) : Codes OBD associés
 */

import {
  AlertTriangle,
  ArrowLeft,
  BookOpen,
  CheckCircle,
  Clock,
  ExternalLink,
  GitCompare,
  HeartPulse,
  Info,
  Shield,
  ShoppingCart,
  ScanLine,
  Stethoscope,
  Wrench,
  XCircle,
  Eye,
  Cpu,
  AlertOctagon,
  type LucideIcon,
} from "lucide-react";
import {
  redirect,
  type LoaderFunctionArgs,
  type MetaFunction,
  Link,
  useLoaderData,
  useRouteError,
  isRouteErrorResponse,
} from "react-router";

// UI Components
import {
  SectionImage,
  SectionWithImage,
} from "~/components/content/SectionImage";
import { ErrorGeneric } from "~/components/errors/ErrorGeneric";
import { HeroDiagnostic } from "~/components/heroes";
import Container from "~/components/layout/Container";
import { HtmlContent } from "~/components/seo/HtmlContent";
import { Badge } from "~/components/ui/badge";
import { Button } from "~/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "~/components/ui/card";
import { PublicBreadcrumb } from "~/components/ui/PublicBreadcrumb";
import {
  resolveSlogan,
  getSectionImageConfig,
  resolveAltText,
} from "~/config/visual-intent";

// SEO Page Role (Phase 5 - Quasi-Incopiable)
import { logger } from "~/utils/logger";
import { PageRole, createPageRoleMeta } from "~/utils/page-role.types";

/**
 * Handle export pour propager le rôle SEO au root Layout
 */
export const handle = {
  pageRole: createPageRoleMeta(PageRole.R5_DIAGNOSTIC, {
    clusterId: "diagnostic",
  }),
};

// Types
interface DiagnosticData {
  id: number;
  slug: string;
  title: string;
  meta_description: string;
  observable_type: "symptom" | "sign" | "dtc";
  perception_channel: string;
  risk_level: "confort" | "securite" | "critique";
  safety_gate: "none" | "warning" | "stop_soon" | "stop_immediate";
  symptom_description: string;
  sign_description: string;
  dtc_codes: string[];
  dtc_descriptions: Record<string, string>;
  ctx_phase: string[];
  ctx_temp: string[];
  ctx_freq: string;
  cluster_id: string;
  related_references: string[];
  /** Liens servis, parallèles à related_references (mandat ER, drapeau R4 allumé). */
  related_reference_hrefs?: string[];
  related_blog_articles: string[];
  related_gammes: number[];
  recommended_actions: Array<{
    action: string;
    urgency: string;
    skill_level: string;
    duration: string;
  }>;
  estimated_repair_cost_min: number;
  estimated_repair_cost_max: number;
  estimated_repair_duration: string;
  differentiation_checklist: Array<{
    criterion: string;
    if_yes: string;
    if_no: string;
  }> | null;
  consultation_triggers: Array<{
    trigger: string;
    urgency: "urgent" | "soon" | "routine";
    reason: string;
  }> | null;
  do_dont_list: { do: string[]; dont: string[] } | null;
  schema_org: object;
}

// Wiki content types — resolves wiki/diagnostic/safety-config.md entity_data
interface SafetyGateEntry {
  icon: string;
  color: string;
  bg: string;
  label: string;
}
interface RiskLevelEntry {
  label: string;
  color: string;
}
interface UrgencyEntry {
  label: string;
  color: string;
}
interface SkillEntry {
  label: string;
  icon: string;
}
interface SafetyConfigData {
  safety_gate: Record<string, SafetyGateEntry>;
  risk_levels: Record<string, RiskLevelEntry>;
  urgency: Record<string, UrgencyEntry>;
  skill: Record<string, SkillEntry>;
  ctx_phase: Record<string, string>;
  ctx_temp: Record<string, string>;
  ctx_freq: Record<string, string>;
}

// ICON_MAP — local UI utility, resolves string from wiki frontmatter to
// lucide component. Pattern aligned with PR-7 calendrier-entretien.tsx.
const ICON_MAP: Record<string, LucideIcon> = {
  CheckCircle,
  AlertTriangle,
  AlertOctagon,
  XCircle,
  Wrench,
  ScanLine,
};

// Sentinel safety gate fallback — used if /safety-config endpoint is down
// AND fallbacks for diagnostic.safety_gate value also missing from API.
const SAFETY_GATE_FALLBACK: SafetyGateEntry = {
  icon: "CheckCircle",
  color: "text-green-600",
  bg: "bg-green-50",
  label: "",
};

export const meta: MetaFunction<typeof loader> = ({ loaderData: data }) => {
  if (!data?.diagnostic) {
    return [{ title: "Diagnostic non trouvé | AutoMekanik" }];
  }

  const { diagnostic } = data;
  const canonicalUrl = `https://www.automecanik.com/diagnostic-auto/${diagnostic.slug}`;

  return [
    { title: `${diagnostic.title} | Diagnostic Auto` },
    { name: "description", content: diagnostic.meta_description },
    { name: "robots", content: "noindex, nofollow" },
    // 🔗 Canonical URL (CRITIQUE SEO)
    { tagName: "link", rel: "canonical", href: canonicalUrl },
    // Open Graph
    { property: "og:title", content: diagnostic.title },
    { property: "og:description", content: diagnostic.meta_description },
    { property: "og:type", content: "article" },
    { property: "og:url", content: canonicalUrl },
  ];
};

/**
 * Cible 301 de la fiche R5 en base (get_r5_redirect_target), recherchée sur le
 * slug tel que reçu ; null = pas de cible. Lève si l'API est injoignable ou si
 * son corps est illisible.
 */
async function fetchR5RedirectTarget(
  apiUrl: string,
  slug: string,
): Promise<string | null> {
  const res = await fetch(
    `${apiUrl}/api/seo/diagnostic/redirect/${encodeURIComponent(slug)}`,
    { headers: { Accept: "application/json" } },
  );
  if (!res.ok) {
    logger.warn(
      `[diagnostic-auto.$slug] cible R5 indisponible (HTTP ${res.status})`,
    );
    return null;
  }
  const text = await res.text();
  return text ? (JSON.parse(text)?.redirect_to ?? null) : null;
}

export async function loader({ params }: LoaderFunctionArgs) {
  const { slug } = params;
  if (!slug) {
    throw new Response("Slug requis", { status: 400 });
  }

  // Normaliser les slugs avec espaces, majuscules ou accents → 301 vers slug propre
  const normalized = slug
    .toLowerCase()
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .replace(/\s+/g, "-")
    .replace(/[^a-z0-9-]/g, "")
    .replace(/-+/g, "-")
    .replace(/^-|-$/g, "");

  const API_URL = process.env.VITE_API_URL || "http://127.0.0.1:3000";

  if (normalized !== slug && normalized.length > 0) {
    // Des fiches en base ont un slug mal formé (« bruit- ») : leur cible passe
    // avant la normalisation, qui les enverrait vers une adresse inexistante.
    let target: string | null = null;
    try {
      target = await fetchR5RedirectTarget(API_URL, slug);
    } catch (error) {
      logger.warn("[diagnostic-auto.$slug] cible R5 indisponible:", error);
    }
    return redirect(target || `/diagnostic-auto/${normalized}`, 301);
  }

  try {
    // R5→R3 consolidation: redirect sub-pages to R3 conseil#diagnostic-rapide
    const target = await fetchR5RedirectTarget(API_URL, slug);
    if (target) {
      return redirect(target, 301);
    }

    // Parallel fetch: diagnostic data + safety-config wiki entry.
    // Graceful degradation on safety-config: if endpoint down, page still renders
    // (icons fall back to ICON_MAP defaults, ctx labels fall back to raw strings).
    const [diagResponse, safetyJson] = await Promise.all([
      fetch(`${API_URL}/api/seo/diagnostic/${slug}`, {
        headers: { Accept: "application/json" },
      }),
      fetch(`${API_URL}/api/diagnostic-engine/safety-config`, {
        headers: { Accept: "application/json" },
      })
        .then((r) => (r.ok ? r.json() : null))
        .catch(() => null),
    ]);

    if (!diagResponse.ok) {
      if (diagResponse.status === 404) {
        throw new Response("Diagnostic non trouvé", { status: 404 });
      }
      throw new Response("Erreur serveur", { status: diagResponse.status });
    }

    const data = await diagResponse.json();
    const safetyConfig = (safetyJson?.entity_data ??
      null) as SafetyConfigData | null;

    return {
      diagnostic: data.data as DiagnosticData,
      safetyConfig,
    };
  } catch (error) {
    if (error instanceof Response) throw error;
    logger.error("[diagnostic-auto.$slug] Loader error:", error);
    throw new Response("Diagnostic non trouvé", { status: 404 });
  }
}

export default function DiagnosticAutoDetail() {
  const { diagnostic, safetyConfig } = useLoaderData<typeof loader>();

  const safetyGate =
    safetyConfig?.safety_gate?.[diagnostic.safety_gate] ??
    safetyConfig?.safety_gate?.none ??
    SAFETY_GATE_FALLBACK;
  const SafetyIcon = ICON_MAP[safetyGate.icon] ?? CheckCircle;
  const riskConfig =
    safetyConfig?.risk_levels?.[diagnostic.risk_level] ??
    safetyConfig?.risk_levels?.confort ??
    null;

  return (
    <div className="min-h-screen bg-gray-50">
      {/* Schema.org JSON-LD */}
      {diagnostic.schema_org && (
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{
            __html: JSON.stringify(diagnostic.schema_org),
          }}
        />
      )}
      {/* Breadcrumbs */}
      <div className="bg-white border-b">
        <Container className="py-3">
          <PublicBreadcrumb
            items={[
              { label: "Accueil", href: "/" },
              { label: "Diagnostic Auto", href: "/diagnostic-auto" },
              {
                label: diagnostic.title,
                href: `/diagnostic-auto/${diagnostic.slug}`,
              },
            ]}
          />
        </Container>
      </div>
      {/* Safety Gate Alert (si critique) */}
      {diagnostic.safety_gate !== "none" && (
        <div
          className={`${safetyGate.bg} border-b-2 ${safetyGate.color.replace("text-", "border-")}`}
        >
          <Container className="py-4">
            <div className="flex items-center gap-3">
              <SafetyIcon className={`h-8 w-8 ${safetyGate.color}`} />
              <div>
                <p className={`font-bold text-lg ${safetyGate.color}`}>
                  {safetyGate.label}
                </p>
                {diagnostic.safety_gate === "stop_immediate" && (
                  <p className="text-red-700">
                    En cas de situation critique, contactez un professionnel
                    immédiatement.
                  </p>
                )}
              </div>
            </div>
          </Container>
        </div>
      )}
      {/* Hero Diagnostic — H1 unique (image-matrix-v1 §7) */}
      <HeroDiagnostic
        title={diagnostic.title}
        description={diagnostic.meta_description}
        slogan={resolveSlogan("diagnostic")}
        icon={ScanLine}
        severity={
          diagnostic.risk_level === "critique" ||
          diagnostic.safety_gate === "stop_immediate"
            ? "danger"
            : diagnostic.safety_gate === "warning" ||
                diagnostic.safety_gate === "stop_soon"
              ? "warning"
              : "info"
        }
      />
      {/* Back link + badges */}
      <div className="bg-white border-b">
        <Container className="py-3 flex items-center justify-between">
          <Link
            to="/diagnostic-auto"
            className="inline-flex items-center text-cta hover:text-cta-hover"
          >
            <ArrowLeft className="h-4 w-4 mr-2" />
            Retour aux diagnostics
          </Link>
          <div className="flex flex-wrap gap-2">
            {riskConfig && (
              <Badge variant="outline" className={riskConfig.color}>
                {riskConfig.label}
              </Badge>
            )}
            <Badge variant="secondary" className="bg-cta-50 text-cta-hover">
              {diagnostic.cluster_id}
            </Badge>
          </div>
        </Container>
      </div>
      <Container className="py-8">
        <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
          {/* Colonne principale */}
          <div className="lg:col-span-2 space-y-6">
            {/* Section 1: Symptom (60%) - Ce que vous ressentez */}
            {(() => {
              const symptomImg = getSectionImageConfig("diagnostic", "symptom");
              return (
                <Card className="border-l-yellow-500">
                  <CardHeader>
                    <div className="flex items-center gap-3">
                      <HeartPulse className="h-6 w-6 text-yellow-600" />
                      <div>
                        <CardTitle className="text-lg">
                          🎧 Ce que vous ressentez
                        </CardTitle>
                        <p className="text-sm text-gray-500">Symptôme</p>
                      </div>
                    </div>
                  </CardHeader>
                  <CardContent>
                    {symptomImg?.staticFallback ? (
                      <SectionWithImage>
                        <SectionImage
                          src={symptomImg.staticFallback}
                          alt={resolveAltText("diagnostic")}
                          placement={symptomImg.placement}
                          size={symptomImg.size}
                        />
                        <HtmlContent
                          html={diagnostic.symptom_description || ""}
                          className="prose prose-sm max-w-none"
                        />
                      </SectionWithImage>
                    ) : (
                      <HtmlContent
                        html={diagnostic.symptom_description || ""}
                        className="prose prose-sm max-w-none"
                      />
                    )}
                  </CardContent>
                </Card>
              );
            })()}

            {/* Section 2: Sign (85%) - Ce que le technicien vérifie */}
            {(() => {
              const signImg = getSectionImageConfig(
                "diagnostic",
                "technicianCheck",
              );
              return (
                <Card className="border-l-green-500">
                  <CardHeader>
                    <div className="flex items-center gap-3">
                      <Eye className="h-6 w-6 text-green-600" />
                      <div>
                        <CardTitle className="text-lg">
                          🔍 Ce que le technicien vérifie
                        </CardTitle>
                        <p className="text-sm text-gray-500">Signe technique</p>
                      </div>
                    </div>
                  </CardHeader>
                  <CardContent>
                    {signImg?.staticFallback ? (
                      <SectionWithImage>
                        <SectionImage
                          src={signImg.staticFallback}
                          alt={resolveAltText("diagnostic")}
                          placement={signImg.placement}
                          size={signImg.size}
                        />
                        <HtmlContent
                          html={diagnostic.sign_description || ""}
                          className="prose prose-sm max-w-none"
                        />
                      </SectionWithImage>
                    ) : (
                      <HtmlContent
                        html={diagnostic.sign_description || ""}
                        className="prose prose-sm max-w-none"
                      />
                    )}
                  </CardContent>
                </Card>
              );
            })()}

            {/* Section 3: DTC (95%) - Codes OBD associés */}
            {diagnostic.dtc_codes && diagnostic.dtc_codes.length > 0 && (
              <Card className="border-l-cta">
                <CardHeader>
                  <div className="flex items-center gap-3">
                    <Cpu className="h-6 w-6 text-cta" />
                    <div>
                      <CardTitle className="text-lg">
                        💻 Codes OBD associés
                      </CardTitle>
                      <p className="text-sm text-gray-500">Code DTC</p>
                    </div>
                  </div>
                </CardHeader>
                <CardContent>
                  <div className="space-y-3">
                    {diagnostic.dtc_codes.map((code) => (
                      <div
                        key={code}
                        className="flex items-start gap-3 p-3 bg-gray-50 rounded-lg"
                      >
                        <Badge
                          variant="outline"
                          className="font-mono bg-cta-50 text-cta-hover"
                        >
                          {code}
                        </Badge>
                        <p className="text-sm text-gray-700">
                          {diagnostic.dtc_descriptions?.[code] ||
                            "Code diagnostic"}
                        </p>
                      </div>
                    ))}
                  </div>
                </CardContent>
              </Card>
            )}

            {/* Section 4: Contexte d'apparition */}
            <Card>
              <CardHeader>
                <CardTitle className="text-lg flex items-center gap-2">
                  <Info className="h-5 w-5 text-blue-600" />
                  ⚙️ Contexte d'apparition
                </CardTitle>
              </CardHeader>
              <CardContent>
                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                  {/* Phase de conduite */}
                  {diagnostic.ctx_phase && diagnostic.ctx_phase.length > 0 && (
                    <div>
                      <h4 className="font-medium text-gray-700 mb-2">Phase</h4>
                      <div className="flex flex-wrap gap-2">
                        {diagnostic.ctx_phase.map((phase) => (
                          <Badge key={phase} variant="secondary">
                            {safetyConfig?.ctx_phase?.[phase] ?? phase}
                          </Badge>
                        ))}
                      </div>
                    </div>
                  )}

                  {/* Température */}
                  {diagnostic.ctx_temp && diagnostic.ctx_temp.length > 0 && (
                    <div>
                      <h4 className="font-medium text-gray-700 mb-2">
                        Température
                      </h4>
                      <div className="flex flex-wrap gap-2">
                        {diagnostic.ctx_temp.map((temp) => (
                          <Badge key={temp} variant="secondary">
                            {safetyConfig?.ctx_temp?.[temp] ?? temp}
                          </Badge>
                        ))}
                      </div>
                    </div>
                  )}

                  {/* Fréquence */}
                  {diagnostic.ctx_freq && (
                    <div className="md:col-span-2">
                      <h4 className="font-medium text-gray-700 mb-2">
                        Fréquence
                      </h4>
                      <Badge variant="outline" className="text-sm">
                        {safetyConfig?.ctx_freq?.[diagnostic.ctx_freq] ??
                          diagnostic.ctx_freq}
                      </Badge>
                    </div>
                  )}
                </div>
              </CardContent>
            </Card>

            {/* Section 5: Actions recommandées */}
            {diagnostic.recommended_actions &&
              diagnostic.recommended_actions.length > 0 && (
                <Card>
                  <CardHeader>
                    <CardTitle className="text-lg flex items-center gap-2">
                      <Wrench className="h-5 w-5 text-gray-600" />
                      🛠️ Actions recommandées
                    </CardTitle>
                  </CardHeader>
                  <CardContent>
                    <div className="space-y-3">
                      {diagnostic.recommended_actions.map((action) => {
                        const urgency =
                          safetyConfig?.urgency?.[action.urgency] ??
                          safetyConfig?.urgency?.scheduled ??
                          null;
                        const skill =
                          safetyConfig?.skill?.[action.skill_level] ??
                          safetyConfig?.skill?.diy ??
                          null;
                        const SkillIcon =
                          (skill && ICON_MAP[skill.icon]) ?? Wrench;

                        return (
                          <div
                            key={action.action}
                            className="flex items-center justify-between p-3 bg-gray-50 rounded-lg"
                          >
                            <div className="flex items-center gap-3">
                              <div className="p-2 bg-white rounded-full">
                                <SkillIcon className="h-4 w-4 text-gray-600" />
                              </div>
                              <div>
                                <p className="font-medium text-gray-900">
                                  {action.action}
                                </p>
                                <div className="flex items-center gap-2 text-sm text-gray-500">
                                  <Clock className="h-3 w-3" />
                                  <span>{action.duration}</span>
                                  {skill && (
                                    <>
                                      <span>•</span>
                                      <span>{skill.label}</span>
                                    </>
                                  )}
                                </div>
                              </div>
                            </div>
                            {urgency && (
                              <Badge
                                variant="outline"
                                className={urgency.color}
                              >
                                {urgency.label}
                              </Badge>
                            )}
                          </div>
                        );
                      })}
                    </div>
                  </CardContent>
                </Card>
              )}

            {/* Section 6: Comment différencier les causes */}
            {diagnostic.differentiation_checklist &&
              diagnostic.differentiation_checklist.length > 0 && (
                <Card className="border-l-orange-500">
                  <CardHeader>
                    <CardTitle className="text-lg flex items-center gap-2">
                      <GitCompare className="h-5 w-5 text-orange-500" />
                      Comment différencier les causes
                    </CardTitle>
                  </CardHeader>
                  <CardContent>
                    <div className="overflow-x-auto">
                      <table className="w-full text-sm">
                        <thead>
                          <tr className="border-b">
                            <th className="text-left py-2 pr-3 font-medium text-gray-700">
                              Critère
                            </th>
                            <th className="text-left py-2 px-3 font-medium text-green-700">
                              Si oui
                            </th>
                            <th className="text-left py-2 pl-3 font-medium text-red-700">
                              Si non
                            </th>
                          </tr>
                        </thead>
                        <tbody>
                          {diagnostic.differentiation_checklist.map(
                            (item, index) => (
                              <tr
                                key={item.criterion}
                                className="border-b last:border-b-0"
                              >
                                <td className="py-2 pr-3 font-medium text-gray-900">
                                  {item.criterion}
                                </td>
                                <td className="py-2 px-3 text-green-700">
                                  {item.if_yes}
                                </td>
                                <td className="py-2 pl-3 text-red-700">
                                  {item.if_no}
                                </td>
                              </tr>
                            ),
                          )}
                        </tbody>
                      </table>
                    </div>
                  </CardContent>
                </Card>
              )}

            {/* Section 7: Quand consulter un professionnel */}
            {diagnostic.consultation_triggers &&
              diagnostic.consultation_triggers.length > 0 && (
                <Card className="border-l-red-500">
                  <CardHeader>
                    <CardTitle className="text-lg flex items-center gap-2">
                      <Stethoscope className="h-5 w-5 text-red-500" />
                      Quand consulter un professionnel
                    </CardTitle>
                  </CardHeader>
                  <CardContent>
                    <div className="space-y-3">
                      {diagnostic.consultation_triggers.map((item, index) => {
                        const urgencyStyles = {
                          urgent: "bg-red-100 text-red-800 border-red-200",
                          soon: "bg-amber-100 text-amber-800 border-amber-200",
                          routine: "bg-blue-100 text-blue-800 border-blue-200",
                        };
                        const urgencyLabels = {
                          urgent: "Urgent",
                          soon: "Sous 48h",
                          routine: "Routine",
                        };
                        return (
                          <div
                            key={item.trigger}
                            className="flex items-start gap-3 p-3 bg-gray-50 rounded-lg"
                          >
                            <Badge
                              variant="outline"
                              className={
                                urgencyStyles[item.urgency] ||
                                urgencyStyles.routine
                              }
                            >
                              {urgencyLabels[item.urgency] || item.urgency}
                            </Badge>
                            <div>
                              <p className="font-medium text-gray-900">
                                {item.trigger}
                              </p>
                              <p className="text-sm text-gray-500 mt-0.5">
                                {item.reason}
                              </p>
                            </div>
                          </div>
                        );
                      })}
                    </div>
                  </CardContent>
                </Card>
              )}

            {/* Section 8: À faire / À éviter */}
            {diagnostic.do_dont_list &&
              ((diagnostic.do_dont_list.do &&
                diagnostic.do_dont_list.do.length > 0) ||
                (diagnostic.do_dont_list.dont &&
                  diagnostic.do_dont_list.dont.length > 0)) && (
                <Card>
                  <CardHeader>
                    <CardTitle className="text-lg flex items-center gap-2">
                      <CheckCircle className="h-5 w-5 text-green-600" />À faire
                      / À éviter
                    </CardTitle>
                  </CardHeader>
                  <CardContent>
                    <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                      {diagnostic.do_dont_list.do &&
                        diagnostic.do_dont_list.do.length > 0 && (
                          <div className="space-y-2">
                            <h4 className="font-semibold text-green-700 flex items-center gap-1.5">
                              <CheckCircle className="h-4 w-4" />À faire
                            </h4>
                            <ul className="space-y-1.5">
                              {diagnostic.do_dont_list.do.map((item) => (
                                <li
                                  key={item}
                                  className="text-sm text-gray-700 flex items-start gap-2"
                                >
                                  <span className="text-green-500 mt-0.5">
                                    ✓
                                  </span>
                                  {item}
                                </li>
                              ))}
                            </ul>
                          </div>
                        )}
                      {diagnostic.do_dont_list.dont &&
                        diagnostic.do_dont_list.dont.length > 0 && (
                          <div className="space-y-2">
                            <h4 className="font-semibold text-red-700 flex items-center gap-1.5">
                              <XCircle className="h-4 w-4" />À éviter
                            </h4>
                            <ul className="space-y-1.5">
                              {diagnostic.do_dont_list.dont.map((item) => (
                                <li
                                  key={item}
                                  className="text-sm text-gray-700 flex items-start gap-2"
                                >
                                  <span className="text-red-500 mt-0.5">✗</span>
                                  {item}
                                </li>
                              ))}
                            </ul>
                          </div>
                        )}
                    </div>
                  </CardContent>
                </Card>
              )}
          </div>

          {/* Sidebar */}
          <div className="space-y-6">
            {/* Estimation coûts */}
            <Card>
              <CardHeader>
                <CardTitle className="text-lg">💰 Estimation</CardTitle>
              </CardHeader>
              <CardContent>
                <div className="text-center">
                  <p className="text-3xl font-bold text-gray-900">
                    {diagnostic.estimated_repair_cost_min}€ -{" "}
                    {diagnostic.estimated_repair_cost_max}€
                  </p>
                  <p className="text-sm text-gray-500 mt-1">
                    Durée estimée : {diagnostic.estimated_repair_duration}
                  </p>
                </div>
              </CardContent>
            </Card>

            {/* Liens R4 Référence */}
            {diagnostic.related_references &&
              diagnostic.related_references.length > 0 && (
                <Card>
                  <CardHeader>
                    <CardTitle className="text-lg flex items-center gap-2">
                      <BookOpen className="h-5 w-5 text-blue-600" />
                      📖 Comprendre
                    </CardTitle>
                  </CardHeader>
                  <CardContent>
                    <div className="space-y-2">
                      {diagnostic.related_references.map((ref, i) => (
                        <Link
                          key={ref}
                          to={
                            diagnostic.related_reference_hrefs?.[i] ??
                            `/reference-auto/${ref}`
                          }
                          className="flex items-center justify-between p-3 bg-blue-50 rounded-lg hover:bg-blue-100 transition-colors"
                        >
                          <span className="text-blue-700">
                            Référence : {ref.replace(/-/g, " ")}
                          </span>
                          <ExternalLink className="h-4 w-4 text-blue-600" />
                        </Link>
                      ))}
                    </div>
                  </CardContent>
                </Card>
              )}

            {/* Liens R3 Conseils - Articles liés */}
            {diagnostic.related_blog_articles &&
              diagnostic.related_blog_articles.length > 0 && (
                <Card>
                  <CardHeader>
                    <CardTitle className="text-lg flex items-center gap-2">
                      <BookOpen className="h-5 w-5 text-amber-600" />
                      Que faire
                    </CardTitle>
                  </CardHeader>
                  <CardContent>
                    <div className="space-y-2">
                      {diagnostic.related_blog_articles.map((slug) => {
                        const label = slug
                          .replace(/-/g, " ")
                          .replace(/\b\w/g, (c) => c.toUpperCase());
                        return (
                          <Link
                            key={slug}
                            to={`/blog-pieces-auto/conseils/${slug}`}
                            className="flex items-center justify-between p-3 bg-amber-50 rounded-lg hover:bg-amber-100 transition-colors"
                          >
                            <span className="text-amber-700">
                              Que faire : {label}
                            </span>
                            <ExternalLink className="h-4 w-4 text-amber-600" />
                          </Link>
                        );
                      })}
                    </div>
                  </CardContent>
                </Card>
              )}

            {/* Liens R1 Routeur - Trouver la pièce */}
            {diagnostic.related_gammes &&
              diagnostic.related_gammes.length > 0 && (
                <Card className="bg-gradient-to-br from-green-50 to-emerald-50">
                  <CardHeader>
                    <CardTitle className="text-lg flex items-center gap-2 text-green-800">
                      <ShoppingCart className="h-5 w-5" />
                      🛒 Trouver la pièce
                    </CardTitle>
                  </CardHeader>
                  <CardContent>
                    <p className="text-sm text-green-700 mb-4">
                      Sélectionnez votre véhicule pour trouver les pièces
                      compatibles
                    </p>
                    {diagnostic.related_gammes.map((pgId) => (
                      <Link
                        key={pgId}
                        to={`/pieces/gamme-${pgId}.html`}
                        className="block"
                      >
                        <Button className="w-full bg-green-600 hover:bg-green-700">
                          Voir les pièces
                          <ExternalLink className="h-4 w-4 ml-2" />
                        </Button>
                      </Link>
                    ))}
                  </CardContent>
                </Card>
              )}

            {/* Avertissement professionnel */}
            <Card className="bg-gray-100">
              <CardContent className="py-4">
                <div className="flex items-start gap-3">
                  <Shield className="h-5 w-5 text-gray-600 shrink-0 mt-0.5" />
                  <div className="text-sm text-gray-600">
                    <p className="font-medium mb-1">Avis professionnel</p>
                    <p>
                      Ce diagnostic est indicatif. Pour une analyse précise,
                      consultez un professionnel de l'automobile.
                    </p>
                  </div>
                </div>
              </CardContent>
            </Card>
          </div>
        </div>
      </Container>
    </div>
  );
}

export function ErrorBoundary() {
  const error = useRouteError();

  if (isRouteErrorResponse(error)) {
    if (error.status === 404) return <ErrorGeneric />;
    return <ErrorGeneric status={error.status} message={error.statusText} />;
  }

  return <ErrorGeneric />;
}
