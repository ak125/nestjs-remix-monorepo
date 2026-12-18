process.env.SUPABASE_URL = process.env.SUPABASE_URL || 'http://localhost:54321';
process.env.SUPABASE_SERVICE_ROLE_KEY =
  process.env.SUPABASE_SERVICE_ROLE_KEY || 'test-service-role-key';

import { RmBuilderService } from '../../rm';

/**
 * Contrat que le contrôle d'offre du diagnostic attend de la page R2 :
 * avec `observe: false`, la lecture ne déclenche pas l'observation SEO
 * fantôme ; sans l'option, la page servie garde son observation.
 */
const processedSeo = {
  success: true,
  h1: 'h',
  title: 't',
  description: 'd',
  content: 'c',
  preview: 'p',
  keywords: null,
};

// Objet neuf à chaque lecture : le service retire seo_raw et seo_context.
function rpcData() {
  return {
    success: true,
    products: [{ id: 1 }],
    count: 1,
    minPrice: 10,
    grouped_pieces: [],
    vehicleInfo: {},
    gamme: { pg_name: 'Plaquette de frein', pg_alias: 'plaquette-de-frein' },
    seo: {},
    oemRefs: [],
    crossSelling: [],
    filters: { brands: [], qualities: [], sides: [], price_range: {} },
    validation: {},
    duration_ms: 0,
    seo_raw: {
      h1: 'h',
      title: 't',
      description: 'd',
      content: 'c',
      preview: 'p',
    },
    seo_context: {
      type_id: '19052',
      pg_id: '402',
      mf_id: '1',
      marque_name: 'Renault',
      marque_alias: 'renault',
      modele_name: 'Clio III',
      modele_alias: 'clio-iii',
      type_name: '1.5 dCi',
      type_alias: '1-5-dci',
      type_power_ps: '86',
    },
  };
}

function buildService() {
  const dummy = {} as never;
  const observe = jest.fn();
  const service = new RmBuilderService(
    {
      get: jest.fn().mockResolvedValue(null),
      set: jest.fn(),
      getGeneration: jest.fn().mockResolvedValue(1),
    } as never, // CacheService
    { processTemplates: jest.fn().mockResolvedValue(processedSeo) } as never, // SeoTemplateService
    dummy, // RpcGateService : callRpc est remplacé
    { observe } as never, // SeoShadowObservatory
  );
  const internals = service as unknown as {
    callRpc: jest.Mock;
    loadSeoCtxSwitches: jest.Mock;
  };
  internals.callRpc = jest.fn(async () => ({ data: rpcData(), error: null }));
  internals.loadSeoCtxSwitches = jest.fn().mockResolvedValue({});
  return { service, observe };
}

describe('RmBuilderService.getPageCompleteV2 : option observe', () => {
  it('observe: false lit la page sans observation SEO fantôme', async () => {
    const { service, observe } = buildService();

    const page = await service.getPageCompleteV2({
      gamme_id: 402,
      vehicle_id: 19052,
      observe: false,
    });

    expect(page.success).toBe(true);
    expect(page.seo).toMatchObject({ title: 't', h1: 'h' });
    expect(observe).not.toHaveBeenCalled();
  });

  it("sans l'option, la page servie est observée une fois", async () => {
    const { service, observe } = buildService();

    await service.getPageCompleteV2({ gamme_id: 402, vehicle_id: 19052 });

    expect(observe).toHaveBeenCalledTimes(1);
    expect(observe.mock.calls[0][0]).toMatchObject({
      surface: 'R1_GAMME_VEHICLE_ROUTER',
      entityId: '402:19052',
    });
  });
});
