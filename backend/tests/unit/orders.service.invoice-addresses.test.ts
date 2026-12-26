/**
 * OrdersService.getInvoiceAddresses — adresses affichées par la facture.
 *
 * La copie prise à la commande fait foi. Sans copie, la fiche du carnet
 * d'adresses n'est lue que pour le client de la commande. Valeurs fictives.
 */

import { TABLES } from '@repo/database-types';
import { OrdersService } from '../../src/modules/orders/services/orders.service';

const SNAPSHOT = {
  firstName: 'Camille',
  lastName: 'Essai',
  address: '1 rue du Test',
  addressLine2: null,
  zipCode: '75000',
  city: 'Paris',
  country: 'France',
  phone: '0100000000',
  snapshotAt: '2026-12-01T00:00:00.000Z',
};

const COPY = {
  civility: null,
  lastName: 'Essai',
  firstName: 'Camille',
  address: '1 rue du Test',
  zipCode: '75000',
  city: 'Paris',
  country: 'France',
};

function makeService(rows: Record<string, Record<string, unknown>[]> = {}) {
  // Sans le constructeur : il exige la configuration de la base.
  const service: OrdersService = Object.create(OrdersService.prototype);
  const from = jest.fn((table: string) => {
    let found = rows[table] ?? [];
    const builder = {
      select: () => builder,
      eq: (column: string, value: unknown) => {
        found = found.filter((row) => row[column] === value);
        return builder;
      },
      maybeSingle: async () => ({ data: found[0] ?? null, error: null }),
    };
    return builder;
  });
  Object.defineProperty(service, 'supabase', { value: { from } });
  return { service, from };
}

const BOOK = {
  [TABLES.xtr_customer_billing_address]: [
    {
      cba_id: '7',
      cba_cst_id: 'client-a',
      cba_civility: 'Mme',
      cba_name: 'Essai',
      cba_fname: 'Camille',
      cba_address: '2 rue du Test',
      cba_zip_code: '69000',
      cba_city: 'Lyon',
      cba_country: 'France',
      cba_tel: '0100000000',
      cba_mail: 'client.a@example.test',
    },
  ],
};

describe('OrdersService.getInvoiceAddresses', () => {
  it('rend la copie de la commande, sans téléphone ni lecture du carnet', async () => {
    const { service, from } = makeService(BOOK);

    const res = await service.getInvoiceAddresses({
      ord_cst_id: 'client-a',
      ord_cba_id: '7',
      ord_billing_snapshot: SNAPSHOT,
      ord_shipping_snapshot: SNAPSHOT,
    });

    expect(res).toEqual({ billing_address: COPY, delivery_address: COPY });
    expect(from).not.toHaveBeenCalled();
  });

  it('sans copie, lit la fiche désignée par la commande', async () => {
    const { service } = makeService(BOOK);

    const res = await service.getInvoiceAddresses({
      ord_cst_id: 'client-a',
      ord_cba_id: '7',
      ord_cda_id: null,
      ord_billing_snapshot: null,
      ord_shipping_snapshot: null,
    });

    expect(res).toEqual({
      billing_address: {
        civility: 'Mme',
        lastName: 'Essai',
        firstName: 'Camille',
        address: '2 rue du Test',
        zipCode: '69000',
        city: 'Lyon',
        country: 'France',
      },
      delivery_address: null,
    });
  });

  it("ne rend pas la fiche d'un autre client", async () => {
    const { service } = makeService(BOOK);

    const res = await service.getInvoiceAddresses({
      ord_cst_id: 'client-b',
      ord_cba_id: '7',
      ord_cda_id: null,
      ord_billing_snapshot: null,
      ord_shipping_snapshot: null,
    });

    expect(res).toEqual({ billing_address: null, delivery_address: null });
  });
});
