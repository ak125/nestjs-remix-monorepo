import {
  estimateDelivery,
  TRANSIT_BUSINESS_DAYS,
} from './delivery-delay.config';

const { metropole, corse } = TRANSIT_BUSINESS_DAYS;

describe('Délais décidés par Marwane (24 décembre 2026, question 176)', () => {
  it('1 à 3 jours ouvrés en métropole, 3 à 5 en Corse', () => {
    expect(metropole).toEqual({ min: 1, max: 3 });
    expect(corse).toEqual({ min: 3, max: 5 });
  });
});

describe('Date estimée : expédition sous 1 à 2 jours ouvrés, puis transport', () => {
  it.each([
    // Aucun férié : lundi 7 décembre 2026.
    ['lundi', '2026-12-07T09:00:00Z', '2026-12-09', '2026-12-14'],
    // Vendredi : le week-end ne compte pas.
    ['vendredi', '2026-12-11T09:00:00Z', '2026-12-15', '2026-12-18'],
    ['samedi', '2026-12-12T09:00:00Z', '2026-12-15', '2026-12-18'],
    ['dimanche', '2026-12-13T09:00:00Z', '2026-12-15', '2026-12-18'],
    // Jeudi 24 : 25 décembre et 1er janvier fériés, deux week-ends.
    ['veille de Noël', '2026-12-24T17:00:00Z', '2026-12-29', '2027-01-04'],
    ['1er janvier', '2027-01-01T09:00:00Z', '2027-01-05', '2027-01-08'],
    // Pâques 2027 : 28 mars, lundi 29 férié.
    [
      'vendredi avant Pâques',
      '2027-03-26T09:00:00Z',
      '2027-03-31',
      '2027-04-05',
    ],
    // Ascension 2027 : jeudi 6 mai.
    [
      "veille de l'Ascension",
      '2027-05-05T09:00:00Z',
      '2027-05-10',
      '2027-05-13',
    ],
    // Lundi de Pentecôte 2027 : 17 mai.
    [
      'vendredi avant Pentecôte',
      '2027-05-14T09:00:00Z',
      '2027-05-19',
      '2027-05-24',
    ],
    // 23 h 30 UTC le 6 : déjà le 7 à Paris.
    [
      'minuit passé à Paris',
      '2026-12-06T23:30:00Z',
      '2026-12-09',
      '2026-12-14',
    ],
  ])('métropole, %s', (_cas, now, from, to) => {
    expect(estimateDelivery(metropole, new Date(now))).toEqual({ from, to });
  });

  it.each([
    ['vendredi', '2026-12-11T09:00:00Z', '2026-12-17', '2026-12-22'],
    ['veille de Noël', '2026-12-24T17:00:00Z', '2026-12-31', '2027-01-06'],
    ['1er janvier', '2027-01-01T09:00:00Z', '2027-01-07', '2027-01-12'],
  ])('Corse, %s', (_cas, now, from, to) => {
    expect(estimateDelivery(corse, new Date(now))).toEqual({ from, to });
  });

  it.each([
    ['1er mai', '2028-05-01'],
    ['8 mai', '2028-05-08'],
    ['14 juillet', '2027-07-14'],
    ['Assomption', '2028-08-15'],
    ['Toussaint', '2027-11-01'],
    ['11 novembre', '2027-11-11'],
  ])('%s : ni expédition ni livraison ce jour-là', (_nom, ferie) => {
    const jour = Date.parse(ferie + 'T09:00:00Z');
    for (let avant = 1; avant <= 9; avant++) {
      const { from, to } = estimateDelivery(
        metropole,
        new Date(jour - avant * 86_400_000),
      );
      expect([from, to]).not.toContain(ferie);
    }
  });
});
