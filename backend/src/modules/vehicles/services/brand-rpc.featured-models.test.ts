// Modèles retenus de la page constructeur : quatre modèles affichables, ou aucun.
import { BrandRpcService } from './brand-rpc.service';

const IDS = [128014, 128018, 128035, 128040];
const CATALOGUE = [
  { modele_id: 128040, modele_name: '308 I', modele_pic: '308-phase1.webp' },
  { modele_id: 128014, modele_name: '206', modele_pic: '206-phase-1.webp' },
  { modele_id: 128018, modele_name: '207', modele_pic: '207.webp' },
  { modele_id: 128035, modele_name: '307', modele_pic: '307.webp' },
];

function setup(
  models: unknown,
  catalogue: { data: unknown; error: unknown } = {
    data: CATALOGUE,
    error: null,
  },
) {
  const block = { id: 'R7_S6_VEHICLES', ...(models ? { models } : {}) };
  const page = {
    marque_id: 128,
    marque_alias: 'peugeot',
    h1: 'H1',
    rendered_json: { blocks: [block] },
  };
  const pages = {
    select: () => pages,
    eq: () => pages,
    maybeSingle: async () => ({ data: page, error: null }),
  };
  const filters: unknown[][] = [];
  const modeles = {
    select: () => modeles,
    in: (...args: unknown[]) => (filters.push(args), modeles),
    eq: (...args: unknown[]) => (filters.push(args), modeles),
    then: (resolve: (value: unknown) => void) => resolve(catalogue),
  };
  const from = jest.fn((table: string) =>
    table === '__seo_r7_pages' ? pages : modeles,
  );
  const warn = jest.fn();
  const service = Object.create(BrandRpcService.prototype);
  Object.defineProperty(service, 'client', { value: { from } });
  Object.defineProperty(service, 'logger', { value: { warn } });
  return { service: service as BrandRpcService, from, filters, warn };
}

describe('BrandRpcService.getR7Content, modèles retenus', () => {
  it('rend les quatre modèles dans l’ordre de la liste, avec leur image', async () => {
    const { service, filters, warn } = setup(IDS);
    const content = await service.getR7Content('r7_brand_128');
    expect(content?.featured_models.map((m) => m.modele_name)).toEqual([
      '206',
      '207',
      '307',
      '308 I',
    ]);
    expect(content?.featured_models[0].image_url).toBe(
      '/img/uploads/constructeurs-automobiles/marques-modeles/peugeot/206-phase-1.webp',
    );
    expect(filters).toContainEqual(['modele_marque_id', 128]);
    expect(filters).toContainEqual(['modele_display', 1]);
    expect(warn).not.toHaveBeenCalled();
    expect(content).not.toHaveProperty('marque_id');
  });

  it('ne lit pas le catalogue quand la page n’a pas de liste', async () => {
    const { service, from, warn } = setup(undefined);
    expect((await service.getR7Content('k'))?.featured_models).toEqual([]);
    expect(from).toHaveBeenCalledTimes(1);
    expect(warn).not.toHaveBeenCalled();
  });

  it.each([
    ['un modèle absent ou non affiché', IDS, CATALOGUE.slice(1), null],
    [
      'un modèle sans image',
      IDS,
      [{ ...CATALOGUE[0], modele_pic: 'no.webp' }, ...CATALOGUE.slice(1)],
      null,
    ],
    ['une liste de trois', IDS.slice(1), CATALOGUE, null],
    ['un doublon', [128014, 128014, 128035, 128040], CATALOGUE, null],
    ['une lecture en échec', IDS, null, { message: 'panne' }],
  ])(
    'écarte toute la liste et le journalise : %s',
    async (_, ids, data, error) => {
      const { service, warn } = setup(ids, { data, error });
      const content = await service.getR7Content('k');
      expect(content?.featured_models).toEqual([]);
      expect(content?.h1).toBe('H1');
      expect(warn).toHaveBeenCalledTimes(1);
    },
  );
});
