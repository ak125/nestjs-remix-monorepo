import { TABLES } from '@repo/database-types';
import { ShippingCalculatorService } from '../../src/modules/cart/services/shipping-calculator.service';
import { OrdersController } from '../../src/modules/orders/controllers/orders.controller';
import {
  OrdersService,
  type CreateOrderData,
} from '../../src/modules/orders/services/orders.service';

/**
 * Questions 73, 180 et 186 : une adresse non servie (étranger, outre-mer) est refusée par le serveur avant la
 * commande. Les services sont réels ; toute lecture ou écriture en base, tout
 * compte et tout mail passent par des doubles qui ne doivent pas être appelés.
 */
const REFUS =
  'Nous livrons en France métropolitaine, en Corse et à Monaco. Nous ne livrons pas à cette adresse.';

function banc() {
  const interdit = () => jest.fn();
  const calculator = new ShippingCalculatorService({} as never);
  const service = Object.create(OrdersService.prototype) as OrdersService;
  const base = { from: interdit(), rpc: interdit() };
  const callRpc = interdit();
  const lignes = interdit().mockRejectedValue(new Error('adresse acceptée'));
  Object.assign(service, {
    shippingCalculator: calculator,
    supabase: base,
    callRpc,
    lignesAuTarifEnVigueur: lignes,
    logger: { log: jest.fn(), warn: jest.fn(), error: jest.fn() },
  });
  const auth = { isEmailRegistered: interdit(), register: interdit() };
  const mail = { sendGuestAccountActivation: interdit() };
  const cache = { set: interdit() };
  const controller = new OrdersController(
    service,
    auth as never,
    mail as never,
    cache as never,
    { isEnabled: () => false } as never, // facturation éteinte
  );
  Object.assign(controller, {
    logger: { log: jest.fn(), warn: jest.fn(), error: jest.fn() },
  });
  const rienEcrit = () => {
    for (const espion of [
      base.from,
      base.rpc,
      callRpc,
      lignes,
      auth.isEmailRegistered,
      auth.register,
      mail.sendGuestAccountActivation,
      cache.set,
    ]) {
      expect(espion).not.toHaveBeenCalled();
    }
  };
  return { service, controller, lignes, rienEcrit };
}

const commande = (zipCode?: string, country?: string): CreateOrderData => {
  const adresse = { firstName: 'A', lastName: 'B', zipCode, country };
  return {
    customerId: '1',
    guestEmail: 'essai@example.com',
    idempotencyKey: 'ik-essai',
    orderLines: [
      {
        productId: '1',
        productName: 'x',
        productReference: 'x',
        quantity: 1,
        unitPrice: 200,
      },
    ],
    billingAddress: { ...adresse, zipCode: '75002', country: 'France' },
    shippingAddress: adresse,
  };
};

const NON_SERVIES: Array<[string, string, string]> = [
  ['Terres australes', '98400', 'France'],
  ['Belgique', '1000', 'Belgique'],
  ['Allemagne', '10115', 'Allemagne'],
  ['Autre pays', '', 'Autre pays'],
  // Outre-mer (questions 180 et 186) : chaque préfixe de la table des zones.
  ['Guadeloupe', '97110', 'Guadeloupe'],
  ['Saint-Barthélemy', '97133', 'France'],
  ['Saint-Martin', '97150', 'France'],
  ['Martinique', '97200', 'France'],
  ['Guyane', '97300', 'France'],
  ['La Réunion', '97400', 'France'],
  ['Saint-Pierre-et-Miquelon', '97500', 'France'],
  ['Mayotte', '97600', 'France'],
  ['Saint-Barthélemy (977)', '97700', 'France'],
  ['Saint-Martin (978)', '97800', 'France'],
  ['Wallis-et-Futuna', '98600', 'France'],
  ['Polynésie française', '98714', 'France'],
  ['Nouvelle-Calédonie', '98800', 'France'],
];

