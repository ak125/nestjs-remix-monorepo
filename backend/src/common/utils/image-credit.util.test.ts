import {
  aiMentionByFile,
  imageChange,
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
        return { error: colonnes.length === 1 ? premiere : null };
      },
      'pg_id=1',
      { error },
    );
    return { result, colonnes, error };
  };

  it('colonne présente : une lecture, rien au journal', async () => {
    const { colonnes, error } = await lire(null);
    expect(colonnes).toEqual([', rip_credit, rip_ai_mention']);
    expect(error).not.toHaveBeenCalled();
  });

  it('colonne absente : relue sans crédit, incident au journal', async () => {
    const { result, colonnes, error } = await lire(absente);
    expect(result.error).toBeNull();
    expect(colonnes).toEqual([
      ', rip_credit, rip_ai_mention',
      ', rip_ai_mention',
    ]);
    expect(error).toHaveBeenCalledWith(expect.stringContaining('rip_credit'));
  });

  it("colonne de l'origine absente : relue avec le crédit, incident au journal", async () => {
    const { result, colonnes, error } = await lire({
      code: '42703',
      message: 'column x.rip_ai_mention does not exist',
    });
    expect(result.error).toBeNull();
    expect(colonnes).toEqual([', rip_credit, rip_ai_mention', ', rip_credit']);
    expect(error).toHaveBeenCalledWith(
      expect.stringContaining('rip_ai_mention'),
    );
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

describe('image créée par IA', () => {
  const auteur = [
    {
      auteur: 'Auteur',
      source: 'https://exemple.test/photo',
      licence: 'CC BY 4.0',
      lien_licence: 'https://creativecommons.org/licenses/by/4.0/',
      retouchee: false,
    },
  ];

  it.each([
    ['generee', 'generee' as const, 'generee'],
    ['modifiee', 'modifiee' as const, 'modifiee'],
    ['vide', null, null],
    ['absente', undefined, null],
  ])('mention %s', (_cas, rip_ai_mention, aiMention) => {
    const [image] = withImageCredits(
      [{ ...row([]), rip_ai_mention }],
      'pg_id=1',
    );
    expect(image).toMatchObject({ aiMention, credits: [] });
  });

  it("faite d'après une photo sous licence : mention et auteur ensemble", () => {
    const [image] = withImageCredits(
      [{ ...row(auteur), rip_ai_mention: 'modifiee' as const }],
      'pg_id=1',
    );
    expect(image).toMatchObject({ aiMention: 'modifiee', credits: auteur });
  });

  const FICHIER = 'articles/gammes-produits/r1/ia 1.webp';
  const enBase = `https://a.test/storage/v1/object/public/uploads/${FICHIER}`;
  it.each([
    ['stockage', encodeURI(enBase)],
    ['proxy', `/img/uploads/${FICHIER}?v=2`],
    ['imgproxy', `/imgproxy/rs:fit:1200/plain/${encodeURI(enBase)}@webp`],
    [
      'imgproxy, source encodée',
      `/imgproxy/plain/${encodeURIComponent(enBase)}@webp`,
    ],
    ['chemin seul', FICHIER],
    ['barre doublée', enBase.replace('/uploads/', '/uploads//')],
  ])('même fichier par une autre adresse (%s) : même mention', (_cas, url) => {
    const mentionOf = aiMentionByFile([
      { rip_image_url: enBase, rip_ai_mention: 'generee' },
    ]);
    expect(mentionOf(url)).toBe('generee');
    expect(mentionOf(url.replace('ia', 'ib'))).toBeNull();
  });

  it('fichier repris à un autre emplacement sans mention : il la garde', () => {
    const images = withImageCredits(
      [
        {
          rip_slot_id: 'HERO',
          rip_image_url: enBase,
          rip_ai_mention: 'generee' as const,
        },
        { rip_slot_id: 'OG', rip_image_url: encodeURI(enBase) },
        { rip_slot_id: 'TYPES', rip_image_url: '/img/uploads/vraie.webp' },
      ],
      'pg_id=1',
    );
    expect(images.map((image) => image.aiMention)).toEqual([
      'generee',
      'generee',
      null,
    ]);
  });

  const MEME = [
    ['paramètre seul', `${encodeURI(enBase)}?v=2`],
    ['ancre', `${encodeURI(enBase)}#x`],
    ['espace non encodé', enBase],
    ['proxy', `/img/uploads/${FICHIER}`],
    [
      'proxy, adresse entière',
      `https://www.automecanik.com/img/uploads/${FICHIER}`,
    ],
    ['imgproxy', `/imgproxy/rs:fit:800/plain/${encodeURI(enBase)}@webp`],
  ];
  const AUTRE = [
    ['autre nom', enBase.replace('ia', 'vraie')],
    ['autre dossier', enBase.replace('/r1/', '/r3/')],
    ['autre stockage', enBase.replace('a.test', 'b.test')],
    ['autre site, même nom', 'https://b.test/ia%201.webp'],
    ['autre site, dossier uploads', `https://b.test/uploads/${FICHIER}`],
  ];
  describe.each(['generee', 'modifiee'] as const)(
    'photo posée à la place d’une image %s',
    (rip_ai_mention) => {
      const vue = {
        rip_slot_id: 'HERO',
        rip_image_url: encodeURI(enBase),
        rip_credit: [] as unknown,
        rip_ai_mention,
      };
      // Une clé absente du changement n'est pas écrite : la base garde sa valeur.
      const apres = (url: string) =>
        withImageCredits([{ ...vue, ...imageChange(vue, url, []) }], 'pg_id=1');

      it('même adresse : ni adresse ni mention réécrites', () => {
        expect(imageChange(vue, vue.rip_image_url)).toEqual({});
        expect(imageChange(vue, vue.rip_image_url, [])).toEqual({
          rip_credit: [],
        });
      });

      it.each(MEME)('même photo (%s) : la mention reste', (_cas, url) => {
        expect(imageChange(vue, url, [])).toEqual({
          rip_image_url: url,
          rip_credit: [],
        });
        expect(apres(url)[0].aiMention).toBe(rip_ai_mention);
        expect(() => imageChange(vue, url)).toThrow('Rien n’a été changé');
      });

      it.each(AUTRE)('autre photo (%s) : sans mention', (_cas, url) => {
        expect(imageChange(vue, url, auteur)).toEqual({
          rip_image_url: url,
          rip_credit: auteur,
          rip_ai_mention: null,
        });
        expect(apres(url)[0].aiMention).toBeNull();
      });
    },
  );

  // Toutes les routes, chacune seule, avec un paramètre, une ancre, ou les deux.
  const CHEMIN = encodeURI(FICHIER);
  const BASE = `https://a.test/storage/v1/object/public/uploads/${CHEMIN}`;
  const PROXY = '/imgproxy/rs:fit:800/q:80/plain/';
  const ROUTES = [
    BASE,
    BASE.replace('/object/', '/render/image/'),
    `/img/uploads/${CHEMIN}`,
    `https://www.automecanik.com/img/uploads/${CHEMIN}`,
    `${PROXY}${BASE}`,
    ...['webp', 'avif', 'jpg'].map((format) => `${PROXY}${BASE}@${format}`),
    `https://www.automecanik.com${PROXY}${BASE}@webp`,
    `${PROXY}${encodeURIComponent(BASE)}@webp`,
    `${PROXY}${encodeURIComponent(`${BASE}?v=1`)}@webp`,
  ];
  const FORMES = ROUTES.flatMap((route) =>
    ['', '?v=2', '#x', '?v=2#x'].map((fin) => route + fin),
  );
  const LIGNE = { rip_slot_id: 'HERO', rip_credit: [] as unknown };

  it.each(FORMES)('même photo, dans les deux sens : %s', (forme) => {
    for (const rip_ai_mention of ['generee', 'modifiee'] as const) {
      for (const [avant, apres] of [
        [BASE, forme],
        [forme, BASE],
      ]) {
        const vue = { ...LIGNE, rip_image_url: avant, rip_ai_mention };
        expect(imageChange(vue, apres, [])).not.toHaveProperty(
          'rip_ai_mention',
        );
        expect(aiMentionByFile([vue])(apres)).toBe(rip_ai_mention);
      }
    }
    const vraie = forme.replace('ia%', 'vraie%');
    const vue = { rip_image_url: BASE, rip_credit: [] };
    expect(imageChange(vue, vraie, [])).toHaveProperty('rip_ai_mention', null);
  });

  it('photo d’un autre site par imgproxy : son paramètre la désigne toujours', () => {
    const de = (id: number, fin: string) =>
      `${PROXY}${encodeURIComponent(`https://b.test/i?id=${id}`)}@webp${fin}`;
    const vue = { rip_image_url: de(1, ''), rip_credit: [] };
    expect(imageChange(vue, de(1, '?v=2'), [])).not.toHaveProperty(
      'rip_ai_mention',
    );
    expect(imageChange(vue, de(2, '?v=2'), [])).toHaveProperty(
      'rip_ai_mention',
      null,
    );
  });

  it.each([
    ['route répétée', '/imgproxy/' + '/imgproxy/a'.repeat(20_000)],
    ['source répétée', '/imgproxy/plain/' + '/plain/a'.repeat(20_000)],
    ['format répété', '/imgproxy/plain/' + '@png#'.repeat(40_000) + '\n'],
  ])('adresse très longue, %s : lue sans ralentir', (_nom, longue) => {
    const debut = performance.now();
    aiMentionByFile([{ rip_image_url: BASE, rip_ai_mention: 'generee' }])(
      longue,
    );
    expect(performance.now() - debut).toBeLessThan(1_000);
  });

  it('adresses hors du site : le paramètre peut désigner une autre photo', () => {
    const seen = { rip_image_url: 'https://b.test/i?id=1', rip_credit: [] };
    expect(imageChange(seen, 'https://b.test/i?id=2', [])).toMatchObject({
      rip_ai_mention: null,
    });
  });
});
