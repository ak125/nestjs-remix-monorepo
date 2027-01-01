/**
 * R3GuideService — Page engine orchestrator for R3 conseil guide pages.
 * Single method composes 5 existing services into one typed R3GuidePayload.
 * Replaces 5 separate HTTP calls from the Remix route.
 *
 * Cache layer:
 *   - Redis cache via CacheService (TTL en secondes)
 *   - Single-flight via inflight Map (anti-stampede)
 *   - Invalidation event-driven via @OnEvent('article.published'|'article.updated')
 *   - Instrumentation hit/miss/coalesced/duration via Logger structuré
 */

import { Injectable, Logger } from '@nestjs/common';
import { OnEvent } from '@nestjs/event-emitter';
import { aiMentionByFile } from '@common/utils/image-credit.util';
import { CacheService } from '../../../cache/cache.service';
import { BlogArticleDataService } from './blog-article-data.service';
import { BlogSeoService } from './blog-seo.service';
import { BlogArticleRelationService } from './blog-article-relation.service';
import type { BlogArticle, BlogSection } from '../interfaces/blog.interfaces';
import type {
  R3GuidePayload,
  R3GuidePage,
  R3GuideSection,
  R3GuideSectionImage,
} from '../interfaces/r3-guide.interfaces';
import { R3ProjectionDecisionService } from './r3-projection-decision.service';
import {
  presentR3Projection,
  type PresentedR3Sections,
} from '../utils/projection-r3-section-presenter';
import {
  slugifyTitle,
  normalizeStepHtml,
  normalizeDangerHtml,
  CANONICAL_ORDER,
  calcReadingTime,
} from '../utils/html-normalize.utils';
import { PRIX_PAS_CHER } from '../../seo/seo-v4.types';
import { InternalLinkingService } from '../../seo/internal-linking.service';
import {
  applyGuideLinkRuleToHtml,
  R6_GUIDE_LINK_CACHE_SEGMENTS,
  R6GuideLinkPolicyService,
  resolveGuideLink,
} from '../../seo/services/r6-guide-link-policy.service';
import {
  applyReferenceLinkRuleToHtml,
  R4_CONSOLIDATION_CACHE_SUFFIXES,
  R4ConsolidationPolicyService,
} from '../../seo';

/** Cache key prefix versionnée — bump v1→v2 invalide tous les payloads.
 *  v2 (2026-05-24) : compatible vehicles capped à 24 (LCP /blog-pieces-auto/conseils/* — voir PR LCP-R3-PR1).
 *  v3 (2026-09-11) : sections META hors contrat « liens » retirées du payload
 *  (sinon les payloads v2 cachés continueraient de servir le JSON 24 h).
 *  v4 (2026-12-23) : `sources` ne contient plus que des sources réelles.
 *  v5 (2026-12-31) : le texte servi est celui de la base, sans mots effacés (les
 *  payloads v4 garderaient 24 h des consignes tronquées).
 *  La clé porte ensuite le segment du drapeau R6 (`r6c0`/`r6c1`, ADR-103 D5) :
 *  les liens vers les guides dépendent du drapeau. Drapeau R4 allumé (mandat ER),
 *  le segment est suffixé (`r6c0.r4c1`) : les liens vers les pages R4 en dépendent. */
const R3_CACHE_PREFIX = 'r3-guide:v5:';

/** Motif de rejet d'une section META hors contrat « liens ». */
type MetaSectionRejection = 'empty' | 'json' | 'meta_tag' | 'no_link';

/**
 * Contrat d'une section META servie : le bloc « Pour aller plus loin »
 * (`MetaLinksSection`) rend des liens HTML. Mesuré 2026-09-11 sur
 * `__seo_gamme_conseil` (219 sections META) : 132 objets JSON de métadonnées
 * (meta_title, gate_report…), 49 balises `<meta>`, 32 meta descriptions en
 * texte brut, 6 listes de liens. Seules les listes de liens sont conformes ;
 * les autres étaient rendues telles quelles dans le corps public.
 * Évalué sur le HTML déjà traité (les jetons `#LinkGamme_n#` y sont des liens).
 */
