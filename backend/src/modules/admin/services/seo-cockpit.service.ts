/**
 * 🚀 SEO COCKPIT SERVICE - Service unifié pour le dashboard SEO Admin
 *
 * Agrège les données de:
 * - SeoMonitorSchedulerService (queue monitoring)
 * - RiskFlagsEngineService (risk flags)
 * - GooglebotDetectorService (crawl stats)
 * - GammeSeoAuditService (audit history)
 *
 * Une lecture en erreur ne devient jamais un zéro ni une liste vide : elle est
 * rendue « indisponible » avec sa cause (contrat : packages/seo-types/src/cockpit.ts).
 *
 * Pattern: Étend SupabaseBaseService (pas d'injection)
 */

import { Injectable } from '@nestjs/common';
import { SupabaseBaseService } from '@database/services/supabase-base.service';
import { RpcGateService } from '@security/rpc-gate/rpc-gate.service';
import { SeoMonitorSchedulerService } from '../../../workers/services/seo-monitor-scheduler.service';
import { RiskFlagsEngineService } from '../../seo/services/risk-flags-engine.service';
import { GooglebotDetectorService } from '../../seo/services/googlebot-detector.service';
import { GammeSeoAuditService } from './gamme-seo-audit.service';
import {
  SEO_SOURCE_STALE_HOURS,
  type CockpitAlert,
  type CockpitAlerts,
  type CockpitContentStats,
  type CockpitDashboard,
  type CockpitScore,
  type CockpitStatus,
  type CockpitSummary,
  type ConfusionPair,
  type CrawlActivityDay,
  type IndexChanges,
  type Measure,
  type SourceState,
} from '@repo/seo-types';

/** Résultat supabase-js dont l'erreur doit être lue, jamais ignorée. */
type CountResult = {
  count: number | null;
  error: { message: string } | null;
};

/** Page maximale lue pour comparer les relevés d'indexation (plafond PostgREST). */
const INDEX_HISTORY_ROWS = 1000;

/** Poids des volets du score, sur 100. */
const SCORE_WEIGHTS = {
  contenu: 30,
  risques: 30,
  crawl: 20,
  files: 20,
} as const;

export interface AuditStats {
  today: number;
  thisWeek: number;
  thisMonth: number;
  byAdmin: { email: string; count: number }[];
  byType: { type: string; count: number }[];
}

const absent = (
  statut: 'indisponible' | 'non_mesure',
  source: string,
  unite: string,
  cause: string,
): Measure => ({
  valeur: null,
  unite,
  statut,
  source,
  observe_le: null,
  periode: null,
  couverture: null,
  cause,
});

const mesure = (
  valeur: number,
  source: string,
  unite: string,
  extra: Partial<Measure> = {},
): Measure => ({
  valeur,
  unite,
  statut: 'verifie',
  source,
  observe_le: new Date().toISOString(),
  periode: null,
  couverture: null,
  cause: null,
  ...extra,
});

/** Un compte sans erreur mais nul au sens JavaScript n'est pas un zéro prouvé. */
const deCompte = (
  { count, error }: CountResult,
  source: string,
  unite: string,
): Measure =>
  error || typeof count !== 'number'
    ? absent(
        'indisponible',
        source,
        unite,
        error?.message || 'compte absent de la réponse',
      )
    : mesure(count, source, unite);

const messageOf = (error: unknown): string =>
  error instanceof Error ? error.message : String(error);

@Injectable()
export class SeoCockpitService extends SupabaseBaseService {
  constructor(
    private readonly schedulerService: SeoMonitorSchedulerService,
    private readonly riskFlagsEngine: RiskFlagsEngineService,
    private readonly googlebotDetector: GooglebotDetectorService,
    private readonly gammeSeoAudit: GammeSeoAuditService,
    rpcGate: RpcGateService,
  ) {
    super();
    this.rpcGate = rpcGate;
  }

  // ============================================================
  // DASHBOARD UNIFIÉ
  // ============================================================

