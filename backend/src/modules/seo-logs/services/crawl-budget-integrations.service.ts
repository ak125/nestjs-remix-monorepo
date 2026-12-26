import { Injectable, Logger } from '@nestjs/common';
import { SITE_ORIGIN } from '../../../config/app.config';
import {
  CrawlBudgetSupabaseService,
  type CrawlBudgetExperiment,
} from './crawl-budget-supabase.service';
// eslint-disable-next-line @typescript-eslint/no-unused-vars
import { CreateCrawlBudgetExperimentDto } from '../dto/crawl-budget-experiment.dto';
import { DatabaseException, ErrorCodes } from '@common/exceptions';

/** Motif rendu tant que la collecte GSC/GA4 de ce module n'est pas branchée. */
export const CRAWL_BUDGET_NOT_MEASURED =
  'Collecte GSC/GA4 du crawl budget non branchée : non mesuré';

/** Motif rendu tant que la liste des URL du sitemap d'expérience n'est pas branchée. */
export const CRAWL_BUDGET_SITEMAP_SOURCE_NOT_WIRED =
  "Source des URL du sitemap d'expérience non branchée : aucun sitemap filtré";

/** URL candidate au sitemap filtré d'une expérience. */
type ExperimentSitemapUrl = {
  url: string;
  familyCode: string;
  priority: number;
};

/**
 * Sitemap filtré d'une expérience. Sans URL de départ réelle : état `WAIT`,
 * liste vide et pas de XML, jamais un sitemap bâti sur des URL d'exemple.
 */
type ExperimentSitemap =
  | { state: 'WAIT'; reason: string; urls: []; xml: null }
  | {
      state: 'BUILT';
      reason: null;
      urls: Array<{ url: string; priority: number }>;
      xml: string;
    };

/** Baseline mesurée : les deux sources le déclarent, sinon ce n'est pas une mesure. */
function isMeasuredBaseline(
  baseline: CrawlBudgetExperiment['baseline'],
): boolean {
  return (
    baseline?.measured?.crawl === true && baseline?.measured?.traffic === true
  );
}

/**
 * Expérience telle que l'API la rend. Une baseline sans provenance mesurée
 * (dont celles écrites avec les valeurs d'exemple d'avant le marqueur
 * `measured`) sort vide, avec un état explicite ; la ligne en base n'est pas
 * modifiée.
 */
export function exposeExperiment(experiment: CrawlBudgetExperiment) {
  const measured = isMeasuredBaseline(experiment.baseline);
  return {
    ...experiment,
    baseline: measured ? experiment.baseline : null,
    baseline_state: measured ? ('MEASURED' as const) : ('WAIT' as const),
    baseline_reason: measured ? null : CRAWL_BUDGET_NOT_MEASURED,
  };
}

/**
 * 🔌 Intégration Google Search Console API
 */
@Injectable()
export class GoogleSearchConsoleService {
  private readonly logger = new Logger(GoogleSearchConsoleService.name);

  /**
   * 📊 Récupérer les stats de crawl via GSC API
   *
   * Utilise l'API URL Inspection pour obtenir:
   * - Nombre de pages crawlées
   * - Fréquence de crawl
   * - Indexation status
   *
   * Non branchée : rend `null` (non mesuré), jamais de valeurs d'exemple.
   */
  async getCrawlStats(
    // eslint-disable-next-line @typescript-eslint/no-unused-vars
    siteUrl: string,
    // eslint-disable-next-line @typescript-eslint/no-unused-vars
    startDate: string,
    // eslint-disable-next-line @typescript-eslint/no-unused-vars
    endDate: string,
  ): Promise<{
    totalCrawledUrls: number;
    crawlRequestsCount: number;
    avgCrawlRate: number;
    indexedUrls: number;
    indexationRate: number;
  } | null> {
    // TODO: Implémenter avec googleapis
    // Requires: OAuth2 credentials + Search Console API enabled

    this.logger.warn('🚧 GSC API not yet implemented: no crawl stats (null)');

    return null;
  }