function metaSectionRejection(html: string): MetaSectionRejection | null {
  const text = html.trim();
  if (!text) return 'empty';
  if (text.startsWith('{') || text.startsWith('[')) return 'json';
  if (/<meta[\s/>]/i.test(text)) return 'meta_tag';
  if (!/<a\s[^>]*href\s*=/i.test(text)) return 'no_link';
  return null;
}

/** Données d'une page conseil, communes aux deux sources de corps (legacy, projection). */
interface R3GuideContext {
  pg_alias: string;
  article: BlogArticle;
  pgId: number;
  conseil: Awaited<ReturnType<BlogSeoService['getGammeConseil']>>;
  seoSwitches: Awaited<ReturnType<BlogSeoService['getSeoItemSwitches']>>;
  relatedArticles: Awaited<
    ReturnType<BlogArticleDataService['getRelatedArticles']>
  >;
  vehicles: Awaited<
    ReturnType<BlogArticleRelationService['getCompatibleVehicles']>
  >;
  adjacent: Awaited<ReturnType<BlogArticleDataService['getAdjacentArticles']>>;
  seoBrief: Awaited<ReturnType<BlogSeoService['getSeoBrief']>>;
  guideLinkSnapshot: Awaited<
    ReturnType<R6GuideLinkPolicyService['getSnapshot']>
  >;
  r4Snapshot: Awaited<ReturnType<R4ConsolidationPolicyService['getSnapshot']>>;
}

/** Corps servi d'une page conseil : sections + mode de rendu. */
interface R3GuideBody {
  s1Sections: R3GuideSection[];
  bodySections: R3GuideSection[];
  metaSections: R3GuideSection[];
  sourceType: 'conseil' | 'article';
}

/** TTL fresh window (seconds) — CacheService utilise ioredis SETEX en secondes.
 *  24 h (audit LCP 2026-07-14 §2B) : /blog-pieces-auto/conseils/* = 43 URLs à
 *  très faible trafic (~1 hit/URL/2 j) — à 30 min quasi chaque visite humaine
 *  tombait en cache-miss (+~450 ms compute, 9-fanout Supabase) → TTFB p75 ~2,1 s.
 *  Contenu éditorial (change rarement).
 *  ⚠️ L'invalidation @OnEvent('article.published'|'article.updated') existe mais
 *  AUCUN émetteur n'est câblé (dormant). Une écriture en base est rendue visible
 *  avant le TTL par `POST /api/r3-guide/:pg_alias/cache/invalidate` (admin) ;
 *  sans cet appel, 24 h reste le plafond de staleness sur une édition de guide. */
const R3_CACHE_TTL_SECONDS = 24 * 60 * 60;

@Injectable()
export class R3GuideService {
  private readonly logger = new Logger(R3GuideService.name);

  /**
   * Single-flight in-memory dedup. N requêtes concurrentes en cache miss
   * sur la même clé partagent un seul compute (1 round-trip Supabase × 9
   * sources, pas 20). Multi-instance : dedup local par replica ; le store
   * Redis partagé visibilise le résultat aux autres replicas après écriture.
   */
  private readonly inflight = new Map<string, Promise<R3GuidePayload | null>>();

  /** Tunable for tests — production code uses default. */
  private cacheTtlSeconds: number = R3_CACHE_TTL_SECONDS;

  constructor(
    private readonly cacheService: CacheService,
    private readonly dataService: BlogArticleDataService,
    private readonly seoService: BlogSeoService,
    private readonly relationService: BlogArticleRelationService,
    private readonly internalLinkingService: InternalLinkingService,
    private readonly projectionDecision: R3ProjectionDecisionService,
    private readonly guideLinkPolicy: R6GuideLinkPolicyService,
    private readonly r4Consolidation: R4ConsolidationPolicyService,
  ) {}

  /**
   * Tests-only override — production code MUST NOT call this.
   *
   * `CacheService.set` calls `redisClient.setex(key, ttl, ...)` which expects
   * an INTEGER number of seconds. Sub-second TTLs (e.g. `0.1`) only work when
   * the underlying CacheService is stubbed — calling this with a non-integer
   * against the real Redis would raise `ERR value is not an integer`.
   *
   * @internal Reserved for unit tests to avoid 30-minute sleeps.
   */
  setCacheTtlForTest(ttlSeconds: number): void {
    this.cacheTtlSeconds = ttlSeconds;
  }

