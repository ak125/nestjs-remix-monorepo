import { Injectable, Logger } from '@nestjs/common';
import { SupabaseBaseService } from '@database/services/supabase-base.service';
import { RpcGateService } from '@security/rpc-gate/rpc-gate.service';
import { DatabaseException, ErrorCodes } from '@common/exceptions';
import { PageRole } from '../types/page-role.types';
import {
  WeeklyReport,
  MonthlyReport,
  ZombiePage,
  IndexationError,
  WeeklyAlert,
  MonthlyAction,
  PILOTAGE_QUERIES,
  // Auto-diagnostics
  AutoDiagnostic,
  AutoDiagnosticType,
  AUTO_DECISION_RULES,
  getRecommendedActionForDiagnostic,
} from '../types/seo-pilotage.types';
import { KpiHealth } from '../types/seo-kpis.types';

/**
 * Résultat de l'analyse automatique des diagnostics SEO
 */
export interface AutoDiagnosticsReport {
  generatedAt: Date;
  totalDiagnostics: number;
  bySeverity: {
    critical: number;
    warning: number;
    info: number;
  };
  byType: Record<AutoDiagnosticType, number>;
  diagnostics: AutoDiagnostic[];
  topActions: string[];
  /** Contrôles non faits, et pourquoi : une liste vide n'est pas un feu vert. */
  nonMesure: string[];
}

const SANS_SEARCH_CONSOLE =
  'impressions, clics, positions et évolutions : ce rapport ne lit pas la Search Console';
/** `null` : lecture en échec. Une liste vide reste une vraie liste vide. */
type Lecture<T> = Promise<T | null>;

/**
 * Service de Pilotage SEO
 *
 * Génère les rapports hebdomadaires et mensuels pour le monitoring SEO.
 * Source des données: tables __seo_*, GSC (via logs), index status.
 */
@Injectable()
export class SeoPilotageService extends SupabaseBaseService {
  protected override readonly logger = new Logger(SeoPilotageService.name);

  constructor(rpcGate: RpcGateService) {
    super();
    this.rpcGate = rpcGate;
  }

  /**
   * 🛡️ SÉCURITÉ: Valide que la requête SQL est READ-ONLY
   * Refuse: DELETE, UPDATE, INSERT, DROP, TRUNCATE, ALTER, GRANT, REVOKE
   * Refuse: Multiple statements (;)
   * Limite: 5000 caractères max
   */
  private validateReadOnlyQuery(sql: string): void {
    const MAX_QUERY_LENGTH = 5000;

    // 1. Vérifier longueur
    if (sql.length > MAX_QUERY_LENGTH) {
      throw new DatabaseException({
        code: ErrorCodes.SEO.SQL_INJECTION,
        message: `SQL query exceeds max length (${MAX_QUERY_LENGTH} chars)`,
      });
    }

    // 2. Vérifier statements multiples (après suppression des strings)
    const sqlWithoutStrings = sql.replace(/'[^']*'/g, '');
    if (sqlWithoutStrings.includes(';')) {
      throw new DatabaseException({
        code: ErrorCodes.SEO.SQL_INJECTION,
        message: 'Multiple SQL statements are not allowed',
      });
    }

    // 3. Vérifier que c'est SELECT ou EXPLAIN uniquement
    const trimmedSql = sql.trim().toUpperCase();
    const allowedPrefixes = ['SELECT', 'EXPLAIN', 'WITH'];
    const startsWithAllowed = allowedPrefixes.some((prefix) =>
      trimmedSql.startsWith(prefix),
    );

    if (!startsWithAllowed) {
      throw new DatabaseException({
        code: ErrorCodes.SEO.SQL_INJECTION,
        message: 'Only SELECT, EXPLAIN, and WITH queries are allowed',
      });
    }

    // 4. Vérifier absence de mots-clés dangereux
    const dangerousKeywords = [
      'DELETE',
      'UPDATE',
      'INSERT',
      'DROP',
      'TRUNCATE',
      'ALTER',
      'GRANT',
      'REVOKE',
      'CREATE',
    ];

    for (const keyword of dangerousKeywords) {
      // Regex: mot-clé comme token isolé (pas dans un identifiant)
      const regex = new RegExp(`\\b${keyword}\\b`, 'i');
      if (regex.test(sqlWithoutStrings)) {
        throw new DatabaseException({
          code: ErrorCodes.SEO.SQL_INJECTION,
          message: `Dangerous SQL keyword detected: ${keyword}`,
        });
      }
    }
  }

