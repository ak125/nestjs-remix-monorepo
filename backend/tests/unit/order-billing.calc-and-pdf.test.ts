/**
 * Mandats BM et NB — calcul de la facture et de l'avoir, rendu PDF (fonctions
 * pures).
 *
 * Verrouille : tout part du TTC payé (145,80 et 145,70), port en ligne, HT total
 * = TTC ÷ 1,20, prix HT unitaire d'affichage ; réduction en ligne négative avec
 * son motif, supplément avec son motif ; refus d'une consigne et de montants qui
 * ne sont pas ceux des lignes ; avoir partiel et total, cumul borné, dernier
 * avoir qui solde au centime ; PDF valide (en-tête, table xref exacte), vendeur
 * sans SIRET ni téléphone, capital seulement s'il est configuré.
 */
import { createHash } from 'crypto';
import { readFileSync } from 'fs';
import { join } from 'path';
import {
  BillingCalcError,
  buildCreditNoteDraft,
  buildInvoiceDraft,
  expectedCaptureCents,
  htFromTtc,
  textFromCents,
  type BillingLineRow,
  type BillingOrderRow,
  paymentVoidOf,
} from '../../src/modules/orders/services/order-billing.calc';
import {
  buildDocumentView,
  frozenAddress,
  isMetropolitanFrance,
} from '../../src/modules/orders/services/billing-document';
import { INVOICE_LOGO } from '../../src/modules/orders/services/invoice-logo';
import {
  pdfString,
  renderBillingPdf,
  textWidth,
} from '../../src/modules/orders/services/invoice-pdf';
import { sellerIdentity } from '../../src/modules/orders/services/seller-identity';
import {
  CREDIT_NUMBER,
  INVOICE_NUMBER,
  exampleCredit,
  exampleInvoice,
  exampleOrder,
} from './helpers/billing-example';

const order: BillingOrderRow = {
  ord_id: 'ORD-1',
  ord_cst_id: '81500',
  ord_cba_id: '10',
  ord_cda_id: '11',
  ord_amount_ttc: '100.00',
  ord_deposit_ttc: '0.00',
  ord_shipping_fee_ttc: '9.90',
  ord_total_ttc: '109.90',
};
const lines: BillingLineRow[] = [
  {
    orl_id: 'ORD-1-L001',
    orl_pg_id: '402',
    orl_pg_name: 'Plaquettes de frein',
    orl_pm_name: 'BOSCH',
    orl_art_ref: '0 986 494 001',
    orl_art_quantity: '2',
    orl_art_price_sell_unit_ttc: '30.00',
    orl_art_price_sell_ttc: '60.00',
    orl_art_deposit_unit_ttc: '0',
    orl_art_deposit_ttc: '',
  },
  {
    orl_id: 'ORD-1-L002',
    orl_pg_name: 'Étrier',
    orl_pm_name: 'TRW',
    orl_art_ref: 'BHN123',
    orl_art_quantity: '1',
    orl_art_price_sell_unit_ttc: '40',
    orl_art_price_sell_ttc: '40.00',
    orl_art_deposit_unit_ttc: '0.00',
    orl_art_deposit_ttc: '0.00',
  },
];

