import { TABLES } from '@repo/database-types';
import { CatalogHierarchyService } from './catalog-hierarchy.service';
import { CatalogController } from '../catalog.controller';
jest.mock('@repo/database-types', () => ({
  TABLES: {
    catalog_family: 'catalog_family',
    catalog_gamme: 'catalog_gamme',
    pieces_gamme: 'pieces_gamme',
  },
}));

jest.mock('@database/services/supabase-base.service', () => ({
  SupabaseBaseService: class {},
}));
jest.mock('@cache/cache.service', () => ({ CacheService: class {} }));
jest.mock('../catalog.service', () => ({ CatalogService: class {} }));
jest.mock('./homepage-rpc.service', () => ({ HomepageRpcService: class {} }));
jest.mock('@auth/is-admin.guard', () => ({ IsAdminGuard: class {} }));

function setup(visible = true) {
  const cache = {
    get: jest.fn().mockResolvedValue(null),
    set: jest.fn().mockResolvedValue(undefined),
  };
  const family = {
    select: jest.fn().mockReturnThis(),
    eq: jest.fn().mockReturnThis(),
    maybeSingle: jest
      .fn()
      .mockResolvedValue({ data: visible ? { mf_id: '13' } : null }),
  };
  const links = {
    select: jest.fn().mockReturnThis(),
    eq: jest.fn().mockResolvedValue({
      data: [
        { mc_pg_id: '1', mc_sort: '2' },
        { mc_pg_id: '2', mc_sort: '1' },
      ],
    }),
  };
  const parts = {
    select: jest.fn().mockReturnThis(),
    in: jest.fn().mockReturnThis(),
    eq: jest.fn().mockReturnThis(),
    data: [
      { pg_id: '1', pg_name: 'A', pg_alias: 'a' },
      { pg_id: '2', pg_name: 'B', pg_alias: 'b' },
    ],
  };
  const from = jest.fn((table: string) => {
    if (table === TABLES.catalog_family) return family;
    if (table === TABLES.catalog_gamme) return links;
    if (table === TABLES.pieces_gamme) return parts;
    throw Error('table inattendue');
  });
  const service = new CatalogHierarchyService(cache as never);
  Object.defineProperty(service, 'supabase', { value: { from } });
  const controller = new CatalogController({} as never, service, {} as never);
  return { cache, links, parts, from, family, controller };
}
describe('Gammes publiées de la famille de l’accueil', () => {
  it('garde le périmètre et le cache historiques par défaut', async () => {
    const { cache, links, controller } = setup();
    const result = await controller.getFamilyGammes('13');
    expect(links.eq).toHaveBeenCalledWith('mc_mf_id', '13');
    expect(cache.get).toHaveBeenCalledWith('catalog:family-gammes:13');
    expect(result).not.toHaveProperty('scope');
  });
  it('utilise mc_mf_prime comme get_homepage_families, avec les filtres de publication', async () => {
    const { cache, links, controller, parts, family } = setup();
    const result = await controller.getFamilyGammes('13', 'homepage');
    expect(family.eq).toHaveBeenCalledWith('mf_display', '1');
    expect(family.eq).toHaveBeenCalledWith('mf_id', '13');
    expect(links.eq).toHaveBeenCalledWith('mc_mf_prime', '13');
    expect(parts.in).toHaveBeenCalledWith('pg_id', ['1', '2']);
    expect(parts.eq).toHaveBeenCalledWith('pg_display', '1');
    expect(parts.eq).toHaveBeenCalledWith('pg_level', '1');
    expect(cache.get).toHaveBeenCalledWith('catalog:homepage-family-gammes:13');
    expect(cache.set).toHaveBeenCalledWith(
      'catalog:homepage-family-gammes:13',
      expect.any(Array),
      1800,
    );
    expect(result).toMatchObject({
      scope: 'homepage',
      familyId: 13,
      success: true,
      gammes: [{ pg_name: 'B' }, { pg_name: 'A' }],
    });
  });
  it('ne charge aucune gamme pour une famille masquée', async () => {
    const { links, cache, controller } = setup(false);
    expect((await controller.getFamilyGammes('13', 'homepage')).gammes).toEqual(
      [],
    );
    expect(links.eq).not.toHaveBeenCalled();
    expect(cache.set).not.toHaveBeenCalled();
  });
  it.each(['famille', 'liens', 'gammes'])(
    'signale la panne de lecture %s sans succès vide ni mise en cache',
    async (step) => {
      const { family, links, parts, cache, controller } = setup();
      const failure = {
        data: null,
        error: { code: '42501', message: 'lecture refusée' },
      };
      if (step === 'famille') family.maybeSingle.mockResolvedValueOnce(failure);
      if (step === 'liens') links.eq.mockResolvedValueOnce(failure);
      if (step === 'gammes') Object.assign(parts, failure);
      await expect(
        controller.getFamilyGammes('13', 'homepage'),
      ).rejects.toMatchObject({
        status: 503,
        message: 'Complément du catalogue indisponible',
      });
      expect(cache.set).not.toHaveBeenCalled();
    },
  );
  it('accepte une liste de liens réellement vide', async () => {
    const { links, controller } = setup();
    links.eq.mockResolvedValueOnce({ data: [], error: null });
    await expect(
      controller.getFamilyGammes('13', 'homepage'),
    ).resolves.toMatchObject({ success: true, gammes: [] });
  });
  it('conserve le comportement historique hors accueil en cas de refus de lecture', async () => {
    const { links, controller } = setup();
    links.eq.mockResolvedValueOnce({ data: null, error: { code: '42501' } });
    await expect(controller.getFamilyGammes('13')).resolves.toEqual({
      success: true,
      gammes: [],
    });
  });
  it('rejette un identifiant ambigu côté accueil', async () => {
    const { from, controller } = setup();
    expect(
      (await controller.getFamilyGammes('13xyz', 'homepage')).success,
    ).toBe(false);
    expect(from).not.toHaveBeenCalled();
  });
});