  /**
   * Tableau de bord : chaque mesure garde son statut, une source en panne
   * n'efface pas les autres.
   */
  async getUnifiedDashboard(): Promise<CockpitDashboard> {
    const [files, risques, contenu, completude] = await Promise.all([
      this.getQueueMeasures(),
      this.getRiskMeasures(),
      this.getContentCounts(),
      this.getContentCompletion(),
    ]);
    // Aucun intergiciel n'alimente __seo_crawl_log : rien à lire, donc rien à dire.
    const crawl24h = absent(
      'non_mesure',
      '__seo_crawl_log',
      'requêtes',
      'suivi des passages de Googlebot non branché',
    );
    const mesures: CockpitDashboard['mesures'] = {
      ...files,
      ...risques,
      ...contenu,
      contentCompletion: completude,
      crawl24h,
    };
    const score = this.calculateScore(mesures);
    return { status: this.determineStatus(score), score, mesures };
  }

  /**
   * Résumé pour la barre latérale
   */
  async getExecutiveSummary(): Promise<CockpitSummary> {
    const { status, score } = await this.getUnifiedDashboard();
    return { status, score, lastUpdated: new Date().toISOString() };
  }

  // ============================================================
  // MONITORING
  // ============================================================

  /**
   * Activité de crawl sur N jours. Une erreur remonte : elle n'est pas
   * « aucune visite ».
   */
  async getCrawlActivity(days: number = 30): Promise<CrawlActivityDay[]> {
    // 🛡️ RPC Safety Gate
    const { data, error } = await this.callRpc<Record<string, unknown>[]>(
      'get_crawl_activity_by_day',
      {
        p_days: days,
      },
      { source: 'admin' },
    );
    if (error) throw this.rpcFailure(error);

    return (data ?? []).map((row) => ({
      date: String(row.crawl_date),
      count: Number(row.request_count) || 0,
      avgResponseMs: Math.round(Number(row.avg_response_ms) || 0),
      status2xx: Number(row.status_2xx) || 0,
      status3xx: Number(row.status_3xx) || 0,
      status4xx: Number(row.status_4xx) || 0,
      status5xx: Number(row.status_5xx) || 0,
    }));
  }

  /**
   * Changements d'indexation, déduits des relevés quotidiens échantillonnés de
   * `__seo_index_history` (une ligne par URL et par jour, sans ancien statut).
   * Seule une URL relevée au moins deux fois peut avoir changé.
   */
  async getIndexChanges(limit: number = 50): Promise<IndexChanges> {
    const source = '__seo_index_history';
    const { data, error } = await this.supabase
      .from(source)
      .select('url, index_status, snapshot_date')
      .order('snapshot_date', { ascending: false })
      .order('url')
      .limit(INDEX_HISTORY_ROWS);
    if (error) throw error;

    const rows = data ?? [];
    if (rows.length === 0) {
      return {
        changements: [],
        urls_comparees: 0,
        source: {
          source,
          statut: 'non_mesure',
          observe_le: null,
          cause: 'aucun relevé d’indexation enregistré',
        },
      };
    }

    const latest = new Map<string, (typeof rows)[number]>();
    const compared = new Set<string>();
    const changements: IndexChanges['changements'] = [];
    for (const row of rows) {
      const newer = latest.get(row.url);
      if (!newer) {
        latest.set(row.url, row);
      } else if (!compared.has(row.url)) {
        compared.add(row.url);
        if (newer.index_status !== row.index_status) {
          changements.push({
            url: row.url,
            oldStatus: row.index_status,
            newStatus: newer.index_status,
            changedAt: newer.snapshot_date,
          });
        }
      }
    }
    const observe_le = rows[0].snapshot_date;
    // Relevé daté au jour : il est ancien 36 h après la fin de ce jour.
    const ageHours =
      (Date.now() - Date.parse(`${observe_le}T23:59:59Z`)) / 3_600_000;
    const ancien = ageHours > SEO_SOURCE_STALE_HOURS;
    changements.sort((a, b) => b.changedAt.localeCompare(a.changedAt));
    return {
      changements: changements.slice(0, limit),
      urls_comparees: compared.size,
      source: {
        source,
        // Échantillon par construction (gsc-index-sampler), jamais un recensement.
        statut: ancien ? 'ancien' : 'partiel',
        observe_le,
        cause: `${ancien ? 'dernier relevé ancien ; ' : ''}échantillon : ${compared.size} URL relevées au moins deux fois, dans les ${rows.length} derniers relevés`,
      },
    };
  }

