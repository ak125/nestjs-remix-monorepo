/**
 * MailService.sendMail — gabarits nommés.
 *
 *  - le gabarit `generic` (titre + texte) est rendu dans la mise en page
 *    commune, comme les autres ;
 *  - les valeurs de contexte insérées dans le HTML sont échappées ;
 *  - le lien de réinitialisation du mot de passe reste tel quel ;
 *  - l'avis interne d'une demande de contact part vers la boîte expéditrice.
 *
 * Transport non configuré et `doSend` espionné : rien n'est envoyé.
 */
import { Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { MailService } from '../../src/services/mail.service';

const APP_URL = 'https://www.example.test';

function makeService() {
  const config = {
    get: (key: string) => (key === 'APP_URL' ? APP_URL : undefined),
  } as unknown as ConfigService;
  const service = new MailService(config);
  const doSend = jest
    .spyOn(
      service as unknown as {
        doSend: (to: string, subject: string, html: string) => Promise<void>;
      },
      'doSend',
    )
    .mockResolvedValue(undefined);
  return { service, doSend };
}

async function render(
  template: string,
  context: Record<string, unknown>,
): Promise<string> {
  const { service, doSend } = makeService();
  await service.sendMail({
    to: 'destinataire@example.test',
    subject: 'Objet',
    template,
    context,
  });
  expect(doSend).toHaveBeenCalledTimes(1);
  return doSend.mock.calls[0][2];
}

describe('MailService.sendMail — gabarits nommés', () => {
  let warn: jest.SpyInstance;

  beforeEach(() => {
    warn = jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => {});
  });

  afterEach(() => {
    jest.restoreAllMocks();
  });

  describe('gabarit generic', () => {
    it('rend le titre et le texte dans la mise en page commune', async () => {
      const html = await render('generic', {
        title: 'Demande reçue',
        body: 'Bonjour, votre demande #msg_test a bien été reçue.',
      });

      expect(html).toContain('<!DOCTYPE html>');
      expect(html).toContain('Demande reçue');
      expect(html).toContain(
        '<p>Bonjour, votre demande #msg_test a bien été reçue.</p>',
      );
      expect(html).not.toContain('{"title"');
      expect(warn).not.toHaveBeenCalledWith(
        expect.stringContaining('Unknown email template'),
      );
    });

    it('échappe le titre et le texte', async () => {
      const html = await render('generic', {
        title: '<b>Titre</b> & "suite"',
        body: 'Voir <a href="https://example.test">ce lien</a>',
      });

      expect(html).toContain(
        '&lt;b&gt;Titre&lt;/b&gt; &amp; &quot;suite&quot;',
      );
      expect(html).toContain(
        'Voir &lt;a href=&quot;https://example.test&quot;&gt;ce lien&lt;/a&gt;',
      );
      expect(html).not.toContain('<b>Titre</b>');
      expect(html).not.toContain('<a href="https://example.test">');
    });
  });

  describe('gabarits mot de passe', () => {
    it.each([
      ['password-changed'],
      ['password-reset'],
      ['password-reset-confirmation'],
    ])('%s : le prénom est échappé', async (template) => {
      const html = await render(template, {
        firstName: '<i>Camille</i>',
        timestamp: '22/12/2026 10:00',
        resetToken: 'abc123DEF',
        expiresAt: '22/12/2026 11:00',
      });

      expect(html).toContain('Bonjour &lt;i&gt;Camille&lt;/i&gt;,');
      expect(html).not.toContain('<i>Camille</i>');
    });

    it('password-reset : le lien de réinitialisation est inchangé', async () => {
      const html = await render('password-reset', {
        firstName: 'Camille',
        resetToken: 'abc123DEF',
        expiresAt: '22/12/2026 11:00',
      });

      expect(html).toContain(
        `href="${APP_URL}/reset-password?token=abc123DEF"`,
      );
      expect(html).toContain('Bonjour Camille,');
    });

    it('prénom absent : « Client », comme avant', async () => {
      const html = await render('password-changed', {
        timestamp: '22/12/2026 10:00',
      });

      expect(html).toContain('Bonjour Client,');
    });
  });

  it('gabarit inconnu : le contexte affiché est échappé', async () => {
    const html = await render('inconnu', { note: '<i>texte</i>' });

    expect(html).not.toContain('<i>texte</i>');
    expect(warn).toHaveBeenCalledWith(
      expect.stringContaining('Unknown email template'),
    );
  });

  describe('avis interne : nouvelle demande de contact', () => {
    const request = {
      ticketId: 'msg_test',
      subject: 'Objet <u>saisi</u>',
      name: '<i>Camille</i> Exemple',
      email: 'camille@example.test',
      phone: '01 00 00 00 00',
      message: 'Bonjour,\n<a href="https://example.test">lien</a>',
    };

    it('part vers la boîte expéditrice, objet sans texte saisi', async () => {
      const { service, doSend } = makeService();
      await service.sendContactRequestNotice(request);

      expect(doSend).toHaveBeenCalledTimes(1);
      const [to, subject] = doSend.mock.calls[0];
      expect(to).toBe((service as unknown as { fromEmail: string }).fromEmail);
      expect(subject).toBe(
        'Nouvelle demande de contact msg_test - Automecanik',
      );
    });

    it('reprend la demande, tout échappé', async () => {
      const { service, doSend } = makeService();
      await service.sendContactRequestNotice(request);
      const html = doSend.mock.calls[0][2];

      for (const text of [
        'msg_test',
        'Objet &lt;u&gt;saisi&lt;/u&gt;',
        '&lt;i&gt;Camille&lt;/i&gt; Exemple',
        'camille@example.test',
        '01 00 00 00 00',
        'Bonjour,\n&lt;a href=&quot;https://example.test&quot;&gt;lien&lt;/a&gt;',
      ])
        expect(html).toContain(text);
      for (const raw of ['<u>', '<i>', '<a href="https://example.test">'])
        expect(html).not.toContain(raw);
    });

    it('sans téléphone : pas de ligne vide', async () => {
      const { service, doSend } = makeService();
      await service.sendContactRequestNotice({ ...request, phone: undefined });

      expect(doSend.mock.calls[0][2]).not.toContain('Téléphone');
    });
  });
});
