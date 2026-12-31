import {
  mergeImageCredits,
  readWithImageCredit,
  withImageCredits,
} from './image-credit.util';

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

  it('distingue « personne à citer » de « non renseigné »', () => {
    expect(withImageCredits([row([])], 'pg_id=1', { warn })).toHaveLength(1);
    expect(warn).not.toHaveBeenCalled();
    expect(withImageCredits([row(null)], 'pg_id=1', { warn })).toHaveLength(1);
    expect(warn).toHaveBeenCalledWith(expect.stringContaining('non renseigné'));
  });

  it.each([
    ['auteur vide', [{ ...credit, auteur: ' ' }]],
    ['source sans https', [{ ...credit, source: 'exemple.test' }]],
    ['licence absente', [{ ...credit, licence: undefined }]],
    ['lien de licence absent', [{ ...credit, lien_licence: null }]],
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
    const place = (section: string) => ({ page: 'conseils' as const, section });
    const at = (section: string, more = {}) => ({
      ...credit,
      ...more,
      emplacements: [place(section)],
    });
    const source = 'https://exemple.test/autre';
    expect(
      mergeImageCredits([at('S1'), at('S2'), at('S3', { source })]),
    ).toEqual([
      { ...credit, emplacements: [place('S1'), place('S2')] },
      { ...credit, source, emplacements: [place('S3')] },
    ]);
  });

  it.each([
    [undefined, 'Titre'],
    ['Titre', undefined],
    [' ', 'Titre'],
  ])('garde le titre donné une seule fois (%j, %j)', (first, second) => {
    const [merged, ...others] = mergeImageCredits(
      [first, second].map((titre) => ({
        ...credit,
        titre,
        emplacements: [],
      })),
    );
    expect(merged.titre).toBe('Titre');
    expect(others).toEqual([]);
  });
});

describe('lecture des photos avec leur crédit', () => {
  const absente = {
    code: '42703',
    message: 'column x.rip_credit does not exist',
  };
  const lire = async (premiere: { code: string; message: string } | null) => {
    const colonnes: string[] = [];
    const error = jest.fn();
    const result = await readWithImageCredit(
      async (creditColumn) => {
        colonnes.push(creditColumn);
        return { error: creditColumn ? premiere : null };
      },
      'pg_id=1',
      { error },
    );
    return { result, colonnes, error };
  };

  it('colonne présente : une lecture, rien au journal', async () => {
    const { colonnes, error } = await lire(null);
    expect(colonnes).toEqual([', rip_credit']);
    expect(error).not.toHaveBeenCalled();
  });

  it('colonne absente : relue sans crédit, incident au journal', async () => {
    const { result, colonnes, error } = await lire(absente);
    expect(result.error).toBeNull();
    expect(colonnes).toEqual([', rip_credit', '']);
    expect(error).toHaveBeenCalledWith(expect.stringContaining('rip_credit'));
  });

  it.each([
    ['délai dépassé', { code: '57014', message: 'statement timeout' }],
    ['droits', { code: '42501', message: 'permission denied' }],
    ['autre colonne', { code: '42703', message: 'column x.rip_y' }],
  ])('%s : erreur rendue, pas de relecture', async (_cas, panne) => {
    const { result, colonnes, error } = await lire(panne);
    expect(result.error).toBe(panne);
    expect(colonnes).toHaveLength(1);
    expect(error).not.toHaveBeenCalled();
  });
});
