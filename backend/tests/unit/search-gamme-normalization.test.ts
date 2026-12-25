import {
  SearchSimpleService,
  sortByPriceWithinGroups,
} from '../../src/modules/search/services/search-simple.service';

// Mandat IA : /search rend la même gamme avec ou sans accent, quels que soient la
// casse, les espaces et l'apostrophe. Client PostgREST simulé, aucun accès réseau.
// Comme PostgreSQL, son `ilike` ignore la casse mais pas les accents, et une
// lecture ne rend jamais plus de 1000 lignes.
// Mandat NY : prix de vente croissant avant la pagination, référence avec barre
// oblique. Les prix sont des données de test, pas des tarifs.
jest.mock('@repo/database-types', () => ({
  TABLES: new Proxy({}, { get: (_target, name) => name }),
}));
jest.mock('@database/services/supabase-base.service', () => ({
  SupabaseBaseService: class {},
}));

type Row = Record<string, unknown>;
type SearchResultData = {
  items: Array<{
    piece_id: number;
    reference: string;
    categoryId: number;
    price: number;
    _prsKind: number;
  }>;
  total: number;
  pages: number;
  facets: Array<{
    field: string;
    values: Array<{ value: string; label: string; count: number }>;
  }>;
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
    private readonly lists: unknown[][] = [],
  ) {}

  select() {
    return this;
  }
  eq(column: string, value: unknown) {
    this.filters.push((row) => String(row[column]) === String(value));
    return this;
  }
  in(column: string, values: unknown[]) {
    if (column === 'prs_search') this.lists.push(values);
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
  gamme(610, 'Vis/écrou de roue', 'vis-ecrou-de-roue', '2'),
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

const priceOf = (p: Row, ttc: number | null = 10, pmId = '1'): Row => ({
  pri_piece_id_i: p.piece_id,
  pri_pm_id: pmId,
  pri_ref: p.piece_ref,
  pri_vente_ttc_n: ttc,
  pri_consigne_ttc_n: 0,
  pri_dispo: '1',
});
const refOf = (p: Row, search: unknown, kind: string, ref = search): Row => ({
  prs_piece_id_i: p.piece_id,
  prs_ref: ref,
  prs_search: search,
  prs_kind: kind,
});
const CATALOGUE = {
  pieces: PIECES,
  prices: PIECES.map((p) => priceOf(p)),
  refs: PIECES.map((p) => refOf(p, p.piece_ref, '0')),
};

const build = (gammeError: unknown = null, catalogue = CATALOGUE) => {
  const tables: Record<string, Row[]> = {
    pieces_gamme: GAMMES,
    pieces: catalogue.pieces,
    pieces_price: catalogue.prices,
    pieces_ref_search: catalogue.refs,
    pieces_marque: [
      { pm_id: '1', pm_name: 'PURFLUX', pm_oes: 'A', pm_alias: 'purflux' },
    ],
    pieces_media_img: [],
  };
  const reads: string[] = [];
  const searchedRefs: unknown[][] = [];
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
          searchedRefs,
        );
      },
    },
  });
  // Sans cache de résultats, `search` rend toujours l'enveloppe { data }.
  const search = async (
    query: string,
    pagination?: { page: number; limit: number },
  ) => {
    const result: unknown = await service.search({ query, pagination });
    return (result as { data: SearchResultData }).data;
  };
  return { search, reads, searchedRefs, store, error: silent.error };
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

/** Pièce, prix de vente et quantité par conditionnement, dans l'ordre de la base. */
type Ligne = {
  id: number;
  ref: string;
  gamme?: number;
  ttc: number | null;
  qty?: number;
};
const rowOf = ({ id, ref, gamme: gammeId = 7, qty = 1 }: Ligne) => ({
  ...piece(id, ref, gammeId),
  piece_qty_sale: qty,
});
const catalogueOf = (lignes: Ligne[], refs: Row[] = []) => ({
  pieces: lignes.map(rowOf),
  prices: lignes.map((ligne) => priceOf(rowOf(ligne), ligne.ttc)),
  refs,
});
const ids = (data: SearchResultData) => data.items.map((it) => it.piece_id);

