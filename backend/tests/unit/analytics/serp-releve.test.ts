import { assessSearch } from '../../../../scripts/analytics/opportunity-lens.logic';
import {
  readSerp,
  serpContext,
} from '../../../../scripts/analytics/serp-releve';

// Relevés SYNTHÉTIQUES.
type Row = Record<string, string>;
const line = (over: Row = {}): Row => ({
  date: '2027-01-04',
  requete: 'plaquette de frein',
  marche: 'FR',
  pays_sortie: 'FR',
  appareil: 'mobile',
  acces: 'oui',
  bloc: 'organique',
  rang: '1',
  url: 'https://site1.test/a',
  ...over,
});
const ranks = (n: number, over: Row = {}) =>
  Array.from({ length: n }, (_, i) =>
    line({ rang: String(i + 1), url: `https://site${i + 1}.test/a`, ...over }),
  );

describe('relevé de concurrence', () => {
  it('distingue complet, partiel et indisponible', () => {
    const [full, part, none] = readSerp([
      ...ranks(10, { requete: 'a' }),
      ...ranks(6, { requete: 'b' }),
      line({ requete: 'c', acces: 'non', motif: 'captcha', rang: '', url: '' }),
    ]);
    expect(full).toMatchObject({ statut: 'complet', rangs_non_vus: [] });
    expect(part).toMatchObject({
      statut: 'partiel',
      lecture: '6 résultats observés sur 10',
      rangs_non_vus: [7, 8, 9, 10],
      position_site: null,
    });
    expect(part.site).toMatch(/rang reste inconnu/);
    expect(none).toMatchObject({
      statut: 'indisponible',
      lecture: 'indisponible : captcha',
      resultats: [],
    });
  });

  it('ne déduit aucun rang et sépare annonces, vidéos et questions', () => {
    const [serp] = readSerp([
      line({ rang: '3' }),
      line({ rang: '', url: 'https://sans-rang.test/' }),
      line({ rang: '12', url: 'https://loin.test/' }),
      line({ bloc: 'annonce', rang: '1' }),
      line({ bloc: 'video', rang: '', url: 'https://video.test/v' }),
      line({ bloc: 'question', rang: '', texte: 'Quand les changer ?' }),
    ]);
    expect(serp.resultats.map((r) => r.rang)).toEqual([3]);
    expect(serp.rejets).toHaveLength(2);
    expect(serp.autres_blocs).toEqual({ annonce: 1, video: 1, question: 1 });
    expect(serp.questions).toEqual(['Quand les changer ?']);
  });

  it('exclut deux adresses au même rang, compte la copie une fois', () => {
    const [serp] = readSerp([
      line(),
      line(),
      line({ rang: '2', url: 'https://x.test/' }),
      line({ rang: '2', url: 'https://y.test/' }),
    ]);
    expect(serp.doublons).toBe(1);
    expect(serp.resultats.map((r) => r.rang)).toEqual([1]);
  });

  it('passe à la lentille le relevé le plus récent, avec sa limite', () => {
    const context = serpContext(
      readSerp([
        ...ranks(10, { date: '2026-12-01' }),
        ...ranks(6, { pays_sortie: '' }),
        line({ requete: 'z', acces: 'non' }),
      ]),
    );
    expect(context).toMatchObject([
      {
        query: 'plaquette de frein',
        date: '2027-01-04',
        device: 'mobile',
        reference:
          'relevé Google FR (pays de sortie non vérifié), mobile, 6 résultats observés sur 10',
      },
    ]);
    // Sans pays vérifié, la lentille ne le lit pas comme un relevé France.
    expect(assessSearch(context[0]).coverage).toBe('indisponible');
  });

  it('se lit tel quel dans la lentille, par appareil', () => {
    const seen = { type_page: 'guide', intention: 'choisir' };
    const context = serpContext(
      readSerp([
        ...ranks(10, seen),
        ...ranks(6, { ...seen, appareil: 'ordinateur' }),
      ]),
    );
    expect(
      context.map((c) => [c.device, assessSearch(c).coverage]).sort(),
    ).toEqual([
      ['desktop', 'partiel'],
      ['mobile', 'complet'],
    ]);
  });

  it('refuse un relevé vide, incomplet ou mal daté', () => {
    expect(() => readSerp([])).toThrow(/vide/);
    expect(() => readSerp([{ date: '2027-01-04' }])).toThrow(/colonnes/);
    expect(() => readSerp([line({ date: '2027-02-30' })])).toThrow(/date/);
  });
});
