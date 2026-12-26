/**
 * Les listes du plan de site par famille sont liées à pieces_gamme.pg_id.
 *
 * Invariant : renommer une gamme (accent, pluriel) ne change ni les gammes ni
 * les adresses d'une liste. Avant, la recherche comparait pg_name mot pour mot :
 * « Crémaillière de direction » corrigé en « Crémaillère » sortait la gamme 286.
 *
 * Client Supabase factice qui applique vraiment .in() et .eq(). Pas d'I/O.
 */

import { HubsClusterService } from './sitemap-v10-hubs-cluster.service';
import { FAMILY_CLUSTERS } from './sitemap-v10-hubs.types';
import { SitemapV10PiecesService } from './sitemap-v10-pieces.service';
import { invalidateValidTypeIdsCache } from '../helpers/auto-type-valid-ids.helper';

type Row = Record<string, unknown>;

const gamme = (pg_id: number, pg_name: string): Row => ({
  pg_id,
  pg_name,
  pg_display: '1',
  pg_relfollow: '1',
});

const ANCIENS_NOMS = [
  gamme(286, 'Crémaillière de direction'),
  gamme(234, "Emetteur d'embrayage"),
  gamme(566, 'Arbre à came'),
  gamme(471, 'Evaporateur de climatisation'),
];
const NOUVEAUX_NOMS = [
  gamme(286, 'Crémaillère de direction'),
  gamme(234, "Émetteur d'embrayage"),
  gamme(566, 'Arbre à cames'),
  gamme(471, 'Évaporateur de climatisation'),
];

const LINKS: Row[] = [286, 234, 566, 471].map((id) => ({
  map_pg_alias: `gamme-${id}`,
  map_pg_id: id,
  map_marque_alias: 'renault',
  map_marque_id: 140,
  map_modele_alias: 'clio',
  map_modele_id: 50,
  map_type_alias: '1-5-dci',
  map_type_id: 100,
  map_has_item: 9,
}));

function fakeSupabase(gammes: Row[]) {
  const tables: Record<string, Row[]> = {
    pieces_gamme: gammes,
    __sitemap_p_link: LINKS,
    auto_type: [{ type_id_i: 100, type_modele_id: '50' }],
  };
  return {
    from(table: string) {
      let rows = tables[table] ?? [];
      const builder = {
        select: () => builder,
        order: () => builder,
        limit: () => builder,
        gt: () => builder,
        in: (column: string, values: unknown[]) => {
          rows = rows.filter(
            (r) =>
              values.includes(r[column]) || values.includes(String(r[column])),
          );
          return builder;
        },
        eq: (column: string, value: unknown) => {
          if (table === 'pieces_gamme')
            rows = rows.filter((r) => r[column] === value);
          return builder;
        },
        maybeSingle: async () => ({ data: null, error: null }),
        range: async (from: number, to: number) => ({
          data: rows.slice(from, to + 1),
          error: null,
        }),
        then: (resolve: (value: { data: Row[]; error: null }) => unknown) =>
          resolve({ data: rows, error: null }),
      };
      return builder;
    },
  };
}

function service<T>(prototype: object, gammes: Row[], extra: Row = {}): T {
  const svc = Object.create(prototype) as Record<string, unknown>;
  Object.assign(svc, {
    supabase: fakeSupabase(gammes),
    logger: {
      log: jest.fn(),
      warn: jest.fn(),
      error: jest.fn(),
      debug: jest.fn(),
    },
    BASE_URL: 'https://example.test',
    ...extra,
  });
  return svc as T;
}

async function hubUrls(gammes: Row[]): Promise<Record<string, string[]>> {
  const svc = service<{
    collectFamilyUrlsWithMetadata(
      config: unknown,
    ): Promise<{ urls: Array<{ url: string }> }>;
  }>(HubsClusterService.prototype, gammes);
  const out: Record<string, string[]> = {};
  for (const [family, config] of Object.entries(FAMILY_CLUSTERS)) {
    const { urls } = await svc.collectFamilyUrlsWithMetadata(config);
    if (urls.length > 0) out[family] = urls.map((u) => u.url);
  }
  return out;
}

async function familySitemapUrls(
  gammes: Row[],
  family: string,
): Promise<string[]> {
  const written: string[] = [];
  const svc = service<SitemapV10PiecesService>(
    SitemapV10PiecesService.prototype,
    gammes,
    {
      resolveMinItemsThreshold: async () => 5,
      dataService: { getProcessedUrlsCache: () => null },
      xmlService: {
        writeFamilySitemapFile: async (
          _f: string,
          name: string,
          urls: Array<{ url: string }>,
        ) => {
          written.push(...urls.map((u) => u.url));
          return name;
        },
      },
    },
  );
  const result = await svc.generateByFamily(family);
  expect(result.success).toBe(true);
  return written;
}

beforeEach(() => {
  invalidateValidTypeIdsCache();
});

describe('Plan de site par famille — clé pg_id', () => {
  it('renommer les gammes 286, 234, 566 et 471 ne change aucune liste', async () => {
    const avant = await hubUrls(ANCIENS_NOMS);
    expect(Object.keys(avant)).toEqual([
      'direction',
      'embrayage',
      'moteur',
      'climatisation',
    ]);
    expect(avant.direction).toHaveLength(1);
    expect(avant.direction[0]).toContain('/pieces/gamme-286-286/');
    expect(await hubUrls(NOUVEAUX_NOMS)).toEqual(avant);
  });

  it.each([
    ['direction', 286],
    ['embrayage', 234],
    ['moteur', 566],
    ['climatisation', 471],
  ])(
    'sitemap-%s.xml garde la gamme %i après le renommage',
    async (family, id) => {
      const avant = await familySitemapUrls(ANCIENS_NOMS, family);
      expect(avant).toHaveLength(1);
      expect(avant[0]).toContain(`gamme-${id}-${id}/`);
      expect(await familySitemapUrls(NOUVEAUX_NOMS, family)).toEqual(avant);
    },
  );

  it('identifiants entiers positifs, sans doublon dans une famille', () => {
    for (const config of Object.values(FAMILY_CLUSTERS)) {
      const ids = config.subcategories.flatMap((s) => s.gamme_ids);
      expect(ids.every((id) => Number.isInteger(id) && id > 0)).toBe(true);
      expect(new Set(ids).size).toBe(ids.length);
    }
  });
});