  /**
   * Public entry — Redis cache + single-flight + invalidation events.
   *   1. Cache hit → return immediately (no Supabase round-trip)
   *   2. Cache miss + inflight → coalesce on the running Promise
   *   3. Cache miss + no inflight → compute, store, dedup concurrent callers
   *
   * Negative results (article not found / `null`) are NOT cached —
   * recomputed each call, by design. Trade-off: 404 storms re-execute the
   * 9-fanout, but cached null risks delaying legitimate publishes.
   */
  async getR3GuidePayload(pg_alias: string): Promise<R3GuidePayload | null> {
    // Canary ciblée → bypass TOTAL du cache (lecture ET écriture). Sans cela, la clé partagée
    // `r3-guide:v5:<segment>:<alias>` pourrait contenir alternativement un payload ciblé et un payload
    // hors-canary selon qui l'a peuplée en premier — empoisonnement croisé. Décision synchrone,
    // 0 RPC : hors canary, le chemin ci-dessous reste strictement inchangé.
    if (this.projectionDecision.isTargeted(pg_alias)) {
      return this.computeTargetedPayload(pg_alias);
    }

    const cacheKey = `${R3_CACHE_PREFIX}${this.r4Consolidation.cacheKeySegment(this.guideLinkPolicy.cacheKeySegment())}:${pg_alias}`;
    const startedAt = Date.now();

    const cached = await this.cacheService.get<R3GuidePayload | null>(cacheKey);
    if (cached !== null) {
      this.logger.debug(
        `[r3-cache] hit key=${cacheKey} duration_ms=${Date.now() - startedAt}`,
      );
      return cached;
    }

    const existing = this.inflight.get(cacheKey);
    if (existing) {
      this.logger.debug(`[r3-cache] coalesced key=${cacheKey}`);
      return existing;
    }

    const promise = (async () => {
      const computeStart = Date.now();
      try {
        const { payload, degraded } = await this.computeLegacyPayload(pg_alias);
        if (degraded) {
          // Garde R4 en panne (mandat ER) : payload servi, jamais mis en cache.
          this.logger.warn(
            `[r3-cache] skip key=${cacheKey} — garde R4 non vérifiable, payload non caché`,
          );
        } else if (payload !== null) {
          // Cache write is best-effort: a Redis blip must not 500 a request
          // that already has a valid payload in hand. Inconsistent with
          // CacheService.set rethrow semantics; isolate the failure here.
          try {
            await this.cacheService.set(
              cacheKey,
              payload,
              this.cacheTtlSeconds,
            );
          } catch (cacheErr) {
            this.logger.error(
              `[r3-cache] set-failed key=${cacheKey} — payload returned uncached`,
              cacheErr instanceof Error ? cacheErr.stack : String(cacheErr),
            );
          }
        }
        this.logger.log(
          `[r3-cache] miss key=${cacheKey} duration_ms=${Date.now() - computeStart} cached=${payload !== null && !degraded}`,
        );
        return payload;
      } catch (err) {
        this.logger.error(
          `[r3-cache] miss-error key=${cacheKey} duration_ms=${Date.now() - computeStart}`,
          err instanceof Error ? err.stack : String(err),
        );
        throw err;
      } finally {
        this.inflight.delete(cacheKey);
      }
    })();

    this.inflight.set(cacheKey, promise);
    return promise;
  }

