process.env.SUPABASE_URL = process.env.SUPABASE_URL || 'http://localhost:54321';
process.env.SUPABASE_SERVICE_KEY =
  process.env.SUPABASE_SERVICE_KEY || 'test-service-key';
process.env.SUPABASE_SERVICE_ROLE_KEY =
  process.env.SUPABASE_SERVICE_ROLE_KEY || 'test-service-role-key';

import { Injectable, Module } from '@nestjs/common';
import type { ModuleRef } from '@nestjs/core';
import { Test } from '@nestjs/testing';
import { RmBuilderService } from '../../rm';
import { RmVehicleOfferAdapter } from './rm-vehicle-offer.adapter';

function build(getPageCompleteV2: jest.Mock) {
  const get = jest.fn().mockReturnValue({ getPageCompleteV2 });
  const service = new RmVehicleOfferAdapter({ get } as unknown as ModuleRef);
  return { service, getPageCompleteV2, get };
}

const page = (products: unknown[]) => ({ success: true, products });

describe('RmVehicleOfferAdapter — offre vendable lue par la page R2', () => {
  it('lit la page R2 de chaque gamme, à la limite canonique', async () => {
    const { service, getPageCompleteV2 } = build(
      jest.fn().mockResolvedValue(page([])),
    );

    await service.checkSellableOffers(19052, [402, 259]);

    expect(getPageCompleteV2).toHaveBeenCalledTimes(2);
    expect(getPageCompleteV2).toHaveBeenCalledWith({
      gamme_id: 402,
      vehicle_id: 19052,
      observe: false,
    });
    expect(getPageCompleteV2).toHaveBeenCalledWith({
      gamme_id: 259,
      vehicle_id: 19052,
      observe: false,
    });
  });

  it('available : la page porte au moins un produit vendable', async () => {
    const { service } = build(
      jest.fn().mockResolvedValue(
        page([
          { price_ttc: 0, stock_status: 'OUT_OF_STOCK' },
          { price_ttc: 31.4, stock_status: 'IN_STOCK' },
        ]),
      ),
    );

    await expect(service.checkSellableOffers(19052, [402])).resolves.toEqual([
      { pg_id: 402, state: 'available' },
    ]);
  });

  it.each([
    [
      'un seul produit à 0 € en rupture',
      page([{ price_ttc: 0, stock_status: 'OUT_OF_STOCK' }]),
    ],
    ['une page sans produit', page([])],
    ['une combinaison vide (success:false sans erreur)', { success: false }],
    [
      'un véhicule inconnu',
      { success: false, error: { code: 'VEHICLE_NOT_FOUND', message: 'x' } },
    ],
    [
      'une gamme inconnue',
      { success: false, error: { code: 'GAMME_NOT_FOUND', message: 'x' } },
    ],
  ])('none : %s', async (_label, result) => {
    const { service } = build(jest.fn().mockResolvedValue(result));

    await expect(service.checkSellableOffers(19052, [259])).resolves.toEqual([
      { pg_id: 259, state: 'none' },
    ]);
  });

  it.each([
    ['RPC_ERROR', { success: false, error: { code: 'RPC_ERROR' } }],
    ['EXCEPTION', { success: false, error: { code: 'EXCEPTION' } }],
  ])(
    'unknown : la page est indisponible (%s), ce qui ne prouve pas une absence d’offre',
    async (_code, result) => {
      const { service } = build(jest.fn().mockResolvedValue(result));

      await expect(service.checkSellableOffers(19052, [259])).resolves.toEqual([
        { pg_id: 259, state: 'unknown' },
      ]);
    },
  );

  it('unknown : une exception sur une gamme ne fait pas tomber les autres', async () => {
    const { service } = build(
      jest
        .fn()
        .mockRejectedValueOnce(new Error('redis down'))
        .mockResolvedValueOnce(
          page([{ price_ttc: 12, stock_status: 'LOW_STOCK' }]),
        ),
    );

    await expect(
      service.checkSellableOffers(19052, [259, 402]),
    ).resolves.toEqual([
      { pg_id: 259, state: 'unknown' },
      { pg_id: 402, state: 'available' },
    ]);
  });

  it('aucune gamme : aucune lecture', async () => {
    const { service, getPageCompleteV2, get } = build(jest.fn());

    await expect(service.checkSellableOffers(19052, [])).resolves.toEqual([]);
    expect(get).not.toHaveBeenCalled();
    expect(getPageCompleteV2).not.toHaveBeenCalled();
  });
});

describe('RmVehicleOfferAdapter — résolution du modèle de lecture R2', () => {
  it('le trouve dans un autre module de l’application, sans l’importer', async () => {
    const getPageCompleteV2 = jest
      .fn()
      .mockResolvedValue(page([{ price_ttc: 12, stock_status: 'IN_STOCK' }]));

    @Module({
      providers: [
        { provide: RmBuilderService, useValue: { getPageCompleteV2 } },
      ],
    })
    class ReadModelStandIn {}

    @Injectable()
    class Consumer {
      constructor(readonly offers: RmVehicleOfferAdapter) {}
    }

    @Module({ providers: [RmVehicleOfferAdapter, Consumer] })
    class DiagnosticStandIn {}

    const moduleRef = await Test.createTestingModule({
      imports: [ReadModelStandIn, DiagnosticStandIn],
    }).compile();

    await expect(
      moduleRef.get(Consumer).offers.checkSellableOffers(19052, [402]),
    ).resolves.toEqual([{ pg_id: 402, state: 'available' }]);
    await moduleRef.close();
  });

  it('unknown pour chaque gamme quand il n’est pas enregistré, en une seule recherche', async () => {
    const moduleRef = await Test.createTestingModule({
      providers: [RmVehicleOfferAdapter],
    }).compile();
    const service = moduleRef.get(RmVehicleOfferAdapter);

    await expect(
      service.checkSellableOffers(19052, [402, 259]),
    ).resolves.toEqual([
      { pg_id: 402, state: 'unknown' },
      { pg_id: 259, state: 'unknown' },
    ]);
    await moduleRef.close();
  });
});
