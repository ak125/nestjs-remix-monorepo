/**
 * Corps éditorial R1 composé depuis la projection WIKI (mandat KR).
 * Fonctions pures : table de composition, contrat de bloc, mesure et règle de repli.
 */
import {
  R1_MIN_WIKI_TO_SERVED_RATIO,
  R1_RENDER_CONTRACT,
  R1_WIKI_SOURCE_ROLES,
  compareR1WikiToServed,
  composeR1WikiBody,
  measureR1ServedBody,
} from './projection-r1.wiki';
import type { ProjectionBlock } from './seo-projection-reader.service';

function block(
  role: string,
  section: string,
  content_md: string,
  extra: Record<string, unknown> = {},
): ProjectionBlock {
  return {
    role,
    content: {
      content_md,
      source_ids: ['web:preuve-a'],
      truth_level: 'sourced',
      section,
      ...extra,
    },
  } as ProjectionBlock;
}

const FUNCTION = block(
  'R3_CONSEILS',
  'function',
  'Le filtre retient les **impuretés**.',
);
const VARIANTS = block('R4_REFERENCE', 'variants', '- vissable\n- cartouche');
const CRITERIA = block(
  'R6_GUIDE_ACHAT',
  'selection_criteria',
  'Comparer le diamètre et le filetage.',
);
const TIERS = block(
  'R6_GUIDE_ACHAT',
  'quality_tiers',
  'Trois niveaux de gamme.',
);
const FAQ = block(
  'R3_CONSEILS',
  'faq',
  '## Quel filtre choisir ?\n\nCelui de la référence constructeur.\n\n## Quand le changer ?\n\nÀ chaque vidange.',
);
const COMPLETE = [FUNCTION, VARIANTS, CRITERIA, TIERS, FAQ];

describe('table de composition R1', () => {
  it('ne connaît que cinq sections, portées par trois rôles existants', () => {
    expect(R1_RENDER_CONTRACT.map((e) => `${e.role}/${e.section}`)).toEqual([
      'R3_CONSEILS/function',
      'R4_REFERENCE/variants',
      'R6_GUIDE_ACHAT/selection_criteria',
      'R6_GUIDE_ACHAT/quality_tiers',
      'R3_CONSEILS/faq',
    ]);
    expect(R1_WIKI_SOURCE_ROLES).toEqual([
      'R3_CONSEILS',
      'R4_REFERENCE',
      'R6_GUIDE_ACHAT',
    ]);
  });
});

describe('composeR1WikiBody', () => {
  it("compose les sections dans l'ordre de la table, quel que soit l'ordre des blocs", () => {
    const direct = composeR1WikiBody(COMPLETE);
    const inverse = composeR1WikiBody([...COMPLETE].reverse());

    expect(direct.ready).toBe(true);
    expect(direct.sections.map((s) => s.heading)).toEqual([
      'Rôle',
      'Variantes',
      'Critères de choix',
      'Niveaux de qualité',
      'Questions fréquentes',
    ]);
    expect(inverse.html).toBe(direct.html);
    expect(direct.invalid).toEqual([]);
  });

  it('rend le contenu du bloc sans le réécrire, sous un intertitre de section', () => {
    const body = composeR1WikiBody(COMPLETE);

    expect(body.html).toContain(
      '<h2>Rôle</h2>\n<p>Le filtre retient les <strong>impuretés</strong>.</p>',
    );
    expect(body.html).toContain(
      '<h2>Variantes</h2>\n<ul><li>vissable</li><li>cartouche</li></ul>',
    );
    expect(body.sections[0].source_ids).toEqual(['web:preuve-a']);
    expect(body.sections[0].truth_level).toBe('sourced');
  });

  it('échappe le HTML écrit dans une fiche', () => {
    const body = composeR1WikiBody([
      block('R3_CONSEILS', 'function', 'Avant <script>alert(1)</script> après'),
      CRITERIA,
    ]);

    expect(body.html).not.toContain('<script>');
    expect(body.html).toContain('&lt;script&gt;');
  });

  it('laisse de côté les sections hors table et les autres rôles, et les compte', () => {
    const body = composeR1WikiBody([
      ...COMPLETE,
      block('R3_CONSEILS', 'failure_symptoms', 'Voyant allumé.'),
      block('R3_CONSEILS', 'maintenance_interval', 'Tous les 15 000 km.'),
      block('R4_REFERENCE', 'function', 'Même nom de section, autre rôle.'),
      block('R8_VEHICLE', 'function', 'Autre rôle.'),
    ]);

    expect(body.ready).toBe(true);
    expect(body.html).not.toContain('Voyant allumé');
    expect(body.html).not.toContain('15 000 km');
    expect(body.html).not.toContain('autre rôle');
    expect(body.unmapped).toEqual([
      'R3_CONSEILS/failure_symptoms',
      'R3_CONSEILS/maintenance_interval',
      'R4_REFERENCE/function',
    ]);
    expect(body.ignoredOtherRoles).toBe(1);
  });

  it('refuse un bloc sans source : aucune section rendue pour lui, corps non prêt', () => {
    const body = composeR1WikiBody([
      block('R3_CONSEILS', 'function', 'Texte sans preuve.', {
        source_ids: [],
      }),
      CRITERIA,
    ]);

    expect(body.ready).toBe(false);
    expect(body.html).not.toContain('Texte sans preuve');
    expect(body.invalid.map((i) => i.kind)).toEqual([
      'block_contract_invalid',
      'required_section_missing',
    ]);
    expect(body.invalid[0].detail).toContain('source_ids');
  });

  it('refuse deux blocs pour la même section', () => {
    const body = composeR1WikiBody([
      ...COMPLETE,
      block('R4_REFERENCE', 'variants', 'Second bloc variantes.'),
    ]);

    expect(body.ready).toBe(false);
    expect(body.html).not.toContain('Second bloc variantes');
    expect(body.html).not.toContain('<h2>Variantes</h2>');
    expect(body.invalid).toEqual([
      expect.objectContaining({
        kind: 'slot_collision',
        role: 'R4_REFERENCE',
        section: 'variants',
      }),
    ]);
  });

  it('signale une section obligatoire absente', () => {
    const body = composeR1WikiBody([FUNCTION, VARIANTS, TIERS]);

    expect(body.ready).toBe(false);
    expect(body.invalid).toEqual([
      expect.objectContaining({
        kind: 'required_section_missing',
        role: 'R6_GUIDE_ACHAT',
        section: 'selection_criteria',
      }),
    ]);
  });

  it("n'est jamais prêt sans bloc", () => {
    const body = composeR1WikiBody([]);

    expect(body.ready).toBe(false);
    expect(body.html).toBe('');
    expect(body.textChars).toBe(0);
  });

  it('mesure le texte des blocs, sans les intertitres ajoutés', () => {
    const body = composeR1WikiBody([
      block('R3_CONSEILS', 'function', 'abcde'),
      block('R6_GUIDE_ACHAT', 'selection_criteria', 'fgh **ij**'),
    ]);

    // « abcde » (5) + « fgh ij » (6) ; « Rôle » et « Critères de choix » ne comptent pas.
    expect(body.textChars).toBe(11);
  });

  it('compte les questions écrites en intertitres dans la FAQ, pas une prose', () => {
    expect(composeR1WikiBody(COMPLETE).faqQuestions).toBe(2);

    const prose = composeR1WikiBody([
      FUNCTION,
      CRITERIA,
      block(
        'R3_CONSEILS',
        'faq',
        'Quel filtre choisir ? Celui de la référence.',
      ),
    ]);
    expect(prose.faqQuestions).toBe(0);
  });
});

