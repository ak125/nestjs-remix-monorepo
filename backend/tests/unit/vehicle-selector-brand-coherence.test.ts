/**
 * Sélecteur : une motorisation rattachée à un modèle d'une autre marque n'est
 * jamais proposée (mandat LG).
 *
 * Invariants couverts :
 *   - la règle porte sur l'écart de marque, jamais sur une liste de numéros : une
 *     donnée corrigée réapparaît d'elle-même ;
 *   - années, modèles et motorisations l'appliquent ensemble : aucune étape ne
 *     mène à une liste vide ;
 *   - la vue sans année (« Ma version n'apparaît pas ») l'applique aussi ;
 *   - une marque absente ou illisible ne masque rien ; texte et nombre se valent ;
 *   - les pages de consultation (`includeHistorical`) gardent la liste complète.
 *
 * Aucune base : `supabase.rpc` est un double qui applique les filtres demandés et
 * refuse, comme PostgREST, une colonne que la fonction ne rend pas.
 */
import { VehicleBrandsService } from '../../src/modules/vehicles/services/data/vehicle-brands.service';
import { VehicleModelsService } from '../../src/modules/vehicles/services/data/vehicle-models.service';
import { VehicleTypesService } from '../../src/modules/vehicles/services/data/vehicle-types.service';
import {
  isFromOtherBrand,
  vehicleBrandId,
} from '../../src/modules/vehicles/utils/production-period';

type Row = Record<string, unknown>;

const ALFA = 13;
const VOLVO = 172;
const JUNIOR = 13084;
const GIULIA = 13070;

const model = (id: number, brand: number, name: string, from: number): Row => ({
  modele_id: id,
  modele_marque_id: brand,
  modele_name: name,
  modele_display: 1,
  modele_year_from: from,
  modele_year_to: null,
});
const type = (
  id: number,
  modelId: number,
  brand: unknown,
  from: number,
  to: number | null = null,
): Row => ({
  type_id: String(id),
  type_name: `Version ${id}`,
  type_modele_id: String(modelId),
  type_marque_id: brand,
  type_display: '1',
  type_fuel: 'Essence',
  type_year_from: String(from),
  type_year_to: to === null ? null : String(to),
});

const MODELS = [
  model(GIULIA, ALFA, 'GIULIA', 2016),
  model(JUNIOR, ALFA, 'JUNIOR', 2024),
  model(172001, VOLVO, 'XC60', 2017),
];
/** Junior : que des Volvo. Giulia : deux Alfa et une Volvo de 2024. */
const TYPES = [
  type(1, GIULIA, '13', 2016, 2020),
  type(2, GIULIA, '13', 2018, 2022),
  type(3, GIULIA, '172', 2024),
  type(60109, JUNIOR, '172', 2022),
  type(60114, JUNIOR, '172', 2020, 2022),
];

const BY_MODELS = [
  'type_id',
  'type_modele_id',
  'type_year_from',
  'type_year_to',
  'type_fuel',
  'type_display',
  'type_marque_id',
];

