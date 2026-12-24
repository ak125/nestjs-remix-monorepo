import { ShippingCalculatorService } from '../../src/modules/cart/services/shipping-calculator.service';
import { ShippingService } from '../../src/modules/shipping/shipping.service';

/**
 * `POST /shipping/calculate/:orderId` (administrateur) : le seuil de gratuité se
 * juge sur les articles, jamais sur un total qui contient déjà le port.
 */
describe('ShippingService.calculateShippingFee', () => {
  const env = { ...process.env };
  const realFetch = global.fetch;

  beforeEach(() => {
    process.env.SUPABASE_URL = 'http://127.0.0.1:9';
    process.env.SUPABASE_SERVICE_ROLE_KEY = 'factice';
  });
  afterEach(() => {
    process.env = { ...env };
    global.fetch = realFetch;
  });

  it.each([
    ['145.00', '154.90', 9.9],
    ['149.99', '159.89', 9.9],
    ['150.00', '150.00', 0],
  ])('articles %s €, total %s € → port %s €', async (articles, total, port) => {
    global.fetch = jest.fn(async (url: unknown) => ({
      ok: true,
      json: async () =>
        String(url).includes('___xtr_order?')
          ? [{ ord_id: '1', ord_amount_ttc: articles, ord_total_ttc: total }]
          : [],
    })) as unknown as typeof fetch;
    const calculator = new ShippingCalculatorService({
      findWeightsInGrams: jest.fn().mockResolvedValue(new Map()),
    } as never);

    const service = new ShippingService(calculator);
    await expect(service.calculateShippingFee(1)).resolves.toBe(port);
  });
});
