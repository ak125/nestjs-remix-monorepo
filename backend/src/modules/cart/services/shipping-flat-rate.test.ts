/**
 * Mandats BJ et IR — port de la France métropolitaine : forfait 9,90 € TTC sous
 * 150 € TTC, offert à partir de 150 €, quel que soit le poids. Corse et DOM-TOM
 * (mandat KP, amendement du 22 décembre 2026) : grille au poids quel que soit le
 * montant du panier, aucune gratuité, repli à 15,90 € si la grille est illisible.
 */

// getAppConfig() lit process.env à la construction du service.
process.env.SUPABASE_URL ||= 'https://exemple.supabase.co';
process.env.SUPABASE_SERVICE_ROLE_KEY ||= 'cle-de-service-factice';

import type { PiecePriceDataService } from '@database/services/piece-price-data.service';
import { computeShippingAndTotal } from '../controllers/cart-controller.utils';
import {
  ShippingCalculatorService,
  type ShippingZone,
} from './shipping-calculator.service';

type Ligne = {
  tpg_min: string;
  tpg_max: string;
  tpg_frais_port: string;
  tpg_frais_port_ht: string;
};

const palier = (min: number, max: number, ttc: number): Ligne => ({
  tpg_min: String(min),
  tpg_max: String(max),
  tpg_frais_port: String(ttc),
  tpg_frais_port_ht: String(Math.round((ttc / 1.2) * 100) / 100),
});

/** Grilles factices, distinctes par zone pour qu'une confusion de zone se voie. */
const GRILLES: Record<string, Ligne[]> = {
  ___xtr_delivery_ape_france: [
    palier(0, 1000, 8.8),
    palier(1000, 5000, 11.19),
    palier(5000, 30001, 30.5),
  ],
  ___xtr_delivery_ape_corse: [
    palier(0, 1000, 9.1),
    palier(1000, 5000, 12.3),
    palier(5000, 30001, 33.4),
  ],
  ___xtr_delivery_ape_domtom1: [
    palier(0, 1000, 14.2),
    palier(1000, 5000, 28.6),
    palier(5000, 30001, 95.0),
  ],
  ___xtr_delivery_ape_domtom2: [
    palier(0, 1000, 21.7),
    palier(1000, 5000, 44.9),
    palier(5000, 30001, 180.0),
  ],
};

function sujet(poids: Record<number, number> = {}) {
  const piecePriceData = {
    findWeightsInGrams: jest
      .fn()
      .mockResolvedValue(
        new Map(Object.entries(poids).map(([id, g]) => [Number(id), g])),
      ),
  } as unknown as PiecePriceDataService;
  return new ShippingCalculatorService(piecePriceData);
}

/** Charge les grilles par le chemin réel du service (`loadAllZoneTiers`). */
async function avecGrilles(
  service: ShippingCalculatorService,
  grilles: Record<string, Ligne[] | Error>,
): Promise<ShippingCalculatorService> {
  Object.defineProperty(service, 'isReadOnlyMode', {
    value: false,
    configurable: true,
  });
  Object.defineProperty(service, 'supabase', {
    value: {
      from: (table: string) => ({
        select: () => ({
          order: async () => {
            const grille = grilles[table];
            return grille instanceof Error || grille === undefined
              ? { data: null, error: { message: 'grille illisible' } }
              : { data: grille, error: null };
          },
        }),
      }),
    },
    configurable: true,
  });
  await (
    service as unknown as { loadAllZoneTiers(): Promise<void> }
  ).loadAllZoneTiers();
  return service;
}

