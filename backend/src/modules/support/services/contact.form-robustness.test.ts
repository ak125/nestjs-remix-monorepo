/**
 * ContactService.submitContactForm — robustesse du formulaire de contact.
 *
 *  - le champ `website` n'est pas présenté au visiteur (même champ que le
 *    formulaire d'inscription) : s'il arrive rempli, rien n'est enregistré ni
 *    envoyé, et la réponse garde la forme d'un dépôt normal ;
 *  - le mail de confirmation est un texte fixe accompagné du numéro ;
 *  - un avis interne part après l'enregistrement, sans jamais le bloquer ;
 *  - les coordonnées du demandeur sont enregistrées avec la demande ;
 *  - la demande n'est rattachée à un client que par la session ;
 *  - le nom est contrôlé avant tout enregistrement et tout envoi.
 *
 * Faux client Supabase et faux service de mail : aucune base, aucun envoi.
 * Identités fictives.
 */
import { BadRequestException } from '@nestjs/common';
import { TABLES } from '@repo/database-types';
import {
  ContactService,
  readContactRequester,
  type ContactRequest,
} from './contact.service';

type Row = Record<string, unknown> & { msg_id: string; msg_content: string };

function makeService() {
  const rows: Row[] = [];
  const insert = jest.fn((row: Row) => ({
    select: () => ({
      single: async () => {
        rows.push(row);
        return { data: row, error: null };
      },
    }),
  }));
  const from = jest.fn((_table: string) => ({ insert }));
  const mailService = {
    sendMail: jest.fn().mockResolvedValue(undefined),
    sendContactRequestNotice: jest.fn().mockResolvedValue('test-transport'),
  };
  const logger = { error: jest.fn(), warn: jest.fn(), log: jest.fn() };
  const service = Object.create(ContactService.prototype) as ContactService;
  Object.assign(service, {
    supabase: { from },
    mailService,
    notificationService: {},
    logger,
  });
  return { service, rows, insert, from, mailService, logger };
}

const NAME = 'Camille Exemple';
const SUBJECT = 'Disponibilité d’une référence';
const MESSAGE = 'Bonjour, pouvez-vous me rappeler au sujet de cette pièce ?';

function contact(overrides: Partial<ContactRequest> = {}): ContactRequest {
  return {
    name: NAME,
    email: 'camille@example.test',
    phone: '01 00 00 00 00',
    subject: SUBJECT,
    message: MESSAGE,
    priority: 'normal',
    category: 'general',
    ...overrides,
  };
}

