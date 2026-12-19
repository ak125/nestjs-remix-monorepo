import {
  buildSlug,
  extractAliasFromSlug,
  extractIdFromSlug,
} from './url-builder.utils';

describe('extractIdFromSlug', () => {
  it.each([
    ['plaquette-de-frein-402', 402],
    ['2-0-16v-28495', 28495],
    ['alias-12-34', 34],
    ['-7', 7],
    ['alias-007', 7],
  ])('%s : identifiant final', (slug, id) => {
    expect(extractIdFromSlug(slug)).toBe(id);
  });

  it('distingue l’identifiant 0 de l’absence d’identifiant', () => {
    expect(extractIdFromSlug('alias-0')).toBe(0);
    expect(extractIdFromSlug('alias')).toBeNull();
  });

  it.each(['', '402', 'alias-', 'alias-12a', 'alias-402.html', 'alias-402\n'])(
    '%j : aucun identifiant',
    (slug) => {
      expect(extractIdFromSlug(slug)).toBeNull();
    },
  );

  it('relit l’alias et l’identifiant posés par buildSlug', () => {
    const slug = buildSlug('Plaquette de frein', 402);
    expect(slug).toBe('plaquette-de-frein-402');
    expect(extractIdFromSlug(slug)).toBe(402);
    expect(extractAliasFromSlug(slug)).toBe('plaquette-de-frein');
  });
});
