import { imageChange } from '@common/utils/image-credit.util';
import {
  normalizeR1Images,
  r1CatalogueImage,
  type RawR1ImageRow,
} from '../r1-image-normalizer';

function makeRow(
  overrides: Partial<RawR1ImageRow> & { rip_slot_id: string },
): RawR1ImageRow {
  return {
    rip_image_url:
      'https://xxx.supabase.co/storage/v1/object/public/uploads/articles/test.webp',
    rip_alt_text: 'alt text',
    rip_caption: null,
    rip_aspect_ratio: '4:3',
    rip_credit: [],
    rip_selected: false,
    rip_updated_at: '2026-03-23T10:00:00Z',
    ...overrides,
  };
}

describe('normalizeR1Images', () => {
  it('ne sert pas une photo au crédit incomplet et prend la suivante', () => {
    const warn = jest.fn();
    const result = normalizeR1Images(
      [
        makeRow({
          rip_slot_id: 'TYPES',
          rip_selected: true,
          rip_alt_text: 'incomplet',
          rip_credit: [{ auteur: 'Auteur' }],
        }),
        makeRow({
          rip_slot_id: 'TYPES',
          rip_alt_text: 'suivante',
          rip_credit: [],
        }),
      ],
      { pgId: 1, logger: { warn } },
    );
    expect(result.images.TYPES?.alt).toBe('suivante');
    expect(warn).toHaveBeenCalledWith(
      expect.stringContaining('photo non servie'),
    );
  });

  it("signale une photo à créditer sans transmettre le nom de l'auteur", () => {
    const { images } = normalizeR1Images(
      [
        makeRow({
          rip_slot_id: 'HERO',
          rip_credit: [
            {
              auteur: 'Auteur',
              source: 'https://exemple.test/photo',
              licence: 'CC BY',
              lien_licence: 'https://exemple.test/licence',
              retouchee: true,
            },
          ],
        }),
        makeRow({ rip_slot_id: 'TYPES' }),
      ],
      { pgId: 1 },
    );
    expect(images.HERO?.credited).toBe(true);
    expect(images.TYPES?.credited).toBe(false);
    expect(JSON.stringify(images)).not.toContain('Auteur');
  });

  it("image à mention d'IA : affichée en haut, jamais donnée au partage", () => {
    const { images, heroImagePath } = normalizeR1Images([
      makeRow({ rip_slot_id: 'HERO', rip_ai_mention: 'generee' }),
    ]);
    expect(images.HERO).toMatchObject({
      path: 'articles/test.webp',
      aiMention: 'generee',
    });
    expect(heroImagePath).toBeNull();
  });

  it("fichier à mention d'IA revenu par OG ou par le catalogue : jamais partagé", () => {
    const rows = [
      makeRow({ rip_slot_id: 'HERO', rip_ai_mention: 'generee' }),
      makeRow({ rip_slot_id: 'OG' }),
    ];
    const { images, heroImagePath } = normalizeR1Images(rows);
    expect(heroImagePath).toBeNull();
    expect(images.OG?.aiMention).toBe('generee');
    expect(
      r1CatalogueImage('/img/uploads/articles/test.webp', rows),
    ).toBeUndefined();
    expect(r1CatalogueImage('/img/uploads/articles/autre.webp', rows)).toBe(
      '/img/uploads/articles/autre.webp',
    );
  });

  it.each(['generee', 'modifiee'] as const)(
    'image %s reposée avec un paramètre : toujours hors du partage ; une vraie photo y revient',
    (rip_ai_mention) => {
      const vue = makeRow({ rip_slot_id: 'HERO', rip_ai_mention });
      const poser = (url: string) =>
        normalizeR1Images([
          { ...vue, ...imageChange({ ...vue, rip_credit: [] }, url, []) },
        ]);
      const proxy = `/imgproxy/rs:fit:800/plain/${vue.rip_image_url}@webp`;
      for (const url of [
        `${vue.rip_image_url}?v=2`,
        `${proxy}?v=2`,
        `${proxy}#x`,
      ]) {
        expect(poser(url)).toMatchObject({
          heroImagePath: null,
          images: { HERO: { aiMention: rip_ai_mention } },
        });
      }
      expect(
        poser(vue.rip_image_url.replace('test.webp', 'vraie.webp')),
      ).toMatchObject({
        heroImagePath: 'articles/vraie.webp',
        images: { HERO: { aiMention: null } },
      });
    },
  );

  it('1. selected+approved+url wins over non-selected on same slot', () => {
    const rows = [
      makeRow({
        rip_slot_id: 'TYPES',
        rip_selected: true,
        rip_alt_text: 'winner',
      }),
      makeRow({
        rip_slot_id: 'TYPES',
        rip_selected: false,
        rip_alt_text: 'loser',
      }),
    ];
    const result = normalizeR1Images(rows);
    expect(Object.keys(result.images)).toHaveLength(1);
    expect(result.images['TYPES']?.alt).toBe('winner');
  });

  it('2. fallback: approved without selected is still returned', () => {
    const rows = [makeRow({ rip_slot_id: 'PRICE', rip_selected: false })];
    const result = normalizeR1Images(rows);
    expect(Object.keys(result.images)).toHaveLength(1);
    expect(result.images['PRICE']?.slot).toBe('PRICE');
  });

  it('3. URL without /uploads/ path is ignored', () => {
    const rows = [
      makeRow({
        rip_slot_id: 'TYPES',
        rip_selected: true,
        rip_image_url: 'https://example.com/no-uploads-path.webp',
      }),
    ];
    const result = normalizeR1Images(rows);
    expect(Object.keys(result.images)).toHaveLength(0);
  });

  it('4. one image per slot — 3 HERO candidates → 1 returned', () => {
    const rows = [
      makeRow({
        rip_slot_id: 'HERO',
        rip_selected: true,
        rip_alt_text: 'best',
      }),
      makeRow({
        rip_slot_id: 'HERO',
        rip_selected: false,
        rip_alt_text: 'second',
      }),
      makeRow({
        rip_slot_id: 'HERO',
        rip_selected: false,
        rip_alt_text: 'third',
      }),
    ];
    const result = normalizeR1Images(rows);
    expect(result.images['HERO']).toBeDefined();
    expect(result.images['HERO']?.alt).toBe('best');
    // Only 1 HERO key possible in a map
    expect(Object.keys(result.images).filter((k) => k === 'HERO')).toHaveLength(
      1,
    );
  });

  it('5. HERO sets heroImagePath', () => {
    const rows = [makeRow({ rip_slot_id: 'HERO', rip_selected: true })];
    const result = normalizeR1Images(rows);
    expect(result.heroImagePath).toBe('articles/test.webp');
  });

  it('6. OG does NOT set heroImagePath', () => {
    const rows = [makeRow({ rip_slot_id: 'OG', rip_selected: true })];
    const result = normalizeR1Images(rows);
    expect(result.heroImagePath).toBeNull();
    expect(Object.keys(result.images)).toHaveLength(1);
    expect(result.images['OG']?.slot).toBe('OG');
  });

  it('7. empty array returns empty map', () => {
    const result = normalizeR1Images([]);
    expect(result.heroImagePath).toBeNull();
    expect(result.images).toEqual({});
  });

  it('8. most recent wins when same priority (both non-selected)', () => {
    const rows = [
      makeRow({
        rip_slot_id: 'LOCATION',
        rip_selected: false,
        rip_updated_at: '2026-03-20T10:00:00Z',
        rip_alt_text: 'older',
      }),
      makeRow({
        rip_slot_id: 'LOCATION',
        rip_selected: false,
        rip_updated_at: '2026-03-23T10:00:00Z',
        rip_alt_text: 'newer',
      }),
    ];
    const result = normalizeR1Images(rows);
    expect(Object.keys(result.images)).toHaveLength(1);
    expect(result.images['LOCATION']?.alt).toBe('newer');
  });

  it('9. r1Images is never an array (contrat P1)', () => {
    const rows = [makeRow({ rip_slot_id: 'HERO', rip_selected: true })];
    const result = normalizeR1Images(rows);
    expect(Array.isArray(result.images)).toBe(false);
    expect(typeof result.images).toBe('object');
  });

  it('10. unknown slot is skipped with warning', () => {
    const rows = [makeRow({ rip_slot_id: 'UNKNOWN_SLOT', rip_selected: true })];
    const warnings: string[] = [];
    const result = normalizeR1Images(rows, {
      pgId: 1,
      logger: { warn: (msg) => warnings.push(msg) },
    });
    expect(Object.keys(result.images)).toHaveLength(0);
    expect(warnings.length).toBeGreaterThan(0);
    expect(warnings[0]).toContain('[R1-IMG]');
    expect(warnings[0]).toContain('unknown slot');
  });

  it('11. HERO_PRODUCT resolves to HERO slot', () => {
    const rows = [makeRow({ rip_slot_id: 'HERO_PRODUCT', rip_selected: true })];
    const result = normalizeR1Images(rows);
    expect(result.images['HERO']).toBeDefined();
    expect(result.heroImagePath).toBe('articles/test.webp');
  });
});
