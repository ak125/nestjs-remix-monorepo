/**
 * Mandat IC, complément 1 — l'adresse transmise par le tunnel
 * (`POST /api/cart/shipping`) décide de la zone du port relu dans le panier
 * (`GET /api/cart`) : le forfait métropole ne vaut ni en Corse ni en DOM-TOM.
 */

// getAppConfig() lit process.env à la construction des services importés.
process.env.SUPABASE_URL ||= 'https://exemple.supabase.co';
process.env.SUPABASE_SERVICE_ROLE_KEY ||= 'cle-de-service-factice';

import type { CartDataService } from '../../../database/services/cart-data.service';
import type { PiecePriceDataService } from '@database/services/piece-price-data.service';
import {
  ShippingCalculatorService,
  type ShippingZone,
} from '../services/shipping-calculator.service';
import type { RequestWithUser } from './cart-controller.utils';
import { CartCoreController } from './cart-core.controller';
import { CartShippingController } from './cart-shipping.controller';

const PORT_FACTICE: Record<ShippingZone, number> = {
  france: 9.9,
  corse: 12.3,
  domtom1: 28.6,
  domtom2: 44.9,
};

const req = {
  headers: {},
  sessionID: 'session-test',
  session: {},
} as unknown as RequestWithUser;

/** Les deux contrôleurs sur le même panier ; l'adresse appliquée y est gardée. */
function sujet() {
  let adresse: unknown = null;
  const cartData = {
    getCartWithMetadata: jest.fn().mockResolvedValue({
      items: [{ product_id: '42', quantity: 1 }],
      stats: {
        totalQuantity: 1,
        subtotal: 54.38,
        consigne_total: 0,
        promoDiscount: 0,
        totalWeightG: 2018,
      },
    }),
    getAppliedShipping: jest.fn(async () => adresse),
    applyShipping: jest.fn(async (_panier: string, infos: unknown) => {
      adresse = infos;
    }),
  } as unknown as CartDataService;
  const calculator = new ShippingCalculatorService({
    findWeightsInGrams: jest.fn().mockResolvedValue(new Map([[42, 2018]])),
  } as unknown as PiecePriceDataService);
  jest
    .spyOn(calculator, 'calculateByWeight')
    .mockImplementation((_g, _ttc, zone = 'france') => PORT_FACTICE[zone]);

  return {
    core: new CartCoreController(cartData, calculator),
    shipping: new CartShippingController(cartData, calculator),
  };
}

describe('Panier — port de la zone livrée', () => {
  it('aucune adresse connue → port de la métropole, aucune zone annoncée', async () => {
    const cart = await sujet().core.getCart(req);

    expect(cart.totals.shipping).toBe(9.9);
    expect(cart.totals.total).toBe(64.28);
    expect(cart.delivery).toBeNull();
  });

  // Dernière colonne : seuil de gratuité annoncé au frontend. `null` en Corse
  // et en DOM-TOM (amendement du 22 décembre 2026, mandat KP) : aucune promesse.
  it.each<[string, string, ShippingZone, number, number | null, string]>([
    ['75002', 'France', 'france', 64.28, 150, 'en France métropolitaine'],
    ['20200', 'France', 'corse', 66.68, null, 'en Corse'],
    ['97400', 'FR', 'domtom1', 82.98, null, 'à La Réunion'],
    ['98800', 'France', 'domtom2', 99.28, null, 'en Nouvelle-Calédonie'],
  ])(
    '%s (%s) → zone %s, total %s, seuil de gratuité %s, livraison %s',
    async (postalCode, country, zone, total, seuil, destination) => {
      const { core, shipping } = sujet();
      const applied = await shipping.applyShipping(req, {
        postalCode,
        country,
      });
      const cart = await core.getCart(req);

      expect(applied.shipping.zone).toBe(zone);
      expect(cart.totals.shipping).toBe(PORT_FACTICE[zone]);
      expect(cart.totals.total).toBe(total);
      expect(cart.delivery).toEqual({
        zone,
        destination,
        free_from_subtotal: seuil,
        refusal: null,
      });
    },
  );

  it.each<[string, string, string]>([
    ['98400', 'France', 'Nous ne livrons pas cette adresse en ligne.'],
    ['1000', 'Belgique', 'Nous ne livrons pas cette adresse en ligne.'],
    ['10115', 'Autre pays', 'Nous ne livrons pas cette adresse en ligne.'],
    ['', 'Autre pays', 'Nous ne livrons pas cette adresse en ligne.'],
    ['1000', 'France', 'Code postal invalide'],
  ])(
    '%s (%s) → motif au panier, ni port ni gratuité',
    async (postalCode, country, motif) => {
      const { core, shipping } = sujet();
      const applied = await shipping.applyShipping(req, {
        postalCode,
        country,
      });
      const cart = await core.getCart(req);

      expect(applied.shipping).toMatchObject({ cost: 0, isFree: false });
      expect(applied.shipping.refusal).toContain(motif);
      expect(cart.delivery).toMatchObject({
        destination: null,
        free_from_subtotal: null,
        refusal: applied.shipping.refusal,
      });
      expect(cart.totals.shipping).toBe(0);
      expect(cart.totals.total).toBe(54.38);
    },
  );

  it('estimation d’une adresse non servie : refusée', async () => {
    await expect(
      sujet().shipping.calculateShipping(req, {
        postalCode: '98400',
        country: 'France',
      }),
    ).rejects.toThrow('Nous ne livrons pas cette adresse en ligne.');
  });

  it.each<[string, ShippingZone, number | null]>([
    ['75002', 'france', 95.62],
    ['20200', 'corse', null],
    ['97400', 'domtom1', null],
    ['98800', 'domtom2', null],
  ])(
    'estimation %s (%s) → reste avant port offert : %s',
    async (postalCode, zone, reste) => {
      const estimation = await sujet().shipping.calculateShipping(req, {
        postalCode,
        country: 'France',
      });

      expect(estimation.shipping.zone).toBe(zone);
      expect(estimation.shipping.isFree).toBe(false);
      expect(estimation.shipping.method).toBe('Colissimo');
      expect(estimation.remainingForFreeShipping).toBe(reste);
    },
  );

  it('nouvelle adresse en métropole → le panier revient au forfait', async () => {
    const { core, shipping } = sujet();
    await shipping.applyShipping(req, {
      postalCode: '97400',
      country: 'France',
    });
    await shipping.applyShipping(req, {
      postalCode: '69003',
      country: 'France',
    });

    expect((await core.getCart(req)).totals.shipping).toBe(9.9);
  });
});
