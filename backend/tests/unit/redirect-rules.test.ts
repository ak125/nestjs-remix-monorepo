/**
 * Règles de redirection : lecture, enregistrement et adresse d'arrivée.
 *
 * Vrai `RedirectService` et vraie route `api/redirects`. Base en mémoire,
 * adresses fictives.
 */
import { ConfigService } from '@nestjs/config';
import { createClient } from '@supabase/supabase-js';

import { RedirectsApiController } from '../../src/api/errors-api.controller';
import { RedirectService } from '../../src/modules/errors/services/redirect.service';
import { memoryDatabase, Row } from '../helpers/memory-table';

jest.mock('@supabase/supabase-js', () => ({
  ...jest.requireActual('@supabase/supabase-js'),
  createClient: jest.fn(),
}));

const TABLE = '___xtr_msg';
const SITE = 'https://site.example.test';

const ruleRow = (metadata: Row, row: Row = {}): Row => ({
  msg_id: 'R1',
  msg_cst_id: null,
  msg_subject: 'REDIRECT_RULE',
  msg_date: '2026-12-01T00:00:00.000Z',
  msg_open: '1',
  msg_close: '0',
  msg_content: JSON.stringify({
    source_path: '/ancienne',
    destination_path: '/nouvelle',
    status_code: 301,
    is_active: true,
    is_regex: false,
    ...metadata,
  }),
  ...row,
});

function build(rows: Row[] = [], baseUrl = SITE) {
  const db = memoryDatabase({ [TABLE]: rows });
  (createClient as jest.Mock).mockReturnValue(db.client);
  const env: Record<string, string> = {
    SUPABASE_URL: 'https://base.example.test',
    SUPABASE_SERVICE_ROLE_KEY: 'cle-fictive',
    BASE_URL: baseUrl,
  };
  const service = new RedirectService({
    get: (key: string) => env[key],
  } as unknown as ConfigService);
  const logger = {
    log: jest.fn(),
    debug: jest.fn(),
    warn: jest.fn(),
    error: jest.fn(),
  };
  Object.defineProperty(service, 'logger', { value: logger });
  const metadata = (id = 'R1') =>
    JSON.parse(
      String(db.tables[TABLE].find((row) => row.msg_id === id)?.msg_content),
    );
  return { service, logger, metadata, rows: db.tables[TABLE] };
}

/** Le compteur de passages s'écrit sans être attendu. */
const settle = () => new Promise((resolve) => setImmediate(resolve));

const REFUSED = [
  'https://autre.example.test/',
  'http://autre.example.test/',
  'http://site.example.test/page',
  '//autre.example.test/',
  '///autre.example.test/',
  '/\\autre.example.test/',
  '\\\\autre.example.test/',
  '/\t/autre.example.test/',
  '\t//autre.example.test/',
  '/page\r\nX-Essai: 1',
  '/page\x00',
  ' /page',
  'page',
  'autre.example.test/page',
  'javascript:alert(1)',
  'data:text/html,essai',
  'https:/autre.example.test/',
  'https:autre.example.test',
  'https://site.example.test@autre.example.test/',
  'https://essai@site.example.test/',
  'https://site.example.test.autre.example.test/',
  'https://site.example.test:8443/',
  'https://autre.example.test\\@site.example.test/',
  '$1',
];
const ACCEPTED = [
  '/',
  '/nouvelle',
  '/pieces/filtre-1.html?a=1&b=2#haut',
  SITE,
  `${SITE}/nouvelle`,
  '/retour?vers=https://autre.example.test/',
];

