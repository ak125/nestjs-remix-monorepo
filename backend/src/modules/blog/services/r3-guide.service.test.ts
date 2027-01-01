/**
 * R3GuideService — cache, single-flight (anti-stampede), invalidation tests.
 *
 * Couvre les invariants critiques du cache R3 :
 *   - TTL respecté (régression test seconds vs ms)
 *   - Single-flight : N appels concurrents ⇒ 1 seul `computeLegacyPayload`
 *   - Invalidation event-driven (`@OnEvent('article.published'|'article.updated')`)
 *   - Cache write best-effort : `cacheService.set` qui throw ne masque pas le payload
 *   - `onArticleChanged` log warn quand le payload n'a pas de pg_alias
 *   - liens vers les guides d'achat (ADR-103 D5) : clé de cache par drapeau,
 *     encart et contenu décidés par la règle unique
 *   - canary projection (ADR-106) : corps projeté sur READY_FOR_RENDER, legacy
 *     sur FALLBACK, HEAD inchangé dans les deux cas
 *
 * Pas d'I/O réseau ; mocks minimaux. CacheService est mocké via une Map
 * en mémoire avec TTL relatif émulé (Date.now()).
 */

import { Test, type TestingModule } from '@nestjs/testing';
import { CacheService } from '../../../cache/cache.service';
import { BlogArticleDataService } from './blog-article-data.service';
import { BlogSeoService } from './blog-seo.service';
import { BlogArticleRelationService } from './blog-article-relation.service';
import { InternalLinkingService } from '../../seo/internal-linking.service';
import {
  R3ProjectionDecisionService,
  type R3SheetDates,
} from './r3-projection-decision.service';
import { R3GuideService } from './r3-guide.service';
import {
  mapR3Projection,
  R3_MAPPER_ROLE,
} from '@modules/seo-projection/projection-r3.mapper';
import type {
  ProjectionEnvelope,
  SeoProjectionReaderService,
} from '@modules/seo-projection/seo-projection-reader.service';
import type { FeatureFlagsService } from '@config/feature-flags.service';
import {
  R6GuideLinkPolicyService,
  type R6GuideLinkSnapshot,
} from '../../seo/services/r6-guide-link-policy.service';
import { R4_CONSOLIDATION_OFF, R4ConsolidationPolicyService } from '../../seo';

interface CacheEntry {
  value: unknown;
  expiresAt: number;
}

/**
 * In-memory CacheService stub. TTL en secondes (cohérent avec ioredis SETEX).
 * Resté minimal : juste ce qu'il faut pour valider get/set/del + expiration.
 */
class InMemoryCacheServiceStub {
  private readonly store = new Map<string, CacheEntry>();

  async get<T>(key: string): Promise<T | null> {
    const entry = this.store.get(key);
    if (!entry) return null;
    if (entry.expiresAt < Date.now()) {
      this.store.delete(key);
      return null;
    }
    return entry.value as T;
  }

  async set<T>(key: string, value: T, ttl: number): Promise<void> {
    this.store.set(key, { value, expiresAt: Date.now() + ttl * 1000 });
  }

  async del(key: string): Promise<void> {
    this.store.delete(key);
  }

  async delStrict(keys: string[]): Promise<void> {
    for (const key of keys) this.store.delete(key);
  }
}

const PG_ALIAS = 'emetteur-d-embrayage';
const PG_ID = 124;

const articleStub = {
  legacy_id: 999,
  slug: PG_ALIAS,
  title: 'Émetteur d’embrayage',
  h1: 'Émetteur d’embrayage',
  excerpt: 'Excerpt',
  publishedAt: '2025-01-01T00:00:00.000Z',
  updatedAt: '2025-01-01T00:00:00.000Z',
  keywords: [],
  viewsCount: 0,
  featuredImage: null,
  tags: [],
  cta_link: null,
  cta_anchor: null,
  sections: [],
  seo_data: null,
};

const gammeDataStub = { pg_id: PG_ID, pg_alias: PG_ALIAS };

function guideLinkSnapshot(
  consolidationEnabled: boolean,
  published: string[] = [PG_ALIAS],
  conseils: string[] = [PG_ALIAS],
): R6GuideLinkSnapshot {
  return {
    consolidationEnabled,
    publishedGuideAliases: new Set(published),
    conseilsAliases: new Set(conseils),
  };
}

function makeMocks() {
  const dataService = {
    getArticleByGamme: jest
      .fn()
      .mockResolvedValue({ article: articleStub, gammeData: gammeDataStub }),
    getRelatedArticles: jest.fn().mockResolvedValue([]),
    getAdjacentArticles: jest
      .fn()
      .mockResolvedValue({ previous: null, next: null }),
  };
  const seoService = {
    getGammeConseil: jest.fn().mockResolvedValue([]),
    getSeoItemSwitches: jest.fn().mockResolvedValue([]),
    getSeoBrief: jest.fn().mockResolvedValue(null),
    getApprovedImages: jest.fn().mockResolvedValue([]),
  };
  const relationService = {
    getCompatibleVehicles: jest.fn().mockResolvedValue([]),
  };
  const internalLinkingService = {
    resolveGammeAliasLinks: jest
      .fn()
      .mockImplementation(async (s: string) => s),
    processLinkGamme: jest.fn().mockImplementation(async (s: string) => s),
  };
  // Par défaut : HORS canary (flags OFF en prod) → le chemin legacy caché reste inchangé.
  const projectionDecision = {
    isTargeted: jest.fn().mockReturnValue(false),
    decide: jest.fn(),
    withdraw: jest.fn(),
  };
  // Par défaut : drapeau R6 éteint, guide de la gamme publié.
  const guideLinkPolicy = {
    cacheKeySegment: jest.fn().mockReturnValue('r6c0'),
    getSnapshot: jest.fn().mockResolvedValue(guideLinkSnapshot(false)),
  };
  // Par défaut : drapeau R4 éteint (mandat ER), segment de clé inchangé.
  const r4Consolidation = {
    cacheKeySegment: jest.fn((base: string) => base),
    getSnapshot: jest.fn().mockResolvedValue(R4_CONSOLIDATION_OFF),
  };
  return {
    dataService,
    seoService,
    relationService,
    internalLinkingService,
    projectionDecision,
    guideLinkPolicy,
    r4Consolidation,
  };
}

async function buildService(): Promise<{
  service: R3GuideService;
  cache: InMemoryCacheServiceStub;
  dataService: ReturnType<typeof makeMocks>['dataService'];
  seoService: ReturnType<typeof makeMocks>['seoService'];
  internalLinkingService: ReturnType<
    typeof makeMocks
  >['internalLinkingService'];
  relationService: ReturnType<typeof makeMocks>['relationService'];
  projectionDecision: ReturnType<typeof makeMocks>['projectionDecision'];
  guideLinkPolicy: ReturnType<typeof makeMocks>['guideLinkPolicy'];
  r4Consolidation: ReturnType<typeof makeMocks>['r4Consolidation'];
}> {
  const cache = new InMemoryCacheServiceStub();
  const mocks = makeMocks();

  const moduleRef: TestingModule = await Test.createTestingModule({
    providers: [
      R3GuideService,
      { provide: CacheService, useValue: cache },
      { provide: BlogArticleDataService, useValue: mocks.dataService },
      { provide: BlogSeoService, useValue: mocks.seoService },
      { provide: BlogArticleRelationService, useValue: mocks.relationService },
      {
        provide: InternalLinkingService,
        useValue: mocks.internalLinkingService,
      },
      {
        provide: R3ProjectionDecisionService,
        useValue: mocks.projectionDecision,
      },
      { provide: R6GuideLinkPolicyService, useValue: mocks.guideLinkPolicy },
      {
        provide: R4ConsolidationPolicyService,
        useValue: mocks.r4Consolidation,
      },
    ],
  }).compile();

  const service = moduleRef.get(R3GuideService);
  return {
    service,
    cache,
    dataService: mocks.dataService,
    seoService: mocks.seoService,
    internalLinkingService: mocks.internalLinkingService,
    relationService: mocks.relationService,
    projectionDecision: mocks.projectionDecision,
    guideLinkPolicy: mocks.guideLinkPolicy,
    r4Consolidation: mocks.r4Consolidation,
  };
}

