/**
 * Contrat du SEO Hub (`/api/admin/seo-cockpit/*`), partagé par l'API et l'écran.
 *
 * Une mesure porte toujours son statut. Une valeur absente vaut `null` avec sa
 * cause : elle ne devient jamais 0, et un 0 affiché est un 0 mesuré.
 */
import { z } from "zod";

export const MeasureStatusSchema = z.enum([
  "verifie",
  "ancien",
  "partiel",
  "indisponible",
  "non_mesure",
]);
export type MeasureStatus = z.infer<typeof MeasureStatusSchema>;

/**
 * Au-delà, une source quotidienne est « ancienne » (J-3 + 12 h de tolérance).
 * Seuil unique, lu par la santé des sources et par le tableau de bord.
 */
export const SEO_SOURCE_STALE_HOURS = 36;

const VALUELESS: ReadonlySet<MeasureStatus> = new Set([
  "indisponible",
  "non_mesure",
]);

export const MeasureSchema = z
  .object({
    valeur: z.number().finite().nullable(),
    unite: z.string().min(1),
    statut: MeasureStatusSchema,
    source: z.string().min(1),
    /** Instant de la lecture ou, si la source date ses lignes, date de la donnée. */
    observe_le: z.string().nullable(),
    periode: z.string().nullable(),
    couverture: z.string().nullable(),
    cause: z.string().nullable(),
  })
  .superRefine((m, ctx) => {
    const absent = VALUELESS.has(m.statut);
    if (absent !== (m.valeur === null)) {
      ctx.addIssue({
        code: "custom",
        path: ["valeur"],
        message: "valeur nulle si et seulement si la mesure est absente",
      });
    }
    if (m.statut !== "verifie" && !m.cause) {
      ctx.addIssue({
        code: "custom",
        path: ["cause"],
        message: "tout statut autre que vérifié porte sa cause",
      });
    }
  });
export type Measure = z.infer<typeof MeasureSchema>;

export const COCKPIT_MEASURES = [
  "totalUrls",
  "confusionPairs",
  "urlsAtRisk",
  "riskOrphan",
  "riskDuplicate",
  "riskWeakCluster",
  "riskLowCrawl",
  "crawl24h",
  "queueWaiting",
  "queueFailed",
  "r4References",
  "r5Diagnostics",
  "blogArticles",
  "contentCompletion",
] as const;
export type CockpitMeasureKey = (typeof COCKPIT_MEASURES)[number];

export const CockpitStatusSchema = z.enum([
  "HEALTHY",
  "WARNING",
  "CRITICAL",
  "UNKNOWN",
]);
export type CockpitStatus = z.infer<typeof CockpitStatusSchema>;

/**
 * Le score est un encadrement : les points d'un volet non mesuré comptent zéro
 * dans `min` et le plein dans `max`. Les deux se confondent si tout est mesuré.
 */
export const CockpitScoreSchema = z.object({
  min: z.number().min(0).max(100),
  max: z.number().min(0).max(100),
  non_mesures: z.array(z.string()),
});
export type CockpitScore = z.infer<typeof CockpitScoreSchema>;

export const CockpitDashboardSchema = z.object({
  status: CockpitStatusSchema,
  score: CockpitScoreSchema,
  mesures: z.record(z.enum(COCKPIT_MEASURES), MeasureSchema),
});
export type CockpitDashboard = z.infer<typeof CockpitDashboardSchema>;

export const CockpitSummarySchema = z.object({
  status: CockpitStatusSchema,
  score: CockpitScoreSchema,
  lastUpdated: z.string(),
});
export type CockpitSummary = z.infer<typeof CockpitSummarySchema>;

/** État de chaque source lue pour établir une liste. */
export const SourceStateSchema = z.object({
  source: z.string(),
  statut: MeasureStatusSchema,
  observe_le: z.string().nullable(),
  cause: z.string().nullable(),
});
export type SourceState = z.infer<typeof SourceStateSchema>;

export const CockpitAlertSchema = z.object({
  id: z.string(),
  type: z.enum(["QUEUE", "CONTENT_GAP"]),
  severity: z.enum(["HIGH", "MEDIUM", "LOW"]),
  message: z.string(),
  url: z.string().optional(),
  timestamp: z.string(),
});
export type CockpitAlert = z.infer<typeof CockpitAlertSchema>;

/** « Aucune alerte » n'est vrai que si la liste est vide ET chaque source vérifiée. */
export const CockpitAlertsSchema = z.object({
  alertes: z.array(CockpitAlertSchema),
  sources: z.array(SourceStateSchema).min(1),
});
export type CockpitAlerts = z.infer<typeof CockpitAlertsSchema>;

export const CrawlActivityDaySchema = z.object({
  date: z.string(),
  count: z.number(),
  avgResponseMs: z.number(),
  status2xx: z.number(),
  status3xx: z.number(),
  status4xx: z.number(),
  status5xx: z.number(),
});
export type CrawlActivityDay = z.infer<typeof CrawlActivityDaySchema>;

/** Changements entre les deux derniers relevés, sur les seules URL relevées deux fois. */
export const IndexChangesSchema = z.object({
  changements: z.array(
    z.object({
      url: z.string(),
      oldStatus: z.string(),
      newStatus: z.string(),
      changedAt: z.string(),
    }),
  ),
  urls_comparees: z.number().int().nonnegative(),
  source: SourceStateSchema,
});
export type IndexChanges = z.infer<typeof IndexChangesSchema>;

export const ConfusionPairSchema = z.object({
  id: z.number(),
  pieceA: z.string(),
  pieceB: z.string(),
  category: z.string(),
  severity: z.string(),
  message: z.string().nullable(),
});
export type ConfusionPair = z.infer<typeof ConfusionPairSchema>;

export const CockpitContentStatsSchema = z.object({
  r4Total: MeasureSchema,
  r4Published: MeasureSchema,
  r5Total: MeasureSchema,
  r5Published: MeasureSchema,
  conseils: MeasureSchema,
  guides: MeasureSchema,
});
export type CockpitContentStats = z.infer<typeof CockpitContentStatsSchema>;