describe('règles de redirection', () => {
  describe('lecture : règles enregistrées par le site seulement', () => {
    const other = { msg_cst_id: '42' };

    it.each([
      ['exacte', {}],
      ['expression', { is_regex: true, source_path: '^/ancienne$' }],
      ['motif', { is_active: false, source_path: '/ancien*' }],
    ])('règle %s', async (_name, metadata) => {
      const own = build([ruleRow(metadata)]);
      expect(await own.service.findRedirect('/ancienne')).toMatchObject({
        new_path: '/nouvelle',
        redirect_type: 301,
      });
      await settle();
      expect(own.metadata().hit_count).toBe(1);

      const ignored = build([ruleRow(metadata, other)]);
      expect(await ignored.service.findRedirect('/ancienne')).toBeNull();
      await settle();
      expect(ignored.metadata().hit_count).toBeUndefined();
    });

    it('liste, statistiques, mise à jour et suppression', async () => {
      const { service, rows } = build([ruleRow({}, other)]);
      const before = JSON.stringify(rows);
      expect(await service.getAllRedirectRules()).toEqual([]);
      expect((await service.getRedirectStats()).total_rules).toBe(0);
      expect(
        await service.updateRedirectRule('R1', {
          redirectMetadata: { description: 'essai' } as never,
        }),
      ).toBe(false);
      await service.deleteRedirectRule('R1');
      expect(JSON.stringify(rows)).toBe(before);
    });
  });

  it("règle de l'équipe : mise à jour et suppression", async () => {
    const { service, metadata, rows } = build([ruleRow({})]);
    expect(
      await service.updateRedirectRule('R1', {
        redirectMetadata: { description: 'essai' } as never,
      }),
    ).toBe(true);
    expect(metadata()).toMatchObject({
      description: 'essai',
      destination_path: '/nouvelle',
    });
    expect(await service.deleteRedirectRule('R1')).toBe(true);
    expect(rows[0]).toMatchObject({ msg_open: '0', msg_close: '1' });
  });

  describe("adresse d'arrivée", () => {
    it.each(REFUSED)('refusée : %j', async (destination) => {
      const created = build();
      await expect(
        created.service.createRedirectRule({
          source_path: '/ancienne',
          destination_path: destination,
        }),
      ).rejects.toMatchObject({ status: 400 });
      expect(created.rows).toEqual([]);

      const updated = build([ruleRow({})]);
      await expect(
        updated.service.updateRedirectRule('R1', {
          redirectMetadata: { destination_path: destination } as never,
        }),
      ).rejects.toMatchObject({ status: 400 });
      expect(updated.metadata().destination_path).toBe('/nouvelle');

      for (const metadata of [
        {},
        { is_regex: true, source_path: '^/ancienne$' },
        { is_active: false, source_path: '/ancien*' },
      ]) {
        const used = build([
          ruleRow({ ...metadata, destination_path: destination }),
        ]);
        expect(await used.service.findRedirect('/ancienne')).toBeNull();
        const warnings = JSON.stringify(used.logger.warn.mock.calls);
        expect(warnings).toContain('R1');
        expect(warnings).not.toContain('ancien');
        expect(warnings).not.toContain('autre.example.test');
        await settle();
        expect(used.metadata().hit_count).toBeUndefined();
      }
    });

    it.each(ACCEPTED)('acceptée : %j', async (destination) => {
      const { service } = build();
      await service.createRedirectRule({
        source_path: '/ancienne',
        destination_path: destination,
      });
      expect(await service.findRedirect('/ancienne')).toMatchObject({
        new_path: destination,
      });
      expect(
        await service.updateRedirectRule('essai-1', {
          redirectMetadata: { destination_path: destination } as never,
        }),
      ).toBe(true);
    });

    it('vide : refusée hors 410', async () => {
      const { service, rows } = build();
      await expect(
        service.createRedirectRule({ source_path: '/ancienne' }),
      ).rejects.toMatchObject({ status: 400 });
      expect(rows).toEqual([]);
    });

    it('contrôlée après remplacement', async () => {
      const rows = () => [
        ruleRow({
          is_regex: true,
          source_path: '^/ancien/(.*)$',
          destination_path: '/$1',
        }),
      ];
      expect(
        await build(rows()).service.findRedirect('/ancien/page'),
      ).toMatchObject({ new_path: '/page' });
      const { service, logger } = build(rows());
      expect(
        await service.findRedirect('/ancien//autre.example.test'),
      ).toBeNull();
      expect(logger.warn).toHaveBeenCalled();
    });

    it('sans adresse configurée : hôte du site par défaut', async () => {
      const { service } = build([], '');
      await expect(
        service.createRedirectRule({
          source_path: '/ancienne',
          destination_path: `${SITE}/`,
        }),
      ).rejects.toMatchObject({ status: 400 });
      expect(
        await service.createRedirectRule({
          source_path: '/ancienne',
          destination_path: 'https://www.automecanik.com/',
        }),
      ).not.toBeNull();
    });
  });

  it("page supprimée (410) : enregistrée et lue sans adresse d'arrivée", async () => {
    const { service, logger } = build();
    expect(await service.markAsGone('/ancienne')).toMatchObject({
      status_code: 410,
      destination_path: '',
    });
    expect(await service.findRedirect('/ancienne')).toMatchObject({
      new_path: '',
      redirect_type: 410,
    });
    expect(logger.warn).not.toHaveBeenCalled();
  });

  it("pages supprimées (410) par motif : lues sans adresse d'arrivée", async () => {
    const { service, logger } = build();
    await service.markAsGone('/ancien/*');
    expect(await service.findRedirect('/ancien/page')).toMatchObject({
      new_path: '',
      redirect_type: 410,
    });
    expect(logger.warn).not.toHaveBeenCalled();
  });

  it("route de l'équipe : le refus est rendu, pas un succès", async () => {
    const { service, rows } = build();
    const controller = new RedirectsApiController(service, {} as never);
    const add = (destination: string) =>
      controller.addRedirect({
        source: '/ancienne',
        destination,
        permanent: true,
      });
    await expect(add('//autre.example.test/')).rejects.toMatchObject({
      status: 400,
    });
    expect(rows).toEqual([]);
    expect(await add('/nouvelle')).toEqual({ success: true });
    expect(await controller.checkRedirect('/ancienne')).toEqual({
      destination: '/nouvelle',
      permanent: true,
      found: true,
    });
  });
});
