/**
 * SEO Monitoring Runs Service
 *
 * Wrapper d'écriture dans la table unifiée `__seo_event_log`
 * pour les événements de type `ingestion_run_*` (started/completed/failed).
 *
 * Sert d'audit trail pour les fetchers GSC/GA4/CWV/Links.
 *
 * Refs:
 * - 20260425_seo_event_log.sql (migration)
 * - packages/seo-types/src/intelligence.ts (Zod schemas)
 */
import { Injectable, Logger } from '@nestjs/common';
import { SupabaseClient } from '@supabase/supabase-js';
import { randomUUID } from 'crypto';
import * as os from 'os';
import { addDaysIso } from '@repo/seo-types';
import { resolveBuildIdentity } from '@common/utils/build-identity.util';
import { ga4RereadDryRunCommand } from '../cli/run-ingestion-backfill.args';

export type IngestionSource =
  | 'gsc'
  | 'ga4'
  | 'cwv'
  | 'gsc_links'
  | 'indexation'
  | 'crux';

/**
 * Champs additionnels du payload (dates planifiées, runtime exécutant…).
 * Les clés de base du journal priment toujours sur `extra`.
 */
export type RunPayloadExtra = Record<string, unknown>;

export interface RunStartContext {
  source: IngestionSource;
  scope: string;
  expectedPages?: number;
  extra?: RunPayloadExtra;
}

/**
 * Identité du runtime qui exécute l'ingestion. Plusieurs runtimes enregistrent
 * le job quotidien : sans cette trace, impossible de prouver lequel a (ou n'a
 * pas) collecté un jour donné (constat 2026-09-10). `git_sha` suit le même
 * contrôle que le Command Center : une déclaration invalide ou divergente est
 * journalisée null, jamais recopiée dans la preuve.
 */
export function runtimeIdentity(): Record<string, unknown> {
  return {
    hostname: os.hostname(),
    pid: process.pid,
    node_env: process.env.NODE_ENV ?? null,
    git_sha: resolveBuildIdentity().sha,
  };
}

export interface RunCompleteContext {
  runId: string;
  source: IngestionSource;
  rowsInserted: number;
  rowsUpdated: number;
  durationSeconds: number;
  apiCalls: number;
  warnings?: string[];
  extra?: RunPayloadExtra;
}

export interface RunFailContext {
  runId: string;
  source: IngestionSource;
  errorClass:
    | 'quota_exceeded'
    | 'auth_failure'
    | 'network'
    | 'schema_drift'
    | 'db_constraint'
    | 'unknown';
  errorMessage: string;
  partialRowsInserted: number;
  retryScheduled: boolean;
  extra?: RunPayloadExtra;
}

/** Runs GA4 terminés relus pour l'état des dates partielles (un par jour : ~6 mois). */
export const GA4_PARTIAL_JOURNAL_RUNS = 200;

interface Ga4PartialDate {
  date: string;
  /** Run le plus récent qui a lu la date ; il l'a laissée partielle. */
  run_id: string | null;
  seen_at: string;
  resume: 'rolling_window' | 'backfill' | 'cli';
  resume_label: string;
  /** Plan à blanc de la relecture ; null si le job quotidien relit la date. */
  dry_run_command: string | null;
}

export type Ga4PartialState =
  | {
      state: 'READ';
      runs_read: number;
      runs_limit: number;
      /** Borne de lecture atteinte : une date partielle plus ancienne n'apparaît pas. */
      truncated: boolean;
      oldest_run_at: string | null;
      rolling_days: number;
      dates: Ga4PartialDate[];
      note: string;
    }
  | { state: 'UNAVAILABLE'; reason: string; dates: null };

const GA4_RESUME_LABEL: Record<Ga4PartialDate['resume'], string> = {
  rolling_window: 'relue par la fenêtre glissante du job quotidien',
  backfill:
    'relue par le rattrapage du job quotidien (date absente de la base)',
  cli: 'à reprendre par la CLI',
};

const isoDates = (v: unknown): string[] =>
  Array.isArray(v) ? v.filter((d): d is string => typeof d === 'string') : [];

/**
 * Dates GA4 encore partielles d'après le journal, `events` du plus récent au
 * plus ancien. Le run le plus récent qui a écrit une date ou l'a laissée
 * partielle décide : seule une relecture complète réécrite sans collision
 * (`ingested` sans `partial`) la sort de la liste. Ne lèvent rien, l'état
 * précédent tient :
 *  - une date en échec, non relue ;
 *  - une relecture vide (`empty`) : elle n'écrit ni ne supprime rien, les
 *    lignes de la lecture partielle restent en base ;
 *  - un run limité à des segments de pages (`segment`) : lecture incomplète.
 *
 * Reprise : le passage quotidien de demain ancre sur J-2. Il relit
 * `rollingDays` jours (« fenêtre glissante ») et, sur `lookbackDays` jours
 * sans descendre sous `floorDate`, les dates absentes de la base
 * (« rattrapage »). L'absence en base est prouvée par le run qui décide : il a
 * planifié la date en rattrapage (`backfill`) et n'en a écrit aucune ligne.
 * Une écriture en échec (`failed`) a pu laisser un premier lot en base : dans ce
 * run ou un run plus récent, comme un run par segment plus récent, elle retire
 * la preuve. Sans preuve, une date hors fenêtre glissante n'est relue par aucun
 * passage à venir : « à reprendre par la CLI ». Aucune reprise n'est lancée
 * d'ici.
 */