const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));

describe('R3GuideService — cache + single-flight + invalidation (PR-A)', () => {
  describe('cache hit / miss', () => {
    it('first call computes; second call returns cached payload without recomputing', async () => {
      const { service, dataService } = await buildService();

      const first = await service.getR3GuidePayload(PG_ALIAS);
      const second = await service.getR3GuidePayload(PG_ALIAS);

      expect(first).not.toBeNull();
      expect(second).toBe(first);
      expect(dataService.getArticleByGamme).toHaveBeenCalledTimes(1);
    });

    it('returns null + skips cache write when no article matches the gamme', async () => {
      const { service, cache, dataService } = await buildService();
      dataService.getArticleByGamme.mockResolvedValueOnce({
        article: null,
        gammeData: null,
      });

      const result = await service.getR3GuidePayload('inconnu');

      expect(result).toBeNull();
      expect(await cache.get('r3-guide:v5:r6c0:inconnu')).toBeNull();
    });
  });

  describe('LCP payload cap (PR LCP-R3-PR1)', () => {
    it('passes limit=24 to relationService.getCompatibleVehicles (anti-régression payload cap)', async () => {
      const { service, relationService } = await buildService();

      await service.getR3GuidePayload(PG_ALIAS);

      // Régression : remettre 1000 (ou tout autre valeur > 24) ferait grossir le
      // payload SSR de ~150 KB → LCP mobile +1-2s sur /blog-pieces-auto/conseils/*.
      expect(relationService.getCompatibleVehicles).toHaveBeenCalledWith(
        expect.any(Number),
        24,
        expect.any(String),
      );
    });
  });

  describe('TTL régression (seconds vs ms)', () => {
    it('respects a short TTL injected via setCacheTtlForTest', async () => {
      const { service, dataService } = await buildService();
      // 100 ms exprimé en secondes (0.1) — couvre le piège v4 (s) vs v5 (ms).
      // Si l'unité interne dérive vers ms, la 2e expiration ne se produira pas
      // dans les 200 ms et le test échouera.
      service.setCacheTtlForTest(0.1);

      await service.getR3GuidePayload(PG_ALIAS); // miss → compute #1
      expect(dataService.getArticleByGamme).toHaveBeenCalledTimes(1);

      await service.getR3GuidePayload(PG_ALIAS); // hit
      expect(dataService.getArticleByGamme).toHaveBeenCalledTimes(1);

      await sleep(150); // wait past TTL

      await service.getR3GuidePayload(PG_ALIAS); // expired → compute #2
      expect(dataService.getArticleByGamme).toHaveBeenCalledTimes(2);
    });
  });

  describe('single-flight (anti-stampede)', () => {
    it('coalesces 20 concurrent misses into a single computeLegacyPayload call', async () => {
      const { service, dataService } = await buildService();

      // Force computeLegacyPayload to take ~50 ms so concurrents land on inflight.
      let resolveCompute: (value: unknown) => void = () => undefined;
      const computePromise = new Promise((resolve) => {
        resolveCompute = resolve;
      });
      dataService.getArticleByGamme.mockImplementationOnce(async () => {
        await computePromise;
        return { article: articleStub, gammeData: gammeDataStub };
      });

      const concurrent = Array.from({ length: 20 }, () =>
        service.getR3GuidePayload(PG_ALIAS),
      );

      // Let microtasks queue, then release the compute.
      await sleep(10);
      resolveCompute(undefined);

      const results = await Promise.all(concurrent);

      expect(results).toHaveLength(20);
      expect(results.every((r) => r === results[0])).toBe(true);
      expect(dataService.getArticleByGamme).toHaveBeenCalledTimes(1);
    });

    it('clears inflight entry on error so subsequent calls retry', async () => {
      const { service, dataService } = await buildService();
      dataService.getArticleByGamme
        .mockRejectedValueOnce(new Error('transient supabase'))
        .mockResolvedValueOnce({
          article: articleStub,
          gammeData: gammeDataStub,
        });

      await expect(service.getR3GuidePayload(PG_ALIAS)).rejects.toThrow(
        'transient supabase',
      );

      // After a rejection, the inflight Map must be cleaned. Next call must
      // hit the dataService a second time, not stay stuck on the failed Promise.
      const recovered = await service.getR3GuidePayload(PG_ALIAS);
      expect(recovered).not.toBeNull();
      expect(dataService.getArticleByGamme).toHaveBeenCalledTimes(2);
    });
  });

  describe('invalidation events', () => {
    it('onArticleChanged deletes the cached key so next call recomputes', async () => {
      const { service, dataService } = await buildService();

      await service.getR3GuidePayload(PG_ALIAS); // populate cache
      expect(dataService.getArticleByGamme).toHaveBeenCalledTimes(1);

      await service.onArticleChanged({ pg_alias: PG_ALIAS });

      await service.getR3GuidePayload(PG_ALIAS); // must recompute
      expect(dataService.getArticleByGamme).toHaveBeenCalledTimes(2);
    });

    it('onArticleChanged skips invalidation and warns when payload omits pg_alias', async () => {
      const { service, cache } = await buildService();
      const delSpy = jest.spyOn(cache, 'delStrict');
      const warnSpy = jest
        .spyOn(service['logger'], 'warn')
        .mockImplementation(() => undefined);

      await service.onArticleChanged(undefined);
      await service.onArticleChanged({});

      expect(delSpy).not.toHaveBeenCalled();
      // Both bad payloads must be flagged so an operator can spot a broken
      // emitter contract (silent invalidation = stale cache up to TTL).
      expect(warnSpy).toHaveBeenCalledTimes(2);
    });
  });

  describe('cache write resilience (best-effort)', () => {
    it('returns the computed payload even when cacheService.set throws', async () => {
      const { service, cache, dataService } = await buildService();

      // Simule un Redis blip pendant le SET (ECONNRESET, OOM, WRONGTYPE…).
      // Le compute Supabase a réussi : 9 round-trips OK, on ne doit pas
      // dégrader N coalesced callers en 500 alors que la donnée est en main.
      jest
        .spyOn(cache, 'set')
        .mockRejectedValueOnce(new Error('redis ECONNRESET'));

      const result = await service.getR3GuidePayload(PG_ALIAS);

      expect(result).not.toBeNull();
      expect(dataService.getArticleByGamme).toHaveBeenCalledTimes(1);
    });

    it('next call after a set failure recomputes (cache stayed empty)', async () => {
      const { service, cache, dataService } = await buildService();
      jest.spyOn(cache, 'set').mockRejectedValueOnce(new Error('redis blip'));

      await service.getR3GuidePayload(PG_ALIAS); // miss + set fails
      await service.getR3GuidePayload(PG_ALIAS); // cache empty → recompute

      expect(dataService.getArticleByGamme).toHaveBeenCalledTimes(2);
    });
  });
});

/** Slots d'une décision prête, produits par le VRAI mapper (jamais un DTO fabriqué à la main). */
function readySlots(extra: Array<[string, string, string?]> = []) {
  const blocks = [
    ['function', 'Le récepteur transmet la pression.'],
    ['maintenance_interval', 'Contrôler à chaque vidange du liquide.'],
    ['failure_symptoms', 'Pédale molle ou qui reste au plancher.'],
    ...extra,
  ].map(([section, content_md, role = R3_MAPPER_ROLE]) => ({
    role,
    content: {
      content_md,
      source_ids: ['raw:web/x.md'],
      truth_level: 'sourced',
      section,
      usefulness_target: null,
    },
  }));
  const result = mapR3Projection({
    entity_id: `gamme:${PG_ALIAS}`,
    entity_type: 'gamme',
    slug: PG_ALIAS,
    facts: [],
    blocks: blocks as ProjectionEnvelope['blocks'],
  });
  if (!result.ready) throw new Error('fixture : projection non prête');
  return result.slots;
}

