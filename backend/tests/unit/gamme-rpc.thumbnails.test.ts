import { GammeRpcService } from '../../src/modules/gamme-rest/services/gamme-rpc.service';

// FH-14 : les vignettes du catalogue famille viennent de get_homepage_families
// (DEFINER, lisible en anon), pas d'une lecture directe de pieces_gamme.
describe('GammeRpcService.getGammeThumbnails', () => {
  const families = {
    success: true,
    catalog: {
      families: [
        {
          gammes: [
            { pg_id: 424, pg_img: 'filtre-d-habitacle.webp' },
            { pg_id: 8, pg_img: 'filtre-a-air.webp' },
          ],
        },
        { gammes: [{ pg_id: 9, pg_img: null }] },
      ],
    },
  };

  const build = (getHomepageFamilies: () => Promise<unknown>) => {
    const svc = Object.create(GammeRpcService.prototype) as GammeRpcService;
    const warn = jest.fn();
    Object.assign(svc, {
      logger: { warn, log() {}, debug() {}, error() {} },
      homepageRpcService: { getHomepageFamilies },
    });
    return { svc, warn };
  };

  it('ne garde que les gammes demandées présentes dans les familles', async () => {
    const { svc } = build(async () => families);
    const map = await svc.getGammeThumbnails([424, 9, 999]);
    expect([...map.entries()]).toEqual([
      [424, 'filtre-d-habitacle.webp'],
      [9, null],
    ]);
  });

  it('RPC en échec : map vide et avertissement (repli pg_pic)', async () => {
    const { svc, warn } = build(async () => {
      throw new Error('Families RPC failed');
    });
    const map = await svc.getGammeThumbnails([424]);
    expect(map.size).toBe(0);
    expect(warn).toHaveBeenCalledWith(
      expect.stringContaining('Families RPC failed'),
    );
  });

  it('aucun pg_id : pas d’appel RPC', async () => {
    const getHomepageFamilies = jest.fn(async () => families);
    const { svc } = build(getHomepageFamilies);
    expect((await svc.getGammeThumbnails([])).size).toBe(0);
    expect(getHomepageFamilies).not.toHaveBeenCalled();
  });
});

