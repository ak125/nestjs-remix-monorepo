/**
 * Présentation des slots projetés R3 (ADR-106 D6 + D8) — pure, sans I/O.
 *
 * Les slots d'entrée sont produits par le VRAI mapper : la présentation est testée sur la forme
 * que la décision lui transmet réellement, jamais sur un DTO fabriqué à la main.
 */
import {
  mapR3Projection,
  R3_MAPPER_ROLE,
  R3_REFERENCE_ROLE,
  R3_RENDER_CONTRACT,
} from '@modules/seo-projection/projection-r3.mapper';
import type { ProjectionEnvelope } from '@modules/seo-projection/seo-projection-reader.service';
import {
  presentR3Projection,
  R3_PROJECTED_SECTION_TITLES,
} from './projection-r3-section-presenter';

function r3(
  section: string,
  content_md: string,
  source_ids = ['web:ev-1'],
  role: string = R3_MAPPER_ROLE,
) {
  return {
    role,
    content: {
      content_md,
      source_ids,
      truth_level: 'sourced',
      section,
      usefulness_target: null,
    },
  };
}

function slotsOf(blocks: unknown[]) {
  const envelope: ProjectionEnvelope = {
    entity_id: 'gamme:filtre-a-huile',
    entity_type: 'gamme',
    slug: 'filtre-a-huile',
    facts: [],
    blocks: blocks as ProjectionEnvelope['blocks'],
  };
  const result = mapR3Projection(envelope);
  expect(result.ready).toBe(true);
  return result.slots;
}

const TIER_M = [
  r3('function', 'Le filtre retient les impuretés.', ['raw:web/a.md']),
  r3('maintenance_interval', 'Remplacer à chaque vidange.'),
  r3('failure_symptoms', 'Témoin de pression allumé.'),
];

const ALL_SECTIONS = [
  ...TIER_M,
  r3('removal_procedure', '1. Vidanger.\n2. Dévisser le filtre.'),
  r3('installation_procedure', '1. Huiler le joint.\n2. Visser à la main.'),
  r3('post_install_checks', '- Absence de fuite\n- Niveau correct'),
  r3('faq', 'Quand changer ? À chaque vidange.'),
  r3('safety_warnings', 'Huile **chaude** : risque de brûlure.'),
  r3('replacement_guidance', 'non projetée en v1'),
  r3('before_replacement', 'À réunir :\n- Clé à filtre\n- Joint neuf'),
  r3('common_mistakes', '- **Joint sec** : fuite → huiler le joint'),
  r3(
    'related',
    "Pièces de la même famille d'entretien : filtre-a-air, huile-moteur.",
    ['db:pieces_gamme'],
    R3_REFERENCE_ROLE,
  ),
];

describe('presentR3Projection — titres fixes (D8)', () => {
  it('chaque section qu’un composant de la table peut alimenter a un titre fixe', () => {
    const componentSlots = Object.values(R3_RENDER_CONTRACT).flatMap((e) =>
      e.kind === 'component' ? [e.slot] : [],
    );
    expect(Object.keys(R3_PROJECTED_SECTION_TITLES).sort()).toEqual(
      [...new Set(componentSlots)].sort(),
    );
  });

  it('la table des titres est figée (toute modification passe par ADR-106 D8)', () => {
    expect(R3_PROJECTED_SECTION_TITLES).toEqual({
      S1: 'Rôle de la pièce',
      S2: 'Quand prévoir le remplacement',
      S2_DIAG: 'Reconnaître les symptômes',
      S3: 'Vérifier la pièce avant le remontage',
      S4_DEPOSE: 'Démontage',
      S4_REPOSE: 'Remontage',
      S6: 'Vérifications après remontage',
      S5: 'Erreurs à éviter',
      S_GARAGE: "Quand confier l'intervention à un professionnel",
      S7: "Pièces de la même famille d'entretien",
      S8: 'Questions fréquentes',
    });
  });

  it('ancre = slug du titre fixe', () => {
    const { s1Sections, bodySections } = presentR3Projection(
      slotsOf(ALL_SECTIONS),
    );
    expect([...s1Sections, ...bodySections].map((s) => s.anchor)).toEqual([
      'role-de-la-piece',
      'avant-de-remplacer',
      'quand-prevoir-le-remplacement',
      'demontage',
      'remontage',
      'verifications-apres-remontage',
      'erreurs-a-eviter',
      'reconnaitre-les-symptomes',
      'pieces-de-la-meme-famille-d-entretien',
      'questions-frequentes',
    ]);
  });
});

