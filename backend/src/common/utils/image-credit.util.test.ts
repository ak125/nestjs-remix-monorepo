import { mergeImageCredits, withImageCredits } from './image-credit.util';

const credit = {
  auteur: 'Auteur',
  source: 'https://exemple.test/photo',
  licence: 'CC BY',
  lien_licence: 'https://exemple.test/licence',
  retouchee: true,
};
const row = (rip_credit?: unknown) => ({ rip_slot_id: 'HERO', rip_credit });

describe('crédit des photos', () => {
  const warn = jest.fn();
  beforeEach(() => warn.mockClear());

  it('sert la photo avec ses auteurs', () => {
    const [served] = withImageCredits([row([credit])], 'pg_id=1', { warn });
    expect(served.credits).toEqual([credit]);
    expect(warn).not.toHaveBeenCalled();
  });

  it('garde le titre de la source', () => {
    const titled = { ...credit, titre: 'Titre de la vidéo' };
    expect(withImageCredits([row([titled])], 'pg_id=1')[0].credits).toEqual([
      titled,
    ]);
  });

  it('distingue « personne à citer » de « non renseigné »', () => {
    expect(withImageCredits([row([])], 'pg_id=1', { warn })).toHaveLength(1);
    expect(warn).not.toHaveBeenCalled();
    for (const absent of [null, undefined]) {
      warn.mockClear();
      expect(withImageCredits([row(absent)], 'pg_id=1', { warn })).toEqual([]);
      expect(warn).toHaveBeenCalledWith(
        '[IMG-CREDIT] pg_id=1 slot=HERO: crédit non renseigné, photo non servie',
      );
    }
  });

  it.each([
    ['auteur vide', [{ ...credit, auteur: ' ' }]],
    ['source sans https', [{ ...credit, source: 'exemple.test' }]],
    ['licence absente', [{ ...credit, licence: undefined }]],
    ['lien de licence absent', [{ ...credit, lien_licence: null }]],
    ['titre vide', [{ ...credit, titre: ' ' }]],
    ['retouche non dite', [{ ...credit, retouchee: undefined }]],
    ['un auteur sur deux incomplet', [credit, {}]],
    ['forme inattendue', 'Auteur'],
  ])('ne sert pas la photo : %s', (_cas, value) => {
    expect(withImageCredits([row(value)], 'pg_id=1', { warn })).toEqual([]);
    expect(warn).toHaveBeenCalledWith(
      expect.stringContaining('photo non servie'),
    );
  });

  it('cite une source une seule fois', () => {
    const other = { ...credit, source: 'https://exemple.test/autre' };
    expect(mergeImageCredits([[credit], undefined, [credit, other]])).toEqual([
      credit,
      other,
    ]);
  });
});
