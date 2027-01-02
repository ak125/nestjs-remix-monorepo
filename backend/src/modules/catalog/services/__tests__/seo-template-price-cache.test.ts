import { SeoTemplateService, type SeoContext } from '../seo-template.service';

/**
 * La description affiche le prix « dès » et reste 24 h en cache. Un prix qui
 * change doit donc ouvrir une nouvelle entrée, sans attendre l'expiration.
 */
function buildService() {
  const store = new Map<string, unknown>();
  const cache = {
    get: jest.fn(async (key: string) => store.get(key) ?? null),
    set: jest.fn(async (key: string, value: unknown) => {
      store.set(key, value);
    }),
  };
  return {
    service: new SeoTemplateService(cache as never, {} as never, {} as never),
    cache,
  };
}

const context = (min_price?: number): SeoContext => ({
  type_id: 15547,
  pg_id: 402,
  mf_id: 0,
  marque_name: 'VOLKSWAGEN',
  marque_alias: 'volkswagen',
  modele_name: 'BORA I',
  modele_alias: 'bora-i',
  type_name: '2.3 V5',
  type_alias: '2-3-v5',
  gamme_name: 'Plaquette de frein',
  gamme_alias: 'plaquette-de-frein',
  count: 63,
  min_price,
});

const templates = {
  h1: '',
  title: '',
  description: '#LinkGammeCar_402#, #CompSwitch_3_402#',
  content: '',
  preview: '',
};

describe('SeoTemplateService — le prix fait partie de la clé de cache', () => {
  it('ne ressert pas l’ancien prix après un changement', async () => {
    const { service } = buildService();
    const describe = async (price?: number) =>
      (await service.processTemplates(templates, context(price))).description;

    expect(await describe(5.82)).toContain('5,82');
    const after = await describe(18.71);
    expect(after).toContain('18,71');
    expect(after).not.toContain('5,82');
    expect(await describe()).not.toMatch(/dès|€/);
  });

  it('ressert l’entrée en cache quand le prix est le même', async () => {
    const { service, cache } = buildService();
    await service.processTemplates(templates, context(18.71));
    await service.processTemplates(templates, context(18.71));
    expect(cache.set).toHaveBeenCalledTimes(1);
  });
});
