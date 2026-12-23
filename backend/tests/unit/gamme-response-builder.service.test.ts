import { GammeResponseBuilderService } from '../../src/modules/gamme-rest/services/gamme-response-builder.service';
import { BuyingGuideDataService } from '../../src/modules/gamme-rest/services/buying-guide-data.service';
import { R4_CONSOLIDATION_OFF } from '../../src/modules/seo/services/r4-consolidation-policy.service';

/** Lecture R1 de la projection éteinte (mandat KR) : aucune gamme visée. */
const r1ProjectionOff = {
  isTargeted: jest.fn(() => false),
  decide: jest.fn(),
} as any;

/** Drapeau R4 éteint (mandat ER) : aucun lien ne change. */
const r4ConsolidationOff = {
  getSnapshot: jest.fn(async () => R4_CONSOLIDATION_OFF),
} as any;

// Résolveur des liens conseils du texte R1 : passe-plat ici, couvert par
// internal-linking.service.conseils-links.test.ts.
const internalLinking = {
  resolveConseilsLinks: jest.fn(async (html: string) => html),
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
      getSeoFragmentsByTypeId: jest.fn(() => ({ fragment1: '', fragment2: '' })),
      getTechnicalCodesByTypeIds: jest.fn(async () => []),
      getGammeThumbnails: jest.fn(async () => new Map()),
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

    const referenceService = { getByPgId: jest.fn().mockResolvedValue(null) } as any;
    const seoTitleEngine = {
      resolve: jest.fn(() => ({
        title: 'Test Title', description: 'Test Desc', keywords: '', h1: 'H1', content: '',
      })),
    } as any;

    const relatedResources = { getRelatedResources: jest.fn(() => Promise.resolve({ links: [], blocks: [] })) } as any;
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
      r1ProjectionOff,
    );

    const result = await service.buildRpcV2Response('479');

    expect(buyingGuideService.getBuyingGuideContractV1).toHaveBeenCalledWith('479');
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
    expect(result.performance).not.toHaveProperty('purchase_guide_v2_available');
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

    const referenceService = { getByPgId: jest.fn().mockResolvedValue(null) } as any;
    const seoTitleEngine = {
      resolve: jest.fn(() => ({
        title: 'Test Title', description: 'Test Desc', keywords: '', h1: 'H1', content: '',
      })),
    } as any;

    const relatedResources = { getRelatedResources: jest.fn(() => Promise.resolve({ links: [], blocks: [] })) } as any;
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
      r1ProjectionOff,
    );

    const result = await service.buildRpcV2Response('479');

    expect(buyingGuideService.getBuyingGuideContractV1).toHaveBeenCalledWith('479');
    expect(buyingGuideService.toBuyingGuideV1).toHaveBeenCalledWith(dbContract);
    expect(buyingGuideService.passesBuyingGuideAntiWikiGate).toHaveBeenCalledWith(
      mappedGuide,
    );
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

    const referenceService = { getByPgId: jest.fn().mockResolvedValue(null) } as any;
    const seoTitleEngine = {
      resolve: jest.fn(() => ({
        title: 'Test Title', description: 'Test Desc', keywords: '', h1: 'H1', content: '',
      })),
    } as any;

    const relatedResources = { getRelatedResources: jest.fn(() => Promise.resolve({ links: [], blocks: [] })) } as any;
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
      r1ProjectionOff,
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
  describe('lien guide des « Liens utiles »', () => {
    const conseilsPath = '/blog-pieces-auto/conseils/disque-de-frein';

    const buildWithBlog = (blog: Record<string, string | null> | null) => {
      const rpcService = makeRpcServiceMock();
      rpcService.getPageDataRpcV2 = jest.fn(async () => {
        const payload = makeBaseRpcPayload();
        return { ...payload, aggregatedData: { ...payload.aggregatedData, blog } };
      });
      const buyingGuideService = {
        getBuyingGuideContractV1: jest.fn(async () => null),
        toBuyingGuideV1: jest.fn(),
        passesBuyingGuideAntiWikiGate: jest.fn(() => ({ ok: false, reasons: [] })),
        buildAutoBuyingGuideV1: jest.fn(() => makeAutoGuide()),
      } as any;
      const guideLinkPolicy = {
        getSnapshot: jest.fn(async () => ({
          consolidationEnabled: true,
          publishedGuideAliases: new Set<string>(['disque-de-frein']),
          conseilsAliases: new Set<string>(['disque-de-frein']),
        })),
      } as any;
      return new GammeResponseBuilderService(
        makeTransformerMock(),
        rpcService,
        buyingGuideService,
        { getByPgId: jest.fn().mockResolvedValue(null) } as any,
        {
          resolve: jest.fn(() => ({
            title: 'Test Title', description: 'Test Desc', keywords: '', h1: 'H1', content: '',
          })),
        } as any,
        { getRelatedResources: jest.fn(() => Promise.resolve({ links: [], blocks: [] })) } as any,
        { run: jest.fn() } as any,
        { mode: jest.fn(() => 'off') } as any,
        guideLinkPolicy,
        internalLinking,
        r4ConsolidationOff,
        r1ProjectionOff,
      );
    };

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
          passesBuyingGuideAntiWikiGate: jest.fn(() => ({ ok: false, reasons: [] })),
          buildAutoBuyingGuideV1: jest.fn(() => makeAutoGuide()),
        } as any,
        { getByPgId: jest.fn().mockResolvedValue(opts.reference ?? null) } as any,
        {
          resolve: jest.fn(() => ({
            title: 'Test Title', description: 'Test Desc', keywords: '', h1: 'H1',
            content: opts.content ?? '',
          })),
        } as any,
        { getRelatedResources: jest.fn(() => Promise.resolve({ links: [], blocks: [] })) } as any,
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
        r1ProjectionOff,
      );

    const CONTENT = '<p>Voir <a href="/reference-auto/disque-de-frein">la définition</a>.</p>';
    const REFERENCE = {
      slug: 'disque-de-frein',
      title: 'Disque de frein',
      definition: 'Pièce du freinage.',
      roleMecanique: null,
      canonicalUrl: null,
    };

    it('texte R1 avec garde en panne → 1', async () => {
      const result = await build(r4Degraded, { content: CONTENT }).buildRpcV2Response('479');
      expect(result.performance.gamme_links_degraded).toBe(1);
    });

    it('carte référence avec garde en panne → 1', async () => {
      const result = await build(r4Degraded, { reference: REFERENCE }).buildRpcV2Response('479');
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
            { pg_id: 424, pg_alias: 'filtre-d-habitacle', pg_name: "Filtre d'habitacle", pg_pic: 'filtre-habitacle.webp' },
            { pg_id: 8, pg_alias: 'filtre-a-air', pg_name: 'Filtre à air', pg_pic: 'filtre-a-air.webp' },
          ],
        },
      };
    });
    rpcService.getGammeThumbnails = jest.fn(
      async () => new Map([[424, 'filtre-d-habitacle.webp']]),
    );
    const transformer = makeTransformerMock();
    const service = new GammeResponseBuilderService(
      transformer,
      rpcService,
      {
        getBuyingGuideContractV1: jest.fn(async () => null),
        toBuyingGuideV1: jest.fn(),
        passesBuyingGuideAntiWikiGate: jest.fn(() => ({ ok: false, reasons: [] })),
        buildAutoBuyingGuideV1: jest.fn(() => makeAutoGuide()),
      } as any,
      { getByPgId: jest.fn().mockResolvedValue(null) } as any,
      {
        resolve: jest.fn(() => ({
          title: 'Test Title', description: 'Test Desc', keywords: '', h1: 'H1', content: '',
        })),
      } as any,
      { getRelatedResources: jest.fn(() => Promise.resolve({ links: [], blocks: [] })) } as any,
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
      r1ProjectionOff,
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
            title: 'Test Title', description: 'Test Desc', keywords: '', h1: 'H1', content: '',
          })),
        } as any,
        { getRelatedResources: jest.fn(() => Promise.resolve({ links: [], blocks: [] })) } as any,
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
        r1ProjectionOff,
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
        passesBuyingGuideAntiWikiGate: jest.fn(() => ({ ok: true, reasons: [] })),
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

  // Lecture R1 de la fiche WIKI projetée (mandat KR) : le corps n'est remplacé
  // que sur un verdict prêt ; tout repli garde le corps servi, jamais vide.
  describe('corps R1 depuis la projection WIKI', () => {
    const SERVED =
      `<h2>Disque de frein : rôle</h2><p>${'s'.repeat(600)}</p>` +
      '<h2>Questions fréquentes</h2><details><summary>Q1</summary><p>R1</p></details>';
    const WIKI_HTML = `<h2>Rôle</h2>\n<p>${'w'.repeat(700)}</p>`;
    const linking = {
      resolveGammeAliasLinks: jest.fn(async (html: string) => html),
      resolveConseilsLinks: jest.fn(async (html: string) => html),
    } as any;

    const build = (r1Projection: unknown, transformer = makeTransformerMock()) =>
      new GammeResponseBuilderService(
        transformer,
        makeRpcServiceMock(),
        {
          getBuyingGuideContractV1: jest.fn(async () => null),
          toBuyingGuideV1: jest.fn(),
          passesBuyingGuideAntiWikiGate: jest.fn(() => ({ ok: false, reasons: [] })),
          buildAutoBuyingGuideV1: jest.fn(() => makeAutoGuide()),
        } as any,
        { getByPgId: jest.fn().mockResolvedValue(null) } as any,
        {
          resolve: jest.fn(() => ({
            title: 'Test Title', description: 'Test Desc', keywords: '', h1: 'H1',
            content: SERVED,
          })),
        } as any,
        { getRelatedResources: jest.fn(() => Promise.resolve({ links: [], blocks: [] })) } as any,
        { run: jest.fn() } as any,
        { mode: jest.fn(() => 'off') } as any,
        {
          getSnapshot: jest.fn(async () => ({
            consolidationEnabled: false,
            publishedGuideAliases: new Set<string>(),
            conseilsAliases: new Set<string>(),
          })),
        } as any,
        linking,
        r4ConsolidationOff,
        r1Projection as any,
      );

    const measures = {
      entityKey: 'gamme:disque-de-frein',
      projectionRole: 'R1_ROUTER',
      mappedCount: 2,
      invalidCount: 0,
      servedTextChars: 640,
      wikiTextChars: 700,
      servedFaqQuestions: 1,
      wikiFaqQuestions: 1,
      unansweredTopics: [] as string[],
    };

    it('gamme hors canary : corps servi inchangé, aucune décision demandée, réponse sans champ de projection', async () => {
      const r1 = { isTargeted: jest.fn(() => false), decide: jest.fn() };

      const result = await build(r1).buildRpcV2Response('479');

      expect(r1.isTargeted).toHaveBeenCalledWith('disque-de-frein');
      expect(r1.decide).not.toHaveBeenCalled();
      expect(result.hero.content).toBe(SERVED);
      expect(result).not.toHaveProperty('r1Projection');
    });

    it('gamme en canary, fiche retenue : le corps vient de la fiche, source exposée', async () => {
      const r1 = {
        isTargeted: jest.fn(() => true),
        decide: jest.fn(async () => ({
          ...measures,
          projectionStatus: 'READY_FOR_RENDER',
          servedBodySource: 'projection',
          fallbackReason: null,
          html: WIKI_HTML,
        })),
      };
      const transformer = makeTransformerMock();
      transformer.processEquipementiers = jest.fn(() => [{ title: 'BREMBO' }]) as any;

      const result = await build(r1, transformer).buildRpcV2Response('479');

      // La décision reçoit le corps servi aujourd'hui, pour la règle de repli.
      // et les réponses des blocs que la page affiche sans l'ancien texte. Aucun prix : aucun bloc n'en écrit.
      expect(r1.decide).toHaveBeenCalledWith('disque-de-frein', SERVED, {
        compatibilite: [expect.any(String)],
        marques: ['BREMBO'],
      });
      expect(result.hero.content).toBe(WIKI_HTML);
      // Le corps de la fiche passe par les mêmes gardes de liens que le corps servi.
      expect(linking.resolveGammeAliasLinks).toHaveBeenLastCalledWith(WIKI_HTML, 'indexable');
      expect(result.r1Projection).toEqual({
        role: 'R1_ROUTER',
        status: 'READY_FOR_RENDER',
        servedBodySource: 'projection',
        fallbackReason: null,
        servedTextChars: 640,
        wikiTextChars: 700,
        servedFaqQuestions: 1,
        wikiFaqQuestions: 1,
        unansweredTopics: [],
      });
    });

    it('gamme en canary, sujet sans réponse : repli, corps servi gardé en entier, cause exposée', async () => {
      const r1 = {
        isTargeted: jest.fn(() => true),
        decide: jest.fn(async () => ({
          ...measures,
          wikiTextChars: 120,
          projectionStatus: 'FALLBACK',
          servedBodySource: 'legacy',
          fallbackReason: 'TOPIC_UNANSWERED',
          unansweredTopics: ['prix'],
        })),
      };

      const result = await build(r1).buildRpcV2Response('479');

      expect(result.hero.content).toBe(SERVED);
      expect(result.hero.content.length).toBeGreaterThan(600);
      expect(result.r1Projection).toMatchObject({
        status: 'FALLBACK',
        servedBodySource: 'legacy',
        fallbackReason: 'TOPIC_UNANSWERED',
        unansweredTopics: ['prix'],
        wikiTextChars: 120,
        servedTextChars: 640,
      });
    });
  });
});