describe('presentR3Projection — structure servie', () => {
  it('tier M seul : S1 en tête de page, S2 et S2_DIAG dans le corps', () => {
    const { s1Sections, bodySections } = presentR3Projection(slotsOf(TIER_M));
    expect(s1Sections).toEqual([
      {
        sectionType: 'S1',
        title: 'Rôle de la pièce',
        anchor: 'role-de-la-piece',
        order: 0,
        html: '<p>Le filtre retient les impuretés.</p>',
        sources: [],
        qualityScore: null,
      },
    ]);
    expect(bodySections.map((s) => s.sectionType)).toEqual(['S2', 'S2_DIAG']);
  });

  it('intervalle en S2, symptômes en S2_DIAG, chacun une seule fois', () => {
    const { bodySections } = presentR3Projection(slotsOf(TIER_M));
    expect(bodySections.map((s) => s.html)).toEqual([
      '<p>Remplacer à chaque vidange.</p>',
      '<p>Témoin de pression allumé.</p>',
    ]);
  });

  it('préparation : sa propre section S1, après le rôle, avec sa liste', () => {
    const { s1Sections } = presentR3Projection(slotsOf(ALL_SECTIONS));
    expect(s1Sections.map((s) => [s.title, s.html])).toEqual([
      ['Rôle de la pièce', '<p>Le filtre retient les impuretés.</p>'],
      [
        'Avant de remplacer',
        '<p>À réunir :</p><ul><li>Clé à filtre</li><li>Joint neuf</li></ul>',
      ],
    ]);
  });

  it('erreurs : une ligne « erreur : risque → bon geste » par puce', () => {
    const { bodySections } = presentR3Projection(slotsOf(ALL_SECTIONS));
    expect(bodySections.find((s) => s.sectionType === 'S5')?.html).toBe(
      '<ul><li><strong>Joint sec</strong> : fuite → huiler le joint</li></ul>',
    );
  });

  it('blocs 4 et 9 : S3 avant la dépose, S_GARAGE après les erreurs', () => {
    const { bodySections } = presentR3Projection(
      slotsOf([
        ...ALL_SECTIONS,
        r3('pre_install_checks', '- Joint identique'),
        r3('professional_help', '- Filtre bloqué'),
      ]),
    );
    expect(bodySections.map((s) => s.sectionType)).toEqual([
      'S2',
      'S3',
      'S4_DEPOSE',
      'S4_REPOSE',
      'S6',
      'S5',
      'S_GARAGE',
      'S2_DIAG',
      'S7',
      'S8',
    ]);
  });

  it('pièces liées : un lien par alias, sans libellé inventé', () => {
    const { bodySections } = presentR3Projection(slotsOf(ALL_SECTIONS));
    expect(bodySections.find((s) => s.sectionType === 'S7')?.html).toBe(
      '<ul><li><a href="/pieces/filtre-a-air"></a></li><li><a href="/pieces/huile-moteur"></a></li></ul>',
    );
  });

  it.each([
    ['avec préparation', [r3('before_replacement', 'Préparer.')], 1],
    ['sans préparation', [], 0],
  ])(
    'alerte sans procédure, %s : encadré en tête de la dernière section S1',
    (_, extra, index) => {
      const { s1Sections } = presentR3Projection(
        slotsOf([...TIER_M, ...extra, r3('safety_warnings', 'Huile chaude.')]),
      );
      expect(s1Sections).toHaveLength(index + 1);
      expect(s1Sections[index].html).toMatch(
        /^<blockquote><p>Huile chaude\.<\/p><\/blockquote><p>/,
      );
      expect(s1Sections.filter((s) => s.html.includes('blockquote'))).toEqual([
        s1Sections[index],
      ]);
    },
  );

  it('toutes les sections : ordre CANONICAL_ORDER de la page, order = rang dans le groupe', () => {
    const { s1Sections, bodySections } = presentR3Projection(
      slotsOf(ALL_SECTIONS),
    );
    expect(s1Sections.map((s) => s.order)).toEqual([0, 1]);
    expect(bodySections.map((s) => [s.sectionType, s.order])).toEqual([
      ['S2', 0],
      ['S4_DEPOSE', 1],
      ['S4_REPOSE', 2],
      ['S6', 3],
      ['S5', 4],
      ['S2_DIAG', 5],
      ['S7', 6],
      ['S8', 7],
    ]);
  });

  it('chaque slot émis par le mapper est présenté (aucun slot sans titre)', () => {
    const slots = slotsOf(ALL_SECTIONS);
    const { s1Sections, bodySections } = presentR3Projection(slots);
    const served = [...s1Sections, ...bodySections].map((s) => s.sectionType);
    expect([...new Set(served)].sort()).toEqual(Object.keys(slots).sort());
  });

  it('encadré de sécurité : en <blockquote>, avant la procédure de son hôte (D4)', () => {
    const { bodySections } = presentR3Projection(slotsOf(ALL_SECTIONS));
    const depose = bodySections.find((s) => s.sectionType === 'S4_DEPOSE');
    expect(depose?.html).toBe(
      '<blockquote><p>Huile <strong>chaude</strong> : risque de brûlure.</p></blockquote>' +
        '<ol><li>Vidanger.</li><li>Dévisser le filtre.</li></ol>',
    );
    const repose = bodySections.find((s) => s.sectionType === 'S4_REPOSE');
    expect(repose?.html).not.toContain('<blockquote>');
  });

  it('provenance jamais affichée : sources vides même si le bloc cite du RAW', () => {
    const { s1Sections } = presentR3Projection(slotsOf(TIER_M));
    expect(s1Sections[0].sources).toEqual([]);
    expect(s1Sections[0].html).not.toContain('raw:');
  });

  it('une prose reste une prose : aucune liste déduite (D6)', () => {
    const { bodySections } = presentR3Projection(
      slotsOf([...TIER_M, r3('faq', 'Quand ? À la vidange. Combien ? 15 €.')]),
    );
    const faq = bodySections.find((s) => s.sectionType === 'S8');
    expect(faq?.html).toBe('<p>Quand ? À la vidange. Combien ? 15 €.</p>');
  });

  it('HTML brut du WIKI échappé, jamais servi', () => {
    const { s1Sections } = presentR3Projection(
      slotsOf([r3('function', 'Rôle <script>x</script>'), ...TIER_M.slice(1)]),
    );
    expect(s1Sections[0].html).toBe(
      '<p>Rôle &lt;script&gt;x&lt;/script&gt;</p>',
    );
  });

  it('déterministe : mêmes slots → mêmes sections', () => {
    const slots = slotsOf(ALL_SECTIONS);
    expect(presentR3Projection(slots)).toEqual(presentR3Projection(slots));
  });

  it('montages : une section par montage sourcé, puis encart et liste ; texte échappé', () => {
    const b = r3('installation_procedure', 'ignoré');
    const { bodySections } = presentR3Projection(
      slotsOf([
        ...TIER_M,
        {
          ...b,
          content: {
            ...b.content,
            mountings: [
              {
                name: 'Vissé <b>',
                hint: 'Un "bloc"',
                content_md: '1. Huiler.',
                source_ids: ['web:ev-1'],
              },
            ],
            warning_md: 'Attention.',
            checklist_md: '- Joint',
          },
        },
      ]),
    );
    expect(bodySections.find((s) => s.sectionType === 'S4_REPOSE')?.html).toBe(
      '<section data-mounting data-hint="Un &quot;bloc&quot;"><h3>Vissé &lt;b&gt;</h3><ol><li>Huiler.</li></ol></section>' +
        '<aside><p>Attention.</p></aside>' +
        '<section data-checklist><ul><li>Joint</li></ul></section>',
    );
  });
});
