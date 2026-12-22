/**
 * Décision de lecture R1 (mandat KR) : réglage, canary, lecteur, composition, règle de repli.
 * Réglage éteint ou gamme hors canary : aucun appel au lecteur.
 */
import { Logger } from '@nestjs/common';
import type { ProjectionEnvelope } from '@modules/seo-projection/seo-projection-reader.service';
import {
  R1ProjectionDecisionService,
  R1_PROJECTION_CACHE_SUFFIXES,
} from './r1-projection-decision.service';

const ALIAS = 'filtre-a-huile';
const KEY = `gamme:${ALIAS}`;
const TOKEN = `R1_ROUTER@${KEY}`;

/** Corps servi : 300 caractères de texte, deux questions. */
const SERVED =
  `<h2>Filtre à huile</h2><p>${'s'.repeat(280)}</p>` +
  '<h2>FAQ</h2><details><summary>Q1</summary><p>R1</p></details>' +
  '<details><summary>Q2</summary><p>R2</p></details>';

function block(
  role: string,
  section: string,
  content_md: string,
  source_ids = ['web:preuve-a'],
) {
  return {
    role,
    content: { content_md, source_ids, truth_level: 'sourced', section },
  };
}

function envelope(blocks: unknown[]): ProjectionEnvelope {
  return {
    entity_id: KEY,
    entity_type: 'gamme',
    slug: ALIAS,
    facts: [],
    blocks: blocks as ProjectionEnvelope['blocks'],
  };
}

const FAQ_MD = '## Q1 ?\n\nRéponse une.\n\n## Q2 ?\n\nRéponse deux.';

/** Enveloppes par rôle d'une fiche riche : plus longue que SERVED, deux questions. */
function richEnvelopes(): Record<string, ProjectionEnvelope | null> {
  return {
    R3_CONSEILS: envelope([
      block('R3_CONSEILS', 'function', 'f'.repeat(200)),
      block('R3_CONSEILS', 'faq', FAQ_MD),
    ]),
    R4_REFERENCE: envelope([
      block('R4_REFERENCE', 'variants', 'v'.repeat(100)),
    ]),
    R6_GUIDE_ACHAT: envelope([
      block('R6_GUIDE_ACHAT', 'selection_criteria', 'c'.repeat(100)),
    ]),
  };
}

function build(opts: {
  master?: boolean;
  canary?: string[];
  envelopes?: Record<string, ProjectionEnvelope | null>;
  degrade?: Record<string, string>;
}) {
  const reader = {
    readActiveProjection: jest.fn(async (_entity: string, role: string) => {
      const degradeReason = opts.degrade?.[role];
      if (degradeReason) return { envelope: null, degradeReason };
      const env = opts.envelopes?.[role] ?? null;
      return env
        ? { envelope: env, degradeReason: null }
        : { envelope: null, degradeReason: 'projection absente' };
    }),
  };
  const flags = {
    seoProjectionReadV1: opts.master ?? false,
    seoProjectionReadCanary: opts.canary ?? [],
  };
  const service = new R1ProjectionDecisionService(
    reader as never,
    flags as never,
  );
  return { service, reader };
}

