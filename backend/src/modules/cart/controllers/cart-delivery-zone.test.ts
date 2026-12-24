/**
 * Mandat IC, complément 1 — l'adresse transmise par le tunnel
 * (`POST /api/cart/shipping`) décide de la zone du port relu dans le panier
 * (`GET /api/cart`) : le forfait métropole ne vaut ni en Corse ni en DOM-TOM.
 */

// getAppConfig() lit process.env à la construction des services importés.
process.env.SUPABASE_URL ||= 'https://exemple.supabase.co';
process.env.SUPABASE_SERVICE_ROLE_KEY ||= 'cle-de-service-factice';

import { TABLES } from '@repo/database-types';
import { CartDataService } from '../../../database/services/cart-data.service';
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

const REFUS =
  'Nous livrons en France métropolitaine, en Corse et à Monaco. Nous ne livrons pas à cette adresse.';

const req = {
  headers: {},
  sessionID: 'session-test',
  session: {},
} as unknown as RequestWithUser;

/** Les deux contrôleurs sur le même panier ; l'adresse appliquée y est gardée. */
function sujet(fiche: { zipCode?: string; country?: string } | null = null) {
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
    getSavedAddress: jest.fn(async () => fiche),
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
    cartData,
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
    ['98000', 'Monaco', 'france', 64.28, 150, 'à Monaco'],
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
        // Aucun délai n'a été donné pour Monaco : pas de date.
        estimate:
          destination === 'à Monaco'
            ? null
            : {
                from: expect.stringMatching(/^\d{4}-\d{2}-\d{2}$/),
                to: expect.stringMatching(/^\d{4}-\d{2}-\d{2}$/),
              },
      });
    },
  );

  it.each<[string, string, string]>([
    ['98400', 'France', 'Nous ne livrons pas à cette adresse.'],
    ['1000', 'Belgique', 'Nous ne livrons pas à cette adresse.'],
    ['10115', 'Autre pays', 'Nous ne livrons pas à cette adresse.'],
    ['', 'Autre pays', 'Nous ne livrons pas à cette adresse.'],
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
        estimate: null,
      });
      expect(cart.totals.shipping).toBe(0);
      expect(cart.totals.total).toBe(54.38);
    },
  );

  it.each<[string, string, string]>([
    ['97400', 'FR', 'à La Réunion'],
    ['97133', 'France', 'à Saint-Barthélemy'],
    ['97800', 'France', 'à Saint-Martin'],
    ['97500', 'France', 'à Saint-Pierre-et-Miquelon'],
    ['98800', 'Nouvelle-Calédonie', 'en Nouvelle-Calédonie'],
  ])(
    'outre-mer %s (%s) → refus au panier, aucun tarif, livraison %s',
    async (postalCode, country, destination) => {
      const { core, shipping } = sujet();
      const applied = await shipping.applyShipping(req, {
        postalCode,
        country,
      });
      const cart = await core.getCart(req);

      expect(applied.shipping).toMatchObject({
        cost: 0,
        isFree: false,
        refusal: REFUS,
      });
      expect(cart.delivery).toMatchObject({
        destination,
        free_from_subtotal: null,
        refusal: REFUS,
      });
      expect(cart.totals.shipping).toBe(0);
      expect(cart.totals.total).toBe(54.38);
    },
  );

  it.each(['98400', '97400', '98800'])(
    'estimation d’une adresse non servie (%s) : refusée',
    async (postalCode) => {
      await expect(
        sujet().shipping.calculateShipping(req, {
          postalCode,
          country: 'France',
        }),
      ).rejects.toThrow(REFUS);
    },
  );

  it.each<[string, ShippingZone, number | null]>([
    ['75002', 'france', 95.62],
    ['20200', 'corse', null],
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

/**
 * Client connecté, aucune adresse encore transmise par le tunnel : l'adresse de
 * sa fiche donne la zone du port, et prévient d'un refus.
 */
describe('Panier — adresse enregistrée du compte', () => {
  const connecte = (authSource = 'customer') =>
    ({
      ...req,
      user: { id: '81500', authSource },
    }) as unknown as RequestWithUser;

  it.each([
    ['97400', 'France', 'à La Réunion'],
    ['97110', 'GUADELOUPE', 'en Guadeloupe'],
    ['1000', 'Belgique', null],
  ])('%s (%s) → refus dès le panier', async (zipCode, country, destination) => {
    const cart = await sujet({ zipCode, country }).core.getCart(connecte());

    expect(cart.delivery).toMatchObject({ destination, refusal: REFUS });
    expect(cart.totals.shipping).toBe(0);
    expect(cart.totals.total).toBe(54.38);
  });

  it.each([
    ['20200', 'France'],
    ['20 000', 'FR'],
    ['20137', 'Corse'],
  ])(
    'Corse, %s (%s) → port de la grille dès le panier, aucune gratuité',
    async (zipCode, country) => {
      const cart = await sujet({ zipCode, country }).core.getCart(connecte());

      expect(cart.totals.shipping).toBe(PORT_FACTICE.corse);
      expect(cart.totals.total).toBe(66.68);
      expect(cart.delivery).toEqual({
        zone: 'corse',
        destination: 'en Corse',
        free_from_subtotal: null,
        refusal: null,
        estimate: {
          from: expect.any(String),
          to: expect.any(String),
        },
      });
    },
  );

  it.each([
    ['métropole', { zipCode: '75002', country: 'France' }],
    ['Monaco', { zipCode: '98000', country: 'Monaco' }],
    // Zéro initial perdu : le tunnel propose « 06000 », le panier se tait.
    ['code à corriger', { zipCode: '6000', country: 'France' }],
    ['fiche vide', {}],
    ['fiche illisible', null],
  ])('%s → panier inchangé', async (_cas, fiche) => {
    const cart = await sujet(fiche).core.getCart(connecte());

    expect(cart.delivery).toBeNull();
    expect(cart.totals.shipping).toBe(9.9);
  });

  it.each(['97400', '20200'])(
    'adresse donnée dans le tunnel → elle prime sur la fiche (%s)',
    async (zipCode) => {
      const { core, shipping, cartData } = sujet({
        zipCode,
        country: 'France',
      });
      await shipping.applyShipping(connecte(), {
        postalCode: '69003',
        country: 'France',
      });
      const cart = await core.getCart(connecte());

      expect(cart.delivery).toMatchObject({ zone: 'france', refusal: null });
      expect(cart.totals.shipping).toBe(9.9);
      expect(cartData.getSavedAddress).not.toHaveBeenCalled();
    },
  );

  it.each([
    ['invité', req],
    // Les identifiants du personnel et des clients peuvent se recouvrir.
    ['personnel', connecte('admin')],
  ])('%s → aucune fiche client lue', async (_cas, requete) => {
    const { core, cartData } = sujet({ zipCode: '20200', country: 'France' });
    const cart = await core.getCart(requete);

    expect(cart.delivery).toBeNull();
    expect(cart.totals.shipping).toBe(9.9);
    expect(cartData.getSavedAddress).not.toHaveBeenCalled();
  });

  it('lecture de la fiche : code postal et pays seulement, erreur → null', async () => {
    const service = Object.create(CartDataService.prototype) as CartDataService;
    const reponse = {
      data: { cst_zip_code: '97400', cst_country: 'France' } as unknown,
      error: null as { message: string } | null,
    };
    const requete = {
      select: jest.fn(() => requete),
      eq: jest.fn(() => requete),
      maybeSingle: jest.fn(async () => reponse),
    };
    const from = jest.fn(() => requete);
    Object.assign(service, {
      supabase: { from },
      logger: { warn: jest.fn() },
    });

    await expect(service.getSavedAddress('81500')).resolves.toEqual({
      zipCode: '97400',
      country: 'France',
    });
    expect(from).toHaveBeenCalledWith(TABLES.xtr_customer);
    expect(requete.select).toHaveBeenCalledWith('cst_zip_code, cst_country');
    expect(requete.eq).toHaveBeenCalledWith('cst_id', '81500');

    reponse.data = null;
    await expect(service.getSavedAddress('81500')).resolves.toBeNull();
    reponse.error = { message: 'indisponible' };
    await expect(service.getSavedAddress('81500')).resolves.toBeNull();
  });
});