describe('order-billing.calc', () => {
  it('HT dérivé du TTC au taux en vigueur, signe conservé', () => {
    expect(htFromTtc(12000)).toBe(10000);
    expect(htFromTtc(990)).toBe(825);
    expect(htFromTtc(4795)).toBe(3996);
    expect(htFromTtc(14570)).toBe(12142);
    expect(htFromTtc(-1200)).toBe(-1000);
    expect(textFromCents(-500)).toBe('-5.00');
  });

  it('montant à encaisser = total − réductions (le supplément est encaissé à part)', () => {
    expect(
      expectedCaptureCents(order, [
        { opa_kind: 'reduction', opa_amount_ttc_cents: 1500, opa_reason: 'x' },
        { opa_kind: 'supplement', opa_amount_ttc_cents: 999, opa_reason: 'y' },
      ]),
    ).toBe(10990 - 1500);
  });

  it('facture sans ajustement : montants réels de la commande', () => {
    const d = buildInvoiceDraft({
      order,
      lines,
      adjustments: [],
      paidSupplements: [],
      capturedCents: 10990,
    });
    expect(d.invoice).toMatchObject({
      inv_ord_id: 'ORD-1',
      inv_cst_id: '81500',
      inv_amount_ttc: '100.00',
      inv_amount_ht: '83.33',
      inv_deposit_ttc: '0.00',
      inv_deposit_ht: '0.00',
      inv_shipping_fee_ttc: '9.90',
      inv_shipping_fee_ht: '8.25',
      inv_total_ttc: '109.90',
      inv_total_ht: '91.58',
      inv_tva: '18.32',
    });
    expect(d.invoice.inv_info).toContain('109,90 € TTC');
    expect(d.invoice.inv_info).toContain('Aucun ajustement');
    expect(d.lines).toHaveLength(3);
    expect(d.lines[2]).toMatchObject({
      invl_pg_name: 'Frais de port',
      invl_art_price_sell_ttc: '9.90',
      invl_art_price_sell_unit_ht: '8.25',
    });
  });

  it.each([
    [48, '145.80', '121.50', '24.30', '40.00'],
    [47.95, '145.70', '121.42', '24.28', '39.96'],
  ])(
    'référence 2 × %p + 39,90 + 9,90 : %s TTC, %s HT, %s TVA',
    (unit, ttc, ht, tva, unitHt) => {
      const d = buildInvoiceDraft({
        ...exampleOrder(unit),
        adjustments: [],
        paidSupplements: [],
        capturedCents: 0,
      });
      expect(d.invoice).toMatchObject({
        inv_total_ttc: ttc,
        inv_total_ht: ht,
        inv_tva: tva,
      });
      expect(d.lines.map((l) => l.invl_art_price_sell_unit_ht)).toEqual([
        unitHt,
        '33.25',
        '8.25',
      ]);
    },
  );

  it('réduction : ligne négative avec motif, total réduit, motif dans les mentions', () => {
    const d = buildInvoiceDraft({
      order,
      lines,
      adjustments: [
        {
          opa_kind: 'reduction',
          opa_amount_ttc_cents: 1500,
          opa_reason: 'Pièce équivalente moins chère',
        },
      ],
      paidSupplements: [],
      capturedCents: 9490,
    });
    const last = d.lines[2];
    expect(last.invl_pg_name).toBe('Réduction : Pièce équivalente moins chère');
    expect(last.invl_art_price_sell_ttc).toBe('-15.00');
    expect(d.invoice.inv_total_ttc).toBe('94.90');
    expect(d.expectedCaptureCents).toBe(9490);
    expect(d.invoice.inv_info).toContain(
      'réduction 15,00 € TTC — Pièce équivalente moins chère',
    );
  });

  it('supplément payé : ses lignes portent le motif, le total l’inclut', () => {
    const d = buildInvoiceDraft({
      order,
      lines,
      adjustments: [
        {
          opa_kind: 'supplement',
          opa_amount_ttc_cents: 1250,
          opa_reason: 'Référence plus chère',
          opa_supplement_ord_id: 'ORD-2',
        },
      ],
      paidSupplements: [
        {
          order: { ...order, ord_id: 'ORD-2', ord_total_ttc: '12.50' },
          lines: [
            {
              orl_id: 'ORD-2-L001',
              orl_pg_name: 'Supplément : Référence plus chère',
              orl_art_quantity: '1',
              orl_art_price_sell_unit_ttc: '12.50',
              orl_art_price_sell_ttc: '12.50',
            },
          ],
        },
      ],
      capturedCents: 10990,
    });
    expect(d.lines[2].invl_pg_name).toBe(
      'Supplément (commande ORD-2) : Référence plus chère',
    );
    expect(d.invoice.inv_total_ttc).toBe('122.40');
    expect(d.expectedCaptureCents).toBe(10990);
    expect(d.invoice.inv_info).toContain(
      'supplément 12,50 € TTC (commande ORD-2)',
    );
  });

  it.each([
    ['sans ligne', { lines: [] as BillingLineRow[] }],
    ['total ≠ lignes + port', { order: { ...order, ord_total_ttc: '110.00' } }],
    [
      'total de ligne ≠ prix unitaire × quantité',
      { lines: [{ ...lines[0], orl_art_quantity: '3' }, lines[1]] },
    ],
    ['pièces ≠ lignes', { order: { ...order, ord_amount_ttc: '99.00' } }],
    [
      'montant illisible',
      { lines: [{ ...lines[0], orl_art_price_sell_ttc: '60,00' }] },
    ],
  ])('refuse : %s', (_l, patch) => {
    expect(() =>
      buildInvoiceDraft({
        order,
        lines,
        adjustments: [],
        paidSupplements: [],
        capturedCents: 10990,
        ...patch,
      }),
    ).toThrow(BillingCalcError);
  });

  it('refuse un total facturé nul', () => {
    expect(() =>
      buildInvoiceDraft({
        order: {
          ...order,
          ord_amount_ttc: '10.00',
          ord_deposit_ttc: '0',
          ord_shipping_fee_ttc: '0',
          ord_total_ttc: '10.00',
        },
        lines: [
          {
            orl_id: 'L',
            orl_art_quantity: '1',
            orl_art_price_sell_unit_ttc: '10',
            orl_art_price_sell_ttc: '10',
          },
        ],
        adjustments: [
          {
            opa_kind: 'reduction',
            opa_amount_ttc_cents: 1000,
            opa_reason: 'x',
          },
        ],
        paidSupplements: [],
        capturedCents: 0,
      }),
    ).toThrow(BillingCalcError);
  });
});