function readyDecision(
  slots = readySlots(),
  sheetDates: R3SheetDates = { updatedAt: null, reviewedAt: null },
) {
  return {
    sheetDates,
    entityKey: `gamme:${PG_ALIAS}`,
    projectionRole: 'R3_CONSEILS' as const,
    projectionStatus: 'READY_FOR_RENDER' as const,
    servedBodySource: 'projection' as const,
    fallbackReason: null,
    mappedCount: Object.keys(slots).length,
    invalidCount: 0,
    slots,
  };
}

/** Contenu legacy reconnaissable : il ne doit JAMAIS apparaître sur le chemin projeté (D3). */
const LEGACY_CONSEIL = [
  {
    title: 'Avant (legacy)',
    content: '<p>LEGACY_S1 #LinkGamme_7#</p>',
    sectionType: 'S1',
    order: 1,
    qualityScore: 0.9,
    sources: ['rag://legacy'],
  },
  {
    title: 'Quand (legacy)',
    content: '<p>LEGACY_S2</p>',
    sectionType: 'S2',
    order: 2,
    qualityScore: 0.9,
    sources: ['rag://legacy'],
  },
  {
    title: 'Liens (legacy)',
    content: '<a href="/blog/x.html">LEGACY_META</a>',
    sectionType: 'META',
    order: 99,
    qualityScore: null,
    sources: [],
  },
];