function setup(types: Row[], models: Row[] = MODELS, brandReadError?: unknown) {
  const calls: string[] = [];
  const rpc = jest.fn((name: string, args: Record<string, unknown>) => {
    calls.push(name);
    let rows: Row[];
    let error: unknown = null;
    if (name === 'get_vehicle_api_brand_models')
      rows = models.filter((m) => m.modele_marque_id === args.p_marque_id);
    else if (name === 'get_vehicle_api_types_by_models')
      rows = types.filter((t) =>
        (args.p_modele_ids as string[]).includes(String(t.type_modele_id)),
      );
    else rows = types.filter((t) => t.type_modele_id === args.p_modele_id);
    if (name === 'get_vehicle_api_brand_models' && brandReadError)
      error = brandReadError;

    let range: [number, number] | undefined;
    const builder: Record<string, unknown> = {
      then: (ok: (r: unknown) => unknown, ko: (e: unknown) => unknown) =>
        Promise.resolve(
          error
            ? { data: null, error, count: null }
            : {
                data: range ? rows.slice(range[0], range[1] + 1) : rows,
                error: null,
                count: rows.length,
              },
        ).then(ok, ko),
    };
    const self = (change: (...a: never[]) => void) =>
      ((...a: never[]) => {
        change(...a);
        return builder;
      }) as unknown;
    builder.select = self((columns: string) => {
      if (name !== 'get_vehicle_api_types_by_models') return;
      const unknownColumn = columns
        .split(',')
        .map((c) => c.trim())
        .find((c) => !BY_MODELS.includes(c));
      if (unknownColumn) error = { code: '42703', message: unknownColumn };
    });
    builder.eq = self((column: string, value: unknown) => {
      rows = rows.filter((r) => r[column] === value);
    });
    builder.in = self((column: string, values: unknown[]) => {
      rows = rows.filter((r) => values.includes(r[column]));
    });
    builder.not = self((column: string) => {
      rows = rows.filter((r) => r[column] != null);
    });
    builder.range = self((from: number, to: number) => {
      range = [from, to];
    });
    builder.order = self(() => undefined);
    builder.limit = self(() => undefined);
    return builder;
  });
  const logger = {
    error: jest.fn(),
    warn: jest.fn(),
    log: jest.fn(),
    debug: jest.fn(),
  };
  const service = <T>(proto: T): T =>
    Object.assign(Object.create(proto as object), {
      logger,
      supabase: { rpc },
      rpcGate: {
        evaluate: () => ({ decision: 'ALLOW', reason: 'TEST' }),
        log: jest.fn(),
      },
      cacheService: {
        getOrSet: (_t: unknown, _k: string, fn: () => Promise<unknown>) => fn(),
      },
      enrichmentService: { enrichVehicles: async (v: unknown[]) => v },
    }) as T;
  const brands = service(VehicleBrandsService.prototype);
  const modelsService = service(VehicleModelsService.prototype);
  const typesService = service(VehicleTypesService.prototype);
  return {
    calls,
    logger,
    years: async () =>
      (await brands.getYearsByBrand(ALFA, { limit: 100 })).data.map(
        (y) => y.year,
      ),
    models: async (options = {}) =>
      (await modelsService.getModelsByBrand(ALFA, options)).data.map((m) => [
        m.modele_id,
        m.motorisationsCount,
      ]),
    types: (id: number, options = {}) =>
      typesService.getTypesByModel(id, options),
    typeIds: async (id: number, options = {}) =>
      (await typesService.getTypesByModel(id, options)).data.map((t) =>
        Number((t as unknown as Row).type_id),
      ),
  };
}

describe('règle de marque', () => {
  it.each([
    ['172', 13, true],
    [172, '13', true],
    ['13', 13, false],
    [13, '13', false],
    [' 013 ', 13, false],
    [null, 13, false],
    [undefined, 13, false],
    ['', 13, false],
    ['0', 13, false],
    ['volvo', 13, false],
    [Number.NaN, 13, false],
    ['172', null, false],
    ['172', undefined, false],
  ])(
    'type %p, modèle %p : autre marque = %p',
    (typeBrand, modelBrand, other) => {
      expect(isFromOtherBrand(typeBrand, modelBrand)).toBe(other);
    },
  );

  it('lit un identifiant en texte ou en nombre, rien d’autre', () => {
    expect([vehicleBrandId('172'), vehicleBrandId(172)]).toEqual([172, 172]);
    expect(vehicleBrandId('1.5')).toBeUndefined();
    expect(vehicleBrandId(-13)).toBeUndefined();
    expect(vehicleBrandId({})).toBeUndefined();
  });
});

