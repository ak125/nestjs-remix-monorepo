import { SearchSimpleService } from '../../src/modules/search/services/search-simple.service';

// Mandat IA : /search rend la même gamme avec ou sans accent, quels que soient la
// casse, les espaces et l'apostrophe. Client PostgREST simulé, aucun accès réseau.
// Comme PostgreSQL, son `ilike` ignore la casse mais pas les accents, et une
// lecture ne rend jamais plus de 1000 lignes.
jest.mock('@repo/database-types', () => ({
  TABLES: new Proxy({}, { get: (_target, name) => name }),
}));
jest.mock('@database/services/supabase-base.service', () => ({
  SupabaseBaseService: class {},
}));

type Row = Record<string, unknown>;
type SearchResultData = {
  items: Array<{ reference: string; categoryId: number }>;
  total: number;
  fallbackType?: string;
  matchedGammes?: Array<{ id: number; name: string }>;
};
const MAX_ROWS = 1000;

const likeToRegExp = (pattern: string) =>
  new RegExp(
    `^${pattern.replace(
      /\\(.)|([%_])|([.*+?^${}()|[\]])/g,
      (_m, escaped, wildcard, special) =>
        wildcard
          ? wildcard === '%'
            ? '.*'
            : '.'
          : (escaped ?? special).replace(/[.*+?^${}()|[\]\\]/g, '\\$&'),
    )}$`,
    'isu',
  );

class FakeQuery {
  private filters: Array<(row: Row) => boolean> = [];
  private orders: Array<{ column: string; ascending: boolean }> = [];
  private from = 0;
  private size = MAX_ROWS;

  constructor(
    private readonly rows: Row[],
    private readonly error: unknown,
  ) {}

  select() {
    return this;
  }
  eq(column: string, value: unknown) {
    this.filters.push((row) => String(row[column]) === String(value));
    return this;
  }
  in(column: string, values: unknown[]) {
    const accepted = new Set(values.map(String));
    this.filters.push((row) => accepted.has(String(row[column])));
    return this;
  }
  ilike(column: string, pattern: string) {
    const regexp = likeToRegExp(pattern);
    this.filters.push((row) => regexp.test(String(row[column])));
    return this;
  }
  or(expression: string) {
    const conditions = [
      ...expression.matchAll(/(\w+)\.ilike\."((?:\\.|[^"\\])*)"/g),
    ].map(([, column, quoted]) => ({
      column,
      regexp: likeToRegExp(quoted.replace(/\\(.)/g, '$1')),
    }));
    this.filters.push((row) =>
      conditions.some(({ column, regexp }) => regexp.test(String(row[column]))),
    );
    return this;
  }
  order(column: string, options?: { ascending?: boolean }) {
    this.orders.push({ column, ascending: options?.ascending ?? true });
    return this;
  }
  limit(size: number) {
    this.size = Math.min(size, MAX_ROWS);
    return this;
  }
  range(from: number, to: number) {
    this.from = from;
    this.size = Math.min(to - from + 1, MAX_ROWS);
    return this;
  }
  then<A, B>(
    onFulfilled?: (value: { data: Row[] | null; error: unknown }) => A,
    onRejected?: (reason: unknown) => B,
  ) {
    const data = this.rows
      .filter((row) => this.filters.every((accepts) => accepts(row)))
      .sort((a, b) => {
        for (const { column, ascending } of this.orders) {
          const delta = String(a[column]).localeCompare(
            String(b[column]),
            'en',
            { numeric: true },
          );
          if (delta !== 0) return ascending ? delta : -delta;
        }
        return 0;
      })
      .slice(this.from, this.from + this.size);
    return Promise.resolve(
      this.error ? { data: null, error: this.error } : { data, error: null },
    ).then(onFulfilled, onRejected);
  }
}

const gamme = (id: number, name: string, alias: string, level = '1'): Row => ({
  pg_id: id,
  pg_name: name,
  pg_alias: alias,
  pg_level: level,
  pg_display: '1',
});

const GAMMES: Row[] = [
  gamme(5, 'Joint de filtre à huile', 'joint-de-filtre-a-huile', '0'),
  gamme(7, 'Filtre à huile', 'filtre-a-huile'),
  gamme(8, 'Filtre à air', 'filtre-a-air'),
  // Plus d'une page de 1000 lignes avant la gamme 424.
  ...Array.from({ length: 1100 }, (_, i) =>
    gamme(1000 + i, `Accessoire ${i}`, `accessoire-${i}`, '2'),
  ),
  gamme(424, "Filtre d'habitacle", 'filtre-d-habitacle'),
  // Même niveau, nom plus long et id plus petit que la gamme demandée.
  gamme(595, 'Joint de pompe à huile', 'joint-de-pompe-a-huile', '2'),
  gamme(596, 'Pompe à huile', 'pompe-a-huile', '2'),
  { ...gamme(9000, 'Filtre masqué', 'filtre-masque'), pg_display: '0' },
];

