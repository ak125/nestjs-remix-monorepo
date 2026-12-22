/**
 * VehiclesController param-validation e2e tests.
 *
 * Tous les path-params d'id numériques sont wirés sur le pipe canonique
 * `PositiveIntParamPipe` (int4). Pas de pipe smallint — voir #689
 * (`auto_marque.marque_id` / `auto_modele.modele_id` sont int4).
 *
 * Repro Sentry initiale : `GET /api/vehicles/brands/mini-f56/models`
 * doit retourner HTTP 400 (jamais 500 + NaN crash Postgres).
 *
 * Régression #686/#689 : un id > smallint (32767) est VALIDE et doit
 * atteindre la couche service (et non être rejeté en 400).
 *
 * @see backend/src/modules/vehicles/vehicles.controller.ts
 */
import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { VehiclesController } from '../../src/modules/vehicles/vehicles.controller';
import { VehiclesFormsController } from '../../src/modules/vehicles/vehicles-forms-simple.controller';
import { VehiclesService } from '../../src/modules/vehicles/vehicles.service';
import { VehicleBrandsService } from '../../src/modules/vehicles/services/data/vehicle-brands.service';
import { VehicleModelsService } from '../../src/modules/vehicles/services/data/vehicle-models.service';
import { VehicleTypesService } from '../../src/modules/vehicles/services/data/vehicle-types.service';
import { VehicleSearchService } from '../../src/modules/vehicles/services/search/vehicle-search.service';
import { VehicleMineService } from '../../src/modules/vehicles/services/search/vehicle-mine.service';
import { VehicleMetaService } from '../../src/modules/vehicles/services/vehicle-meta.service';
import { PopularGammesService } from '../../src/modules/catalog/services/popular-gammes.service';
import { VehicleRpcService } from '../../src/modules/vehicles/services/vehicle-rpc.service';
import { BrandBestsellersService } from '../../src/modules/vehicles/services/brand-bestsellers.service';
import { VehicleMotorCodesService } from '../../src/modules/vehicles/services/vehicle-motor-codes.service';
import { VehicleProfileService } from '../../src/modules/vehicles/services/vehicle-profile.service';
import { PositiveIntParamPipe } from '../../src/common/pipes/params/positive-int-param.pipe';