  // =====================================================
  // RAPPORT HEBDOMADAIRE
  // =====================================================

  /**
   * Génère le rapport hebdomadaire (30 min review)
   */
  async generateWeeklyReport(): Promise<WeeklyReport> {
    this.logger.log('📊 Génération rapport hebdomadaire...');

    const now = new Date();
    const weekStart = new Date(now);
    weekStart.setDate(now.getDate() - now.getDay()); // Dimanche
    const weekEnd = new Date(weekStart);
    weekEnd.setDate(weekStart.getDate() + 6);

    // 1. Récupérer santé par rôle
    const roleHealth = await this.getRoleHealthSummary();

    // 2. Récupérer erreurs d'indexation
    const indexationErrors = await this.getIndexationErrors();

    // 3. Générer alertes
    const alerts = this.generateWeeklyAlerts(roleHealth, indexationErrors);

    // 4. Construire le rapport
    const report: WeeklyReport = {
      period: {
        start: weekStart,
        end: weekEnd,
        weekNumber: this.getWeekNumber(now),
      },
      summary: {
        totalImpressions: null,
        totalClicks: null,
        avgCtr: null,
        avgPosition: null,
        impressionsDelta: null,
        clicksDelta: null,
        health: this.calculateOverallHealth(roleHealth),
      },
      byRole: this.buildRoleMetrics(roleHealth),
      topGainers: null,
      topLosers: null,
      indexationErrors,
      newErrors: null,
      resolvedErrors: null,
      alerts,
      nonMesure: [
        SANS_SEARCH_CONSOLE,
        'erreurs nouvelles et résolues : la date de détection n’est pas enregistrée',
        ...(roleHealth === null ? ['santé par rôle : lecture en échec'] : []),
        ...(roleHealth?.length === 0
          ? ['santé par rôle : aucune page notée']
          : []),
        ...(indexationErrors === null
          ? ['erreurs d’indexation : lecture en échec']
          : []),
      ],
      generatedAt: new Date(),
    };

    this.logger.log(`✅ Rapport hebdomadaire généré: ${alerts.length} alertes`);
    return report;
  }

  /**
   * Récupère la santé par rôle depuis la DB
   * 🛡️ Utilise callRpc() via RPC Safety Gate avec validation SQL
   */
  private async getRoleHealthSummary(): Lecture<
    Array<{
      page_role: PageRole;
      total: number;
      hot: number;
      stable: number;
      cold: number;
      with_risk: number;
      avg_score: number;
    }>
  > {
    const sql = PILOTAGE_QUERIES.roleHealthSummary;

    // 🛡️ Validation AVANT envoi - refuse requêtes non-SELECT
    this.validateReadOnlyQuery(sql);

    // 🛡️ Appel via RPC Safety Gate
    const { data, error } = await this.callRpc<any>(
      'exec_sql',
      { sql },
      {
        source: 'admin',
        role: 'service_role',
      },
    );

    if (error) {
      this.logger.error('Erreur récupération santé par rôle:', error);
      return null;
    }

    return data || [];
  }

  /**
   * Récupère les erreurs d'indexation
   */
  private async getIndexationErrors(): Lecture<IndexationError[]> {
    const { data, error } = await this.supabase
      .from('__seo_page')
      .select(
        `
        url,
        page_role,
        meta_robots
      `,
      )
      .eq('is_indexable_hint', true)
      .ilike('meta_robots', '%noindex%')
      .limit(100);

    if (error) {
      this.logger.error('Erreur récupération erreurs indexation:', error);
      return null;
    }

    return (data || []).map((page) => ({
      url: page.url,
      pageRole: page.page_role as PageRole | null,
      errorType: 'noindex' as const,
      firstDetected: null,
      lastChecked: new Date(),
      severity: 'warning' as const,
    }));
  }