  /**
   * 📄 Soumettre un sitemap via GSC API
   */
  // eslint-disable-next-line @typescript-eslint/no-unused-vars
  async submitSitemap(siteUrl: string, sitemapUrl: string): Promise<void> {
    // TODO: Implémenter
    // POST https://www.googleapis.com/webmasters/v3/sites/{siteUrl}/sitemaps/{sitemapUrl}

    this.logger.log(`📤 Sitemap soumis: ${sitemapUrl} (mock)`);
  }
}

/**
 * 📈 Intégration Google Analytics 4 API
 */
@Injectable()
export class GoogleAnalyticsService {
  private readonly logger = new Logger(GoogleAnalyticsService.name);

  /**
   * 🔍 Récupérer le trafic organique via GA4 API
   *
   * Non branchée : rend `null` (non mesuré), jamais de valeurs d'exemple.
   */
  async getOrganicTraffic(
    // eslint-disable-next-line @typescript-eslint/no-unused-vars
    propertyId: string,
    // eslint-disable-next-line @typescript-eslint/no-unused-vars
    startDate: string,
    // eslint-disable-next-line @typescript-eslint/no-unused-vars
    endDate: string,
  ): Promise<{
    organicSessions: number;
    organicConversions: number;
    organicRevenue?: number;
  } | null> {
    // TODO: Implémenter avec @google-analytics/data
    // Requires: Service Account credentials + GA4 API enabled

    this.logger.warn('🚧 GA4 API not yet implemented: no traffic (null)');

    return null;
  }
}

/**
 * 🗺️ Service de génération de sitemaps filtrés
 */
@Injectable()
export class SitemapGeneratorService {
  private readonly logger = new Logger(SitemapGeneratorService.name);

  constructor(private readonly supabase: CrawlBudgetSupabaseService) {}

  /**
   * 🏗️ Générer un sitemap filtré basé sur l'expérience
   *
   * Sans lien avec le sitemap servi (`sitemap-v10-pieces.service.ts` lit
   * `min_items_threshold` en base, sans passer par ici).
   */
  async generateFilteredSitemap(
    experimentId: string,
  ): Promise<ExperimentSitemap> {
    const experiment = await this.supabase.getExperiment(experimentId);

    if (!experiment) {
      throw new DatabaseException({
        code: ErrorCodes.SEO.AUDIT_FAILED,
        message: `Experiment ${experimentId} not found`,
      });
    }

    const allUrls = await this.getAllProductUrls();
    if (allUrls.length === 0) {
      this.logger.warn(
        `🚧 Sitemap filtré de l'expérience ${experimentId} : ${CRAWL_BUDGET_SITEMAP_SOURCE_NOT_WIRED}`,
      );
      return {
        state: 'WAIT',
        reason: CRAWL_BUDGET_SITEMAP_SOURCE_NOT_WIRED,
        urls: [],
        xml: null,
      };
    }
    const filteredUrls = this.applyFilter(
      allUrls,
      experiment.action,
      experiment.target_families,
      experiment.reduction_percent,
    );

    this.logger.log(
      `🗺️ Sitemap filtré généré: ${filteredUrls.length} URLs (${experiment.action})`,
    );

    return {
      state: 'BUILT',
      reason: null,
      urls: filteredUrls,
      xml: this.buildSitemapXml(filteredUrls),
    };
  }

  /**
   * 📦 URL produits de départ du sitemap filtré.
   *
   * Non branchée : liste vide, jamais d'URL d'exemple. Le branchement lira
   * les URL réelles du catalogue (TODO), sans en construire ni en deviner.
   */
  private async getAllProductUrls(): Promise<ExperimentSitemapUrl[]> {
    return [];
  }

