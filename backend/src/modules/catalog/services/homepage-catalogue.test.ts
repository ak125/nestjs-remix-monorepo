import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { CatalogHierarchyService } from './catalog-hierarchy.service';
import { HomepageRpcService } from './homepage-rpc.service';

jest.mock('@repo/database-types', () => ({
  TABLES: {
    catalog_family: 'families',
    catalog_gamme: 'links',
    pieces_gamme: 'gammes',
  },
}));
jest.mock('@database/services/supabase-base.service', () => ({
  SupabaseBaseService: class {},
}));
jest.mock('@cache/cache.service', () => ({ CacheService: class {} }));
jest.mock('@security/rpc-gate/rpc-gate.service', () => ({
  RpcGateService: class {},
}));

const cache = () => ({
  get: jest.fn().mockResolvedValue(null),
  set: jest.fn().mockResolvedValue(undefined),
  del: jest.fn().mockResolvedValue(undefined),
});

it('ne relit pas les anciennes familles et invalide bien la clé réchauffée', async () => {
  const c = cache();
  const service = new HomepageRpcService(c as never, {} as never);
  const data = { success: true, catalog: { families: [] } };
  Object.assign(service, { callRpc: jest.fn().mockResolvedValue({ data }) });
  await expect(service.getHomepageFamilies()).resolves.toEqual(data);
  await service.invalidateCache();
  const key = c.get.mock.calls[0][0];
  expect(key).not.toBe('homepage:families:v2');
  expect(c.set).toHaveBeenCalledWith(key, data, expect.any(Number));
  expect(c.del).toHaveBeenCalledWith(key);
});

it('filtre les liens publics par famille, garde le niveau 2 et compte les gammes distinctes', async () => {
  const c = cache();
  const service = new CatalogHierarchyService(c as never, {} as never);
  const rows = [
    { pg_id: 402, pg_display: '1', pg_level: '1' },
    { pg_id: 903, pg_display: '1', pg_level: '2' },
    { pg_id: 74, pg_display: '0', pg_level: '1' },
    { pg_id: 17, pg_display: '0', pg_level: '2' },
    { pg_id: 200, pg_display: '1', pg_level: '0' },
  ];
  const links = [...rows, rows[1]].map((g, i) => ({
    mc_mf_prime: '2',
    mc_pg_id: String(g.pg_id),
    mc_sort: String(i + 1),
  }));
  const from = (table: string) => {
    let data: Record<string, unknown>[] =
      table === 'families'
        ? [
            { mf_id: '2', mf_display: '1' },
            { mf_id: '3', mf_display: '1' },
          ]
        : table === 'links'
          ? [...links, { mc_mf_prime: '3', mc_pg_id: '903', mc_sort: '2' }]
          : rows;
    return {
      get data() {
        return data;
      },
      select() {
        return this;
      },
      eq(key: string, value: string) {
        data = data.filter((r) => r[key] === value);
        return this;
      },
      in(key: string, values: string[]) {
        data = data.filter((r) => values.includes(String(r[key])));
        return this;
      },
    };
  };
  Object.defineProperty(service, 'supabase', { value: { from } });
  const { catalog } = await service.getHierarchy();
  expect(catalog.families.map((f) => f.gammes.map((g) => g.pg_id))).toEqual([
    [402, 903],
    [903],
  ]);
  expect(catalog.families.map((f) => f.gammes_count)).toEqual([2, 1]);
  await service.invalidateCache();
  const key = c.get.mock.calls[0][0];
  expect(key).not.toBe('catalog:families:v2');
  expect(c.del).toHaveBeenCalledWith(key);
});

it('emploie le même complément pour les listes et compteurs du chargeur, sans élargir les droits', () => {
  const migration = join(
    __dirname,
    '../../../../supabase/migrations/20261227192000_homepage_public_gammes',
  );
  const sql = readFileSync(migration + '.sql', 'utf8');
  expect(sql).toContain("pg.pg_level IN ('1', '2')");
  expect(sql).toContain("pg.pg_display = '1'");
  expect(sql).toContain("f.mf_display = '1'");
  expect(sql).toContain('cg.mc_mf_prime::text = f.mf_id::text');
  expect(sql).toContain('GROUP BY cg.mc_pg_id::text');
  expect(sql).toContain('public.get_homepage_family_gammes(f.mf_id::integer)');
  expect(sql).toContain('jsonb_array_length(gammes)');
  expect(sql.match(/SET search_path = pg_catalog, pg_temp/g)).toHaveLength(2);
  expect(sql.match(/GRANT .*;/g)).toEqual([
    'GRANT EXECUTE ON FUNCTION public.get_homepage_family_gammes(integer) TO anon, service_role;',
  ]);
  expect(sql).toContain('FROM PUBLIC, anon, authenticated;');
  const down = readFileSync(migration + '.down.sql', 'utf8');
  expect(down).toContain("pg.pg_level = '1'");
  expect(down).toContain('public.get_homepage_families()');
});