  /**
   * Génère les alertes hebdomadaires
   */
  private generateWeeklyAlerts(
    roleHealth: Array<{
      page_role: PageRole;
      with_risk: number;
      avg_score: number;
    }> | null,
    indexationErrors: IndexationError[] | null,
  ): WeeklyAlert[] {
    const alerts: WeeklyAlert[] = [];

    // Alerte: Rôles avec beaucoup de risques
    for (const role of roleHealth ?? []) {
      if (role.with_risk > 10) {
        alerts.push({
          id: `risk-${role.page_role}`,
          type: 'indexation_issue',
          severity: role.with_risk > 50 ? 'critical' : 'warning',
          message: `${role.with_risk} pages ${role.page_role} avec risques détectés`,
          affectedUrls: [],
          recommendedAction:
            'Auditer les pages et corriger les problèmes de maillage/canoniques',
        });
      }
    }

    const errors = indexationErrors ?? [];
    if (errors.length > 5) {
      alerts.push({
        id: 'indexable-noindex',
        type: 'indexation_issue',
        severity: errors.length > 20 ? 'critical' : 'warning',
        message: `${errors.length === 100 ? 'Au moins 100' : errors.length} pages dites indexables portent noindex`,
        affectedUrls: errors.slice(0, 5).map((e) => e.url),
        recommendedAction:
          'Vérifier les causes et corriger (robots.txt, noindex, redirects)',
      });
    }

    return alerts;
  }

  // =====================================================
  // RAPPORT MENSUEL
  // =====================================================

  /**
   * Génère le rapport mensuel (2-3h review)
   */
  async generateMonthlyReport(): Promise<MonthlyReport> {
    this.logger.log('📊 Génération rapport mensuel...');

    const now = new Date();
    const monthStart = new Date(now.getFullYear(), now.getMonth(), 1);
    const monthEnd = new Date(now.getFullYear(), now.getMonth() + 1, 0);

    // 1. Détecter les pages zombies
    const zombiePages = await this.detectZombiePages();

    // 2. Récupérer couverture par rôle
    const roleCoverage = await this.getRoleCoverage();

    // 3. Générer actions recommandées
    const actions = this.generateMonthlyActions(zombiePages?.pages ?? []);

    const report: MonthlyReport = {
      period: {
        start: monthStart,
        end: monthEnd,
        month: now.getMonth() + 1,
        year: now.getFullYear(),
      },
      summary: {
        totalImpressions: null,
        totalClicks: null,
        avgCtr: null,
        avgPosition: null,
        impressionsDeltaPercent: null,
        clicksDeltaPercent: null,
        indexedPages: null,
        indexedPagesChange: null,
        health: null,
      },
      cannibalization: null,
      zombiePages: {
        total: zombiePages?.total ?? null,
        byRole:
          zombiePages && zombiePages.pages.length === zombiePages.total
            ? this.countZombiesByRole(zombiePages.pages)
            : null,
        topZombies: zombiePages?.pages.slice(0, 20) ?? null,
        estimatedCrawlBudgetWaste: null,
      },
      roleCoverage: this.buildRoleCoverageMap(roleCoverage),
      actions,
      historicalComparison: {
        vsLastMonth: null,
        vs3MonthsAgo: null,
        vsLastYear: null,
      },
      nonMesure: [
        SANS_SEARCH_CONSOLE,
        'pages indexées et santé du mois : aucun relevé d’indexation lu',
        'cannibalisation : détection non implémentée',
        'budget de crawl : aucun journal de robots lu',
        ...(zombiePages === null ? ['pages froides : lecture en échec'] : []),
        ...(zombiePages && zombiePages.pages.length < zombiePages.total
          ? [
              `pages froides par rôle : ${zombiePages.pages.length} lues sur ${zombiePages.total}`,
            ]
          : []),
        ...(roleCoverage === null
          ? ['couverture par rôle : lecture en échec']
          : []),
      ],
      generatedAt: new Date(),
    };

    this.logger.log(
      `Rapport mensuel généré, ${report.nonMesure.length} points non mesurés`,
    );
    return report;
  }

  /**
   * Détecte les pages zombies
   */
  private async detectZombiePages(): Lecture<{
    pages: ZombiePage[];
    total: number;
  }> {
    const { data, error, count } = await this.supabase
      .from('__seo_page')
      .select('url, page_role, temperature', { count: 'exact' })
      .in('temperature', ['cold', 'exclude'])
      .limit(200);

    if (error || count === null) {
      this.logger.error('Erreur détection zombies:', error);
      return null;
    }

    const pages = (data || []).map(
      (page): ZombiePage => ({
        url: page.url,
        pageRole: page.page_role as PageRole | null,
        impressions90d: null,
        clicks90d: null,
        avgPosition90d: null,
        reasons: [],
        zombieScore: page.temperature === 'exclude' ? 90 : 60,
        // Une température seule ne justifie jamais un noindex : elle vient d'un
        // score, pas d'une mesure de trafic (aucune n'est lue ici).
        recommendation: 'improve',
      }),
    );
    return { pages, total: count };
  }