const piece = (id: number, ref: string, gammeId: number): Row => ({
  piece_id: id,
  piece_ref: ref,
  piece_pg_id: gammeId,
  piece_pm_id: 1,
  piece_qty_sale: 1,
  piece_display: true,
});
const PIECES = [
  piece(70, 'ELH4391', 7),
  piece(50, 'JNT1', 5),
  piece(80, 'ELP1', 8),
  piece(4240, 'ELR1', 424),
  piece(5960, 'PMP1', 596),
  piece(90000, 'MASQUE1', 9000),
];

const build = (gammeError: unknown = null) => {
  const tables: Record<string, Row[]> = {
    pieces_gamme: GAMMES,
    pieces: PIECES,
    pieces_price: PIECES.map((p) => ({
      pri_piece_id_i: p.piece_id,
      pri_pm_id: '1',
      pri_ref: p.piece_ref,
      pri_vente_ttc_n: 10,
      pri_consigne_ttc_n: 0,
      pri_dispo: '1',
    })),
    pieces_ref_search: PIECES.map((p) => ({
      prs_piece_id_i: p.piece_id,
      prs_ref: p.piece_ref,
      prs_search: p.piece_ref,
      prs_kind: '0',
    })),
    pieces_marque: [
      { pm_id: '1', pm_name: 'PURFLUX', pm_oes: 'A', pm_alias: 'purflux' },
    ],
    pieces_media_img: [],
  };
  const reads: string[] = [];
  const store = new Map<string, unknown>();
  const cache = {
    get: async (key: string) => store.get(key) ?? null,
    set: async (key: string, value: unknown) => void store.set(key, value),
  };
  const service = new SearchSimpleService(cache as never);
  const silent = { log() {}, warn() {}, error: jest.fn(), debug() {} };
  Object.assign(service, {
    logger: silent,
    client: {
      from: (table: string) => {
        reads.push(table);
        return new FakeQuery(
          tables[table] ?? [],
          table === 'pieces_gamme' ? gammeError : null,
        );
      },
    },
  });
  // Sans cache de résultats, `search` rend toujours l'enveloppe { data }.
  const search = async (query: string) => {
    const result: unknown = await service.search({ query });
    return (result as { data: SearchResultData }).data;
  };
  return { search, reads, store, error: silent.error };
};

describe('SearchSimpleService : saisie d’un nom de gamme', () => {
  it.each([
    ['filtre à huile', 7, 'Filtre à huile'],
    ['filtre a huile', 7, 'Filtre à huile'],
    ['FILTRE A  HUILE', 7, 'Filtre à huile'],
    ["filtre d'habitacle", 424, "Filtre d'habitacle"],
    ['filtre d’habitacle', 424, "Filtre d'habitacle"],
  ])('« %s » arrive sur la gamme %i', async (query, id, label) => {
    const data = await build().search(query);

    expect(data.fallbackType).toBe('gamme-name');
    // /search lie la première gamme trouvée : c'est la gamme d'arrivée.
    expect(data.matchedGammes?.[0]?.id).toBe(id);
    expect(data.matchedGammes?.[0]?.name).toBe(label);
    expect(data.items.map((item) => item.categoryId)).toContain(id);
  });

  it('le nom exact passe devant les noms qui le contiennent', async () => {
    const data = await build().search('pompe a huile');
    expect(data.matchedGammes?.map((g) => g.id)).toEqual([596, 595]);
  });

  it.each(['zzz gamme inconnue', 'filtre masqué', '’'])(
    '« %s » : aucune gamme affichable, aucun résultat',
    async (query) => {
      const data = await build().search(query);
      expect(data.total).toBe(0);
      expect(data.matchedGammes).toBeUndefined();
    },
  );

  it('« ELH4391 » garde sa correspondance exacte de référence', async () => {
    const data = await build().search('ELH4391');
    expect(data.items.map((item) => item.reference)).toEqual(['ELH4391']);
    expect(data.fallbackType).toBeUndefined();
    expect(data.matchedGammes).toBeUndefined();
  });

  it('lit la liste des gammes une fois, puis la prend dans le cache', async () => {
    const { search, reads } = build();
    await search('filtre a huile');
    const gammeReads = () => reads.filter((t) => t === 'pieces_gamme').length;
    const first = gammeReads();
    await search('filtre a air');
    // Seule reste la lecture des libellés des gammes affichées.
    expect(gammeReads() - first).toBe(1);
  });

  it('lecture des gammes en erreur : journalisée, jamais mise en cache', async () => {
    const { search, store, error } = build({ message: 'timeout' });
    const data = await search('filtre a huile');
    expect(data.total).toBe(0);
    expect(error).toHaveBeenCalledWith(expect.stringContaining('timeout'));
    expect(store.size).toBe(0);
  });
});
