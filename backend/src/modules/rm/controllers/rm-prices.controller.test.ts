import { ServiceUnavailableException } from '@nestjs/common';
import { RmController } from './rm.controller';

function listing() {
  const page = {
    success: true,
    cacheHit: true,
    minPrice: 11,
    filters: { price_range: { min: 11, max: 20 } },
    products: [
      { piece_id: 6381981, price_ttc: 11, stock_status: 'IN_STOCK' },
      { piece_id: 2, price_ttc: 20, stock_status: 'PREORDER' },
      { piece_id: 3, price_ttc: 17, stock_status: 'OUT_OF_STOCK' },
    ],
    grouped_pieces: [
      {
        pieces: [
          { id: 6381981, prix_ttc: 11, prix_unitaire: 11, dispo: true },
          { id: 2, prix_ttc: 20, prix_unitaire: 20, dispo: true },
          { id: 4, prix_ttc: 0, prix_unitaire: 0, dispo: false },
        ],
      },
    ],
  };
  const findSellablePrices = jest.fn().mockResolvedValue(
    new Map([
      [6381981, { pri_vente_ttc_n: '10.56' }],
      [3, { pri_vente_ttc_n: 17.1 }],
      [4, { pri_vente_ttc_n: 19 }],
    ]),
  );
  const controller = new RmController(
    { getPageCompleteV2: async () => page } as never,
    {} as never,
    {} as never,
    { findSellablePrices } as never,
  );
  return {
    read: () => controller.getPageV2(7, 19052, 500),
    page,
    findSellablePrices,
  };
}

it('relit le TTC du panier par lot sans modifier le cache ni réactiver une pièce', async () => {
  const { read, page, findSellablePrices } = listing();
  const result = await read();
  expect(findSellablePrices).toHaveBeenCalledTimes(1);
  expect(findSellablePrices).toHaveBeenCalledWith([6381981, 2, 3, 4]);
  expect(result.products.map((p) => p.price_ttc)).toEqual([10.56, 0, 0]);
  expect(
    result.grouped_pieces[0].pieces.map((p) => [
      p.prix_ttc,
      p.prix_unitaire,
      p.dispo,
    ]),
  ).toEqual([
    [10.56, 10.56, true],
    [0, 0, false],
    [0, 0, false],
  ]);
  expect(result.minPrice).toBe(10.56);
  expect(result.filters.price_range).toEqual({ min: 10.56, max: 10.56 });
  expect(page.grouped_pieces[0].pieces[0].prix_ttc).toBe(11);
  expect(page.products[0].price_ttc).toBe(11);
});

it('distingue une panne de lecture des tarifs de leur absence', async () => {
  const { read, findSellablePrices } = listing();
  findSellablePrices.mockRejectedValueOnce(new Error('private'));
  await expect(read()).rejects.toBeInstanceOf(ServiceUnavailableException);
  findSellablePrices.mockResolvedValueOnce(new Map());
  expect((await read()).minPrice).toBeNull();
});