  /**
   * Nombre de pages par rôle, compté par la base : une lecture simple s'arrête à 1 000 lignes.
   */
  private async getRoleCoverage(): Lecture<Map<PageRole, number>> {
    const counts = await Promise.all(
      Object.values(PageRole).map(async (role) => {
        const { count, error } = await this.supabase
          .from('__seo_page')
          .select('url', { count: 'exact', head: true })
          .eq('page_role', role);
        if (error) this.logger.error('Erreur récupération couverture:', error);
        return [role, error ? null : count] as const;
      }),
    );
    if (counts.some(([, count]) => count === null)) return null;
    return new Map(counts as Array<[PageRole, number]>);
  }

  /**
   * Génère les actions mensuelles recommandées
   */
  private generateMonthlyActions(zombies: ZombiePage[]): MonthlyAction[] {
    const actions: MonthlyAction[] = [];

    // Actions pour zombies critiques
    // Un noindex n'est proposé que pour une page qui porte déjà cette
    // recommandation, jamais sur le seul score.
    const criticalZombies = zombies.filter(
      (z) => z.zombieScore >= 80 && z.recommendation === 'noindex',
    );
    if (criticalZombies.length > 0) {
      actions.push({
        id: 'zombies-critical',
        type: 'noindex',
        priority: 'high',
        effort: 'low',
        impact: 'medium',
        targetUrls: criticalZombies.slice(0, 10).map((z) => z.url),
        description: `Passer ${criticalZombies.length} pages zombies en noindex pour économiser le crawl budget`,
        status: 'pending',
      });
    }

    // Actions pour zombies à améliorer
    const improvableZombies = zombies.filter(
      (z) =>
        z.zombieScore >= 50 &&
        z.zombieScore < 80 &&
        z.recommendation === 'improve',
    );
    if (improvableZombies.length > 0) {
      actions.push({
        id: 'zombies-improve',
        type: 'improve_content',
        priority: 'medium',
        effort: 'high',
        impact: 'high',
        targetUrls: improvableZombies.slice(0, 5).map((z) => z.url),
        description: `Examiner ${improvableZombies.length} pages classées froides ; trafic non mesuré ici`,
        status: 'pending',
      });
    }

    return actions;
  }

  // =====================================================
  // HELPERS
  // =====================================================

  private getWeekNumber(date: Date): number {
    const firstDayOfYear = new Date(date.getFullYear(), 0, 1);
    const pastDaysOfYear =
      (date.getTime() - firstDayOfYear.getTime()) / 86400000;
    return Math.ceil((pastDaysOfYear + firstDayOfYear.getDay() + 1) / 7);
  }

  private calculateOverallHealth(
    roleHealth: Array<{
      avg_score: number | null;
      with_risk: number;
    }> | null,
  ): KpiHealth | null {
    // Un score ou un compte de risques absent n'est pas un score moyen de 50.
    if (
      !roleHealth?.length ||
      roleHealth.some(
        (r) => !Number.isFinite(r.avg_score) || !Number.isFinite(r.with_risk),
      )
    )
      return null;

    const avgScore =
      roleHealth.reduce((sum, r) => sum + (r.avg_score ?? 0), 0) /
      roleHealth.length;
    const totalRisks = roleHealth.reduce((sum, r) => sum + r.with_risk, 0);

    if (avgScore < 30 || totalRisks > 100) return 'critical';
    if (avgScore < 50 || totalRisks > 50) return 'warning';
    return 'healthy';
  }

  private buildRoleMetrics(
    roleHealth: Array<{
      page_role: PageRole;
      total: number;
      hot: number;
      stable: number;
    }> | null,
  ): WeeklyReport['byRole'] {
    const result = {} as WeeklyReport['byRole'];

    for (const role of Object.values(PageRole)) {
      const data = roleHealth?.find((r) => r.page_role === role);
      result[role] = {
        pageCount: roleHealth ? (data?.total ?? 0) : null,
        impressions: null,
        clicks: null,
        avgCtr: null,
        avgPosition: null,
        trend: null,
      };
    }

    return result;
  }

  private countZombiesByRole(zombies: ZombiePage[]): Record<PageRole, number> {
    const result = {} as Record<PageRole, number>;
    for (const role of Object.values(PageRole)) {
      result[role] = zombies.filter((z) => z.pageRole === role).length;
    }
    return result;
  }

