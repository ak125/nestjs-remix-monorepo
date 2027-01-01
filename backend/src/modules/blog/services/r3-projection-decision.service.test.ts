/**
 * Tests P2-R3-D — chaîne de décision DARK du consumer R3.
 *
 * Prouve l'ORDRE imposé (entityKey → master flag → allowlist rôle+entité → reader → mapper →
 * ready → projectionStatus) et surtout l'invariant : master flag OFF **ou** paire non allowlistée
 * ⇒ **0 appel RPC**. Les flags sont OFF par défaut → tout le monde reste sur le legacy.
 */
import { Logger } from '@nestjs/common';
import { Test, type TestingModule } from '@nestjs/testing';
import { FeatureFlagsService } from '@config/feature-flags.service';
import { PACK_DEFINITIONS } from '@config/conseil-pack.constants';
import { SeoProjectionReaderService } from '@modules/seo-projection/seo-projection-reader.service';
import type { ProjectionEnvelope } from '@modules/seo-projection/seo-projection-reader.service';
import {
  R3_RENDER_CONTRACT_VERSION,
  type R3InvalidEntry,
} from '@modules/seo-projection/projection-r3.mapper';
import {
  classifyMapperFallback,
  R3ProjectionDecisionService,
  R3_PROJECTION_ROLE,
} from './r3-projection-decision.service';

const PILOT_ALIAS = 'filtre-a-huile';
const PILOT_ENTITY_KEY = `gamme:${PILOT_ALIAS}`;
const PILOT_TOKEN = `${R3_PROJECTION_ROLE}@${PILOT_ENTITY_KEY}`;

/** Bloc R3 conforme au contrat d'export (exports-seo.schema.json v1.1.0). */
function r3Block(
  section: string,
  content_md: string,
  source_ids: string[] = ['db:pieces_gamme'],
  truth_level = 'db_owned',
) {
  return {
    role: R3_PROJECTION_ROLE,
    content: {
      content_md,
      source_ids,
      truth_level,
      section,
      usefulness_target: null,
    },
  };
}

/** Sections WIKI obligatoires (tier M ADR-086) → S1 + S2 sous le contrat de rendu ADR-106. */
const TIER_M_SECTIONS = [
  'function',
  'maintenance_interval',
  'failure_symptoms',
];

/** Enveloppe prête à servir sous ADR-106 : les trois sections obligatoires du WIKI. */
function completeEnvelope(): ProjectionEnvelope {
  return {
    entity_id: PILOT_ENTITY_KEY,
    entity_type: 'gamme',
    slug: PILOT_ALIAS,
    facts: [{ key: 'pg_id', value: 7 }],
    blocks: TIER_M_SECTIONS.map((s) =>
      r3Block(s, `# ${s}\n\nContenu **verbatim** de ${s}.`),
    ) as ProjectionEnvelope['blocks'],
  };
}