describe('measureR1ServedBody', () => {
  const served =
    '<h2>Filtre à huile : rôle</h2>\n<p>Texte   du&nbsp;rôle.</p>' +
    '<h2>Types</h2><h3>Vissable</h3><p>abc</p>' +
    '<h2>Questions fréquentes sur le filtre à huile</h2>' +
    '<details><summary>Q1 ?</summary><p>R1</p></details>' +
    '<details><summary>Q2 ?</summary><p>R2</p></details>';

  it('compte le texte visible : balises retirées, espaces réduits, une entité = un caractère', () => {
    expect(measureR1ServedBody('<p>ab   cd&nbsp;e &amp; f</p>').textChars).toBe(
      'ab cd_e _ f'.length,
    );
    expect(measureR1ServedBody('').textChars).toBe(0);
  });

  it('compte les questions de la section FAQ seulement', () => {
    expect(measureR1ServedBody(served).faqQuestions).toBe(2);
    expect(
      measureR1ServedBody('<h2>Types</h2><h3>Vissable</h3><p>abc</p>')
        .faqQuestions,
    ).toBe(0);
  });

  it('compte aussi une FAQ écrite en intertitres', () => {
    expect(
      measureR1ServedBody(
        '<h2>FAQ</h2><h3>Q1 ?</h3><p>R1</p><h3>Q2 ?</h3><p>R2</p>',
      ).faqQuestions,
    ).toBe(2);
  });
});

describe('compareR1WikiToServed — règle chiffrée de repli', () => {
  it('fixe le seuil à une fiche au moins aussi longue que le corps servi', () => {
    expect(R1_MIN_WIKI_TO_SERVED_RATIO).toBe(1);
  });

  it("replie sur le cas d'octobre : 1 381 caractères contre 9 128", () => {
    expect(
      compareR1WikiToServed(
        { textChars: 1381, faqQuestions: 6 },
        { textChars: 9128, faqQuestions: 6 },
      ),
    ).toBe('POORER_THAN_SERVED');
  });

  it('accepte une fiche aussi longue qui garde toutes les questions', () => {
    expect(
      compareR1WikiToServed(
        { textChars: 9128, faqQuestions: 6 },
        { textChars: 9128, faqQuestions: 6 },
      ),
    ).toBeNull();
  });

  it('replie quand la FAQ perd des questions, même avec un texte plus long', () => {
    expect(
      compareR1WikiToServed(
        { textChars: 12000, faqQuestions: 5 },
        { textChars: 9128, faqQuestions: 6 },
      ),
    ).toBe('FAQ_NOT_PRESERVED');
  });

  it('replie sur les tailles relevées le 22 déc. 2026 pour filtre-a-huile', () => {
    // Export WIKI 70df34d : function 195, variants 397, selection_criteria 368,
    // quality_tiers 256, faq 513 (prose) ; corps servi en DEV : 7 571 caractères, 6 questions.
    const body = composeR1WikiBody([
      block('R3_CONSEILS', 'function', 'a'.repeat(195)),
      block('R4_REFERENCE', 'variants', 'b'.repeat(397)),
      block('R6_GUIDE_ACHAT', 'selection_criteria', 'c'.repeat(368)),
      block('R6_GUIDE_ACHAT', 'quality_tiers', 'd'.repeat(256)),
      block('R3_CONSEILS', 'faq', 'e'.repeat(513)),
    ]);

    expect(body.ready).toBe(true);
    expect(body.textChars).toBe(1729);
    expect(
      compareR1WikiToServed(body, { textChars: 7571, faqQuestions: 6 }),
    ).toBe('POORER_THAN_SERVED');
  });
});