  /**
   * 🎯 Appliquer le filtre selon l'action
   */
  private applyFilter(
    urls: ExperimentSitemapUrl[],
    action: string,
    targetFamilies: string[],
    reductionPercent?: number,
  ): Array<{ url: string; priority: number }> {
    if (action === 'exclude') {
      // Exclure les familles ciblées
      return urls
        .filter((item) => !targetFamilies.includes(item.familyCode))
        .map((item) => ({ url: item.url, priority: item.priority }));
    }

    if (action === 'include') {
      // N'inclure que les familles ciblées
      return urls
        .filter((item) => targetFamilies.includes(item.familyCode))
        .map((item) => ({ url: item.url, priority: item.priority }));
    }

    if (action === 'reduce' && reductionPercent) {
      // Réduire le % d'URLs des familles ciblées (garder les plus prioritaires)
      const targetUrls = urls.filter((item) =>
        targetFamilies.includes(item.familyCode),
      );
      const otherUrls = urls.filter(
        (item) => !targetFamilies.includes(item.familyCode),
      );

      const keepCount = Math.floor(
        (targetUrls.length * reductionPercent) / 100,
      );
      const reducedTargetUrls = targetUrls
        .sort((a, b) => b.priority - a.priority)
        .slice(0, keepCount);

      return [...otherUrls, ...reducedTargetUrls].map((item) => ({
        url: item.url,
        priority: item.priority,
      }));
    }

    return urls.map((item) => ({ url: item.url, priority: item.priority }));
  }

  /**
   * 🏗️ Construire le XML sitemap
   */
  private buildSitemapXml(
    urls: Array<{ url: string; priority: number }>,
  ): string {
    const urlsXml = urls
      .map(
        (item) => `
  <url>
    <loc>${item.url}</loc>
    <lastmod>${new Date().toISOString().split('T')[0]}</lastmod>
    <changefreq>weekly</changefreq>
    <priority>${item.priority.toFixed(1)}</priority>
  </url>`,
      )
      .join('');

    return `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
${urlsXml}
</urlset>`;
  }
}

/**
 * 📊 Service principal orchestrant toutes les intégrations
 */
@Injectable()
export class CrawlBudgetOrchestratorService {
  constructor(
    private readonly supabase: CrawlBudgetSupabaseService,
    private readonly gsc: GoogleSearchConsoleService,
    private readonly ga: GoogleAnalyticsService,
    private readonly sitemapGen: SitemapGeneratorService,
  ) {}

  /**
   * 🆕 Créer expérience avec baseline
   */
  async createExperiment(dto: CreateCrawlBudgetExperimentDto) {
    const baseline = await this.collectBaseline(dto.targetFamilies);

    return this.supabase.createExperiment({
      name: dto.name,
      description: dto.description,
      action: dto.action,
      target_families: dto.targetFamilies,
      reduction_percent: dto.reductionPercent,
      duration_days: dto.durationDays || 30,
      baseline,
    });
  }

  /**
   * 📊 Collecter baseline (30j avant)
   */
  private async collectBaseline(families: string[]) {
    const endDate = new Date().toISOString().split('T')[0];
    const startDate = new Date(Date.now() - 30 * 24 * 60 * 60 * 1000)
      .toISOString()
      .split('T')[0];

    const gscStats = await this.gsc.getCrawlStats(
      process.env.GSC_SITE_URL || SITE_ORIGIN,
      startDate,
      endDate,
    );

    const gaStats = await this.ga.getOrganicTraffic(
      process.env.GA4_PROPERTY_ID || '0',
      startDate,
      endDate,
    );

    return {
      period: '30d',
      families,
      crawl: gscStats,
      traffic: gaStats,
      // Provenance : sans `measured` à true, la baseline n'alimente aucune
      // recommandation (y compris les baselines écrites avant ce marqueur).
      measured: { crawl: gscStats !== null, traffic: gaStats !== null },
      collectedAt: new Date().toISOString(),
    };
  }

