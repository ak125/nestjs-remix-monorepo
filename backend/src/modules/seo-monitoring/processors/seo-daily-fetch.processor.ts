/**
 * SEO Daily Fetch Processor
 *
 * Orchestre l'ingestion quotidienne des sources Google gratuites
 * (GSC, GA4, CWV, GSC Links) dans `__seo_*_daily` via les fetchers
 * existants du `SeoMonitoringModule`.
 *
 * Job BullMQ : `@Process('daily-fetch')` sur queue `seo-monitor`.
 * Schedule par `SeoMonitorSchedulerService.setupDailyFetchJob()` (cron 04:00 UTC).
 *
 * Refs:
 * - `.claude/plans/utiliser-la-meilleure-approche-zippy-waterfall.md` — V0.A
 * - ADR-025 SEO Department Architecture (governance-vault)
 * - ADR-028 Option D — READ_ONLY gate au processor (memory `feedback_readonly_gate_at_processor_not_scheduler.md`)
 * - `feedback_dual_fallback_env_vs_technical.md` — fallback env `[READ_ONLY]` séparé du technique
 */
import { OnQueueError, OnQueueFailed, Process, Processor } from '@nestjs/bull';
import { Logger } from '@nestjs/common';
import { Job } from 'bull';
import { getAppConfig } from '../../../config/app.config';
import { getErrorMessage } from '../../../common/utils/error.utils';
import { AdminJobHealthService } from '../../admin/services/admin-job-health.service';
import { CruxAlerterService } from '../services/crux-alerter.service';
import { CruxFieldFetcherService } from '../services/crux-field-fetcher.service';
import { Ga4DailyFetcherService } from '../services/ga4-daily-fetcher.service';
import { GscDailyFetcherService } from '../services/gsc-daily-fetcher.service';
import {
  GSC_LINKS_COLLECTOR_NOT_IMPLEMENTED,
  GscLinksFetcherService,
} from '../services/gsc-links-fetcher.service';
import { GscIndexHistoryCollectorService } from '../services/gsc-index-history-collector.service';

export type DailyFetchTask =
  | 'all'
  | 'gsc'
  | 'ga4'
  | 'gsc_links'
  | 'crux'
  | 'indexation';

export interface SeoDailyFetchJobData {
  /** Ancre ISO (YYYY-MM-DD). Si absent, J-3 UTC (planification ; finalité GSC décidée par sonde). */
  date?: string;
  /**
   * Périmètre : `all` lance GSC + GA4 + GSC Links.
   * **CWV est exclu volontairement de V0.A** : `CwvFetcherService` exige une liste
   * `pages: string[]` (sample top 1k) qui sera produite par le `gsc-coverage-fetcher`
   * en V0.D. Tant que ce sample n'est pas calculé, CWV est déclenché à la demande
   * (route admin) avec une liste de pages explicite.
   * Défaut `all`.
   */
  task?: DailyFetchTask;
  /** Origine du déclenchement (audit trail). */
  triggeredBy: 'scheduler' | 'api' | 'manual';
}

export interface SeoDailyFetchPerSourceResult {
  source: 'gsc' | 'ga4' | 'gsc_links' | 'crux' | 'indexation';
  status: 'ok' | 'skipped' | 'failed';
  rowsInserted: number;
  durationSeconds: number;
  message?: string | undefined;
}

export interface SeoDailyFetchResult {
  date: string;
  triggeredBy: SeoDailyFetchJobData['triggeredBy'];
  task: DailyFetchTask;
  perSource: SeoDailyFetchPerSourceResult[];
  totalRowsInserted: number;
  totalDurationSeconds: number;
  startedAt: string;
  finishedAt: string;
}

@Processor('seo-monitor')
export class SeoDailyFetchProcessor {
  private readonly logger = new Logger(SeoDailyFetchProcessor.name);
  private readonly readOnly: boolean;
  private lastQueueErrorLog = 0;

  constructor(
    private readonly gscFetcher: GscDailyFetcherService,
    private readonly ga4Fetcher: Ga4DailyFetcherService,
    private readonly gscLinksFetcher: GscLinksFetcherService,
    private readonly cruxFetcher: CruxFieldFetcherService,
    private readonly cruxAlerter: CruxAlerterService,
    private readonly indexCollector: GscIndexHistoryCollectorService,
    private readonly jobHealth: AdminJobHealthService,
  ) {
    this.readOnly = getAppConfig().supabase.readOnly;
  }