describe('consigne et territoire', () => {
  it.each([
    ['sur la commande', { ...order, ord_deposit_ttc: '20.00' }, lines],
    [
      'sur une ligne',
      order,
      [{ ...lines[0], orl_art_deposit_ttc: '20.00' }, lines[1]],
    ],
  ])('refuse une consigne %s, message pour l’admin', (_l, o, l) => {
    expect(() =>
      buildInvoiceDraft({
        order: o,
        lines: l,
        adjustments: [],
        paidSupplements: [],
        capturedCents: 10990,
      }),
    ).toThrow(/consigne.*comptable/);
  });

  const address = {
    name: 'Camille Exemple',
    address: '1 rue du Modèle',
    addressLine2: '',
    zipCode: '75000',
    city: 'Ville-Exemple',
    country: 'France',
  };
  it.each([
    [true, '75000', 'France'],
    [true, '20000', 'France'],
    [false, '97400', 'France'],
    [false, '98800', 'France'],
    [false, '1000', 'Belgique'],
    [false, '75000', 'Belgique'],
    [false, '75000', ''],
    [false, '', 'France'],
  ])('France métropolitaine %p : %s %s', (expected, zipCode, country) => {
    expect(isMetropolitanFrance({ ...address, zipCode, country })).toBe(
      expected,
    );
  });
});

it('adresse figée : « FR » lu comme France, adresse incomplète refusée', () => {
  const s = {
    firstName: 'Camille',
    lastName: 'Exemple',
    address: '1 rue du Modèle',
    zipCode: '75 000',
    city: 'Ville-Exemple',
    country: 'FR',
  };
  expect(frozenAddress(s)).toMatchObject({
    name: 'Camille Exemple',
    zipCode: '75000',
    country: 'France',
  });
  expect(frozenAddress({ ...s, city: '' })).toBeNull();
  expect(frozenAddress(null)).toBeNull();
});