describe('R3GuideService — canary projection (ADR-106)', () => {
  const TARGETED_DECISION = readyDecision();

  it('garde le guide entier, la FAQ et l’extrait quand le corps régresse', async () => {
    const actual = await buildService();
    const reference = await buildService();
    const sections = [
      ...LEGACY_CONSEIL,
      {
        ...LEGACY_CONSEIL[1],
        sectionType: 'S8',
        title: 'FAQ',
        order: 8,
        content:
          '<h3>Question conservée ?</h3><p>Réponse et précaution conservées.</p>',
      },
    ];
    actual.seoService.getGammeConseil.mockResolvedValue(sections);
    reference.seoService.getGammeConseil.mockResolvedValue(sections);
    actual.projectionDecision.isTargeted.mockReturnValue(true);
    actual.projectionDecision.decide.mockResolvedValue({
      ...TARGETED_DECISION,
      projectionStatus: 'FALLBACK',
      servedBodySource: 'legacy',
      fallbackReason: 'BODY_REGRESSION',
      slots: null,
    });
    const result = await actual.service.getR3GuidePayload(PG_ALIAS);
    expect(actual.projectionDecision.decide).toHaveBeenCalledWith(
      PG_ALIAS,
      ['S1', 'S2', 'S8'],
      PG_ID,
    );
    expect(result?.projectionMeta?.fallbackReason).toBe('BODY_REGRESSION');
    expect(result?.bodySections.at(-1)?.html).toContain(
      'Réponse et précaution conservées',
    );
    expect({ ...result, projectionMeta: undefined }).toEqual(
      await reference.service.getR3GuidePayload(PG_ALIAS),
    );
  });

  it('hors canary : aucune décision projetée, aucun appel à decide(), payload legacy intact', async () => {
    const { service, projectionDecision } = await buildService();

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(projectionDecision.isTargeted).toHaveBeenCalledWith(PG_ALIAS);
    expect(projectionDecision.decide).not.toHaveBeenCalled();
    expect(payload?.projectionMeta).toBeUndefined();
  });

  it('hors canary : le cache Redis legacy sert toujours le 2e appel (chemin inchangé)', async () => {
    const { service, dataService } = await buildService();

    await service.getR3GuidePayload(PG_ALIAS);
    await service.getR3GuidePayload(PG_ALIAS);

    expect(dataService.getArticleByGamme).toHaveBeenCalledTimes(1);
  });

  it('canary ciblée : bypass total du cache — jamais de lecture ni écriture Redis', async () => {
    const { service, cache, projectionDecision } = await buildService();
    projectionDecision.isTargeted.mockReturnValue(true);
    projectionDecision.decide.mockResolvedValue(TARGETED_DECISION);
    const getSpy = jest.spyOn(cache, 'get');
    const setSpy = jest.spyOn(cache, 'set');

    await service.getR3GuidePayload(PG_ALIAS);
    await service.getR3GuidePayload(PG_ALIAS);

    expect(getSpy).not.toHaveBeenCalled();
    expect(setSpy).not.toHaveBeenCalled();
  });

  it('canary ciblée : aucune clé legacy ne peut retenir un payload ciblé (recompute à chaque appel)', async () => {
    const { service, dataService, projectionDecision } = await buildService();
    projectionDecision.isTargeted.mockReturnValue(true);
    projectionDecision.decide.mockResolvedValue(TARGETED_DECISION);

    await service.getR3GuidePayload(PG_ALIAS);
    await service.getR3GuidePayload(PG_ALIAS);

    expect(dataService.getArticleByGamme).toHaveBeenCalledTimes(2);
  });

  it('projection prête : projectionMeta annonce un corps servi depuis la projection', async () => {
    const { service, projectionDecision } = await buildService();
    projectionDecision.isTargeted.mockReturnValue(true);
    projectionDecision.decide.mockResolvedValue(TARGETED_DECISION);

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(payload?.projectionMeta).toEqual({
      projectionStatus: 'READY_FOR_RENDER',
      servedBodySource: 'projection',
      fallbackReason: null,
      mappedCount: 3,
      invalidCount: 0,
    });
  });

  it('dates : celles de la fiche si elle est servie, aucune sur l’ancien texte', async () => {
    const { service, projectionDecision } = await buildService();
    const old = await service.getR3GuidePayload(PG_ALIAS);
    expect(old?.page).not.toHaveProperty('sheetDates');

    projectionDecision.isTargeted.mockReturnValue(true);
    const dated = { updatedAt: '2026-12-24', reviewedAt: null };
    projectionDecision.decide.mockResolvedValue(
      readyDecision(readySlots(), dated),
    );
    expect((await service.getR3GuidePayload(PG_ALIAS))?.page).toMatchObject({
      publishedAt: old?.page.publishedAt,
      updatedAt: '2026-12-24',
      sheetDates: dated,
    });

    projectionDecision.decide.mockResolvedValue(readyDecision());
    expect((await service.getR3GuidePayload(PG_ALIAS))?.page).toMatchObject({
      updatedAt: old?.page.updatedAt,
      sheetDates: { updatedAt: null, reviewedAt: null },
    });
  });

  it('projection prête : corps = sections projetées, rien du contenu legacy (ni META, ni repli)', async () => {
    const { service, seoService, internalLinkingService, projectionDecision } =
      await buildService();
    seoService.getGammeConseil.mockResolvedValue(LEGACY_CONSEIL);
    projectionDecision.isTargeted.mockReturnValue(true);
    projectionDecision.decide.mockResolvedValue(TARGETED_DECISION);

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(payload?.s1Sections).toEqual([
      {
        sectionType: 'S1',
        title: 'Rôle de la pièce',
        anchor: 'role-de-la-piece',
        order: 0,
        html: '<p>Le récepteur transmet la pression.</p>',
        sources: [],
        qualityScore: null,
      },
    ]);
    expect(payload?.bodySections.map((s) => [s.sectionType, s.html])).toEqual([
      ['S2', '<p>Contrôler à chaque vidange du liquide.</p>'],
      ['S2_DIAG', '<p>Pédale molle ou qui reste au plancher.</p>'],
    ]);
    expect(payload?.metaSections).toEqual([]);
    expect(payload?.page.sourceType).toBe('conseil');
    expect(JSON.stringify(payload)).not.toMatch(/LEGACY_|rag:\/\//);
    expect(internalLinkingService.processLinkGamme).not.toHaveBeenCalled();
  });

  it.each([
    [
      'gammes trouvées : nom et adresse du catalogue, alias inconnu non affiché',
      '<ul><li><a href="/pieces/filtre-a-air-8.html">Filtre à air</a></li><li><span data-gamme-link="unresolved"></span></li></ul>',
      '<ul><li><a href="/pieces/filtre-a-air-8.html">Filtre à air</a></li></ul>',
    ],
    [
      'aucune gamme trouvée : section non servie',
      '<ul><li><span data-gamme-link="unresolved"></span></li></ul>',
      undefined,
    ],
  ])('pièces liées projetées, %s', async (_, resolved, served) => {
    const { service, internalLinkingService, projectionDecision } =
      await buildService();
    internalLinkingService.resolveGammeAliasLinks.mockResolvedValue(resolved);
    projectionDecision.isTargeted.mockReturnValue(true);
    projectionDecision.decide.mockResolvedValue(
      readyDecision(
        readySlots([
          ['related', 'Pièces liées : filtre-a-air, inconnue.', 'R4_REFERENCE'],
        ]),
      ),
    );

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(internalLinkingService.resolveGammeAliasLinks).toHaveBeenCalledWith(
      '<ul><li><a href="/pieces/filtre-a-air"></a></li><li><a href="/pieces/inconnue"></a></li></ul>',
    );
    expect(
      payload?.bodySections.find((s) => s.sectionType === 'S7')?.html,
    ).toBe(served);
  });

  describe('page entière (décision du 23 déc. 2026) : la fiche ou l’ancien texte, jamais les deux', () => {
    const OLD = ['S1', 'S2', 'S3', 'S4_DEPOSE', 'S5', 'S7', 'S_GARAGE'];
    const FICHE: Array<[string, string, string?]> = [
      ['before_replacement', '- Clé'],
      ['pre_install_checks', '- Référence'],
      ['removal_procedure', '1. Déposer.'],
      ['installation_procedure', '1. Poser.'],
      ['post_install_checks', '- Fuite'],
      ['common_mistakes', '- **Oubli** : fuite → contrôler'],
      ['professional_help', '- Doute'],
      ['faq', '## Quand ?\n\nÀ la vidange.'],
      ['related', 'Pièces liées : filtre-a-air.', 'R4_REFERENCE'],
    ];

    /** Le VRAI service de décision, branché sur la page : seules les lectures sont simulées. */
    async function render(
      blocks: Array<[string, string, string?]>,
      old: string[],
      links = '<ul><li><a href="/pieces/filtre-a-air-8.html">Filtre à air</a></li></ul>',
    ) {
      const built = await buildService();
      built.seoService.getGammeConseil.mockResolvedValue(
        [...old, 'META'].map((sectionType, order) => ({
          ...LEGACY_CONSEIL[1],
          title: `Ancien titre ${sectionType}`,
          content: `<p>LEGACY_${sectionType}</p>`,
          sectionType,
          order,
        })),
      );
      built.internalLinkingService.resolveGammeAliasLinks.mockResolvedValue(
        links,
      );
      const envelope = {
        entity_id: `gamme:${PG_ALIAS}`,
        entity_type: 'gamme',
        slug: PG_ALIAS,
        facts: [{ key: 'pg_id', value: PG_ID }],
      };
      const reader = {
        readActiveProjection: async (_key: string, wanted: string) => ({
          envelope: {
            ...envelope,
            blocks: blocks
              .filter(([, , role = R3_MAPPER_ROLE]) => role === wanted)
              .map(([section, content_md]) => ({
                role: wanted,
                content: {
                  content_md,
                  source_ids: ['raw:web/x.md'],
                  truth_level: 'sourced',
                  section,
                  usefulness_target: null,
                },
              })),
          },
          degradeReason: null,
        }),
      };
      const real = new R3ProjectionDecisionService(
        reader as unknown as SeoProjectionReaderService,
        {
          seoProjectionReadV1: true,
          seoProjectionReadCanary: [`R3_CONSEILS@gamme:${PG_ALIAS}`],
        } as unknown as FeatureFlagsService,
      );
      built.projectionDecision.isTargeted.mockReturnValue(true);
      built.projectionDecision.decide.mockImplementation(
        (...args: Parameters<typeof real.decide>) => real.decide(...args),
      );
      built.projectionDecision.withdraw.mockImplementation(
        (...args: Parameters<typeof real.withdraw>) => real.withdraw(...args),
      );
      return built.service.getR3GuidePayload(PG_ALIAS);
    }

    const REQUIRED: Array<[string, string, string?]> = [
      ['function', 'Rôle.'],
      ['maintenance_interval', 'Intervalle.'],
      ['failure_symptoms', 'Symptômes.'],
    ];

    it('fiche complète : les onze blocs viennent de la fiche, aucun de l’ancien texte', async () => {
      const page = await render([...REQUIRED, ...FICHE], OLD);

      expect(page?.projectionMeta?.servedBodySource).toBe('projection');
      expect(page?.s1Sections.map((s) => s.title)).toEqual([
        'Rôle de la pièce',
        'Avant de remplacer',
      ]);
      expect(page?.bodySections.map((s) => s.sectionType)).toEqual([
        'S2',
        'S3',
        'S4_DEPOSE',
        'S4_REPOSE',
        'S6',
        'S5',
        'S_GARAGE',
        'S2_DIAG',
        'S7',
        'S8',
      ]);
      expect(JSON.stringify(page)).not.toMatch(/LEGACY_|Ancien titre/);
    });

    it.each([
      ['section obligatoire absente', REQUIRED.slice(1), OLD, undefined],
      [
        'ancienne section non couverte',
        [...REQUIRED, ...FICHE.filter(([s]) => s !== 'common_mistakes')],
        OLD,
        undefined,
      ],
      [
        'FAQ actuelle, même si la fiche en a une',
        [...REQUIRED, ...FICHE],
        [...OLD, 'S8'],
        undefined,
      ],
      [
        'pièces liées sans aucune page de gamme',
        [...REQUIRED, ...FICHE],
        OLD,
        '<ul><li><span data-gamme-link="unresolved"></span></li></ul>',
      ],
    ])(
      'fiche incomplète, %s : tout l’ancien texte, aucun bloc de la fiche',
      async (_, blocks, old, links) => {
        const page = await render(blocks, old, links);

        expect(page?.projectionMeta?.servedBodySource).toBe('legacy');
        expect(page?.projectionMeta?.fallbackReason).toMatch(
          /MAPPER_INCOMPLETE|BODY_REGRESSION/,
        );
        const served = [...page!.s1Sections, ...page!.bodySections];
        expect(served.map((s) => s.sectionType).sort()).toEqual(
          [...old].sort(),
        );
        expect(served.map((s) => s.title)).toEqual(
          served.map((s) => `Ancien titre ${s.sectionType}`),
        );
      },
    );
  });

  it('erreurs et alerte projetées : aucun niveau de sécurité, image S1 posée une seule fois', async () => {
    const { service, seoService, projectionDecision } = await buildService();
    seoService.getApprovedImages.mockResolvedValue([
      { sectionId: 'S1', src: '/s1.webp', alt: 'a', caption: null },
    ]);
    projectionDecision.isTargeted.mockReturnValue(true);
    projectionDecision.decide.mockResolvedValue(
      readyDecision(
        readySlots([
          ['before_replacement', '- Clé'],
          ['removal_procedure', '1. Déposer.'],
          ['common_mistakes', '- **Oubli** : fuite → contrôler'],
          ['safety_warnings', 'Risque de brûlure.'],
        ]),
      ),
    );

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(payload?.bodySections.map((s) => s.sectionType)).toContain('S5');
    expect(payload?.page).toMatchObject({
      difficulty: null,
      safetyLevel: null,
    });
    expect(payload?.s1Sections.map((s) => !!s.image)).toEqual([true, false]);
  });

  it('projection prête : HEAD et blocs hors corps identiques au legacy', async () => {
    const targeted = await buildService();
    targeted.seoService.getGammeConseil.mockResolvedValue(LEGACY_CONSEIL);
    targeted.seoService.getSeoBrief.mockResolvedValue({
      meta_title: 'Titre SEO',
      meta_description: 'Description SEO',
    });
    targeted.projectionDecision.isTargeted.mockReturnValue(true);
    targeted.projectionDecision.decide.mockResolvedValue(TARGETED_DECISION);
    const legacy = await buildService();
    legacy.seoService.getGammeConseil.mockResolvedValue(LEGACY_CONSEIL);
    legacy.seoService.getSeoBrief.mockResolvedValue({
      meta_title: 'Titre SEO',
      meta_description: 'Description SEO',
    });

    const p = (await targeted.service.getR3GuidePayload(PG_ALIAS))!;
    const l = (await legacy.service.getR3GuidePayload(PG_ALIAS))!;

    const head = (x: typeof p) => ({
      pg_alias: x.page.pg_alias,
      pg_id: x.page.pg_id,
      title: x.page.title,
      metaTitle: x.page.metaTitle,
      metaDescription: x.page.metaDescription,
      excerpt: x.page.excerpt,
      keywords: x.page.keywords,
      publishedAt: x.page.publishedAt,
      updatedAt: x.page.updatedAt,
      featuredImage: x.page.featuredImage,
      tags: x.page.tags,
      cta_link: x.page.cta_link,
      cta_anchor: x.page.cta_anchor,
      buyingGuideHref: x.page.buyingGuideHref,
    });
    expect(head(p)).toEqual(head(l));
    expect(p.page.metaTitle).toBe('Titre SEO');
    expect([p.related, p.vehicles, p.seoSwitches, p.adjacent]).toEqual([
      l.related,
      l.vehicles,
      l.seoSwitches,
      l.adjacent,
    ]);
  });

  it('aucun niveau de difficulté, de durée ou de sécurité n’est déduit des sections', async () => {
    const { service, seoService } = await buildService();
    seoService.getGammeConseil.mockResolvedValue([
      ...LEGACY_CONSEIL,
      ...['S4_DEPOSE', 'S5'].map((sectionType) => ({
        ...LEGACY_CONSEIL[1],
        sectionType,
        content: `<ol><li>Étape une</li><li>Étape deux</li></ol>`,
      })),
    ]);
    const payload = await service.getR3GuidePayload(PG_ALIAS);
    expect(payload?.bodySections.map((s) => s.sectionType)).toEqual(
      expect.arrayContaining(['S4_DEPOSE', 'S5']),
    );
    expect(payload?.page).toMatchObject({
      difficulty: null,
      durationMin: null,
      safetyLevel: null,
    });
  });

  it('projection prête : images et temps de lecture calculés sur le corps projeté', async () => {
    const { service, seoService, projectionDecision } = await buildService();
    seoService.getApprovedImages.mockResolvedValue([
      {
        sectionId: 'S1',
        src: '/s1.webp',
        alt: 'a',
        caption: null,
        aspectRatio: '4:3',
      },
      {
        sectionId: 'S2',
        src: '/s2.webp',
        alt: 'b',
        caption: 'c',
        aspectRatio: '16:9',
      },
    ]);
    projectionDecision.isTargeted.mockReturnValue(true);
    projectionDecision.decide.mockResolvedValue(TARGETED_DECISION);

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(payload?.s1Sections[0].image).toEqual({
      src: '/s1.webp',
      alt: 'a',
      caption: undefined,
      aspectRatio: '4:3',
      loading: 'eager',
    });
    expect(payload?.bodySections[0].image?.loading).toBe('lazy');

    // Avec une photo en haut de page, celle du bloc Rôle attend son tour.
    const images = await seoService.getApprovedImages.mock.results[0].value;
    seoService.getApprovedImages.mockResolvedValue([
      { ...images[0], sectionId: 'HERO', src: '/haut.webp' },
      ...images,
    ]);
    const withHero = await service.getR3GuidePayload(PG_ALIAS);
    expect(withHero?.s1Sections[0].image).toMatchObject({
      src: '/s1.webp',
      loading: 'lazy',
    });

    // Changer la section d'une ligne suffit à déplacer sa photo.
    seoService.getApprovedImages.mockResolvedValue([
      { ...images[0], sectionId: 'S2' },
    ]);
    const moved = await service.getR3GuidePayload(PG_ALIAS);
    expect(moved?.s1Sections[0].image).toBeUndefined();
    expect(moved?.bodySections[0].image?.src).toBe('/s1.webp');
    expect(payload?.page.readingTime).toBe(1);
    // Aucune procédure projetée : ni difficulté ni durée déduites.
    expect(payload?.page.difficulty).toBeNull();
    expect(payload?.page.durationMin).toBeNull();
  });

  it("photo du haut à mention d'IA : affichée avec sa mention, jamais image de partage", async () => {
    const haut = {
      sectionId: 'HERO',
      src: '/haut.webp',
      alt: 'a',
      caption: null,
      aspectRatio: '16:9',
    };
    const partage = { ...haut, sectionId: 'META', src: '/partage.webp' };
    const catalogue = '/img/uploads/catalogue.webp';
    const page = async (...images: object[]) => {
      const { service, seoService, dataService } = await buildService();
      seoService.getApprovedImages.mockResolvedValue(images);
      dataService.getArticleByGamme.mockResolvedValue({
        article: { ...articleStub, featuredImage: catalogue },
        gammeData: gammeDataStub,
      });
      return (await service.getR3GuidePayload(PG_ALIAS))!.page;
    };

    const ia = await page({ ...haut, aiMention: 'generee' });
    expect(ia.heroImage).toMatchObject({
      src: '/haut.webp',
      aiMention: 'generee',
    });
    expect(ia.featuredImage).toBe(catalogue);

    expect(
      (await page(haut, { ...partage, aiMention: 'modifiee' })).featuredImage,
    ).toBe('/haut.webp');
    expect((await page(haut, partage)).featuredImage).toBe('/partage.webp');

    // Même fichier revenu par l'emplacement de partage, puis par l'image de l'article.
    const marquee = { ...haut, aiMention: 'generee' };
    expect(
      (await page(marquee, { ...partage, src: '/haut.webp?v=2' }))
        .featuredImage,
    ).toBe(catalogue);
    expect(
      (
        await page({
          ...marquee,
          src: 'https://a.test/storage/v1/object/public/uploads/catalogue.webp',
        })
      ).featuredImage,
    ).toBeNull();
  });

  it('projection prête : la règle des liens guides (ADR-103 D5) s’applique au contenu projeté', async () => {
    const { service, guideLinkPolicy, projectionDecision } =
      await buildService();
    guideLinkPolicy.getSnapshot.mockResolvedValue(
      guideLinkSnapshot(
        true,
        [PG_ALIAS, 'maitre-cylindre'],
        [PG_ALIAS, 'maitre-cylindre'],
      ),
    );
    projectionDecision.isTargeted.mockReturnValue(true);
    projectionDecision.decide.mockResolvedValue(
      readyDecision(
        readySlots([
          [
            'faq',
            'Voir [le guide](/blog-pieces-auto/guide-achat/maitre-cylindre).',
          ],
        ]),
      ),
    );

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    const faq = payload?.bodySections.find((s) => s.sectionType === 'S8');
    expect(faq?.html).toBe(
      '<p>Voir <a href="/blog-pieces-auto/conseils/maitre-cylindre">le guide</a>.</p>',
    );
  });

  it('canary ciblée + repli : projectionMeta expose la cause, BODY legacy servi', async () => {
    const { service, projectionDecision } = await buildService();
    projectionDecision.isTargeted.mockReturnValue(true);
    projectionDecision.decide.mockResolvedValue({
      ...TARGETED_DECISION,
      projectionStatus: 'FALLBACK',
      servedBodySource: 'legacy',
      fallbackReason: 'PROJECTION_ABSENT',
      mappedCount: 0,
      slots: null,
    });

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(payload?.projectionMeta?.projectionStatus).toBe('FALLBACK');
    expect(payload?.projectionMeta?.servedBodySource).toBe('legacy');
    expect(payload?.projectionMeta?.fallbackReason).toBe('PROJECTION_ABSENT');

    // BODY legacy COMPLET : hors projectionMeta, le payload est identique à celui servi
    // hors canary. Aucune fusion partielle possible.
    const legacy = await (
      await buildService()
    ).service.getR3GuidePayload(PG_ALIAS);
    const { projectionMeta: _meta, ...targetedBody } = payload!;
    expect(targetedBody).toEqual(legacy);
  });

  it('canary ciblée : un article introuvable reste 404 (null), sans appeler decide()', async () => {
    const { service, dataService, projectionDecision } = await buildService();
    projectionDecision.isTargeted.mockReturnValue(true);
    dataService.getArticleByGamme.mockResolvedValueOnce({
      article: null,
      gammeData: null,
    });

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(payload).toBeNull();
    expect(projectionDecision.decide).not.toHaveBeenCalled();
  });
});

/**
 * Sections META des pages conseils (2026-09-11).
 *
 * Défaut confirmé en production : un H2 « Meta SEO » suivi du JSON brut
 * (meta_title, gate_report…) rendu dans le corps de 4 des 5 pages auditées.
 * Contrat servi = liste de liens (MetaLinksSection « Pour aller plus loin »).
 * Contenus ci-dessous = extraits réels de `__seo_gamme_conseil` (lecture seule).
 */
describe('R3GuideService — sections META servies seulement si conformes au contrat « liens »', () => {
  const body = {
    title: 'Quand changer la pièce',
    content: '<p>Contenu du guide sur plusieurs mots utiles au lecteur.</p>',
    sectionType: 'S2',
    order: 2,
    qualityScore: null,
    sources: [],
  };
  const meta = (title: string, content: string) => ({
    title,
    content,
    sectionType: 'META',
    order: 99,
    qualityScore: null,
    sources: [],
  });

  // pg 10 — objet JSON de métadonnées (132 sections de cette forme)
  const JSON_META = meta(
    'Meta SEO',
    '{"meta_title":"Courroie Accessoire : Guide Remplacement | AutoMecanik","meta_description":"Sifflement moteur ou courroie fissurée ? Découvrez quand changer la courroie d\'accessoire, comment la remplacer et choisir le bon modèle sur AutoMecanik."}',
  );
  // pg 105 — balises <meta> (49 sections ; extrait des 260 premiers caractères)
  const META_TAG = meta(
    'Ampoule feu clignotant : quand changer',
    '<meta name="title" content="Ampoule feu clignotant : quand changer et comment choisir" /><meta name="description" content="Clignotant en hyperfrequence, inactif d\'un côté ou voyant anormal : reconnaissez une ampoule de clignotant défaillante et sélectionnez la',
  );
  // pg 112 — meta description en texte brut (32 sections)
  const PLAIN_META = meta(
    'Ampoule éclaireur de plaque : quand changer ?',
    "Plaque d'immatriculation non éclairée, éclairage clignotant ou refus au contrôle technique ? Identifiez et remplacez l'ampoule feu éclaireur de plaque.",
  );
  // pg 1145 — liste de liens (6 sections conformes)
  const LINKS_META = meta(
    'Consulter nos articles sur les vannes EGR :',
    '- <b><a href="/blog/articles/changer-une-vanne-egr-renault-scenic-2-1-9-dci-19.html">Changer une vanne EGR Renault Scénic 2 1.9 DCI</a></b>.<br>- <a href="/blog/articles/vanne-egr-renault-clio-2-1-5-dci-175.html"><b>Vanne EGR Renault Clio 2 1.5 DCI</b></a>.',
  );

  it('ne sert que la liste de liens ; JSON, <meta>, texte brut et vide sont écartés et journalisés', async () => {
    const { service, seoService } = await buildService();
    seoService.getGammeConseil.mockResolvedValue([
      body,
      JSON_META,
      META_TAG,
      PLAIN_META,
      LINKS_META,
      meta('Vide', '   '),
    ]);
    const warn = jest.spyOn((service as any).logger, 'warn');

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(payload?.page.sourceType).toBe('conseil');
    expect(payload?.bodySections).toHaveLength(1);
    expect(payload?.metaSections).toHaveLength(1);
    expect(payload?.metaSections[0].title).toBe(LINKS_META.title);
    expect(payload?.metaSections[0].html).toBe(LINKS_META.content);
    expect(warn).toHaveBeenCalledWith(
      `[r3-meta] pg_id=${PG_ID} sections META non servies=4 motifs=json,meta_tag,no_link,empty`,
    );
  });

  it('conformité évaluée après résolution des jetons #LinkGamme_n# en liens', async () => {
    const { service, seoService, internalLinkingService } =
      await buildService();
    internalLinkingService.processLinkGamme.mockImplementation(
      async (s: string) =>
        s.replace(
          '#LinkGamme_402#',
          '<a href="/pieces/plaquette-de-frein-402.html">plaquettes de frein</a>',
        ),
    );
    seoService.getGammeConseil.mockResolvedValue([
      body,
      meta('Pour aller plus loin', 'Voir aussi nos #LinkGamme_402#.'),
    ]);

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(payload?.metaSections).toHaveLength(1);
    expect(payload?.metaSections[0].html).toContain(
      '<a href="/pieces/plaquette-de-frein-402.html">',
    );
  });

  it('liens de gamme sans identifiant résolus avant les jetons #LinkGamme_n#', async () => {
    const { service, seoService, internalLinkingService } =
      await buildService();
    const calls: string[] = [];
    internalLinkingService.resolveGammeAliasLinks.mockImplementation(
      async (s: string) => {
        calls.push('resolve');
        return s.replace(
          'href="/pieces/batterie"',
          'href="/pieces/batterie-1.html"',
        );
      },
    );
    internalLinkingService.processLinkGamme.mockImplementation(
      async (s: string) => {
        calls.push('tokens');
        return s;
      },
    );
    seoService.getGammeConseil.mockResolvedValue([
      {
        ...body,
        sectionType: 'S7',
        content: '<b><a href="/pieces/batterie">batterie</a></b>',
      },
    ]);

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(calls).toEqual(['resolve', 'tokens']);
    expect(payload?.bodySections[0].html).toBe(
      '<b><a href="/pieces/batterie-1.html">batterie</a></b>',
    );
  });

  it('résolution des liens de gamme en échec : le guide échoue, rien n’est mis en cache', async () => {
    const { service, seoService, internalLinkingService, cache } =
      await buildService();
    const setSpy = jest.spyOn(cache, 'set');
    internalLinkingService.resolveGammeAliasLinks.mockRejectedValueOnce(
      new Error('lecture en échec'),
    );
    seoService.getGammeConseil.mockResolvedValue([body]);

    await expect(service.getR3GuidePayload(PG_ALIAS)).rejects.toThrow(
      'lecture en échec',
    );
    expect(setSpy).not.toHaveBeenCalled();

    // La panne passée, le guide est calculé puis mis en cache.
    const payload = await service.getR3GuidePayload(PG_ALIAS);
    expect(payload?.bodySections).toHaveLength(1);
    expect(setSpy).toHaveBeenCalledTimes(1);
  });

  it('une section META écartée ne compte pas dans le temps de lecture', async () => {
    const longJson = meta(
      'Meta SEO',
      JSON.stringify({ meta_description: 'mot '.repeat(3000).trim() }),
    );
    const without = await buildService();
    without.seoService.getGammeConseil.mockResolvedValue([body]);
    const withJson = await buildService();
    withJson.seoService.getGammeConseil.mockResolvedValue([body, longJson]);

    const a = await without.service.getR3GuidePayload(PG_ALIAS);
    const b = await withJson.service.getR3GuidePayload(PG_ALIAS);

    expect(b?.metaSections).toEqual([]);
    expect(b?.page.readingTime).toBe(a?.page.readingTime);
  });

  it('aucune section écartée : aucun journal', async () => {
    const { service, seoService } = await buildService();
    seoService.getGammeConseil.mockResolvedValue([body, LINKS_META]);
    const warn = jest.spyOn((service as any).logger, 'warn');

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(payload?.metaSections).toHaveLength(1);
    expect(warn).not.toHaveBeenCalledWith(expect.stringContaining('[r3-meta]'));
  });

  it('payload filtré mis en cache sous la clé courante, pas sous la précédente', async () => {
    const { service, cache, seoService } = await buildService();
    seoService.getGammeConseil.mockResolvedValue([body, JSON_META]);

    await service.getR3GuidePayload(PG_ALIAS);

    const cached = await cache.get<{ metaSections: unknown[] }>(
      `r3-guide:v5:r6c0:${PG_ALIAS}`,
    );
    expect(cached?.metaSections).toEqual([]);
    expect(await cache.get(`r3-guide:v3:r6c0:${PG_ALIAS}`)).toBeNull();
  });
});

/**
 * Liens vers les guides d'achat sur la page conseils (ADR-103 D5, vault).
 * Mesure du 2026-10-01 : 56 sections S3 sur 73 pages conseils lient le guide de
 * leur propre gamme — drapeau allumé, ce lien reviendrait par 301 sur la page.
 */
describe("R3GuideService — liens vers les guides d'achat (ADR-103 D5)", () => {
  const GUIDE = (a: string) => `/blog-pieces-auto/guide-achat/${a}`;
  const CONSEILS = (a: string) => `/blog-pieces-auto/conseils/${a}`;
  const section = (sectionType: string, content: string) => ({
    title: `Section ${sectionType}`,
    content,
    sectionType,
    order: 3,
    qualityScore: null,
    sources: [],
  });
  const S3_OWN_GUIDE = section(
    'S3',
    `<p>Pour bien choisir, lisez <a href="${GUIDE(PG_ALIAS)}">notre guide d'achat</a>.</p>`,
  );
  const S2_OTHER_GUIDE = section(
    'S2',
    `<p>Voir aussi <a href="${GUIDE('maitre-cylindre')}">le guide du maître-cylindre</a>.</p>`,
  );
  const META_OWN_GUIDE_ONLY = section(
    'META',
    `<a href="${GUIDE(PG_ALIAS)}">Guide d'achat</a>`,
  );

  it('drapeau éteint, guide publié : encart vers le guide, contenu inchangé', async () => {
    const { service, seoService } = await buildService();
    seoService.getGammeConseil.mockResolvedValue([S3_OWN_GUIDE]);

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(payload?.page.buyingGuideHref).toBe(GUIDE(PG_ALIAS));
    expect(payload?.bodySections[0].html).toBe(S3_OWN_GUIDE.content);
  });

  it('drapeau éteint, guide non publié : pas d’encart, lien du contenu déplié', async () => {
    const { service, seoService, guideLinkPolicy } = await buildService();
    guideLinkPolicy.getSnapshot.mockResolvedValue(guideLinkSnapshot(false, []));
    seoService.getGammeConseil.mockResolvedValue([S3_OWN_GUIDE]);

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(payload?.page.buyingGuideHref).toBeNull();
    expect(payload?.bodySections[0].html).toBe(
      "<p>Pour bien choisir, lisez notre guide d'achat.</p>",
    );
  });

  it('drapeau allumé : pas d’encart, lien vers son propre guide déplié, autre guide → conseils', async () => {
    const { service, seoService, guideLinkPolicy } = await buildService();
    guideLinkPolicy.cacheKeySegment.mockReturnValue('r6c1');
    guideLinkPolicy.getSnapshot.mockResolvedValue(
      guideLinkSnapshot(
        true,
        [PG_ALIAS, 'maitre-cylindre'],
        [PG_ALIAS, 'maitre-cylindre'],
      ),
    );
    seoService.getGammeConseil.mockResolvedValue([
      S2_OTHER_GUIDE,
      S3_OWN_GUIDE,
    ]);

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(payload?.page.buyingGuideHref).toBeNull();
    const html = payload!.bodySections.map((s) => s.html).join('\n');
    expect(html).not.toContain('/guide-achat/');
    expect(html).toContain(`<a href="${CONSEILS('maitre-cylindre')}">`);
    expect(html).toContain("lisez notre guide d'achat.");
  });

  it('drapeau allumé : une section META dont le seul lien est retiré n’est plus servie', async () => {
    const { service, seoService, guideLinkPolicy } = await buildService();
    guideLinkPolicy.getSnapshot.mockResolvedValue(guideLinkSnapshot(true));
    seoService.getGammeConseil.mockResolvedValue([
      S3_OWN_GUIDE,
      META_OWN_GUIDE_ONLY,
    ]);
    const warn = jest.spyOn((service as any).logger, 'warn');

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(payload?.metaSections).toEqual([]);
    expect(warn).toHaveBeenCalledWith(
      `[r3-meta] pg_id=${PG_ID} sections META non servies=1 motifs=no_link`,
    );
  });

  it('la clé de cache porte le drapeau : une bascule ne sert pas le payload de l’autre règle', async () => {
    const { service, cache, dataService, guideLinkPolicy } =
      await buildService();

    await service.getR3GuidePayload(PG_ALIAS);
    expect(await cache.get(`r3-guide:v5:r6c0:${PG_ALIAS}`)).not.toBeNull();

    guideLinkPolicy.cacheKeySegment.mockReturnValue('r6c1');
    guideLinkPolicy.getSnapshot.mockResolvedValue(guideLinkSnapshot(true));
    const flipped = await service.getR3GuidePayload(PG_ALIAS);

    expect(dataService.getArticleByGamme).toHaveBeenCalledTimes(2);
    expect(flipped?.page.buyingGuideHref).toBeNull();
    expect(await cache.get(`r3-guide:v5:r6c1:${PG_ALIAS}`)).not.toBeNull();
  });

  it('un événement article invalide la clé des deux règles', async () => {
    const { service, cache } = await buildService();
    await cache.set(`r3-guide:v5:r6c0:${PG_ALIAS}`, { x: 1 }, 60);
    await cache.set(`r3-guide:v5:r6c1:${PG_ALIAS}`, { x: 1 }, 60);

    await service.onArticleChanged({ pg_alias: PG_ALIAS });

    expect(await cache.get(`r3-guide:v5:r6c0:${PG_ALIAS}`)).toBeNull();
    expect(await cache.get(`r3-guide:v5:r6c1:${PG_ALIAS}`)).toBeNull();
  });
});

/**
 * Liens vers les pages R4 de la consolidation R4 → R3 (mandat ER) : drapeau
 * allumé, un lien vers une page R4 redirigée vise sa page conseils, et disparaît
 * (texte gardé) sur cette page conseils elle-même.
 */
describe('R3GuideService — liens vers les pages R4 redirigées (mandat ER)', () => {
  const REF = (s: string) => `/reference-auto/${s}`;
  const CONSEILS = (a: string) => `/blog-pieces-auto/conseils/${a}`;
  const S2 = {
    title: 'Section S2',
    content: `<p>Voir <a href="${REF(PG_ALIAS)}">la définition</a>, <a href="${REF('thermostat')}">le thermostat</a> et <a href="${REF('alternateur')}">l'alternateur</a>.</p>`,
    sectionType: 'S2',
    order: 3,
    qualityScore: null,
    sources: [],
  };
  const r4On = () => ({
    enabled: true,
    redirects: new Map([
      [PG_ALIAS, CONSEILS(PG_ALIAS)],
      ['thermostat', CONSEILS('thermostat')],
    ]),
    degraded: false,
  });

  it('drapeau éteint : contenu et clé de cache inchangés', async () => {
    const { service, seoService, cache } = await buildService();
    seoService.getGammeConseil.mockResolvedValue([S2]);

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(payload?.bodySections[0].html).toBe(S2.content);
    expect(await cache.get(`r3-guide:v5:r6c0:${PG_ALIAS}`)).not.toBeNull();
  });

  it('drapeau allumé : lien vers sa propre page R4 déplié, autre page redirigée → conseils, page non redirigée gardée', async () => {
    const { service, seoService, r4Consolidation, cache } =
      await buildService();
    r4Consolidation.cacheKeySegment.mockImplementation(
      (base: string) => `${base}.r4c1`,
    );
    r4Consolidation.getSnapshot.mockResolvedValue(r4On());
    seoService.getGammeConseil.mockResolvedValue([S2]);

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(payload?.bodySections[0].html).toBe(
      `<p>Voir la définition, <a href="${CONSEILS('thermostat')}">le thermostat</a> et <a href="${REF('alternateur')}">l'alternateur</a>.</p>`,
    );
    expect(await cache.get(`r3-guide:v5:r6c0.r4c1:${PG_ALIAS}`)).not.toBeNull();
    expect(await cache.get(`r3-guide:v5:r6c0:${PG_ALIAS}`)).toBeNull();
  });

  it('drapeau allumé, garde en panne : page servie sans redirection de lien, rien en cache sous .r4c1', async () => {
    const { service, seoService, r4Consolidation, cache } =
      await buildService();
    r4Consolidation.cacheKeySegment.mockImplementation(
      (base: string) => `${base}.r4c1`,
    );
    r4Consolidation.getSnapshot.mockResolvedValue({
      enabled: true,
      redirects: new Map(),
      degraded: true,
    });
    seoService.getGammeConseil.mockResolvedValue([S2]);

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(payload?.bodySections[0].html).toBe(S2.content);
    expect(await cache.get(`r3-guide:v5:r6c0.r4c1:${PG_ALIAS}`)).toBeNull();
    expect(await cache.get(`r3-guide:v5:r6c0:${PG_ALIAS}`)).toBeNull();
  });

  it('un événement article invalide aussi les clés drapeau R4 allumé', async () => {
    const { service, cache } = await buildService();
    for (const seg of ['r6c0', 'r6c1', 'r6c0.r4c1', 'r6c1.r4c1']) {
      await cache.set(`r3-guide:v5:${seg}:${PG_ALIAS}`, { x: 1 }, 60);
    }

    await service.onArticleChanged({ pg_alias: PG_ALIAS });

    for (const seg of ['r6c0', 'r6c1', 'r6c0.r4c1', 'r6c1.r4c1']) {
      expect(await cache.get(`r3-guide:v5:${seg}:${PG_ALIAS}`)).toBeNull();
    }
  });

  it('plusieurs photos sur une section : la première en grand, les autres à la suite', async () => {
    const premiere = async (images: object[]) => {
      const { service, seoService } = await buildService();
      seoService.getGammeConseil.mockResolvedValue([S2]);
      seoService.getApprovedImages.mockResolvedValue(images);
      const payload = await service.getR3GuidePayload(PG_ALIAS);
      return payload && { ...payload.bodySections[0], page: payload.page };
    };
    const sans = await premiere([]);
    expect(sans?.sectionType).toBe('S2');
    expect(sans).not.toHaveProperty('image');
    const [a, b, c] = ['/a.webp', '/b.webp', '/c.webp'].map((src) => ({
      sectionId: 'S2',
      src,
      alt: src,
      caption: null,
      credits: [
        {
          auteur: src,
          source: `https://exemple.test${src}`,
          licence: 'CC BY',
          lien_licence: 'https://exemple.test/licence',
          retouchee: true,
        },
      ],
    }));

    const one = await premiere([a]);
    expect(one?.image?.src).toBe('/a.webp');
    expect(one).not.toHaveProperty('moreImages');
    // Le numéro d'étape accompagne sa photo ; sans numéro, rien n'est ajouté.
    expect(one?.image).not.toHaveProperty('step');
    expect((await premiere([{ ...a, step: 7 }]))?.image?.step).toBe(7);
    const three = await premiere([a, b, c]);
    expect(three?.image?.src).toBe('/a.webp');
    expect(three?.page.hasImageCredits).toBe(true);
    expect(sans?.page.hasImageCredits).toBe(false);
    expect(three?.moreImages?.map((i) => i.src)).toEqual([
      '/b.webp',
      '/c.webp',
    ]);
  });

  it('photo du haut et image de partage : deux emplacements, partage inchangé sans eux', async () => {
    const page = async (images: object[]) => {
      const { service, seoService } = await buildService();
      seoService.getApprovedImages.mockResolvedValue(images);
      return (await service.getR3GuidePayload(PG_ALIAS))?.page;
    };
    const hero = { sectionId: 'HERO', src: '/h.webp', alt: 'a', caption: null };
    const share = {
      sectionId: 'META',
      src: '/og.webp',
      alt: '',
      caption: null,
    };

    expect((await page([]))?.heroImage).toBeNull();
    expect(await page([hero])).toMatchObject({
      featuredImage: '/h.webp',
      heroImage: { src: '/h.webp', alt: 'a' },
    });
    const credit = {
      auteur: 'Auteur',
      source: 'https://exemple.test/photo',
      licence: 'CC BY',
      lien_licence: 'https://exemple.test/licence',
      retouchee: true,
    };
    // L'image de partage n'est pas dans la page : elle n'y demande pas de crédit.
    const partage = await page([
      { ...hero, credits: [] },
      { ...share, credits: [credit] },
    ]);
    expect(partage?.hasImageCredits).toBe(false);
    const haut = await page([{ ...hero, credits: [credit] }]);
    expect(haut?.hasImageCredits).toBe(true);
    // Aucun nom d'auteur dans ce que la page reçoit.
    expect(JSON.stringify(haut)).not.toContain('Auteur');
    expect(await page([hero, share])).toMatchObject({
      featuredImage: '/og.webp',
      heroImage: { src: '/h.webp', alt: 'a' },
    });
  });
});

/**
 * Le texte servi est celui de la base. Jusqu'au 31 déc. 2026, le rendu effaçait
 * dix-huit expressions et les mots répétés, jusque dans les consignes de sécurité.
 */
describe('R3GuideService — aucun mot effacé au rendu', () => {
  /** Le vrai BlogSeoService, sur une lecture simulée de __seo_gamme_conseil. */
  const readFromBase = (content: string) => {
    const query: Record<string, unknown> = {};
    for (const step of ['select', 'eq', 'order']) query[step] = () => query;
    query.then = (next: (value: unknown) => unknown) =>
      next({
        data: [
          {
            sgc_title: 'Vérification finale',
            sgc_content: content,
            sgc_section_type: 'S6',
            sgc_order: 70,
            sgc_quality_score: 85,
            sgc_sources: null,
          },
        ],
        error: null,
      });
    return new BlogSeoService(
      { client: { from: () => query } } as never,
      {} as never,
    ).getGammeConseil(PG_ID);
  };

  it.each([
    [
      'servo-frein',
      "La pédale doit s'enfoncer légèrement : ce mouvement seul ne garantit ni le bon fonctionnement ni l'étanchéité du système.",
    ],
    [
      "butée d'embrayage",
      'Passez les vitesses moteur tournant pour confirmer le bon fonctionnement avant de rouler.',
    ],
    [
      'FAP',
      'Changez systématiquement les joints et les colliers de serrage, même si les anciens semblent en bon état.',
    ],
    [
      'kit de distribution',
      'On retire la courroie et les galets, puis on monte les pièces neuves et on contrôle le calage.',
    ],
    [
      'joint de culasse',
      "Faire faire en atelier un test au réactif CO2 au vase d'expansion avant de planifier le remplacement.",
    ],
    [
      'ballast xénon',
      "N'attendez pas pour diagnostiquer : les clignotements répétés endommagent rapidement le ballast neuf.",
    ],
    [
      'soufflet de cardan',
      'Pas obligatoirement, mais il est conseillé de vérifier les quatre soufflets pour garantir la sécurité.',
    ],
  ])('%s : la phrase de la base est servie entière', async (_, sentence) => {
    const content = `<p>${sentence}</p>`;
    const { service, seoService } = await buildService();
    seoService.getGammeConseil.mockResolvedValue(await readFromBase(content));

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(payload?.bodySections.map((s) => s.html)).toEqual([content]);
  });

  it("article sans conseils : texte de l'article servi entier", async () => {
    const { service, dataService } = await buildService();
    const content = '<p>Faire faire le test, puis on contrôle le calage.</p>';
    dataService.getArticleByGamme.mockResolvedValue({
      article: {
        ...articleStub,
        sections: [{ level: 2, title: 'Contrôle', content, anchor: 'c' }],
      },
      gammeData: gammeDataStub,
    });

    const payload = await service.getR3GuidePayload(PG_ALIAS);

    expect(payload?.bodySections.map((s) => s.html)).toEqual([content]);
  });
});