  /**
   * Alertes détectées, avec l'état de chaque source : une source muette se voit.
   * Les paires de `__seo_confusion_pairs` sont des règles éditoriales
   * permanentes, pas des incidents : elles ne produisent pas d'alerte.
   */
  async getConsolidatedAlerts(limit: number = 50): Promise<CockpitAlerts> {
    const now = new Date().toISOString();
    const [completude, files] = await Promise.all([
      this.readContentCompletion(),
      this.getQueueMeasures(),
    ]);
    const alertes: CockpitAlert[] = [];
    const sources: SourceState[] = [];

    if ('cause' in completude) {
      sources.push({
        source: 'complétude des gammes',
        statut: 'indisponible',
        observe_le: null,
        cause: completude.cause,
      });
    } else {
      sources.push({
        source: 'complétude des gammes',
        statut: 'verifie',
        observe_le: now,
        cause: null,
      });
      const missing = completude.totalPages - completude.withTitle;
      if (missing > 0) {
        alertes.push({
          id: 'content-gap-gammes',
          type: 'CONTENT_GAP',
          severity: missing > 50 ? 'HIGH' : 'MEDIUM',
          message: `${missing} gammes actives sans titre Google propre, sur ${completude.totalPages}`,
          url: '/admin/gammes-seo',
          timestamp: now,
        });
      }
    }

    const { queueFailed } = files;
    sources.push({
      source: queueFailed.source,
      statut: queueFailed.statut,
      observe_le: queueFailed.observe_le,
      cause: queueFailed.cause,
    });
    if (queueFailed.valeur) {
      alertes.push({
        id: 'queue-failed',
        type: 'QUEUE',
        severity: queueFailed.valeur >= 10 ? 'HIGH' : 'MEDIUM',
        message: `${queueFailed.valeur} contrôles SEO en échec dans la file`,
        url: '/admin/seo-hub/monitoring',
        timestamp: now,
      });
    }
    return { alertes: alertes.slice(0, limit), sources };
  }

  /**
   * Pièces à ne pas confondre dans les textes. Ce ne sont pas des URL à risque :
   * aucune adresse n'est déduite du nom d'une pièce.
   */
  async getConfusionPairs(
    limit: number = 100,
    offset: number = 0,
  ): Promise<{ paires: ConfusionPair[]; total: number | null }> {
    const { data, error, count } = await this.supabase
      .from('__seo_confusion_pairs')
      .select(
        'scp_id, scp_piece_a, scp_piece_b, scp_category, scp_severity, scp_message_fr',
        { count: 'exact' },
      )
      .eq('scp_enabled', true)
      .order('scp_penalty_critical', { ascending: false, nullsFirst: false })
      .order('scp_id')
      .range(offset, offset + limit - 1);
    if (error) throw error;

    return {
      total: count ?? null,
      paires: (data ?? []).map((row) => ({
        id: row.scp_id,
        pieceA: row.scp_piece_a,
        pieceB: row.scp_piece_b,
        category: row.scp_category,
        severity: row.scp_severity,
        message: row.scp_message_fr,
      })),
    };
  }

  // ============================================================
  // CONTENT STATS
  // ============================================================

  /**
   * Contenus par famille : totaux et part publiée quand la table la porte.
   */
  async getContentStats(): Promise<CockpitContentStats> {
    const count = async (
      table: string,
      key: string,
      published = false,
    ): Promise<Measure> => {
      const query = this.supabase
        .from(table)
        .select(key, { count: 'exact', head: true });
      return deCompte(
        await (published ? query.eq('is_published', true) : query),
        table,
        'fiches',
      );
    };
    const [r4Total, r4Published, r5Total, r5Published, conseils, guides] =
      await Promise.all([
        count('__seo_reference', 'id'),
        count('__seo_reference', 'id', true),
        count('__seo_observable', 'id'),
        count('__seo_observable', 'id', true),
        count('__blog_advice', 'ba_id'),
        count('__blog_guide', 'bg_id'),
      ]);
    return { r4Total, r4Published, r5Total, r5Published, conseils, guides };
  }

  private async getContentCounts() {
    const { r4Total, r5Total, conseils } = await this.getContentStats();
    return {
      r4References: r4Total,
      r5Diagnostics: r5Total,
      blogArticles: conseils,
    };
  }