describe('Port — France métropolitaine : forfait, le poids ne compte pas', () => {
  it('149,99 € → 9,90 €', async () => {
    const service = await avecGrilles(sujet(), GRILLES);
    expect(service.calculateByWeight(1000, 149.99, 'france')).toBe(9.9);
  });

  it('150,00 € → 0 €', async () => {
    const service = await avecGrilles(sujet(), GRILLES);
    expect(service.calculateByWeight(1000, 150, 'france')).toBe(0);
  });

  it('colis de 2 018 g à 54,38 € → 9,90 € (et non le palier de la grille)', async () => {
    const service = await avecGrilles(sujet(), GRILLES);
    expect(service.calculateByWeight(2018, 54.38, 'france')).toBe(9.9);
  });

  it('pièce sans poids → 9,90 €', async () => {
    const service = await avecGrilles(sujet({}), GRILLES);
    const poids = await service.getCartItemsWeight([
      { productId: '42', quantity: 1 },
    ]);
    expect(service.calculateByWeight(poids, 54.38, 'france')).toBe(9.9);
    // Poids non transmis du tout (0 g) sur un panier qui a un montant.
    expect(service.calculateByWeight(0, 54.38, 'france')).toBe(9.9);
  });

  it('la zone par défaut est la métropole (panier sans adresse connue)', async () => {
    const service = await avecGrilles(sujet(), GRILLES);
    expect(service.calculateByWeight(2018, 54.38)).toBe(9.9);
    expect(service.calculateByWeight(2018, 149.99)).toBe(9.9);
    expect(service.calculateByWeight(2018, 150)).toBe(0);
  });

  it('au-delà de 30 kg : toujours 9,90 €, pas de multi-colis', async () => {
    const service = await avecGrilles(sujet(), GRILLES);
    expect(service.calculateByWeight(45000, 80, 'france')).toBe(9.9);
    expect(service.calculateByWeight(95000, 149.99, 'france')).toBe(9.9);
  });

  it('grilles illisibles ou pas encore chargées : 9,90 €, plus jamais 15,90 €', async () => {
    const avantChargement = sujet();
    expect(avantChargement.calculateByWeight(2018, 54.38, 'france')).toBe(9.9);

    const illisible = await avecGrilles(sujet(), {});
    expect(illisible.calculateByWeight(2018, 54.38, 'france')).toBe(9.9);
    expect(illisible.calculateByWeight(2018, 149.99, 'france')).toBe(9.9);
    expect(illisible.calculateByWeight(2018, 150, 'france')).toBe(0);
  });

  it('panier vide : 0 €', async () => {
    const service = await avecGrilles(sujet(), GRILLES);
    expect(service.calculateByWeight(0, 0, 'france')).toBe(0);
  });

  it('un code postal de métropole donne la zone france', () => {
    const service = sujet();
    expect(service.determineZone('75002')).toBe('france');
    expect(service.determineZone('69003')).toBe('france');
  });
});

describe('Zone de livraison — code postal et pays de l’adresse', () => {
  it.each<[string | undefined, string | null | undefined, ShippingZone]>([
    // Le tunnel écrit « France », l'inscription « FR », une fiche peut être vide.
    ['20200', 'France', 'corse'],
    ['20200', 'FR', 'corse'],
    ['20200', '', 'corse'],
    ['20200', null, 'corse'],
    ['20200', undefined, 'corse'],
    ['97400', 'france', 'domtom1'],
    ['97400', 'La Réunion', 'domtom1'],
    ['97110', 'Guadeloupe', 'domtom1'],
    ['97 400', 'France', 'domtom1'],
    ['98800', 'Nouvelle-Calédonie', 'domtom2'],
    ['97133', 'Saint-Barthélemy', 'domtom1'],
    ['97150', 'Saint-Martin', 'domtom1'],
    ['97700', 'France', 'domtom1'],
    ['97800', 'France', 'domtom1'],
    ['97500', 'France', 'domtom1'],
    ['97600', 'Mayotte', 'domtom1'],
    ['98600', 'Wallis-et-Futuna', 'domtom2'],
    ['98714', 'Polynésie française', 'domtom2'],
    // Monaco : tarif de la métropole.
    ['98000', 'France', 'france'],
    ['98000', 'Monaco', 'france'],
    // Métropole, adresse étrangère, code illisible ou absent : zone france.
    ['75002', 'France', 'france'],
    ['2000', 'Belgique', 'france'],
    ['2000', 'France', 'france'],
    ['20121', 'Italie', 'france'],
    ['', 'France', 'france'],
    [undefined, undefined, 'france'],
  ])('%s, %s → %s', (codePostal, pays, zone) => {
    expect(sujet().determineZone(codePostal, pays)).toBe(zone);
  });
});

