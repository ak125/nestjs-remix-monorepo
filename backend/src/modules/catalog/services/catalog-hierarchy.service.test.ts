import { TABLES } from '@repo/database-types';
import { CatalogHierarchyService } from './catalog-hierarchy.service';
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

it('limits overlapping offline hierarchy reads, drops failures and never queues a cache fill', async () => {
  const cache = {
    isOffline: true,
    get: jest.fn(),
    set: jest.fn(),
    del: jest.fn(),
  };
  const service = new CatalogHierarchyService(cache as never);
  const families = jest
    .fn()
    .mockResolvedValueOnce({ error: { message: 'unavailable' } })
    .mockResolvedValue({ data: [] });
  const from = jest.fn((t: string) => ({
    select: () =>
      t === TABLES.catalog_family
        ? { eq: families }
        : t === TABLES.pieces_gamme
          ? { in: async () => ({ data: [] }) }
          : Promise.resolve({ data: [] }),
  }));
  Object.assign(service, { supabase: { from } });
  const results = await Promise.allSettled([
    service.getHierarchy(),
    service.getHierarchy(),
  ]);
  expect(results.map((r) => r.status)).toEqual(['rejected', 'rejected']);
  expect(families).toHaveBeenCalledTimes(1);
  const a = service.getHierarchy();
  const b = service.getHierarchy();
  await service.invalidateCache();
  await Promise.all([a, b, service.getHierarchy()]);
  expect(families).toHaveBeenCalledTimes(3);
  expect(cache.del).toHaveBeenCalledWith('catalog:families:v2');
  expect(cache.get).not.toHaveBeenCalled();
  expect(cache.set).not.toHaveBeenCalled();
  cache.isOffline = false;
  cache.get.mockResolvedValue({ success: true, catalog: { families: [] } });
  await service.getHierarchy();
  expect(cache.get).toHaveBeenCalledWith('catalog:families:v2');
  expect(families).toHaveBeenCalledTimes(3);
});
