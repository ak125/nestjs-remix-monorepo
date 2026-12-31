import { GammeRestRpcV2Controller } from '../../src/modules/gamme-rest/gamme-rest-rpc-v2.controller';
import { ReferenceService } from '../../src/modules/seo/services/reference.service';
import { R1RelatedResourcesService } from '../../src/modules/gamme-rest/services/r1-related-resources.service';
import { GammeResponseBuilderService } from '../../src/modules/gamme-rest/services/gamme-response-builder.service';
import { BuyingGuideDataService } from '../../src/modules/gamme-rest/services/buying-guide-data.service';
import { SeoTitleEngineService } from '../../src/modules/seo/services/seo-title-engine.service';
import { R4_CONSOLIDATION_OFF } from '../../src/modules/seo/services/r4-consolidation-policy.service';

/** Drapeau R4 éteint (mandat ER) : aucun lien ne change. */
const r4ConsolidationOff = {
  getSnapshot: jest.fn(async () => R4_CONSOLIDATION_OFF),
} as any;

// Résolveur des liens conseils du texte R1 : passe-plat ici, couvert par
// internal-linking.service.conseils-links.test.ts.
const internalLinking = {
  resolveConseilsLinks: jest.fn(async (html: string) => html),
  resolveGammeAliasLinks: jest.fn(async (html: string) => html),
} as any;