describe('R3ProjectionDecisionService (P2-R3-D, dark)', () => {
  let service: R3ProjectionDecisionService;
  let reader: { readActiveProjection: jest.Mock };
  let flags: {
    seoProjectionReadV1: boolean;
    seoProjectionReadCanary: string[];
  };

  beforeEach(async () => {
    reader = { readActiveProjection: jest.fn() };
    flags = { seoProjectionReadV1: false, seoProjectionReadCanary: [] };

    const moduleRef: TestingModule = await Test.createTestingModule({
      providers: [
        R3ProjectionDecisionService,
        { provide: SeoProjectionReaderService, useValue: reader },
        { provide: FeatureFlagsService, useValue: flags },
      ],
    }).compile();

    service = moduleRef.get(R3ProjectionDecisionService);
  });

  // ── 1. Master flag ────────────────────────────────────────────────────────

  it('flag OFF (défaut) → legacy + MASTER_OFF, sans AUCUN appel RPC', async () => {
    const decision = await service.decide(PILOT_ALIAS, [], 7);

    expect(decision.projectionStatus).toBe('FALLBACK');
    expect(decision.servedBodySource).toBe('legacy');
    expect(decision.fallbackReason).toBe('MASTER_OFF');
    expect(reader.readActiveProjection).not.toHaveBeenCalled();
  });

  it('flag OFF alors même que la paire est allowlistée → MASTER_OFF, 0 RPC (le master prime)', async () => {
    flags.seoProjectionReadCanary = [PILOT_TOKEN];

    const decision = await service.decide(PILOT_ALIAS, [], 7);

    expect(decision.fallbackReason).toBe('MASTER_OFF');
    expect(reader.readActiveProjection).not.toHaveBeenCalled();
  });

  // ── 2. Allowlist rôle + entité ────────────────────────────────────────────

  it('flag ON + allowlist vide → legacy + NOT_ALLOWLISTED, 0 RPC', async () => {
    flags.seoProjectionReadV1 = true;

    const decision = await service.decide(PILOT_ALIAS, [], 7);

    expect(decision.projectionStatus).toBe('FALLBACK');
    expect(decision.servedBodySource).toBe('legacy');
    expect(decision.fallbackReason).toBe('NOT_ALLOWLISTED');
    expect(reader.readActiveProjection).not.toHaveBeenCalled();
  });

  it('flag ON + autre ENTITÉ allowlistée → NOT_ALLOWLISTED, 0 RPC', async () => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [
      `${R3_PROJECTION_ROLE}@gamme:plaquette-de-frein`,
    ];

    const decision = await service.decide(PILOT_ALIAS, [], 7);

    expect(decision.fallbackReason).toBe('NOT_ALLOWLISTED');
    expect(reader.readActiveProjection).not.toHaveBeenCalled();
  });

  it("un GO R4 sur la MÊME gamme n'active JAMAIS R3 (allowlist role-scoped)", async () => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [`R4_REFERENCE@${PILOT_ENTITY_KEY}`];

    const decision = await service.decide(PILOT_ALIAS, [], 7);

    expect(decision.fallbackReason).toBe('NOT_ALLOWLISTED');
    expect(reader.readActiveProjection).not.toHaveBeenCalled();
  });

  it("l'entité seule (sans rôle) dans l'allowlist n'active PAS la lecture", async () => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [PILOT_ENTITY_KEY];

    const decision = await service.decide(PILOT_ALIAS, [], 7);

    expect(decision.fallbackReason).toBe('NOT_ALLOWLISTED');
    expect(reader.readActiveProjection).not.toHaveBeenCalled();
  });

  // ── 3. Identité canonique + appel du reader ───────────────────────────────

  it('paire allowlistée → lit `gamme:<alias>` sous R3_CONSEILS, puis sous le rôle des pièces liées', async () => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [PILOT_TOKEN];
    reader.readActiveProjection.mockResolvedValue({
      envelope: completeEnvelope(),
      degradeReason: null,
    });

    const decision = await service.decide(PILOT_ALIAS, [], 7);

    expect(reader.readActiveProjection).toHaveBeenCalledTimes(2);
    expect(reader.readActiveProjection).toHaveBeenNthCalledWith(
      1,
      PILOT_ENTITY_KEY,
      R3_PROJECTION_ROLE,
    );
    expect(reader.readActiveProjection).toHaveBeenNthCalledWith(
      2,
      PILOT_ENTITY_KEY,
      'R4_REFERENCE',
    );
    expect(decision.entityKey).toBe(PILOT_ENTITY_KEY);
    expect(decision.projectionRole).toBe(R3_PROJECTION_ROLE);
  });

  // ── 4. Dégradations observables du reader ─────────────────────────────────

  it.each([
    ['RPC error: permission denied', 'RPC_ERROR'],
    ['RPC exception', 'RPC_EXCEPTION'],
    ['projection absente', 'PROJECTION_ABSENT'],
  ])(
    'dégradation reader « %s » → legacy + %s',
    async (degradeReason, expected) => {
      flags.seoProjectionReadV1 = true;
      flags.seoProjectionReadCanary = [PILOT_TOKEN];
      reader.readActiveProjection.mockResolvedValue({
        envelope: null,
        degradeReason,
      });

      const decision = await service.decide(PILOT_ALIAS, [], 7);

      expect(decision.projectionStatus).toBe('FALLBACK');
      expect(decision.servedBodySource).toBe('legacy');
      expect(decision.fallbackReason).toBe(expected);
    },
  );

  // ── 5. Verdicts du mapper ─────────────────────────────────────────────────

  it.each([
    ['section absente', ['S1', 'S2', 'S3']],
    ['deux sections de même type', ['S2', 'S2']],
    ['article sans correspondance', [null]],
    ['FAQ remplacée par de la prose', ['S2', 'S8']],
    [
      'structure du filtre à huile',
      [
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
      ],
    ],
  ] as const)('refuse la perte du corps existant : %s', async (_, sections) => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [PILOT_TOKEN];
    const envelope = completeEnvelope();
    (envelope.blocks as unknown[]).push(
      r3Block('faq', 'Une réponse sans paire structurée.'),
    );
    reader.readActiveProjection.mockResolvedValue({
      envelope,
      degradeReason: null,
    });
    const result = await service.decide(PILOT_ALIAS, sections, 7);
    expect(result).toMatchObject({
      projectionStatus: 'FALLBACK',
      servedBodySource: 'legacy',
      slots: null,
      fallbackReason: 'BODY_REGRESSION',
      invalidCount: 0,
    });
  });

  it.each([
    ['identifiant incompatible', { facts: [{ key: 'pg_id', value: 510 }] }],
    ['identifiant absent', { facts: [] }],
    [
      'doublon sans valeur',
      { facts: [{ key: 'pg_id', value: 8 }, { key: 'pg_id' }] },
    ],
    [
      'identifiant ambigu',
      {
        facts: [
          { key: 'pg_id', value: 8 },
          { key: 'pg_id', value: 510 },
        ],
      },
    ],
    ['clé étrangère', { entity_id: 'gamme:autre' }],
    ['alias étranger', { slug: 'autre' }],
    ['type étranger', { entity_type: 'vehicle' }],
  ] as const)(
    'garde le guide pour une projection complète mais mal rattachée : %s',
    async (_, mismatch) => {
      const alias = 'filtre-a-air';
      const key = `gamme:${alias}`;
      flags.seoProjectionReadV1 = true;
      flags.seoProjectionReadCanary = [`${R3_PROJECTION_ROLE}@${key}`];
      reader.readActiveProjection.mockResolvedValue({
        envelope: {
          ...completeEnvelope(),
          slug: alias,
          entity_id: key,
          facts: [{ key: 'pg_id', value: 8 }],
          ...mismatch,
        },
        degradeReason: null,
      });
      expect(await service.decide(alias, ['S1', 'S2'], 8)).toMatchObject({
        projectionStatus: 'FALLBACK',
        servedBodySource: 'legacy',
        fallbackReason: 'IDENTITY_MISMATCH',
        slots: null,
      });
    },
  );

  it.each([
    [
      'les deux dates',
      [
        { key: 'updated_at', value: '2026-12-24' },
        { key: 'reviewed_at', value: '2026-12-24T09:00:00Z' },
      ],
      { updatedAt: '2026-12-24', reviewedAt: '2026-12-24T09:00:00Z' },
    ],
    [
      'fiche non relue',
      [{ key: 'updated_at', value: '2026-12-24' }],
      { updatedAt: '2026-12-24', reviewedAt: null },
    ],
    ['aucune date', [], { updatedAt: null, reviewedAt: null }],
    [
      'date illisible',
      [{ key: 'updated_at', value: 'hier' }],
      { updatedAt: null, reviewedAt: null },
    ],
  ])('dates de la fiche servie : %s', async (_, dates, expected) => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [PILOT_TOKEN];
    const envelope = completeEnvelope();
    reader.readActiveProjection.mockResolvedValue({
      envelope: { ...envelope, facts: [...envelope.facts, ...dates] },
      degradeReason: null,
    });
    expect(await service.decide(PILOT_ALIAS, ['S1', 'S2'], 7)).toMatchObject({
      projectionStatus: 'READY_FOR_RENDER',
      sheetDates: expected,
    });
  });

  it('accepte une projection couvrant le guide existant sans FAQ', async () => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [PILOT_TOKEN];
    reader.readActiveProjection.mockResolvedValue({
      envelope: completeEnvelope(),
      degradeReason: null,
    });
    expect(
      (await service.decide(PILOT_ALIAS, ['S1', 'S2'], 7)).projectionStatus,
    ).toBe('READY_FOR_RENDER');
  });

  it('pièces liées : seul le bloc `related` de la lecture R4 rejoint la projection', async () => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [PILOT_TOKEN];
    const referenceBlock = (section: string, content_md: string) => ({
      ...r3Block(section, content_md),
      role: 'R4_REFERENCE',
    });
    reader.readActiveProjection.mockImplementation(
      async (_key: string, role: string) => ({
        envelope: {
          ...completeEnvelope(),
          ...(role === 'R4_REFERENCE' && {
            blocks: [
              referenceBlock('related', 'Pièces liées : filtre-a-air.'),
              referenceBlock('definition', 'Définition R4.'),
            ],
          }),
        },
        degradeReason: null,
      }),
    );

    const decision = await service.decide(PILOT_ALIAS, ['S1', 'S2', 'S7'], 7);

    expect(decision.projectionStatus).toBe('READY_FOR_RENDER');
    expect(decision.slots?.S7?.components).toHaveLength(1);
    expect(JSON.stringify(decision.slots)).not.toContain('Définition R4');
  });

  it('panne de la lecture des pièces liées → projection entière écartée, cause gardée', async () => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [PILOT_TOKEN];
    reader.readActiveProjection
      .mockResolvedValueOnce({
        envelope: completeEnvelope(),
        degradeReason: null,
      })
      .mockResolvedValueOnce({
        envelope: null,
        degradeReason: 'RPC exception',
      });

    expect(await service.decide(PILOT_ALIAS, [], 7)).toMatchObject({
      projectionStatus: 'FALLBACK',
      fallbackReason: 'RPC_EXCEPTION',
      slots: null,
    });
  });

  it('garde la page dont une section n’a pas de remplaçante, et toute FAQ', async () => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [PILOT_TOKEN];
    const envelope = completeEnvelope();
    envelope.blocks.push(
      r3Block('common_mistakes', '- **Joint sec** : fuite → huiler'),
      r3Block('faq', 'Quand ? À la vidange.'),
    );
    reader.readActiveProjection.mockResolvedValue({
      envelope,
      degradeReason: null,
    });

    const status = async (sections: string[]) =>
      (await service.decide(PILOT_ALIAS, sections, 7)).projectionStatus;
    expect(await status(['S1', 'S2', 'S2_DIAG', 'S5'])).toBe(
      'READY_FOR_RENDER',
    );
    expect(await status(['S1', 'S2', 'S7'])).toBe('FALLBACK');
    expect(await status(['S1', 'S2', 'S8'])).toBe('FALLBACK');
  });

  it('bloc hors contrat → legacy + MAPPER_INVALID (jamais de projection partielle)', async () => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [PILOT_TOKEN];
    const envelope = completeEnvelope();
    // content_md absent → block_contract_invalid côté mapper
    (envelope.blocks as unknown[])[0] = {
      role: R3_PROJECTION_ROLE,
      content: { section: 'function', source_ids: [], truth_level: 'db_owned' },
    };
    reader.readActiveProjection.mockResolvedValue({
      envelope,
      degradeReason: null,
    });

    const decision = await service.decide(PILOT_ALIAS, [], 7);

    expect(decision.projectionStatus).toBe('FALLBACK');
    expect(decision.servedBodySource).toBe('legacy');
    expect(decision.fallbackReason).toBe('MAPPER_INVALID');
    expect(decision.invalidCount).toBeGreaterThan(0);
  });

  it('section obligatoire du WIKI absente → legacy + MAPPER_INCOMPLETE', async () => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [PILOT_TOKEN];
    const envelope = completeEnvelope();
    envelope.blocks = (envelope.blocks as unknown[]).slice(
      1,
    ) as ProjectionEnvelope['blocks']; // retire `function` (→ S1, obligatoire)
    reader.readActiveProjection.mockResolvedValue({
      envelope,
      degradeReason: null,
    });

    const decision = await service.decide(PILOT_ALIAS, [], 7);

    expect(decision.projectionStatus).toBe('FALLBACK');
    expect(decision.servedBodySource).toBe('legacy');
    expect(decision.fallbackReason).toBe('MAPPER_INCOMPLETE');
  });

  it('enveloppe sans aucun bloc R3 → legacy + MAPPER_INCOMPLETE (jamais une page vide)', async () => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [PILOT_TOKEN];
    reader.readActiveProjection.mockResolvedValue({
      envelope: { ...completeEnvelope(), blocks: [] },
      degradeReason: null,
    });

    const decision = await service.decide(PILOT_ALIAS, [], 7);

    expect(decision.projectionStatus).toBe('FALLBACK');
    expect(decision.servedBodySource).toBe('legacy');
    expect(decision.fallbackReason).toBe('MAPPER_INCOMPLETE');
  });

  // ── 6. Chemin nominal + complétude via le contrat de rendu ADR-106 ────────

  it('projection complète (tier M ADR-086 livré) → READY_FOR_RENDER, 0 fallback', async () => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [PILOT_TOKEN];
    reader.readActiveProjection.mockResolvedValue({
      envelope: completeEnvelope(),
      degradeReason: null,
    });

    const decision = await service.decide(PILOT_ALIAS, [], 7);

    expect(decision.projectionStatus).toBe('READY_FOR_RENDER');
    expect(decision.fallbackReason).toBeNull();
    // Prête ⇔ servie : le BODY vient de la projection (ADR-106 D6).
    expect(decision.servedBodySource).toBe('projection');
    expect(decision.invalidCount).toBe(0);
    expect(decision.mappedCount).toBe(3); // S1 + S2 + S2_DIAG
  });

  it("le pack `standard` ne s'applique PAS au chemin projeté (ADR-106 D5)", async () => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [PILOT_TOKEN];
    // Toutes les sections servies du pack, nommées comme le chemin historique : hors table.
    reader.readActiveProjection.mockResolvedValue({
      envelope: {
        ...completeEnvelope(),
        blocks: PACK_DEFINITIONS.standard.requiredSections.map((s) =>
          r3Block(s, `# ${s}`),
        ) as never,
      },
      degradeReason: null,
    });

    const decision = await service.decide(PILOT_ALIAS, [], 7);

    expect(decision.fallbackReason).toBe('MAPPER_INCOMPLETE');
    expect(decision.projectionStatus).toBe('FALLBACK');
    expect(decision.mappedCount).toBe(0);
  });

  it('S2 exige ses deux composants : sans `failure_symptoms`, la page reste en repli', async () => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [PILOT_TOKEN];
    reader.readActiveProjection.mockResolvedValue({
      envelope: {
        ...completeEnvelope(),
        blocks: [
          r3Block('function', '# f'),
          r3Block('maintenance_interval', '# m'),
        ] as never,
      },
      degradeReason: null,
    });

    const decision = await service.decide(PILOT_ALIAS, [], 7);

    expect(decision.fallbackReason).toBe('MAPPER_INCOMPLETE');
    expect(decision.projectionStatus).toBe('FALLBACK');
    expect(decision.servedBodySource).toBe('legacy');
  });

  // ── 7. Caractérisation : 0 reformulation intermédiaire ────────────────────

  it('le DTO projeté transporte le content_md du mapper byte-for-byte', async () => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [PILOT_TOKEN];
    const envelope = completeEnvelope();
    reader.readActiveProjection.mockResolvedValue({
      envelope,
      degradeReason: null,
    });

    const decision = await service.decide(PILOT_ALIAS, [], 7);

    expect(decision.slots).not.toBeNull();
    const components = Object.values(decision.slots ?? {}).flatMap(
      (slot) => slot?.components ?? [],
    );
    for (const block of envelope.blocks as unknown as Array<{
      content: { section: string; content_md: string };
    }>) {
      expect(
        components.find((c) => c.wiki_section === block.content.section)
          ?.content_md,
      ).toBe(block.content.content_md);
    }
  });

  it('aucun slot exposé quand le BODY servi est legacy (pas de fuite de projection partielle)', async () => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [PILOT_TOKEN];
    reader.readActiveProjection.mockResolvedValue({
      envelope: null,
      degradeReason: 'projection absente',
    });

    const decision = await service.decide(PILOT_ALIAS, [], 7);

    expect(decision.slots).toBeNull();
  });

  // ── 8. Signal de ciblage (bypass cache) — sans RPC ────────────────────────

  it('isTargeted : false quand le flag est OFF, sans appel RPC', () => {
    flags.seoProjectionReadCanary = [PILOT_TOKEN];

    expect(service.isTargeted(PILOT_ALIAS)).toBe(false);
    expect(reader.readActiveProjection).not.toHaveBeenCalled();
  });

  it('isTargeted : true seulement pour la paire exacte rôle+entité, sans appel RPC', () => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [PILOT_TOKEN];

    expect(service.isTargeted(PILOT_ALIAS)).toBe(true);
    expect(service.isTargeted('plaquette-de-frein')).toBe(false);
    expect(reader.readActiveProjection).not.toHaveBeenCalled();
  });

  // ── 9. Observabilité ──────────────────────────────────────────────────────

  it('journalise la décision avec les champs de diagnostic exigés', async () => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [PILOT_TOKEN];
    reader.readActiveProjection.mockResolvedValue({
      envelope: null,
      degradeReason: 'projection absente',
    });
    const logSpy = jest
      .spyOn(Logger.prototype, 'warn')
      .mockImplementation(() => undefined);

    await service.decide(PILOT_ALIAS, [], 7);

    expect(logSpy).toHaveBeenCalledWith(
      expect.objectContaining({
        entity_key: PILOT_ENTITY_KEY,
        projection_role: R3_PROJECTION_ROLE,
        projection_status: 'FALLBACK',
        served_body_source: 'legacy',
        fallback_reason: 'PROJECTION_ABSENT',
        mapped_count: 0,
        invalid_count: 0,
        render_contract_version: R3_RENDER_CONTRACT_VERSION,
      }),
    );
    logSpy.mockRestore();
  });

  it.each([
    ['fiche incomplète', ['function'], ['S1'], 'MAPPER_INCOMPLETE'],
    [
      'sections actuelles non couvertes',
      TIER_M_SECTIONS,
      ['S1', 'S5', 'S8', null],
      'BODY_REGRESSION',
    ],
  ])('refus visible au journal, %s', async (_, wiki, current, reason) => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [PILOT_TOKEN];
    const envelope = completeEnvelope();
    envelope.blocks = wiki.map((s) =>
      r3Block(s, `Texte de ${s}.`),
    ) as ProjectionEnvelope['blocks'];
    reader.readActiveProjection.mockResolvedValue({
      envelope,
      degradeReason: null,
    });
    const warn = jest
      .spyOn(Logger.prototype, 'warn')
      .mockImplementation(() => undefined);

    await service.decide(PILOT_ALIAS, current, 7);

    expect(warn).toHaveBeenCalledTimes(1);
    expect(warn).toHaveBeenCalledWith(
      expect.objectContaining({
        fallback_reason: reason,
        served_body_source: 'legacy',
        refused_sections:
          reason === 'MAPPER_INCOMPLETE'
            ? ['maintenance_interval', 'failure_symptoms']
            : ['S5', 'S8', 'article_sans_type'],
      }),
    );
    warn.mockRestore();
  });

  it('journalise une décision prête comme servie depuis la projection', async () => {
    flags.seoProjectionReadV1 = true;
    flags.seoProjectionReadCanary = [PILOT_TOKEN];
    reader.readActiveProjection.mockResolvedValue({
      envelope: completeEnvelope(),
      degradeReason: null,
    });
    const logSpy = jest
      .spyOn(Logger.prototype, 'log')
      .mockImplementation(() => undefined);

    await service.decide(PILOT_ALIAS, [], 7);

    expect(logSpy).toHaveBeenCalledWith(
      expect.objectContaining({
        projection_status: 'READY_FOR_RENDER',
        served_body_source: 'projection',
        fallback_reason: null,
        mapped_count: 3,
      }),
    );
    logSpy.mockRestore();
  });
});

