/**
 * Cache de la réponse construite d'une page gamme et lecture R1 de la projection
 * WIKI (mandat KR).
 *
 * La réponse d'une gamme du canary peut porter un autre corps que la réponse
 * servie réglage éteint : les deux ne partagent pas de clé. Réglage éteint (ou
 * aucune paire `R1_ROUTER@…` au canary), la clé reste celle d'avant.
 *
 * Contrôleur réel, service de décision réel (réglages doublés), cache en mémoire.
 */
import { GammeRestRpcV2Controller } from '../../src/modules/gamme-rest/gamme-rest-rpc-v2.controller';
import { GammeRpcService } from '../../src/modules/gamme-rest/services/gamme-rpc.service';
import { R1ProjectionDecisionService } from '../../src/modules/gamme-rest/services/r1-projection-decision.service';

const PG_ID = '7';
const BODY_OFF = { hero: { content: 'corps servi' }, performance: {} };
const BODY_ON = { hero: { content: 'corps du canary' }, performance: {} };

function build(flags: { master: boolean; canary: string[] }) {
  const store = new Map<string, unknown>();
  const cache = {
    get: jest.fn(async (key: string) => store.get(key) ?? null),
    set: jest.fn(async (key: string, value: unknown) => {
      store.set(key, value);
    }),
  };
  const reader = { readActiveProjection: jest.fn() };
  const r1 = new R1ProjectionDecisionService(
    reader as never,
    {
      seoProjectionReadV1: flags.master,
      seoProjectionReadCanary: flags.canary,
    } as never,
  );
  const responseBuilder = {
    buildRpcV2Response: jest.fn(async () =>
      flags.master ? BODY_ON : BODY_OFF,
    ),
  };
  const controller = new GammeRestRpcV2Controller(
    responseBuilder as never,
    {
      getResponseCacheKey: GammeRpcService.prototype.getResponseCacheKey,
    } as never,
    cache as never,
    { cacheKeySegment: () => 'r6c0' } as never,
    { cacheKeySegment: (base: string) => base } as never,
    r1,
  );
  return { controller, cache, store, responseBuilder, reader };
}

describe('GammeRestRpcV2Controller — clé de cache et lecture R1 de la projection', () => {
  it('réglage éteint : la clé de réponse est celle d avant', async () => {
    const { controller, cache, reader } = build({
      master: false,
      canary: ['R1_ROUTER@gamme:filtre-a-huile'],
    });

    await controller.getPageDataRpcV2(PG_ID);

    expect(cache.get).toHaveBeenCalledWith('gamme:resp:v2:r6c0:7');
    expect(cache.set.mock.calls[0][0]).toBe('gamme:resp:v2:r6c0:7');
    expect(reader.readActiveProjection).not.toHaveBeenCalled();
  });

  it('réglage allumé sans paire R1 au canary : la clé de réponse est celle d avant', async () => {
    const { controller, cache } = build({
      master: true,
      canary: ['R3_CONSEILS@gamme:filtre-a-huile'],
    });

    await controller.getPageDataRpcV2(PG_ID);

    expect(cache.get).toHaveBeenCalledWith('gamme:resp:v2:r6c0:7');
    expect(cache.set.mock.calls[0][0]).toBe('gamme:resp:v2:r6c0:7');
  });

  it('lecture R1 ouverte : clé distincte, la réponse cachée réglage éteint n est pas servie', async () => {
    const { controller, cache, store, responseBuilder } = build({
      master: true,
      canary: ['R1_ROUTER@gamme:filtre-a-huile'],
    });
    store.set('gamme:resp:v2:r6c0:7', BODY_OFF);

    const result = await controller.getPageDataRpcV2(PG_ID);

    expect(cache.get).toHaveBeenCalledWith('gamme:resp:v2:r6c0.r1p1:7');
    expect(responseBuilder.buildRpcV2Response).toHaveBeenCalledTimes(1);
    expect(result).toBe(BODY_ON);
    expect(cache.set.mock.calls[0][0]).toBe('gamme:resp:v2:r6c0.r1p1:7');
    // La réponse du réglage éteint reste en place pour le retour arrière.
    expect(store.get('gamme:resp:v2:r6c0:7')).toBe(BODY_OFF);
  });
});