describe('Destination affichée, lue sur la même ligne que la zone', () => {
  it.each<[string | undefined, string | undefined, string | null]>([
    ['20200', 'France', 'en Corse'],
    ['97110', 'France', 'en Guadeloupe'],
    ['97133', 'France', 'à Saint-Barthélemy'],
    ['97150', 'France', 'à Saint-Martin'],
    ['97200', 'France', 'en Martinique'],
    ['97300', 'France', 'en Guyane'],
    ['97 400', 'La Réunion', 'à La Réunion'],
    ['97500', 'France', 'à Saint-Pierre-et-Miquelon'],
    ['97600', 'France', 'à Mayotte'],
    ['97700', 'France', 'à Saint-Barthélemy'],
    ['97800', 'France', 'à Saint-Martin'],
    ['98600', 'France', 'à Wallis-et-Futuna'],
    ['98714', 'France', 'en Polynésie française'],
    ['98800', 'France', 'en Nouvelle-Calédonie'],
    ['75002', undefined, 'en France métropolitaine'],
    ['01000', 'France', 'en France métropolitaine'],
    ['98000', 'Monaco', 'à Monaco'],
    // Destination inconnue : rien n'est annoncé.
    ['98400', 'France', null],
    ['00100', 'France', null],
    ['20121', 'Italie', null],
    ['2000', 'France', null],
    [undefined, undefined, null],
  ])('%s, %s → %s', (codePostal, pays, destination) => {
    expect(sujet().describeDestination(codePostal, pays)).toBe(destination);
  });
});

describe('Date estimée par adresse (IC-10)', () => {
  // Vendredi 11 décembre 2026, aucun férié dans la période.
  const vendredi = new Date('2026-12-11T09:00:00Z');
  const METROPOLE = { from: '2026-12-15', to: '2026-12-18' };
  const CORSE = { from: '2026-12-17', to: '2026-12-22' };

  it.each<[string, string | undefined, string | undefined, object | null]>([
    ['métropole', '75002', 'France', METROPOLE],
    ['pays absent', '75002', undefined, METROPOLE],
    ['Corse', '20200', 'Corse', CORSE],
    ['Corse déclarée en France', '20200', 'France', CORSE],
    // Monaco, armées : aucun délai donné. Refus : rien à annoncer.
    ['Monaco', '98000', 'Monaco', null],
    ['Monaco déclaré en France', '98000', 'France', null],
    ['Monaco, code français', '06240', 'Monaco', null],
    ['armées', '00100', 'France', null],
    ['La Réunion', '97400', 'France', null],
    ['Polynésie', '98714', 'France', null],
    ['Belgique', '1000', 'Belgique', null],
    ['Allemagne, cinq chiffres', '10115', 'Allemagne', null],
    ['code à corriger', '2000', 'France', null],
    ['aucune adresse', undefined, undefined, null],
  ])('%s', (_cas, code, pays, attendu) => {
    expect(sujet().estimateDelivery(code, pays, vendredi)).toEqual(attendu);
  });
});

