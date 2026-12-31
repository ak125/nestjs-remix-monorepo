/**
 * ContactService.submitContactForm — identifiant du ticket.
 *
 * ___xtr_msg compte des millions de lignes et PostgREST sert au plus 1000
 * lignes par lecture : un identifiant calculé en relisant la table retombait
 * sur une clé déjà prise (SQLSTATE 23505) et le dépôt était refusé.
 *
 * Le faux client reproduit les deux propriétés en cause : plafond de lecture
 * sans ordre garanti et unicité de msg_id. Aucune base n'est contactée.
 */
import { InternalServerErrorException } from '@nestjs/common';
import { ContactService, type ContactRequest } from './contact.service';

const MAX_ROWS = 1000;

type Row = Record<string, unknown> & { msg_id: string };
type DbError = { code: string; message: string; details?: string };
type DbResult = { data: Row | null; error: DbError | null };

function makeTable(ids: string[], options: { readError?: DbError } = {}) {
  const rows: Row[] = ids.map((msg_id) => ({ msg_id }));
  const insert = jest.fn((row: Row) => ({
    select: () => ({
      single: async (): Promise<DbResult> => {
        if (rows.some((existing) => existing.msg_id === row.msg_id)) {
          return {
            data: null,
            error: {
              code: '23505',
              message: 'duplicate key value violates unique constraint',
              details: `Key (msg_id)=(${row.msg_id}) already exists.`,
            },
          };
        }
        rows.push(row);
        return { data: row, error: null };
      },
    }),
  }));
  const select = jest.fn(async () =>
    options.readError
      ? { data: null, error: options.readError }
      : { data: rows.slice(0, MAX_ROWS), error: null },
  );
  const supabase = { from: jest.fn(() => ({ select, insert })) };
  return { rows, supabase, select, insert };
}

function makeService(supabase: unknown) {
  const service = Object.create(ContactService.prototype) as ContactService;
  const mailService = {
    sendMail: jest.fn().mockResolvedValue(undefined),
    sendContactRequestNotice: jest.fn().mockResolvedValue('test-transport'),
  };
  const logger = { error: jest.fn(), warn: jest.fn(), log: jest.fn() };
  Object.assign(service, {
    supabase,
    mailService,
    notificationService: {},
    logger,
  });
  return { service, mailService };
}

function contact(overrides: Partial<ContactRequest> = {}): ContactRequest {
  return {
    name: 'Prénom Nom',
    email: 'client@example.test',
    subject: 'Question sur une commande',
    message: 'Bonjour, je souhaite un renseignement.',
    priority: 'normal',
    category: 'general',
    ...overrides,
  };
}

const sequence = (n: number) =>
  Array.from({ length: n }, (_, i) => String(i + 1));

describe('ContactService.submitContactForm — identifiant du ticket', () => {
  it('crée le ticket quand la table dépasse le plafond de lecture', async () => {
    const table = makeTable(sequence(MAX_ROWS + 500));
    const { service, mailService } = makeService(table.supabase);

    const ticket = await service.submitContactForm(contact());

    expect(table.rows).toHaveLength(MAX_ROWS + 501);
    expect(table.rows.filter((r) => r.msg_id === ticket.msg_id)).toHaveLength(
      1,
    );
    expect(mailService.sendMail).toHaveBeenCalledTimes(1);
  });

  it('crée un ticket distinct pour chaque dépôt simultané', async () => {
    const table = makeTable(sequence(10));
    const { service } = makeService(table.supabase);

    const results = await Promise.allSettled(
      Array.from({ length: 24 }, () => service.submitContactForm(contact())),
    );

    expect(results.filter((r) => r.status === 'rejected')).toEqual([]);
    expect(table.rows).toHaveLength(34);
    expect(new Set(table.rows.map((r) => r.msg_id)).size).toBe(34);
  });

  it("ne dépend d'aucune lecture de la table", async () => {
    const table = makeTable(sequence(10), {
      readError: { code: '57014', message: 'statement timeout' },
    });
    const { service } = makeService(table.supabase);

    await expect(service.submitContactForm(contact())).resolves.toMatchObject({
      msg_id: expect.any(String),
    });
    expect(table.select).not.toHaveBeenCalled();
  });

  it('conserve les champs écrits et le ticket rendu', async () => {
    const table = makeTable([]);
    const { service, mailService } = makeService(table.supabase);

    const ticket = await service.submitContactForm(
      contact({
        order_number: 'CMD-TEST',
        source_page: ' https://example.test/page ',
        vehicle_info: { brand: 'Marque', model: 'Modèle', year: 2010 },
      }),
    );

    const row = table.insert.mock.calls[0][0];
    expect(row).toMatchObject({
      msg_cst_id: null,
      msg_ord_id: 'CMD-TEST',
      msg_subject: 'Question sur une commande',
      msg_open: '1',
      msg_close: '0',
      msg_crm_status: 'new',
      msg_crm_source_page: 'https://example.test/page',
      msg_crm_vehicle_info: 'Marque Modèle 2010',
    });
    expect(typeof row.msg_id).toBe('string');
    // Longueur documentée de msg_id : .spec/features/messages-support.md.
    expect(row.msg_id.length).toBeLessThanOrEqual(50);
    expect(ticket).toMatchObject({
      msg_id: row.msg_id,
      msg_open: '1',
      msg_close: '0',
      priority: 'normal',
      category: 'general',
    });
    expect(mailService.sendMail.mock.calls[0][0].subject).toContain(row.msg_id);
  });

  it.each([
    ['23505', 'duplicate key value violates unique constraint'],
    ['57014', 'canceling statement due to statement timeout'],
  ])(
    'insertion refusée (%s) → 500, une seule tentative, ni ticket ni mail',
    async (code, message) => {
      const table = makeTable([]);
      table.insert.mockImplementation(() => ({
        select: () => ({
          single: async (): Promise<DbResult> => ({
            data: null,
            error: { code, message },
          }),
        }),
      }));
      const { service, mailService } = makeService(table.supabase);

      const error = await service
        .submitContactForm(contact())
        .catch((e: unknown) => e);

      expect(error).toBeInstanceOf(InternalServerErrorException);
      expect((error as InternalServerErrorException).message).toBe(
        'Impossible de créer le ticket',
      );
      expect(table.insert).toHaveBeenCalledTimes(1);
      expect(table.rows).toHaveLength(0);
      expect(mailService.sendMail).not.toHaveBeenCalled();
    },
  );
});