  private buildRoleCoverageMap(
    coverage: Map<PageRole, number> | null,
  ): MonthlyReport['roleCoverage'] {
    const result = {} as MonthlyReport['roleCoverage'];

    for (const role of Object.values(PageRole)) {
      result[role] = {
        totalPages: coverage?.get(role) ?? null,
        indexedPages: null,
        indexedPercent: null,
        avgImpressions: null,
        avgClicks: null,
        avgPosition: null,
        zombieCount: null,
        cannibalizationCount: null,
      };
    }

    return result;
  }

  // =====================================================
  // DIAGNOSTICS AUTOMATIQUES (RÈGLES ULTRA ROBUSTES)
  // =====================================================

  /**
   * Génère le rapport de diagnostics automatiques
   * Ne signale que ce qui est mesuré ; le reste est nommé dans `nonMesure`.
   */
  async generateAutoDiagnosticsReport(): Promise<AutoDiagnosticsReport> {
    this.logger.log('🔍 Génération rapport diagnostics automatiques...');

    // Seul contrôle possible sans la Search Console : l'adresse des pages R1.
    const contamination = await this.detectRouterContamination();
    const diagnostics = contamination ?? [];
    const nonMesure = [
      'pages R3 sans impressions, R4 moins bien placées que R3 : ce service ne lit pas la Search Console',
      ...(contamination === null ? ['adresses R1 : lecture en échec'] : []),
    ];

    // Compter par sévérité
    const bySeverity = {
      critical: diagnostics.filter((d) => d.severity === 'critical').length,
      warning: diagnostics.filter((d) => d.severity === 'warning').length,
      info: diagnostics.filter((d) => d.severity === 'info').length,
    };

    // Compter par type
    const byType = {} as Record<AutoDiagnosticType, number>;
    for (const d of diagnostics) {
      byType[d.type] = (byType[d.type] || 0) + 1;
    }

    // Top actions recommandées (unique)
    const topActions = Array.from(
      new Set(diagnostics.map((d) => getRecommendedActionForDiagnostic(d))),
    );

    const report: AutoDiagnosticsReport = {
      generatedAt: new Date(),
      totalDiagnostics: diagnostics.length,
      bySeverity,
      byType,
      diagnostics: diagnostics.sort((a, b) => {
        // Trier par sévérité (critical > warning > info)
        const severityOrder = { critical: 0, warning: 1, info: 2 };
        return severityOrder[a.severity] - severityOrder[b.severity];
      }),
      topActions,
      nonMesure,
    };

    this.logger.log(
      `✅ Rapport diagnostics: ${diagnostics.length} problèmes (${bySeverity.critical} critiques)`,
    );
    return report;
  }

  /**
   * Détecte les routeurs R1 contaminés par des requêtes symptômes
   * Règle: Si > 10% des requêtes sont des "symptômes", le routeur est contaminé
   */
  private async detectRouterContamination(): Lecture<AutoDiagnostic[]> {
    const diagnostics: AutoDiagnostic[] = [];

    // Récupérer les pages R1 depuis la DB
    const { data: r1Pages, error } = await this.supabase
      .from('__seo_page')
      .select('url, page_role')
      .eq('page_role', 'R1')
      .limit(100);

    if (error || !r1Pages) {
      this.logger.warn(
        'Impossible de récupérer les pages R1 pour contamination check',
      );
      return null;
    }

    // Pour chaque R1, simuler la détection de requêtes symptômes
    // NOTE: En production, ceci serait alimenté par les données GSC réelles
    for (const page of r1Pages) {
      // Simulation: vérifier si l'URL contient des mots symptômes
      const urlLower = page.url.toLowerCase();
      const hasSymptomInUrl =
        AUTO_DECISION_RULES.routerContamination.symptomKeywords.some((kw) =>
          urlLower.includes(kw),
        );

      if (hasSymptomInUrl) {
        diagnostics.push({
          type: 'router_contamination',
          severity: 'critical',
          url: page.url,
          pageRole: page.page_role as PageRole,
          diagnosis:
            'URL R1 contient des mots symptômes - risque de contamination',
          recommendedActions: AUTO_DECISION_RULES.routerContamination.actions,
          metrics: { urlContainsSymptom: 'true' },
        });
      }
    }

    return diagnostics;
  }
}