  @Process('daily-fetch')
  async handleDailyFetch(
    job: Job<SeoDailyFetchJobData>,
  ): Promise<SeoDailyFetchResult> {
    const startedAt = Date.now();
    const date = job.data.date ?? defaultFetchDate();
    const task: DailyFetchTask = job.data.task ?? 'all';

    // ADR-028 Option D : READ_ONLY gate au processor (pas au scheduler).
    // Le cron reste registered pour valider le wiring BullMQ en preprod miroir
    // prod, mais le handler court-circuite sans appel API/DB.
    if (this.readOnly) {
      this.logger.warn(
        {
          metric: 'readonly.skipped',
          operation: 'seo-daily-fetch',
          jobId: job.id,
          date,
          task,
        },
        `[READ_ONLY] Skip seo-daily-fetch (job #${job.id}, date=${date}, task=${task})`,
      );
      return emptyResult(date, job.data.triggeredBy, task, startedAt);
    }

    this.logger.log(
      `🛰️ [Job #${job.id}] daily-fetch démarrage (date=${date}, task=${task}, triggeredBy=${job.data.triggeredBy})`,
    );

    const perSource: SeoDailyFetchPerSourceResult[] = [];
    const tasks =
      task === 'all'
        ? (['gsc', 'ga4', 'gsc_links', 'crux', 'indexation'] as const)
        : [task];

    let progressBase = 0;
    const progressStep = Math.floor(100 / tasks.length);

    for (const t of tasks) {
      try {
        const sourceStart = Date.now();
        let rowsInserted = 0;
        let status: SeoDailyFetchPerSourceResult['status'] = 'ok';
        let message: string | undefined;

        if (t === 'gsc') {
          // Ingestion multi-niveaux (5 grains) : fenêtre glissante gouvernée
          // (SEO_GSC_ROLLING_DAYS) + rattrapage des jours non commités de la
          // fenêtre SEO_GSC_BACKFILL_LOOKBACK_DAYS (plafonné par run).
          const r = await this.gscFetcher.fetchAndPersistMultiGrain({
            date,
            triggeredBy: job.data.triggeredBy,
          });
          rowsInserted = r.rowsInserted;
          if (
            r.warnings.includes('monitoring_disabled') ||
            r.warnings.includes('credentials_missing')
          ) {
            status = 'skipped';
            message = r.warnings.join(',');
          } else if (r.dates) {
            const d = r.dates;
            if (d.failed.length > 0) status = 'failed';
            message =
              `refresh=${d.refresh.length} backfill=${d.backfill.length} deferred=${d.deferred.length} ` +
              `ingested=${d.ingested.length} real_zero=${d.realZero.length} not_final=${d.notFinal.length} ` +
              `finality_unknown=${d.finalityUnknown.length} failed=${d.failed.length}`;
          }
        } else if (t === 'ga4') {
          // Ancre + jours absents de la fenêtre SEO_GA4_BACKFILL_LOOKBACK_DAYS.
          const r = await this.ga4Fetcher.fetchAndPersistWindow({
            anchorDate: date,
            triggeredBy: job.data.triggeredBy,
          });
          rowsInserted = r.rowsInserted;
          if (
            r.warnings.includes('monitoring_disabled') ||
            r.warnings.includes('credentials_missing')
          ) {
            status = 'skipped';
            message = r.warnings.join(',');
          } else {
            const d = r.dates;
            if (d.failed.length > 0) status = 'failed';
            message =
              `refresh=${d.refresh.length} backfill=${d.backfill.length} deferred=${d.deferred.length} ` +
              `ingested=${d.ingested.length} empty=${d.empty.length} partial=${d.partial.length} failed=${d.failed.length}`;
          }
        } else if (t === 'gsc_links') {
          const r = await this.gscLinksFetcher.fetchAndPersist({
            snapshotDate: date,
          });
          rowsInserted = r.rowsInserted;
          if (
            r.warnings.includes('monitoring_disabled') ||
            r.warnings.includes('credentials_missing') ||
            r.warnings.includes(GSC_LINKS_COLLECTOR_NOT_IMPLEMENTED)
          ) {
            status = 'skipped';
            message = r.warnings.join(',');
          }
        } else if (t === 'crux') {
          // ADR-063 — CrUX field ingestion + alerting daily
          const r = await this.cruxFetcher.fetchAndPersist({});
          rowsInserted = r.rowsInserted;
          if (r.warnings.includes('crux_client_unavailable')) {
            status = 'skipped';
            message = 'crux_client_unavailable';
          } else {
            // Trigger alerter on latest period (origin + URLs)
            const evalResult = await this.cruxAlerter.runDailyEvaluation();
            const noteParts: string[] = [];
            if (evalResult.evaluated > 0) {
              noteParts.push(`evaluated=${evalResult.evaluated}`);
            }
            if (
              evalResult.emittedOpen +
                evalResult.emittedStillOpen +
                evalResult.emittedResolved >
              0
            ) {
              noteParts.push(
                `alerts=open:${evalResult.emittedOpen}/still:${evalResult.emittedStillOpen}/resolved:${evalResult.emittedResolved}`,
              );
            }
            if (evalResult.errors.length > 0) {
              noteParts.push(`errors=${evalResult.errors.length}`);
            }
            message = noteParts.join(' ');
          }
        } else if (t === 'indexation') {
          // PR3 — snapshot d'indexation stratifié, échantillonné, quota-safe.
          // INERT-BY-DEFAULT (SEO_INDEX_HISTORY_ENABLED) : skip propre tant qu'off.
          const r = await this.indexCollector.fetchAndPersist({});
          rowsInserted = r.rowsInserted;
          if (
            r.warnings.includes('index_history_disabled') ||
            r.warnings.includes('monitoring_disabled') ||
            r.warnings.includes('credentials_missing')
          ) {
            status = 'skipped';
            message = r.warnings.join(',');
          } else {
            message = `inspected=${r.inspected} ${JSON.stringify(r.byStatus)}`;
          }
        }

        perSource.push({
          source: t,
          status,
          rowsInserted,
          durationSeconds: (Date.now() - sourceStart) / 1000,
          message,
        });
      } catch (error) {
        this.logger.error(
          `❌ [Job #${job.id}] daily-fetch ${t} failed: ${getErrorMessage(error)}`,
        );
        perSource.push({
          source: t,
          status: 'failed',
          rowsInserted: 0,
          durationSeconds: 0,
          message: getErrorMessage(error),
        });
        // Continue les autres sources : un échec GSC ne doit pas annuler GA4/CWV.
      }

      progressBase += progressStep;
      await job.progress(Math.min(progressBase, 100));
    }

    const totalDurationSeconds = (Date.now() - startedAt) / 1000;
    const totalRowsInserted = perSource.reduce((s, p) => s + p.rowsInserted, 0);
    const finishedAt = new Date().toISOString();

    this.logger.log(
      `✅ [Job #${job.id}] daily-fetch terminé en ${totalDurationSeconds.toFixed(1)}s — ${totalRowsInserted} rows insérés (${perSource.length} sources)`,
    );

    // Un succès n'est enregistré que si aucune source n'a échoué (avant :
    // recordSuccess systématique, même avec GSC/GA4 en échec).
    const failedSources = perSource.filter((p) => p.status === 'failed');
    if (failedSources.length > 0) {
      this.jobHealth
        .recordFailure(
          'seo-daily-fetch',
          failedSources
            .map((p) => `${p.source}: ${p.message ?? 'failed'}`)
            .join(' | '),
        )
        .catch(() => {});
    } else {
      this.jobHealth
        .recordSuccess('seo-daily-fetch', Date.now() - startedAt)
        .catch(() => {});
    }

    return {
      date,
      triggeredBy: job.data.triggeredBy,
      task,
      perSource,
      totalRowsInserted,
      totalDurationSeconds,
      startedAt: new Date(startedAt).toISOString(),
      finishedAt,
    };
  }