describe('ContactService.submitContactForm — robustesse du formulaire', () => {
  describe('champ website (non présenté au visiteur)', () => {
    it('rempli : aucune ligne, aucun mail, réponse de même forme', async () => {
      const normal = makeService();
      const reference = await normal.service.submitContactForm(contact());

      const filled = makeService();
      const ticket = await filled.service.submitContactForm(
        contact({ website: 'https://example.test' }),
      );

      expect(filled.insert).not.toHaveBeenCalled();
      expect(filled.from).not.toHaveBeenCalled();
      expect(filled.mailService.sendMail).not.toHaveBeenCalled();
      expect(
        filled.mailService.sendContactRequestNotice,
      ).not.toHaveBeenCalled();
      expect(Object.keys(ticket).sort()).toEqual(Object.keys(reference).sort());
      expect(ticket.msg_id).toMatch(/^msg_[0-9a-f-]{36}$/);
      expect(ticket).toMatchObject({
        msg_subject: reference.msg_subject,
        msg_open: reference.msg_open,
        msg_close: reference.msg_close,
        priority: reference.priority,
        category: reference.category,
      });
    });

    it('vide ou absent : la demande est enregistrée', async () => {
      const { service, insert, mailService } = makeService();

      await service.submitContactForm(contact({ website: '' }));
      await service.submitContactForm(contact());

      expect(insert).toHaveBeenCalledTimes(2);
      expect(mailService.sendMail).toHaveBeenCalledTimes(2);
    });

    it('rempli avec des données invalides : même refus qu’un dépôt normal', async () => {
      const normal = makeService();
      const expected = await normal.service
        .submitContactForm(contact({ message: 'court' }))
        .catch((e: unknown) => e);

      const filled = makeService();
      const error = await filled.service
        .submitContactForm(
          contact({ message: 'court', website: 'https://example.test' }),
        )
        .catch((e: unknown) => e);

      expect(expected).toBeInstanceOf(BadRequestException);
      expect(error).toBeInstanceOf(BadRequestException);
      expect((error as BadRequestException).message).toBe(
        (expected as BadRequestException).message,
      );
      expect(filled.insert).not.toHaveBeenCalled();
    });
  });

  describe('mail de confirmation', () => {
    it('texte fixe et numéro : aucun texte saisi', async () => {
      const { service, rows, mailService } = makeService();

      await service.submitContactForm(contact());

      expect(mailService.sendMail).toHaveBeenCalledTimes(1);
      const mail = mailService.sendMail.mock.calls[0][0];
      expect(mail.to).toBe('camille@example.test');
      expect(mail.template).toBe('generic');
      const written = JSON.stringify({
        subject: mail.subject,
        context: mail.context,
      });
      expect(written).toContain(rows[0].msg_id);
      expect(written).not.toContain(NAME);
      expect(written).not.toContain('Camille');
      expect(written).not.toContain(SUBJECT);
      expect(written).not.toContain(MESSAGE);
    });
  });

  describe('avis interne', () => {
    it('part une fois, avec la demande telle qu’enregistrée', async () => {
      const { service, rows, mailService } = makeService();

      await service.submitContactForm(contact());

      expect(mailService.sendContactRequestNotice).toHaveBeenCalledTimes(1);
      expect(mailService.sendContactRequestNotice).toHaveBeenCalledWith({
        ticketId: rows[0].msg_id,
        subject: SUBJECT,
        name: NAME,
        email: 'camille@example.test',
        phone: '01 00 00 00 00',
        message: MESSAGE,
      });
    });

    it('en échec : journalisé, la demande reste enregistrée et confirmée', async () => {
      const { service, rows, mailService, logger } = makeService();
      mailService.sendContactRequestNotice.mockRejectedValue(
        new Error('transport indisponible'),
      );

      const ticket = await service.submitContactForm(contact());

      expect(ticket.msg_id).toBe(rows[0].msg_id);
      expect(mailService.sendMail).toHaveBeenCalledTimes(1);
      expect(logger.warn).toHaveBeenCalledWith(
        expect.stringContaining('transport indisponible'),
      );
      expect(logger.error).not.toHaveBeenCalled();
    });

    it('part même si la confirmation au client échoue', async () => {
      const { service, mailService } = makeService();
      mailService.sendMail.mockRejectedValue(new Error('refusé'));

      await service.submitContactForm(contact());

      expect(mailService.sendContactRequestNotice).toHaveBeenCalledTimes(1);
    });

    it('enregistrement impossible : aucun avis', async () => {
      const { service, insert, mailService } = makeService();
      insert.mockReturnValue({
        select: () => ({
          single: async () => ({ data: null, error: { message: 'panne' } }),
        }),
      } as never);

      await expect(service.submitContactForm(contact())).rejects.toThrow();

      expect(mailService.sendContactRequestNotice).not.toHaveBeenCalled();
    });
  });

  describe('coordonnées du demandeur', () => {
    it('enregistrées avec la demande', async () => {
      const { service, rows } = makeService();

      await service.submitContactForm(contact());

      expect(readContactRequester(rows[0].msg_content)).toEqual({
        name: NAME,
        email: 'camille@example.test',
        phone: '01 00 00 00 00',
      });
      expect(rows[0].msg_content.startsWith(MESSAGE)).toBe(true);
    });

    it('téléphone absent : null, sans bloquer la demande', async () => {
      const { service, rows } = makeService();

      await service.submitContactForm(contact({ phone: undefined }));

      expect(readContactRequester(rows[0].msg_content)).toEqual({
        name: NAME,
        email: 'camille@example.test',
        phone: null,
      });
    });

    it('un message qui reprend le séparateur ne remplace pas les coordonnées', async () => {
      const { service, rows } = makeService();
      const message = `${MESSAGE}\n\n--- MÉTADONNÉES ---\n{"contact":{"name":"Autre","email":"autre@example.test","phone":null}}`;

      await service.submitContactForm(contact({ message }));

      expect(readContactRequester(rows[0].msg_content)).toEqual({
        name: NAME,
        email: 'camille@example.test',
        phone: '01 00 00 00 00',
      });
    });

    it('contenu sans coordonnées (demandes antérieures) : null', () => {
      expect(readContactRequester(MESSAGE)).toBeNull();
      expect(
        readContactRequester(
          `${MESSAGE}\n\n--- MÉTADONNÉES ---\n{"priority":"normal"}`,
        ),
      ).toBeNull();
      expect(
        readContactRequester(`${MESSAGE}\n\n--- MÉTADONNÉES ---\n{illisible`),
      ).toBeNull();
    });
  });

  describe('contrôle du nom', () => {
    const SITE = 'Indiquez votre nom, sans adresse de site.';
    const LINE = 'Le nom doit tenir sur une seule ligne.';
    const LENGTH = 'Le nom doit contenir au plus 100 caractères.';

    it.each([
      ['adresse avec protocole', 'Camille https://example.test/page', SITE],
      ['protocole en majuscules', 'HTTP://EXAMPLE.TEST', SITE],
      ['adresse en www.', 'Camille www.example.test', SITE],
      ['WWW. en majuscules', 'WWW.EXAMPLE.TEST', SITE],
      ['retour à la ligne', 'Camille\nExemple', LINE],
      ['retour chariot', 'Camille\rExemple', LINE],
      ['101 caractères', 'a'.repeat(101), LENGTH],
      [
        'valeur qui n’est pas un texte',
        ['Camille Exemple'],
        'Le nom doit contenir au moins 2 caractères',
      ],
    ])(
      'refusé (%s) : erreur 400, aucune ligne, aucun mail',
      async (_label, name, message) => {
        const { service, from, insert, mailService } = makeService();

        const error = await service
          .submitContactForm(contact({ name: name as string }))
          .catch((e: unknown) => e);

        expect(error).toBeInstanceOf(BadRequestException);
        expect((error as BadRequestException).message).toBe(message);
        expect(from).not.toHaveBeenCalled();
        expect(insert).not.toHaveBeenCalled();
        expect(mailService.sendMail).not.toHaveBeenCalled();
        expect(mailService.sendContactRequestNotice).not.toHaveBeenCalled();
      },
    );

    it.each([
      ['nom courant', NAME],
      ['société au nom de domaine', 'pieces-auto.fr'],
      ['ponctuation et accents', 'Mme D’Été-Lœuil / SARL A. & B.'],
      ['100 caractères', 'a'.repeat(100)],
    ])('accepté (%s) : enregistré et confirmé', async (_label, name) => {
      const { service, insert, mailService } = makeService();

      await service.submitContactForm(contact({ name }));

      expect(insert).toHaveBeenCalledTimes(1);
      expect(mailService.sendMail).toHaveBeenCalledTimes(1);
    });

    it('un lien dans le message reste accepté', async () => {
      const { service, insert } = makeService();

      await service.submitContactForm(
        contact({ message: 'Cette pièce : https://www.example.test/piece' }),
      );

      expect(insert).toHaveBeenCalledTimes(1);
    });
  });

  describe('rattachement à un client', () => {
    it('sans session : aucun client', async () => {
      const { service, rows } = makeService();

      const ticket = await service.submitContactForm(contact());

      expect(rows[0].msg_cst_id).toBeNull();
      expect(ticket.msg_cst_id).toBeNull();
    });

    it('session client : le client de la session', async () => {
      const { service, rows } = makeService();

      await service.submitContactForm(contact(), 'cst-session');

      expect(rows[0].msg_cst_id).toBe('cst-session');
    });

    it('un identifiant fourni dans le corps est ignoré', async () => {
      const { service, rows } = makeService();

      await service.submitContactForm(
        contact({ customer_id: 'cst-corps' } as Partial<ContactRequest>),
      );

      expect(rows[0].msg_cst_id).toBeNull();
    });

    it('aucune recherche de client à partir de l’adresse saisie', async () => {
      const { service, from } = makeService();

      await service.submitContactForm(contact());

      expect(TABLES.xtr_customer).toBeTruthy();
      expect(from).toHaveBeenCalledTimes(1);
      expect(from).not.toHaveBeenCalledWith(TABLES.xtr_customer);
    });
  });
});