describe('Création de commande : adresse non servie', () => {
  it.each(NON_SERVIES)(
    'POST /api/orders — %s : refusée, rien d’écrit',
    async (_cas, code, pays) => {
      const { controller, rienEcrit } = banc();
      await expect(
        controller.createOrder(commande(code, pays), {
          user: { id: '1' },
        } as never),
      ).rejects.toMatchObject({
        message: REFUS,
        code: 'SHIPPING.ADDRESS_NOT_SERVED',
      });
      rienEcrit();
    },
  );

  it.each(NON_SERVIES)(
    'POST /api/orders/guest — %s : refusée, ni compte ni commande',
    async (_cas, code, pays) => {
      const { controller, rienEcrit } = banc();
      await expect(
        controller.createGuestOrder(commande(code, pays) as never, {} as never),
      ).rejects.toMatchObject({ message: REFUS });
      rienEcrit();
    },
  );

  it('le service refuse aussi, quel que soit l’appelant', async () => {
    const { service, rienEcrit } = banc();
    await expect(
      service.createOrder(commande('10115', 'Allemagne')),
    ).rejects.toMatchObject({ message: REFUS });
    rienEcrit();
  });

  it('adresse absente : refusée', async () => {
    const { service, rienEcrit } = banc();
    await expect(
      service.createOrder({
        ...commande(),
        shippingAddress: undefined as never,
      }),
    ).rejects.toMatchObject({ code: 'SHIPPING.ADDRESS_NOT_SERVED' });
    rienEcrit();
  });

  it.each([
    ['75002', 'France'],
    ['20200', 'Corse'],
    ['20000', 'France'],
    ['98000', 'Monaco'],
    ['98000', 'France'],
    ['00100', 'France'],
  ])('%s, %s : la commande suit son cours', async (code, pays) => {
    const { service, lignes } = banc();
    await expect(service.createOrder(commande(code, pays))).rejects.toThrow(
      'adresse acceptée',
    );
    expect(lignes).toHaveBeenCalledTimes(1);
  });
});

/** Commandes passées avant le refus : elles restent lisibles partout. */
describe('Commande ancienne livrée outre-mer', () => {
  const ancienne = {
    ord_id: '900001',
    ord_cst_id: '1',
    ord_ords_id: '6',
    ord_is_pay: '1',
    ord_shipping_fee_ttc: '28.60',
    ord_total_ttc: '82.98',
    ord_billing_snapshot: null,
    ord_shipping_snapshot: {
      firstName: 'Camille',
      lastName: 'Essai',
      address: '1 rue du Test',
      zipCode: '97400',
      city: 'Saint-Denis',
      country: 'France',
    },
  };

  function bancAncienne() {
    const { service, controller } = banc();
    const reponse = (table: string) =>
      table === TABLES.xtr_order
        ? { data: ancienne, error: null }
        : { data: null, error: null };
    const from = jest.fn((table: string) => {
      const requete = {
        select: () => requete,
        eq: () => requete,
        single: async () => reponse(table),
        maybeSingle: async () => reponse(table),
        then: (suite: (valeur: unknown) => unknown) =>
          Promise.resolve({ data: [], error: null }).then(suite),
      };
      return requete;
    });
    Object.assign(service, { supabase: { from } });
    return { service, controller };
  }

  it('page de compte : commande et port payé rendus', async () => {
    const { controller } = bancAncienne();
    const vue = await controller.getOrderById(
      900001 as never,
      {
        user: { id: '1' },
      } as never,
    );
    expect(vue).toMatchObject({
      data: { ord_id: '900001', ord_shipping_fee_ttc: '28.60' },
    });
  });

  it('page de compte, facture : adresse de livraison rendue', async () => {
    const { controller } = bancAncienne();
    const vue = await controller.getOrderById(
      900001 as never,
      { user: { id: '1' } } as never,
      'invoice',
    );
    expect(JSON.stringify(vue)).toContain('97400');
  });

  it('administration : commande rendue avec son adresse', async () => {
    const { controller } = bancAncienne();
    const texte = JSON.stringify(
      await controller.getOrderByIdAdmin(900001 as never),
    );
    expect(texte).toContain('900001');
    expect(texte).toContain('97400');
  });
});
