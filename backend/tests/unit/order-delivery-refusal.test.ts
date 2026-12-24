import { ShippingCalculatorService } from '../../src/modules/cart/services/shipping-calculator.service';
import { OrdersController } from '../../src/modules/orders/controllers/orders.controller';
import {
  OrdersService,
  type CreateOrderData,
} from '../../src/modules/orders/services/orders.service';

/**
 * Question 73 : une adresse non servie est refusée par le serveur avant la
 * commande. Les services sont réels ; toute lecture ou écriture en base, tout
 * compte et tout mail passent par des doubles qui ne doivent pas être appelés.
 */
const REFUS =
  'Nous ne livrons pas cette adresse en ligne. Contactez-nous au 01 48 47 96 27 ou par le formulaire.';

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
    ['97110', 'Guadeloupe'],
    ['98000', 'Monaco'],
    ['00100', 'France'],
  ])('%s, %s : la commande suit son cours', async (code, pays) => {
    const { service, lignes } = banc();
    await expect(service.createOrder(commande(code, pays))).rejects.toThrow(
      'adresse acceptée',
    );
    expect(lignes).toHaveBeenCalledTimes(1);
  });
});