describe('sélecteur : motorisations d’une autre marque', () => {
  it('aucune étape ne les propose, avec ou sans année', async () => {
    const s = setup(TYPES);
    // 2023 et la suite ne tenaient qu'à des Volvo.
    expect(await s.years()).toEqual([2022, 2021, 2020, 2019, 2018, 2017, 2016]);
    expect(await s.models({ year: 2024 })).toEqual([]);
    expect(await s.models({ year: 2019 })).toEqual([[GIULIA, 2]]);
    expect(await s.models()).toEqual([[GIULIA, 2]]);
    expect(await s.typeIds(JUNIOR, { year: 2024 })).toEqual([]);
    expect(await s.typeIds(JUNIOR)).toEqual([]);
    expect(await s.typeIds(GIULIA)).toEqual([1, 2]);
  });

  it('garde toutes les motorisations de la marque du modèle', async () => {
    const s = setup(TYPES.filter((t) => t.type_marque_id === '13'));
    expect(await s.typeIds(GIULIA, { year: 2019 })).toEqual([1, 2]);
    expect(await s.models({ year: 2019 })).toEqual([[GIULIA, 2]]);
    expect(s.logger.log).not.toHaveBeenCalledWith(
      expect.stringContaining('autre marque'),
    );
  });

  it('chaque année proposée mène à un modèle, chaque modèle à une motorisation', async () => {
    const s = setup(TYPES);
    for (const year of await s.years()) {
      const models = await s.models({ year });
      expect(models.length).toBeGreaterThan(0);
      for (const [id, count] of models)
        expect(await s.typeIds(id as number, { year })).toHaveLength(
          count as number,
        );
    }
  });

  it('une donnée corrigée réapparaît d’elle-même', async () => {
    const s = setup(
      TYPES.map((t) =>
        t.type_id === '60109' ? { ...t, type_marque_id: '13' } : t,
      ),
    );
    expect(await s.typeIds(JUNIOR, { year: 2024 })).toEqual([60109]);
    expect(await s.models({ year: 2024 })).toEqual([[JUNIOR, 1]]);
    expect(await s.years()).toContain(2024);
  });

  it.each([[null], [undefined], [''], ['0'], [13]])(
    'marque %p : la motorisation reste proposée partout',
    async (brand) => {
      const s = setup([type(7, JUNIOR, brand, 2024)]);
      expect(await s.typeIds(JUNIOR, { year: 2024 })).toEqual([7]);
      expect(await s.models({ year: 2024 })).toEqual([[JUNIOR, 1]]);
      expect(await s.years()).toContain(2024);
    },
  );

  it('total et pages se comptent après le retrait', async () => {
    const s = setup(TYPES);
    const page = await s.types(GIULIA, { limit: 1, page: 1 });
    expect(page.total).toBe(2);
    expect(page.data).toHaveLength(1);
  });

  it('modèle vidé : ne prétend pas que le modèle précède le catalogue', async () => {
    const res = await setup(TYPES).types(JUNIOR);
    expect(res).toMatchObject({ success: true, data: [], total: 0 });
    expect(res).not.toHaveProperty('code');
  });

  it('journalise le nombre écarté à chaque étape', async () => {
    const s = setup(TYPES);
    await s.years();
    await s.models();
    await s.typeIds(JUNIOR);
    const lines = s.logger.log.mock.calls
      .map(([line]) => String(line))
      .filter((line) => line.includes('autre marque'));
    expect(lines.map((line) => /: (\d+) /.exec(line)?.[1])).toEqual([
      '3',
      '3',
      '2',
    ]);
  });

  it('marque du modèle illisible : erreur, jamais une liste non filtrée', async () => {
    const failure = { code: '57014', message: 'timeout' };
    await expect(
      setup(TYPES, MODELS, failure).types(JUNIOR),
    ).rejects.toBeDefined();
  });

  it('consultation : liste complète, sans lecture supplémentaire', async () => {
    const s = setup(TYPES);
    expect(await s.typeIds(JUNIOR, { includeHistorical: true })).toEqual([
      60109, 60114,
    ]);
    expect(s.calls).toEqual(['get_vehicle_api_model_types']);
    expect(await s.models({ includeHistorical: true })).toEqual([
      [GIULIA, 3],
      [JUNIOR, 2],
    ]);
  });
});
