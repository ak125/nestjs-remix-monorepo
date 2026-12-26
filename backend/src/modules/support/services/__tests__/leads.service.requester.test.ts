/**
 * LeadsService — qui a déposé la demande.
 *
 *  - `contact` : les coordonnées saisies dans le formulaire, lues dans le
 *    contenu de la demande ;
 *  - `customer` : la fiche du client rattaché, lue par une requête séparée,
 *    seulement quand la demande porte un client.
 *
 * Faux client Supabase par table : aucune base. Identités fictives.
 */
import { BadRequestException } from '@nestjs/common';
import { TABLES } from '@repo/database-types';
import { LeadsService } from '../leads.service';

type Result = { data: unknown; error: unknown; count?: number | null };

function makeService(options: {
  leads: Array<Record<string, unknown>>;
  customers?: Array<Record<string, unknown>>;
  customersError?: { message: string };
}) {
  const reads: Array<{ table: string; select?: string; ids?: string[] }> = [];
  const from = jest.fn((table: string) => {
    const read: { table: string; select?: string; ids?: string[] } = { table };
    reads.push(read);
    const isCustomers = table === TABLES.xtr_customer;
    const list: Result = isCustomers
      ? options.customersError
        ? { data: null, error: options.customersError }
        : { data: options.customers ?? [], error: null }
      : { data: options.leads, count: options.leads.length, error: null };
    const one: Result = { data: options.leads[0] ?? null, error: null };
    const chain: Record<string, unknown> = {};
    for (const op of ['eq', 'not', 'order', 'lte', 'update']) {
      chain[op] = () => chain;
    }
    chain.select = (columns: string) => {
      read.select = columns;
      return chain;
    };
    chain.in = (_column: string, ids: string[]) => {
      read.ids = ids;
      return chain;
    };
    chain.range = async () => list;
    chain.maybeSingle = async () => one;
    chain.single = async () => one;
    chain.then = (resolve: (value: Result) => unknown) => resolve(list);
    return chain;
  });
  const service = Object.create(LeadsService.prototype) as LeadsService;
  Object.defineProperty(service, 'supabase', { value: { from } });
  Object.defineProperty(service, 'logger', {
    value: { log: jest.fn(), error: jest.fn(), warn: jest.fn() },
  });
  const customerReads = () =>
    reads.filter((read) => read.table === TABLES.xtr_customer);
  return { service, reads, customerReads };
}

const MESSAGE = 'Bonjour, pouvez-vous me rappeler ?';

function content(contact?: Record<string, unknown>): string {
  const details = { priority: 'normal', category: 'general', contact };
  return `${MESSAGE}\n\n--- MÉTADONNÉES ---\n${JSON.stringify(details, null, 2)}`;
}

function lead(overrides: Record<string, unknown> = {}) {
  return {
    msg_id: 'msg_1',
    msg_cst_id: null,
    msg_crm_status: 'new',
    msg_content: content({
      name: 'Camille Exemple',
      email: 'camille@example.test',
      phone: '01 00 00 00 00',
    }),
    ...overrides,
  };
}

const CUSTOMER = {
  cst_id: 'cst-1',
  cst_name: 'Exemple',
  cst_fname: 'Dominique',
  cst_mail: 'dominique@example.test',
  cst_tel: '02 00 00 00 00',
  cst_gsm: '06 00 00 00 00',
};

describe('LeadsService — coordonnées du demandeur', () => {
  it('listLeads : rend les coordonnées saisies, sans client rattaché', async () => {
    const { service, customerReads } = makeService({ leads: [lead()] });

    const { rows } = await service.listLeads({});

    expect(rows[0].contact).toEqual({
      name: 'Camille Exemple',
      email: 'camille@example.test',
      phone: '01 00 00 00 00',
    });
    expect(rows[0].customer).toBeNull();
    expect(customerReads()).toHaveLength(0);
  });

  it('getLead : rend les coordonnées saisies', async () => {
    const { service } = makeService({ leads: [lead()] });

    const row = await service.getLead('msg_1');

    expect(row.contact).toEqual({
      name: 'Camille Exemple',
      email: 'camille@example.test',
      phone: '01 00 00 00 00',
    });
    expect(row.customer).toBeNull();
  });

  it('demande antérieure, sans coordonnées enregistrées : contact null', async () => {
    const { service } = makeService({
      leads: [lead({ msg_content: content() }), lead({ msg_content: MESSAGE })],
    });

    const { rows } = await service.listLeads({});

    expect(rows.map((row) => row.contact)).toEqual([null, null]);
  });

  it('changement de statut : la ligne rendue garde les coordonnées', async () => {
    const { service } = makeService({ leads: [lead()] });

    const row = await service.updateLeadStatus('msg_1', 'contacted', null);

    expect(row.contact?.email).toBe('camille@example.test');
  });
});

describe('LeadsService — fiche du client rattaché', () => {
  it('la demande est lue sans jointure vers la table clients', async () => {
    const { service, reads } = makeService({ leads: [lead()] });

    await service.listLeads({});
    await service.getLead('msg_1');

    const leadSelects = reads
      .filter((read) => read.table !== TABLES.xtr_customer)
      .map((read) => read.select ?? '');
    expect(leadSelects.length).toBeGreaterThan(0);
    for (const select of leadSelects) {
      expect(select).toContain('msg_cst_id');
      expect(select).not.toContain('(');
    }
  });

  it('client rattaché : fiche lue une fois, téléphone sous la clé cst_phone', async () => {
    const { service, customerReads } = makeService({
      leads: [
        lead({ msg_id: 'msg_1', msg_cst_id: 'cst-1' }),
        lead({ msg_id: 'msg_2', msg_cst_id: 'cst-1' }),
        lead({ msg_id: 'msg_3', msg_cst_id: null }),
      ],
      customers: [CUSTOMER],
    });

    const { rows } = await service.listLeads({});

    expect(customerReads()).toHaveLength(1);
    expect(customerReads()[0].ids).toEqual(['cst-1']);
    expect(rows[0].customer).toEqual({
      cst_name: 'Exemple',
      cst_fname: 'Dominique',
      cst_mail: 'dominique@example.test',
      cst_phone: '02 00 00 00 00',
    });
    expect(rows[1].customer).toEqual(rows[0].customer);
    expect(rows[2].customer).toBeNull();
  });

  it('téléphone fixe absent : le mobile est rendu', async () => {
    const { service } = makeService({
      leads: [lead({ msg_cst_id: 'cst-1' })],
      customers: [{ ...CUSTOMER, cst_tel: null }],
    });

    const row = await service.getLead('msg_1');

    expect(row.customer?.cst_phone).toBe('06 00 00 00 00');
  });

  it('fiche introuvable : customer null, la demande reste lisible', async () => {
    const { service } = makeService({
      leads: [lead({ msg_cst_id: 'cst-absent' })],
      customers: [],
    });

    const row = await service.getLead('msg_1');

    expect(row.customer).toBeNull();
    expect(row.contact?.name).toBe('Camille Exemple');
  });

  it('lecture des fiches en erreur : erreur rendue, pas de liste vide', async () => {
    const { service } = makeService({
      leads: [lead({ msg_cst_id: 'cst-1' })],
      customersError: { message: 'indisponible' },
    });

    await expect(service.listLeads({})).rejects.toBeInstanceOf(
      BadRequestException,
    );
  });
});
