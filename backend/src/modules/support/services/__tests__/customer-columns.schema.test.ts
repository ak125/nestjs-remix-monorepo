/**
 * Support — colonnes demandées à la table clients.
 *
 * Le client Supabase n'est pas typé : une colonne absente n'est vue ni par le
 * typecheck ni par un test à faux client. Ce test relève les colonnes que les
 * services du support demandent réellement à `___xtr_customer` (lecture directe
 * ou jointure) et les compare au schéma généré
 * (`packages/database-types/src/supabase-generated.types.ts`).
 *
 * Aucune base : faux client qui enregistre les colonnes demandées.
 */
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { TABLES } from '@repo/database-types';
import { ContactService } from '../contact.service';
import { LeadsService } from '../leads.service';

function generatedCustomerColumns(): Set<string> {
  const source = readFileSync(
    join(
      __dirname,
      '../../../../../../packages/database-types/src/supabase-generated.types.ts',
    ),
    'utf8',
  );
  const table = source.indexOf('      ___xtr_customer: {');
  const rowStart = source.indexOf('Row: {', table);
  const rowEnd = source.indexOf('}', rowStart);
  const row = source.slice(rowStart, rowEnd);
  return new Set([...row.matchAll(/^\s+(\w+)\??:/gm)].map((m) => m[1]));
}

const split = (columns: string) =>
  columns
    .split(',')
    .map((column) => column.trim())
    .filter(Boolean);

/** Faux client : enregistre les colonnes clients demandées, par table. */
function recordingClient(rows: Array<Record<string, unknown>>) {
  const requested: string[] = [];
  const from = (table: string) => {
    const result = { data: rows, count: rows.length, error: null };
    const one = { data: rows[0] ?? null, error: null };
    const chain: Record<string, unknown> = {};
    for (const op of ['eq', 'not', 'order', 'lte', 'update', 'in', 'or']) {
      chain[op] = () => chain;
    }
    chain.select = (columns: string) => {
      if (table === TABLES.xtr_customer) {
        requested.push(...split(columns));
      }
      for (const embed of columns.matchAll(/\w+:msg_cst_id\s*\(([^)]*)\)/g)) {
        requested.push(...split(embed[1]));
      }
      return chain;
    };
    chain.range = () => chain;
    chain.maybeSingle = async () => one;
    chain.single = async () => one;
    chain.then = (resolve: (value: unknown) => unknown) => resolve(result);
    return chain;
  };
  return { supabase: { from }, requested };
}

const ROW = {
  msg_id: 'msg_1',
  msg_cst_id: 'cst-1',
  msg_crm_status: 'new',
  msg_content: 'Bonjour.',
  msg_open: '1',
  msg_close: '0',
  cst_id: 'cst-1',
};

function leadsService(supabase: unknown): LeadsService {
  const service = Object.create(LeadsService.prototype) as LeadsService;
  Object.defineProperty(service, 'supabase', { value: supabase });
  Object.defineProperty(service, 'logger', {
    value: { log: jest.fn(), error: jest.fn(), warn: jest.fn() },
  });
  return service;
}

function contactService(supabase: unknown): ContactService {
  const service = Object.create(ContactService.prototype) as ContactService;
  Object.assign(service, {
    supabase,
    mailService: { sendMail: jest.fn().mockResolvedValue(undefined) },
    notificationService: {
      sendNotification: jest.fn().mockResolvedValue(undefined),
      sendContactConfirmation: jest.fn().mockResolvedValue(undefined),
    },
    logger: { error: jest.fn(), warn: jest.fn(), log: jest.fn() },
  });
  return service;
}

describe('support — colonnes demandées à la table clients', () => {
  const schema = generatedCustomerColumns();

  it('le schéma généré de la table clients est lu', () => {
    expect(schema.size).toBeGreaterThan(10);
    expect(schema.has('cst_id')).toBe(true);
    expect(schema.has('cst_mail')).toBe(true);
  });

  const cases: Array<[string, (supabase: unknown) => Promise<unknown>]> = [
    ['LeadsService.listLeads', (s) => leadsService(s).listLeads({})],
    ['LeadsService.getLead', (s) => leadsService(s).getLead('msg_1')],
    [
      'ContactService.getContacts',
      (s) => contactService(s).getContacts({ status: 'all' }),
    ],
    [
      'ContactService.updateContactStatus',
      (s) => contactService(s).updateContactStatus('msg_1', 'open'),
    ],
    [
      'ContactService.escalateTicket',
      (s) => contactService(s).escalateTicket('msg_1', 'staff-1', 'motif'),
    ],
  ];

  it.each(cases)('%s : toutes les colonnes existent', async (_label, run) => {
    const { supabase, requested } = recordingClient([ROW]);

    await run(supabase);

    expect(requested.length).toBeGreaterThan(0);
    expect(requested.filter((column) => !schema.has(column))).toEqual([]);
  });

  it('ContactService : le téléphone de la fiche reste rendu sous cst_phone', async () => {
    const { supabase } = recordingClient([
      {
        ...ROW,
        ___xtr_customer: {
          cst_name: 'Exemple',
          cst_fname: 'Dominique',
          cst_mail: 'dominique@example.test',
          cst_tel: null,
          cst_gsm: '06 00 00 00 00',
        },
      },
    ]);

    const ticket = await contactService(supabase).updateContactStatus(
      'msg_1',
      'open',
    );

    expect(ticket.customer?.cst_phone).toBe('06 00 00 00 00');
  });

  it('ContactService.createContact, sans appelant, n’existe plus', () => {
    expect('createContact' in ContactService.prototype).toBe(false);
  });
});