export function summarizeGa4PartialDates(
  events: ReadonlyArray<{ created_at: string; payload: unknown }>,
  ctx: {
    todayUtc: string;
    rollingDays: number;
    lookbackDays: number;
    floorDate: string;
  },
): Ga4PartialDate[] {
  const rollingFrom = addDaysIso(ctx.todayUtc, -(1 + ctx.rollingDays));
  const lookbackFrom = addDaysIso(ctx.todayUtc, -(1 + ctx.lookbackDays));
  const backfillFrom =
    lookbackFrom < ctx.floorDate ? ctx.floorDate : lookbackFrom;
  const latest = new Map<string, Ga4PartialDate | null>();
  // Dates d'un run plus récent, par segment ou en échec : présence en base inconnue.
  const presenceUnknown = new Set<string>();
  for (const event of events) {
    const payload = (event.payload ?? {}) as {
      run_id?: unknown;
      dates?: Record<string, unknown> | null;
    };
    const dates = payload.dates ?? {};
    const partial = new Set(isoDates(dates.partial));
    const ingested = new Set(isoDates(dates.ingested));
    const backfill = new Set(isoDates(dates.backfill));
    const segment = new Set(isoDates(dates.segment));
    const failed = new Set(
      isoDates(
        Array.isArray(dates.failed) ? dates.failed.map((f) => f?.date) : [],
      ),
    );
    for (const date of [...partial, ...ingested]) {
      if (latest.has(date)) continue;
      if (!partial.has(date)) {
        if (!segment.has(date)) latest.set(date, null);
        continue;
      }
      const absentFromBase =
        backfill.has(date) &&
        !ingested.has(date) &&
        !failed.has(date) &&
        !presenceUnknown.has(date);
      const resume: Ga4PartialDate['resume'] =
        date >= rollingFrom
          ? 'rolling_window'
          : absentFromBase && date >= backfillFrom
            ? 'backfill'
            : 'cli';
      latest.set(date, {
        date,
        run_id: typeof payload.run_id === 'string' ? payload.run_id : null,
        seen_at: event.created_at,
        resume,
        resume_label: GA4_RESUME_LABEL[resume],
        dry_run_command: resume === 'cli' ? ga4RereadDryRunCommand(date) : null,
      });
    }
    for (const date of [...segment, ...failed]) presenceUnknown.add(date);
  }
  return [...latest.values()]
    .filter((d): d is Ga4PartialDate => d !== null)
    .sort((a, b) => (a.date < b.date ? 1 : -1));
}

@Injectable()
export class SeoMonitoringRunsService {
  private readonly logger = new Logger(SeoMonitoringRunsService.name);

  /**
   * Started event — appelé en début de fetch. Retourne un run_id à passer
   * aux completion/fail handlers.
   */
  async logStarted(
    supabase: SupabaseClient,
    ctx: RunStartContext,
  ): Promise<string> {
    const runId = randomUUID();
    const { error } = await supabase.from('__seo_event_log').insert({
      event_type: 'ingestion_run_started',
      severity: 'info',
      payload: {
        ...ctx.extra,
        run_id: runId,
        source: ctx.source,
        scope: ctx.scope,
        expected_pages: ctx.expectedPages ?? null,
      },
    });
    if (error) {
      this.logger.error(`event_log insert failed (started): ${error.message}`);
    }
    return runId;
  }

  /**
   * Completed event — appelé en fin de fetch réussi (incl. partial OK).
   */
  async logCompleted(
    supabase: SupabaseClient,
    ctx: RunCompleteContext,
  ): Promise<void> {
    const { error } = await supabase.from('__seo_event_log').insert({
      event_type: 'ingestion_run_completed',
      severity: 'info',
      payload: {
        ...ctx.extra,
        run_id: ctx.runId,
        source: ctx.source,
        rows_inserted: ctx.rowsInserted,
        rows_updated: ctx.rowsUpdated,
        duration_seconds: ctx.durationSeconds,
        api_calls: ctx.apiCalls,
        warnings: ctx.warnings ?? [],
      },
      resolved_at: new Date().toISOString(),
    });
    if (error) {
      this.logger.error(
        `event_log insert failed (completed): ${error.message}`,
      );
    }
  }