describe('GammeRpcService.getOfferedBrands — marques en vente d’une gamme R1', () => {
  type Piece = {
    pg: number;
    nom: string | null;
    marque: string;
    enVente?: boolean;
    gelee?: boolean;
  };

  /** Base simulée : applique les filtres reçus, comme PostgREST. */
  function setup(
    pieces: Piece[],
    marques: Array<{
      pm_id: number;
      pm_name: string;
      pm_display?: string;
      pm_logo?: string | null;
    }>,
    panne: { pieces?: unknown; marques?: unknown; tronque?: boolean } = {},
  ) {
    const appels: Array<{ table: string; select: string; filtres: string[] }> =
      [];
    const from = (table: string) => {
      const appel = { table, select: '', filtres: [] as string[] };
      appels.push(appel);
      const tests: Array<(p: Piece) => boolean> = [];
      const col = (c: string) => c.replace(/^pieces\./, '');
      const ajoute = (op: string, c: string, v: unknown) => {
        appel.filtres.push(`${c} ${op} ${JSON.stringify(v)}`);
        const nom = col(c);
        if (nom === 'piece_pg_id') tests.push((p) => p.pg === v);
        if (nom === 'piece_fil_name' && op === 'eq')
          tests.push((p) => p.nom === v);
        if (nom === 'piece_fil_name' && op === 'neq')
          tests.push((p) => p.nom !== null && p.nom !== v);
        if (nom === 'piece_fil_name' && op === 'not')
          tests.push((p) => p.nom !== null);
        if (nom === 'pieces_price.pri_dispo')
          tests.push((p) => p.enVente !== false);
        if (nom === 'pieces_price.pricing_state') tests.push((p) => !p.gelee);
        return q;
      };
      const q: any = {
        select: (s: string) => ((appel.select = s), q),
        eq: (c: string, v: unknown) => ajoute('eq', c, v),
        neq: (c: string, v: unknown) => ajoute('neq', c, v),
        not: (c: string, _op: string, v: unknown) => ajoute('not', c, v),
        in: (c: string, v: unknown) => ajoute('in', c, v),
        gt: (c: string, v: unknown) => ajoute('gt', c, v),
        limit: () => q,
        order: () => q,
        abortSignal: async () => {
          const lignes = pieces.filter((p) => tests.every((ok) => ok(p)));
          if (table === 'pieces') {
            if (panne.pieces)
              return { data: null, count: null, error: panne.pieces };
            return {
              data: lignes.slice(0, 1).map((p) => ({ piece_fil_name: p.nom })),
              count: lignes.length,
              error: null,
            };
          }
          if (panne.marques)
            return { data: null, count: null, error: panne.marques };
          const data = marques.filter(
            (m) =>
              (m.pm_display ?? '1') === '1' &&
              lignes.some((p) => p.marque === m.pm_name),
          );
          return {
            data,
            count: data.length + (panne.tronque ? 1 : 0),
            error: null,
          };
        },
      };
      return q;
    };
    const svc = Object.create(GammeRpcService.prototype) as GammeRpcService;
    Object.assign(svc, { logger: { warn: jest.fn() }, supabase: { from } });
    return { svc, appels };
  }
  const noms = async (svc: GammeRpcService, pg: number) =>
    (await svc.getOfferedBrands(pg))?.map((b) => b.pm_name);
  const lot = (n: number, p: Piece) => Array.from({ length: n }, () => p);

  it('huile : NRF ne vend que des boîtiers, elle ne s’affiche pas', async () => {
    const { svc } = setup(
      [
        ...lot(2, { pg: 7, nom: 'Boîtier filtre à huile', marque: 'NRF' }),
        ...lot(3, { pg: 7, nom: 'Filtre à huile', marque: 'BOSCH' }),
        { pg: 7, nom: 'Filtre à huile', marque: 'PURFLUX' },
      ],
      [
        { pm_id: 1, pm_name: 'BOSCH' },
        { pm_id: 2, pm_name: 'NRF' },
        { pm_id: 3, pm_name: 'PURFLUX' },
      ],
    );
    await expect(noms(svc, 7)).resolves.toEqual(['BOSCH', 'PURFLUX']);
  });

  it('boîte auto : le nom de pièce compte, pas celui de la gamme', async () => {
    const { svc } = setup(
      [
        ...lot(3, {
          pg: 416,
          nom: 'Kit de filtre hydraulique boîte automatique',
          marque: 'FEBI',
        }),
        ...lot(4, {
          pg: 416,
          nom: 'Filtre hydraulique boîte automatique',
          marque: 'MANN FILTER',
        }),
        { pg: 416, nom: null, marque: 'KNECHT' },
        {
          pg: 416,
          nom: 'Filtre hydraulique boîte automatique',
          marque: 'BOSCH',
          enVente: false,
        },
      ],
      [
        { pm_id: 1, pm_name: 'BOSCH' },
        { pm_id: 2, pm_name: 'FEBI' },
        { pm_id: 3, pm_name: 'KNECHT' },
        { pm_id: 4, pm_name: 'MANN FILTER' },
      ],
    );
    await expect(svc.getMainPieceName(416)).resolves.toBe(
      'Filtre hydraulique boîte automatique',
    );
    await expect(noms(svc, 416)).resolves.toEqual(['MANN FILTER']);
  });

  it('nom le plus fréquent : parmi les pièces en vente, quel que soit l’ordre lu', async () => {
    const { svc } = setup(
      [
        { pg: 624, nom: "Bague d'étanchéité palier de cardan", marque: 'A' },
        ...lot(2, { pg: 624, nom: "Bague d'étanchéité cardan", marque: 'A' }),
        ...lot(9, {
          pg: 624,
          nom: "Bague d'étanchéité cardan",
          marque: 'A',
          enVente: false,
        }),
        ...lot(3, {
          pg: 624,
          nom: "Bague d'étanchéité différentiel",
          marque: 'A',
        }),
      ],
      [],
    );
    await expect(svc.getMainPieceName(624)).resolves.toBe(
      "Bague d'étanchéité différentiel",
    );
  });

  it.each([
    [['filtre', 'Écrou', 'Filtre']],
    [['Filtre', 'filtre', 'Écrou']],
    [['Écrou', 'Filtre', 'filtre']],
  ])(
    'égalité : premier nom dans l’ordre des codes, quel que soit l’ordre lu (%j)',
    async (ordre) => {
      const { svc } = setup(
        ordre.flatMap((nom) => lot(2, { pg: 2513, nom, marque: 'A' })),
        [],
      );
      await expect(svc.getMainPieceName(2513)).resolves.toBe('Filtre');
    },
  );

  it('tarif gelé : la pièce n’est pas en vente', async () => {
    const { svc } = setup(
      [
        { pg: 8, nom: 'Filtre à air', marque: 'BOSCH' },
        { pg: 8, nom: 'Filtre à air', marque: 'MAGNETI MARELLI', gelee: true },
      ],
      [
        { pm_id: 1, pm_name: 'BOSCH' },
        { pm_id: 2, pm_name: 'MAGNETI MARELLI' },
      ],
    );
    await expect(noms(svc, 8)).resolves.toEqual(['BOSCH']);
  });

  it('aucune pièce en vente : liste vide confirmée, sans lire les marques', async () => {
    const { svc, appels } = setup(
      [
        {
          pg: 334,
          nom: 'Kit de réparation compresseur',
          marque: 'NRF',
          enVente: false,
        },
      ],
      [{ pm_id: 1, pm_name: 'NRF' }],
    );
    await expect(svc.getOfferedBrands(334)).resolves.toEqual([]);
    expect(appels.map((a) => a.table)).toEqual(['pieces']);
  });

  it('deux fiches du même nom : un seul logo ; marque masquée absente', async () => {
    const { svc } = setup(
      ['VDO', 'LPR'].map((marque) => ({ pg: 3902, nom: 'Injecteur', marque })),
      [
        { pm_id: 1, pm_name: 'LPR', pm_display: '0' },
        { pm_id: 2, pm_name: 'VDO', pm_logo: null },
        { pm_id: 3, pm_name: 'VDO', pm_logo: 'vdo.webp' },
      ],
    );
    await expect(svc.getOfferedBrands(3902)).resolves.toEqual([
      { pm_id: '3', pm_name: 'VDO', pm_logo: 'vdo.webp' },
    ]);
  });

  it('même définition de « en vente » pour le nom et pour les marques', async () => {
    const { svc, appels } = setup(
      [{ pg: 7, nom: 'Filtre à huile', marque: 'BOSCH' }],
      [{ pm_id: 1, pm_name: 'BOSCH' }],
    );
    await svc.getOfferedBrands(7);
    const vente = (table: string, prefixe: string) =>
      appels
        .find((a) => a.table === table)!
        .filtres.filter((f) => /piece_display|pieces_price/.test(f))
        .map((f) => f.replace(prefixe, ''))
        .sort();
    expect(vente('pieces', '')).toEqual([
      'piece_display eq true',
      'pieces_price.pri_dispo in ["1","2","3"]',
      'pieces_price.pri_vente_ttc_n gt 0',
      'pieces_price.pricing_state neq "FROZEN"',
    ]);
    expect(vente('pieces_marque', 'pieces.')).toEqual(vente('pieces', ''));
    // 27 Go de liaisons : hors de la règle, elles ne sont pas lues.
    expect(appels.map((a) => a.select).join()).not.toContain('relation_type');
  });

  it('panne ou liste tronquée : null, jamais prise pour une liste vide', async () => {
    const pieces = [{ pg: 7, nom: 'Filtre à huile', marque: 'BOSCH' }];
    const marques = [{ pm_id: 1, pm_name: 'BOSCH' }];
    for (const panne of [
      { pieces: { code: 'timeout' } },
      { marques: { code: 'timeout' } },
      { tronque: true },
    ]) {
      await expect(
        setup(pieces, marques, panne).svc.getOfferedBrands(7),
      ).resolves.toBeNull();
    }
  });

  it('lecture trop longue : abandonnée à 3 s en tout', async () => {
    const { svc } = setup([], []);
    // Requête qui ne répond jamais : seule la limite de temps du service l'arrête.
    const attente: any = new Proxy(
      {},
      {
        get: (_c, prop) =>
          prop === 'abortSignal'
            ? (signal: AbortSignal) =>
                new Promise((resolve) =>
                  signal.addEventListener('abort', () =>
                    resolve({ data: null, error: { code: '' }, count: null }),
                  ),
                )
            : () => attente,
      },
    );
    Object.assign(svc, { supabase: { from: () => attente } });
    const debut = Date.now();
    await expect(svc.getOfferedBrands(7)).resolves.toBeNull();
    expect(Date.now() - debut).toBeGreaterThanOrEqual(2900);
    expect(Date.now() - debut).toBeLessThan(4000);
  });
});

