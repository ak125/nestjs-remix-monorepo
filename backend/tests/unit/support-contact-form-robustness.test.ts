/**
 * ContactController — dépôt du formulaire de contact (POST /api/support/contact).
 *
 *  - limite propre à la route, par visiteur, portée par les tiers déclarés dans
 *    `config/throttler-tiers.config.ts` : application Nest réelle (supertest),
 *    garde de limitation et règle d'exemption du dépôt, service simulé ;
 *  - le client rattaché à la demande vient de la session, jamais du corps ;
 *  - un nom refusé par le service donne une réponse 400 lisible.
 *
 * Les visiteurs sont désignés par des libellés, pas par des adresses.
 * Aucun appel réseau, aucune base.
 */
import { HttpStatus, INestApplication } from '@nestjs/common';
import { APP_FILTER, APP_GUARD } from '@nestjs/core';
import { Test } from '@nestjs/testing';
import { ThrottlerModule } from '@nestjs/throttler';
import request from 'supertest';

import { AuthenticatedGuard } from '@auth/authenticated.guard';
import { PermissionsGuard } from '@auth/guards/permissions.guard';
import { IsAdminGuard } from '@auth/is-admin.guard';
import { CloudflareThrottlerGuard } from '@common/guards/cloudflare-throttler.guard';
import { shouldSkipThrottling } from '../../src/config/throttler-skip.config';
import { THROTTLER_TIERS } from '../../src/config/throttler-tiers.config';
import { GlobalErrorFilter } from '../../src/modules/errors/filters/global-error.filter';
import type { ErrorService } from '../../src/modules/errors/services/error.service';
import { ContactService } from '../../src/modules/support/services/contact.service';
import { ContactController } from '../../src/modules/support/controllers/contact.controller';

const BODY = {
  name: 'Camille Exemple',
  email: 'camille@example.test',
  subject: 'Disponibilité d’une référence',
  message: 'Bonjour, pouvez-vous me rappeler au sujet de cette pièce ?',
  priority: 'normal',
  category: 'general',
};

/** Dépôts acceptés par minute et par visiteur. */
const PER_MINUTE = 3;
/** Dépôts acceptés par heure et par visiteur. */
const PER_HOUR = 10;

describe('ContactController — limite propre au dépôt du formulaire', () => {
  let app: INestApplication;
  const service = { submitContactForm: jest.fn() };

  beforeEach(async () => {
    service.submitContactForm.mockReset();
    service.submitContactForm.mockResolvedValue({ msg_id: 'msg_test' });
    const allow = { canActivate: () => true };
    const moduleRef = await Test.createTestingModule({
      imports: [
        ThrottlerModule.forRoot({
          throttlers: THROTTLER_TIERS,
          skipIf: shouldSkipThrottling,
        }),
      ],
      controllers: [ContactController],
      providers: [
        { provide: ContactService, useValue: service },
        { provide: APP_GUARD, useClass: CloudflareThrottlerGuard },
      ],
    })
      .overrideGuard(AuthenticatedGuard)
      .useValue(allow)
      .overrideGuard(IsAdminGuard)
      .useValue(allow)
      .overrideGuard(PermissionsGuard)
      .useValue(allow)
      .compile();
    app = moduleRef.createNestApplication();
    await app.init();
  });

  afterEach(async () => {
    await app.close();
  });

  const post = (visitor?: string) => {
    const call = request(app.getHttpServer()).post('/api/support/contact');
    return (visitor ? call.set('X-Real-IP', visitor) : call).send(BODY);
  };

  it('au-delà du quota par minute, le même visiteur reçoit 429', async () => {
    for (let i = 0; i < PER_MINUTE; i += 1) {
      await post('visiteur-a').expect(HttpStatus.CREATED);
    }

    await post('visiteur-a').expect(HttpStatus.TOO_MANY_REQUESTS);

    expect(service.submitContactForm).toHaveBeenCalledTimes(PER_MINUTE);
  });

  it('le quota d’un visiteur ne touche pas un autre visiteur', async () => {
    for (let i = 0; i < PER_MINUTE; i += 1) {
      await post('visiteur-a').expect(HttpStatus.CREATED);
    }
    await post('visiteur-a').expect(HttpStatus.TOO_MANY_REQUESTS);

    await post('visiteur-b').expect(HttpStatus.CREATED);
  });

  it('la limite s’applique à l’appel relayé avec l’en-tête du visiteur, pas à l’appel local sans en-tête', async () => {
    for (let i = 0; i < PER_MINUTE + 2; i += 1) {
      await post().expect(HttpStatus.CREATED);
    }
  });

  it('déclare un quota par minute et un quota par heure sur des tiers existants', () => {
    const handler = ContactController.prototype.submitContactForm;
    const names = THROTTLER_TIERS.map((tier) => tier.name);

    expect(names).toEqual(expect.arrayContaining(['medium', 'long']));
    expect(Reflect.getMetadata('THROTTLER:LIMITmedium', handler)).toBe(
      PER_MINUTE,
    );
    expect(Reflect.getMetadata('THROTTLER:TTLmedium', handler)).toBe(60_000);
    expect(Reflect.getMetadata('THROTTLER:LIMITlong', handler)).toBe(PER_HOUR);
    expect(Reflect.getMetadata('THROTTLER:TTLlong', handler)).toBe(3_600_000);
  });
});