describe('Adresse refusée ou non (questions 73, 180 et 186)', () => {
  const REFUS =
    'Nous livrons en France métropolitaine, en Corse et à Monaco. Nous ne livrons pas à cette adresse.';
  const CODE_A_CORRIGER = 'Code postal invalide : 5 chiffres attendus.';

  it.each<[string, string | number | undefined, string | undefined]>([
    ['France', '75002', 'France'],
    ['pays absent', '75002', undefined],
    ['fiche ancienne « 1 »', '37270', '1'],
    ['Corse', '20200', 'Corse'],
    ['Corse du Sud', '20000', 'France'],
    ['Monaco', '98000', 'Monaco'],
    ['Monaco déclaré en France', '98000', 'France'],
    ['armées (inchangé)', '00100', 'France'],
    ['code envoyé en nombre', 75002, 'France'],
  ])('%s : servie', (_cas, code, pays) => {
    expect(sujet().deliveryRefusal(code as string, pays)).toBeNull();
  });

  it.each<[string, string | undefined, string]>([
    ['Terres australes', '98400', 'France'],
    ['Belgique', '1000', 'Belgique'],
    ['Allemagne, code à cinq chiffres', '10115', 'Allemagne'],
    ['Espagne, code à cinq chiffres', '28001', 'ESPANA'],
    ['Italie, code corse', '20121', 'Italie'],
    ['autre pays, sans code', undefined, 'Autre pays'],
    ['code français inexistant', '99123', 'France'],
  ])('%s : refusée avec le texte validé', (_cas, code, pays) => {
    expect(sujet().deliveryRefusal(code, pays)).toBe(REFUS);
  });

  // Aucune commande ne part outre-mer (question 180) : toutes les zones de la
  // table, sous les deux écritures du code quand il y en a deux.
  it.each<[string, string | undefined, string | undefined]>([
    ['Guadeloupe', '97110', 'France'],
    ['Guadeloupe, pays déclaré', '97110', 'Guadeloupe'],
    ['Saint-Barthélemy', '97133', 'France'],
    ['Saint-Barthélemy, 977', '97700', 'France'],
    ['Saint-Martin', '97150', 'France'],
    ['Saint-Martin, 978', '97800', 'France'],
    ['Martinique', '97200', 'France'],
    ['Guyane', '97300', 'FR'],
    ['La Réunion', '97400', 'France'],
    ['La Réunion, pays absent', '97400', undefined],
    ['La Réunion, code espacé', '97 400', 'France'],
    ['La Réunion, fiche ancienne', '97400', 'ILE DE LA REUNION'],
    ['Saint-Pierre-et-Miquelon', '97500', 'France'],
    ['Mayotte', '97600', 'France'],
    ['Wallis-et-Futuna', '98600', 'France'],
    ['Polynésie française', '98714', 'France'],
    ['Nouvelle-Calédonie', '98800', 'France'],
    // Le pays déclaré suffit, sans attendre ni croire le code postal.
    ['territoire déclaré, code incomplet', '974', 'La Réunion'],
    ['territoire déclaré, sans code', undefined, 'Nouvelle-Calédonie'],
    ['territoire déclaré, code de métropole', '75002', 'Guadeloupe'],
  ])('outre-mer, %s : refusée', (_cas, code, pays) => {
    expect(sujet().deliveryRefusal(code, pays)).toBe(REFUS);
  });

  // État constaté le 24 décembre 2026, sans décision : l'Andorre n'est pas servie.
  it.each(['AD100', 'AD700'])('Andorre, %s', (code) => {
    expect(sujet().deliveryRefusal(code, 'Andorre')).toBe(REFUS);
    expect(sujet().deliveryRefusal(code, 'France')).toBe(CODE_A_CORRIGER);
  });

  it.each(['1000', '6000', '', undefined, 'B-1000'])(
    'France, code « %s » : à corriger',
    (code) => {
      expect(sujet().deliveryRefusal(code, 'France')).toBe(CODE_A_CORRIGER);
    },
  );

  it('Monaco : 9,90 €, offert dès 150 €', () => {
    const service = sujet();
    const zone = service.determineZone('98000', 'Monaco');
    expect(service.calculateByWeight(40000, 149.99, zone)).toBe(9.9);
    expect(service.calculateByWeight(40000, 150, zone)).toBe(0);
  });
});