  /**
   * V0.A — Health snapshot par source.
   *
   * Retourne pour chaque source (`gsc`, `ga4`, `cwv`, `gsc_links`) :
   * - `last_success_at` : created_at du dernier `ingestion_run_completed`
   * - `last_failure_at` : created_at du dernier `ingestion_run_failed`
   * - `last_failure_class` / `last_failure_message`
   *
   * Source de vérité : `__seo_event_log` (table générique typée par event_type ENUM
   * + payload JSONB — index GIN existant). Cf. plan V0.A.
   */
  async getRunsHealth(
    supabase: SupabaseClient,
    sources: IngestionSource[] = ['gsc', 'ga4', 'cwv', 'gsc_links'],
  ): Promise<
    Array<{
      source: IngestionSource;
      lastSuccessAt: string | null;
      lastFailureAt: string | null;
      lastFailureClass: string | null;
      lastFailureMessage: string | null;
    }>
  > {
    const out: Awaited<ReturnType<typeof this.getRunsHealth>> = [];

    for (const source of sources) {
      const [success, failure] = await Promise.all([
        supabase
          .from('__seo_event_log')
          .select('created_at')
          .eq('event_type', 'ingestion_run_completed')
          .eq('payload->>source', source)
          .order('created_at', { ascending: false })
          .limit(1)
          .maybeSingle(),
        supabase
          .from('__seo_event_log')
          .select('created_at, payload')
          .eq('event_type', 'ingestion_run_failed')
          .eq('payload->>source', source)
          .order('created_at', { ascending: false })
          .limit(1)
          .maybeSingle(),
      ]);

      const failurePayload = (failure.data?.payload ?? null) as {
        error_class?: string;
        error_message?: string;
      } | null;

      out.push({
        source,
        lastSuccessAt: success.data?.created_at ?? null,
        lastFailureAt: failure.data?.created_at ?? null,
        lastFailureClass: failurePayload?.error_class ?? null,
        lastFailureMessage: failurePayload?.error_message ?? null,
      });
    }

    return out;
  }

  /**
   * Dates GA4 partielles encore ouvertes, lues dans le journal
   * (`payload.dates` des runs terminés). Lecture seule et bornée. Un journal
   * illisible rend `UNAVAILABLE`, jamais une liste vide.
   */
  async getGa4PartialDates(
    supabase: SupabaseClient,
    ctx: Parameters<typeof summarizeGa4PartialDates>[1],
  ): Promise<Ga4PartialState> {
    const { data, error } = await supabase
      .from('__seo_event_log')
      .select('created_at, payload')
      .in('event_type', ['ingestion_run_completed', 'ingestion_run_failed'])
      .eq('payload->>source', 'ga4')
      .order('created_at', { ascending: false })
      .limit(GA4_PARTIAL_JOURNAL_RUNS);
    if (error) {
      return {
        state: 'UNAVAILABLE',
        reason: `journal GA4 illisible : ${error.message}`,
        dates: null,
      };
    }
    const events = (data ?? []) as Array<{
      created_at: string;
      payload: unknown;
    }>;
    return {
      state: 'READ',
      runs_read: events.length,
      runs_limit: GA4_PARTIAL_JOURNAL_RUNS,
      truncated: events.length === GA4_PARTIAL_JOURNAL_RUNS,
      oldest_run_at: events[events.length - 1]?.created_at ?? null,
      rolling_days: ctx.rollingDays,
      dates: summarizeGa4PartialDates(events, ctx),
      note:
        'Aucune reprise automatique hors du job quotidien : il relit la ' +
        'fenêtre glissante et, sur ses ' +
        `${ctx.lookbackDays} derniers jours, les dates absentes de la base. ` +
        'La commande est un plan à blanc, à lancer depuis backend/ sur le ' +
        "code compilé ; l'écriture demande --apply et l'accord de l'owner.",
    };
  }

  /**
   * Failed event — appelé sur échec irréversible (après retry).
   * Ne lève pas l'exception : on veut éviter de cascader la failure.
   */
  async logFailed(
    supabase: SupabaseClient,
    ctx: RunFailContext,
  ): Promise<void> {
    const severity = ctx.errorClass === 'quota_exceeded' ? 'high' : 'critical';
    const { error } = await supabase.from('__seo_event_log').insert({
      event_type: 'ingestion_run_failed',
      severity,
      payload: {
        ...ctx.extra,
        run_id: ctx.runId,
        source: ctx.source,
        error_class: ctx.errorClass,
        error_message: ctx.errorMessage,
        partial_rows_inserted: ctx.partialRowsInserted,
        retry_scheduled: ctx.retryScheduled,
      },
    });
    if (error) {
      this.logger.error(`event_log insert failed (failed): ${error.message}`);
    }
  }
}