  /**
   * Complétude SEO des gammes actives (pg_display='1', niveaux 1 et 2) :
   * titre et description propres, lus par la RPC get_gamme_seo_completeness.
   */
  private async readContentCompletion(): Promise<
    | { totalPages: number; withTitle: number; withDescription: number }
    | { cause: string }
  > {
    const [total, seo] = await Promise.all([
      this.supabase
        .from('pieces_gamme')
        .select('pg_id', { count: 'exact', head: true })
        .eq('pg_display', '1')
        .in('pg_level', ['1', '2']),
      this.callRpc<{ with_title: number; with_desc: number }[]>(
        'get_gamme_seo_completeness',
        {},
        { source: 'admin' },
      ),
    ]);
    const row = seo.data?.[0];
    if (total.error || typeof total.count !== 'number') {
      return { cause: total.error?.message || 'nombre de gammes absent' };
    }
    if (seo.error || !row) {
      return { cause: seo.error?.message || 'réponse vide de la complétude' };
    }
    if (
      typeof row.with_title !== 'number' ||
      typeof row.with_desc !== 'number'
    ) {
      return { cause: 'champ manquant dans la complétude' };
    }
    return {
      totalPages: total.count,
      withTitle: row.with_title,
      withDescription: row.with_desc,
    };
  }

  private async getContentCompletion(): Promise<Measure> {
    const source = 'get_gamme_seo_completeness';
    const lu = await this.readContentCompletion();
    if ('cause' in lu) return absent('indisponible', source, '%', lu.cause);
    if (lu.totalPages === 0) {
      return absent('non_mesure', source, '%', 'aucune gamme active');
    }
    return mesure(
      Math.round(
        ((lu.withTitle + lu.withDescription) / (lu.totalPages * 2)) * 100,
      ),
      source,
      '%',
      { couverture: `${lu.totalPages} gammes actives` },
    );
  }

  // ============================================================
  // AUDIT
  // ============================================================

  /**
   * Récupère l'historique d'audit unifié
   */
  async getAuditHistory(
    limit: number = 50,
    type?: string,
  ): Promise<Record<string, unknown>[]> {
    let query = this.supabase
      .from('gamme_seo_audit')
      .select('*')
      .order('created_at', { ascending: false })
      .limit(limit);

    if (type) {
      query = query.eq('action_type', type);
    }

    const { data, error } = await query;
    if (error) throw error;

    return (data ?? []).map((entry) => ({
      id: entry.id,
      adminEmail: entry.admin_email,
      actionType: entry.action_type,
      entityType: entry.entity_type,
      entityIds: entry.entity_ids,
      impactSummary: entry.impact_summary,
      createdAt: entry.created_at,
      details: entry.old_values || entry.new_values,
    }));
  }

  /**
   * Récupère les stats d'audit
   */
  async getAuditStats(): Promise<AuditStats> {
    // Trois bornes calculées chacune depuis maintenant : la semaine à cheval sur
    // deux mois faisait compter le mois précédent.
    const now = new Date();
    const [y, m, d] = [now.getFullYear(), now.getMonth(), now.getDate()];
    const startOfDay = new Date(y, m, d).toISOString();
    const startOfWeek = new Date(y, m, d - now.getDay()).toISOString();
    const startOfMonth = new Date(y, m, 1).toISOString();

    // 🛡️ RPC Safety Gate
    const [todayRes, weekRes, monthRes, byAdminRes, byTypeRes] =
      await Promise.all([
        this.supabase
          .from('gamme_seo_audit')
          .select('id', { count: 'exact', head: true })
          .gte('created_at', startOfDay),
        this.supabase
          .from('gamme_seo_audit')
          .select('id', { count: 'exact', head: true })
          .gte('created_at', startOfWeek),
        this.supabase
          .from('gamme_seo_audit')
          .select('id', { count: 'exact', head: true })
          .gte('created_at', startOfMonth),
        this.callRpc<Record<string, unknown>[]>(
          'get_audit_stats_by_admin',
          {},
          { source: 'admin' },
        ),
        this.callRpc<Record<string, unknown>[]>(
          'get_audit_stats_by_type',
          {},
          { source: 'admin' },
        ),
      ]);

    for (const { error, count } of [todayRes, weekRes, monthRes]) {
      if (error) throw error;
      if (typeof count !== 'number') throw new Error('compte d’audit absent');
    }
    for (const { error } of [byAdminRes, byTypeRes]) {
      if (error) throw this.rpcFailure(error);
    }

    return {
      today: todayRes.count as number,
      thisWeek: weekRes.count as number,
      thisMonth: monthRes.count as number,
      byAdmin: (byAdminRes.data ?? []).map((r) => ({
        email: String(r.admin_email),
        count: Number(r.count),
      })),
      byType: (byTypeRes.data ?? []).map((r) => ({
        type: String(r.action_type),
        count: Number(r.count),
      })),
    };
  }

