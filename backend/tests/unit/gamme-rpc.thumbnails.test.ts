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

describe('GammeRpcService.getOfferedBrands — catalogue R1', () => {
  const rows = Array.from({ length: 13 }, (_, i) => ({
    pm_id: i + 1,
    pm_name: `Marque ${i + 1}`,
    pm_logo: null,
    pieces: [{ piece_id: i + 1 }],
  }));

  function setup(data = rows, count = data.length, error: unknown = null) {
    const query = {
      select: jest.fn().mockReturnThis(),
      eq: jest.fn().mockReturnThis(),
      in: jest.fn().mockReturnThis(),
      gt: jest.fn().mockReturnThis(),
      limit: jest.fn().mockReturnThis(),
      order: jest.fn().mockReturnThis(),
      abortSignal: jest.fn().mockResolvedValue({ data, count, error }),
    };
    const svc = Object.create(GammeRpcService.prototype) as GammeRpcService;
    Object.assign(svc, {
      logger: { warn: jest.fn() },
      supabase: { from: jest.fn().mockReturnValue(query) },
    });
    return { svc, query };
  }

  it('ne plafonne que les pièces témoins de chaque marque', async () => {
    const { svc, query } = setup();
    const brands = await svc.getOfferedBrands(7, 'Filtre à huile');
    expect(brands?.map((b) => b.pm_name)).toEqual(rows.map((r) => r.pm_name));
    expect(brands?.[0]).not.toHaveProperty('pieces');
    expect(query.limit).toHaveBeenCalledTimes(1);
    expect(query.limit).toHaveBeenCalledWith(1, { referencedTable: 'pieces' });
    expect(query.eq).toHaveBeenCalledWith(
      'pieces.piece_fil_name',
      'Filtre à huile',
    );
    expect(query.eq).toHaveBeenCalledWith('pieces.piece_display', true);
    expect(query.eq).toHaveBeenCalledWith(
      'pieces.pieces_relation_type.rtp_pg_id',
      7,
    );
    expect(query.in).toHaveBeenCalledWith('pieces.pieces_price.pri_dispo', [
      '1',
      '2',
      '3',
    ]);
    expect(query.gt).toHaveBeenCalledWith(
      'pieces.pieces_price.pri_vente_ttc_n',
      0,
    );
  });

  it('lecture trop longue : abandonnée à 3 s, jamais prise pour une liste vide', async () => {
    const { svc, query } = setup(rows);
    // Requête qui ne répond jamais : seule la limite de temps du service l'arrête.
    query.abortSignal = jest.fn(
      (signal: AbortSignal) =>
        new Promise((resolve) =>
          signal.addEventListener('abort', () =>
            resolve({ data: null, error: { code: '' }, count: null }),
          ),
        ),
    );
    const debut = Date.now();
    await expect(svc.getOfferedBrands(7, 'Filtre à huile')).resolves.toBeNull();
    expect(Date.now() - debut).toBeGreaterThanOrEqual(2900);
    expect(Date.now() - debut).toBeLessThan(4000);
  });

  it('distingue liste vide, liste tronquée et panne', async () => {
    for (const { svc } of [
      setup(rows, 14),
      setup([], 0, { code: 'timeout' }),
    ]) {
      await expect(
        svc.getOfferedBrands(7, 'Filtre à huile'),
      ).resolves.toBeNull();
    }
    await expect(
      setup([]).svc.getOfferedBrands(7, 'Filtre à huile'),
    ).resolves.toEqual([]);
  });
});

describe('GammeRpcService.getPageBrands — la page n’attend pas la liste', () => {
  const LISTE = [{ pm_id: '1', pm_name: 'BOSCH', pm_logo: undefined }];
  const CLE = 'gamme:brands:v1:7';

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
      svc.getPageBrands(7, 'Filtre à huile', [
        { pm_id: 1, pm_name: 'BOSCH', pm_logo: null },
      ]),
    ).resolves.toEqual(LISTE);
    await expect(svc.getPageBrands(7, 'Filtre à huile', [])).resolves.toEqual(
      [],
    );
    expect(lecture).not.toHaveBeenCalled();
  });

  it('lecture en retard : page rendue à 300 ms, appel suivant complet', async () => {
    const { svc, store, warn, lecture } = setup(() => apres(700, LISTE));
    const debut = Date.now();
    const [un, deux] = await Promise.all([
      svc.getPageBrands(7, 'Filtre à huile'),
      svc.getPageBrands(7, 'Filtre à huile'),
    ]);
    expect([un, deux]).toEqual([null, null]);
    expect(Date.now() - debut).toBeLessThan(500);
    expect(warn).toHaveBeenCalledWith(expect.stringContaining('300 ms'));
    expect(store.has(CLE)).toBe(false);
    await apres(600, null);
    expect(store.get(CLE)).toEqual(LISTE);
    await expect(svc.getPageBrands(7, 'Filtre à huile')).resolves.toEqual(
      LISTE,
    );
    expect(lecture).toHaveBeenCalledTimes(1);
  });

  it('lecture en panne : absence jamais mise en cache, relue à l’appel suivant', async () => {
    const { svc, store, lecture } = setup(async () => null);
    await expect(svc.getPageBrands(7, 'Filtre à huile')).resolves.toBeNull();
    await expect(svc.getPageBrands(7, 'Filtre à huile')).resolves.toBeNull();
    expect(store.size).toBe(0);
    expect(lecture).toHaveBeenCalledTimes(2);
  });

  it('liste préparée illisible : signalée, puis lecture à part', async () => {
    const { svc, warn } = setup(async () => LISTE);
    await expect(
      svc.getPageBrands(7, 'Filtre à huile', [{ pm_id: 1 }]),
    ).resolves.toEqual(LISTE);
    expect(warn).toHaveBeenCalledWith(expect.stringContaining('illisibles'));
  });
});
