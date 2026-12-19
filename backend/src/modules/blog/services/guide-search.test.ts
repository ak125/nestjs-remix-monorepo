import { GuideService } from './guide.service';

jest.mock('@repo/database-types', () => ({
  ...jest.requireActual('@repo/database-types'),
  TABLES: {
    ...jest.requireActual('@repo/database-types').TABLES,
    blog_guide: '__blog_guide',
  },
}));

function fixture(failure = '') {
  const rows: Record<string, unknown[]> = {
    __blog_guide: [
      {
        bg_alias: 'alternateur',
        bg_title: 'Alternateur',
        bg_keywords: 'poulie, charge',
      },
    ],
    __seo_gamme_purchase_guide: [{ sgpg_pg_id: 12 }, { sgpg_pg_id: 13 }],
    pieces_gamme: [
      { pg_id: 12, pg_alias: 'alternateur', pg_name: 'Alternateur' },
      { pg_id: 13, pg_alias: 'filtre', pg_name: 'Filtre' },
    ],
    __seo_family_gamme_car_switch: [],
  };
  const selects: string[] = [];
  const from = jest.fn((table: string) => {
    if (!(table in rows)) throw new Error('lecture imprévue ' + table);
    return {
      data: rows[table],
      error: failure === table ? new Error('offline') : null,
      select(cols: string) {
        selects.push(cols);
        return this;
      },
      ilike: jest.fn().mockReturnThis(),
      eq: jest.fn().mockReturnThis(),
      order: jest.fn().mockReturnThis(),
      not: jest.fn().mockReturnThis(),
      in: jest.fn().mockReturnThis(),
    };
  });
  const service = new GuideService(
    { getClient: () => ({ from }) } as never,
    {} as never,
  );
  return { service, from, selects };
}
it('conserve les guides manuels en priorité et ne charge ni corps ni sections', async () => {
  const { service, from, selects } = fixture();
  const rows = await service.getBuyingGuideIndex();
  expect(rows.map((r) => r.slug)).toEqual(['alternateur', 'filtre']);
  expect(rows[0].tags).toContain('charge');
  expect(rows[1].title).toBe('Comment choisir son filtre ?');
  expect(from).toHaveBeenCalledTimes(4);
  expect(selects.join(' ')).not.toMatch(
    /\*|content|preview|sgpg_how_to_choose/,
  );
  expect(from.mock.results[1].value.eq).toHaveBeenCalledWith(
    'sgpg_is_draft',
    false,
  );
  expect(from.mock.results[2].value.eq).toHaveBeenCalledWith('pg_display', '1');
});
it.each(['__blog_guide', '__seo_gamme_purchase_guide', 'pieces_gamme'])(
  'ne cache pas un résultat partiel en cas de panne de %s',
  async (table) => {
    await expect(fixture(table).service.getBuyingGuideIndex()).rejects.toThrow(
      'indisponible',
    );
  },
);