  // ============================================================
  // ACTIONS
  // ============================================================

  /**
   * Rafraîchit tous les risk flags. Un échec remonte au contrôleur, qui le rend
   * `success: false`.
   */
  async refreshAllRisks(): Promise<{ message: string; count: number }> {
    const { updated, error } = await this.riskFlagsEngine.refreshAllRiskFlags();
    if (error) throw new Error(error);
    return { message: `${updated} pages recalculées`, count: updated };
  }

  /**
   * Déclenche le monitoring SEO manuellement
   */
  async triggerMonitor(): Promise<{ message: string }> {
    await this.schedulerService.triggerManualCheck();
    return { message: 'Contrôle SEO mis en file' };
  }

  // ============================================================
  // HELPERS PRIVÉS
  // ============================================================

  private async getQueueMeasures(): Promise<
    Record<'queueWaiting' | 'queueFailed', Measure>
  > {
    const source = 'file seo-monitor';
    try {
      const stats = await this.schedulerService.getQueueStats();
      const read = (n: unknown) =>
        typeof n === 'number' && Number.isFinite(n)
          ? mesure(n, source, 'tâches')
          : absent('indisponible', source, 'tâches', 'compteur absent');
      return {
        queueWaiting: read(stats?.waiting),
        queueFailed: read(stats?.failed),
      };
    } catch (error) {
      const down = absent('indisponible', source, 'tâches', messageOf(error));
      return { queueWaiting: down, queueFailed: down };
    }
  }

  private async getRiskMeasures() {
    const [pages, pairs] = await Promise.all([
      this.supabase
        .from('__seo_page')
        .select('id', { count: 'exact', head: true }),
      this.supabase
        .from('__seo_confusion_pairs')
        .select('scp_id', { count: 'exact', head: true })
        .eq('scp_enabled', true),
    ]);
    const nonAlimente = (cause: string) =>
      absent('non_mesure', '__seo_entity_health', 'URL', cause);
    return {
      totalUrls: deCompte(pages, '__seo_page', 'URL'),
      confusionPairs: deCompte(pairs, '__seo_confusion_pairs', 'paires'),
      // Les paires de pièces ne sont pas des URL : aucun risque par URL n'est lu ici.
      urlsAtRisk: nonAlimente('aucun risque mesuré par URL'),
      riskOrphan: nonAlimente('liens entrants internes non comptés'),
      riskDuplicate: nonAlimente('doublons non mesurés par ce tableau'),
      riskWeakCluster: nonAlimente('taille des groupes non mesurée'),
      riskLowCrawl: nonAlimente('passages de Googlebot non suivis'),
    };
  }

  /** Encadrement : les points d'un volet non mesuré ne sont ni perdus ni acquis. */
  private calculateScore(m: CockpitDashboard['mesures']): CockpitScore {
    const { contenu, risques, crawl, files } = SCORE_WEIGHTS;
    const completion = m.contentCompletion.valeur;
    const failed = m.queueFailed.valeur;
    const lost: [string, number, number | null][] = [
      [
        'contenu',
        contenu,
        completion === null
          ? null
          : Math.round((1 - Math.min(100, completion) / 100) * contenu),
      ],
      ['risques par URL', risques, null],
      ['passages de Googlebot', crawl, null],
      [
        'files de contrôle',
        files,
        failed === null ? null : Math.min(files, failed * 2),
      ],
    ];
    const known = lost.reduce((sum, [, , loss]) => sum + (loss ?? 0), 0);
    const unknown = lost.filter(([, , loss]) => loss === null);
    const max = 100 - known;
    return {
      min: max - unknown.reduce((sum, [, weight]) => sum + weight, 0),
      max,
      non_mesures: unknown.map(([name]) => name),
    };
  }

  /** Une conclusion n'est rendue que si elle tient aux deux bornes du score. */
  private determineStatus({ min, max }: CockpitScore): CockpitStatus {
    const at = (score: number): CockpitStatus =>
      score >= 80 ? 'HEALTHY' : score >= 50 ? 'WARNING' : 'CRITICAL';
    return at(min) === at(max) ? at(max) : 'UNKNOWN';
  }
}