describe('buildCreditNoteDraft', () => {
  const setup = (unit = 48) => {
    const { doc, lines: issued } = exampleInvoice(unit);
    return {
      invoiceNumber: INVOICE_NUMBER,
      totals: {
        ttcCents: doc.ind_total_ttc_cents,
        htCents: doc.ind_total_ht_cents,
        tvaCents: doc.ind_tva_cents,
      },
      lines: issued,
      reason: 'pièce retournée',
    };
  };
  const line = (rank: number, quantity = 1) => ({
    lineId: `${INVOICE_NUMBER}-L00${rank}`,
    quantity,
  });
  const asPrevious = (d: ReturnType<typeof buildCreditNoteDraft>) => ({
    totals: {
      ttcCents: Math.round(Number(d.invoice.inv_total_ttc) * 100),
      htCents: Math.round(Number(d.invoice.inv_total_ht) * 100),
      tvaCents: Math.round(Number(d.invoice.inv_tva) * 100),
    },
    creditedLines: d.creditedLines,
  });

  it('avoir partiel de référence : -39,90 TTC, -33,25 HT, -6,65 TVA', () => {
    const d = buildCreditNoteDraft({
      ...setup(),
      previous: [],
      request: [line(2)],
    });
    expect(d.invoice).toMatchObject({
      inv_total_ttc: '-39.90',
      inv_total_ht: '-33.25',
      inv_tva: '-6.65',
    });
    expect(d.lines).toHaveLength(1);
    expect(d.lines[0]).toMatchObject({
      invl_art_ref: 'PF-0002',
      invl_art_quantity: '-1',
      invl_art_price_sell_unit_ttc: '39.90',
      invl_art_price_sell_ttc: '-39.90',
    });
    expect(d.settles).toBe(false);
  });

  it('avoir total : l’exact opposé de la facture, port compris', () => {
    const d = buildCreditNoteDraft({
      ...setup(47.95),
      previous: [],
      request: null,
    });
    expect(d.invoice).toMatchObject({
      inv_total_ttc: '-145.70',
      inv_total_ht: '-121.42',
      inv_tva: '-24.28',
    });
    expect(d.lines).toHaveLength(3);
    expect(d.settles).toBe(true);
  });

  it('avoirs successifs : le dernier solde le HT et la TVA au centime', () => {
    const input = setup(47.95);
    const previous: Array<ReturnType<typeof asPrevious>> = [];
    for (const request of [[line(1)], [line(1)], [line(2)], [line(3)]]) {
      previous.push(
        asPrevious(buildCreditNoteDraft({ ...input, previous, request })),
      );
    }
    const sum = (k: 'ttcCents' | 'htCents' | 'tvaCents') =>
      previous.reduce((s, p) => s + p.totals[k], input.totals[k]);
    expect([sum('ttcCents'), sum('htCents'), sum('tvaCents')]).toEqual([
      0, 0, 0,
    ]);
    // Arrondi seul, le dernier serait -8,25 : il absorbe l'écart des autres.
    expect(previous[3].totals).toEqual({
      ttcCents: -990,
      htCents: -825,
      tvaCents: -165,
    });
  });

  it('dernier avoir sur le port seul : l’écart d’arrondi reste sur le port', () => {
    // Trois lignes à 0,10 € : 0,30 TTC, 0,25 HT ; chaque ligne seule fait 0,08.
    const base = setup();
    const lines = base.lines.map((l) => ({
      ...l,
      invl_art_quantity: '1',
      invl_art_price_sell_unit_ttc: '0.10',
    }));
    const input = {
      ...base,
      lines,
      totals: { ttcCents: 30, htCents: 25, tvaCents: 5 },
    };
    const previous: Array<ReturnType<typeof asPrevious>> = [];
    for (const rank of [1, 2])
      previous.push(
        asPrevious(
          buildCreditNoteDraft({ ...input, previous, request: [line(rank)] }),
        ),
      );
    const last = buildCreditNoteDraft({
      ...input,
      previous,
      request: [line(3)],
    });
    expect(last.settles).toBe(true);
    expect(last.invoice).toMatchObject({
      inv_total_ht: '-0.09',
      inv_shipping_fee_ht: '-0.09',
      inv_amount_ht: '0.00',
      inv_amount_ttc: '0.00',
    });
  });

  it('avoir total après un partiel : seulement le reste', () => {
    const input = setup();
    const first = buildCreditNoteDraft({
      ...input,
      previous: [],
      request: [line(1)],
    });
    const rest = buildCreditNoteDraft({
      ...input,
      previous: [asPrevious(first)],
      request: null,
    });
    expect(rest.invoice.inv_total_ttc).toBe('-97.80');
    expect(rest.creditedLines).toEqual([line(1), line(2), line(3)]);
    expect(rest.settles).toBe(true);
  });

  it.each([
    ['quantité supérieure à la facture', [line(1, 3)]],
    ['ligne inconnue', [line(9)]],
    ['ligne citée deux fois', [line(2), line(2)]],
    ['aucune ligne', []],
  ])('refuse : %s', (_l, request) => {
    expect(() =>
      buildCreditNoteDraft({ ...setup(), previous: [], request }),
    ).toThrow(BillingCalcError);
  });

  it('refuse un avoir sur une facture déjà soldée', () => {
    const input = setup();
    const all = buildCreditNoteDraft({ ...input, previous: [], request: null });
    for (const request of [null, [line(2)]]) {
      expect(() =>
        buildCreditNoteDraft({
          ...input,
          previous: [asPrevious(all)],
          request,
        }),
      ).toThrow(BillingCalcError);
    }
  });
});