  /**
   * Chemin canary ciblé — hors cache Redis (ni lecture, ni écriture, ni single-flight partagé).
   *
   * Même contexte et même assemblage que le chemin legacy ; seule la source du CORPS change, et
   * uniquement sur verdict `READY_FOR_RENDER` (ADR-106 D7) : les sections projetées remplacent
   * alors les sections legacy EN BLOC — jamais une page mi-projection, mi-legacy. Sur tout
   * `FALLBACK`, le corps est celui du chemin legacy et la cause est exposée dans `projectionMeta`.
   * Un article introuvable renvoie `null` sans interroger la projection.
   */
  private async computeTargetedPayload(
    pg_alias: string,
  ): Promise<R3GuidePayload | null> {
    const ctx = await this.loadGuideContext(pg_alias);
    if (ctx === null) return null;

    // The minimum WIKI contract alone does not cover a richer published guide.
    const sections: (string | null)[] = ctx.conseil.flatMap(
      ({ sectionType }) =>
        sectionType && sectionType !== 'META' ? [sectionType] : [],
    );
    if (
      !sections.some((type) => type !== 'S1') &&
      ctx.article.sections.length
    ) {
      // Article sections have no slot identity. They cannot be replaced safely.
      sections.push(null);
    }
    let decision = await this.projectionDecision.decide(
      pg_alias,
      sections,
      ctx.pgId,
    );
    let projected: PresentedR3Sections | null = null;
    if (decision.projectionStatus === 'READY_FOR_RENDER') {
      projected = await this.resolveRelatedParts(
        presentR3Projection(decision.slots),
      );
      const served = new Set(
        [...projected.s1Sections, ...projected.bodySections].map(
          ({ sectionType }) => sectionType,
        ),
      );
      const lost = sections.filter(
        (type): type is string => type !== null && !served.has(type),
      );
      if (lost.length > 0) {
        decision = this.projectionDecision.withdraw(decision, lost);
        projected = null;
      }
    }
    // Page entière de la fiche, ou entière de l'ancien texte : jamais un mélange.
    const body: R3GuideBody =
      projected !== null
        ? {
            ...projected,
            // Aucune section META sur le chemin projeté (ADR-106 D8) : le bloc « Pour aller
            // plus loin » est un contenu legacy, hors contrat WIKI.
            metaSections: [],
            sourceType: 'conseil',
          }
        : await this.resolveCanonicalSections(
            ctx.conseil,
            ctx.article.sections,
            ctx.article,
          );

    const payload = await this.assemblePayload(ctx, body);
    return {
      ...payload,
      ...(decision.projectionStatus === 'READY_FOR_RENDER' && {
        page: {
          ...payload.page,
          updatedAt: decision.sheetDates.updatedAt ?? payload.page.updatedAt,
          sheetDates: decision.sheetDates,
        },
      }),
      projectionMeta: {
        projectionStatus: decision.projectionStatus,
        servedBodySource: decision.servedBodySource,
        fallbackReason: decision.fallbackReason,
        mappedCount: decision.mappedCount,
        invalidCount: decision.invalidCount,
      },
    };
  }

  /**
   * Invalidate the cached payload when an article is published/updated.
   * Wire emitters in admin endpoints: `eventEmitter.emit('article.published', { pg_alias })`.
   * If no event is wired, cache falls back to TTL expiration only.
   */
  @OnEvent('article.published')
  @OnEvent('article.updated')
  async onArticleChanged(payload: { pg_alias?: string } | undefined) {
    const pg_alias = payload?.pg_alias;
    if (!pg_alias) {
      // Loud no-op : a malformed event leaves the cache stale until TTL.
      // Log so an operator can spot a broken emitter contract.
      this.logger.warn(
        `[r3-cache] article event received without pg_alias — invalidation skipped (payload=${JSON.stringify(payload)})`,
      );
      return;
    }
    await this.invalidateCache(pg_alias, 'article event');
  }

  /**
   * Efface le payload caché d'une page conseil pour les deux segments du
   * drapeau R6 (`r6c0`/`r6c1`). Appelé par les événements article et par
   * `POST /api/r3-guide/:pg_alias/cache/invalidate` (admin). Retourne les
   * clés effacées ; lève si Redis est indisponible (sur événement, l'erreur
   * est journalisée par l'émetteur, le TTL reste le plafond).
   */
  async invalidateCache(
    pg_alias: string,
    origin = 'admin request',
  ): Promise<string[]> {
    const keys = R6_GUIDE_LINK_CACHE_SEGMENTS.flatMap((segment) =>
      R4_CONSOLIDATION_CACHE_SUFFIXES.map(
        (suffix) => `${R3_CACHE_PREFIX}${segment}${suffix}:${pg_alias}`,
      ),
    );
    await this.cacheService.delStrict(keys);
    this.logger.log(
      `[r3-cache] invalidated keys=${keys.join(',')} on ${origin}`,
    );
    return keys;
  }