  /**
   * 📈 Collecter métriques quotidiennes
   *
   * Mesure manquante : état `WAIT`, valeur `null`, aucune ligne écrite (un 0
   * ou une valeur d'exemple en base serait lu comme un vrai résultat).
   */
  async collectDailyMetrics(experimentId: string) {
    const today = new Date().toISOString().split('T')[0];

    const gscStats = await this.gsc.getCrawlStats(
      process.env.GSC_SITE_URL || SITE_ORIGIN,
      today,
      today,
    );

    const gaStats = await this.ga.getOrganicTraffic(
      process.env.GA4_PROPERTY_ID || '0',
      today,
      today,
    );

    if (gscStats === null || gaStats === null) {
      return {
        state: 'WAIT' as const,
        reason: `${CRAWL_BUDGET_NOT_MEASURED}, aucune métrique écrite`,
        metric: null,
      };
    }

    const metric = await this.supabase.addMetric({
      experiment_id: experimentId,
      date: today,
      total_crawled_urls: gscStats.totalCrawledUrls,
      crawl_requests_count: gscStats.crawlRequestsCount,
      avg_crawl_rate: gscStats.avgCrawlRate,
      indexed_urls: gscStats.indexedUrls,
      indexation_rate: gscStats.indexationRate,
      organic_sessions: gaStats.organicSessions,
      organic_conversions: gaStats.organicConversions,
    });
    return { state: 'MEASURED' as const, reason: null, metric };
  }

  /**
   * 🎯 Générer recommandations
   */
  async getRecommendations(experimentId: string) {
    const experiment = await this.supabase.getExperiment(experimentId);

    if (!experiment) {
      throw new DatabaseException({
        code: ErrorCodes.SEO.AUDIT_FAILED,
        message: 'Experiment not found',
      });
    }

    const metrics = await this.supabase.getMetrics(experimentId);

    if (metrics.length === 0) {
      return [
        {
          action: 'WAIT',
          reason: 'Pas encore de données collectées',
          confidence: 1.0,
        },
      ];
    }

    // Baseline sans provenance mesurée (dont celles écrites avec les valeurs
    // d'exemple d'avant ce marqueur) : aucun delta, aucune recommandation.
    if (!isMeasuredBaseline(experiment.baseline)) {
      return [
        {
          action: 'WAIT',
          reason: `${CRAWL_BUDGET_NOT_MEASURED} (baseline), aucune recommandation calculée`,
          confidence: 1.0,
        },
      ];
    }

    // Calculer les deltas
    const baseline = experiment.baseline?.crawl || {};
    const avgIndexation =
      metrics.reduce((sum, m) => sum + m.indexation_rate, 0) / metrics.length;
    const avgSessions =
      metrics.reduce((sum, m) => sum + (m.organic_sessions || 0), 0) /
      metrics.length;

    const indexationDelta =
      ((avgIndexation - (baseline.indexationRate || 0)) /
        (baseline.indexationRate || 1)) *
      100;
    const sessionsDelta =
      ((avgSessions - (experiment.baseline?.traffic?.organicSessions || 0)) /
        (experiment.baseline?.traffic?.organicSessions || 1)) *
      100;

    const recommendations: Array<{
      action: string;
      reason: string;
      confidence: number;
    }> = [];

    if (indexationDelta > 5) {
      recommendations.push({
        action: 'KEEP_EXCLUSION',
        reason: `L'indexation s'est améliorée de +${indexationDelta.toFixed(1)}%`,
        confidence: 0.9,
      });
    }

    if (sessionsDelta < -10) {
      recommendations.push({
        action: 'REVERT',
        reason: `Le trafic organique a chuté de ${sessionsDelta.toFixed(1)}%`,
        confidence: 0.85,
      });
    }

    if (Math.abs(indexationDelta) < 2 && Math.abs(sessionsDelta) < 5) {
      recommendations.push({
        action: 'NEUTRAL',
        reason: "Pas d'impact significatif détecté",
        confidence: 0.7,
      });
    }

    return recommendations;
  }
}
