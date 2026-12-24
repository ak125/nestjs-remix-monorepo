/**
 * Politique de port — la source unique porte la décision, et son schéma refuse
 * une valeur mal formée (c'est la vérification « par schéma en CI » du réglage).
 */
import {
  SHIPPING_POLICY,
  ShippingPolicySchema,
  UNSERVED_ZONES,
  freeShippingThresholdTTC,
  freeShippingWording,
  metropolitanShippingFeeTTC,
  publicShippingPolicy,
} from './shipping-policy.config';

const valide = () => ({
  france: { mode: 'flat', flatFeeTTC: 9.9, freeFromSubtotalTTC: 150 },
  corse: { mode: 'weight_grid', gridUnavailableFeeTTC: 15.9 },
  domtom1: { mode: 'weight_grid', gridUnavailableFeeTTC: 15.9 },
  domtom2: { mode: 'weight_grid', gridUnavailableFeeTTC: 15.9 },
});

describe('Politique de port — valeurs décidées', () => {
  it('France métropolitaine : forfait 9,90 € TTC, port offert dès 150 € TTC', () => {
    expect(SHIPPING_POLICY.france).toEqual({
      mode: 'flat',
      flatFeeTTC: 9.9,
      freeFromSubtotalTTC: 150,
    });
  });

  it('outre-mer non livré, Corse et métropole livrées', () => {
    expect([...UNSERVED_ZONES]).toEqual(['domtom1', 'domtom2']);
  });

  it('Corse et DOM-TOM : grille au poids, aucun seuil de gratuité, repli à 15,90 €', () => {
    for (const zone of ['corse', 'domtom1', 'domtom2'] as const) {
      expect(SHIPPING_POLICY[zone]).toEqual({
        mode: 'weight_grid',
        gridUnavailableFeeTTC: 15.9,
      });
      expect(SHIPPING_POLICY[zone]).not.toHaveProperty('freeFromSubtotalTTC');
    }
  });

  it('un seul seuil de gratuité : celui de la métropole hors Corse', () => {
    expect(freeShippingThresholdTTC('france')).toBe(150);
    expect(freeShippingThresholdTTC('corse')).toBeNull();
    expect(freeShippingThresholdTTC('domtom1')).toBeNull();
    expect(freeShippingThresholdTTC('domtom2')).toBeNull();
  });

  it('la politique chargée est celle que le schéma accepte, et elle est figée', () => {
    expect(ShippingPolicySchema.parse(valide())).toEqual(SHIPPING_POLICY);
    expect(Object.isFrozen(SHIPPING_POLICY)).toBe(true);
  });
});

describe('Politique de port — port de la France métropolitaine', () => {
  it.each([
    [0.01, 9.9],
    [54.38, 9.9],
    [50, 9.9],
    [100, 9.9],
    [149.99, 9.9],
    [150, 0],
    [150.01, 0],
    [1500, 0],
  ])('sous-total %p € → port %p €', (sousTotal, port) => {
    expect(metropolitanShippingFeeTTC(sousTotal)).toBe(port);
  });
});

describe('Politique de port — seuil comparé au centime', () => {
  it('trois lignes qui font 150,00 € ouvrent le port offert malgré le flottant', () => {
    const sousTotal = 77.88 + 58.89 + 13.23;
    expect(sousTotal).toBeLessThan(150);
    expect(metropolitanShippingFeeTTC(sousTotal)).toBe(0);
  });
});

describe('Politique de port — ce qui sort vers le frontend et les textes', () => {
  it('le frontend reçoit le forfait, le seuil de la métropole et le périmètre de la gratuité, rien d’autre', () => {
    expect(publicShippingPolicy()).toEqual({
      flatFeeTTC: 9.9,
      freeShippingThresholdTTC: 150,
      freeShippingScope: 'en France métropolitaine, hors Corse',
      freeShippingRegions: [
        'ARA',
        'BFC',
        'BRE',
        'CVL',
        'GES',
        'HDF',
        'IDF',
        'NAQ',
        'NOR',
        'OCC',
        'PAC',
        'PDL',
      ],
    });
  });

  it('le périmètre exclut la Corse en toutes lettres et dans les régions du balisage', () => {
    const { freeShippingScope, freeShippingRegions } = publicShippingPolicy();
    expect(freeShippingScope).toMatch(/hors Corse/);
    // Codes ISO 3166-2:FR de la Corse (20R, anciennement COR) et de ses deux
    // départements ; aucun territoire d'outre-mer non plus.
    for (const code of [
      '20R',
      'COR',
      '2A',
      '2B',
      'GP',
      'MQ',
      'GF',
      'RE',
      'YT',
      'NC',
      'PF',
    ]) {
      expect(freeShippingRegions).not.toContain(code);
    }
    expect(freeShippingRegions).toHaveLength(12);
  });

  it('formulation exacte de la promesse, périmètre compris', () => {
    expect(freeShippingWording()).toBe(
      'Livraison gratuite dès 150€ en France métropolitaine, hors Corse',
    );
  });
});

describe('Politique de port — le schéma refuse un réglage mal formé', () => {
  const refuse = (modifier: (p: ReturnType<typeof valide>) => unknown) =>
    expect(ShippingPolicySchema.safeParse(modifier(valide())).success).toBe(
      false,
    );

  it('forfait nul ou négatif', () => {
    refuse((p) => ({ ...p, france: { ...p.france, flatFeeTTC: 0 } }));
    refuse((p) => ({ ...p, france: { ...p.france, flatFeeTTC: -9.9 } }));
  });

  it('montant au-delà du centime', () => {
    refuse((p) => ({ ...p, france: { ...p.france, flatFeeTTC: 9.905 } }));
  });

  it('montant écrit en texte', () => {
    refuse((p) => ({ ...p, france: { ...p.france, flatFeeTTC: '9.90' } }));
  });

  it('forfait supérieur ou égal au seuil de gratuité', () => {
    refuse((p) => ({ ...p, france: { ...p.france, flatFeeTTC: 150 } }));
  });

  it('zone manquante, zone inconnue ou clé inconnue', () => {
    refuse(({ corse: _corse, ...reste }) => reste);
    refuse((p) => ({ ...p, belgique: p.france }));
    refuse((p) => ({ ...p, france: { ...p.france, relais: 4.9 } }));
  });

  it('seuil de gratuité sur une zone à la grille au poids (Corse, DOM-TOM)', () => {
    for (const zone of ['corse', 'domtom1', 'domtom2'] as const) {
      refuse((p) => ({
        ...p,
        [zone]: { ...p[zone], freeFromSubtotalTTC: 150 },
      }));
    }
  });

  it('mode qui n’est pas celui de la zone', () => {
    refuse((p) => ({ ...p, france: p.corse }));
    refuse((p) => ({ ...p, corse: p.france }));
  });
});