describe('GammeRpcService.getPageBrands — la page n’attend pas la liste', () => {
  const LISTE = [{ pm_id: '1', pm_name: 'BOSCH', pm_logo: undefined }];
  const CLE = 'gamme:brands:v2:7';

  function setup(lire: () => Promise<unknown>) {
    const store = new Map<string, unknown>();
    const cacheService = {
      get: jest.fn(async (key: string) => store.get(key) ?? null),
      set: jest.fn(async (key: string, value: unknown) => {
        store.set(key, value);
      }),
    };
    // Adresse et clé factices : aucune requête ne part, la lecture est simulée.
    process.env.SUPABASE_URL ||= 'http://127.0.0.1:1';
    process.env.SUPABASE_SERVICE_ROLE_KEY ||= 'factice';
    process.env.SUPABASE_ANON_KEY ||= 'factice';
    const svc = new GammeRpcService(
      {} as never,
      cacheService as never,
      {} as never,
      {} as never,
    );
    const warn = jest.fn();
    Object.assign(svc, { logger: { warn, error: jest.fn() } });
    const lecture = jest
      .spyOn(svc, 'getOfferedBrands')
      .mockImplementation(lire as never);
    return { svc, store, warn, lecture };
  }
  const apres = <T>(ms: number, valeur: T) =>
    new Promise<T>((resolve) => setTimeout(() => resolve(valeur), ms));

  it('liste préparée en base : rendue telle quelle, sans lecture ni cache', async () => {
    const { svc, lecture } = setup(async () => null);
    await expect(
      svc.getPageBrands(7, [{ pm_id: 1, pm_name: 'BOSCH', pm_logo: null }]),
    ).resolves.toEqual(LISTE);
    await expect(svc.getPageBrands(7, [])).resolves.toEqual([]);
    expect(lecture).not.toHaveBeenCalled();
  });

  // La base n'envoie pas la clé quand la liste manque ou a plus de 2 heures.
  it('liste absente ou trop vieille en base : lecture à part, sans alerte', async () => {
    const { svc, warn, lecture } = setup(async () => LISTE);
    const page: Record<string, unknown> = { page_info: { pg_id: 7 } };
    await expect(svc.getPageBrands(7, page.offered_brands)).resolves.toEqual(
      LISTE,
    );
    expect(lecture).toHaveBeenCalledTimes(1);
    expect(warn).not.toHaveBeenCalled();
  });

  it('lecture en retard : page rendue à 300 ms, appel suivant complet', async () => {
    const { svc, store, warn, lecture } = setup(() => apres(700, LISTE));
    const debut = Date.now();
    const [un, deux] = await Promise.all([
      svc.getPageBrands(7),
      svc.getPageBrands(7),
    ]);
    expect([un, deux]).toEqual([null, null]);
    expect(Date.now() - debut).toBeLessThan(500);
    expect(warn).toHaveBeenCalledWith(expect.stringContaining('300 ms'));
    expect(store.has(CLE)).toBe(false);
    await apres(600, null);
    expect(store.get(CLE)).toEqual(LISTE);
    await expect(svc.getPageBrands(7)).resolves.toEqual(LISTE);
    expect(lecture).toHaveBeenCalledTimes(1);
  });

  it('lecture en panne : absence jamais mise en cache, relue à l’appel suivant', async () => {
    const { svc, store, lecture } = setup(async () => null);
    await expect(svc.getPageBrands(7)).resolves.toBeNull();
    await expect(svc.getPageBrands(7)).resolves.toBeNull();
    expect(store.size).toBe(0);
    expect(lecture).toHaveBeenCalledTimes(2);
  });

  it('liste préparée illisible : signalée, puis lecture à part', async () => {
    const { svc, warn } = setup(async () => LISTE);
    await expect(svc.getPageBrands(7, [{ pm_id: 1 }])).resolves.toEqual(LISTE);
    expect(warn).toHaveBeenCalledWith(expect.stringContaining('illisibles'));
  });
});