  /**
   * Chemin legacy (caché) : contexte → sections legacy → assemblage.
   * 9 round-trips Supabase ; dette structurelle à traiter dans un plan distinct
   * (R3GuideService fanout reduction via PostgreSQL RPC).
   */
  private async computeLegacyPayload(
    pg_alias: string,
  ): Promise<{ payload: R3GuidePayload | null; degraded: boolean }> {
    const ctx = await this.loadGuideContext(pg_alias);
    if (ctx === null) return { payload: null, degraded: false };

    // Step 3 — Resolve canonical sections (port of frontend resolveCanonicalSections)
    const body = await this.resolveCanonicalSections(
      ctx.conseil,
      ctx.article.sections,
      ctx.article,
    );
    return {
      payload: await this.assemblePayload(ctx, body),
      degraded: ctx.r4Snapshot.degraded,
    };
  }

  /** Steps 1-2 — article + données de page, communs aux deux sources de corps. */
  private async loadGuideContext(
    pg_alias: string,
  ): Promise<R3GuideContext | null> {
    // Step 1 — Resolve article by gamme (blocking)
    const { article, gammeData } =
      await this.dataService.getArticleByGamme(pg_alias);

    if (!article || !gammeData) {
      this.logger.warn(`No article found for pg_alias="${pg_alias}"`);
      return null;
    }

    this.logger.log(
      `R3 Guide: ${pg_alias} → article "${article.title}" (pg_id=${gammeData.pg_id})`,
    );

    // Step 2 — Parallel fetch of all supplementary data
    const [
      conseil,
      seoSwitches,
      relatedArticles,
      vehicles,
      adjacent,
      seoBrief,
      guideLinkSnapshot,
      r4Snapshot,
    ] = await Promise.all([
      this.seoService.getGammeConseil(gammeData.pg_id),
      this.seoService.getSeoItemSwitches(gammeData.pg_id),
      this.dataService.getRelatedArticles(article.legacy_id),
      // LCP fix R3 conseils : carrousel affiche 12 par défaut (PAGE_SIZE), pagination locale +12.
      // Cap 24 = 2× safety margin → -150 KB payload SSR mobile vs 1000 véhicules (~80% du JSON).
      // Trade-off documenté : count "X motorisations" affiché reflète désormais le sample (24 max),
      // pas le total catalogue compat — accepté (les vehicle pages sont déjà dans sitemap.xml).
      this.relationService.getCompatibleVehicles(gammeData.pg_id, 24, pg_alias),
      this.dataService.getAdjacentArticles(article.slug),
      this.seoService.getSeoBrief(gammeData.pg_id),
      this.guideLinkPolicy.getSnapshot(),
      this.r4Consolidation.getSnapshot(),
    ]);

    return {
      pg_alias,
      article,
      pgId: gammeData.pg_id,
      conseil,
      seoSwitches,
      relatedArticles,
      vehicles,
      adjacent,
      seoBrief,
      guideLinkSnapshot,
      r4Snapshot,
    };
  }

