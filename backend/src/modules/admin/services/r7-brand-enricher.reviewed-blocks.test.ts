/**
 * Régénération d'une page constructeur (R7) : un bloc marqué `reviewed` est
 * gardé tel quel, les autres sont recomposés.
 */
import { R7BrandEnricherService } from './r7-brand-enricher.service';

type Stored = { id: string; renderedText: string } & Record<string, unknown>;

const FAQ_RELUE: Stored = {
  id: 'R7_S9_FAQ',
  type: 'faq',
  title: 'FAQ — Pièces PEUGEOT et compatibilité',
  renderedText: '**Où lire la puissance ?**\nAu champ P.2 de la carte grise.',
  faq: [{ q: 'Où lire la puissance ?', a: 'Au champ P.2 de la carte grise.' }],
  specificityWeight: 0.75,
  boilerplateRisk: 0.15,
  reviewed: true,
};

/** Object.create évite le constructeur de SupabaseBaseService (variables d'env). */
async function regenerate(
  stored: Stored[] | null,
  readError: { message: string } | null = null,
) {
  const upsert = jest.fn().mockReturnValue({
    select: () => ({
      single: async () => ({ data: { id: 'page' }, error: null }),
    }),
  });
  const insert = jest.fn().mockResolvedValue({ error: null });
  const query = {
    select: () => query,
    eq: () => query,
    order: () => query,
    limit: async () => ({ data: [] }),
    maybeSingle: async () => ({
      data: stored && { rendered_json: { blocks: stored } },
      error: readError,
    }),
    upsert,
    insert,
  };
  const svc = Object.create(R7BrandEnricherService.prototype);
  Object.assign(svc, {
    logger: { log: jest.fn(), warn: jest.fn(), error: jest.fn() },
    editorial: { findOne: async () => null },
    roleValidator: { validateR7Brand: () => [] },
    fetchBrandData: async () => ({
      brand: { marque_name: 'PEUGEOT', marque_alias: 'peugeot' },
    }),
  });
  Object.defineProperty(svc, 'client', { value: { from: () => query } });

  const result = await svc.enrichSingle(128);
  const row = upsert.mock.calls[0]?.[0];
  const blocks: Stored[] = row?.rendered_json.blocks ?? [];
  return { result, row, blocks, upsert, insert };
}

const byId = (blocks: Stored[], id: string) => blocks.find((b) => b.id === id);

describe('R7BrandEnricherService — blocs relus', () => {
  it('garde un bloc relu avec toutes ses clés, sans rendre le texte général', async () => {
    const { blocks, row, insert } = await regenerate([FAQ_RELUE]);

    expect(byId(blocks, 'R7_S9_FAQ')).toEqual(FAQ_RELUE);
    expect(row.content_main).toContain(FAQ_RELUE.renderedText);
    expect(row.content_main).not.toContain('Quel délai de livraison');
    expect(insert.mock.calls[0][0].rendered_json).toEqual(row.rendered_json);
  });

  it('recompose un bloc qui n’est pas marqué relu', async () => {
    const { blocks } = await regenerate([{ ...FAQ_RELUE, reviewed: false }]);

    expect(byId(blocks, 'R7_S9_FAQ')?.renderedText).toContain(
      'Quel délai de livraison',
    );
    expect(byId(blocks, 'R7_S9_FAQ')).not.toHaveProperty('faq');
  });

  it('garde à sa place un bloc relu que le générateur ne compose pas', async () => {
    const vehicules: Stored = {
      ...FAQ_RELUE,
      id: 'R7_S6_VEHICLES',
      type: 'popular_vehicles',
    };
    const without = await regenerate(null);
    expect(byId(without.blocks, 'R7_S6_VEHICLES')).toBeUndefined();

    const ids = (await regenerate([vehicules])).blocks.map((b) => b.id);
    expect(ids.indexOf('R7_S6_VEHICLES')).toBe(
      ids.indexOf('R7_S7_COMPATIBILITY') - 1,
    );
  });

  it('n’écrit rien si la lecture des blocs relus échoue', async () => {
    const { result, upsert, insert } = await regenerate(null, {
      message: 'timeout',
    });

    expect(result.status).toBe('failed');
    expect(upsert).not.toHaveBeenCalled();
    expect(insert).not.toHaveBeenCalled();
  });
});