describe('SearchSimpleService : prix de vente croissant avant la pagination', () => {
  // 50 pièces par chemin, la moins chère reçue en dernier et la plus chère en
  // tête du tri d'origine (prix x quantité décroissant).
  const lignes = Array.from({ length: 50 }, (_, i) => ({
    id: i + 1,
    ref: `ABC123-${i + 1}`,
    ttc: 100 - i,
    qty: i % 3 === 0 ? 4 : 1,
  }));
  const parReference = catalogueOf(
    lignes,
    lignes.map((ligne) => refOf(rowOf(ligne), 'ABC123', '3')),
  );

  it.each([
    ['nom de gamme', 'filtre a huile', catalogueOf(lignes), 9],
    ['référence', 'ABC123', parReference, 6],
    ['repli pri_ref', 'ABC123', catalogueOf(lignes), 7],
  ])(
    'chemin « %s » : la moins chère en page 1, pages complètes, mêmes lectures',
    async (_chemin, query, catalogue, lectures) => {
      const { search } = build(null, catalogue);
      const pages = [];
      for (const page of [1, 2, 3])
        pages.push(await search(query, { page, limit: 20 }));

      expect(pages[0].items[0].price).toBe(51);
      expect(pages.map((data) => data.items.length)).toEqual([20, 20, 10]);
      expect(pages.flatMap(ids)).toEqual(lignes.map(({ id }) => id).reverse());
      for (const data of pages) {
        expect(data.total).toBe(50);
        expect(data.pages).toBe(3);
        expect(data.facets.map((f) => f.values)).toEqual([
          [{ value: '1', label: 'PURFLUX', count: 50 }],
          [{ value: '7', label: 'Filtre à huile', count: 50 }],
        ]);
      }
      // Une recherche sans cache : aucune lecture de plus qu'avant le tri.
      const { search: chercher, reads } = build(null, catalogue);
      await chercher(query);
      expect(reads).toHaveLength(lectures);
    },
  );

  it('garde la suite des gammes et trie dans chacune', async () => {
    const { search } = build(
      null,
      catalogueOf([
        { id: 1, ref: 'H1', gamme: 7, ttc: 40 },
        { id: 2, ref: 'J1', gamme: 5, ttc: 30 },
        { id: 3, ref: 'H2', gamme: 7, ttc: 20 },
        { id: 4, ref: 'H3', gamme: 7, ttc: 5 },
        { id: 5, ref: 'J2', gamme: 5, ttc: 3 },
      ]),
    );
    const data = await search('filtre a huile');
    expect(data.items.map((it) => [it.categoryId, it.price])).toEqual([
      [7, 5],
      [5, 3],
      [7, 20],
      [7, 40],
      [5, 30],
    ]);
    // Chaque page garde aussi sa composition par gamme.
    const page1 = await search('filtre a huile', { page: 1, limit: 2 });
    expect(page1.items.map((it) => [it.categoryId, it.price])).toEqual([
      [7, 5],
      [5, 3],
    ]);
  });

  it('laisse la correspondance exacte chère devant une équivalence', async () => {
    const lignes = [
      { id: 1, ref: 'EQ1', ttc: 9 },
      { id: 2, ref: 'EQ2', ttc: 4 },
      { id: 3, ref: 'XYZ9', ttc: 90 },
    ];
    const refs = lignes.map((l) =>
      refOf(rowOf(l), 'XYZ9', l.ref === 'XYZ9' ? '1' : '4'),
    );
    const data = await build(null, catalogueOf(lignes, refs)).search('XYZ9');
    expect(ids(data)).toEqual([3, 2, 1]);
  });

  it('repli pri_ref : la référence saisie reste devant les approchantes', async () => {
    // Même gamme et même prs_kind : le prix seul l'enverrait en dernière page.
    const data = await build(
      null,
      catalogueOf([
        { id: 1, ref: 'XYZ 9', ttc: 90 },
        { id: 2, ref: 'XYZ 9 A', ttc: 50 },
        { id: 3, ref: 'XYZ 9 B', ttc: 10 },
      ]),
    ).search('xyz 9', { page: 1, limit: 2 });
    expect(ids(data)).toEqual([1, 3]);
  });

  it('range les prix nuls ou absents en dernier', async () => {
    const lignes = [
      { id: 1, ref: 'XYZ 9 A', ttc: null },
      { id: 2, ref: 'XYZ 9 B', ttc: 50 },
      { id: 3, ref: 'XYZ 9 C', ttc: 0 },
      { id: 4, ref: 'XYZ 9 D', ttc: 10 },
      { id: 5, ref: 'XYZ 9 E', ttc: 1 },
    ];
    const catalogue = catalogueOf(lignes);
    // Prix d'une autre marque : la pièce est affichée sans prix par le repli.
    catalogue.prices[4] = priceOf(rowOf(lignes[4]), 1, '2');
    const repli = await build(null, catalogue).search('XYZ 9');
    expect(ids(repli)).toEqual([4, 2, 1, 3, 5]);

    const refs = lignes.map((l) => refOf(rowOf(l), 'XYZ9', '3'));
    const data = await build(null, { ...catalogue, refs }).search('XYZ9');
    expect(ids(data)).toEqual([4, 2, 1, 3]);
  });

  it('écrit les résultats sous un nouveau préfixe de cache', async () => {
    const { search, store } = build();
    await search('ELH4391');
    const cles = [...store.keys()];
    expect(cles).toHaveLength(1);
    expect(cles[0]).toMatch(/^search:v3:oem:ELH4391:p1:l20:/);
  });
});