  /**
   * Steps 3a-5 — assemblage commun : règle des liens guides, filtre META, images, métriques,
   * métadonnées de page. Indépendant de la source du corps (legacy ou projection).
   */
  private async assemblePayload(
    ctx: R3GuideContext,
    body: R3GuideBody,
  ): Promise<R3GuidePayload> {
    const {
      pg_alias,
      article,
      pgId,
      seoSwitches,
      relatedArticles,
      vehicles,
      adjacent,
      seoBrief,
      guideLinkSnapshot,
      r4Snapshot,
    } = ctx;
    const {
      s1Sections,
      bodySections,
      metaSections: mappedMeta,
      sourceType,
    } = body;

    // Step 3a — Liens vers les guides d'achat (ADR-103 D5), dans l'ordre de rendu :
    // S1 → corps → META, puis l'encart « guide d'achat » de la page.
    const guideLinkCtx = {
      currentPath: `/blog-pieces-auto/conseils/${pg_alias}`,
      linkedPaths: new Set<string>(),
    };
    let guideLinksChanged = 0;
    let referenceLinksChanged = 0;
    for (const section of [...s1Sections, ...bodySections, ...mappedMeta]) {
      const out = applyGuideLinkRuleToHtml(
        section.html,
        guideLinkSnapshot,
        guideLinkCtx,
      );
      section.html = out.html;
      guideLinksChanged += out.changed;
      // Liens vers les pages R4 redirigées (mandat ER) : vers leur page conseils,
      // dépliés quand cette page conseils est la page courante.
      const r4Out = applyReferenceLinkRuleToHtml(
        section.html,
        r4Snapshot,
        guideLinkCtx.currentPath,
      );
      section.html = r4Out.html;
      referenceLinksChanged += r4Out.changed;
    }
    if (referenceLinksChanged > 0) {
      this.logger.log(
        `[R4-LINKS] pg_alias=${pg_alias} contenu=${referenceLinksChanged} lien(s) modifié(s)`,
      );
    }
    const buyingGuideHref = resolveGuideLink(
      pg_alias,
      guideLinkSnapshot,
      guideLinkCtx,
    );
    if (guideLinksChanged > 0) {
      this.logger.log(
        `[R6-LINKS] pg_alias=${pg_alias} consolidation=${guideLinkSnapshot.consolidationEnabled} contenu=${guideLinksChanged} lien(s) modifié(s)`,
      );
    }
    // Après la règle : une section META dont le lien a été retiré sort du contrat.
    const metaSections = this.filterMetaSections(mappedMeta, pgId);

    // Step 3b — Inject approved images into sections
    const approvedImages = await this.seoService.getApprovedImages(pgId);
    const bySection = (id: string) =>
      approvedImages.filter((img) => img.sectionId === id);
    const [heroImg] = bySection('HERO');
    // Image de partage (emplacement OG_IMAGE, section META), distincte de la photo du haut.
    const [shareImg] = bySection('META');
    const mentionOf = aiMentionByFile(
      approvedImages.map((img) => ({
        rip_image_url: img.src,
        rip_ai_mention: img.aiMention,
      })),
    );
    const placed = new Set<string>();
    // Auteurs des seules photos affichées : l'image de partage n'en fait pas partie.
    const shownCredits = [heroImg?.credits];

    for (const section of [...s1Sections, ...bodySections]) {
      const type = section.sectionType ?? '';
      // Une seule pose par type : la tête de page projetée compte deux sections S1.
      if (placed.has(type)) continue;
      const photos = bySection(type);
      const [image, ...moreImages] = photos.map(
        (img): R3GuideSectionImage => ({
          src: img.src,
          alt: img.alt,
          caption: img.caption ?? undefined,
          aspectRatio: img.aspectRatio,
          // Seule la première photo de la page n'est pas retardée.
          loading: type === 'S1' && !heroImg ? 'eager' : 'lazy',
          ...(img.aiMention && { aiMention: img.aiMention }),
          ...(img.step && { step: img.step }),
        }),
      );
      if (!image) continue;
      placed.add(type);
      shownCredits.push(...photos.map((img) => img.credits));
      section.image = image;
      if (moreImages.length) section.moreImages = moreImages;
    }

    // Step 4 — Compute page metrics
    const allSections = [...s1Sections, ...bodySections, ...metaSections];
    const readingTime = calcReadingTime(allSections);

    // Step 5 — Assemble page metadata
    // Priority chain: pipeline seo_brief > legacy seo_data > h1/excerpt fallback
    const page: R3GuidePage = {
      pg_alias,
      pg_id: pgId,
      title: article.h1 || article.title,
      metaTitle:
        seoBrief?.meta_title ||
        article.seo_data?.meta_title ||
        article.h1 ||
        article.title,
      metaDescription: this.stripPricingFromHero(
        seoBrief?.meta_description ||
          article.seo_data?.meta_description ||
          article.excerpt,
      ),
      excerpt: this.stripPricingFromHero(article.excerpt),
      keywords: article.keywords || [],
      publishedAt: article.publishedAt,
      updatedAt: article.updatedAt || article.publishedAt,
      // Partagée ou lue par Google sans texte à côté : jamais une image qui doit porter la mention d'IA.
      featuredImage:
        [shareImg?.src, heroImg?.src, article.featuredImage].find(
          (src) => src && !mentionOf(src),
        ) ?? null,
      heroImage: heroImg
        ? {
            src: heroImg.src,
            alt: heroImg.alt,
            caption: heroImg.caption ?? undefined,
            ...(heroImg.aiMention && { aiMention: heroImg.aiMention }),
          }
        : null,
      hasImageCredits: shownCredits.some((credits) => credits?.length),
      viewsCount: article.viewsCount || 0,
      readingTime,
      // Aucun champ sourcé ne porte ces trois valeurs : la présence d'une
      // section (S4_DEPOSE, S5) ou un nombre d'étapes n'en est pas une mesure.
      difficulty: null,
      durationMin: null,
      safetyLevel: null,
      sourceType,
      tags: article.tags || [],
      cta_link: article.cta_link || null,
      cta_anchor: article.cta_anchor || null,
      buyingGuideHref,
    };

    return {
      page,
      s1Sections,
      bodySections,
      metaSections,
      related: relatedArticles || [],
      vehicles: vehicles || [],
      seoSwitches: seoSwitches || [],
      adjacent: {
        previous: adjacent.previous || null,
        next: adjacent.next || null,
      },
    };
  }

