import { HomepageRpcService } from './homepage-rpc.service';

jest.mock('@database/services/supabase-base.service', () => ({
  SupabaseBaseService: class {},
}));
function setup() {
  const cache = {
    isOffline: false,
    get: jest.fn().mockResolvedValue(null),
    set: jest.fn().mockResolvedValue(undefined),
    del: jest.fn().mockResolvedValue(undefined),
  };
  const data = { success: true, catalog: { families: [] } };
  const rpc = jest.fn().mockResolvedValue({ data, error: null });
  const service = new HomepageRpcService(cache as never, {} as never);
  Object.assign(service, { callRpc: rpc });
  return { service, cache, data, rpc };
}

it('invalide la même clé que celle lue et remplie par le SSR', async () => {
  const { service, cache } = setup();
  await service.getHomepageFamilies();
  const key = 'homepage:families:v2';
  expect(cache.get).toHaveBeenCalledWith(key);
  expect(cache.set).toHaveBeenCalledWith(key, expect.any(Object), 1800);
  await service.invalidateCache();
  expect(cache.del).toHaveBeenCalledWith(key);
  expect(cache.del).toHaveBeenCalledWith('homepage:below-fold:v2');
  expect(cache.del).toHaveBeenCalledWith('homepage:rpc:v1');
});

it('évite la file Redis pendant la reconnexion puis réutilise le cache', async () => {
  const { service, cache, data, rpc } = setup();
  cache.isOffline = true;
  expect(await service.getHomepageFamilies()).toEqual(data);
  expect(cache.get).not.toHaveBeenCalled();
  expect(cache.set).not.toHaveBeenCalled();
  cache.isOffline = false;
  cache.get.mockResolvedValue(data);
  await service.getHomepageFamilies();
  expect(rpc).toHaveBeenCalledTimes(1);
});

it('partage seulement les lectures simultanées hors ligne et libère après erreur', async () => {
  const { service, cache, rpc, data } = setup();
  cache.isOffline = true;
  rpc.mockResolvedValueOnce({ error: { message: 'indisponible' } });
  const batch = await Promise.allSettled([
    service.getHomepageFamilies(),
    service.getHomepageFamilies(),
  ]);
  expect(batch.map((x) => x.status)).toEqual(['rejected', 'rejected']);
  expect(rpc).toHaveBeenCalledTimes(1);
  await expect(service.getHomepageFamilies()).resolves.toEqual(data);
  expect(rpc).toHaveBeenCalledTimes(2);
  expect(cache.set).not.toHaveBeenCalled();
});
