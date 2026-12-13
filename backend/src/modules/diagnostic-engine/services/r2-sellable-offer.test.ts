import { hasSellableOffer, isSellableOffer } from './r2-sellable-offer';

/**
 * Parité avec la règle que la page R2 applique à ses produits
 * (frontend/app/utils/stock.utils.ts, isSellable). La table reprend les cas de
 * frontend/tests/unit/stock-utils-sellable.test.ts : si la règle du frontend
 * change, cette table doit changer avec elle.
 */
describe('isSellableOffer — même règle que isSellable du frontend', () => {
  it.each<[number | undefined, string | undefined, boolean]>([
    [0, undefined, false],
    [0, 'IN_STOCK', false],
    [undefined, undefined, false],
    [Number.NaN, undefined, false],
    [-5, undefined, false],
    [42.9, undefined, true],
    [42.9, '', true],
    [42.9, 'IN_STOCK', true],
    [42.9, 'LOW_STOCK', true],
    [42.9, 'PREORDER', true],
    [42.9, 'En stock', true],
    [42.9, 'available', true],
    [42.9, 'Sur commande', true],
    [42.9, 'OUT_OF_STOCK', false],
  ])('prix %p, stock %p → %p', (price, stockStatus, expected) => {
    expect(isSellableOffer(price, stockStatus)).toBe(expected);
  });
});

describe('hasSellableOffer — au moins un produit vendable dans la page', () => {
  it('une page sans produit, ou sans liste, ne porte aucune offre', () => {
    expect(hasSellableOffer([])).toBe(false);
    expect(hasSellableOffer(null)).toBe(false);
    expect(hasSellableOffer(undefined)).toBe(false);
  });

  it('un seul produit à 0 € en rupture ne fait pas une offre', () => {
    expect(
      hasSellableOffer([{ price_ttc: 0, stock_status: 'OUT_OF_STOCK' }]),
    ).toBe(false);
  });

  it('un produit vendable suffit, même entouré de produits non vendables', () => {
    expect(
      hasSellableOffer([
        { price_ttc: 0, stock_status: 'OUT_OF_STOCK' },
        { price_ttc: 19.9, stock_status: 'OUT_OF_STOCK' },
        { price_ttc: 24.5, stock_status: 'PREORDER' },
      ]),
    ).toBe(true);
  });
});
