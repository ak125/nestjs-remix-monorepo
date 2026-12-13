import { Logger } from '@nestjs/common';
import { CalConnector } from './cal.connector';
import { InoshopConnector } from './inoshop.connector';

/**
 * Forme réelle des erreurs Playwright 1.61 : le « Call log » recopie l'URL et
 * les en-têtes de la requête. Aucun navigateur ni réseau : la lecture d'une
 * référence est remplacée par un échec.
 */
const SECRET = 'secret-synthetique';
const erreur = new Error(
  `apiRequestContext.get: Timeout 30000ms exceeded (privatepwd=${SECRET})\nCall log:\n  - → GET https://exemple.invalid/CallWS.aspx?privatepwd=${SECRET}\n  - cookie: ${SECRET}`,
);
const echoue = async () => {
  throw erreur;
};

describe('logs par référence des connecteurs', () => {
  let warn: jest.SpyInstance;
  beforeEach(() => {
    warn = jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => {});
  });
  afterEach(() => warn.mockRestore());

  it('CAL : cause visible, privatepwd masqué, observation illisible et non une rupture lue', async () => {
    const cal = new CalConnector({
      supplierId: '19',
      baseUrl: 'https://exemple.invalid',
      minRequestIntervalMs: 0,
    });
    Object.assign(cal, {
      assertLoggedIn: () => {},
      jitterDelay: async () => {},
      lookup: echoue,
      privatePwd: SECRET,
    });
    const [obs] = await cal.fetchAvailability(['REF1']);
    expect(obs).toMatchObject({ rawRef: 'REF1', parseError: true });
    const trace = JSON.stringify(warn.mock.calls);
    expect(trace).toContain('Timeout 30000ms exceeded');
    expect(trace).not.toContain(SECRET);
  });

  it('Inoshop : même règle, le « Call log » (URL, cookies) ne sort pas', async () => {
    const inoshop = new InoshopConnector({
      supplierId: '71',
      baseUrl: 'https://exemple.invalid',
    });
    const page = {
      setDefaultNavigationTimeout: () => {},
      close: async () => {},
    };
    const sansSecretAvantLeLog = new Error(
      `page.goto: net::ERR_FAILED\nCall log:\n  - cookie: ${SECRET}`,
    );
    Object.assign(inoshop, {
      loggedIn: true,
      context: { newPage: async () => page },
      jitterDelay: async () => {},
      searchOne: async () => {
        throw sansSecretAvantLeLog;
      },
    });
    const [obs] = await inoshop.fetchAvailability(['REF1']);
    expect(obs).toMatchObject({ rawRef: 'REF1', parseError: true });
    const trace = JSON.stringify(warn.mock.calls);
    expect(trace).toContain('net::ERR_FAILED');
    expect(trace).not.toContain(SECRET);
  });
});