  @OnQueueError()
  handleError(error: Error) {
    const now = Date.now();
    if (now - this.lastQueueErrorLog > 60_000) {
      this.logger.error(
        `❌ Erreur queue seo-monitor (daily-fetch): ${error.message}`,
      );
      this.lastQueueErrorLog = now;
    }
  }

  @OnQueueFailed()
  handleFailedJob(job: Job, error: Error) {
    if (job.name !== 'daily-fetch') {
      return; // pas notre handler — laisser SeoMonitorProcessor gérer
    }
    this.logger.error(
      `💥 [Job #${job.id}] daily-fetch échoué après ${job.attemptsMade} tentatives: ${error.message}`,
    );
    this.jobHealth
      .recordFailure('seo-daily-fetch', error.message)
      .catch(() => {});
  }
}

/**
 * Ancre J-3 (UTC) du job quotidien — pas une preuve de finalité.
 * GSC : la sonde `dataState: 'all'` décide jour par jour (capture 2026-09-11 :
 * dernier jour final J-3, metadata.firstIncompleteDate = J-2).
 * GA4 : aucune sonde ; J-3 reste une hypothèse de latence, non vérifiée ici.
 */
function defaultFetchDate(): string {
  const d = new Date(Date.now() - 3 * 86_400_000);
  return d.toISOString().slice(0, 10);
}

function emptyResult(
  date: string,
  triggeredBy: SeoDailyFetchJobData['triggeredBy'],
  task: DailyFetchTask,
  startedAt: number,
): SeoDailyFetchResult {
  const now = new Date().toISOString();
  return {
    date,
    triggeredBy,
    task,
    perSource: [],
    totalRowsInserted: 0,
    totalDurationSeconds: (Date.now() - startedAt) / 1000,
    startedAt: new Date(startedAt).toISOString(),
    finishedAt: now,
  };
}