describe('R1ProjectionDecisionService', () => {
  let logSpy: jest.SpyInstance;
  beforeEach(() => {
    logSpy = jest
      .spyOn(Logger.prototype, 'log')
      .mockImplementation(() => undefined);
    jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => undefined);
  });
  afterEach(() => jest.restoreAllMocks());

  it('réglage éteint : repli MASTER_OFF, aucun appel au lecteur', async () => {
    const { service, reader } = build({ master: false, canary: [TOKEN] });

    expect(service.isTargeted(ALIAS)).toBe(false);
    const decision = await service.decide(ALIAS, SERVED);

    expect(decision).toMatchObject({
      projectionStatus: 'FALLBACK',
      servedBodySource: 'legacy',
      fallbackReason: 'MASTER_OFF',
    });
    expect(reader.readActiveProjection).not.toHaveBeenCalled();
  });

  it('gamme hors canary : repli NOT_ALLOWLISTED, aucun appel au lecteur', async () => {
    // Une paire R3 de la même gamme n'ouvre pas la lecture R1.
    const { service, reader } = build({
      master: true,
      canary: [`R3_CONSEILS@${KEY}`, 'R1_ROUTER@gamme:autre-gamme'],
    });

    expect(service.isTargeted(ALIAS)).toBe(false);
    const decision = await service.decide(ALIAS, SERVED);

    expect(decision.fallbackReason).toBe('NOT_ALLOWLISTED');
    expect(reader.readActiveProjection).not.toHaveBeenCalled();
  });

  it('gamme en canary : lit les trois rôles de la fiche et sert le corps composé', async () => {
    const { service, reader } = build({
      master: true,
      canary: [TOKEN],
      envelopes: richEnvelopes(),
    });

    expect(service.isTargeted(ALIAS)).toBe(true);
    const decision = await service.decide(ALIAS, SERVED);

    expect(reader.readActiveProjection.mock.calls).toEqual([
      [KEY, 'R3_CONSEILS'],
      [KEY, 'R4_REFERENCE'],
      [KEY, 'R6_GUIDE_ACHAT'],
    ]);
    expect(decision).toMatchObject({
      entityKey: KEY,
      projectionRole: 'R1_ROUTER',
      projectionStatus: 'READY_FOR_RENDER',
      servedBodySource: 'projection',
      fallbackReason: null,
      mappedCount: 4,
      invalidCount: 0,
      servedFaqQuestions: 2,
      wikiFaqQuestions: 2,
    });
    if (decision.projectionStatus !== 'READY_FOR_RENDER')
      throw new Error('attendu prêt');
    expect(decision.html).toContain('<h2>Rôle</h2>');
    expect(decision.html).toContain('f'.repeat(200));
    expect(decision.wikiTextChars).toBeGreaterThanOrEqual(
      decision.servedTextChars,
    );
  });

  it('une section facultative absente ne bloque pas une fiche assez riche', async () => {
    const envelopes = richEnvelopes();
    envelopes.R4_REFERENCE = null;
    envelopes.R6_GUIDE_ACHAT = envelope([
      block('R6_GUIDE_ACHAT', 'selection_criteria', 'c'.repeat(200)),
    ]);
    const { service } = build({ master: true, canary: [TOKEN], envelopes });

    const decision = await service.decide(ALIAS, SERVED);

    expect(decision.projectionStatus).toBe('READY_FOR_RENDER');
    expect(decision.mappedCount).toBe(3);
  });

  it.each([
    ['RPC error: timeout', 'RPC_ERROR'],
    ['RPC exception', 'RPC_EXCEPTION'],
  ])(
    'lecture en échec sur un rôle (%s) : repli %s, rien de servi depuis la fiche',
    async (degradeReason, expected) => {
      const { service } = build({
        master: true,
        canary: [TOKEN],
        envelopes: richEnvelopes(),
        degrade: { R4_REFERENCE: degradeReason },
      });

      const decision = await service.decide(ALIAS, SERVED);

      expect(decision.projectionStatus).toBe('FALLBACK');
      expect(decision.fallbackReason).toBe(expected);
      expect(decision).not.toHaveProperty('html');
    },
  );

  it('aucune projection pour la gamme : repli PROJECTION_ABSENT', async () => {
    const { service } = build({ master: true, canary: [TOKEN], envelopes: {} });

    const decision = await service.decide(ALIAS, SERVED);

    expect(decision.fallbackReason).toBe('PROJECTION_ABSENT');
    expect(decision.servedBodySource).toBe('legacy');
  });

  it('section obligatoire absente : repli MAPPER_INCOMPLETE', async () => {
    const { service } = build({
      master: true,
      canary: [TOKEN],
      envelopes: {
        R3_CONSEILS: envelope([
          block('R3_CONSEILS', 'function', 'f'.repeat(400)),
        ]),
      },
    });

    const decision = await service.decide(ALIAS, SERVED);

    expect(decision.fallbackReason).toBe('MAPPER_INCOMPLETE');
    expect(decision.invalidCount).toBe(1);
  });

  it('bloc hors contrat : repli MAPPER_INVALID', async () => {
    const envelopes = richEnvelopes();
    envelopes.R4_REFERENCE = envelope([
      block('R4_REFERENCE', 'variants', 'v'.repeat(100), []),
    ]);
    const { service } = build({ master: true, canary: [TOKEN], envelopes });

    const decision = await service.decide(ALIAS, SERVED);

    expect(decision.fallbackReason).toBe('MAPPER_INVALID');
  });

  it('fiche plus courte que le corps servi : repli POORER_THAN_SERVED, tailles relevées', async () => {
    const { service } = build({
      master: true,
      canary: [TOKEN],
      envelopes: {
        R3_CONSEILS: envelope([
          block('R3_CONSEILS', 'function', 'f'.repeat(50)),
          block('R3_CONSEILS', 'faq', FAQ_MD),
        ]),
        R6_GUIDE_ACHAT: envelope([
          block('R6_GUIDE_ACHAT', 'selection_criteria', 'c'.repeat(50)),
        ]),
      },
    });

    const decision = await service.decide(ALIAS, SERVED);

    expect(decision.fallbackReason).toBe('POORER_THAN_SERVED');
    expect(decision.wikiTextChars).toBeLessThan(decision.servedTextChars);
    expect(decision.servedTextChars).toBeGreaterThan(280);
    expect(decision).not.toHaveProperty('html');
  });

  it('fiche assez longue mais FAQ en prose : repli FAQ_NOT_PRESERVED', async () => {
    const envelopes = richEnvelopes();
    envelopes.R3_CONSEILS = envelope([
      block('R3_CONSEILS', 'function', 'f'.repeat(300)),
      block('R3_CONSEILS', 'faq', 'Une prose sans question balisée.'),
    ]);
    const { service } = build({ master: true, canary: [TOKEN], envelopes });

    const decision = await service.decide(ALIAS, SERVED);

    expect(decision.fallbackReason).toBe('FAQ_NOT_PRESERVED');
    expect(decision.wikiFaqQuestions).toBe(0);
    expect(decision.servedFaqQuestions).toBe(2);
  });

  it('journalise une ligne structurée par décision', async () => {
    const { service } = build({ master: true, canary: [TOKEN], envelopes: {} });

    await service.decide(ALIAS, SERVED);

    expect(logSpy).toHaveBeenCalledTimes(1);
    expect(logSpy).toHaveBeenCalledWith(
      expect.objectContaining({
        entity_key: KEY,
        projection_role: 'R1_ROUTER',
        projection_status: 'FALLBACK',
        served_body_source: 'legacy',
        fallback_reason: 'PROJECTION_ABSENT',
        render_contract_version: '1.0.0',
      }),
    );
  });

  describe('segment de clé de cache', () => {
    it('reste inchangé réglage éteint ou sans paire R1', () => {
      expect(
        build({ master: false, canary: [TOKEN] }).service.cacheKeySegment(
          'r6c0',
        ),
      ).toBe('r6c0');
      expect(
        build({
          master: true,
          canary: [`R3_CONSEILS@${KEY}`],
        }).service.cacheKeySegment('r6c0.r4c1'),
      ).toBe('r6c0.r4c1');
    });

    it('reçoit un suffixe quand une lecture R1 est allumée', () => {
      const { service } = build({ master: true, canary: [TOKEN] });

      expect(service.cacheKeySegment('r6c0')).toBe('r6c0.r1p1');
      expect(R1_PROJECTION_CACHE_SUFFIXES).toEqual(['', '.r1p1']);
    });
  });
});