  // ── Private: projected related parts ───────────────────────────

  /**
   * Pièces liées projetées (S7) : le WIKI ne donne que des alias. Nom et adresse viennent du
   * catalogue, par le résolveur du contenu legacy. Un alias sans page de gamme n'est pas affiché ;
   * sans aucun lien, la section ne l'est pas non plus. Une lecture en échec lève, comme en legacy.
   */
  private async resolveRelatedParts(
    presented: PresentedR3Sections,
  ): Promise<PresentedR3Sections> {
    const bodySections: R3GuideSection[] = [];
    for (const section of presented.bodySections) {
      if (section.sectionType !== 'S7') {
        bodySections.push(section);
        continue;
      }
      const resolved = await this.internalLinkingService.resolveGammeAliasLinks(
        section.html,
      );
      const items = (resolved.match(/<li>[\s\S]*?<\/li>/g) ?? []).filter((li) =>
        li.includes('<a '),
      );
      if (items.length === 0) {
        this.logger.warn(
          '[r3-projection] pièces liées sans aucune page de gamme : section S7 non servie',
        );
        continue;
      }
      bodySections.push({ ...section, html: `<ul>${items.join('')}</ul>` });
    }
    return { ...presented, bodySections };
  }

  // ── Private: canonical section resolution ──────────────────────

  private async resolveCanonicalSections(
    conseil: Array<{
      title: string;
      content: string;
      sectionType: string | null;
      order: number | null;
      qualityScore: number | null;
      sources: string[];
    }>,
    articleSections: BlogSection[],
    _article: BlogArticle,
  ): Promise<{
    s1Sections: R3GuideSection[];
    bodySections: R3GuideSection[];
    metaSections: R3GuideSection[];
    sourceType: 'conseil' | 'article';
  }> {
    const hasConseil = conseil.some(
      (c) =>
        c.sectionType && c.sectionType !== 'S1' && c.sectionType !== 'META',
    );

    if (hasConseil) {
      return this.resolveConseilMode(conseil);
    }

    return this.resolveArticleMode(articleSections, conseil);
  }

  private async resolveConseilMode(
    conseil: Array<{
      title: string;
      content: string;
      sectionType: string | null;
      order: number | null;
      qualityScore: number | null;
      sources: string[];
    }>,
  ): Promise<{
    s1Sections: R3GuideSection[];
    bodySections: R3GuideSection[];
    metaSections: R3GuideSection[];
    sourceType: 'conseil';
  }> {
    const s1 = conseil.filter((c) => c.sectionType === 'S1');
    const meta = conseil.filter((c) => c.sectionType === 'META');
    const body = conseil
      .filter(
        (c) =>
          c.sectionType && c.sectionType !== 'S1' && c.sectionType !== 'META',
      )
      .sort((a, b) => {
        const oa = CANONICAL_ORDER[a.sectionType ?? ''] ?? 90;
        const ob = CANONICAL_ORDER[b.sectionType ?? ''] ?? 90;
        return oa - ob;
      });

    const [s1Sections, bodySections, metaSections] = await Promise.all([
      Promise.all(s1.map((s, i) => this.mapConseilSection(s, i))),
      Promise.all(body.map((s, i) => this.mapConseilSection(s, i))),
      Promise.all(meta.map((s, i) => this.mapConseilSection(s, i))),
    ]);

    return { s1Sections, bodySections, metaSections, sourceType: 'conseil' };
  }