describe('PDF de la facture et de l’avoir', () => {
  const view = (d: ReturnType<typeof exampleInvoice>) =>
    buildDocumentView(d.doc, d.lines);
  const render = (d: ReturnType<typeof exampleInvoice>) =>
    // Espaces insécables ramenées à l'espace : mêmes octets, même longueur.
    renderBillingPdf(view(d)).toString('latin1').replace(/\xa0/g, ' ');
  const text = render(exampleInvoice());
  const credit = render(exampleCredit());

  it('est un PDF 1.4 terminé par %%EOF', () => {
    expect(text.startsWith('%PDF-1.4\n')).toBe(true);
    expect(text.trimEnd().endsWith('%%EOF')).toBe(true);
  });

  it('table xref : chaque décalage pointe sur « n 0 obj »', () => {
    const startxref = Number(/startxref\n(\d+)\n%%EOF/.exec(text)![1]);
    expect(text.slice(startxref, startxref + 4)).toBe('xref');
    const entries = text
      .slice(startxref)
      .split('\n')
      .filter((l) => / 00000 n $/.test(l))
      .map((l) => Number(l.slice(0, 10)));
    expect(entries.length).toBeGreaterThan(4);
    entries.forEach((offset, i) => {
      expect(text.slice(offset, offset + `${i + 1} 0 obj`.length)).toBe(
        `${i + 1} 0 obj`,
      );
    });
  });

  it('facture : numéro, montants, dates, adresses et vendeur', () => {
    for (const expected of [
      'Facture',
      INVOICE_NUMBER,
      '24/12/2026',
      '22/12/2026',
      '145,80 €',
      '121,50 €',
      '24,30 €',
      '48,00 €',
      '96,00 €',
      '39,90 €',
      '9,90 €',
      'Frais de port',
      '1 rue du Modèle',
      '2 rue du Colis',
    ]) {
      expect(text).toContain(pdfString(expected));
    }
    for (const l of sellerIdentity().lines)
      expect(text).toContain(pdfString(l));
    expect(text).toContain(pdfString('Escompte'));
  });

  it('avoir : numéro et date de la facture, montants négatifs, motif', () => {
    for (const expected of [
      'Avoir',
      CREDIT_NUMBER,
      INVOICE_NUMBER,
      '30/12/2026',
      '24/12/2026',
      '-39,90 €',
      '-33,25 €',
      '-6,65 €',
      'pièce retournée',
    ]) {
      expect(credit).toContain(pdfString(expected));
    }
  });

  it('vendeur : ni SIRET, ni APE, ni téléphone ; capital seulement configuré', () => {
    const all = sellerIdentity().lines.join('\n');
    expect(sellerIdentity().name).toBe('AUTO PIÈCES EQUIPEMENTS');
    expect(all).toContain('184 avenue Aristide Briand');
    expect(all).toContain('93320 Les Pavillons-sous-Bois');
    expect(all).toContain('820 499 994');
    expect(all).toContain('FR58820499994');
    expect(all).not.toMatch(/SIRET|APE|Tél|\+33|82049999400010/);
    expect(text).not.toContain('apital');
    expect(sellerIdentity('  ').capital).toBeNull();
    const { doc, lines: l } = exampleInvoice();
    const withCapital = renderBillingPdf(
      buildDocumentView(
        {
          ...doc,
          ind_snapshot: { ...doc.ind_snapshot, seller: sellerIdentity('1 €') },
        },
        l,
      ),
    ).toString('latin1');
    expect(withCapital).toContain(pdfString('Capital social : 1 €'));
  });

  it('encode €, apostrophe typographique et parenthèses', () => {
    expect(pdfString('€')).toBe('\x80');
    expect(pdfString('l’É')).toBe('l\x92\xc9');
    expect(pdfString('a(b)c\\')).toBe('a\\(b\\)c\\\\');
    expect(pdfString('日')).toBe('?');
    // Nom d'Europe centrale : lettre nue, pas de « ? » dans une adresse.
    expect(pdfString('Dvořák')).toBe('Dvor\xe1k');
  });

  it('largeurs Helvetica : alignement à droite exact', () => {
    // AFM : chiffre 556, virgule et espace 278, euro 556 (pour 1 000).
    expect(textWidth('145,80 €', 10, false)).toBeCloseTo(38.92, 2);
  });

  it('logo : généré depuis le logo du site', () => {
    const svg = readFileSync(join(__dirname, '../../..', INVOICE_LOGO.source));
    expect(createHash('sha256').update(svg).digest('hex')).toBe(
      INVOICE_LOGO.sourceSha256,
    );
  });

  it('pagine une longue facture sans perdre de ligne', () => {
    const { doc, lines: issued } = exampleInvoice();
    const long = renderBillingPdf(
      buildDocumentView(
        doc,
        Array.from({ length: 80 }, (_, i) => ({
          ...issued[0],
          invl_id: `${INVOICE_NUMBER}-L${i}`,
          invl_art_ref: `REF-${i}-FIN`,
        })),
      ),
    ).toString('latin1');
    expect(Number(/\/Count (\d+)/.exec(long)![1])).toBeGreaterThan(1);
    for (let i = 0; i < 80; i++) expect(long).toContain(`REF-${i}-FIN`);
  });
});

// Complément BM n° 2 (2026-11-18) : paiement annulé ou remboursé dans Paybox.
describe('paymentVoidOf', () => {
  it.each([
    [null],
    [undefined],
    [{ ocs_state: 'authorized' }],
    [{ ocs_state: 'captured' }],
  ])('aucune marque : %p', (row) => {
    expect(paymentVoidOf(row)).toBeNull();
  });

  it.each([
    ['cancelled', 'Paiement annulé'],
    ['refunded', 'Remboursée — ne pas expédier'],
  ])('%s ⇒ « %s », relevé et source rendus', (state, label) => {
    expect(
      paymentVoidOf({
        ocs_state: state,
        ocs_checked_at: '2026-11-18T12:00:00Z',
        ocs_source: 'manual',
      }),
    ).toEqual({
      state,
      label,
      checkedAt: '2026-11-18T12:00:00Z',
      source: 'manual',
    });
  });
});
