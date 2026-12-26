/**
 * SEO Monitoring Controller — endpoints admin
 *
 * Expose :
 *  GET  /api/admin/seo-monitoring/credentials/health  — check SA credentials
 *  GET  /api/admin/seo-monitoring/timeseries/gsc      — GSC clicks/impressions/ctr/position
 *  GET  /api/admin/seo-monitoring/timeseries/ga4      — GA4 sessions/événements clés par jour
 *  GET  /api/admin/seo-monitoring/timeseries/cwv      — CWV LCP/CLS/INP par page
 *  GET  /api/admin/seo-monitoring/runs                — historique runs (event log)
 *  POST /api/admin/seo-monitoring/run/gsc             — trigger manuel GSC fetch (debug)
 *  POST /api/admin/seo-monitoring/run/ga4             — trigger manuel GA4 fetch (debug)
 *
 * Auth : AuthenticatedGuard + IsAdminGuard au niveau classe (même motif que
 * QualityHistoryController), cron/health compris — anonyme et non-admin → 403
 * sans appel de service. Avant 2026-09-11 le contrôleur n'avait AUCUN guard :
 * GET credentials/health répondait 200 sans session en PROD (vérifié) et les
 * POST run/* / audit/r-content/run étaient exposés de la même façon.
 */
import {
  BadRequestException,
  Body,
  Controller,
  Get,
  Logger,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { SupabaseClient, createClient } from '@supabase/supabase-js';
import { AuthenticatedGuard } from '@auth/authenticated.guard';
import { IsAdminGuard } from '@auth/is-admin.guard';
import { getEffectiveSupabaseKey } from '@common/utils';
import { computeDayCoverage, isIsoDate } from '@repo/seo-types';
import { GoogleCredentialsService } from '../services/google-credentials.service';
import { GscDailyFetcherService } from '../services/gsc-daily-fetcher.service';
import { Ga4DailyFetcherService } from '../services/ga4-daily-fetcher.service';
import {
  AuditFindingsService,
  type AuditType,
} from '../services/audit-findings.service';
import { RContentAuditorService } from '../services/r-content-auditor.service';
import {
  SeoMonitoringRunsService,
  type Ga4PartialState,
} from '../services/seo-monitoring-runs.service';
import { RagMirrorFreshnessService } from '../services/rag-mirror-freshness.service';

/**
 * Lecture de `__seo_ga4_daily` par pages : PostgREST plafonne chaque réponse à
 * 1000 lignes, et la table porte une ligne par (date, page, canal).
 */
const GA4_PAGE_SIZE = 1000;
/**
 * Borne de lecture (200 000 lignes). Atteinte, la série s'arrête au dernier
 * jour lu en entier et la réponse le déclare (`totals_scope.exhaustive: false`).
 */
const GA4_MAX_PAGES = 200;

@Controller('api/admin/seo-monitoring')
@UseGuards(AuthenticatedGuard, IsAdminGuard)
export class SeoMonitoringController {
  private readonly logger = new Logger(SeoMonitoringController.name);
  private readonly supabase: SupabaseClient;
  /** Premier jour GSC attendu (même paramètre gouverné que le planificateur d'ingestion). */
  private readonly gscExpectedFrom: string;

  constructor(
    private readonly credentials: GoogleCredentialsService,
    private readonly gscFetcher: GscDailyFetcherService,
    private readonly ga4Fetcher: Ga4DailyFetcherService,
    private readonly auditFindings: AuditFindingsService,
    private readonly rContentAuditor: RContentAuditorService,
    private readonly runsService: SeoMonitoringRunsService,
    private readonly ragMirrorFreshness: RagMirrorFreshnessService,
    configService: ConfigService,
  ) {
    const url = configService.get<string>('SUPABASE_URL') || '';
    // ADR-028 Option D — fallback to ANON_KEY in read-only mode (RLS protects writes)
    const key = getEffectiveSupabaseKey();
    if (!url || !key) {
      this.logger.warn(
        'SeoMonitoringController: Supabase env missing — service will fail on first call',
      );
    }
    this.supabase = createClient(url, key, {
      auth: { autoRefreshToken: false, persistSession: false },
    });
    // Source unique du plancher résolu (env validé + défaut) : le planificateur.
    this.gscExpectedFrom = this.gscFetcher.ingestionConfig.floorDate;
  }

  @Get('credentials/health')
  health() {
    return {
      monitoring_enabled: this.credentials.isMonitoringEnabled(),
      readiness: this.credentials.checkReadiness(),
      gsc_site_url: this.credentials.getGSCSiteUrl(),
      ga4_property: this.credentials.getGA4PropertyName(),
    };
  }

  /**
   * V0.A — GET /cron/health
   *
   * Last successful + last failed run par source d'ingestion + état du
   * mirror RAG (PR-E.2 — ADR-046 § Layer L3 RAG MIRROR read-only).
   * Source : `__seo_event_log` (event_type ENUM + payload JSONB) + manifest
   * `rag/knowledge/.last-sync.json` (cron sync-wiki-exports-to-rag.py).
   * Utilisé pour monitoring externe (Slack alerting / dashboard / readiness probe).
   *
   * `ga4_partial` : dates GA4 partielles encore ouvertes et leur reprise. Clé
   * ajoutée, sans effet sur `overall` ni sur `status`.
   */
  @Get('cron/health')
  async cronHealth() {
    const runs = await this.runsService.getRunsHealth(this.supabase);
    const now = Date.now();
    const staleThresholdHours = 36; // J-3 par défaut + tolérance 12h

    const sources = runs.map((r) => {
      const lastSuccessAgeHours = r.lastSuccessAt
        ? Math.round((now - new Date(r.lastSuccessAt).getTime()) / 3_600_000)
        : null;
      const isStale =
        lastSuccessAgeHours === null ||
        lastSuccessAgeHours > staleThresholdHours;
      return {
        ...r,
        lastSuccessAgeHours,
        status: isStale ? 'stale' : 'healthy',
      };
    });

    // PR-E.2 — fraîcheur du mirror L3 RAG (ADR-046)
    const ragMirror = await this.ragMirrorFreshness.checkFreshness();
    const ga4Partial = await this.ga4PartialState();

    const sourcesHealthy = sources.every((s) => s.status === 'healthy');
    const ragMirrorHealthy = ragMirror.status === 'healthy';
    const overall = sourcesHealthy && ragMirrorHealthy ? 'healthy' : 'stale';

    return {
      overall,
      monitoring_enabled: this.credentials.isMonitoringEnabled(),
      checked_at: new Date().toISOString(),
      stale_threshold_hours: staleThresholdHours,
      sources,
      ga4_partial: ga4Partial,
      rag_mirror: ragMirror,
    };
  }

  /** Dates GA4 partielles du journal, classées selon la fenêtre du job quotidien. */
  private ga4PartialState(): Promise<Ga4PartialState> {
    const { rollingDays, lookbackDays, floorDate } =
      this.ga4Fetcher.ingestionConfig;
    return this.runsService.getGa4PartialDates(this.supabase, {
      todayUtc: new Date().toISOString().slice(0, 10),
      rollingDays,
      lookbackDays,
      floorDate,
    });
  }

  /**
   * GET /timeseries/gsc?from=YYYY-MM-DD&to=YYYY-MM-DD&page=&group_by=&top=
   *
   * - `totals` + `daily` : `__seo_gsc_daily_property_total` (1 ligne/jour, total
   *   propriété sans dimension). Un jour absent reste ABSENT (listé dans
   *   `coverage.missing_dates`), jamais compté comme zéro. Chaque point porte
   *   `confirmed` (marqueur de commit posé) : un zéro confirmé est un vrai zéro ;
   *   une ligne sans marqueur (ancien ingesteur, qui l'écrivait en premier et à
   *   zéro si GSC ne renvoyait rien, ou réécriture interrompue) est listée dans
   *   `coverage.unconfirmed_dates` et interdit `complete`.
   * - `coverage` : jours attendus = [max(from, plancher d'ingestion) ..
   *   min(to, dernier jour présent)] ; le retard de finalisation GSC en queue de
   *   fenêtre est porté par `last_data_date`, pas compté manquant.
   * - Erreur de lecture (dont schéma sans `commit_version`) → `{ error }`, aucune
   *   couverture affirmée.
   * - `rows` : échantillon du grain requêtes (`__seo_gsc_daily`), ordre non
   *   garanti, borné par `top` — NON EXHAUSTIF (`rows_scope`).
   *
   * Défaut corrigé 2026-09-11 : les totaux et la courbe sommaient ≤ `top` lignes
   * arbitraires du grain requêtes (lui-même ~7 % des clics) → KPI faux.
   * `page` filtre uniquement l'échantillon `rows` (le total propriété n'a pas de page).
   */
  @Get('timeseries/gsc')
  async timeseriesGsc(
    @Query('from') from?: string,
    @Query('to') to?: string,
    @Query('page') page?: string,
    @Query('group_by') groupBy: 'date' | 'page' | 'query' | 'device' = 'date',
    @Query('top') top?: string,
  ) {
    const dateTo = to ?? new Date().toISOString().slice(0, 10);
    const dateFrom =
      from ?? new Date(Date.now() - 90 * 86_400_000).toISOString().slice(0, 10);
    if (!isIsoDate(dateFrom) || !isIsoDate(dateTo) || dateFrom > dateTo) {
      throw new BadRequestException(
        `from/to : dates ISO YYYY-MM-DD attendues avec from <= to (reçu ${dateFrom} → ${dateTo})`,
      );
    }
    const parsedTop = Number.parseInt(top ?? '500', 10);
    const limit = Number.isFinite(parsedTop)
      ? Math.min(Math.max(parsedTop, 1), 5000)
      : 500;

    const totalsRes = await this.supabase
      .from('__seo_gsc_daily_property_total')
      .select('date, clicks, impressions, ctr, position, commit_version')
      .gte('date', dateFrom)
      .lte('date', dateTo)
      .order('date', { ascending: true })
      // 1 ligne/jour : 1000 = ~2,7 ans, au-delà de la rétention GSC (16 mois).
      .limit(1000);
    if (totalsRes.error) {
      return { error: totalsRes.error.message, rows: [] };
    }

    let query = this.supabase
      .from('__seo_gsc_daily')
      .select('date, page, query, device, clicks, impressions, ctr, position')
      .gte('date', dateFrom)
      .lte('date', dateTo);

    if (page) query = query.ilike('page', `%${page}%`);

    const { data, error } = await query.limit(limit);
    if (error) {
      return { error: error.message, rows: [] };
    }
    const rows = data ?? [];

    const daily = (totalsRes.data ?? []).map((d) => ({
      date: String(d.date),
      clicks: Number(d.clicks) || 0,
      impressions: Number(d.impressions) || 0,
      ctr: Number(d.ctr) || 0,
      position: Number(d.position) || 0,
      confirmed: d.commit_version !== null && d.commit_version !== undefined,
    }));
    const totals = daily.reduce(
      (acc, d) => {
        acc.clicks += d.clicks;
        acc.impressions += d.impressions;
        acc.position_sum += d.position * d.impressions;
        return acc;
      },
      { clicks: 0, impressions: 0, position_sum: 0 },
    );
    const lastDataDate = daily[daily.length - 1]?.date ?? null;
    const expectedFrom =
      dateFrom > this.gscExpectedFrom ? dateFrom : this.gscExpectedFrom;
    const expectedTo =
      lastDataDate && lastDataDate < dateTo ? lastDataDate : dateTo;
    const days =
      lastDataDate && expectedFrom <= expectedTo
        ? computeDayCoverage({
            from: expectedFrom,
            to: expectedTo,
            presentDates: daily.map((d) => d.date),
            confirmedDates: daily.filter((d) => d.confirmed).map((d) => d.date),
          })
        : null;

    return {
      from: dateFrom,
      to: dateTo,
      group_by: groupBy,
      rows,
      rows_scope: {
        grain: 'query' as const,
        exhaustive: false,
        limit,
        returned: rows.length,
        truncated: rows.length >= limit,
      },
      daily,
      totals: {
        clicks: totals.clicks,
        impressions: totals.impressions,
        ctr: totals.impressions > 0 ? totals.clicks / totals.impressions : 0,
        avg_position:
          totals.impressions > 0 ? totals.position_sum / totals.impressions : 0,
      },
      coverage: {
        grain: 'property_total' as const,
        last_data_date: lastDataDate,
        expected_from: days?.from ?? null,
        expected_to: days?.to ?? null,
        days_expected: days?.daysExpected ?? 0,
        days_present: days?.daysPresent ?? 0,
        days_confirmed: days?.daysConfirmed ?? 0,
        missing_dates: days?.missingDates ?? [],
        unconfirmed_dates: days?.unconfirmedDates ?? [],
        // aucune donnée → pas « complet » (rien n'est affirmé)
        complete: days?.complete ?? false,
      },
    };
  }

  /**
   * GET /timeseries/ga4?from=YYYY-MM-DD&to=YYYY-MM-DD&page=
   *
   * - `daily` + `totals` : somme de TOUTES les lignes (date, page, canal) de la
   *   fenêtre, lues par pages ordonnées sur la clé primaire. Tous canaux
   *   confondus, pas le seul trafic organique.
   * - `conversions` = événements clés GA4 (métrique `keyEvents` du collecteur).
   *   Ce ne sont pas des commandes payées.
   * - `totals_scope` : lignes lues, jours présents, dernier jour. Si la borne de
   *   lecture est atteinte, le dernier jour (lu en partie) est retiré de la
   *   série et `exhaustive` vaut false. Un jour absent n'est pas un zéro.
   * - `rows` : première page du détail, NON EXHAUSTIVE (`rows_scope`).
   * - Erreur de lecture, à n'importe quelle page → `{ error }`, aucun total.
   *
   * Défaut corrigé 2026-11-12 : les totaux et la courbe sommaient une seule
   * réponse non ordonnée, plafonnée à 1000 lignes — une fraction arbitraire de
   * la fenêtre dès que celle-ci dépassait quelques jours.
   */
  @Get('timeseries/ga4')
  async timeseriesGa4(
    @Query('from') from?: string,
    @Query('to') to?: string,
    @Query('page') page?: string,
  ) {
    const dateTo = to ?? new Date().toISOString().slice(0, 10);
    const dateFrom =
      from ?? new Date(Date.now() - 90 * 86_400_000).toISOString().slice(0, 10);
    if (!isIsoDate(dateFrom) || !isIsoDate(dateTo) || dateFrom > dateTo) {
      throw new BadRequestException(
        `from/to : dates ISO YYYY-MM-DD attendues avec from <= to (reçu ${dateFrom} → ${dateTo})`,
      );
    }

    const byDate = new Map<string, { sessions: number; conversions: number }>();
    let sample: Array<Record<string, unknown>> = [];
    let rowsRead = 0;
    let boundReached = false;

    for (let pageIndex = 0; pageIndex < GA4_MAX_PAGES; pageIndex++) {
      const offset = pageIndex * GA4_PAGE_SIZE;
      let query = this.supabase
        .from('__seo_ga4_daily')
        .select(
          'date, page, channel, sessions, conversions, bounce_rate, avg_session_duration',
        )
        .gte('date', dateFrom)
        .lte('date', dateTo);

      if (page) query = query.ilike('page', `%${page}%`);

      const { data, error } = await query
        .order('date', { ascending: true })
        .order('page', { ascending: true })
        .order('channel', { ascending: true })
        .range(offset, offset + GA4_PAGE_SIZE - 1);
      if (error) return { error: error.message, rows: [] };

      const batch = data ?? [];
      if (pageIndex === 0) sample = batch;
      for (const r of batch) {
        const date = String(r.date);
        const acc = byDate.get(date) ?? { sessions: 0, conversions: 0 };
        acc.sessions += Number(r.sessions) || 0;
        acc.conversions += Number(r.conversions) || 0;
        byDate.set(date, acc);
      }
      rowsRead += batch.length;
      boundReached = batch.length === GA4_PAGE_SIZE;
      if (!boundReached) break;
    }

    const daily = Array.from(byDate.entries())
      .map(([date, v]) => ({ date, ...v }))
      .sort((a, b) => a.date.localeCompare(b.date));
    // Borne atteinte : le dernier jour lu peut être partiel, il sort de la série.
    if (boundReached) {
      const dropped = daily.pop();
      this.logger.warn(
        `timeseries/ga4 ${dateFrom}→${dateTo} : borne de lecture atteinte (${rowsRead} lignes), série arrêtée avant ${dropped?.date ?? 'n/a'}`,
      );
    }
    const totals = daily.reduce(
      (acc, d) => {
        acc.sessions += d.sessions;
        acc.conversions += d.conversions;
        return acc;
      },
      { sessions: 0, conversions: 0 },
    );

    return {
      from: dateFrom,
      to: dateTo,
      rows: sample,
      rows_scope: {
        grain: 'date_page_channel' as const,
        exhaustive: false,
        limit: GA4_PAGE_SIZE,
        returned: sample.length,
        truncated: sample.length >= GA4_PAGE_SIZE,
      },
      daily,
      totals,
      totals_scope: {
        grain: 'date' as const,
        channels: 'all' as const,
        exhaustive: !boundReached,
        rows_read: rowsRead,
        days_present: daily.length,
        last_data_date: daily[daily.length - 1]?.date ?? null,
      },
    };
  }

  @Get('timeseries/cwv')
  async timeseriesCwv(
    @Query('page') page?: string,
    @Query('from') from?: string,
    @Query('to') to?: string,
  ) {
    const dateTo = to ?? new Date().toISOString().slice(0, 10);
    const dateFrom =
      from ?? new Date(Date.now() - 90 * 86_400_000).toISOString().slice(0, 10);

    let query = this.supabase
      .from('__seo_cwv_daily')
      .select('date, page, lcp, cls, inp, ttfb')
      .gte('date', dateFrom)
      .lte('date', dateTo);

    if (page) query = query.eq('page', page);

    const { data, error } = await query.limit(2000);
    if (error) return { error: error.message, rows: [] };

    return { from: dateFrom, to: dateTo, rows: data ?? [] };
  }

  /**
   * Read CrUX field history (ADR-063).
   * Returns weekly p75 LCP/INP/CLS/TTFB/FCP rows from `__seo_crux_field_history`.
   *
   * Query params (mutually exclusive origin XOR url) :
   *  - days       : lookback window in days (default 180)
   *  - origin     : origin URL (default https://www.automecanik.com)
   *  - url        : URL-level lookup (origin-level if omitted)
   *  - formFactor : PHONE (default) | DESKTOP | TABLET | ALL_FORM_FACTORS
   */
  @Get('timeseries/crux')
  async timeseriesCrux(
    @Query('days') days?: string,
    @Query('origin') origin?: string,
    @Query('url') url?: string,
    @Query('formFactor') formFactor?: string,
  ) {
    const dayCount = Math.min(parseInt(days ?? '180', 10) || 180, 365);
    const dateTo = new Date().toISOString().slice(0, 10);
    const dateFrom = new Date(Date.now() - dayCount * 86_400_000)
      .toISOString()
      .slice(0, 10);
    const ff = (formFactor ?? 'PHONE').toUpperCase();
    const originResolved = origin ?? 'https://www.automecanik.com';

    let query = this.supabase
      .from('__seo_crux_field_history')
      .select(
        'origin, url, form_factor, collection_period_start_date, collection_period_end_date, p75_lcp_ms, p75_inp_ms, p75_cls, p75_ttfb_ms, p75_fcp_ms, fetched_at, source_api',
      )
      .gte('collection_period_end_date', dateFrom)
      .lte('collection_period_end_date', dateTo)
      .eq('form_factor', ff)
      .eq('origin', originResolved);

    if (url) {
      query = query.eq('url', url);
    } else {
      query = query.is('url', null);
    }

    const { data, error } = await query
      .order('collection_period_end_date', { ascending: false })
      .limit(500);
    if (error) return { error: error.message, rows: [] };

    return {
      from: dateFrom,
      to: dateTo,
      origin: originResolved,
      url: url ?? null,
      form_factor: ff,
      rows: data ?? [],
    };
  }

  @Get('runs')
  async runs(@Query('limit') limit?: string) {
    const max = Math.min(parseInt(limit ?? '50', 10), 500);
    const { data, error } = await this.supabase
      .from('__seo_event_log')
      .select(
        'id, event_type, severity, payload, created_at, ack_at, resolved_at',
      )
      .in('event_type', [
        'ingestion_run_started',
        'ingestion_run_completed',
        'ingestion_run_failed',
      ])
      .order('created_at', { ascending: false })
      .limit(max);

    if (error) return { error: error.message, rows: [] };
    return { rows: data ?? [], ga4_partial: await this.ga4PartialState() };
  }

  @Post('run/gsc')
  async runGsc(@Body() body: { date?: string; dryRun?: boolean }) {
    const date =
      body.date ?? new Date(Date.now() - 86_400_000).toISOString().slice(0, 10); // J-1 par défaut
    return this.gscFetcher.fetchAndPersist({
      date,
      ...(body.dryRun === undefined ? {} : { dryRun: body.dryRun }),
    });
  }

  @Post('run/ga4')
  async runGa4(@Body() body: { date?: string; dryRun?: boolean }) {
    const date =
      body.date ?? new Date(Date.now() - 86_400_000).toISOString().slice(0, 10);
    return this.ga4Fetcher.fetchAndPersist({
      date,
      ...(body.dryRun === undefined ? {} : { dryRun: body.dryRun }),
    });
  }

  // ─── Phase 2 — On-page audit findings ────────────────────────────────

  /**
   * GET /audit/findings?type=canonical_conflict&limit=
   * Liste les findings open d'un audit_type.
   */
  @Get('audit/findings')
  async listFindings(
    @Query('type') type: AuditType = 'canonical_conflict',
    @Query('limit') limit?: string,
  ) {
    const max = Math.min(parseInt(limit ?? '100', 10), 1000);
    const rows = await this.auditFindings.listOpen(type, max);
    return { audit_type: type, count: rows.length, rows };
  }

  /**
   * GET /audit/findings/summary?type=
   * Aggrégat par severity (KPI cards dashboard).
   */
  @Get('audit/findings/summary')
  async findingsSummary(@Query('type') type: AuditType = 'r_content_gap') {
    const bySeverity = await this.auditFindings.countOpenBySeverity(type);
    const total = Object.values(bySeverity).reduce((a, b) => a + b, 0);
    return { audit_type: type, total, by_severity: bySeverity };
  }

  /**
   * POST /audit/r-content/run
   * Trigger manuel R-content audit (Phase 2a').
   * Audite les tables persistées __seo_gamme_conseil, _purchase_guide,
   * _reference, _brand_editorial. Retourne récap by_source + by_gap_type.
   */
  @Post('audit/r-content/run')
  async runRContentAudit(
    @Body()
    body: {
      sources?: Array<
        'conseil' | 'purchase_guide' | 'reference' | 'brand_editorial'
      >;
      thinContentThreshold?: number;
      dryRun?: boolean;
    },
  ) {
    return this.rContentAuditor.audit({
      ...(body.sources === undefined ? {} : { sources: body.sources }),
      ...(body.thinContentThreshold === undefined
        ? {}
        : { thinContentThreshold: body.thinContentThreshold }),
      ...(body.dryRun === undefined ? {} : { dryRun: body.dryRun }),
    });
  }
}
