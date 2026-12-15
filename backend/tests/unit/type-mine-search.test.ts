/**
 * Recherche par Type Mine : GET /api/vehicles/search/mine/:typeMine.
 *
 * Invariants couverts :
 *   - toutes les motorisations du numéro sont rendues, jamais la première seule ;
 *   - numéro inconnu = liste vide ; lecture en échec = 503, jamais une liste vide ;
 *   - motorisations du numéro absentes du catalogue comptées, pas tues ;
 *   - numéro normalisé (espaces, casse) et cherché dans `tnc_cnit`.
 *
 * Constructeur SupabaseBaseService contourné par Object.create ; le double
 * applique les filtres `eq` / `in` aux lignes de chaque table.
 */

import { HttpException } from '@nestjs/common';
import { CompatibilityController } from '../../src/modules/catalog/controllers/compatibility.controller';
import { CompatibilityService } from '../../src/modules/catalog/services/compatibility.service';

type Row = Record<string, unknown>;
type Tables = Record<string, Row[]>;

const type = (id: string, over: Row = {}): Row => ({
  type_id: id,
  type_alias: '1-5-dci',
  type_name: '1.5 dCi',
  type_modele_id: '140004',
  type_marque_id: '140',
  type_power_ps: '86',
  type_fuel: 'Diesel',
  type_year_from: '2005',
  type_year_to: '2014',
  type_display: '1',
  ...over,
});
const code = (cnit: string, typeId: string, country = 'F'): Row => ({
  tnc_cnit: cnit,
  tnc_code: country,
  tnc_type_id: typeId,
});

const TABLES: Tables = {
  auto_type_number_code: [
    code('BR2N06', '19053'),
    code('BR2N06', '19052'),
    code('BR2N06', '19052', 'B'),
    code('M10RENVP000N038', '19052'),
    code('MIXTE1', '19052'),
    code('MIXTE1', '70001'),
    code('MIXTE1', '70002'),
    code('HORSCAT', '70001'),
  ],
  auto_type: [
    type('19052'),
    type('19053', { type_power_ps: '106', type_year_to: null }),
    type('70001', { type_display: '0' }),
  ],
  auto_modele: [
    { modele_id: 140004, modele_alias: 'clio-iii', modele_name: 'CLIO III' },
  ],
  auto_marque: [
    { marque_id: 140, marque_alias: 'renault', marque_name: 'RENAULT' },
  ],
};

function setup(failing?: { table: string; how: 'error' | 'throw' }) {
  const reads: string[] = [];
  const from = (table: string) => {
    reads.push(table);
    let rows = TABLES[table];
    const builder: Record<string, unknown> = {
      select: () => builder,
      eq: (column: string, value: unknown) => {
        rows = rows.filter((row) => row[column] === value);
        return builder;
      },
      in: (column: string, values: unknown[]) => {
        const wanted = values.map(String);
        rows = rows.filter((row) => wanted.includes(String(row[column])));
        return builder;
      },
      then: (ok: (r: unknown) => unknown, ko: (e: unknown) => unknown) => {
        if (failing?.table !== table) {
          return Promise.resolve({ data: rows, error: null }).then(ok, ko);
        }
        return failing.how === 'throw'
          ? Promise.reject(new Error('fetch failed')).then(ok, ko)
          : Promise.resolve({
              data: null,
              error: { message: 'permission denied for table' },
            }).then(ok, ko);
      },
    };
    return builder;
  };
  const service = Object.create(CompatibilityService.prototype);
  const error = jest.fn();
  Object.defineProperty(service, 'client', { value: { from } });
  Object.defineProperty(service, 'logger', {
    value: { error, log: jest.fn() },
  });
  return { api: new CompatibilityController(service), reads, error };
}

async function statusOf(run: Promise<unknown>): Promise<number> {
  try {
    await run;
  } catch (e) {
    if (e instanceof HttpException) return e.getStatus();
    throw e;
  }
  throw new Error('aucune erreur levée');
}

describe('Recherche par Type Mine', () => {
  it('rend les deux motorisations de BR2N06, sans doublon ni choix', async () => {
    const result = await setup().api.searchByTypeMine('BR2N06');

    expect(result.vehicles.map((v) => [v.typeId, v.powerPs])).toEqual([
      [19052, 86],
      [19053, 106],
    ]);
    expect(result).toMatchObject({ found: true, unlisted: 0 });
    expect(result).not.toHaveProperty('vehicle');
  });

  it('rend le véhicule complet quand le numéro n’en désigne qu’un', async () => {
    const result = await setup().api.searchByTypeMine('M10RENVP000N038');

    expect(result).toEqual({
      found: true,
      unlisted: 0,
      vehicles: [
        {
          typeId: 19052,
          typeName: '1.5 dCi',
          typeAlias: '1-5-dci',
          powerPs: 86,
          fuel: 'Diesel',
          yearFrom: 2005,
          yearTo: 2014,
          modelId: 140004,
          modelName: 'CLIO III',
          modelAlias: 'clio-iii',
          brandId: 140,
          brandName: 'RENAULT',
          brandAlias: 'renault',
        },
      ],
    });
  });

  it('rend une liste vide pour un numéro inconnu, sans autre lecture', async () => {
    const { api, reads } = setup();

    await expect(api.searchByTypeMine('ZZZZZZ')).resolves.toEqual({
      found: false,
      vehicles: [],
      unlisted: 0,
    });
    expect(reads).toEqual(['auto_type_number_code']);
  });

  it('ignore la casse et les espaces', async () => {
    const result = await setup().api.searchByTypeMine(' br2 n06 ');

    expect(result.vehicles).toHaveLength(2);
  });

  it('compte les motorisations du numéro absentes du catalogue', async () => {
    const result = await setup().api.searchByTypeMine('MIXTE1');

    expect(result.vehicles.map((v) => v.typeId)).toEqual([19052]);
    expect(result.unlisted).toBe(2);
  });

  it('distingue un numéro connu hors catalogue d’un numéro inconnu', async () => {
    await expect(setup().api.searchByTypeMine('HORSCAT')).resolves.toEqual({
      found: false,
      vehicles: [],
      unlisted: 1,
    });
  });

  it('laisse inconnue une année de fin absente', async () => {
    const result = await setup().api.searchByTypeMine('BR2N06');

    expect(result.vehicles[1].yearTo).toBeNull();
  });

  it.each([
    ['auto_type_number_code', 'error'],
    ['auto_type', 'error'],
    ['auto_modele', 'error'],
    ['auto_marque', 'error'],
    ['auto_type_number_code', 'throw'],
  ] as const)('%s en échec (%s) : 503', async (table, how) => {
    const { api, error } = setup({ table, how });

    await expect(statusOf(api.searchByTypeMine('BR2N06'))).resolves.toBe(503);
    expect(error).toHaveBeenCalledTimes(1);
    expect(error.mock.calls[0][0]).not.toContain('BR2N06');
  });

  it('refuse un numéro de moins de 3 caractères utiles, sans lecture', async () => {
    const { api, reads } = setup();

    await expect(statusOf(api.searchByTypeMine('B   2'))).resolves.toBe(400);
    expect(reads).toEqual([]);
  });
});