describe('ContactController — nom refusé', () => {
  it('répond 400 avec le message de saisie, sans enregistrer ni écrire', async () => {
    const from = jest.fn();
    const sendMail = jest.fn();
    const service = Object.assign(Object.create(ContactService.prototype), {
      supabase: { from },
      mailService: { sendMail },
      logger: { error: jest.fn(), warn: jest.fn(), log: jest.fn() },
    });
    const allow = { canActivate: () => true };
    const moduleRef = await Test.createTestingModule({
      controllers: [ContactController],
      providers: [
        { provide: ContactService, useValue: service },
        {
          provide: APP_FILTER,
          useValue: new GlobalErrorFilter({
            logError: jest.fn().mockResolvedValue(undefined),
          } as unknown as ErrorService),
        },
      ],
    })
      .overrideGuard(AuthenticatedGuard)
      .useValue(allow)
      .overrideGuard(IsAdminGuard)
      .useValue(allow)
      .overrideGuard(PermissionsGuard)
      .useValue(allow)
      .compile();
    const app = moduleRef.createNestApplication();
    app.useLogger(false);
    await app.init();

    const response = await request(app.getHttpServer())
      .post('/api/support/contact')
      .send({ ...BODY, name: 'Camille https://example.test' });
    await app.close();

    expect(response.status).toBe(HttpStatus.BAD_REQUEST);
    expect(response.body.message).toBe(
      'Indiquez votre nom, sans adresse de site.',
    );
    expect(from).not.toHaveBeenCalled();
    expect(sendMail).not.toHaveBeenCalled();
  });
});

describe('ContactController — client rattaché à la demande', () => {
  const service = { submitContactForm: jest.fn() };
  const controller = new ContactController(
    service as unknown as ContactService,
  );

  beforeEach(() => {
    service.submitContactForm.mockReset();
    service.submitContactForm.mockResolvedValue({ msg_id: 'msg_test' });
  });

  it.each([
    ['sans session', {}, null],
    [
      'session client',
      { user: { id: 'cst-session', authSource: 'customer' } },
      'cst-session',
    ],
    [
      'session client, identifiant numérique',
      { user: { id: 4242, authSource: 'customer' } },
      '4242',
    ],
    [
      'session du personnel',
      { user: { id: 'adm-1', authSource: 'admin', isAdmin: true } },
      null,
    ],
    ['session d’origine inconnue', { user: { id: 'x-1' } }, null],
  ])('%s', async (_label, req, expected) => {
    const body = { ...BODY, customer_id: 'cst-corps' };

    await controller.submitContactForm(body as never, req as never);

    expect(service.submitContactForm).toHaveBeenCalledWith(body, expected);
  });
});