describe('GammeResponseBuilderService buying guide fallback', () => {
  const makeBaseRpcPayload = () => ({
    pageData: {
      pg_name: 'Disque de frein',
      pg_name_meta: 'Disque de frein',
      pg_alias: 'disque-de-frein',
      pg_relfollow: '1',
      pg_level: '1',
      pg_img: null,
      pg_wall: null,
    },
    aggregatedData: {
      seo: null,
      conseils: [],
      informations: [],
      equipementiers: [],
      blog: null,
      catalogue_famille: [],
      famille_info: {
        mf_id: 1,
        mf_name: 'Freinage',
        mf_pic: 'freinage.svg',
      },
      motorisations_enriched: [],
      seo_fragments_1: [],
      seo_fragments_2: [],
      cgc_level_stats: {
        level_1: 0,
        level_2: 0,
        level_3: 0,
        level_5: 0,
        total: 0,
      },
      motorisations_blog: [],
      seo_validation: {
        family_count: 1,
        gamme_count: 1,
      },
    },
    timings: {
      rpcTime: 11,
    },
  });

  const makeTransformerMock = () =>
    ({
      contentCleaner: jest.fn((value) => String(value || '')),
      generateDefaultSeo: jest.fn(() => ({
        title: 'Titre défaut',
        description: 'Description défaut',
        keywords: 'mots-clés',
        h1: 'H1 par défaut',
        content: 'Contenu SEO par défaut',
      })),
      processConseils: jest.fn(() => []),
      processInformations: jest.fn(() => []),
      processCatalogueFamille: jest.fn(() => []),
      processEquipementiers: jest.fn(() => []),
      cleanSeoText: jest.fn((value) => String(value || '')),
    }) as any;

  const makeRpcServiceMock = () =>
    ({
      getPageDataRpcV2: jest.fn(async () => makeBaseRpcPayload()),
      getSeoFragmentsByTypeId: jest.fn(() => ({
        fragment1: '',
        fragment2: '',
      })),
      getTechnicalCodesByTypeIds: jest.fn(async () => []),
      getGammeThumbnails: jest.fn(async () => new Map()),
      getPageBrands: jest.fn(async () => []),
    }) as any;

  const makeAutoGuide = () => ({
    id: 479,
    pgId: '479',
    inputs: {
      vehicle: 'Identifier via VIN',
      position: 'Avant',
      dimensionsOrReference: 'Diametre et epaisseur',
      discType: 'Ventile',
      constraints: ['Jante', 'Etrier'],
    },
    decisionTree: [
      {
        id: 'vehicle',
        question: 'Vehicule identifie ?',
        options: [{ label: 'Oui', outcome: 'continue' }],
      },
    ],
    compatibilityRules: [
      'Verifier la compatibilite exacte avec le vehicule.',
      "Verifier les dimensions et la reference d'origine.",
      'Valider les contraintes de montage avant commande.',
    ],
    antiMistakes: ['Toujours verifier la reference avant achat.'],
    selectionCriteria: [
      {
        key: 'diameter',
        label: 'Diametre',
        guidance: 'Respecter la cote constructeur.',
        priority: 'required',
      },
      {
        key: 'thickness',
        label: 'Epaisseur',
        guidance: "Respecter l'epaisseur nominale.",
        priority: 'required',
      },
      {
        key: 'type',
        label: 'Type',
        guidance: "Respecter la monte d'origine.",
        priority: 'required',
      },
    ],
    useCases: [
      { id: 'city', label: 'Ville', recommendation: 'Usage quotidien.' },
      { id: 'road', label: 'Route', recommendation: 'Usage polyvalent.' },
      { id: 'mountain', label: 'Montagne', recommendation: 'Usage thermique.' },
    ],
    pairing: {
      required: [],
      recommended: [],
      checks: [],
    },
    output: {
      selectedSpec: 'Spec disque compatible',
      pairingAdvice: ['Changer par paire'],
      warnings: ['Verifier cotes avant commande'],
    },
    faq: [
      { question: 'Q1', answer: 'A1' },
      { question: 'Q2', answer: 'A2' },
      { question: 'Q3', answer: 'A3' },
    ],
    symptoms: [],
    trustArguments: [],
    quality: {
      score: 95,
      flags: [],
      version: 'GammeBuyingGuide.v1' as const,
      source: 'manual://automecanik/template#pg=479',
      verified: true,
    },
  });

  it('utilise le fallback auto quand aucun contrat guide n est disponible', async () => {
    const transformer = makeTransformerMock();
    const rpcService = makeRpcServiceMock();
    const autoGuide = makeAutoGuide();
    const buyingGuideService = {
      getBuyingGuideContractV1: jest.fn(async () => null),
      toBuyingGuideV1: jest.fn(),
      passesBuyingGuideAntiWikiGate: jest.fn(() => ({
        ok: false,
        reasons: ['MISSING_GUIDE'],
      })),
      buildAutoBuyingGuideV1: jest.fn(() => autoGuide),
    } as any;

    const referenceService = {
      getByPgId: jest.fn().mockResolvedValue(null),
    } as any;
    const seoTitleEngine = {
      resolve: jest.fn(() => ({
        title: 'Test Title',
        description: 'Test Desc',
        keywords: '',
        h1: 'H1',
        content: '',
      })),
    } as any;

    const relatedResources = {
      getRelatedResources: jest.fn(() =>
        Promise.resolve({ links: [], blocks: [] }),
      ),
    } as any;
    const chainOrchestrator = { run: jest.fn() } as any;
    const chainFlags = { mode: jest.fn(() => 'off') } as any;
    const guideLinkPolicy = {
      getSnapshot: jest.fn(async () => ({
        consolidationEnabled: false,
        publishedGuideAliases: new Set<string>(),
        conseilsAliases: new Set<string>(),
      })),
    } as any;
    const service = new GammeResponseBuilderService(
      transformer,
      rpcService,
      buyingGuideService,
      referenceService,
      seoTitleEngine,
      relatedResources,
      chainOrchestrator,
      chainFlags,
      guideLinkPolicy,
      internalLinking,
      r4ConsolidationOff,
    );

    const result = await service.buildRpcV2Response('479');

    expect(buyingGuideService.getBuyingGuideContractV1).toHaveBeenCalledWith(
      '479',
    );
    expect(buyingGuideService.toBuyingGuideV1).not.toHaveBeenCalled();
    expect(buyingGuideService.buildAutoBuyingGuideV1).toHaveBeenCalledWith(
      expect.objectContaining({
        pgId: '479',
        pgName: 'Disque de frein',
        familyName: 'Freinage',
      }),
    );

    expect(result.hero.h1).toBe('H1');
    expect(result.gammeBuyingGuide).toEqual(autoGuide);
    expect(result.performance.buying_guide_available).toBe(1);
    expect(result.performance.buying_guide_fallback_used).toBe(1);
    expect(result.performance.buying_guide_gate_ok).toBe(0);
    expect(result.performance).not.toHaveProperty(
      'purchase_guide_v2_available',
    );
  });

  it('utilise le contrat guide DB quand il existe', async () => {
    const transformer = makeTransformerMock();
    const rpcService = makeRpcServiceMock();
    const dbContract = {
      id: 479,
      pgId: '479',
      sectionSources: { faq: 'db', symptoms: 'db', antiMistakes: 'db' },
    };
    const mappedGuide = makeAutoGuide();

    const buyingGuideService = {
      getBuyingGuideContractV1: jest.fn(async () => dbContract),
      toBuyingGuideV1: jest.fn(() => mappedGuide),
      passesBuyingGuideAntiWikiGate: jest.fn(() => ({
        ok: true,
        reasons: [],
      })),
      buildAutoBuyingGuideV1: jest.fn(),
    } as any;

    const referenceService = {
      getByPgId: jest.fn().mockResolvedValue(null),
    } as any;
    const seoTitleEngine = {
      resolve: jest.fn(() => ({
        title: 'Test Title',
        description: 'Test Desc',
        keywords: '',
        h1: 'H1',
        content: '',
      })),
    } as any;

    const relatedResources = {
      getRelatedResources: jest.fn(() =>
        Promise.resolve({ links: [], blocks: [] }),
      ),
    } as any;
    const chainOrchestrator = { run: jest.fn() } as any;
    const chainFlags = { mode: jest.fn(() => 'off') } as any;
    const guideLinkPolicy = {
      getSnapshot: jest.fn(async () => ({
        consolidationEnabled: false,
        publishedGuideAliases: new Set<string>(),
        conseilsAliases: new Set<string>(),
      })),
    } as any;
    const service = new GammeResponseBuilderService(
      transformer,
      rpcService,
      buyingGuideService,
      referenceService,
      seoTitleEngine,
      relatedResources,
      chainOrchestrator,
      chainFlags,
      guideLinkPolicy,
      internalLinking,
      r4ConsolidationOff,
    );

    const result = await service.buildRpcV2Response('479');

    expect(buyingGuideService.getBuyingGuideContractV1).toHaveBeenCalledWith(
      '479',
    );
    expect(buyingGuideService.toBuyingGuideV1).toHaveBeenCalledWith(dbContract);
    expect(
      buyingGuideService.passesBuyingGuideAntiWikiGate,
    ).toHaveBeenCalledWith(mappedGuide);
    expect(buyingGuideService.buildAutoBuyingGuideV1).not.toHaveBeenCalled();
    expect(result.gammeBuyingGuide).toEqual(mappedGuide);
    expect(result.performance.buying_guide_fallback_used).toBe(0);
    expect(result.performance.buying_guide_gate_ok).toBe(1);
  });

  it('rejette un guide anti-wiki et bascule sur le fallback safe', async () => {
    const transformer = makeTransformerMock();
    const rpcService = makeRpcServiceMock();
    const dbContract = {
      id: 479,
      pgId: '479',
      sectionSources: { faq: 'db', symptoms: 'db', antiMistakes: 'db' },
    };
    const mappedGuide = makeAutoGuide();
    const fallbackGuide = {
      ...makeAutoGuide(),
      quality: {
        ...makeAutoGuide().quality,
        source: 'manual://automecanik/fallback-after-gate#pg=479',
      },
    };

    const buyingGuideService = {
      getBuyingGuideContractV1: jest.fn(async () => dbContract),
      toBuyingGuideV1: jest.fn(() => mappedGuide),
      passesBuyingGuideAntiWikiGate: jest.fn(() => ({
        ok: false,
        reasons: ['MISSING_SELECTION_CRITERIA', 'GENERIC_WITHOUT_ACTION'],
      })),
      buildAutoBuyingGuideV1: jest.fn(() => fallbackGuide),
    } as any;

    const referenceService = {
      getByPgId: jest.fn().mockResolvedValue(null),
    } as any;
    const seoTitleEngine = {
      resolve: jest.fn(() => ({
        title: 'Test Title',
        description: 'Test Desc',
        keywords: '',
        h1: 'H1',
        content: '',
      })),
    } as any;

    const relatedResources = {
      getRelatedResources: jest.fn(() =>
        Promise.resolve({ links: [], blocks: [] }),
      ),
    } as any;
    const chainOrchestrator = { run: jest.fn() } as any;
    const chainFlags = { mode: jest.fn(() => 'off') } as any;
    const guideLinkPolicy = {
      getSnapshot: jest.fn(async () => ({
        consolidationEnabled: false,
        publishedGuideAliases: new Set<string>(),
        conseilsAliases: new Set<string>(),
      })),
    } as any;
    const service = new GammeResponseBuilderService(
      transformer,
      rpcService,
      buyingGuideService,
      referenceService,
      seoTitleEngine,
      relatedResources,
      chainOrchestrator,
      chainFlags,
      guideLinkPolicy,
      internalLinking,
      r4ConsolidationOff,
    );

    const result = await service.buildRpcV2Response('479');

    expect(buyingGuideService.toBuyingGuideV1).toHaveBeenCalledWith(dbContract);
    expect(buyingGuideService.buildAutoBuyingGuideV1).toHaveBeenCalledWith(
      expect.objectContaining({
        pgId: '479',
      }),
    );
    expect(result.gammeBuyingGuide).toEqual(fallbackGuide);
    expect(result.performance.buying_guide_fallback_used).toBe(1);
    expect(result.performance.buying_guide_gate_ok).toBe(0);
    expect(result.performance.buying_guide_gate_reasons).toContain(
      'MISSING_SELECTION_CRITERIA',
    );
  });

  // « Liens utiles » (ADR-103 D5, consolidation active) : le lien conseils
  // (conseilsHref) n'est rendu que si la page sert guideAchat. Le compter comme
  // déjà lié sans ce bloc retirait aussi le lien guide (doublon supposé).
  describe('directives R1 et lien guide des « Liens utiles »', () => {
    const conseilsPath = '/blog-pieces-auto/conseils/disque-de-frein';

    const buildWithBlog = (
      blog: Record<string, string | null> | null,
      page: { pg_alias: string; pg_level: string } | null = null,
      aliases: readonly string[] = ['disque-de-frein'],
      blocks: unknown[] = [],
      content = '',
      related = {
        buildRelatedBlocks: jest.fn().mockResolvedValue({ blocks }),
      } as unknown as R1RelatedResourcesService,
      redirects = new Map<string, string>(),
      reference:
        | { slug: string; definition: string }
        | ReferenceService
        | null = null,
      degraded = false,
    ) => {
      const rpcService = makeRpcServiceMock();
      rpcService.getPageDataRpcV2 = jest.fn(async () => {
        const payload = makeBaseRpcPayload();
        return {
          ...payload,
          pageData: { ...payload.pageData, ...page },
          aggregatedData: { ...payload.aggregatedData, blog },
        };
      });
      const query = {
        select: jest.fn().mockReturnThis(),
        eq: jest.fn().mockReturnThis(),
        not: jest.fn().mockReturnThis(),
        single: jest.fn().mockResolvedValue({ data: { sg_content: content } }),
        order: jest.fn().mockResolvedValue({ data: [], error: null }),
      };
      const buyingGuideService = {
        getSupabaseClient: () => ({ from: () => query }),
        getBuyingGuideContractV1: jest.fn(async () => null),
        toBuyingGuideV1: jest.fn(),
        passesBuyingGuideAntiWikiGate: jest.fn(() => ({
          ok: false,
          reasons: [],
        })),
        buildAutoBuyingGuideV1: jest.fn(() => makeAutoGuide()),
      } as any;
      const guideLinkPolicy = {
        getSnapshot: jest.fn(async () => ({
          consolidationEnabled: true,
          publishedGuideAliases: new Set<string>(['disque-de-frein']),
          conseilsAliases: new Set(aliases),
        })),
      } as any;
      return new GammeResponseBuilderService(
        makeTransformerMock(),
        rpcService,
        buyingGuideService,
        reference instanceof ReferenceService
          ? reference
          : ({
              getByPgId: jest.fn().mockResolvedValue(reference),
            } as unknown as ReferenceService),
        {
          resolveGated: () => ({
            title: { value: 'Test Title' },
            description: { value: 'Test Desc' },
            h1: { value: 'H1' },
          }),
          resolve: jest.fn(() => ({
            title: 'Test Title',
            description: 'Test Desc',
            keywords: '',
            h1: 'H1',
            content: '',
          })),
        } as any,
        related,
        { run: jest.fn() } as any,
        { mode: jest.fn(() => 'off') } as any,
        guideLinkPolicy,
        internalLinking,
        redirects.size || degraded
          ? ({
              getSnapshot: async () => ({
                enabled: true,
                redirects,
                degraded,
              }),
            } as typeof r4ConsolidationOff)
          : r4ConsolidationOff,
      );
    };

    const ressort = { pg_alias: 'ressort-de-suspension', pg_level: '1' };
    const guide = '/blog-pieces-auto/conseils/amortisseur';

    const referenceLookup = () => {
      const maybeSingle = jest.fn();
      const query = {
        select: jest.fn().mockReturnThis(),
        eq: jest.fn().mockReturnThis(),
        maybeSingle,
      };
      const service = Object.create(
        ReferenceService.prototype,
      ) as ReferenceService;
      Object.defineProperty(service, 'supabase', {
        value: { from: () => query },
      });
      return { service, maybeSingle };
    };

    it.each(['erreur Supabase', 'rejet réseau'])(
      'R1 188 : %s de la référence R4, puis absence confirmée',
      async (failure) => {
        const { service, maybeSingle } = referenceLookup();
        if (failure === 'erreur Supabase') {
          maybeSingle.mockResolvedValueOnce({
            data: null,
            error: { message: 'timeout' },
          });
        } else {
          maybeSingle.mockRejectedValueOnce(new Error('offline'));
        }
        maybeSingle.mockResolvedValueOnce({ data: null, error: null });
        const builder = buildWithBlog(
          null,
          ressort,
          ['amortisseur'],
          [],
          '',
          undefined,
          new Map(),
          service,
        );
        const cache = {
          get: jest.fn().mockResolvedValue(null),
          set: jest.fn().mockResolvedValue(undefined),
        };
        type Args = ConstructorParameters<typeof GammeRestRpcV2Controller>;
        const controller = new GammeRestRpcV2Controller(
          builder,
          { getResponseCacheKey: () => 'r1:188' } as unknown as Args[1],
          cache as unknown as Args[2],
          { cacheKeySegment: () => '' } as unknown as Args[3],
          { cacheKeySegment: () => '' } as unknown as Args[4],
        );
        const failed = await controller.getPageDataRpcV2('188');
        expect(failed.performance?.gamme_links_degraded).toBe(1);
        expect(failed.relatedResources).toBeUndefined();
        expect(cache.set).not.toHaveBeenCalled();
        const recovered = await controller.getPageDataRpcV2('188');
        expect(recovered.performance?.gamme_links_degraded).toBe(0);
        expect(recovered.relatedResources?.blocks[0].items[0].href).toBe(guide);
        expect(cache.set).toHaveBeenCalledTimes(1);
        expect(maybeSingle).toHaveBeenCalledTimes(2);
      },
    );

    it('conserve le comportement par défaut de la référence hors R1 188', async () => {
      const { service, maybeSingle } = referenceLookup();
      maybeSingle.mockResolvedValue({
        data: null,
        error: { message: 'timeout' },
      });
      await expect(service.getByPgId(854)).resolves.toBeNull();
      const response = await buildWithBlog(
        null,
        { pg_alias: 'amortisseur', pg_level: '1' },
        ['amortisseur'],
        [],
        '',
        undefined,
        new Map(),
        service,
      ).buildRpcV2Response('854');
      expect(response.performance.gamme_links_degraded).toBe(0);
      expect(response.relatedResources).toBeUndefined();
    });

    it('R1 188 : ne conserve pas un maillage partiel en cas de panne du cache', async () => {
      const callRpc = jest
        .fn()
        .mockResolvedValueOnce({ data: null, error: { message: 'timeout' } })
        .mockRejectedValueOnce(new Error('offline'))
        .mockResolvedValueOnce({ data: null, error: null });
      const related: R1RelatedResourcesService = Object.assign(
        Object.create(R1RelatedResourcesService.prototype),
        { callRpc, logger: { warn: jest.fn() } },
      );
      const service = buildWithBlog(
        null,
        ressort,
        ['amortisseur'],
        [],
        '<p>Suspension</p>',
        related,
      );
      for (let i = 0; i < 2; i++) {
        const response = await service.buildRpcV2Response('188');
        expect(response.performance.gamme_links_degraded).toBe(1);
        expect(response.relatedResources).toBeUndefined();
      }
      const recovered = await service.buildRpcV2Response('188');
      expect(recovered.performance.gamme_links_degraded).toBe(0);
      expect(recovered.relatedResources?.blocks[0].items[0].href).toBe(guide);
      expect(callRpc).toHaveBeenCalledTimes(3);
    });

    it('R1 188 : oriente vers le conseil 854 sans annoncer un guide Ressort', async () => {
      const result = await buildWithBlog(null, ressort, [
        'amortisseur',
      ]).buildRpcV2Response('188');
      expect(result.relatedResources?.blocks).toEqual([
        expect.objectContaining({
          kind: 'avoid-confusion',
          heading: 'Ressort de suspension ou amortisseur ?',
          items: [
            expect.objectContaining({
              title: 'Consulter le guide de l’amortisseur',
              href: guide,
              reason: expect.stringContaining('rôle de chaque pièce'),
            }),
          ],
        }),
      ]);
      expect(result.guideAchat).toBeNull();
      expect(result.hero.buyingGuideHref).toBeNull();
      expect(result.meta.canonical).toBe(
        'pieces/ressort-de-suspension-188.html',
      );
      expect(result.meta.robots).toBe('index, follow');
    });

    it.each([
      ['188', ressort.pg_alias, []],
      ['188', 'autre-gamme', ['amortisseur']],
      ['854', 'amortisseur', ['amortisseur']],
      ['1182', 'butee-elastique-d-amortisseur', ['amortisseur']],
      ['854', ressort.pg_alias, ['amortisseur']],
    ] as const)(
      'pas de renvoi pour %s, %s, conseils %j',
      async (id, alias, aliases) => {
        const result = await buildWithBlog(
          null,
          { ...ressort, pg_alias: alias },
          aliases,
        ).buildRpcV2Response(id);
        expect(result.relatedResources).toBeUndefined();
      },
    );

    it('conserve le maillage existant sans doubler le lien du guide', async () => {
      const item = {
        kind: 'understand-maintain',
        href: guide,
        title: 'Guide',
        reason: 'Entretien',
        score: 1,
      };
      const block = { kind: item.kind, heading: 'Entretien', items: [item] };
      const result = await buildWithBlog(
        null,
        ressort,
        ['amortisseur'],
        [block],
      ).buildRpcV2Response('188');
      expect(result.relatedResources?.blocks).toEqual([block]);
    });

    it('ne répète pas un conseil déjà lié dans le contenu R1', async () => {
      const html = '<p><a href="' + guide + '#controle">Amortisseur</a></p>';
      const service = buildWithBlog(null, ressort, ['amortisseur'], [], html);
      expect(
        (await service.buildRpcV2Response('188')).relatedResources,
      ).toBeUndefined();
    });

    it('R1 188 : compte le lien après réécriture du contenu R4', async () => {
      const service = buildWithBlog(
        null,
        ressort,
        ['amortisseur'],
        [],
        '<a href="/reference-auto/amortisseur">Amortisseur</a>',
        undefined,
        new Map([['amortisseur', guide]]),
      );
      const response = await service.buildRpcV2Response('188');
      expect(response.hero.content).toContain(guide);
      expect(response.relatedResources).toBeUndefined();
    });

    it('R1 188 : ne double pas le lien de la référence technique R4', async () => {
      const service = buildWithBlog(
        null,
        ressort,
        ['amortisseur'],
        [],
        '',
        undefined,
        new Map([['amortisseur', guide]]),
        { slug: 'amortisseur', definition: 'Suspension' },
      );
      const response = await service.buildRpcV2Response('188');
      expect(response.reference?.canonicalUrl).toBe(guide);
      expect(response.relatedResources).toBeUndefined();
    });

    it('R1 188 : reconnaît aussi une adresse absolue du conseil', async () => {
      const html =
        '<a href="https://www.automecanik.com' + guide + '/?a=1">Voir</a>';
      const service = buildWithBlog(null, ressort, ['amortisseur'], [], html);
      const response = await service.buildRpcV2Response('188');
      expect(response.relatedResources).toBeUndefined();
    });

    const relatedBlock = (kind: string, count = 1) => ({
      kind,
      heading: 'Autres ressources',
      items: Array.from({ length: count }, (_, i) => ({
        kind,
        title: 'Autre',
        reason: 'Autre',
        href: '/autre-' + kind + i,
        score: 1,
      })),
    });

    it.each([true, false])(
      'R1 188 : compte le lien R4 du bloc si redirection active (%s)',
      async (enabled) => {
        const block = relatedBlock('understand-maintain');
        block.items[0].href = '/reference-auto/amortisseur/?a=1#guide';
        const redirects = new Map<string, string>();
        if (enabled) redirects.set('amortisseur', guide);
        const service = buildWithBlog(
          null,
          ressort,
          ['amortisseur'],
          [block],
          '',
          undefined,
          redirects,
        );
        const response = await service.buildRpcV2Response('188');
        const blocks = response.relatedResources?.blocks;
        expect(blocks?.[0]).toEqual(block);
        expect(blocks).toHaveLength(enabled ? 1 : 2);
        if (!enabled) expect(blocks?.[1].items[0].href).toBe(guide);
      },
    );

    it('R1 188 : suspend le renvoi si la garde R4 du bloc est en panne', async () => {
      const block = relatedBlock('understand-maintain');
      block.items[0].href = '/reference-auto/amortisseur';
      const service = buildWithBlog(
        null,
        ressort,
        ['amortisseur'],
        [block],
        '',
        undefined,
        new Map(),
        null,
        true,
      );
      const response = await service.buildRpcV2Response('188');
      expect(response.relatedResources?.blocks).toEqual([block]);
      expect(response.performance.gamme_links_degraded).toBe(1);
    });

    it.each([
      { blocks: [relatedBlock('__proto__')] },
      { blocks: [relatedBlock('unknown')] },
      {
        blocks: [
          {
            ...relatedBlock('buying-guide'),
            items: relatedBlock('unknown').items,
          },
        ],
      },
      ...['//example.org', 'https://example.org', ' ', '/\\example.org'].map(
        (href) => {
          const block = relatedBlock('avoid-confusion');
          block.items[0].href = href;
          return { blocks: [block] };
        },
      ),
      { blocks: [{ ...relatedBlock('avoid-confusion'), items: [{}] }] },
      { blocks: [{ items: [{ href: 7 }] }] },
      { blocks: [{ items: [null] }] },
      { blocks: [{ items: null }] },
      { blocks: [null] },
    ])(
      'R1 188 : ignore le maillage invalide %j sans cacher la réponse',
      async ({ blocks }) => {
        const service = buildWithBlog(null, ressort, ['amortisseur'], blocks);
        const result = await service.buildRpcV2Response('188');
        expect(result.performance.gamme_links_degraded).toBe(1);
        expect(result.relatedResources).toBeUndefined();
        expect(result.meta.robots).toBe('index, follow');
      },
    );

    it('complète le bloc existant sans modifier sa version en cache', async () => {
      const block = relatedBlock('avoid-confusion');
      const service = buildWithBlog(null, ressort, ['amortisseur'], [block]);
      const result = await service.buildRpcV2Response('188');
      expect(result.relatedResources?.blocks).toEqual([
        {
          ...block,
          items: [block.items[0], expect.objectContaining({ href: guide })],
        },
      ]);
      expect(block.items).toHaveLength(1);
    });

    it('respecte les plafonds de trois liens et de trois blocs', async () => {
      for (const blocks of [
        [relatedBlock('avoid-confusion', 3)],
        ['buying-guide', 'understand-maintain', 'compatible-parts'].map(
          (kind) => relatedBlock(kind),
        ),
      ]) {
        const service = buildWithBlog(null, ressort, ['amortisseur'], blocks);
        expect(
          (await service.buildRpcV2Response('188')).relatedResources?.blocks,
        ).toEqual(blocks);
      }
    });

    it.each([
      ['1182', 'butee-elastique-d-amortisseur', '1', 'noindex, follow', false],
      ['1182', 'butee-elastique-d-amortisseur', '2', 'noindex, follow', false],
      ['854', 'amortisseur', '1', 'index, follow', true],
      ['854', 'amortisseur', '2', 'noindex, nofollow', false],
    ] as const)(
      'R1 %s (%s), niveau %s',
      async (id, alias, level, robots, indexable) => {
        const service = buildWithBlog(null, {
          pg_alias: alias,
          pg_level: level,
        });
        const result = await service.buildRpcV2Response(id);
        expect(result.meta.robots).toBe(robots);
        expect(result.meta.canonical).toBe(`pieces/${alias}-${id}.html`);
        expect(result.seoValidation).toMatchObject({
          robots,
          isIndexable: indexable,
        });
      },
    );

    it('conseils non servi par la page : le lien guide mène aux conseils', async () => {
      const result = await buildWithBlog(null).buildRpcV2Response('479');

      expect(result.guideAchat).toBeNull();
      expect(result.hero.buyingGuideHref).toBe(conseilsPath);
    });

    it('conseils servi par la page : pas de second lien vers la même page', async () => {
      const result = await buildWithBlog({
        ba_id: '42',
        ba_alias: 'comment-choisir-un-disque-de-frein',
        ba_h1: 'Comment choisir un disque de frein',
        ba_preview: '',
        ba_wall: null,
        ba_update: '2026-01-01',
      }).buildRpcV2Response('479');

      expect(result.guideAchat?.link).toBe(conseilsPath);
      expect(result.hero.buyingGuideHref).toBeNull();
    });
  });

  // Consolidation R4 → R3 (mandat ER) : une garde R4 en panne pose le même
  // marqueur que les liens de gamme non vérifiés — réponse à ne pas cacher.
  describe('garde R4 en panne : réponse marquée gamme_links_degraded', () => {
    const r4Degraded = {
      getSnapshot: jest.fn(async () => ({
        enabled: true,
        redirects: new Map<string, string>(),
        degraded: true,
      })),
    } as any;
    const r4Verified = {
      getSnapshot: jest.fn(async () => ({
        enabled: true,
        redirects: new Map<string, string>(),
        degraded: false,
      })),
    } as any;

    const build = (
      r4: unknown,
      opts: { content?: string; reference?: Record<string, unknown> | null },
    ) =>
      new GammeResponseBuilderService(
        makeTransformerMock(),
        makeRpcServiceMock(),
        {
          getBuyingGuideContractV1: jest.fn(async () => null),
          toBuyingGuideV1: jest.fn(),
          passesBuyingGuideAntiWikiGate: jest.fn(() => ({
            ok: false,
            reasons: [],
          })),
          buildAutoBuyingGuideV1: jest.fn(() => makeAutoGuide()),
        } as any,
        {
          getByPgId: jest.fn().mockResolvedValue(opts.reference ?? null),
        } as any,
        {
          resolve: jest.fn(() => ({
            title: 'Test Title',
            description: 'Test Desc',
            keywords: '',
            h1: 'H1',
            content: opts.content ?? '',
          })),
        } as any,
        {
          getRelatedResources: jest.fn(() =>
            Promise.resolve({ links: [], blocks: [] }),
          ),
        } as any,
        { run: jest.fn() } as any,
        { mode: jest.fn(() => 'off') } as any,
        {
          getSnapshot: jest.fn(async () => ({
            consolidationEnabled: false,
            publishedGuideAliases: new Set<string>(),
            conseilsAliases: new Set<string>(),
          })),
        } as any,
        {
          resolveConseilsLinks: jest.fn(async (html: string) => html),
          resolveGammeAliasLinks: jest.fn(async (html: string) => html),
        } as any,
        r4 as any,
      );

    const CONTENT =
      '<p>Voir <a href="/reference-auto/disque-de-frein">la définition</a>.</p>';
    const REFERENCE = {
      slug: 'disque-de-frein',
      title: 'Disque de frein',
      definition: 'Pièce du freinage.',
      roleMecanique: null,
      canonicalUrl: null,
    };

    it('texte R1 avec garde en panne → 1', async () => {
      const result = await build(r4Degraded, {
        content: CONTENT,
      }).buildRpcV2Response('479');
      expect(result.performance.gamme_links_degraded).toBe(1);
    });

    it('carte référence avec garde en panne → 1', async () => {
      const result = await build(r4Degraded, {
        reference: REFERENCE,
      }).buildRpcV2Response('479');
      expect(result.performance.gamme_links_degraded).toBe(1);
    });

    it('garde vérifiée (aucune redirection) → 0', async () => {
      const result = await build(r4Verified, {
        content: CONTENT,
        reference: REFERENCE,
      }).buildRpcV2Response('479');
      expect(result.performance.gamme_links_degraded).toBe(0);
    });
  });

  // FH-14 : la RPC ne fournit que pg_pic ; la vignette du catalogue famille
  // lit pg_img (filtre-habitacle.webp → 400, filtre-d-habitacle.webp → 200).
  it('catalogue famille : chaque gamme reçoit sa vignette pg_img', async () => {
    const rpcService = makeRpcServiceMock();
    rpcService.getPageDataRpcV2 = jest.fn(async () => {
      const payload = makeBaseRpcPayload();
      return {
        ...payload,
        aggregatedData: {
          ...payload.aggregatedData,
          catalogue_famille: [
            {
              pg_id: 424,
              pg_alias: 'filtre-d-habitacle',
              pg_name: "Filtre d'habitacle",
              pg_pic: 'filtre-habitacle.webp',
            },
            {
              pg_id: 8,
              pg_alias: 'filtre-a-air',
              pg_name: 'Filtre à air',
              pg_pic: 'filtre-a-air.webp',
            },
          ],
        },
      };
    });
    rpcService.getGammeThumbnails = jest.fn(
      async () => new Map([[424, 'filtre-d-habitacle.webp']]),
    );
    rpcService.getPageBrands = jest.fn(async () => []);
    const transformer = makeTransformerMock();
    const service = new GammeResponseBuilderService(
      transformer,
      rpcService,
      {
        getBuyingGuideContractV1: jest.fn(async () => null),
        toBuyingGuideV1: jest.fn(),
        passesBuyingGuideAntiWikiGate: jest.fn(() => ({
          ok: false,
          reasons: [],
        })),
        buildAutoBuyingGuideV1: jest.fn(() => makeAutoGuide()),
      } as any,
      { getByPgId: jest.fn().mockResolvedValue(null) } as any,
      {
        resolve: jest.fn(() => ({
          title: 'Test Title',
          description: 'Test Desc',
          keywords: '',
          h1: 'H1',
          content: '',
        })),
      } as any,
      {
        getRelatedResources: jest.fn(() =>
          Promise.resolve({ links: [], blocks: [] }),
        ),
      } as any,
      { run: jest.fn() } as any,
      { mode: jest.fn(() => 'off') } as any,
      {
        getSnapshot: jest.fn(async () => ({
          consolidationEnabled: false,
          publishedGuideAliases: new Set<string>(),
          conseilsAliases: new Set<string>(),
        })),
      } as any,
      internalLinking,
      r4ConsolidationOff,
    );

    await service.buildRpcV2Response('7');

    expect(rpcService.getGammeThumbnails).toHaveBeenCalledWith([424, 8]);
    const rows = transformer.processCatalogueFamille.mock.calls[0][0];
    expect(rows.map((r: any) => [r.pg_id, r.pg_pic, r.pg_img])).toEqual([
      [424, 'filtre-habitacle.webp', 'filtre-d-habitacle.webp'],
      [8, 'filtre-a-air.webp', null],
    ]);
  });

  // CT-01 : la FAQ d'un guide entièrement issue du gabarit de repli
  // (« Comment choisir X compatible ? », « Quand remplacer X ? »…) était
  // transmise à la page R1, qui l'affichait et la balisait en FAQPage.
  // KE-75 : photos de la page, filtre à huile et une autre gamme.
  describe('photos sans colonne de crédit, marques en retard', () => {
    const CREDIT = {
      auteur: 'Auteur',
      source: 'https://exemple.test/photo',
      licence: 'CC BY',
      lien_licence: 'https://exemple.test/licence',
      retouchee: false,
    };
    const COLONNE_ABSENTE = {
      code: '42703',
      message: 'column __seo_r1_image_prompts.rip_credit does not exist',
    };
    const photo = {
      rip_slot_id: 'HERO',
      rip_image_url: 'https://exemple.test/uploads/articles/hero.webp',
      rip_alt_text: 'Photo',
      rip_caption: null,
      rip_aspect_ratio: '16:9',
      rip_selected: true,
      rip_updated_at: '2026-12-24T00:00:00Z',
    };

    const build = async (
      pgId: string,
      lire: (colonnes: string) => { data: unknown; error: unknown },
      brands: unknown = null,
      aggregated: Record<string, unknown> = {},
      titres: unknown = {
        resolve: jest.fn(() => ({
          title: 'Test Title',
          description: 'Test Desc',
          keywords: '',
          h1: 'H1',
          content: '',
        })),
      },
    ) => {
      const lectures: string[] = [];
      const from = (table: string) => {
        let colonnes = '';
        const q: any = {
          select: (c: string) => ((colonnes = c), q),
          eq: () => q,
          not: () => q,
          single: async () => ({ data: null, error: null }),
          order: async () => {
            if (table !== '__seo_r1_image_prompts')
              return { data: [], error: null };
            lectures.push(colonnes);
            return lire(colonnes);
          },
        };
        return q;
      };
      const rpcService = makeRpcServiceMock();
      rpcService.getPageBrands = jest.fn(async () => brands);
      const payload = makeBaseRpcPayload();
      rpcService.getPageDataRpcV2 = jest.fn(async () => ({
        ...payload,
        aggregatedData: { ...payload.aggregatedData, ...aggregated },
      }));
      const transformer = makeTransformerMock();
      const service = new GammeResponseBuilderService(
        transformer,
        rpcService,
        {
          getSupabaseClient: () => ({ from }),
          getBuyingGuideContractV1: jest.fn(async () => null),
          toBuyingGuideV1: jest.fn(),
          passesBuyingGuideAntiWikiGate: jest.fn(() => ({
            ok: false,
            reasons: [],
          })),
          buildAutoBuyingGuideV1: jest.fn(() => makeAutoGuide()),
        } as any,
        { getByPgId: jest.fn().mockResolvedValue(null) } as any,
        titres as any,
        {
          getRelatedResources: jest.fn(() =>
            Promise.resolve({ links: [], blocks: [] }),
          ),
        } as any,
        { run: jest.fn() } as any,
        { mode: jest.fn(() => 'off') } as any,
        {
          getSnapshot: jest.fn(async () => ({
            consolidationEnabled: false,
            publishedGuideAliases: new Set<string>(),
            conseilsAliases: new Set<string>(),
          })),
        } as any,
        internalLinking,
        r4ConsolidationOff,
      );
      const erreur = jest.fn();
      const alerte = jest.fn();
      Object.assign(service, {
        logger: { log() {}, debug() {}, warn: alerte, error: erreur },
      });
      const result: any = await service.buildRpcV2Response(pgId);
      const journal = (spy: jest.Mock) =>
        spy.mock.calls.map((c) => String(c[0]));
      return {
        result,
        lectures,
        erreurs: journal(erreur),
        alertes: journal(alerte),
        rpcService,
        transformer,
      };
    };
    const photos = (result: any) =>
      JSON.stringify(result.r1Images ?? result.hero?.r1Images ?? {});

    it.each(['7', '8'])(
      'gamme %s, colonne absente : photo servie, incident au journal',
      async (pgId) => {
        const { result, lectures, erreurs } = await build(pgId, (colonnes) =>
          colonnes.includes('rip_credit')
            ? { data: null, error: COLONNE_ABSENTE }
            : { data: [photo], error: null },
        );
        expect(photos(result)).toContain('hero.webp');
        expect(photos(result)).toContain('"credited":false');
        expect(lectures).toHaveLength(2);
        expect(erreurs).toContainEqual(
          expect.stringContaining('colonne rip_credit absente'),
        );
      },
    );

    it.each(['7', '8'])(
      'gamme %s, crédit vide puis rempli : une seule lecture',
      async (pgId) => {
        for (const [rip_credit, credited, signale] of [
          [null, false, true],
          [[], false, false],
          [[CREDIT], true, false],
        ] as const) {
          const { result, lectures, erreurs, alertes } = await build(
            pgId,
            () => ({
              data: [{ ...photo, rip_credit }],
              error: null,
            }),
          );
          expect(photos(result)).toContain(`"credited":${credited}`);
          expect(lectures).toHaveLength(1);
          expect(erreurs.join()).not.toContain('[IMG-CREDIT]');
          expect(alertes.join().includes('crédit non renseigné')).toBe(signale);
        }
      },
    );

    it.each(['7', '8'])(
      'gamme %s, autre panne : traitement inchangé, pas de relecture',
      async (pgId) => {
        const { result, lectures, alertes } = await build(pgId, () => ({
          data: null,
          error: {
            code: '57014',
            message: 'canceling statement due to statement timeout',
          },
        }));
        expect(photos(result)).not.toContain('hero.webp');
        expect(lectures).toHaveLength(1);
        expect(alertes).toContainEqual(
          expect.stringContaining('[R1-IMG] query failed'),
        );
      },
    );

    it.each(['7', '8', '416'])(
      'gamme %s, marques : liste reçue, vide, puis en retard',
      async (pgId) => {
        const vide = () => ({ data: [], error: null });
        for (const [marques, attendu] of [
          [[{ pm_id: '1', pm_name: 'BOSCH' }], 0],
          [[], 0],
          [null, 1],
        ] as const) {
          const { result, rpcService } = await build(pgId, vide, marques);
          expect(rpcService.getPageBrands).toHaveBeenCalledTimes(1);
          expect(result.performance.equipementiers_degraded).toBe(attendu);
        }
      },
    );

    it('marques : jamais le top SEO, et le texte d’une marque reste où il était servi', async () => {
      const vide = () => ({ data: [], error: null });
      const vendues = [
        { pm_id: '1', pm_name: 'ATE' },
        { pm_id: '2', pm_name: 'NPS' },
      ];
      const equipementiers = [
        { pm_id: '1', pm_name: 'ATE', seg_content: 'Texte ATE' },
        { pm_id: '9', pm_name: 'AISIN', seg_content: 'Texte AISIN' },
      ];
      const top = (n: number) => ({
        gamme_stats: {
          top_brands: Array.from({ length: n }, (_, i) => ({
            name: `KNECHT ${i}`,
            count: 9,
            top: '1',
            stars: '6',
          })),
        },
      });
      for (const [n, texte] of [
        [2, 'Texte ATE'],
        [3, undefined],
      ] as const) {
        const { transformer } = await build('402', vide, vendues, {
          equipementiers,
          ...top(n),
        });
        expect(transformer.processEquipementiers).toHaveBeenCalledWith([
          { pm_id: '1', pm_name: 'ATE', seg_content: texte },
          { pm_id: '2', pm_name: 'NPS', seg_content: undefined },
        ]);
      }
      const sans = await build('402', vide, [], { equipementiers, ...top(3) });
      expect(sans.result.equipementiers?.items ?? []).toEqual([]);
    });

    it.each([
      // Cas réel de la 566 : INA, GATES et LUCAS ne sont pas en vente.
      [
        'non vendues écartées',
        ['BLUE PRINT', 'FEBI', 'NPS'],
        'BLUE PRINT, FEBI, NPS',
      ],
      [
        'ordre de top_brands gardé, puis les autres',
        ['FEBI', 'LUCAS', 'INA'],
        'INA, LUCAS, FEBI',
      ],
      ['une seule marque', ['NPS'], 'NPS'],
      ['aucune marque en vente', [], null],
      ['lecture en échec', null, null],
    ])('titre et description, marques : %s', async (_cas, vendues, noms) => {
      const moteur = new SeoTitleEngineService();
      const gated = jest.spyOn(moteur, 'resolveGated');
      const { result, rpcService } = await build(
        '566',
        () => ({ data: [], error: null }),
        vendues?.map((pm_name, i) => ({ pm_id: String(i), pm_name })) ?? null,
        {
          gamme_stats: {
            products_total: 4531,
            vehicles_total: vendues ? 1500 : 0,
            top_brands: ['INA', 'GATES', 'LUCAS'].map((name) => ({
              name,
              count: 9,
              top: '1',
              stars: '6',
            })),
          },
        },
        moteur,
      );
      const { title, description } = result.meta;
      if (noms) {
        expect(title).toContain(` | ${noms} | `);
        expect(description).toContain('Comparez 4k+ ');
      } else if (vendues) {
        // Rien en vente : ni références ni véhicules annoncés.
        expect(title).toMatch(/ — Sélection par véhicule \| AutoMecanik$/);
        expect(`${title} ${description}`).not.toMatch(/\d/);
      } else {
        expect(title).toMatch(/ \| 4k\+ références \| AutoMecanik$/);
        expect(description).toContain('Comparez 4k+ ');
      }
      expect(description.includes('Marques : ')).toBe(
        (vendues?.length ?? 0) > 1,
      );
      if (noms?.includes(','))
        expect(description).toContain(`Marques : ${noms}.`);
      expect(`${title} ${description}`).not.toContain('GATES');
      expect(gated.mock.results[0].value.title.value).toBe(title);
      expect(rpcService.getPageBrands).toHaveBeenCalledTimes(1);
    });
  });

  describe('FAQ publiée dans purchaseGuideData', () => {
    const dbFaq = [
      {
        question: 'Quelle référence vérifier ?',
        answer:
          'Comparez la référence constructeur indiquée dans le catalogue avec celle prévue pour votre véhicule avant de commander.',
      },
      {
        question: 'Quelle motorisation sélectionner ?',
        answer:
          'Sélectionnez la motorisation exacte du véhicule dans le catalogue et vérifiez les caractéristiques de la référence proposée.',
      },
      {
        question: 'Quelle date de fabrication renseigner ?',
        answer:
          'Renseignez la date de fabrication indiquée dans les documents du véhicule pour sélectionner sa variante dans le catalogue.',
      },
    ];

    const build = (buyingGuideService: unknown) =>
      new GammeResponseBuilderService(
        makeTransformerMock(),
        makeRpcServiceMock(),
        buyingGuideService as any,
        { getByPgId: jest.fn().mockResolvedValue(null) } as any,
        {
          resolve: jest.fn(() => ({
            title: 'Test Title',
            description: 'Test Desc',
            keywords: '',
            h1: 'H1',
            content: '',
          })),
        } as any,
        {
          getRelatedResources: jest.fn(() =>
            Promise.resolve({ links: [], blocks: [] }),
          ),
        } as any,
        { run: jest.fn() } as any,
        { mode: jest.fn(() => 'off') } as any,
        {
          getSnapshot: jest.fn(async () => ({
            consolidationEnabled: false,
            publishedGuideAliases: new Set<string>(),
            conseilsAliases: new Set<string>(),
          })),
        } as any,
        internalLinking,
        r4ConsolidationOff,
      ).buildRpcV2Response('479');

    const withContract = (faqSource: 'db' | 'mixed' | 'fallback') =>
      build({
        getBuyingGuideContractV1: jest.fn(async () => ({
          id: 479,
          pgId: '479',
          faq: dbFaq,
          sectionSources: {
            faq: faqSource,
            symptoms: 'db',
            antiMistakes: 'db',
          },
        })),
        toBuyingGuideV1: jest.fn(() => makeAutoGuide()),
        passesBuyingGuideAntiWikiGate: jest.fn(() => ({
          ok: true,
          reasons: [],
        })),
        buildAutoBuyingGuideV1: jest.fn(),
      });

    const withoutContract = (autoGuide: Record<string, unknown>) =>
      build({
        getBuyingGuideContractV1: jest.fn(async () => null),
        toBuyingGuideV1: jest.fn(),
        passesBuyingGuideAntiWikiGate: jest.fn(() => ({
          ok: false,
          reasons: ['MISSING_GUIDE'],
        })),
        buildAutoBuyingGuideV1: jest.fn(() => autoGuide),
      });

    it.each(['db', 'mixed'] as const)(
      'contrat dont la FAQ est de source %s : transmise telle quelle',
      async (faqSource) => {
        const result = await withContract(faqSource);

        expect(result.purchaseGuideData?.faq).toEqual(dbFaq);
      },
    );

    it('contrat dont la FAQ est le gabarit de repli : aucune question transmise', async () => {
      const result = await withContract('fallback');

      expect(result.purchaseGuideData?.faq).toEqual([]);
    });

    it('contrat rejeté par la porte anti-wiki : la FAQ suit toujours la provenance du contrat', async () => {
      const result = await build({
        getBuyingGuideContractV1: jest.fn(async () => ({
          id: 479,
          pgId: '479',
          faq: dbFaq,
          sectionSources: { faq: 'db', symptoms: 'db', antiMistakes: 'db' },
        })),
        toBuyingGuideV1: jest.fn(() => makeAutoGuide()),
        passesBuyingGuideAntiWikiGate: jest.fn(() => ({
          ok: false,
          reasons: ['MISSING_SELECTION_CRITERIA'],
        })),
        buildAutoBuyingGuideV1: jest.fn(() => ({
          ...makeAutoGuide(),
          sectionSources: { faq: 'fallback' },
        })),
      });

      expect(result.purchaseGuideData?.faq).toEqual(dbFaq);
    });

    it('sans contrat, guide automatique : aucune question transmise', async () => {
      const result = await withoutContract({
        ...makeAutoGuide(),
        sectionSources: { faq: 'fallback' },
      });

      expect(result.purchaseGuideData?.faq).toEqual([]);
      // Le guide lui-même n'est pas amputé : seule la FAQ publiée change.
      expect(result.gammeBuyingGuide?.faq).toHaveLength(3);
    });

    it('sans contrat, guide sans provenance déclarée : FAQ inchangée', async () => {
      const result = await withoutContract(makeAutoGuide());

      expect(result.purchaseGuideData?.faq).toEqual(makeAutoGuide().faq);
    });

    it('sans contrat, guide sans FAQ : liste vide', async () => {
      const result = await withoutContract({
        ...makeAutoGuide(),
        faq: undefined,
        sectionSources: { faq: 'db' },
      });

      expect(result.purchaseGuideData?.faq).toEqual([]);
    });

    // Bout en bout avec le vrai service du guide : les slots au format
    // { q, a } restent refusés (décision L2g) ; le gabarit qui les remplace
    // ne sort plus de l'API.
    describe('avec le vrai BuyingGuideDataService', () => {
      const realService = (row: Record<string, unknown>) => {
        const service = Object.create(
          BuyingGuideDataService.prototype,
        ) as BuyingGuideDataService;
        Object.assign(service, {
          logger: {
            warn: jest.fn(),
            error: jest.fn(),
            log: jest.fn(),
            debug: jest.fn(),
          },
          getBuyingGuideContractV1: jest.fn(async () =>
            (
              service as unknown as {
                transformToV2(raw: Record<string, unknown>): unknown;
              }
            ).transformToV2(row),
          ),
        });
        return service;
      };
      const row = {
        sgpg_id: 479,
        sgpg_pg_id: '479',
        sgpg_intro_title: 'Disque de frein',
      };

      it('slots { q, a } : le gabarit substitué n est pas publié', async () => {
        const result = await build(
          realService({
            ...row,
            sgpg_faq: [
              { q: 'Question héritée 1 ?', a: 'Réponse héritée 1.' },
              { q: 'Question héritée 2 ?', a: 'Réponse héritée 2.' },
              { q: 'Question héritée 3 ?', a: 'Réponse héritée 3.' },
            ],
          }),
        );

        expect(result.gammeBuyingGuide?.sectionSources?.faq).toBe('fallback');
        expect(result.gammeBuyingGuide?.faq.length).toBeGreaterThanOrEqual(3);
        expect(result.purchaseGuideData?.faq).toEqual([]);
      });

      it('FAQ absente de la base : le gabarit substitué n est pas publié', async () => {
        const result = await build(realService(row));

        expect(result.purchaseGuideData?.faq).toEqual([]);
      });

      it('trois questions valides en base : publiées sans ajout du gabarit', async () => {
        const result = await build(realService({ ...row, sgpg_faq: dbFaq }));

        expect(result.purchaseGuideData?.faq).toEqual(dbFaq);
      });
    });
  });
});