  /**
   * Sections META hors contrat « liens » : non servies (donc ni rendues, ni
   * dans le JSON-LD, ni comptées dans le temps de lecture) et journalisées.
   * Aucune réécriture : la donnée reste à corriger à la source.
   */
  private filterMetaSections(
    mappedMeta: R3GuideSection[],
    pgId: number,
  ): R3GuideSection[] {
    const metaSections: R3GuideSection[] = [];
    const rejected: string[] = [];
    for (const section of mappedMeta) {
      const reason = metaSectionRejection(section.html);
      if (reason === null) metaSections.push(section);
      else rejected.push(reason);
    }
    if (rejected.length > 0) {
      this.logger.warn(
        `[r3-meta] pg_id=${pgId} sections META non servies=${rejected.length} motifs=${rejected.join(',')}`,
      );
    }
    return metaSections;
  }

  private async resolveArticleMode(
    articleSections: BlogSection[],
    conseil: Array<{
      title: string;
      content: string;
      sectionType: string | null;
      order: number | null;
      qualityScore: number | null;
      sources: string[];
    }>,
  ): Promise<{
    s1Sections: R3GuideSection[];
    bodySections: R3GuideSection[];
    metaSections: R3GuideSection[];
    sourceType: 'article';
  }> {
    // Even in article mode, S1 sections from conseil may exist
    const s1 = conseil.filter((c) => c.sectionType === 'S1');

    // Resolve #LinkGamme tokens in article body sections too
    const bodySections: R3GuideSection[] = await Promise.all(
      articleSections.map(async (s, i) => ({
        sectionType: null,
        level: s.level as 2 | 3,
        title: s.title,
        anchor: s.anchor || slugifyTitle(s.title),
        order: i,
        html: await this.internalLinkingService.processLinkGamme(s.content),
        sources: [],
        qualityScore: null,
      })),
    );

    return {
      s1Sections: await Promise.all(
        s1.map((s, i) => this.mapConseilSection(s, i)),
      ),
      bodySections,
      metaSections: [],
      sourceType: 'article',
    };
  }

  private async mapConseilSection(
    s: {
      title: string;
      content: string;
      sectionType: string | null;
      order: number | null;
      qualityScore: number | null;
      sources: string[];
    },
    index: number,
  ): Promise<R3GuideSection> {
    // Pre-normalize HTML for S4 and S5 sections
    let html = s.content;
    if (s.sectionType === 'S4_DEPOSE' || s.sectionType === 'S4_REPOSE') {
      html = normalizeStepHtml(html);
    } else if (s.sectionType === 'S5') {
      html = normalizeDangerHtml(html);
    }

    // Editorial `/pieces/{alias}` links → canonical gamme URL, or no link
    html = await this.internalLinkingService.resolveGammeAliasLinks(html);

    // Resolve #LinkGamme_#### tokens → <a> links
    html = await this.internalLinkingService.processLinkGamme(html);

    return {
      sectionType: s.sectionType,
      title: s.title,
      anchor: slugifyTitle(s.title),
      order: s.order ?? index,
      html,
      sources: s.sources,
      qualityScore: s.qualityScore,
    };
  }

  // ── Private: anti-cannibalization pricing filter ────────────

  private static readonly PRICING_RE = new RegExp(
    PRIX_PAS_CHER.join('|'),
    'gi',
  );

  private stripPricingFromHero(text: string | undefined | null): string {
    if (!text) return '';
    return text
      .replace(R3GuideService.PRICING_RE, '')
      .replace(/\s{2,}/g, ' ')
      .trim();
  }
}