describe('VehiclesController param validation (anti NaN smallint)', () => {
  let app: INestApplication;

  const stub = {
    getBrandById: jest.fn().mockResolvedValue({ ok: true }),
    getModelsByBrand: jest.fn().mockResolvedValue({ data: [] }),
    getYearsByBrand: jest.fn().mockResolvedValue([]),
    getTypesByModel: jest.fn().mockResolvedValue([]),
    getTypeById: jest.fn().mockResolvedValue({ ok: true }),
    getMinesByModel: jest.fn().mockResolvedValue([]),
    getMetaTagsByTypeId: jest.fn().mockResolvedValue({ meta: {} }),
    searchByMineCode: jest.fn().mockResolvedValue([]),
  };
  const searchAdvanced = jest.fn().mockResolvedValue({});
  const searchByCnit = jest.fn().mockResolvedValue({});

  beforeAll(async () => {
    const moduleRef: TestingModule = await Test.createTestingModule({
      controllers: [VehiclesController],
      providers: [
        PositiveIntParamPipe,
        {
          provide: VehiclesService,
          useValue: { searchAdvanced, getVehicleStats: jest.fn() },
        },
        { provide: VehicleBrandsService, useValue: stub },
        { provide: VehicleModelsService, useValue: stub },
        { provide: VehicleTypesService, useValue: stub },
        {
          provide: VehicleSearchService,
          useValue: { searchByCnit },
        },
        { provide: VehicleMineService, useValue: stub },
        { provide: VehicleMetaService, useValue: stub },
        { provide: PopularGammesService, useValue: {} },
        { provide: VehicleRpcService, useValue: {} },
        { provide: BrandBestsellersService, useValue: {} },
        { provide: VehicleMotorCodesService, useValue: {} },
        { provide: VehicleProfileService, useValue: {} },
      ],
    }).compile();

    app = moduleRef.createNestApplication();
    await app.init();
  });

  afterAll(async () => {
    await app.close();
  });

  beforeEach(() => {
    Object.values(stub).forEach((fn) => fn.mockClear());
  });

  describe('Sentry repro and adjacent failures (must be 400, never 500)', () => {
    it.each([
      ['/api/vehicles/brands/mini-f56/models', 'Sentry repro: alpha slug'],
      ['/api/vehicles/brands/mini-f56', 'parent route, alpha slug'],
      ['/api/vehicles/brands/0/models', 'boundary zero (min violation)'],
      ['/api/vehicles/brands/00042/models', 'leading-zero canonical violation'],
      ['/api/vehicles/brands/2147483648/models', 'boundary above int4 max'],
      ['/api/vehicles/brands/-1/models', 'signed negative'],
      ['/api/vehicles/brands/abc', 'pure alpha brandId'],
      ['/api/vehicles/brands/abc/years', 'years sub-route alpha'],
      ['/api/vehicles/models/x/types', 'modelId alpha'],
      ['/api/vehicles/types/0x1E', 'typeId hex'],
      ['/api/vehicles/mines/model/-1', 'mines negative'],
    ])('GET %s returns 400 (%s)', async (path) => {
      const res = await request(app.getHttpServer()).get(path);
      expect(res.status).toBe(400);
      expect(res.body).toMatchObject({
        message: 'Validation failed',
        errors: expect.any(Array),
      });
    });
  });

  describe('Positive cases must still reach service layer', () => {
    it('GET /api/vehicles/brands/42 → 200 + brandId=42 typed number', async () => {
      const res = await request(app.getHttpServer()).get(
        '/api/vehicles/brands/42',
      );
      expect(res.status).toBe(200);
      expect(stub.getBrandById).toHaveBeenCalledWith(42);
      expect(typeof stub.getBrandById.mock.calls[0][0]).toBe('number');
    });

    it('GET /api/vehicles/brands/42/models → 200 + brandId=42 typed number', async () => {
      const res = await request(app.getHttpServer()).get(
        '/api/vehicles/brands/42/models',
      );
      expect(res.status).toBe(200);
      expect(stub.getModelsByBrand).toHaveBeenCalled();
      expect(typeof stub.getModelsByBrand.mock.calls[0][0]).toBe('number');
      expect(stub.getModelsByBrand.mock.calls[0][0]).toBe(42);
    });

    it('GET /api/vehicles/types/83456 → 200 + typeId int4 typed number', async () => {
      const res = await request(app.getHttpServer()).get(
        '/api/vehicles/types/83456',
      );
      expect(res.status).toBe(200);
      expect(stub.getTypeById).toHaveBeenCalledWith(83456, true);
    });

    // Régression #689 : brandId > smallint (marque_id est int4) doit passer.
    it('GET /api/vehicles/brands/40000/models → 200 (brandId > smallint, valide int4)', async () => {
      const res = await request(app.getHttpServer()).get(
        '/api/vehicles/brands/40000/models',
      );
      expect(res.status).toBe(200);
      expect(stub.getModelsByBrand.mock.calls[0][0]).toBe(40000);
    });

    // Régression #686 : modelId > smallint (modele_id int4, max DB 667022)
    // renvoyait 400 sur ~82% des modèles. Doit atteindre le service.
    it('GET /api/vehicles/models/667022/types → 200 (modelId int4 max réel)', async () => {
      const res = await request(app.getHttpServer()).get(
        '/api/vehicles/models/667022/types',
      );
      expect(res.status).toBe(200);
      expect(stub.getTypesByModel.mock.calls[0][0]).toBe(667022);
    });
  });

  // Une année explicite ne doit jamais être perdue en route : 1999 perdue
  // deviendrait une recherche sans année (plancher du catalogue, décision 324).
  describe('Année demandée transmise aux recherches', () => {
    it.each([
      ['search/advanced?q=x&year=1999', searchAdvanced, ['x', 20, 1999]],
      ['search/mine/X?year=1999', stub.searchByMineCode, ['X', { year: 1999 }]],
      ['search/cnit/X?year=1999', searchByCnit, ['X', { year: 1999 }]],
      ['mines/model/1?year=1999', stub.getMinesByModel, [1, { year: 1999 }]],
    ])('GET %s', async (path, service, args) => {
      const res = await request(app.getHttpServer()).get(
        `/api/vehicles/${path}`,
      );
      expect(res.status).toBe(200);
      expect(service).toHaveBeenLastCalledWith(...args);
    });

    it('année illisible : 400, pas une recherche sans année', async () => {
      const res = await request(app.getHttpServer()).get(
        '/api/vehicles/search/mine/X?year=99',
      );
      expect(res.status).toBe(400);
      expect(stub.searchByMineCode).not.toHaveBeenCalled();
    });

    it('includeHistorical atteint les listes de modèles et de motorisations', async () => {
      for (const [path, service] of [
        ['brands/42/models', stub.getModelsByBrand],
        ['models/42/types', stub.getTypesByModel],
      ] as const) {
        await request(app.getHttpServer()).get(
          `/api/vehicles/${path}?includeHistorical=true`,
        );
        expect(service).toHaveBeenLastCalledWith(
          42,
          expect.objectContaining({ includeHistorical: true }),
        );
      }
    });
  });

  describe('Formulaires : plancher du catalogue', () => {
    const forms = new VehiclesFormsController(
      { searchAdvanced } as unknown as VehiclesService,
      {} as VehicleSearchService,
      stub as unknown as VehicleTypesService,
    );
    const years = async (query: Record<string, string>) =>
      (await forms.getAllYears(query)).years.map(({ year }) => year);

    it('années : 1998–2003 rend 2003 à 2000, 1995–1998 rend un vide qualifié', async () => {
      stub.getTypeById.mockResolvedValueOnce({
        type_year_from: '1998',
        type_year_to: '2003',
      });
      expect(await years({ typeId: '13181' })).toEqual([
        2003, 2002, 2001, 2000,
      ]);
      stub.getTypeById.mockResolvedValueOnce({
        type_year_from: '1995',
        type_year_to: '1998',
      });
      expect(await forms.getAllYears({ typeId: '5554' })).toMatchObject({
        years: [],
        totalYears: 0,
        code: 'YEAR_BELOW_CATALOG_FLOOR',
      });
    });

    it('plage générique : commence en 2000', async () => {
      expect((await years({})).at(-1)).toBe(2000);
    });

    it('1999 demandé : vide qualifié sans lecture', async () => {
      searchAdvanced.mockClear();
      for (const res of [
        await forms.getAllModels({}, { year: 1999 }),
        await forms.getAllTypes({ modelId: '1' }, { year: 1999 }),
        await forms.getAllYears({ typeId: '1' }, { year: 1999 }),
      ])
        expect(res).toMatchObject({
          code: 'YEAR_BELOW_CATALOG_FLOOR',
          message: "Catalogue à partir de l'année 2000",
        });
      expect(searchAdvanced).not.toHaveBeenCalled();
      expect(stub.getTypesByModel).not.toHaveBeenCalled();
      expect(stub.getTypeById).not.toHaveBeenCalled();
    });
  });
});
