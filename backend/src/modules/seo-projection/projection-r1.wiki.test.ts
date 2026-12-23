/**
 * Corps éditorial R1 composé depuis la projection WIKI (mandat KR).
 * Fonctions pures : table de composition, contrat de bloc, mesure, texte affiché et contrôle des
 * sujets du socle (mandat ME).
 */
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import {
  R1_RENDER_CONTRACT,
  R1_WIKI_SOURCE_ROLES,
  R1_FACT_KEYS,
  checkR1Topics,
  composeR1WikiBody,
  displayedR1Sections,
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

/** Fiche composée du jeu d'exemples partagé avec le test du frontend. */
const DISPLAYED = JSON.parse(
  readFileSync(
    join(
      __dirname,
      '../../../../packages/seo-role-contracts/src/__fixtures__/r1-displayed-text.json',
    ),
    'utf8',
  ),
) as {
  blocks: ProjectionBlock[];
  html: string;
  displayed: Record<string, string>;
};

describe('displayedR1Sections — texte affiché après les filtres de R1', () => {
  it('rend le texte que la page affiche (jeu partagé avec le frontend)', () => {
    const body = composeR1WikiBody(DISPLAYED.blocks);

    expect(body.html).toBe(DISPLAYED.html);
    expect(Object.fromEntries(displayedR1Sections(body))).toEqual(
      DISPLAYED.displayed,
    );
  });

  it('ne compte pas une FAQ en prose : la page ne l’affiche pas', () => {
    const body = composeR1WikiBody([
      FUNCTION,
      CRITERIA,
      block('R3_CONSEILS', 'faq', 'Ne jamais rouler sans filtre.'),
    ]);

    expect(displayedR1Sections(body).get('R3_CONSEILS/faq')).toBe('');
  });
});

it('garde les noms des déclarations attendues du WIKI', () => {
  expect(R1_FACT_KEYS).toEqual({
    absentPrefix: 'r1_topic_absent:',
    precautionsReview: 'r1_precautions_avis_11',
    independentReview: 'r1_independent_review',
  });
});

describe('checkR1Topics — sujets du socle', () => {
  const REVIEW = {
    key: R1_FACT_KEYS.independentReview,
    value: `sha256:${'0'.repeat(64)}`,
  };
  const absent = (topic: string, value: unknown = 'Motif écrit et relu.') => ({
    key: `r1_topic_absent:${topic}`,
    value,
  });
  const PAGE = {
    compatibilite: ['Sélecteur de véhicule'],
    marques: ['BOSCH'],
    prix: ['De 5,90 € à 24,50 €'],
  };
  const check = (
    over: {
      blocks?: ProjectionBlock[];
      servedHtml?: string;
      pageAnswers?: Record<string, readonly string[]>;
      facts?: unknown[];
    } = {},
  ) =>
    checkR1Topics({
      body: composeR1WikiBody(over.blocks ?? COMPLETE),
      servedHtml: over.servedHtml ?? '<p>Ancien texte.</p>',
      pageAnswers: over.pageAnswers ?? PAGE,
      facts: over.facts ?? [REVIEW, absent('precautions')],
    });
  const states = (result: ReturnType<typeof checkR1Topics>) =>
    Object.fromEntries(result.topics.map((t) => [t.id, t.state]));

  it('accepte une fiche complète et dit qui répond à chaque sujet', () => {
    const result = check();

    expect(result.refusal).toBeNull();
    expect(states(result)).toEqual({
      compatibilite: 'page',
      prix: 'page',
      types: 'fiche',
      marques: 'page',
      precautions: 'absent_with_reason',
    });
  });

  it('refuse le prix absent, même avec un motif', () => {
    const result = check({
      pageAnswers: { ...PAGE, prix: [] },
      facts: [REVIEW, absent('precautions'), absent('prix')],
    });

    expect(result.refusal).toBe('TOPIC_UNANSWERED');
    expect(result.unanswered.map((t) => t.label)).toEqual(['Prix']);
  });

  it.each([
    ['le prix varie, dans la fiche', 'Le prix varie selon la marque.', []],
    ['le prix varie, sur la page', 'Comparer.', ['Le prix varie.']],
    ['un montant sans le mot prix', 'Une réparation à 500 €.', []],
  ])('refuse un prix sans réponse : %s', (_cas, criteria, prix) => {
    const result = check({
      blocks: [
        FUNCTION,
        VARIANTS,
        block('R6_GUIDE_ACHAT', 'selection_criteria', criteria),
      ],
      pageAnswers: { ...PAGE, prix },
    });

    expect(states(result).prix).toBe('unanswered');
  });

  it('accepte un prix chiffré dans le texte affiché de la fiche', () => {
    const result = check({
      blocks: [
        FUNCTION,
        VARIANTS,
        CRITERIA,
        block('R6_GUIDE_ACHAT', 'quality_tiers', 'Le prix va de 5 à 30 €.'),
      ],
      pageAnswers: { ...PAGE, prix: [] },
    });

    expect(states(result).prix).toBe('fiche');
  });

  it('refuse un autre sujet absent sans motif, l’accepte avec un motif', () => {
    const blocks = [FUNCTION, CRITERIA];

    expect(check({ blocks })).toMatchObject({
      refusal: 'TOPIC_UNANSWERED',
      unanswered: [{ id: 'types' }],
    });
    expect(
      check({
        blocks,
        facts: [REVIEW, absent('precautions'), absent('types')],
      }).refusal,
    ).toBeNull();
  });

  it.each(['', '   ', null, 12, true])('refuse le motif vide : %p', (value) => {
    const result = check({
      blocks: [FUNCTION, CRITERIA],
      facts: [REVIEW, absent('precautions'), absent('types', value)],
    });

    expect(states(result).types).toBe('unanswered');
  });

  it.each([[[]], [['', '  ']]])(
    'refuse un sujet confié à un bloc de page vide : %p',
    (marques) => {
      const result = check({ pageAnswers: { ...PAGE, marques } });

      expect(result.refusal).toBe('TOPIC_UNANSWERED');
      expect(result.unanswered.map((t) => t.id)).toEqual(['marques']);
    },
  );

  it('compte une précaution affichée par la fiche', () => {
    const result = check({
      blocks: [
        ...COMPLETE.slice(0, 2),
        block(
          'R6_GUIDE_ACHAT',
          'selection_criteria',
          'Ne jamais monter un filtre prévu pour un autre moteur.',
        ),
      ],
      facts: [REVIEW],
    });

    expect(states(result).precautions).toBe('fiche');
  });

  it.each([
    'L’eau pourrait endommager les injecteurs.',
    'Le filtre usagé va avec les déchets dangereux.',
    'Le risque d’usure augmente.',
  ])('ne prend pas une description pour une précaution : %s', (text) => {
    const result = check({
      blocks: [
        FUNCTION,
        VARIANTS,
        block('R6_GUIDE_ACHAT', 'selection_criteria', text),
      ],
      facts: [REVIEW],
    });

    expect(result.unanswered.map((t) => t.id)).toEqual(['precautions']);
  });

  it.each([
    'Le témoin reste allumé ; il faut alors couper le moteur immédiatement.',
    'Il faut rouler très prudemment jusqu’à l’atelier.',
    'Ne jamais réutiliser un filtre déposé.',
  ])('prend une consigne pour une précaution : %s', (text) => {
    const result = check({
      blocks: [
        FUNCTION,
        VARIANTS,
        block('R6_GUIDE_ACHAT', 'selection_criteria', text),
      ],
      facts: [REVIEW],
    });

    expect(result.unanswered).toEqual([]);
  });

  it('signale une précaution servie qui disparaît, même avec un motif', () => {
    const servedHtml =
      '<ul><li>Dans tous les cas, <strong>ne jamais</strong> monter un filtre diesel sur un moteur essence.</li></ul><p>Texte neutre.</p>';
    const lost =
      'Dans tous les cas, ne jamais monter un filtre diesel sur un moteur essence.';

    expect(check({ servedHtml })).toMatchObject({
      refusal: 'PRECAUTION_LOST',
      lostPrecautions: [lost],
    });
    // Reprise mot pour mot : rien n'est perdu.
    expect(
      check({
        servedHtml,
        blocks: [
          FUNCTION,
          VARIANTS,
          block('R6_GUIDE_ACHAT', 'selection_criteria', lost),
        ],
      }).lostPrecautions,
    ).toEqual([]);
    // L'avis écrit du 11 lève le refus ; le signalement reste.
    const cleared = check({
      servedHtml,
      facts: [
        REVIEW,
        absent('precautions'),
        {
          key: R1_FACT_KEYS.precautionsReview,
          value: 'Avis du 11 : reprise en R3.',
        },
      ],
    });
    expect(cleared.refusal).toBeNull();
    expect(cleared.lostPrecautions).toEqual([lost]);
  });

  it.each([undefined, '', 'oui', true, 'sha256:abc'])(
    'refuse une relecture non prouvée : %p',
    (value) => {
      const result = check({
        facts: [
          absent('precautions'),
          { key: R1_FACT_KEYS.independentReview, value },
        ],
      });

      expect(result.refusal).toBe('REVIEW_NOT_PROVEN');
    },
  );
});