describe('Port — Corse et DOM-TOM : grille au poids, jamais offert', () => {
  const HORS_METROPOLE: Array<[ShippingZone, string, number, number]> = [
    // zone, code postal, palier 1–5 kg, palier 5–30 kg de la grille factice
    ['corse', '20000', 12.3, 33.4],
    ['domtom1', '97400', 28.6, 95.0],
    ['domtom2', '98800', 44.9, 180.0],
  ];

  it.each(HORS_METROPOLE)(
    '%s (%s) : le palier de SA grille au poids',
    async (zone, codePostal, palier1a5kg) => {
      const service = await avecGrilles(sujet(), GRILLES);
      expect(service.determineZone(codePostal)).toBe(zone);
      expect(service.calculateByWeight(2018, 54.38, zone)).toBe(palier1a5kg);
    },
  );

  it.each(HORS_METROPOLE)(
    '%s : port payant à 149,99 €, à 150,00 € et au-delà',
    async (zone, _codePostal, palier1a5kg) => {
      const service = await avecGrilles(sujet(), GRILLES);
      for (const sousTotal of [100, 149.99, 150, 150.01, 200, 1500, 10000]) {
        expect(service.calculateByWeight(2018, sousTotal, zone)).toBe(
          palier1a5kg,
        );
      }
    },
  );

  it.each(HORS_METROPOLE)(
    '%s : multi-colis au-delà de 30 kg, payant aussi au-delà de 150 €',
    async (zone, _codePostal, _palier1a5kg, palier5a30kg) => {
      const service = await avecGrilles(sujet(), GRILLES);
      expect(service.calculateByWeight(45000, 900, zone)).toBe(
        Math.round(palier5a30kg * 2 * 100) / 100,
      );
    },
  );

  it.each(HORS_METROPOLE)(
    '%s : multi-colis au-delà de 30 kg',
    async (zone, _codePostal, _palier1a5kg, palier5a30kg) => {
      const service = await avecGrilles(sujet(), GRILLES);
      // 45 kg → 2 colis de 22,5 kg, chacun au palier 5–30 kg.
      expect(service.calculateByWeight(45000, 80, zone)).toBe(
        Math.round(palier5a30kg * 2 * 100) / 100,
      );
    },
  );

  it.each(HORS_METROPOLE)(
    '%s : grille illisible → repli à 15,90 €, à tout montant',
    async (zone) => {
      const service = await avecGrilles(sujet(), {});
      expect(service.calculateByWeight(2018, 54.38, zone)).toBe(15.9);
      expect(service.calculateByWeight(2018, 150, zone)).toBe(15.9);
      expect(service.calculateByWeight(2018, 480, zone)).toBe(15.9);
    },
  );

  it.each(HORS_METROPOLE)(
    '%s : grilles pas encore chargées → repli à 15,90 €, à tout montant',
    (zone) => {
      const avantChargement = sujet();
      expect(avantChargement.calculateByWeight(2018, 54.38, zone)).toBe(15.9);
      expect(avantChargement.calculateByWeight(2018, 200, zone)).toBe(15.9);
    },
  );

  it.each(HORS_METROPOLE)(
    '%s : au-delà de 30 kg sans grille → un repli de 15,90 € par colis',
    async (zone) => {
      const service = await avecGrilles(sujet(), {});
      expect(service.calculateByWeight(45000, 200, zone)).toBe(31.8);
    },
  );

  it.each<[ShippingZone, number]>([
    ['corse', 9.1],
    ['domtom1', 14.2],
    ['domtom2', 21.7],
  ])(
    '%s : poids non transmis sur un panier qui a un montant → premier palier, jamais 0 €',
    async (zone, premierPalier) => {
      const service = await avecGrilles(sujet(), GRILLES);
      expect(service.calculateByWeight(0, 54.38, zone)).toBe(premierPalier);
      expect(service.calculateByWeight(0, 200, zone)).toBe(premierPalier);
    },
  );

  it.each(HORS_METROPOLE)('%s : panier vide → 0 €', async (zone) => {
    const service = await avecGrilles(sujet(), GRILLES);
    expect(service.calculateByWeight(0, 0, zone)).toBe(0);
  });
});

/**
 * Grilles relevées en base le 22 décembre 2026 à 12:35 UTC (mandat KP,
 * `grille-port-corse-domtom-20261222.md`), montants TTC. Borne basse comprise :
 * un colis d'1 kg pile paie la ligne « 1 à 2 kg ». Ces valeurs sont des données
 * de test : le code servi ne les porte pas, il lit la base.
 */
const BORNES_G = [0, 250, 500, 750, 1000, 2000, 5000, 10000, 15000, 30000];
const grilleRelevee = (montants: number[], dernierMax = 30000): Ligne[] =>
  montants.map((ttc, i) =>
    palier(
      BORNES_G[i],
      i === montants.length - 1 ? dernierMax : BORNES_G[i + 1],
      ttc,
    ),
  );
const RELEVE: Record<Exclude<ShippingZone, 'france'>, number[]> = {
  corse: [5.49, 7.59, 9.29, 9.59, 11.19, 17.39, 25.29, 31.99, 39.59],
  domtom1: [12.02, 12.02, 19.0, 19.0, 25.89, 38.9, 62.32, 130.2, 143.02],
  domtom2: [12.21, 12.21, 18.95, 18.95, 33.49, 55.96, 109.58, 249.99, 287.23],
};
const grillesRelevees = (dernierMax?: number): Record<string, Ligne[]> => ({
  ___xtr_delivery_ape_france: GRILLES.___xtr_delivery_ape_france,
  ___xtr_delivery_ape_corse: grilleRelevee(RELEVE.corse, dernierMax),
  ___xtr_delivery_ape_domtom1: grilleRelevee(RELEVE.domtom1, dernierMax),
  ___xtr_delivery_ape_domtom2: grilleRelevee(RELEVE.domtom2, dernierMax),
});