// ── 10. Classification fail-closed des verdicts mapper (fonction pure) ──────
//
// Testée directement : la fonction pure est le vrai point de contrat, sans enveloppe par cas.
describe('classifyMapperFallback (fail-closed)', () => {
  const entry = (kind: R3InvalidEntry['kind']): R3InvalidEntry => ({
    kind,
    section: 'function',
    slot: 'S1',
    detail: 'peu importe',
  });

  it('required_slot_missing uniquement → MAPPER_INCOMPLETE (seul vrai manque de contenu)', () => {
    expect(
      classifyMapperFallback([
        entry('required_slot_missing'),
        entry('required_slot_missing'),
      ]),
    ).toBe('MAPPER_INCOMPLETE');
  });

  it.each<[R3InvalidEntry['kind']]>([
    ['block_contract_invalid'],
    ['slot_collision'],
  ])('%s → MAPPER_INVALID', (kind) => {
    expect(classifyMapperFallback([entry(kind)])).toBe('MAPPER_INVALID');
  });

  it('un contrat invalide domine les manques de contenu (jamais lu comme « en attente »)', () => {
    expect(
      classifyMapperFallback([
        entry('required_slot_missing'),
        entry('slot_collision'),
      ]),
    ).toBe('MAPPER_INVALID');
  });

  it('aucune entrée invalide (ready=false inattendu) → MAPPER_INVALID, jamais INCOMPLETE', () => {
    expect(classifyMapperFallback([])).toBe('MAPPER_INVALID');
  });

  it('invalidité FUTURE inconnue → MAPPER_INVALID (fail-closed par défaut)', () => {
    const future = {
      kind: 'some_future_kind',
      section: 'function',
      slot: 'S1',
      detail: '',
    } as unknown as R3InvalidEntry;
    expect(classifyMapperFallback([future])).toBe('MAPPER_INVALID');
  });
});
