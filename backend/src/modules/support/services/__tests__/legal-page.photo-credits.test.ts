import { LegalPageService } from '../legal-page.service';

type Row = Record<string, unknown>;

const credit = (auteur: string, more: Row = {}) => ({
  auteur,
  source: `https://exemple.test/${auteur}`,
  licence: 'CC BY',
  lien_licence: 'https://exemple.test/licence',
  retouchee: true,
  ...more,
});
const row = (rip_pg_id: number, rip_gamme_name: string, credits: unknown) => ({
  rip_pg_id,
  rip_gamme_name,
  rip_slot_id: 'HERO',
  rip_credit: credits,
});

/** Lecture simulée : garde les filtres demandés et rend les lignes par tranche. */
function makeService(tables: Record<string, Row[] | Error>) {
  const filters: Record<string, unknown[][]> = {};
  const from = (table: string) => {
    const calls = (filters[table] = [] as unknown[][]);
    const query: Record<string, unknown> = {};
    for (const name of ['select', 'in', 'not', 'eq', 'order'])
      query[name] = (...args: unknown[]) => {
        calls.push([name, ...args]);
        return query;
      };
    query.range = async (start: number, end: number) => {
      const rows = tables[table];
      return rows instanceof Error
        ? { data: null, error: rows }
        : { data: rows.slice(start, end + 1), error: null };
    };
    return query;
  };
  const service = Object.create(LegalPageService.prototype) as LegalPageService;
  const warn = jest.fn();
  Object.assign(service, { supabase: { from }, logger: { warn } });
  return { service, filters, warn };
}

const R1 = '__seo_r1_image_prompts';
const R3 = '__seo_r3_image_prompts';

describe('LegalPageService — crédits photos', () => {
  it('réunit R1 et R3 par gamme, chaque auteur une fois, gammes par nom', async () => {
    const { service, filters } = makeService({
      [R1]: [row(7, 'Filtre à huile', [credit('Un')]), row(9, 'Z', [])],
      [R3]: [
        row(7, 'Filtre à huile', [credit('Un'), credit('Deux')]),
        row(8, 'Filtre à air', [credit('Trois')]),
      ],
    });
    const result = await service.getPhotoCredits();
    expect(
      result.map(({ pgId, gamme, credits }) => [
        pgId,
        gamme,
        credits.map(({ auteur }) => auteur),
      ]),
    ).toEqual([
      [8, 'Filtre à air', ['Trois']],
      [7, 'Filtre à huile', ['Un', 'Deux']],
    ]);
    // Mêmes conditions de mise en ligne que les pages.
    expect(filters[R1]).toContainEqual(['in', 'rip_status', ['approved']]);
    expect(filters[R1]).not.toContainEqual(['eq', 'rip_selected', true]);
    expect(filters[R3]).toContainEqual([
      'in',
      'rip_status',
      ['approved', 'exported'],
    ]);
    expect(filters[R3]).toContainEqual(['eq', 'rip_selected', true]);
    for (const table of [R1, R3])
      expect(filters[table]).toContainEqual([
        'not',
        'rip_image_url',
        'is',
        null,
      ]);
  });

  it('lit au-delà de 1 000 lignes', async () => {
    const { service } = makeService({
      [R1]: Array.from({ length: 1001 }, (_, i) =>
        row(i + 1, `G${i}`, [credit(`A${i}`)]),
      ),
      [R3]: [],
    });
    expect(await service.getPhotoCredits()).toHaveLength(1001);
  });

  it('écarte et signale un crédit incomplet, comme les pages', async () => {
    const { service, warn } = makeService({
      [R1]: [row(7, 'Filtre à huile', [{ auteur: 'Un' }])],
      [R3]: [],
    });
    expect(await service.getPhotoCredits()).toEqual([]);
    expect(warn).toHaveBeenCalled();
  });

  it('une lecture impossible est une erreur, pas une liste vide', async () => {
    const { service } = makeService({ [R1]: [], [R3]: new Error('panne') });
    await expect(service.getPhotoCredits()).rejects.toThrow('panne');
  });
});