describe('sortByPriceWithinGroups', () => {
  const it_ = (id: number, prix: number | null, gammeId = 7, kind = 0) => ({
    id,
    categoryId: gammeId,
    _prsKind: kind,
    _priceVenteTTC: prix,
  });
  const jamais = () => false;

  it('garde l’ordre reçu à prix égal et ne modifie pas la source', () => {
    const source = Object.freeze([it_(1, 8), it_(2, 5), it_(3, 8), it_(4, 5)]);
    const tri = sortByPriceWithinGroups(source, jamais);
    expect(tri.map((p) => p.id)).toEqual([2, 4, 1, 3]);
    expect(source.map((p) => p.id)).toEqual([1, 2, 3, 4]);
  });

  it('ne mélange ni les gammes ni les niveaux de correspondance', () => {
    const tri = sortByPriceWithinGroups(
      [it_(1, 9, 7, 1), it_(2, 8, 7, 3), it_(3, 7, 5, 3), it_(4, 1, 7, 3)],
      jamais,
    );
    expect(tri.map((p) => p.id)).toEqual([1, 4, 3, 2]);
  });

  it('range tout prix invalide après les prix valides', () => {
    const tri = sortByPriceWithinGroups(
      [it_(1, NaN), it_(2, null), it_(3, -1), it_(4, 0), it_(5, 3)],
      (p) => p.id === 1,
    );
    expect(tri.map((p) => p.id)).toEqual([5, 1, 2, 3, 4]);
  });
});

describe('SearchSimpleService : référence avec barre oblique', () => {
  // La pièce d'origine n'a pas de ligne « HU71211X » de sa propre référence :
  // les lignes existantes sont des équivalences (prs_kind 3 ou 4).
  const lignes = [
    { id: 1, ref: 'HU 712/11 x', ttc: 7.36 },
    { id: 2, ref: 'L358A', ttc: 9 },
    { id: 3, ref: 'OX171/2D', ttc: 5 },
  ];
  const refs = [
    refOf(rowOf(lignes[1]), 'HU71211X', '4', 'HU 712/11 X'),
    refOf(rowOf(lignes[2]), 'HU71211X', '3', 'HU71211X'),
  ];
  const catalogue = catalogueOf(lignes, refs);

  it.each(['HU712/11x', 'HU 712/11 x', 'hu 712/11X'])(
    '« %s » : la pièce saisie, puis ses équivalences existantes',
    async (query) => {
      const { search, reads } = build(null, catalogue);
      const data = await search(query);
      expect(data.items.map((p) => [p.piece_id, p._prsKind])).toEqual([
        [1, 0],
        [3, 3],
        [2, 4],
      ]);
      // Autant de lectures que le repli déjà suivi par ces saisies.
      expect(reads).toHaveLength(7);
    },
  );

  it('ajoute une seule forme, sans retirer de variante', async () => {
    const { search, searchedRefs } = build(null, catalogue);
    await search('HU 712/11 x');
    await search('W/7');
    await search('KH22');
    expect(searchedRefs).toEqual([
      ['HU 712/11 X', 'HU712/11X', 'HU71211X'],
      ['W/7', 'W7'],
      ['KH22', 'KH 22', 'KH-22'],
    ]);
  });

  it.each(['/', '//', ' / ', '-/'])(
    '« %s » ne cherche jamais une référence vide',
    async (query) => {
      const { search, searchedRefs } = build(null, {
        ...catalogue,
        refs: [...refs, refOf(rowOf(lignes[1]), '', '3')],
      });
      await search(query);
      expect(searchedRefs.flat()).not.toContain('');
    },
  );

  it('un nom de gamme avec barre oblique arrive toujours sur sa gamme', async () => {
    const data = await build(
      null,
      catalogueOf([{ id: 1, ref: 'VE1', gamme: 610, ttc: 5 }]),
    ).search('vis/ecrou');
    expect(data.matchedGammes?.map((g) => g.id)).toEqual([610]);
    expect(ids(data)).toEqual([1]);
  });

  it('une saisie citée ne sort pas du filtre pri_ref', async () => {
    const data = await build(null, catalogue).search('"),pri_ref.ilike."%/X 1');
    expect(data.total).toBe(0);
  });
});
