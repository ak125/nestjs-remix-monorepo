import { CACHE_KEY_METADATA } from '@nestjs/cache-manager';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { CatalogHierarchyService } from './catalog-hierarchy.service';
import { CatalogController } from '../catalog.controller';

jest.mock('@repo/database-types', () => ({
  TABLES: { catalog_gamme: 'catalog_gamme', pieces_gamme: 'pieces_gamme' },
}));
jest.mock('@database/services/supabase-base.service', () => ({
  SupabaseBaseService: class {},
}));
jest.mock('@cache/cache.service', () => ({ CacheService: class {} }));
jest.mock('../catalog.service', () => ({ CatalogService: class {} }));
jest.mock('./homepage-rpc.service', () => ({ HomepageRpcService: class {} }));
jest.mock('@auth/is-admin.guard', () => ({ IsAdminGuard: class {} }));
jest.mock('@security/rpc-gate/rpc-gate.service', () => ({
  RpcGateService: class {},
}));

const rpc = 'get_homepage_family_gammes';
function setup() {
  const cache = {
    get: jest.fn().mockResolvedValue(null),
    set: jest.fn().mockResolvedValue(undefined),
  };
  const service = new CatalogHierarchyService(cache as never, {} as never);
  const callRpc = jest.fn().mockResolvedValue({
    data: [
      { pg_id: 2, pg_name: 'B', pg_alias: 'b' },
      { pg_id: 1, pg_name: 'A', pg_alias: 'a' },
    ],
    error: null,
  });
  const links = {
    select: jest.fn().mockReturnThis(),
    eq: jest.fn().mockResolvedValue({ data: [] }),
  };
  const from = jest.fn().mockReturnValue(links);
  Object.defineProperties(service, {
    supabase: { value: { from } },
    callRpc: { value: callRpc },
    isReadOnlyMode: { value: true },
  });
  const controller = new CatalogController({} as never, service, {} as never);
  return { cache, controller, callRpc, from, links };
}
describe('Complément propre à l’accueil', () => {
  it('garde la requête et le cache habituels hors accueil', async () => {
    const { cache, links, controller, callRpc } = setup();
    await expect(controller.getFamilyGammes('13')).resolves.toEqual({
      success: true,
      gammes: [],
    });
    expect(links.eq).toHaveBeenCalledWith('mc_mf_id', '13');
    expect(cache.get).toHaveBeenCalledWith('catalog:family-gammes:13');
    expect(callRpc).not.toHaveBeenCalled();
  });
  it('en lecture seule utilise la fonction publique sans lecture directe et garde son ordre', async () => {
    const { controller, callRpc, from, cache } = setup();
    const result = await controller.getFamilyGammes('13', 'homepage');
    expect(callRpc).toHaveBeenCalledWith(
      rpc,
      { p_family_id: 13 },
      { source: 'api', role: 'anon' },
    );
    expect(from).not.toHaveBeenCalled();
    expect(cache.get).not.toHaveBeenCalled();
    expect(cache.set).not.toHaveBeenCalled();
    expect(result).toMatchObject({
      scope: 'homepage',
      familyId: 13,
      success: true,
      gammes: [{ pg_name: 'B' }, { pg_name: 'A' }],
    });
  });
  it('redemande les gammes publiables après un retrait, sans réutiliser le résultat précédent', async () => {
    const { controller, cache, callRpc } = setup();
    cache.get.mockImplementation(async () => cache.set.mock.calls[0]?.[1]);
    const first = await controller.getFamilyGammes('13', 'homepage');
    expect(first.gammes).toHaveLength(2);
    callRpc.mockResolvedValueOnce({
      data: [{ pg_id: 1, pg_name: 'A', pg_alias: 'a' }],
      error: null,
    });
    const second = await controller.getFamilyGammes('13', 'homepage');
    expect(second.gammes.map((g) => g.pg_id)).toEqual([1]);
    expect(callRpc).toHaveBeenCalledTimes(2);
  });
  it('ne conserve pas de réponse HTTP du complément et garde la clé Express habituelle sinon', () => {
    const { controller } = setup();
    const key = Reflect.getMetadata(
      CACHE_KEY_METADATA,
      controller.getFamilyGammes,
    );
    const setHeader = jest.fn();
    const url = '/api/catalog/family-gammes/13';
    const ctx = (scope?: string) => ({
      switchToHttp: () => ({
        getRequest: () => ({
          query: { scope },
          originalUrl: url,
          method: 'GET',
        }),
        getResponse: () => ({ setHeader }),
      }),
    });
    expect(key(ctx())).toBe(url);
    expect(setHeader).not.toHaveBeenCalled();
    expect(key(ctx('homepage'))).toBeUndefined();
    expect(setHeader).toHaveBeenCalledWith('Cache-Control', 'no-store');
  });
  it('convertit un identifiant texte en entier et rejette les valeurs hors plage', async () => {
    const { controller, callRpc } = setup();
    const gamme = { pg_name: 'Filtre', pg_alias: 'filtre' };
    callRpc
      .mockResolvedValueOnce({ data: [{ ...gamme, pg_id: '7' }] })
      .mockResolvedValueOnce({
        data: [{ ...gamme, pg_id: '9007199254740992' }],
      });
    await expect(
      controller.getFamilyGammes('13', 'homepage'),
    ).resolves.toMatchObject({ gammes: [{ pg_id: 7 }] });
    await expect(
      controller.getFamilyGammes('13', 'homepage'),
    ).rejects.toMatchObject({ status: 503 });
  });
  it('accepte une liste réellement vide', async () => {
    const { controller, callRpc } = setup();
    callRpc.mockResolvedValueOnce({ data: [], error: null });
    await expect(
      controller.getFamilyGammes('13', 'homepage'),
    ).resolves.toMatchObject({ success: true, gammes: [] });
  });
  it.each([
    { data: null, error: { code: '42501' } },
    { data: null, error: { code: 'PGRST202' } },
    { data: null, error: null },
    { data: [{}], error: null },
  ])(
    'signale la panne ou la réponse invalide sans succès vide %j',
    async (reply) => {
      const { controller, callRpc, cache, from } = setup();
      callRpc.mockResolvedValueOnce(reply);
      await expect(
        controller.getFamilyGammes('13', 'homepage'),
      ).rejects.toMatchObject({
        status: 503,
        message: 'Complément du catalogue indisponible',
      });
      expect(cache.set).not.toHaveBeenCalled();
      expect(from).not.toHaveBeenCalled();
    },
  );
  it.each(['13xyz', '2147483648'])(
    'rejette l’identifiant invalide %s',
    async (id) => {
      const { controller, callRpc, from } = setup();
      expect((await controller.getFamilyGammes(id, 'homepage')).success).toBe(
        false,
      );
      expect(callRpc).not.toHaveBeenCalled();
      expect(from).not.toHaveBeenCalled();
    },
  );
});
describe('Contrat SQL hors connexion', () => {
  const backend = join(__dirname, '../../../..');
  const stem = join(
    backend,
    'supabase/migrations/20261226215500_get_homepage_family_gammes',
  );
  const sql = readFileSync(stem + '.sql', 'utf8');
  it('borne la lecture à une famille visible et aux gammes publiables', () => {
    for (const filter of [
      'cg.mc_mf_prime::text = f.mf_id::text',
      'f.mf_id::text = p_family_id::text',
      "f.mf_display = '1'",
      "pg.pg_display = '1'",
      "pg.pg_level = '1'",
      'pg.pg_id::text = links.id',
      'GROUP BY cg.mc_pg_id::text',
    ])
      expect(sql).toContain(filter);
  });
  it('limite les droits sur la nouvelle fonction et fournit le retrait', () => {
    expect(sql).toMatch(
      /STABLE\s+SECURITY DEFINER\s+SET search_path = pg_catalog, pg_temp/,
    );
    expect(sql).toContain(
      'REVOKE ALL ON FUNCTION public.' +
        rpc +
        '(integer) FROM PUBLIC, anon, authenticated;',
    );
    expect(sql.match(/GRANT .*;/g)).toEqual([
      'GRANT EXECUTE ON FUNCTION public.' +
        rpc +
        '(integer) TO anon, service_role;',
    ]);
    expect(readFileSync(stem + '.down.sql', 'utf8')).toContain(
      'DROP FUNCTION IF EXISTS public.' + rpc + '(integer);',
    );
    const acl = JSON.parse(
      readFileSync(join(backend, 'governance/rpc/rpc_allowlist.json'), 'utf8'),
    );
    expect(acl.functions).toContainEqual(
      expect.objectContaining({ name: rpc, volatility: 'STABLE' }),
    );
  });
});