describe('Port — Corse et DOM-TOM : grille relevée le 22 décembre 2026', () => {
  // poids (g), Corse, DOM-TOM zone 1, DOM-TOM zone 2
  const PAR_POIDS: Array<[number, number, number, number]> = [
    [249, 5.49, 12.02, 12.21],
    [250, 7.59, 12.02, 12.21],
    [500, 9.29, 19.0, 18.95],
    [999, 9.59, 19.0, 18.95],
    [1000, 11.19, 25.89, 33.49], // 1 kg pile : ligne « 1 à 2 kg »
    [1999, 11.19, 25.89, 33.49],
    [2000, 17.39, 38.9, 55.96], // 2 kg pile : ligne « 2 à 5 kg »
    [3000, 17.39, 38.9, 55.96],
    [12000, 31.99, 130.2, 249.99],
    [29999, 39.59, 143.02, 287.23],
    [30000, 39.59, 143.02, 287.23], // 30 kg : un seul colis, dernière ligne
  ];

  describe.each([
    ['dernière ligne fermée à 30 000 g', 30000],
    ['dernière ligne fermée à 30 001 g', 30001],
  ])('%s', (_nom, dernierMax) => {
    it.each(PAR_POIDS)(
      '%s g → Corse %s €, zone 1 %s €, zone 2 %s €, à 100 € comme à 200 €',
      async (poids, corse, domtom1, domtom2) => {
        const service = await avecGrilles(sujet(), grillesRelevees(dernierMax));
        for (const sousTotal of [100, 150, 200]) {
          expect(service.calculateByWeight(poids, sousTotal, 'corse')).toBe(
            corse,
          );
          expect(service.calculateByWeight(poids, sousTotal, 'domtom1')).toBe(
            domtom1,
          );
          expect(service.calculateByWeight(poids, sousTotal, 'domtom2')).toBe(
            domtom2,
          );
        }
      },
    );

    // Au-delà de 30 kg : colis de poids égal, chacun facturé à sa ligne.
    it.each<[number, string, number, number, number]>([
      [30001, '2 colis de 15,0 kg', 79.18, 286.04, 574.46],
      [45000, '2 colis de 22,5 kg', 79.18, 286.04, 574.46],
      [61000, '3 colis de 20,3 kg', 118.77, 429.06, 861.69],
      [100000, '4 colis de 25,0 kg', 158.36, 572.08, 1148.92],
    ])(
      '%s g (%s) → Corse %s €, zone 1 %s €, zone 2 %s €, même à 200 €',
      async (poids, _colis, corse, domtom1, domtom2) => {
        const service = await avecGrilles(sujet(), grillesRelevees(dernierMax));
        expect(service.calculateByWeight(poids, 200, 'corse')).toBe(corse);
        expect(service.calculateByWeight(poids, 200, 'domtom1')).toBe(domtom1);
        expect(service.calculateByWeight(poids, 200, 'domtom2')).toBe(domtom2);
      },
    );
  });

  it('métropole inchangée à côté : 9,90 € à 100 €, 0 € à 200 €, quel que soit le poids', async () => {
    const service = await avecGrilles(sujet(), grillesRelevees());
    for (const poids of [500, 1000, 3000, 12000]) {
      expect(service.calculateByWeight(poids, 100, 'france')).toBe(9.9);
      expect(service.calculateByWeight(poids, 200, 'france')).toBe(0);
    }
  });
});

describe('Total du panier = sous-total + port', () => {
  it('54,38 € à 2 018 g → 9,90 € de port, total 64,28 €', async () => {
    const service = await avecGrilles(sujet(), GRILLES);
    const shippingCost = service.calculateByWeight(2018, 54.38);

    expect(computeShippingAndTotal({ subtotal: 54.38, shippingCost })).toEqual({
      shippingFee: 9.9,
      totalWithShipping: 64.28,
    });
  });

  it('150,00 € → port offert, total 150,00 €', async () => {
    const service = await avecGrilles(sujet(), GRILLES);
    const shippingCost = service.calculateByWeight(2018, 150);

    expect(computeShippingAndTotal({ subtotal: 150, shippingCost })).toEqual({
      shippingFee: 0,
      totalWithShipping: 150,
    });
  });
});
