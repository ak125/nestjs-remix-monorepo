import { BlogSeoService } from './blog-seo.service';

const CREDIT = {
  auteur: 'Auteur',
  source: 'https://exemple.test/photo',
  licence: 'CC BY',
  lien_licence: 'https://exemple.test/licence',
  retouchee: false,
};
const photo = {
  rip_slot_id: 'HERO',
  rip_section_id: 'S1',
  rip_image_url: 'https://exemple.test/s1.webp',
  rip_alt_text: 'Photo',
  rip_caption: null,
  rip_aspect_ratio: '16:9',
};

async function lire(
  pgId: number,
  reponse: (colonnes: string) => { data: unknown; error: unknown },
) {
  const lectures: string[] = [];
  const requete: Record<string, unknown> = {};
  for (const etape of ['eq', 'not', 'in', 'order'])
    requete[etape] = () => requete;
  requete.select = (colonnes: string) => {
    lectures.push(colonnes);
    return requete;
  };
  requete.then = (suite: (valeur: unknown) => unknown) =>
    suite(reponse(lectures[lectures.length - 1]));
  const service = new BlogSeoService(
    { client: { from: () => requete } } as never,
    {} as never,
  );
  const journal = { warn: jest.fn(), error: jest.fn(), log: jest.fn() };
  Object.assign(service, { logger: journal });
  const images = await service.getApprovedImages(pgId);
  const textes = (spy: jest.Mock) => spy.mock.calls.map(([m]) => String(m));
  return {
    images,
    lectures,
    alertes: textes(journal.warn).join(),
    erreurs: textes(journal.error).join(),
  };
}

// Filtre à huile (7) et une autre gamme.
describe.each([7, 8])('photos des conseils, gamme %s', (pgId) => {
  it('colonne rip_credit absente : photo servie sans crédit, incident au journal', async () => {
    const { images, lectures, erreurs } = await lire(pgId, (colonnes) =>
      colonnes.includes('rip_credit')
        ? {
            data: null,
            error: {
              code: '42703',
              message:
                'column __seo_r3_image_prompts.rip_credit does not exist',
            },
          }
        : { data: [photo], error: null },
    );
    expect(images).toMatchObject([{ src: photo.rip_image_url, credits: [] }]);
    expect(lectures).toHaveLength(2);
    expect(erreurs).toContain('colonne rip_credit absente');
  });

  it.each([
    ['non renseigné', null, 0, true],
    ['personne à citer', [], 0, false],
    ['rempli', [CREDIT], 1, false],
  ])(
    'crédit %s : photo servie, une lecture',
    async (_cas, rip_credit, nombre, signale) => {
      const { images, lectures, alertes, erreurs } = await lire(pgId, () => ({
        data: [{ ...photo, rip_credit }],
        error: null,
      }));
      expect(images).toHaveLength(1);
      expect(images[0].credits).toHaveLength(nombre);
      expect(lectures).toHaveLength(1);
      expect(alertes.includes('crédit non renseigné')).toBe(signale);
      expect(erreurs).toBe('');
    },
  );

  it('crédit incomplet : photo non servie', async () => {
    const { images } = await lire(pgId, () => ({
      data: [{ ...photo, rip_credit: [{ auteur: 'Auteur' }] }],
      error: null,
    }));
    expect(images).toEqual([]);
  });

  it('autre panne : aucune relecture, traitement inchangé', async () => {
    const { images, lectures, alertes } = await lire(pgId, () => ({
      data: null,
      error: { code: '57014', message: 'statement timeout' },
    }));
    expect(images).toEqual([]);
    expect(lectures).toHaveLength(1);
    expect(alertes).toContain('lecture impossible');
  });

  it('colonne rip_step absente : photo servie sans étape, avec son crédit', async () => {
    const { images, lectures, alertes, erreurs } = await lire(
      pgId,
      (colonnes) =>
        colonnes.includes('rip_step')
          ? {
              data: null,
              error: {
                code: '42703',
                message:
                  'column __seo_r3_image_prompts.rip_step does not exist',
              },
            }
          : { data: [{ ...photo, rip_credit: [CREDIT] }], error: null },
    );
    expect(images).toMatchObject([{ credits: [CREDIT] }]);
    expect(images[0]).not.toHaveProperty('step');
    expect(lectures).toHaveLength(2);
    expect(alertes).toContain('colonne rip_step absente');
    expect(erreurs).toBe('');
  });

  it.each([
    [7, 7],
    [null, undefined],
    [0, undefined],
  ])('étape %s en base : %s servie', async (rip_step, attendue) => {
    const { images } = await lire(pgId, () => ({
      data: [{ ...photo, rip_credit: [], rip_step }],
      error: null,
    }));
    expect(images[0].step).toBe(attendue);
  });

  it.each(['generee', 'modifiee', null])(
    'mention en base : %s',
    async (mention) => {
      const { images, lectures } = await lire(pgId, () => ({
        data: [{ ...photo, rip_credit: [], rip_ai_mention: mention }],
        error: null,
      }));
      expect(images[0].aiMention).toBe(mention);
      expect(lectures).toHaveLength(1);
    },
  );
});
